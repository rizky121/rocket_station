class CreateFinanceLoans < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_loans, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :loan_direction
      t.string :counterparty_name
      t.references :counterparty_user, null: true, foreign_key: { to_table: :users }
      t.decimal :principal_amount_cents, precision: 15, scale: 2
      t.decimal :interest_rate, precision: 8, scale: 4
      t.integer :interest_type
      t.date :disbursed_at
      t.date :due_at
      t.decimal :total_paid_cents, precision: 15, scale: 2, default: 0
      t.text :notes
      t.text :documents_data
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_loans, :deleted_at
  end
end
