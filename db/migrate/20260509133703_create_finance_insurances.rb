class CreateFinanceInsurances < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_insurances, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.string :provider
      t.string :policy_number
      t.integer :insurance_type
      t.decimal :coverage_amount_cents, precision: 15, scale: 2
      t.decimal :premium_amount_cents, precision: 15, scale: 2
      t.integer :premium_period
      t.date :starts_at
      t.date :ends_at
      t.date :next_payment_at
      t.string :beneficiary
      t.text :notes
      t.text :documents_data
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_insurances, :deleted_at
  end
end
