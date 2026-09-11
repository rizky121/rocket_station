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
