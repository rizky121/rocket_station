class CreateKanbanChecklistItems < ActiveRecord::Migration[7.1]
  def change
    create_table :kanban_checklist_items, id: :uuid do |t|
      t.string     :name, null: false
      t.boolean    :is_done, default: false
      t.integer    :position
      t.belongs_to :checklist, null: false, index: true

      t.timestamps
    end
  end
end
