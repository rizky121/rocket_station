# frozen_string_literal: true

source 'https://rubygems.org'

ruby '3.2.2'

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem 'rails', '~> 7.1.2'

# The original asset pipeline for Rails [https://github.com/rails/sprockets-rails]
gem 'sprockets-rails'

# Use pg as the database for Active Record
gem 'pg'

# Data migrate
gem 'data_migrate'

# Use the Puma web server [https://github.com/puma/puma]
gem 'puma', '>= 5.0'

# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem 'importmap-rails'

# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem 'turbo-rails'

# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem 'stimulus-rails'

# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem 'jbuilder'

# Use Redis adapter to run Action Cable in production
gem 'redis', '>= 4.0.1'

# Use Kredis to get higher-level data types in Redis [https://github.com/rails/kredis]
# gem "kredis"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
gem 'bcrypt', '~> 3.1.7'

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[windows jruby]

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', require: false

# Use Sass to process CSS
gem 'sassc-rails', '~> 2.1.2'

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
# gem 'image_processing', '~> 1.2'

# additional gem
# State Management
gem 'aasm'
# List & positions
gem 'acts_as_list'
# Taggable
gem 'acts-as-taggable-on', '~> 10.0.0'
# API gems
gem 'active_model_serializers'
gem 'grape'
gem 'grape-entity'
gem 'grape-kaminari'
gem 'grape_on_rails_routes'
gem 'grape-route-helpers'
gem 'grape-swagger'
gem 'grape-swagger-entity'
gem 'rack-cors'
# Analytic
gem 'ahoy_matey', '~> 4.2'
# Get state from city or country
gem 'city-state'
gem 'countries'
# import/export excel
gem 'caxlsx'
gem 'caxlsx_rails'
gem 'roo', '~> 2.8.0'
# Hierarchical
gem 'closure_tree'
# Authentication
gem 'devise'
# Routes URL Formater
gem 'friendly_id', '~> 5.4.0'
# Pagination
gem 'kaminari'
# SEO
gem 'meta-tags', '~> 2.19.0'
# Nested form
gem 'nested_form', '~> 0.3.2'
# Audit Trail
gem 'paper_trail'
# Softdelete
gem 'paranoia', '~> 2.2'
# activity trail
gem 'public_activity'
# Authorization
gem 'pundit', '~> 2.2.0'
# Ransack filters
gem 'ransack', '~> 3.1.0'
# Markdown
gem 'redcarpet'
# Uploader
gem 'image_processing'
gem 'mini_magick'
gem 'shrine'
# background job
gem 'sidekiq', '~> 6.2', '>= 6.2.1'
gem 'whenever', require: false
# Currency
gem 'money-rails', '~> 1.7'
# generate pdf
gem 'wicked_pdf', '~> 2.6.3'
gem 'wkhtmltopdf-binary', '~> 0.12.6.5', group: :development
# System Setting
gem 'rails-settings-cached'

group :development, :test do
  # Models schema comment
  gem 'annotate', '3.2.0'
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  # Debug
  gem 'binding_of_caller'
  gem 'pry-byebug'
end

# Data dummy generator
gem 'factory_bot_rails'
gem 'faker'

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]

  # Better error
  gem 'better_errors', '~> 2.9.1'
  # N+1 normalization & Server benchmarking
  # gem 'bullet'
  # Local mailer
  gem 'letter_opener', '~> 1.8.1'
  # Listen
  gem 'listen', '~> 3.7.1'
  # Generate ERD
  gem 'rails-erd', '~> 1.7.2'
  # Code review
  gem 'rubocop', '~> 1.36.0', require: false
  # Add speed badges [https://github.com/MiniProfiler/rack-mini-profiler]
  # gem 'rack-mini-profiler'

  # Speed up commands on slow machines / big apps [https://github.com/rails/spring]
  # gem 'spring'

  # Deployment
  gem 'capistrano'
  gem 'capistrano3-puma', github: 'seuros/capistrano-puma'
  gem 'capistrano-bundler'
  gem 'capistrano-rails'
  gem 'capistrano-rails-console'
  gem 'capistrano-rbenv'
end

group :test do
  # Use system testing [https://guides.rubyonrails.org/testing.html#system-testing]
  gem 'capybara'
  gem 'selenium-webdriver'
  gem 'webdrivers'
end

group :production do
  gem 'exception_notification', '4.5.0'
end
