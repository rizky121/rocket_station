# frozen_string_literal: true

FactoryBot.define do
  sequence(:email) { |i| "#{Faker::Name.first_name}_#{i}@mail.com" }

  # this factory become user with role set by default on user model
  factory :user do
    email      { generate(:email) }
    password   { 'password' }
    user_type  { User.user_types[:user] }
    username   { Faker::Internet.username }
    first_name { email.to_s.split('_').first || Faker::Name.first_name }
    last_name  { Faker::Name.last_name }
    address    { Faker::Address.street_name }
    postcode   { Faker::Address.postcode }
    country    { Country.all.sample }
    state      { country.states.sample }
    city       { state.cities.sample }
    status     { Faker::Lorem.sentence }
    about      { Faker::Lorem.paragraphs.to_sentence }
    visibility { User.visibilities.values.sample }

    trait(:confirmed) do
      confirmed_at { Time.now }
    end

    trait(:owner) do
      user_type { User.user_types[:owner] }
    end

    trait(:with_linked_apps) do
      # after(:create) do |user|
      #   ::LinkedApp::SAMPLE_ICONS.each do |icon|
      #     file_icon = File.open(icon)
      #     create(:linked_app, linkable: user, icon: file_icon)
      #     file_icon.close
      #   end
      # end
    end
  end
end

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  about                  :text
#  access_token           :string           not null
#  address                :string           not null
#  api_auth               :jsonb
#  avatar_data            :text
#  banner_data            :text
#  confirmation_sent_at   :datetime
#  confirmation_token     :string
#  confirmed_at           :datetime
#  contact_no             :string
#  date_of_birth          :datetime
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string           not null
#  gender                 :string
#  last_name              :string           not null
#  postcode               :integer          not null
#  preferences            :jsonb
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  status                 :string
#  unconfirmed_email      :string
#  user_type              :integer          not null
#  username               :string           not null
#  visibility             :integer
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  city_id                :bigint           not null
#  country_id             :bigint           not null
#  state_id               :bigint           not null
#
# Indexes
#
#  index_users_on_access_token          (access_token) UNIQUE
#  index_users_on_city_id               (city_id)
#  index_users_on_country_id            (country_id)
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#  index_users_on_state_id              (state_id)
#  index_users_on_user_type             (user_type)
#  index_users_on_visibility            (visibility)
#
