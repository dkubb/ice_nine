# frozen_string_literal: true

require 'spec_helper'
require 'ice_nine'
require 'ice_nine/core_ext/object'

describe IceNine::CoreExt::Object, '#deep_freeze' do
  subject { value.deep_freeze }

  let(:value) { Object.new.extend(described_class) }

  it_behaves_like 'IceNine::Freezer::Object.deep_freeze'
end
