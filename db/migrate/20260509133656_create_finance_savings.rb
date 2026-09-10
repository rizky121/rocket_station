class CreateFinanceSavings < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_savings, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: { to_table: :finance_accounts }, type: :uuid
      t.string :name
      t.decimal :target_amount_cents, precision: 15, scale: 2
      t.decimal :current_amount_cents, precision: 15, scale: 2, default: 0
      t.date :target_date
      t.string :icon
      t.string :color
      t.text :notes
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_savings, :deleted_at
  end
end
