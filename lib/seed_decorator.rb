# frozen_string_literal: true

class SeedDecorator
  class << self
    def devider(text = '', devider_char = '-')
      puts text.ljust(107, devider_char)
    end

    def right_border(text = '')
      puts "#{text.ljust(105, ' ')} |"
    end

    def whitespace
      puts "\n\n\n"
    end

    def record_inspector(record)
      texts = record.attributes.inspect.scan(/.{1,105}/)
      texts.map { |txt| right_border(txt) }
      right_border
      devider
      whitespace
    end

    def load_seed(seed_name)
      puts "\n====> Loading #{seed_name} data"
    end

    def seed_loaded(seed_name)
      puts "\n====> #{seed_name} data Loaded"
    end
  end
end
