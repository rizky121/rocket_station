# frozen_string_literal: true

module Api
  module Representers
    class Location < (defined?(::RboxAPI::Representers::Base) ? ::RboxAPI::Representers::Base : Grape::Entity)
      expose :id
      expose :name
      expose :code
      expose :created_at
      expose :updated_at
    end
  end
end
