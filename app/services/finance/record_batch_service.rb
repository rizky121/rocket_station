# frozen_string_literal: true

module Finance
  class RecordBatchService
    def self.create_batch(user:, record_params:, date_strings:)
      new(user: user, record_params: record_params, date_strings: date_strings).create_batch
    end

    def initialize(user:, record_params:, date_strings:)
      @user = user
      @record_params = record_params
      @date_strings = date_strings
    end

    def create_batch
      created_count = 0
      ActiveRecord::Base.transaction do
        @date_strings.each do |date_str|
          parsed_date = parse_date_safely(date_str)
          rec_params = @record_params.merge(recorded_at: parsed_date)
          rec = @user.finance_records.build(rec_params)
          rec.save!
          created_count += 1
        end
      end
      { success: true, count: created_count }
    rescue ActiveRecord::RecordInvalid => e
      { success: false, error: e.message }
    end

    private

    def parse_date_safely(date_str)
      DateTime.parse(date_str.to_s.strip)
    rescue StandardError
      Time.current
    end
  end
end
