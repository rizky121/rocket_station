# frozen_string_literal: true

module Asset
  class TotalValuationService
    def self.call(user, asset_class: nil)
      items = user.asset_items
      items = items.where(asset_class: asset_class) if asset_class.present?

      total_cents = items.sum(:current_value_cents)
      Money.new(total_cents, 'IDR')
    end
  end
end
