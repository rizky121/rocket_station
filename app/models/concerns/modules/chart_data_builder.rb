# frozen_string_literal: true

module Modules
  module ChartDataBuilder
    extend ActiveSupport::Concern

    included do
      class << self
        def statistic_summary_data(month_number = 6)
          month_range = chart_month_range(month_number)
          temp_data   = chart_temp_data(month_number)

          # Make sure to send Active record collection data on overriden method
          object_data = yield(month_range)
          object_data = object_data.group_by { |object| "#{object.created_at.month}-#{object.created_at.year}" }
          temp_data.merge!(object_data)
        end

        def chart_summary(chart_data, data = {})
          return {} if chart_data.blank? || !data.instance_of?(Hash)

          chart_data.each do |date_key, value|
            # Only allow modify value of chart data on overriden method
            summary = build_chart_value(date_key) { yield(value) }
            data.merge!(summary)
          end

          data
        end

        private

        def build_chart_value(date_key)
          # Make sure date_key value follow this format:
          # "6-2022" => "#{month_number}-#{year}"
          splited_key = date_key.split('-')
          month       = splited_key[0].to_i
          year        = splited_key[1].to_i
          chart_key   = "#{Date::MONTHNAMES[month]}-#{year}"
          # Value defined on overriden method
          value       = yield
          { chart_key => value }
        end

        def chart_temp_data(month_number = 6)
          month_range = chart_month_range(month_number)
          month_range.map { |date| { "#{date.month}-#{date.year}" => {} } }
                     .uniq.inject(:merge)
        end

        def chart_month_range(month_number = 6)
          end_month   = Date.today.end_of_month
          start_month = (end_month - month_number.to_i.month).beginning_of_month
          start_month..end_month
        end
      end
    end
  end
end
