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
#  id             :bigint           not null, primary key
#  event          :string           not null
#  item_type      :string           not null
#  object         :text
#  object_changes :text
#  params         :text
#  whodunnit      :string
#  created_at     :datetime
#  item_id        :bigint           not null
#
# Indexes
#
#  index_versions_on_item_type_and_item_id  (item_type,item_id)
#
