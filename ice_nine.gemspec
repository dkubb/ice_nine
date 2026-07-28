# frozen_string_literal: true

require 'English'
require_relative 'lib/ice_nine/version'

Gem::Specification.new do |gem|
  gem.name        = 'ice_nine'
  gem.version     = IceNine::VERSION.dup
  gem.authors     = ['Dan Kubb']
  gem.email       = %w[dan.kubb@gmail.com]
  gem.description = 'Deep Freeze Ruby Objects'
  gem.summary     = gem.description
  gem.homepage    = 'https://github.com/dkubb/ice_nine'
  gem.license     = 'MIT'

  gem.require_paths    = %w[lib]
  gem.files            = `git ls-files -- lib LICENSE README.md TODO`.split($INPUT_RECORD_SEPARATOR)
  gem.extra_rdoc_files = %w[LICENSE README.md TODO]

  gem.required_ruby_version = '>= 3.3'

  gem.metadata['rubygems_mfa_required'] = 'true'
  gem.metadata['changelog_uri']         = "#{gem.homepage}/blob/master/README.md"
  gem.metadata['source_code_uri']       = gem.homepage
  gem.metadata['bug_tracker_uri']       = "#{gem.homepage}/issues"
end
