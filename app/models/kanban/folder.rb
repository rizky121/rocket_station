# frozen_string_literal: true

module Kanban
  class Folder < Kanban::Space
    SPACE_OPTIONS = {
      as: 'folder',
      connected_to: 'Kanban::Workspace',
      connections_klass: 'Kanban::List',
      connections_name: 'lists'
    }.freeze
    acts_as_space(**SPACE_OPTIONS)
  end
end

# == Schema Information
#
# Table name: kanban_spaces
#
#  id               :uuid             not null, primary key
#  config           :jsonb
#  connectable_type :string
#  deleted_at       :datetime
#  description      :string
#  name             :string
#  ownerable_type   :string
#  position         :integer
#  slug             :string
#  status           :integer
#  type             :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  connectable_id   :bigint
#  ownerable_id     :bigint
#
# Indexes
#
#  index_kanban_spaces_on_connectable  (connectable_type,connectable_id)
#  index_kanban_spaces_on_deleted_at   (deleted_at)
#  index_kanban_spaces_on_ownerable    (ownerable_type,ownerable_id)
#  index_kanban_spaces_on_status       (status)
#
