# frozen_string_literal: true

module PaperTrailCustom
  class Version < ::PaperTrail::Version
    include PaperTrailCustom::VersionConcern

    self.table_name = :versions
  end
end

# == Schema Information
#
# Table name: versions
#
#  id             :integer          not null, primary key
#  item_type      :string           not null
#  item_id        :integer          not null
#  event          :string           not null
#  whodunnit      :string
#  object         :text
#  params         :text
#  object_changes :text
#  created_at     :datetime
#
# Indexes
#
#  index_versions_on_item_type_and_item_id  (item_type,item_id)
#
