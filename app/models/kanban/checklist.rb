# frozen_string_literal: true

module Kanban
  class Checklist < ApplicationRecord
    belongs_to :checkable, polymorphic: true

    has_many :checklist_items, class_name: 'Kanban::ChecklistItem'

    accepts_nested_attributes_for :checklist_items, allow_destroy: true

    def progress_percentage
      ((checklist_items.complete.count.to_f / checklist_items.count) * 100).round(2)
    end
  end
end

# == Schema Information
#
# Table name: kanban_checklists
#
#  id             :string           not null, primary key
#  checkable_id   :integer          not null
#  checkable_type :string           not null
#  created_at     :datetime         not null
#  name           :string           not null
#  position       :integer
#  updated_at     :datetime         not null
#
