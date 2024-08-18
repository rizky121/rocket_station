# frozen_string_literal: true

FactoryBot.define do
  factory :city do
    parent_id    { (State.first || create(:state)).id }
    state_data   { State.find(parent_id) }
    country_data { state_data.country }
    city_data    { CS.cities(state_data.code, country_data.code).sample }
    code         { "#{country_data.code}-#{state_data.code}-#{city_data[0..1].upcase}" }
    name         { city_data }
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
