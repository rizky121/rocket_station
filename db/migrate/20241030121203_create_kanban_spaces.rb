class CreateKanbanSpaces < ActiveRecord::Migration[7.1]
  def change
    create_table :kanban_spaces, id: :uuid do |t|
      t.string     :name
      t.string     :description
      t.string     :slug
      t.jsonb      :config
      t.integer    :position
      t.integer    :status, index: true
      t.string     :type
      t.references :connectable, polymorphic: true, index: true
      t.references :ownerable,   polymorphic: true, index: true
      
      t.datetime   :deleted_at, index: true
      t.timestamps
    end
  end
end
