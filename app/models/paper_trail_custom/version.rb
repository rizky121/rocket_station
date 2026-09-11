# frozen_string_literal: true

module PaperTrailCustom
  class Version < ::PaperTrail::Version
    self.table_name = :versions
  end
end

# == Schema Information
#
# Table name: versions
#
#  id             :integer          not null, primary key
#  created_at     :datetime
#  event          :string           not null
#  item_id        :integer          not null
#  item_type      :string           not null
#  object         :text
#  object_changes :text
#  params         :text
#  whodunnit      :string
#
