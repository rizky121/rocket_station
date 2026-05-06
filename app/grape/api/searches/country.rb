# frozen_string_literal: true

module Api
  module Searches
    class Country
      attr_accessor :search, :search_advanced

      def initialize(search_params, search_advanced_params = {})
        @search          = search_params || ''
        @search_advanced = search_advanced_params || {}
      end

      def call
        # ::Country.generic_search(search).ransack(search_advanced).result
        ::Country.ransack(search_advanced).result
      end
    end
  end
end
