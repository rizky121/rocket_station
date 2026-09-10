# frozen_string_literal: true

module Finance
  class StarterKitService
    def self.generate_for(user)
      # Create standard budget envelopes
      [
        { name: 'Food & Beverage', category: :food_beverage, amount: 3_500_000 },
        { name: 'Transportation & Commute', category: :transportation, amount: 1_500_000 },
        { name: 'Housing & Rent', category: :housing, amount: 4_500_000 },
        { name: 'Utilities & Bills', category: :utilities, amount: 1_200_000 },
        { name: 'Entertainment & Hobbies', category: :entertainment, amount: 1_000_000 }
      ].each do |plan|
        user.finance_plannings.find_or_create_by!(
          name: plan[:name],
          record_type: :expense,
          expense_category: plan[:category]
        ) do |p|
          p.planned_amount_cents = plan[:amount] * 100
          p.starts_at = Date.current.beginning_of_month
          p.ends_at = Date.current.end_of_month
          p.period_type = :monthly
          p.status = :active
        end
      end

      # Create standard recurring templates
      primary_account = user.finance_accounts.first
      [
        { name: 'Monthly Office / Home Internet', amount: 450_000, category: :utilities, type: :expense,
          freq: :monthly, day: 5 },
        { name: 'Spotify / Netflix Subscription', amount: 180_000, category: :subscription, type: :expense,
          freq: :monthly, day: 10 },
        { name: 'Base Monthly Salary', amount: 15_000_000, category: :salary, type: :income, freq: :monthly, day: 25 }
      ].each do |tpl|
        user.finance_record_templates.find_or_create_by!(
          name: tpl[:name]
        ) do |t|
          t.account = primary_account
          t.record_type = tpl[:type]
          if tpl[:type] == :expense
            t.expense_category = tpl[:category]
          else
            t.income_category = tpl[:category]
          end
          t.amount_cents = tpl[:amount] * 100
          t.recurring = true
          t.recurrence_type = tpl[:freq]
          t.recurrence_day = tpl[:day]
        end
      end
    end
  end
end
