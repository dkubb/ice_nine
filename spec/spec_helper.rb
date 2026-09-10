# frozen_string_literal: true

if ENV['COVERAGE'] == 'true'
  require 'simplecov'

  SimpleCov.formatter = SimpleCov::Formatter::MultiFormatter.new(
    [SimpleCov::Formatter::HTMLFormatter]
  )

  SimpleCov.start do
    command_name 'spec:unit'
    enable_coverage :branch

    add_filter 'spec'

    minimum_coverage line: 100, branch: 100
  end
end

require 'ice_nine'

Dir[Pathname(__dir__).join('shared/**/*.rb')].each { |file| require file }

RSpec.configure do |config|
  config.expect_with :rspec do |expect_with|
    expect_with.syntax = :expect
  end
end
