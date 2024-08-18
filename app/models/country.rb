# frozen_string_literal: true

class Country < Location
  attr_accessor :country_data

  LANGUAGES = %w[English Indonesian].freeze
  LANGUAGES_CODES = { English: :en, Indonesian: :id }.freeze
  LOCALES = { English: :en, Indonesian: :id }.freeze

  has_many :states, dependent: :nullify, foreign_key: :parent_id
  has_many :users,  dependent: :nullify

  has_many :cities, through: :states

  def currency
    ISO3166::Country[code.downcase]&.currency_code
  end

  class << self
    def currencies
      currencies_data = []

      all.each do |country|
        currencies_data << country.currency if country.currency.present?
      end

      currencies_data
    end
  end
end

# == Schema Information
#
# Table name: locations
#
#  id         :bigint           not null, primary key
#  code       :string
#  deleted_at :datetime
#  name       :string
#  type       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  parent_id  :bigint
#
# Indexes
#
#  index_locations_on_deleted_at  (deleted_at)
#  index_locations_on_parent_id   (parent_id)
#
