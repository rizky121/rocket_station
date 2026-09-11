# frozen_string_literal: true

module Asset
  class Valuation < ApplicationRecord
    has_paper_trail

    belongs_to :item, class_name: 'Asset::Item'

    monetize :amount_cents, with_model_currency: :currency, allow_nil: true

    enum :valuation_method,
         { purchase_price: 0, market_estimate: 1, appraisal: 2, insurance_value: 3, depreciated: 4, manual: 5 }

    validates :amount_cents, presence: true
    validates :valued_at, presence: true

    def currency
      'IDR'
    end
  end
end
