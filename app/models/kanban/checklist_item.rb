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
#  id           :string           not null, primary key
#  checklist_id :integer          not null
#  created_at   :datetime         not null
#  is_done      :boolean          default(FALSE)
#  name         :string           not null
#  position     :integer
#  updated_at   :datetime         not null
#
