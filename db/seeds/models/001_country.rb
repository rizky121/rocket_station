# frozen_string_literal: true

country_codes = %i[ID]
country_codes.each do |country_code|
  country_data = ISO3166::Country[country_code]
  new_country = FactoryBot.create(:country, code: country_code, name: country_data.iso_short_name)
  puts "Country => #{new_country.name} Added"
end
