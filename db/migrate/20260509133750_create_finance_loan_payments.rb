class CreateFinanceLoanPayments < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_loan_payments, id: :uuid do |t|
      t.references :loan, null: false, foreign_key: { to_table: :finance_loans }, type: :uuid
      t.integer :payment_type
      t.decimal :amount_cents, precision: 15, scale: 2
      t.date :paid_at
      t.text :notes

      t.timestamps
    end
  end
end
