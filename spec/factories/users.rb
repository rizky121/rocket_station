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
    association :country
    association :state, factory: :state
    association :city, factory: :city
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
#  id                     :integer          not null, primary key
#  about                  :text
#  access_token           :string           not null
#  address                :string           not null
#  api_auth               :json
#  avatar_data            :text
#  banner_data            :text
#  city_id                :integer          not null
#  confirmation_sent_at   :datetime
#  confirmation_token     :string
#  confirmed_at           :datetime
#  contact_no             :string
#  country_id             :integer          not null
#  created_at             :datetime         not null
#  date_of_birth          :datetime
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string           not null
#  gender                 :string
#  last_name              :string           not null
#  postcode               :integer          not null
#  preferences            :json
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  state_id               :integer          not null
#  status                 :string
#  unconfirmed_email      :string
#  updated_at             :datetime         not null
#  user_type              :integer          not null
#  username               :string           not null
#  visibility             :integer
#
