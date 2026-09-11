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
