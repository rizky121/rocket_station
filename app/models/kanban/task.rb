# frozen_string_literal: true

module Kanban
  class Task < Kanban::BaseTask
    belongs_to :list,      class_name: 'Kanban::List'
    belongs_to :main_task, class_name: 'Kanban::Task', foreign_key: :parent_id

    has_many :sub_tasks, class_name: 'Kanban::Task', foreign_key: :parent_id, dependent: :destroy
    has_many :checklists, class_name: 'Kanban::Checklist', as: :checkable, dependent: :destroy

    delegate :folder,    to: :list
    delegate :workspace, to: :folder
  end
end

# == Schema Information
#
# Table name: kanban_tasks
#
#  id             :string           not null, primary key
#  created_at     :datetime         not null
#  deleted_at     :datetime
#  description    :text
#  list_id        :integer          not null
#  name           :string           not null
#  ownerable_id   :integer
#  ownerable_type :string
#  parent_id      :integer
#  point          :integer          default(1)
#  position       :integer
#  priority       :integer
#  status         :integer
#  type           :string
#  updated_at     :datetime         not null
#
