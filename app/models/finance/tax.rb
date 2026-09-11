# == Schema Information
#
# Table name: finance_taxes
#
#  id                   :string           not null, primary key
#  created_at           :datetime         not null
#  currency             :string           default("IDR")
#  deductions_cents     :decimal(15, 2)
#  deleted_at           :datetime
#  documents_data       :text
#  due_at               :date
#  filed_at             :date
#  gross_income_cents   :decimal(15, 2)
#  notes                :text
#  refund_amount_cents  :decimal(15, 2)
#  status               :integer          default(0)
#  tax_amount_cents     :decimal(15, 2)
#  tax_paid_cents       :decimal(15, 2)
#  tax_rate             :decimal(8, 4)
#  tax_type             :integer
#  tax_year             :integer
#  taxable_income_cents :decimal(15, 2)
#  updated_at           :datetime         not null
#  user_id              :integer          not null
#

# frozen_string_literal: true

module Finance
  class Tax < ApplicationRecord
    include AASM
    include AttachmentUploader::Attachment(:documents)

    acts_as_paranoid
    has_paper_trail

    monetize :gross_income_cents, allow_nil: true
    monetize :deductions_cents, allow_nil: true
    monetize :taxable_income_cents, allow_nil: true
    monetize :tax_amount_cents, allow_nil: true
    monetize :tax_paid_cents, allow_nil: true
    monetize :refund_amount_cents, allow_nil: true

    belongs_to :user

    enum :tax_type, { income_tax: 0, vat: 1, property_tax: 2, other: 3 }
    enum :status, { draft: 0, filed: 1, paid: 2, refunded: 3, overdue: 4 }

    aasm column: :status, enum: true do
      state :draft, initial: true
      state :filed, :paid, :refunded, :overdue

      event :file do
        transitions from: :draft, to: :filed
      end

      event :pay do
        transitions from: %i[draft filed overdue], to: :paid
      end

      event :refund do
        transitions from: :paid, to: :refunded
      end

      event :mark_overdue do
        transitions from: %i[draft filed], to: :overdue
      end
    end

    validates :tax_year, presence: true
    validates :tax_type, presence: true
    validates :user_id, presence: true

    before_save :compute_taxable_income

    def self.ransackable_attributes(_auth_object = nil)
      %w[created_at currency deductions_cents deleted_at due_at filed_at gross_income_cents id notes
         refund_amount_cents status tax_amount_cents tax_paid_cents tax_rate tax_type tax_year
         taxable_income_cents updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[user]
    end

    private

    def compute_taxable_income
      self.taxable_income = (gross_income || Money.new(0)) - (deductions || Money.new(0))
    end
  end
end
