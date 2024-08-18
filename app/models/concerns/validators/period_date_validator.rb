# frozen_string_literal: true

module Validators
  class PeriodDateValidator < ActiveModel::Validator
    include Validators::BaseValidator

    def validate(record)
      periods_date_available?(record)
      no_errors?(record)
    end

    def periods_date_available?(record)
      return true if record.start_period.present? && record.end_period.present?

      record.errors.add(
        :base,
        I18n.t('validations.period_date.field_cannot_blank', field_name: I18n.t('global.periods'))
      )
    end
  end
end
