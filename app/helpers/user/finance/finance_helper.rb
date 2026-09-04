# frozen_string_literal: true

module User::Finance::FinanceHelper
  ACCOUNT_TYPE_ICONS = {
    'bank' => 'account_balance',
    'e_wallet' => 'phone_android',
    'credit_card' => 'credit_card',
    'investment' => 'trending_up',
    'loan' => 'payments',
    'cash' => 'wallet'
  }.freeze

  CURRENCY_OPTIONS = [
    ['IDR - Indonesian Rupiah', 'IDR'],
    ['USD - US Dollar', 'USD'],
    ['SGD - Singapore Dollar', 'SGD']
  ].freeze

  COLOR_SWATCHES = [
    { name: 'Royal Blue', hex: '#2563EB' },
    { name: 'Emerald Green', hex: '#10B981' },
    { name: 'Purple Violet', hex: '#8B5CF6' },
    { name: 'Amber Orange', hex: '#F59E0B' },
    { name: 'Crimson Red', hex: '#EF4444' },
    { name: 'Pink Rose', hex: '#EC4899' },
    { name: 'Cyan Teal', hex: '#06B6D4' },
    { name: 'Slate Dark', hex: '#475569' }
  ].freeze

  INVESTMENT_TYPE_COLORS = {
    'stock' => '#2563EB',
    'stocks' => '#2563EB',
    'mutual_fund' => '#06B6D4',
    'mutual_funds' => '#06B6D4',
    'crypto' => '#F59E0B',
    'bonds' => '#10B981',
    'gold' => '#EAB308',
    'real_estate' => '#8B5CF6',
    'p2p' => '#EC4899',
    'p2p_lending' => '#EC4899',
    'other' => '#64748B'
  }.freeze

  INSURANCE_TYPE_COLORS = {
    'health' => '#10B981',
    'life' => '#2563EB',
    'vehicle' => '#F59E0B',
    'property' => '#8B5CF6',
    'disability' => '#EC4899',
    'travel' => '#06B6D4',
    'other' => '#64748B'
  }.freeze

  INVESTMENT_ASSET_CLASSES = [
    { key: 'stocks', label: 'Stocks (Saham)', icon: 'trending_up', color: '#2563EB' },
    { key: 'crypto', label: 'Crypto', icon: 'currency_bitcoin', color: '#F59E0B' },
    { key: 'mutual_funds', label: 'Mutual Funds', icon: 'pie_chart', color: '#06B6D4' },
    { key: 'gold', label: 'Gold (Emas)', icon: 'diamond', color: '#EAB308' },
    { key: 'bonds', label: 'Bonds / SBN', icon: 'account_balance', color: '#10B981' },
    { key: 'p2p_lending', label: 'P2P Lending', icon: 'handshake', color: '#EC4899' },
    { key: 'real_estate', label: 'Property / RE', icon: 'home_work', color: '#8B5CF6' },
    { key: 'other', label: 'Other Asset', icon: 'category', color: '#64748B' }
  ].freeze

  FA_ICONS = [
    { label: 'Account Balance (Bank)', class: 'account_balance' },
    { label: 'Account Balance Wallet', class: 'account_balance_wallet' },
    { label: 'Credit Card', class: 'credit_card' },
    { label: 'Phone Android (E-Wallet)', class: 'phone_android' },
    { label: 'Trending Up (Investment)', class: 'trending_up' },
    { label: 'Payments (Cash / Loan)', class: 'payments' },
    { label: 'Savings / Piggy Bank', class: 'savings' },
    { label: 'Diamond (Valuables / Gold)', class: 'diamond' },
    { label: 'Home Work (Real Estate)', class: 'home_work' },
    { label: 'Shopping Bag (Retail)', class: 'shopping_bag' },
    { label: 'Restaurant (Dining)', class: 'restaurant' },
    { label: 'Local Hospital (Health)', class: 'local_hospital' },
    { label: 'Flight (Travel)', class: 'flight' },
    { label: 'Directions Car (Vehicle)', class: 'directions_car' },
    { label: 'School (Education)', class: 'school' },
    { label: 'Theaters (Entertainment)', class: 'theaters' },
    { label: 'Lightbulb (Utilities)', class: 'lightbulb' },
    { label: 'Receipt (Bills / Tax)', class: 'receipt_long' },
    { label: 'Verified User (Insurance)', class: 'verified_user' },
    { label: 'Handshake (P2P / Business)', class: 'handshake' },
    { label: 'Attach Money (Income)', class: 'attach_money' },
    { label: 'Category (Other)', class: 'category' }
  ].freeze

  def ft_account_icon(account)
    return account.icon if account.respond_to?(:icon) && account.icon.present?

    type = account.respond_to?(:account_type) ? account.account_type.to_s : account.to_s
    ACCOUNT_TYPE_ICONS.fetch(type, 'category')
  end

  def ft_account_color(object)
    return object.color if object.respond_to?(:color) && object.color.present?

    '#2563EB'
  end

  def ft_options_for_enum(enum_hash_or_keys, value_as_integer: false, custom_labels: {})
    case enum_hash_or_keys
    when Hash
      enum_hash_or_keys.map do |k, v|
        [custom_labels[k] || custom_labels[k.to_sym] || k.titleize, value_as_integer ? v : k]
      end
    when Array
      enum_hash_or_keys.map do |k|
        [custom_labels[k] || custom_labels[k.to_sym] || k.to_s.titleize, k.to_s]
      end
    else
      []
    end
  end

  def ft_currency_options
    CURRENCY_OPTIONS
  end

  def ft_tax_year_options(past_years: 5, future_years: 1)
    current_y = Date.current.year
    ((current_y - past_years)..(current_y + future_years)).to_a.reverse.map { |y| [y, y] }
  end

  def ft_loan_direction_options(value_as_integer: false)
    if value_as_integer
      [['I Borrowed (Debt)', 0], ['I Lent (Receivable)', 1]]
    else
      [['I Borrowed (Debt)', 'received'], ['I Lent (Receivable)', 'given']]
    end
  end

  def ft_color_swatches
    COLOR_SWATCHES
  end

  def ft_investment_asset_classes
    INVESTMENT_ASSET_CLASSES
  end

  def ft_fa_icons
    FA_ICONS
  end

  def ft_investment_type_color(type)
    INVESTMENT_TYPE_COLORS.fetch(type.to_s, '#64748B')
  end

  def ft_insurance_type_color(type)
    INSURANCE_TYPE_COLORS.fetch(type.to_s, '#64748B')
  end

  def ft_record_type_pill_class(record)
    case record&.record_type.to_s
    when 'income' then 'ft-pill-growth'
    when 'expense' then 'ft-pill-risk'
    when 'transfer' then 'ft-pill-primary'
    else 'ft-pill-neutral'
    end
  end

  def ft_record_amount_color(record)
    case record&.record_type.to_s
    when 'income' then 'var(--ft-growth)'
    when 'expense' then 'var(--ft-risk)'
    when 'transfer' then 'var(--ft-primary)'
    else 'var(--ft-text-primary)'
    end
  end

  def ft_record_inflow?(record, account)
    return false unless record && account

    record.income? || (record.transfer? && record.transfer_to_account_id == account.id)
  end

  def ft_planning_bar_color(planning, progress_pct)
    if planning&.income?
      progress_pct >= 100 ? 'var(--ft-growth)' : 'var(--ft-primary)'
    elsif progress_pct > 100
      'var(--ft-risk)'
    elsif progress_pct >= 85
      'var(--ft-warning)'
    else
      'var(--ft-growth)'
    end
  end

  def ft_saving_status_pill_class(saving_or_status)
    status = saving_or_status.respond_to?(:status) ? saving_or_status.status.to_s : saving_or_status.to_s
    case status
    when 'active' then 'ft-pill-primary'
    when 'completed' then 'ft-pill-growth'
    else 'ft-pill-neutral'
    end
  end

  def ft_tax_status_pill_class(tax_or_status)
    status = tax_or_status.respond_to?(:status) ? tax_or_status.status.to_s : tax_or_status.to_s
    case status
    when 'paid' then 'ft-pill-growth'
    when 'filed' then 'ft-pill-primary'
    when 'overdue' then 'ft-pill-risk'
    else 'ft-pill-neutral'
    end
  end

  def ft_loan_status_pill_class(loan_or_status)
    status = loan_or_status.respond_to?(:status) ? loan_or_status.status.to_s : loan_or_status.to_s
    case status
    when 'active' then 'ft-pill-primary'
    when 'repaid' then 'ft-pill-growth'
    when 'defaulted' then 'ft-pill-risk'
    else 'ft-pill-neutral'
    end
  end

  def ft_insurance_status_pill_class(insurance_or_status)
    status = insurance_or_status.respond_to?(:status) ? insurance_or_status.status.to_s : insurance_or_status.to_s
    case status
    when 'active' then 'ft-pill-growth'
    when 'cancelled', 'lapsed' then 'ft-pill-risk'
    else 'ft-pill-neutral'
    end
  end

  def ft_investment_tx_pill_class(tx_or_type)
    type = tx_or_type.respond_to?(:transaction_type) ? tx_or_type.transaction_type.to_s : tx_or_type.to_s
    case type
    when 'buy' then 'ft-pill-primary'
    when 'sell' then 'ft-pill-risk'
    when 'dividend' then 'ft-pill-growth'
    else 'ft-pill-neutral'
    end
  end

  def ft_loan_direction_pill_class(loan)
    loan&.received? ? 'ft-pill-risk' : 'ft-pill-growth'
  end

  def ft_loan_direction_color(loan)
    loan.nil? || loan.received? ? 'var(--ft-risk)' : 'var(--ft-growth)'
  end

  def ft_gain_loss_color(amount_or_cents)
    cents = amount_or_cents.respond_to?(:cents) ? amount_or_cents.cents : amount_or_cents.to_i
    cents >= 0 ? 'var(--ft-growth)' : 'var(--ft-risk)'
  end

  # Safe wrapper around finance_amounts_masked? — no `defined?` guard needed
  def ft_amounts_masked?
    respond_to?(:finance_amounts_masked?) ? finance_amounts_masked? : false
  end
end
