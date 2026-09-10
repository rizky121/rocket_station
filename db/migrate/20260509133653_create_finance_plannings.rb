class CreateFinancePlannings < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_plannings, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :record_type
      t.integer :income_category
      t.integer :expense_category
      t.integer :period_type
      t.date :starts_at
      t.date :ends_at
      t.decimal :planned_amount_cents, precision: 15, scale: 2
      t.text :notes
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_plannings, :deleted_at
  end
end
