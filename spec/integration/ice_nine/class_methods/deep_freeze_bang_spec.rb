# frozen_string_literal: true

require 'spec_helper'
require 'ice_nine'
require 'delegate'

describe IceNine, '.deep_freeze!' do
  subject { object.deep_freeze!(value) }

  let(:object) { described_class }

  context 'with a shallowly frozen value' do
    let(:value) { [+'a', +'b'].freeze }

    it 'does not deep freeze' do
      expect(subject.select(&:frozen?)).to be_empty
    end
  end

  it_behaves_like 'IceNine.deep_freeze'
end
