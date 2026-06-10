class CreateFinanceRecordTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_record_templates, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.references :account, null: true, foreign_key: { to_table: :finance_accounts }, type: :uuid
      t.string :name
      t.integer :record_type
      t.integer :income_category
      t.integer :expense_category
      t.decimal :amount_cents, precision: 15, scale: 2
      t.text :description
      t.boolean :recurring, default: false
      t.integer :recurrence_type
      t.integer :recurrence_day
      t.integer :recurrence_month
      t.date :recurrence_starts_at
      t.date :recurrence_ends_at
      t.datetime :last_generated_at
      t.jsonb :metadata
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_record_templates, :deleted_at
  end
end
