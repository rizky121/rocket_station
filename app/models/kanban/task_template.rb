# frozen_string_literal: true

module Kanban
  class TaskTemplate < Kanban::BaseTask
    has_many :checklists, class_name: 'Kanban::Checklist', as: :checkable, dependent: :destroy
  end
end

# == Schema Information
#
# Table name: kanban_tasks
#
#  id             :uuid             not null, primary key
#  deleted_at     :datetime
#  description    :text
#  name           :string           not null
#  ownerable_type :string
#  point          :integer          default(1)
#  position       :integer
#  priority       :integer
#  status         :integer
#  type           :string
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  list_id        :bigint           not null
#  ownerable_id   :bigint
#  parent_id      :bigint
#
# Indexes
#
#  index_kanban_tasks_on_deleted_at  (deleted_at)
#  index_kanban_tasks_on_list_id     (list_id)
#  index_kanban_tasks_on_ownerable   (ownerable_type,ownerable_id)
#  index_kanban_tasks_on_parent_id   (parent_id)
#
