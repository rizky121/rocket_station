class CreateFinanceTaxes < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_taxes, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :tax_year
      t.integer :tax_type
      t.decimal :gross_income_cents, precision: 15, scale: 2
      t.decimal :deductions_cents, precision: 15, scale: 2
      t.decimal :taxable_income_cents, precision: 15, scale: 2
      t.decimal :tax_rate, precision: 8, scale: 4
      t.decimal :tax_amount_cents, precision: 15, scale: 2
      t.decimal :tax_paid_cents, precision: 15, scale: 2
      t.decimal :refund_amount_cents, precision: 15, scale: 2
      t.date :filed_at
      t.date :due_at
      t.text :notes
      t.text :documents_data
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_taxes, :deleted_at
  end
end
