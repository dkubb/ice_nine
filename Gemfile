# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

group :development, :test do
  gem 'rake',  '~> 13.2'
  gem 'rspec', '~> 3.13'

  # No longer bundled with Ruby by default since 3.4; the numeric freezer
  # specs exercise BigDecimal explicitly.
  gem 'bigdecimal', '~> 3.1'

  gem 'rubocop', '~> 1.75', require: false
  gem 'rubocop-performance', '~> 1.24', require: false
  gem 'rubocop-rspec', '~> 3.6', require: false

  gem 'simplecov', '~> 0.22', require: false
  gem 'yard',      '~> 0.9',  require: false

  gem 'bundler-audit', '~> 0.9', require: false
end
