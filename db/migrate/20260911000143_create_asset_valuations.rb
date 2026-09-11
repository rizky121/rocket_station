class CreateAssetValuations < ActiveRecord::Migration[8.1]
  def change
    create_table :asset_valuations do |t|
      t.references :item, null: false, foreign_key: { to_table: :asset_items }
      t.decimal :amount_cents, precision: 15, scale: 0, null: false
      t.integer :valuation_method, null: false, default: 0
      t.date :valued_at, null: false
      t.text :notes

      t.timestamps
    end
  end
end
