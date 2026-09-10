# frozen_string_literal: true

module Kanban
  class Workspace < Kanban::Space
    SPACE_OPTIONS = {
      as: 'workspace',
      connections_klass: 'Kanban::Folder',
      connections_name: 'folders'
    }.freeze
    acts_as_space(**SPACE_OPTIONS)
  end
end

# == Schema Information
#
# Table name: kanban_spaces
#
#  id               :uuid             not null, primary key
#  name             :string
#  description      :string
#  type             :string
#  slug             :string
#  config           :jsonb
#  position         :integer
#  status           :integer
#  connectable_type :string
#  connectable_id   :integer
#  ownerable_type   :string
#  ownerable_id     :integer
#  deleted_at       :datetime
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_kanban_spaces_on_connectable  (connectable_type,connectable_id)
#  index_kanban_spaces_on_deleted_at   (deleted_at)
#  index_kanban_spaces_on_ownerable    (ownerable_type,ownerable_id)
#  index_kanban_spaces_on_status       (status)
#
