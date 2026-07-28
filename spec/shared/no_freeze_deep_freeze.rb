# frozen_string_literal: true

shared_examples 'IceNine::Freezer::NoFreeze.deep_freeze' do
  before do
    value.instance_eval { @a = +'1' } unless value.frozen?
  end

  it 'returns the object' do
    expect(subject).to be(value)
  end

  it 'does not freeze the object' do
    expect { subject }.not_to change(value, :frozen?).from(value.frozen?)
  end

  it 'does not freeze instance variables' do
    if subject.instance_variable_defined?(:@a)
      expect(subject.instance_variable_get(:@a)).not_to be_frozen
    end
  end
end
