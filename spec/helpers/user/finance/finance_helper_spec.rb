# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::Finance::FinanceHelper, type: :helper do
  # -----------------------------------------------------------------------
  # ft_account_icon(account)
  # -----------------------------------------------------------------------
  describe '#ft_account_icon' do
    subject(:icon) { helper.ft_account_icon(account) }

    context 'when account has a custom icon set' do
      let(:account) { build(:finance_account, icon: 'star', account_type: 'bank') }

      it 'returns the custom icon, ignoring account_type' do
        expect(icon).to eq('star')
      end
    end

    context 'when account has no custom icon' do
      {
        'bank' => 'account_balance',
        'e_wallet' => 'phone_android',
        'credit_card' => 'credit_card',
        'investment' => 'trending_up',
        'loan' => 'payments',
        'cash' => 'wallet'
      }.each do |type, expected_icon|
        context "and account_type is '#{type}'" do
          let(:account) { build(:finance_account, icon: nil, account_type: type) }

          it "returns '#{expected_icon}'" do
            expect(icon).to eq(expected_icon)
          end
        end
      end

      context 'and account_type is unknown' do
        let(:account) { build(:finance_account, icon: nil, account_type: 'other') }

        it "returns the default 'category' icon" do
          expect(icon).to eq('category')
        end
      end
    end

    context 'when account is nil' do
      let(:account) { nil }

      it "returns the default 'category' icon without raising" do
        expect(icon).to eq('category')
      end
    end
  end

  # -----------------------------------------------------------------------
  # ft_account_color(object)
  # -----------------------------------------------------------------------
  describe '#ft_account_color' do
    subject(:color) { helper.ft_account_color(object) }

    context 'when object has a color set' do
      let(:object) { build(:finance_account, color: '#FF5733') }

      it 'returns the set color' do
        expect(color).to eq('#FF5733')
      end
    end

    context 'when object color is blank' do
      let(:object) { build(:finance_account, color: nil) }

      it 'returns the default blue color' do
        expect(color).to eq('#2563EB')
      end
    end

    context 'when object is nil' do
      let(:object) { nil }

      it 'returns the default blue color without raising' do
        expect(color).to eq('#2563EB')
      end
    end
  end

  # -----------------------------------------------------------------------
  # ft_options_for_enum
  # -----------------------------------------------------------------------
  describe '#ft_options_for_enum' do
    let(:enum_hash) { { 'draft' => 0, 'filed' => 1, 'paid' => 2 } }
    let(:enum_keys) { %w[draft filed paid] }

    it 'maps enum hash to titleized strings by default' do
      expect(helper.ft_options_for_enum(enum_hash)).to eq([
                                                            %w[Draft draft],
                                                            %w[Filed filed],
                                                            %w[Paid paid]
                                                          ])
    end

    it 'maps enum hash with integer values when value_as_integer is true' do
      expect(helper.ft_options_for_enum(enum_hash, value_as_integer: true)).to eq([
                                                                                    ['Draft', 0],
                                                                                    ['Filed', 1],
                                                                                    ['Paid', 2]
                                                                                  ])
    end

    it 'maps array of keys to titleized pairs' do
      expect(helper.ft_options_for_enum(enum_keys)).to eq([
                                                            %w[Draft draft],
                                                            %w[Filed filed],
                                                            %w[Paid paid]
                                                          ])
    end

    it 'applies custom labels when provided' do
      result = helper.ft_options_for_enum(enum_hash, custom_labels: { 'filed' => 'Submitted SPT' })
      expect(result).to include(['Submitted SPT', 'filed'])
    end

    it 'returns empty array when given nil or invalid collection' do
      expect(helper.ft_options_for_enum(nil)).to eq([])
    end
  end

  # -----------------------------------------------------------------------
  # ft_currency_options & ft_tax_year_options & ft_loan_direction_options
  # -----------------------------------------------------------------------
  describe '#ft_currency_options' do
    it 'returns standard currency options' do
      expect(helper.ft_currency_options).to include(['IDR - Indonesian Rupiah', 'IDR'])
    end
  end

  describe '#ft_tax_year_options' do
    it 'returns descending tax years' do
      years = helper.ft_tax_year_options(past_years: 2, future_years: 1)
      current = Date.current.year
      expect(years).to eq([
                            [current + 1, current + 1],
                            [current, current],
                            [current - 1, current - 1],
                            [current - 2, current - 2]
                          ])
    end
  end

  describe '#ft_loan_direction_options' do
    it 'returns friendly labels with string values by default' do
      expect(helper.ft_loan_direction_options).to eq([
                                                       ['I Borrowed (Debt)', 'received'],
                                                       ['I Lent (Receivable)', 'given']
                                                     ])
    end

    it 'returns friendly labels with integer values when value_as_integer is true' do
      expect(helper.ft_loan_direction_options(value_as_integer: true)).to eq([
                                                                               ['I Borrowed (Debt)', 0],
                                                                               ['I Lent (Receivable)', 1]
                                                                             ])
    end
  end

  # -----------------------------------------------------------------------
  # Theme and Asset Class Helpers
  # -----------------------------------------------------------------------
  describe '#ft_color_swatches and #ft_investment_asset_classes and #ft_fa_icons' do
    it 'returns color swatches array' do
      expect(helper.ft_color_swatches).to be_an(Array)
      expect(helper.ft_color_swatches.first).to have_key(:hex)
    end

    it 'returns investment asset classes array' do
      expect(helper.ft_investment_asset_classes).to be_an(Array)
      expect(helper.ft_investment_asset_classes.first).to have_key(:key)
    end

    it 'returns fontawesome icon catalog' do
      expect(helper.ft_fa_icons).to be_an(Array)
      expect(helper.ft_fa_icons.first).to have_key(:class)
    end
  end

  describe '#ft_investment_type_color and #ft_insurance_type_color' do
    it 'returns corresponding color for investment types' do
      expect(helper.ft_investment_type_color('stock')).to eq('#2563EB')
      expect(helper.ft_investment_type_color('crypto')).to eq('#F59E0B')
      expect(helper.ft_investment_type_color('unknown')).to eq('#64748B')
    end

    it 'returns corresponding color for insurance types' do
      expect(helper.ft_insurance_type_color('health')).to eq('#10B981')
      expect(helper.ft_insurance_type_color('life')).to eq('#2563EB')
      expect(helper.ft_insurance_type_color('unknown')).to eq('#64748B')
    end
  end

  # -----------------------------------------------------------------------
  # ft_record_type_pill_class(record)
  # -----------------------------------------------------------------------
  describe '#ft_record_type_pill_class' do
    subject(:pill) { helper.ft_record_type_pill_class(record) }

    context 'when record is income' do
      let(:record) { build(:finance_record, :income) }

      it { is_expected.to eq('ft-pill-growth') }
    end

    context 'when record is expense' do
      let(:record) { build(:finance_record, :expense) }

      it { is_expected.to eq('ft-pill-risk') }
    end

    context 'when record is transfer' do
      let(:record) { build(:finance_record, :transfer) }

      it { is_expected.to eq('ft-pill-primary') }
    end

    context 'when record is nil or unknown' do
      let(:record) { nil }

      it { is_expected.to eq('ft-pill-neutral') }
    end
  end

  # -----------------------------------------------------------------------
  # ft_record_amount_color(record)
  # -----------------------------------------------------------------------
  describe '#ft_record_amount_color' do
    subject(:color) { helper.ft_record_amount_color(record) }

    context 'when record is expense' do
      let(:record) { build(:finance_record, :expense) }

      it { is_expected.to eq('var(--ft-risk)') }
    end

    context 'when record is income' do
      let(:record) { build(:finance_record, :income) }

      it { is_expected.to eq('var(--ft-growth)') }
    end

    context 'when record is transfer' do
      let(:record) { build(:finance_record, :transfer) }

      it { is_expected.to eq('var(--ft-primary)') }
    end

    context 'when record is nil or unknown' do
      let(:record) { nil }

      it { is_expected.to eq('var(--ft-text-primary)') }
    end
  end

  # -----------------------------------------------------------------------
  # ft_record_inflow?(record, account)
  # -----------------------------------------------------------------------
  describe '#ft_record_inflow?' do
    let(:account) { create(:finance_account) }
    let(:other_account) { create(:finance_account) }

    subject(:inflow) { helper.ft_record_inflow?(record, account) }

    context 'when record is income' do
      let(:record) { build(:finance_record, :income, account: account) }

      it { is_expected.to be true }
    end

    context 'when record is expense' do
      let(:record) { build(:finance_record, :expense, account: account) }

      it { is_expected.to be false }
    end

    context 'when record is a transfer TO the given account' do
      let(:record) do
        build(:finance_record, :transfer,
              account: other_account,
              transfer_to_account: account,
              transfer_to_account_id: account.id)
      end

      it { is_expected.to be true }
    end

    context 'when record is a transfer FROM the given account (outflow)' do
      let(:record) do
        build(:finance_record, :transfer,
              account: account,
              transfer_to_account: other_account,
              transfer_to_account_id: other_account.id)
      end

      it { is_expected.to be false }
    end
  end

  # -----------------------------------------------------------------------
  # ft_planning_bar_color(planning, progress_pct)
  # -----------------------------------------------------------------------
  describe '#ft_planning_bar_color' do
    subject(:bar_color) { helper.ft_planning_bar_color(planning, progress_pct) }

    context 'when planning is income type' do
      let(:planning) { build(:finance_planning, record_type: :income) }

      context 'and progress >= 100%' do
        let(:progress_pct) { 100 }

        it { is_expected.to eq('var(--ft-growth)') }
      end

      context 'and progress < 100%' do
        let(:progress_pct) { 75 }

        it { is_expected.to eq('var(--ft-primary)') }
      end
    end

    context 'when planning is expense type' do
      let(:planning) { build(:finance_planning, record_type: :expense) }

      context 'and progress >= 100% (over budget)' do
        let(:progress_pct) { 105 }

        it { is_expected.to eq('var(--ft-risk)') }
      end

      context 'and progress is 80–99% (near limit)' do
        let(:progress_pct) { 85 }

        it { is_expected.to eq('var(--ft-warning)') }
      end

      context 'and progress < 80% (safe)' do
        let(:progress_pct) { 50 }

        it { is_expected.to eq('var(--ft-growth)') }
      end
    end
  end

  # -----------------------------------------------------------------------
  # Status Pill Helpers (Tax, Loan, Insurance, Investment Transaction, Saving)
  # -----------------------------------------------------------------------
  describe 'Status pill helpers' do
    describe '#ft_tax_status_pill_class' do
      it 'returns correct pill classes for tax statuses' do
        expect(helper.ft_tax_status_pill_class('paid')).to eq('ft-pill-growth')
        expect(helper.ft_tax_status_pill_class('filed')).to eq('ft-pill-primary')
        expect(helper.ft_tax_status_pill_class('overdue')).to eq('ft-pill-risk')
        expect(helper.ft_tax_status_pill_class('draft')).to eq('ft-pill-neutral')
        expect(helper.ft_tax_status_pill_class(nil)).to eq('ft-pill-neutral')
      end
    end

    describe '#ft_loan_status_pill_class' do
      it 'returns correct pill classes for loan statuses' do
        expect(helper.ft_loan_status_pill_class('active')).to eq('ft-pill-primary')
        expect(helper.ft_loan_status_pill_class('repaid')).to eq('ft-pill-growth')
        expect(helper.ft_loan_status_pill_class('defaulted')).to eq('ft-pill-risk')
        expect(helper.ft_loan_status_pill_class('draft')).to eq('ft-pill-neutral')
      end
    end

    describe '#ft_insurance_status_pill_class' do
      it 'returns correct pill classes for insurance statuses' do
        expect(helper.ft_insurance_status_pill_class('active')).to eq('ft-pill-growth')
        expect(helper.ft_insurance_status_pill_class('expired')).to eq('ft-pill-neutral')
        expect(helper.ft_insurance_status_pill_class('cancelled')).to eq('ft-pill-risk')
      end
    end

    describe '#ft_investment_tx_pill_class' do
      it 'returns correct pill classes for trade types' do
        expect(helper.ft_investment_tx_pill_class('buy')).to eq('ft-pill-primary')
        expect(helper.ft_investment_tx_pill_class('sell')).to eq('ft-pill-risk')
        expect(helper.ft_investment_tx_pill_class('dividend')).to eq('ft-pill-growth')
        expect(helper.ft_investment_tx_pill_class('other')).to eq('ft-pill-neutral')
      end
    end

    describe '#ft_saving_status_pill_class' do
      it 'returns correct pill classes for saving statuses' do
        expect(helper.ft_saving_status_pill_class('completed')).to eq('ft-pill-growth')
        expect(helper.ft_saving_status_pill_class('paused')).to eq('ft-pill-neutral')
        expect(helper.ft_saving_status_pill_class('active')).to eq('ft-pill-primary')
      end
    end
  end

  # -----------------------------------------------------------------------
  # Direction & Gain/Loss Helpers
  # -----------------------------------------------------------------------
  describe 'Direction and Gain/Loss style helpers' do
    let(:received_loan) { build(:finance_loan, loan_direction: :received) }
    let(:given_loan) { build(:finance_loan, loan_direction: :given) }

    describe '#ft_loan_direction_pill_class' do
      it 'returns ft-pill-risk for debt/received loans' do
        expect(helper.ft_loan_direction_pill_class(received_loan)).to eq('ft-pill-risk')
      end

      it 'returns ft-pill-growth for receivable/given loans' do
        expect(helper.ft_loan_direction_pill_class(given_loan)).to eq('ft-pill-growth')
      end
    end

    describe '#ft_loan_direction_color' do
      it 'returns risk color for received and growth for given' do
        expect(helper.ft_loan_direction_color(received_loan)).to eq('var(--ft-risk)')
        expect(helper.ft_loan_direction_color(given_loan)).to eq('var(--ft-growth)')
      end
    end

    describe '#ft_gain_loss_color' do
      it 'returns growth for non-negative amounts and risk for negative' do
        expect(helper.ft_gain_loss_color(Money.new(100))).to eq('var(--ft-growth)')
        expect(helper.ft_gain_loss_color(Money.new(0))).to eq('var(--ft-growth)')
        expect(helper.ft_gain_loss_color(Money.new(-100))).to eq('var(--ft-risk)')
      end
    end
  end

  # -----------------------------------------------------------------------
  # ft_amounts_masked?
  # -----------------------------------------------------------------------
  describe '#ft_amounts_masked?' do
    subject(:masked) { helper.ft_amounts_masked? }

    context 'when finance_amounts_masked? is not defined on the helper context' do
      it 'returns false safely without raising NameError' do
        expect { masked }.not_to raise_error
        expect(masked).to be false
      end
    end

    context 'when finance_amounts_masked? is defined and returns true' do
      before do
        helper.define_singleton_method(:finance_amounts_masked?) { true }
      end

      it { is_expected.to be true }
    end

    context 'when finance_amounts_masked? is defined and returns false' do
      before do
        helper.define_singleton_method(:finance_amounts_masked?) { false }
      end

      it { is_expected.to be false }
    end
  end
end
