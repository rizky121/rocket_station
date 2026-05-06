# frozen_string_literal: true

module Kanban
  class ChecklistItem < ApplicationRecord
    belongs_to :checklist, class_name: 'Kanban::Checklist'

    scope :completed, -> { where(is_done: true) }
  end
end

# == Schema Information
#
# Table name: kanban_checklist_items
#
#  id           :uuid             not null, primary key
#  is_done      :boolean          default(FALSE)
#  name         :string           not null
#  position     :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  checklist_id :bigint           not null
#
# Indexes
#
#  index_kanban_checklist_items_on_checklist_id  (checklist_id)
#
