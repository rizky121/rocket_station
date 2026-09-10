# frozen_string_literal: true

module Api
  module Representers
    class User < (defined?(::RboxAPI::Representers::Base) ? ::RboxAPI::Representers::Base : Grape::Entity)
      expose :id
      expose :first_name
      expose :last_name
      expose :username
      expose :email
      expose :gender
      expose :address
      expose :postcode
      expose :contact_no
      expose :date_of_birth
      expose :status
      expose :about
      expose :preferences
      expose :country
      expose :state
      expose :city
      expose :visibility
      expose :created_at
      expose :updated_at

      def country
        excepted_fields = %i[created_at updated_at]
        Location.represent(object.country, root: false, except: excepted_fields)
      end

      def state
        excepted_fields = %i[created_at updated_at]
        Location.represent(object.state, root: false, except: excepted_fields)
      end

      def city
        excepted_fields = %i[created_at updated_at]
        Location.represent(object.city, root: false, except: excepted_fields)
      end
    end
  end
end
