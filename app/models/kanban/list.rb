# frozen_string_literal: true

module Kanban
  class List < Kanban::Space
    has_many :tasks, class_name: 'Kanban::Task'
  end
end

# == Schema Information
#
# Table name: kanban_spaces
#
#  id               :string           not null, primary key
#  config           :json
#  connectable_id   :integer
#  connectable_type :string
#  created_at       :datetime         not null
#  deleted_at       :datetime
#  description      :string
#  name             :string
#  ownerable_id     :integer
#  ownerable_type   :string
#  position         :integer
#  slug             :string
#  status           :integer
#  type             :string
#  updated_at       :datetime         not null
#
