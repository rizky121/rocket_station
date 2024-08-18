# frozen_string_literal: true

module Modules
  module OrderableResource
    extend ActiveSupport::Concern

    included do
      class << self
        def database_connect?
          ActiveRecord::Base.connection && ActiveRecord::Base.connection&.data_source_exists?(table_name)
        rescue StandardError
          false
        end
      end

      if database_connect?
        if column_names.include?('name')
          scope :order_by_name_asc, -> { order(name: :asc) }
          scope :order_by_name_desc, -> { order(name: :desc) }
        elsif column_names.include?('title')
          scope :order_by_title_asc, -> { order(title: :asc) }
          scope :order_by_title_desc, -> { order(title: :desc) }
        end

        scope :newest, lambda { |limit = nil|
          return order(id: :desc) if limit.blank?

          order(id: :desc).limit(limit)
        }

        scope :oldest, lambda { |limit = nil|
          return order(id: :asc) if limit.blank?

          order(id: :asc).limit(limit)
        }
      end
    end
  end
end
