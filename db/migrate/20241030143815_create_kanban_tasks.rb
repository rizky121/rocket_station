class CreateKanbanTasks < ActiveRecord::Migration[7.1]
  def change
    create_table :kanban_tasks, id: :uuid do |t|
      t.string     :name, null: false
      t.text       :description
      t.integer    :status
      t.integer    :point, default: 1
      t.integer    :priority
      t.integer    :position
      t.string     :type
      t.references :list,      null: false, index: true
      t.references :parent,    null: true,  index: true
      t.references :ownerable, null: true,  index: true, polymorphic: true
      
      t.datetime   :deleted_at, index: true
      t.timestamps
    end
  end
end
