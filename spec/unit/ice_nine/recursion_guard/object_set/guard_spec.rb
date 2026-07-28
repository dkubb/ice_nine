# frozen_string_literal: true

require 'spec_helper'
require 'ice_nine/support/recursion_guard'

describe IceNine::RecursionGuard::ObjectSet, '#guard' do
  let(:object) { described_class.new }
  let(:first_object_arg) { +'similar_but_not_equal_id' }
  let(:second_object_arg) { +'similar_but_not_equal_id' }
  let(:return_value) { double('return_value') }

  context 'when the block is not recursive' do
    subject do
      object.guard(first_object_arg) { return_value }
      object.guard(second_object_arg) { return_value }
    end

    it 'returns the expected value' do
      expect(subject).to be(return_value)
    end
  end

  context 'when the block is recursive' do
    subject do
      object.guard(first_object_arg) do
        object.guard(second_object_arg) do
          expect(subject).to be(first_object_arg)
          return_value
        end
        expect(subject).to be(first_object_arg)
        return_value
      end
    end

    it 'returns the expected value' do
      expect(subject).to be(return_value)
    end
  end
end
