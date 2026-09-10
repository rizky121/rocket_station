# frozen_string_literal: true

class City < Location
  attr_accessor :country_data, :state_data, :city_data

  belongs_to :state, foreign_key: :parent_id

  has_many :users, dependent: :nullify

  has_one :country, through: :state
end

# == Schema Information
#
# Table name: locations
#
#  id         :integer          not null, primary key
#  name       :string
#  code       :string
#  type       :string
#  parent_id  :integer
#  deleted_at :datetime
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_locations_on_deleted_at  (deleted_at)
#  index_locations_on_parent_id   (parent_id)
#
