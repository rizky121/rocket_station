# frozen_string_literal: true

module Api
  module Searches
    class City
      attr_accessor :search, :search_advanced

      def initialize(search_params, search_advanced_params = {})
        @search          = search_params || ''
        @search_advanced = search_advanced_params || {}
      end

      def call
        # ::City.generic_search(search).ransack(search_advanced).result
        ::City.ransack(search_advanced).result
      end
    end
  end
end
