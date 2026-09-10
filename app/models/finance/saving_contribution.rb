# frozen_string_literal: true

module Finance
  class SavingContribution < ApplicationRecord
    monetize :amount_cents, allow_nil: true

    belongs_to :saving, class_name: 'Finance::Saving'

    validates :amount, presence: true
    validates :contributed_at, presence: true

    after_create :update_saving_current_amount
    after_destroy :update_saving_current_amount

    private

    def update_saving_current_amount
      saving.update(current_amount_cents: saving.saving_contributions.sum(:amount_cents))
    end
  end
end

# == Schema Information
#
# Table name: finance_saving_contributions
#
#  id             :uuid             not null, primary key
#  saving_id      :uuid             not null
#  amount_cents   :decimal(15, 2)
#  contributed_at :date
#  notes          :text
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_finance_saving_contributions_on_saving_id  (saving_id)
#
