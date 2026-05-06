class CreateKanbanChecklists < ActiveRecord::Migration[7.1]
  def change
    create_table :kanban_checklists, id: :uuid do |t|
      t.string     :name, null: false
      t.integer    :position
      t.references :checkable, polymorphic: true, null: false, index: true

      t.timestamps
    end
  end
end
