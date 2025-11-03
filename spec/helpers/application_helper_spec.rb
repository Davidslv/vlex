require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  describe '#format_datetime' do
    it 'formats a datetime with the expected format' do
      datetime = Time.zone.parse('2024-11-01 14:30:00')
      expect(helper.format_datetime(datetime)).to eq('November 01, 2024 at 02:30 PM')
    end

    it 'handles different dates correctly' do
      datetime = Time.zone.parse('2024-01-15 09:05:00')
      expect(helper.format_datetime(datetime)).to eq('January 15, 2024 at 09:05 AM')
    end

    it 'returns nil when datetime is nil' do
      expect(helper.format_datetime(nil)).to be_nil
    end

    it 'formats datetime with single digit day' do
      datetime = Time.zone.parse('2024-03-05 11:15:00')
      expect(helper.format_datetime(datetime)).to eq('March 05, 2024 at 11:15 AM')
    end
  end
end


