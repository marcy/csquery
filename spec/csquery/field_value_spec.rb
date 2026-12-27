require 'spec_helper'

describe Csquery::FieldValue do
  describe '.to_value' do
    specify do
      expect(Csquery::FieldValue.new(value: 'test').name).to eq(nil)
      expect(Csquery::FieldValue.new(value: 'test').value).to eq("'test'")
      expect(Csquery::FieldValue.new(value: 'test').to_s).to eq("'test'")

      expect(Csquery::FieldValue.new(value: 'test', name: 'name').name).to eq('name')
      expect(Csquery::FieldValue.new(value: 'test', name: 'name').value).to eq("'test'")
      expect(Csquery::FieldValue.new(value: 'test', name: 'name').to_s).to eq("name:'test'")

      expect(Csquery::FieldValue.new(value: [{name: 'test'}]).name).to eq(:name)
      expect(Csquery::FieldValue.new(value: [{name: 'test'}]).value).to eq("'test'")
      expect(Csquery::FieldValue.new(value: [{name: 'test'}]).to_s).to eq("name:'test'")
    end

    it 'raises instead of silently dropping extra keys' do
      expect { Csquery::FieldValue.new(value: {name: 'test', other: 'x'}) }
        .to raise_error(ArgumentError)
      expect { Csquery::FieldValue.new(value: [{name: 'test', other: 'x'}]) }
        .to raise_error(ArgumentError)
      expect { Csquery::FieldValue.new(value: {}) }
        .to raise_error(ArgumentError)
    end
  end
end
