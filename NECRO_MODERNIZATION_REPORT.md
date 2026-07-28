# ice_nine modernization report

Target: Ruby 4.0.6 (floor: Ruby >= 3.3). All changes below were verified against
Ruby 4.0.6, which is first on `PATH` in this environment.

## TL;DR

- `bundle install` was **completely broken** on any current Ruby/Bundler before
  these changes: the `Gemfile` pinned a `bundler` version incompatible with
  Bundler 4.x and pulled `mutant`/`mutant-rspec`/`mutant-license` from a
  private, credentialed git/gem source that no longer resolves.
- After cleanup: `bundle install` resolves cleanly, the full spec suite
  passes (233 examples, 0 failures) with **100% line and 100% branch
  coverage**, RuboCop reports zero offenses, and `bundler-audit` reports no
  known vulnerabilities.

## 1. Dependency changes

### Removed (dead/abandoned)

- **`mutant` / `mutant-rspec` / `mutant-license`** (`Gemfile`) — pulled via
  `github: 'mbj/mutant'` plus a *private, credentialed* gem source
  (`https://oss:<redacted-license-key>@gem.mutant.dev/`). This hardcoded a
  live license credential directly in version control (see Security below)
  and, independently, no longer resolves against modern Bundler
  (`bundler >= 2.2.33, < 3` in the gemspec conflicts with Bundler 4.x, and the
  git source itself fails to check out in a clean clone). Mutation testing is
  a nice-to-have for this codebase, not a hard requirement, so it was dropped
  rather than pinned to a broken private toolchain.
- **`bundler` pin in `ice_nine.gemspec`** (`~> 2.2, >= 2.2.33`) — Bundler
  manages its own version resolution; pinning it as a `development_dependency`
  is both unnecessary and actively broke installation under Bundler 4.16.
- **`rbench`** (used only by `benchmarks/speed.rb`, previously pulled in via
  the now-deleted `Gemfile.devtools`) — last released in 2011 and unmaintained.
  Replaced with Ruby's own maintained `benchmark` stdlib; the benchmark script
  now has zero external gem dependencies.
- **Entire "devtools" toolchain**: `Gemfile.devtools`, `Guardfile`,
  `.pelusa.yml`, `config/{devtools,flay,flog,mutant,reek,roodi,rubocop,yardstick}.yml`.
  None of this was actually wired up — `Gemfile.devtools` was never
  `eval`'d/required by the checked-in `Gemfile`, and the `Rakefile` called
  `Rake.application.load_imports` with no prior `import` calls, so it defined
  **zero rake tasks** in the original repo (`rake -T` printed nothing). These
  files referenced gems (`guard-*`, `flay`, `flog`, `reek`, `roodi`,
  `yardstick`, old `rubocop ~> 0.27`) that are either unmaintained, use
  rubocop cop names that no longer exist, or were simply unreachable dead
  weight. Removed rather than resurrected.
- **`spec/support/config_alias.rb`** — defined a legacy top-level `Config =
  RbConfig` alias for pre-1.9-era Ruby/Rubinius compatibility. It was never
  required by `spec_helper.rb` or anywhere else, so it never actually loaded;
  confirmed dead and removed.

### Upgraded / added (current, maintained)

| Gem | Before | After |
| --- | --- | --- |
| `rspec` | `~> 3.8` | `~> 3.13` |
| `rake` | (gemspec dev dep, unpinned pattern) | `~> 13.2` (moved to `Gemfile`, per `Gemspec/DevelopmentDependencies`) |
| `rubocop` | none in `Gemfile` (dead `~> 0.27.1` in deleted `Gemfile.devtools`) | `~> 1.75` |
| `rubocop-performance` | — | `~> 1.24` (new) |
| `rubocop-rspec` | — | `~> 3.6` (new) |
| `simplecov` | dead `~> 0.9.1` in deleted `Gemfile.devtools` | `~> 0.22` |
| `yard` | dead `~> 0.8.7.6` in deleted `Gemfile.devtools` | `~> 0.9` |
| `bundler-audit` | none | `~> 0.9` (new — security scanning) |
| `bigdecimal` | implicit (default gem) | `~> 3.1`, explicit (see Compatibility below) |

`ice_nine.gemspec` itself now declares **zero** development dependencies —
all dev/test tooling lives in `Gemfile`, and `gem.files` is scoped to
`lib/`, `LICENSE`, `README.md`, `TODO` instead of shipping the entire repo
(specs, CI config, dotfiles) inside the built gem.

## 2. Security

- **Resolved: hardcoded credential in version control.** The old `Gemfile`
  embedded a live-looking Basic Auth credential in a gem source URL
  (`https://oss:<redacted>@gem.mutant.dev/`). This is a real secret-leak
  pattern (anyone with read access to the repo/history had the credential).
  Removing the `mutant` toolchain removes this entirely; the exposed
  credential's *history* remains in prior commits (out of scope for this PR —
  the org/author should treat that credential as compromised regardless).
- `bundler-audit check --update` against the current `ruby-advisory-db`:
  **no vulnerabilities found** in the resulting dependency set.
- No `eval`/`system`/`Marshal`/`YAML.load` or other injection-prone patterns
  in `lib/`.
- Added `gem.metadata['rubygems_mfa_required'] = 'true'` and
  `source_code_uri`/`bug_tracker_uri`/`changelog_uri` metadata to the
  gemspec — RubyGems.org best practice for supply-chain hardening on a
  popular gem.
- CI now runs `bundler-audit` on every push/PR as a dedicated job.

## 3. Ruby 4.0.6 compatibility fixes

- **`bigdecimal` is no longer a default gem** as of Ruby 3.4+. The numeric
  freezer spec (`spec/unit/ice_nine/freezer/numeric/class_methods/deep_freeze_spec.rb`)
  does `require 'bigdecimal'` and failed to load at all under 4.0.6. Added an
  explicit `bigdecimal` dependency to `Gemfile`.
- **Frozen string literals.** Ruby is moving toward frozen string literals by
  default; running the original suite under Ruby 4.0.6 already emitted
  `warning: literal string will be frozen in the future`. Rather than ignore
  this, the whole codebase (`lib/` and `spec/`) now carries an explicit
  `# frozen_string_literal: true` magic comment (replacing the now-redundant
  `# encoding: utf-8` comments, which have done nothing since Ruby 2.0
  defaulted to UTF-8 source encoding).
  - This surfaced several **latent test fragility issues**, not library bugs:
    a handful of specs relied on bare string literals (`''`, `'1'`,
    `%w[a b]`, two separately-written-but-textually-identical `'...'`
    literals used to prove distinct object identity) being distinct, mutable
    objects at runtime — an assumption frozen/deduplicated string literals
    silently break. Fixed by using `String.new(...)` (or `+'...'`, applied by
    RuboCop's `Performance/UnfreezeString`) wherever a test specifically
    needs a fresh, unfrozen, non-interned string object. No library code
    (`lib/`) needed changes for this — `IceNine`'s own freezing logic was
    always frozen-string-safe.
  - Removed the now-redundant `.freeze` on `IceNine::VERSION` (the literal is
    already frozen by the magic comment).
- Confirmed no reliance on other removed/deprecated stdlib or Kernel APIs
  (`File.expand_path(..., __FILE__)` → `__dir__`, no `Fixnum`/`Bignum`, no
  `$SAFE`, no `Random::DEFAULT`, etc.).
- `.ruby-version` added, pinned to `4.0.6`.
- `ice_nine.gemspec`: `required_ruby_version` raised from `>= 2.7.3` (2.7 has
  been EOL for years) to `>= 3.3`, the oldest currently-maintained Ruby line
  at the time of this change.
- `.github/workflows/ci.yml`: matrix updated from `['2.7', '3.0', '3.1',
  '3.2']` (all EOL) to `['3.3', '3.4', '4.0']`; split into separate `test`,
  `rubocop`, and `audit` jobs; the old CI also invoked `bundle exec mutant
  run`, which depended on the now-removed private credentialed source and
  would never have run successfully in a fork/clean clone.

## 4. Test coverage

- **Before:** not measurable — `bundle install` failed outright on any
  current Bundler (see above), so the suite could not run at all in this
  environment prior to the dependency fixes.
- **After:** 233 examples, 0 failures. `SimpleCov` (now with branch coverage
  enabled, not just line coverage) reports **100% line coverage (126/126)**
  and **100% branch coverage (10/10)**, enforced via
  `minimum_coverage line: 100, branch: 100` in `spec/spec_helper.rb` (run
  with `COVERAGE=true`).
- The existing suite was already extremely thorough (this gem was originally
  developed against `mutant` mutation testing), so no coverage gaps needed
  new specs — the only spec changes were the frozen-string-literal fixes
  above and Rubocop-driven style/naming cleanups (renamed `object_arg1`/`2`
  to `first_object_arg`/`second_object_arg`, `stub_const`-adjacent cops
  scoped-excluded where the test intentionally manipulates real global
  constants — see `.rubocop.yml` for rationale comments).

## 5. Documentation

- YARD reports 100% documented (16 files, 15 classes, 3 modules, 16 methods,
  2 constants) both before and after — the original author was already
  thorough. Added one missing doc comment
  (`IceNine::Freezer::Object::BasicObject`, previously an undocumented
  constant alias) and verified every other public class/method's docs are
  still accurate after the code changes.
- `README.md`: added a "Requirements" section (Ruby >= 3.3, tested on 3.3/3.4/4.0)
  and a "Development" section with concrete setup/test/lint commands. Removed
  three dead badges/links (Code Climate, Inch CI, and unused Travis/Gemnasium
  reference definitions) — Inch CI and Gemnasium have both been shut down for
  years, Travis's free OSS tier no longer applies, and none of these were
  backed by any in-repo config to verify their claims.
- `CONTRIBUTING.md`: updated the stale `rake ci` instruction (that task never
  existed even in the original Rakefile) to `bundle exec rake`, which now
  actually runs the spec suite + RuboCop.

## 6. Lint

- Replaced the entire dead 0.27-era `.rubocop.yml`/`config/rubocop.yml` cop
  configuration (referencing cop names that don't exist in modern RuboCop)
  with a current config using the `rubocop-performance` and `rubocop-rspec`
  plugins.
- `bundle exec rubocop` (49 files): **zero offenses**.
- A handful of cops are deliberately scoped off with inline rationale
  comments in `.rubocop.yml`, rather than disabled blindly:
  - `RSpec/NamedSubject` — the suite consistently and intentionally names
    `subject` and references it explicitly.
  - `RSpec/VerifiedDoubles` — the doubles involved are opaque
    identity-compared placeholders with no interface to verify against.
  - `RSpec/RemoveConst`, `RSpec/LeakyConstantDeclaration`,
    `RSpec/BeforeAfterAll`, `Lint/ConstantDefinitionInBlock`,
    `Lint/EmptyClass` — scoped to exactly one file
    (`spec/unit/ice_nine/freezer/class_methods/element_reader_spec.rb`),
    which intentionally defines/removes real global constants to exercise
    `IceNine::Freezer`'s name-based constant lookup across namespaces; that
    is the behavior under test, not accidental leaky state.

## 7. Notable design decisions

- Kept the gem's public API, freezing semantics, and file layout completely
  unchanged — this is a dependency/tooling/compatibility modernization pass,
  not a rewrite. Every `lib/` change is either a magic-comment update or a
  one-line `super` call / doc comment addition.
- Chose not to resurrect `mutant` (dead private license server), `guard`
  (unmaintained file-watcher stack), `flay`/`flog`/`reek`/`roodi`
  (unmaintained code-metrics gems using ancient rubocop-era config formats),
  or `yardstick`. RuboCop + SimpleCov + bundler-audit cover the same ground
  (style, coverage, security) with actively maintained tooling.
- `Rakefile` rewritten from a no-op (`Rake.application.load_imports` with no
  imports registered) into a real, minimal task file: `rspec`, `rubocop`,
  and a `default` task that runs both.
