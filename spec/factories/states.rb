# frozen_string_literal: true

FactoryBot.define do
  factory :state do
    parent_id    { (Country.first || create(:country)).id }
    country_data { Country.find(parent_id) }
    state_data   { CS.states(country_data.code).to_a.sample }
    code         { state_data[0] }
    name         { state_data[1] }
  end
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
