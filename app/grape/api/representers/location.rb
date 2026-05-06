# frozen_string_literal: true

module Api
  module Representers
    class Location < ::RboxAPI::Representers::Base
      expose :id
      expose :name
      expose :code
      expose :created_at
      expose :updated_at
    end
  end
end
