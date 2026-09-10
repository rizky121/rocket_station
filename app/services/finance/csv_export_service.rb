# frozen_string_literal: true

require 'csv'

module Finance
  class CsvExportService
    def self.records_csv(records)
      CSV.generate(headers: true) do |csv|
        csv << ['Date', 'Type', 'Category', 'Account', 'Amount (IDR)', 'Description', 'Reference #']
        records.each do |rec|
          category_label = rec.income? ? rec.income_category&.titleize : rec.expense_category&.titleize
          csv << [
            rec.recorded_at&.strftime('%Y-%m-%d %H:%M'),
            rec.record_type&.titleize,
            category_label || 'Uncategorized',
            rec.account&.name || 'Default Account',
            rec.amount.to_f,
            rec.description,
            rec.reference_no
          ]
        end
      end
    end

    def self.reports_csv(records)
      CSV.generate(headers: true) do |csv|
        csv << ['Date', 'Type', 'Category', 'Account', 'Amount (IDR)', 'Description']
        records.order(recorded_at: :desc).each do |rec|
          category_label = rec.income? ? rec.income_category&.titleize : rec.expense_category&.titleize
          csv << [
            rec.recorded_at&.strftime('%Y-%m-%d'),
            rec.record_type,
            category_label || 'Uncategorized',
            rec.account&.name || 'Default Account',
            rec.amount.to_f,
            rec.description
          ]
        end
      end
    end
  end
end
