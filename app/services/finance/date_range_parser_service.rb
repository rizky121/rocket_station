# frozen_string_literal: true

module Finance
  class DateRangeParserService
    def self.call(range_param = nil, preset = nil)
      new(range_param, preset).call
    end

    def initialize(range_param = nil, preset = nil)
      @range_param = range_param
      @preset = preset
    end

    def call
      return [Time.zone.at(0), 10.years.from_now, 'All Time'] if @preset == 'all'
      return parse_explicit_range if @range_param.present?

      parse_preset_or_default
    end

    private

    def parse_explicit_range
      parts = @range_param.to_s.split(' to ')
      case parts.size
      when 2
        start_d = safe_date_parse(parts[0])
        end_d   = safe_date_parse(parts[1])
        if start_d && end_d
          return [start_d.beginning_of_day, end_d.end_of_day,
                  "#{start_d.strftime('%Y-%m-%d')} to #{end_d.strftime('%Y-%m-%d')}"]
        end
      when 1
        single_d = safe_date_parse(parts[0])
        if single_d
          return [single_d.beginning_of_day, single_d.end_of_day,
                  "#{single_d.strftime('%Y-%m-%d')} to #{single_d.strftime('%Y-%m-%d')}"]
        end
      end
      parse_preset_or_default
    end

    def parse_preset_or_default
      case @preset
      when 'today'
        t = Date.current
        [t.beginning_of_day, t.end_of_day, "#{t.strftime('%Y-%m-%d')} to #{t.strftime('%Y-%m-%d')}"]
      when 'this_week'
        w = Date.current
        [w.beginning_of_week.beginning_of_day, w.end_of_week.end_of_day,
         "#{w.beginning_of_week.strftime('%Y-%m-%d')} to #{w.end_of_week.strftime('%Y-%m-%d')}"]
      when 'last_month', 'past_month'
        m = 1.month.ago.to_date
        [m.beginning_of_month.beginning_of_day, m.end_of_month.end_of_day,
         "#{m.beginning_of_month.strftime('%Y-%m-%d')} to #{m.end_of_month.strftime('%Y-%m-%d')}"]
      when 'this_year'
        y = Date.current
        [y.beginning_of_year.beginning_of_day, y.end_of_year.end_of_day,
         "#{y.beginning_of_year.strftime('%Y-%m-%d')} to #{y.end_of_year.strftime('%Y-%m-%d')}"]
      else
        start_d = Date.current.beginning_of_month
        end_d = Date.current.end_of_month
        [start_d.beginning_of_day, end_d.end_of_day,
         "#{start_d.strftime('%Y-%m-%d')} to #{end_d.strftime('%Y-%m-%d')}"]
      end
    end

    def safe_date_parse(str)
      Date.parse(str.to_s.strip)
    rescue ArgumentError, TypeError
      nil
    end
  end
end
