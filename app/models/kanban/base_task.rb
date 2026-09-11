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
