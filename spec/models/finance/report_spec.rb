# == Schema Information
#
# Table name: finance_reports
#
#  id           :string           not null, primary key
#  created_at   :datetime         not null
#  file_data    :text
#  generated_at :datetime
#  payload      :json
#  period_end   :date
#  period_start :date
#  report_type  :integer
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#

# frozen_string_literal: true

require 'rails_helper'

# Per plan: Report has report_type = daily, weekly, monthly, yearly
# No 'name' column. period_start/period_end are the date range columns.
RSpec.describe Finance::Report, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:report_type) }
    it { is_expected.to validate_presence_of(:period_start) }
    it { is_expected.to validate_presence_of(:period_end) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:report_type).with_values(daily: 0, weekly: 1, monthly: 2, yearly: 3) }
  end

  describe 'factory' do
    it 'creates a valid report' do
      report = create(:finance_report)
      expect(report).to be_persisted
    end
  end
end

# == Schema Information
#
# Table name: finance_reports
#
#  id           :uuid             not null, primary key
#  created_at   :datetime         not null
#  file_data    :text
#  generated_at :datetime
#  payload      :jsonb
#  period_end   :date
#  period_start :date
#  report_type  :integer
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#
# Indexes
#
#  index_finance_reports_on_user_id  (user_id)
#
