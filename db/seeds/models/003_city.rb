# frozen_string_literal: true

states = State.includes(:country)
states.each do |state|
  country = state.country
  cities_data = CS.cities(state.code, country.code)
  cities_data.each do |city_name|
    city_code = city_name[0..1].upcase
    code      = "#{country.code}-#{state.code}-#{city_code}"
    new_city  = FactoryBot.create(:city, code: code, name: city_name, parent_id: state.id)

    puts "City => #{new_city.name} Added"
  end
end
