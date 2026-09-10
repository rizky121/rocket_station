# frozen_string_literal: true

module Finance
  class Report < ApplicationRecord
    include AttachmentUploader::Attachment(:file)

    belongs_to :user

    enum :report_type, { daily: 0, weekly: 1, monthly: 2, yearly: 3 }

    validates :report_type, presence: true
    validates :period_start, presence: true
    validates :period_end, presence: true
    validates :user_id, presence: true
  end
end

# == Schema Information
#
# Table name: finance_reports
#
#  id           :uuid             not null, primary key
#  user_id      :integer          not null
#  report_type  :integer
#  period_start :date
#  period_end   :date
#  payload      :jsonb
#  generated_at :datetime
#  file_data    :text
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_finance_reports_on_user_id  (user_id)
#
