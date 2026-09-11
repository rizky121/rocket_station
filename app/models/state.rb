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
#  id         :integer          not null, primary key
#  code       :string
#  created_at :datetime         not null
#  deleted_at :datetime
#  name       :string
#  parent_id  :integer
#  type       :string
#  updated_at :datetime         not null
#
