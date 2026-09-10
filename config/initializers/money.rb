# frozen_string_literal: true

MoneyRails.configure do |config|
  # To set the default currency
  config.default_currency = :idr

  # Set default bank object
  #
  # config.default_bank = Money::Bank::VariableExchange.new

  # Add exchange rates to default bank object.
  #
  # config.add_rate "USD", "CAD", 1.24515
  # config.add_rate "CAD", "USD", 0.803115

  # To handle the use of money with various currencies, you can set a primary
  # and a secondary currency.
  #
  # config.primary_currency = :idr
  # config.secondary_currency = :usd

  # If you want to use a specific currency for all money instances
  # that don't have a currency specified, you can set it here.
  #
  # config.default_currency = :idr

  # Set the default amount column postfix
  #
  # config.amount_column = { postfix: "_cents" }

  # Set the default currency column postfix
  #
  # config.currency_column = { postfix: "_currency" }

  # Register a custom currency
  #
  # config.register_currency = {
  #   priority:            1,
  #   iso_code:            "EU4",
  #   name:                "Euro",
  #   symbol:              "€",
  #   symbol_first:        true,
  #   subunit:             "Cent",
  #   subunit_to_unit:     100,
  #   thousands_separator: ".",
  #   decimal_mark:        ","
  # }

  # Set money objects' localization options from I18n locales
  #
  # config.localization_as_currencies = true

  # Set default raise_error_on_money_parsing option
  # It will be applied to monetize post-processor and to Money.from_string
  # false by default
  #
  config.raise_error_on_money_parsing = false
end
