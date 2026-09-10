class CreateFinanceReports < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_reports, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :report_type
      t.date :period_start
      t.date :period_end
      t.jsonb :payload
      t.datetime :generated_at
      t.text :file_data

      t.timestamps
    end
  end
end
