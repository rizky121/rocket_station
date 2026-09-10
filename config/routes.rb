# frozen_string_literal: true

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  root 'landing_page#index'

  # Start User routes
  devise_for :users, controllers: {
    sessions: 'user/devise/sessions',
    registrations: 'user/devise/registrations',
    passwords: 'user/devise/passwords'
  }

  extend UserRoutes
  # extend GlobalRoutes
  # End User routes

  # Start API routes
  mount RboxAPI::GenericAPI => '/' if defined?(RboxAPI::GenericAPI)
  # mount Api::Base => '/'
  # End API routes

  get :set_state_collection, to: 'countries#set_state_collection'
  get :set_city_collection, to: 'states#set_city_collection'

  match '*path', to: 'application#error404', via: :all
end
