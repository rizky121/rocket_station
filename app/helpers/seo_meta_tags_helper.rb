# frozen_string_literal: true

module SeoMetaTagsHelper
  DEFAULT_APP_NAME = 'Rocket Station'
  FINANCE_APP_NAME = 'FinTrack 360'
  FINANCE_TAGLINE = 'Wealth Management'

  FINANCE_PAGE_TITLES = {
    'dashboards' => 'Dashboard Overview',
    'records' => 'Transactions Ledger',
    'accounts' => 'Accounts & Wallets',
    'plannings' => 'Budget Planning & Envelopes',
    'investments' => 'Investment Portfolio',
    'investment_transactions' => 'Investment Transactions',
    'savings' => 'Savings Goals & Piggy Banks',
    'saving_contributions' => 'Saving Contributions',
    'loans' => 'Debt & Loan Tracker',
    'loan_payments' => 'Loan Payments',
    'insurances' => 'Insurance Policies & Protection',
    'taxes' => 'Tax Records & Deductions',
    'reports' => 'Financial Analytics & Reports',
    'record_templates' => 'Transaction Templates'
  }.freeze

  FINANCE_DESCRIPTIONS = {
    'dashboards' => [
      'Comprehensive financial overview, net worth tracking,',
      'monthly budget compliance, and wealth management analytics on FinTrack 360.'
    ].join(' '),
    'records' => [
      'Track daily income, expenses, and account transfers',
      'with detailed financial transaction ledger on FinTrack 360.'
    ].join(' '),
    'accounts' => [
      'Manage bank accounts, e-wallets, credit cards,',
      'and cash balances in one centralized dashboard on FinTrack 360.'
    ].join(' '),
    'plannings' => [
      'Plan and monitor monthly budget envelopes,',
      'track spending limits, and optimize savings compliance on FinTrack 360.'
    ].join(' '),
    'investments' => [
      'Monitor multi-asset investment portfolio, stocks,',
      'crypto, mutual funds, and real-time capital valuation on FinTrack 360.'
    ].join(' '),
    'investment_transactions' => [
      'Track buy, sell, and dividend transactions across',
      'investment assets on FinTrack 360.'
    ].join(' '),
    'savings' => [
      'Set up target savings goals, monitor progressive contributions,',
      'and track emergency fund readiness on FinTrack 360.'
    ].join(' '),
    'saving_contributions' => [
      'Log and track deposits into target savings vaults on FinTrack 360.'
    ].join(' '),
    'loans' => [
      'Manage debts, personal loans, mortgages,',
      'repayment schedules, and interest obligations with FinTrack 360.'
    ].join(' '),
    'loan_payments' => [
      'Record loan installment payments and track principal amortization on FinTrack 360.'
    ].join(' '),
    'insurances' => [
      'Track life, health, vehicle, and property insurance policies,',
      'coverage limits, and premium schedules on FinTrack 360.'
    ].join(' '),
    'taxes' => [
      'Organize annual tax records, deductible expenses,',
      'withholding receipts, and fiscal filings on FinTrack 360.'
    ].join(' '),
    'reports' => [
      'Generate in-depth cashflow analytics, net worth trends,',
      'and annual financial performance reports on FinTrack 360.'
    ].join(' '),
    'record_templates' => [
      'Speed up routine recurring entries with customizable',
      'transaction templates on FinTrack 360.'
    ].join(' ')
  }.freeze

  DEFAULT_FINANCE_DESCRIPTION = [
    'Personal wealth management, budgeting, investment tracking,',
    'and financial analytics on FinTrack 360.'
  ].join(' ')
  DEFAULT_APP_DESCRIPTION = 'Rocket Station — modular workspace and operations management platform.'

  FINANCE_KEYWORDS = [
    'finance, wealth management, personal finance, budget planning,',
    'investment tracker, transaction ledger, FinTrack 360'
  ].join(' ')
  DEFAULT_KEYWORDS = 'Rocket Station, workspace, finance, productivity'

  # Search Engine Optimization (SEO) [Start]

  def build_card_meta_tags
    {
      title: seo_card_meta_tag_title,
      description: seo_meta_tag_description,
      image: main_image_meta_tags,
      image_src: seo_meta_tag_image,
      keywords: seo_card_meta_tag_category,
      og: og_card_meta_tags,
      twitter: twitter_card_meta_tags
    }
  end

  def build_meta_tags
    {
      title: seo_meta_tag_title,
      description: seo_meta_tag_description,
      keywords: seo_meta_tag_category,
      og: og_meta_tags,
      twitter: twitter_meta_tags
    }
  end

  def og_card_meta_tags
    {
      title: seo_card_meta_tag_title,
      description: seo_meta_tag_description,
      image: seo_meta_tag_image_properties,
      url: seo_meta_tag_url,
      site_name: seo_brand_name,
      type: content_for?(:og_type) ? content_for(:og_type) : 'website'
    }
  end

  def og_meta_tags
    {
      title: seo_meta_tag_title,
      description: seo_meta_tag_description,
      image: seo_meta_tag_image_properties,
      url: seo_meta_tag_url,
      site_name: seo_brand_name,
      type: content_for?(:og_type) ? content_for(:og_type) : 'website'
    }
  end

  def main_image_meta_tags
    {
      _: seo_meta_tag_image,
      width: 300,
      height: 200,
      itemprop: 'image'
    }
  end

  def twitter_card_meta_tags
    {
      title: seo_card_meta_tag_title,
      description: seo_meta_tag_description,
      site: seo_meta_tag_url,
      creator: ENV.fetch('TWITTER_HANDLE', '@rocketstation'),
      card: 'summary',
      image: main_image_meta_tags
    }
  end

  def twitter_meta_tags
    {
      title: seo_meta_tag_title,
      description: seo_meta_tag_description,
      image: seo_meta_tag_image,
      site: seo_meta_tag_url,
      creator: ENV.fetch('TWITTER_HANDLE', '@rocketstation'),
      card: 'summary'
    }
  end

  def seo_brand_name
    finance_module? ? FINANCE_APP_NAME : DEFAULT_APP_NAME
  end

  def seo_full_brand_title
    finance_module? ? "#{FINANCE_APP_NAME} | #{FINANCE_TAGLINE}" : DEFAULT_APP_NAME
  end

  def seo_page_title
    return content_for(:page) if content_for?(:page)
    return FINANCE_PAGE_TITLES[controller_name] if finance_module? && FINANCE_PAGE_TITLES.key?(controller_name)

    controller_name.to_s.titleize
  end

  def seo_card_meta_tag_title
    "#{seo_page_title} | #{seo_full_brand_title}"
  end

  def seo_card_meta_tag_category
    seo_meta_tag_category
  end

  def seo_meta_tag_title
    page = seo_page_title
    brand = seo_brand_name

    return "#{page} | #{brand}" unless content_for?(:title)

    "#{content_for(:title)} | #{page} | #{brand}"
  end

  def seo_meta_tag_description
    return content_for(:description) if content_for?(:description)

    if finance_module?
      FINANCE_DESCRIPTIONS.fetch(controller_name, DEFAULT_FINANCE_DESCRIPTION)
    else
      DEFAULT_APP_DESCRIPTION
    end
  end

  def seo_meta_tag_category
    return content_for(:category) if content_for?(:category)

    finance_module? ? FINANCE_KEYWORDS : DEFAULT_KEYWORDS
  end

  def seo_meta_tag_url
    return default_web_url unless content_for?(:url)

    content_for(:url)
  end

  def seo_meta_tag_image
    return unless content_for?(:image)

    image_url = URI.parse(content_for(:image))
    return sanitize_text(content_for(:image)) if image_url.host

    sanitize_text("#{default_web_url}#{content_for(:image)}")
  rescue URI::InvalidURIError
    sanitize_text("#{default_web_url}#{content_for(:image)}")
  end

  def seo_meta_tag_image_properties
    image_type = seo_meta_tag_image.to_s.split('.').last
    return {} unless image_type.present?

    {
      _: seo_meta_tag_image,
      url: seo_meta_tag_image,
      type: "image/#{image_type}",
      width: 300,
      height: 200
    }
  end

  def finance_module?
    return true if respond_to?(:controller_path) && controller_path.to_s.include?('finance')
    return true if respond_to?(:controller_name) && controller_name.to_s.include?('finance')

    false
  end

  # Search Engine Optimization (SEO) [End]
end
