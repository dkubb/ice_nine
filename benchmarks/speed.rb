#!/usr/bin/env ruby
# frozen_string_literal: true

# benchmark speed of deep freeze

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'benchmark'
require 'ice_nine'

# @return [Hash]
def nested(depth, width, array_length)
  hash = {}

  1.upto(width) do |n|
    hash[n.to_s] = n.to_s
  end

  unless depth == 1
    hash[(width - 1).to_s] = Array.new(array_length) { nested(depth - 1, width, array_length) }
    hash[width.to_s] = nested(depth - 1, width, array_length)
  end

  hash
end

hash  = nested(3, 5, 500)
hash2 = nested(3, 5, 500)

Benchmark.bmbm do |x|
  x.report('deep_freeze')  { IceNine.deep_freeze(hash)   }
  x.report('deep_freeze!') { IceNine.deep_freeze!(hash2) }
end
