# frozen_string_literal: true

# Base Kanban module
module Kanban
  class BaseTask < ApplicationRecord
    self.table_name = 'kanban_tasks'

    enum :status, { active: 0, inactive: 1, archive: 2 }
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
