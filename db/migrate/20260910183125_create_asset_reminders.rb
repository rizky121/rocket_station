class CreateAssetReminders < ActiveRecord::Migration[8.1]
  def change
    create_table :asset_reminders do |t|
      t.references :item, null: false, foreign_key: { to_table: :asset_items }
      t.integer :reminder_type, null: false
      t.string :label
      t.datetime :remind_at, null: false
      t.integer :status, null: false, default: 0
      t.datetime :notified_at
      t.datetime :snooze_until
      t.integer :recurrence, null: false, default: 0
      t.text :notes

      t.timestamps
    end
  end
end
