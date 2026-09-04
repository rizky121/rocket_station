# frozen_string_literal: true

module Finance
  class DebtPositionService
    def self.call(active_loans_scope)
      borrowed = calculate_direction_outstanding(active_loans_scope, :received)
      lent = calculate_direction_outstanding(active_loans_scope, :given)

      {
        total_borrowed_outstanding: borrowed,
        total_lent_outstanding: lent,
        net_debt_position: lent - borrowed
      }
    end

    def self.calculate_direction_outstanding(scope, direction)
      scoped = scope.where(loan_direction: direction)
      principal = scoped.sum(:principal_amount_cents)
      paid = scoped.sum(:total_paid_cents)
      Money.new([principal - paid, 0].max)
    end
  end
end
