# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Finance::DateRangeParserService do
  describe '.call' do
    it 'handles all preset' do
      start_date, end_date, label = described_class.call(nil, 'all')
      expect(label).to eq('All Time')
      expect(start_date).to eq(Time.zone.at(0))
      expect(end_date).to be > Time.current
    end

    it 'handles today preset' do
      start_date, end_date, label = described_class.call(nil, 'today')
      expect(start_date).to eq(Date.current.beginning_of_day)
      expect(end_date).to eq(Date.current.end_of_day)
      expect(label).to eq("#{Date.current.strftime('%Y-%m-%d')} to #{Date.current.strftime('%Y-%m-%d')}")
    end

    it 'handles explicit date range string' do
      start_date, end_date, label = described_class.call('2026-01-01 to 2026-01-31', nil)
      expect(start_date).to eq(Date.new(2026, 1, 1).beginning_of_day)
      expect(end_date).to eq(Date.new(2026, 1, 31).end_of_day)
      expect(label).to eq('2026-01-01 to 2026-01-31')
    end

    it 'handles this_week preset' do
      start_date, end_date, _label = described_class.call(nil, 'this_week')
      expect(start_date).to eq(Date.current.beginning_of_week.beginning_of_day)
      expect(end_date).to eq(Date.current.end_of_week.end_of_day)
    end

    it 'handles last_month and past_month presets' do
      start_date, end_date, _label = described_class.call(nil, 'last_month')
      expect(start_date).to eq(1.month.ago.to_date.beginning_of_month.beginning_of_day)
      expect(end_date).to eq(1.month.ago.to_date.end_of_month.end_of_day)

      start_date2, = described_class.call(nil, 'past_month')
      expect(start_date2).to eq(1.month.ago.to_date.beginning_of_month.beginning_of_day)
    end

    it 'handles this_year preset' do
      start_date, end_date, _label = described_class.call(nil, 'this_year')
      expect(start_date).to eq(Date.current.beginning_of_year.beginning_of_day)
      expect(end_date).to eq(Date.current.end_of_year.end_of_day)
    end

    it 'handles single date string' do
      start_date, end_date, label = described_class.call('2026-05-15', nil)
      expect(start_date).to eq(Date.new(2026, 5, 15).beginning_of_day)
      expect(end_date).to eq(Date.new(2026, 5, 15).end_of_day)
      expect(label).to eq('2026-05-15 to 2026-05-15')
    end

    it 'falls back to current month when range string is invalid' do
      start_date, end_date, _label = described_class.call('invalid-date to not-a-date', nil)
      expect(start_date).to eq(Date.current.beginning_of_month.beginning_of_day)
      expect(end_date).to eq(Date.current.end_of_month.end_of_day)
    end

    it 'falls back to current month when range is invalid or blank' do
      start_date, end_date, label = described_class.call(nil, nil)
      expect(start_date).to eq(Date.current.beginning_of_month.beginning_of_day)
      expect(end_date).to eq(Date.current.end_of_month.end_of_day)
      expect(label).to include(Date.current.strftime('%Y-%m-01'))
    end
  end
end
