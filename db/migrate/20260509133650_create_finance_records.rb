class CreateFinanceRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_records, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: { to_table: :finance_accounts }, type: :uuid
      t.references :record_template, null: true, foreign_key: { to_table: :finance_record_templates }, type: :uuid
      t.integer :record_type
      t.integer :income_category
      t.integer :expense_category
      t.decimal :amount_cents, precision: 15, scale: 2
      t.datetime :recorded_at
      t.text :description
      t.string :reference_no
      t.text :attachments_data
      t.uuid :transfer_to_account_id
      t.jsonb :metadata
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_records, :transfer_to_account_id
    add_index :finance_records, :deleted_at
  end
end
