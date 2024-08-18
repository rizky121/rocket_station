# frozen_string_literal: true

countries = Country.all
countries.each do |country|
  states_data = CS.states(country.code)
  states_data.each do |state_code, state_name|
    new_state = FactoryBot.create(:state, code: state_code, name: state_name, parent_id: country.id)
    puts "State => #{new_state.name} Added"
  end
end
