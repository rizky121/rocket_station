# frozen_string_literal: true

module ActsAsTaggableOnCustom
  class UuidTagging < ApplicationRecord
    self.table_name = :uuid_taggings

    belongs_to :uuid_taggable, polymorphic: true

    acts_as_taggable_on :tags
  end
end

# == Schema Information
#
# Table name: uuid_taggings
#
#  id                 :bigint           not null, primary key
#  uuid_taggable_type :string
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  uuid_taggable_id   :uuid
#
# Indexes
#
#  index_uuid_taggings_on_uuid_taggable  (uuid_taggable_type,uuid_taggable_id)
#
