# frozen_string_literal: true

require 'uri'

module Validators
  class UrlValidator < ActiveModel::Validator
    include Validators::BaseValidator

    def validate(record)
      return true if url_columns(record).blank?

      url_columns(record).map { |url_column| valid_url?(record, url_column) }
      no_errors?(record)
    end

    def valid_url?(record, uri)
      url = URI.parse(record.send(uri))
      add_error(record, uri, 'Invalid URL') unless url.host
    rescue URI::InvalidURIError
      add_error(record, uri, 'Invalid URL')
    end

    def url_columns(record)
      url_column_names = %i[url]
      url_column_names.select { |url_column| record.respond_to?(url_column) }
    end
  end
end
