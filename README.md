ice_nine
========

Deep freeze ruby objects

[![Gem Version](https://badge.fury.io/rb/ice_nine.svg)][gem]
[![Build Status](https://github.com/dkubb/ice_nine/actions/workflows/ci.yml/badge.svg)][ci]

[gem]: https://rubygems.org/gems/ice_nine
[ci]: https://github.com/dkubb/ice_nine/actions/

Examples
--------

```ruby
require 'ice_nine'

# Deep freezes most kinds of objects
hash   = IceNine.deep_freeze('a' => '1')
array  = IceNine.deep_freeze([ 'a', 'b', 'c' ])
range  = IceNine.deep_freeze('a'..'z')
struct = IceNine.deep_freeze(Struct.new(:a, :b).new('a', 'b'))
object = IceNine.deep_freeze(Object.new)
user   = IceNine.deep_freeze(User.new(name: 'dkubb'))

# Faster deep freeze that skips deep-freezing frozen objects
object = IceNine.deep_freeze!(Object.new)

# Add core extension for Object#deep_freeze (not required by default)
require 'ice_nine'
require 'ice_nine/core_ext/object'

object = Object.new
object.deep_freeze
```

Requirements
------------

ice_nine requires Ruby 3.3 or newer, and is tested against Ruby 3.3, 3.4
and 4.0.

Development
-----------

```shell
bundle install
bundle exec rake      # runs the spec suite and RuboCop
bundle exec rspec     # spec suite only
bundle exec rubocop   # lint only
```

Set `COVERAGE=true` when running the spec suite to generate a SimpleCov
report under `coverage/`; the suite enforces 100% line and branch coverage.

Contributing
------------

See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

Copyright
---------

Copyright &copy; 2012-2023 Dan Kubb. See LICENSE for details.
