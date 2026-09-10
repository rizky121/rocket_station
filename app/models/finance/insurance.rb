# frozen_string_literal: true

module Finance
  class Insurance < ApplicationRecord
    include AASM
    include AttachmentUploader::Attachment(:documents)

    acts_as_paranoid
    has_paper_trail

    monetize :coverage_amount_cents, allow_nil: true
    monetize :premium_amount_cents, allow_nil: true

    belongs_to :user

    enum :insurance_type, { life: 0, health: 1, vehicle: 2, property: 3, education: 4, other: 5 }
    enum :premium_period, { monthly: 0, quarterly: 1, semi_annual: 2, annual: 3 }
    enum :status, { active: 0, expired: 1, cancelled: 2, claimed: 3 }

    aasm column: :status, enum: true do
      state :active, initial: true
      state :expired, :cancelled, :claimed

      event :expire do
        transitions from: :active, to: :expired
      end

      event :claim do
        transitions from: :active, to: :claimed
      end

      event :cancel do
        transitions from: :active, to: :cancelled
      end
    end

    validates :name, presence: true
    validates :provider, presence: true
    validates :insurance_type, presence: true
    validates :user_id, presence: true

    def self.ransackable_attributes(_auth_object = nil)
      %w[beneficiary coverage_amount_cents created_at currency deleted_at ends_at id insurance_type name
         next_payment_at notes policy_number premium_amount_cents premium_period provider starts_at status
         updated_at user_id]
    end

    def self.ransackable_associations(_auth_object = nil)
      %w[user]
    end
  end
end
