# frozen_string_literal: true

class State < Location
  attr_accessor :country_data, :state_data

  belongs_to :country, foreign_key: :parent_id

  has_many :cities, dependent: :nullify, foreign_key: :parent_id
  has_many :users,  dependent: :nullify
end

# == Schema Information
#
# Table name: locations
#
#  id         :bigint           not null, primary key
#  code       :string
#  deleted_at :datetime
#  name       :string
#  type       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  parent_id  :bigint
#
# Indexes
#
#  index_locations_on_deleted_at  (deleted_at)
#  index_locations_on_parent_id   (parent_id)
#
