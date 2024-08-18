# frozen_string_literal: true

class CreateLocations < ActiveRecord::Migration[7.0]
  def change
    create_table :locations do |t|
      t.string     :name
      t.string     :code
      t.string     :type
      t.belongs_to :parent
      t.datetime   :deleted_at, index: true

      t.timestamps
    end
  end
end
