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
#  name         :string           not null
#  is_done      :boolean          default(FALSE)
#  position     :integer
#  checklist_id :integer          not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_kanban_checklist_items_on_checklist_id  (checklist_id)
#
