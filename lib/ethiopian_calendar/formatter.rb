# frozen_string_literal: true

module EthiopianCalendar
  # strftime-style formatting for Ethiopian dates.
  #
  # Ethiopian date directives:
  #   %Y  year                     %C  century (year / 100)   %y  year % 100
  #   %m  month (01..13)           %d  day (01..30)           %e  day, space padded
  #   %B  month name               %b, %h  abbreviated month name
  #   %A  weekday name             %a  abbreviated weekday name
  #   %j  day of year (001..366)   %u  weekday (1..7, Monday = 1)
  #   %w  weekday (0..6, Sunday = 0)
  #   %F  %Y-%m-%d                 %D, %x  %d/%m/%Y           %v  %e-%^b-%Y
  #   %c  %a %b %e %H:%M:%S %Y     %+  %a %b %e %H:%M:%S %Z %Y    %%  literal %
  #   %R  %H:%M   %T, %X  %H:%M:%S   %r  %I:%M:%S %p
  #
  # Flags: "-" (no padding), "_" (space padding), "0" (zero padding),
  # "^" (upcase), plus an optional width, as in Ruby's strftime.
  #
  # Every other directive (%H, %M, %S, %p, %z, %Z, %s ...) is delegated to
  # the time source, so times of day are preserved when formatting a ::Time.
  # Week-number directives (%U %W %V %G %g) are therefore Gregorian.
  #
  # With clock: :ethiopian, hours follow the Ethiopian clock (see
  # EthiopianCalendar::Clock): %H and %I give 01..12, %k and %l give 1..12
  # space padded, and %p / %P give the localized period of the day
  # ("ከምሽቱ", "in the evening"). "%p %-l:%M" => "ከምሽቱ 12:30" for 18:30.
  #
  # With numerals: :geez, numeric directives are written in Ge'ez numerals
  # (without padding): "%B %-d ቀን %Y ዓ.ም." => "ታኅሣሥ ፳ ቀን ፳፻፲፱ ዓ.ም."
  class Formatter
    DIRECTIVE = /%([-_0^#]*)(\d*)([a-zA-Z%+])/
    COMPOSITES = {
      "F" => "%Y-%m-%d", "D" => "%d/%m/%Y", "x" => "%d/%m/%Y", "v" => "%e-%^b-%Y",
      "c" => "%a %b %e %H:%M:%S %Y", "+" => "%a %b %e %H:%M:%S %Z %Y",
      "R" => "%H:%M", "T" => "%H:%M:%S", "X" => "%H:%M:%S", "r" => "%I:%M:%S %p"
    }.freeze
    NUMERIC = {
      "Y" => [:year, 1], "C" => [:century, 2], "y" => [:short_year, 2], "m" => [:month, 2],
      "d" => [:day, 2], "e" => [:day, 2, " "], "j" => [:yday, 3], "u" => [:cwday, 1], "w" => [:wday, 1]
    }.freeze
    NAMES = {
      "B" => %i[month_names month], "b" => %i[abbr_month_names month], "h" => %i[abbr_month_names month],
      "A" => %i[day_names wday], "a" => %i[abbr_day_names wday]
    }.freeze
    ETHIOPIAN_HOURS = { "H" => "0", "I" => "0", "k" => " ", "l" => " " }.freeze
    NUMERALS = %i[arabic geez].freeze
    CLOCKS = %i[standard ethiopian].freeze

    def initialize(date, locale: :am, numerals: :arabic, clock: :standard, time_source: nil)
      raise ArgumentError, "numerals must be one of #{NUMERALS.inspect}" unless NUMERALS.include?(numerals)
      raise ArgumentError, "clock must be one of #{CLOCKS.inspect}" unless CLOCKS.include?(clock)

      @date = date
      @names = Locales.fetch(locale)
      @numerals = numerals
      @ethiopian_clock = clock == :ethiopian
      @time_source = time_source.is_a?(Date) || time_source.nil? ? date.to_gregorian : time_source
    end

    def format(pattern)
      pattern.to_s.gsub(DIRECTIVE) do
        flags = Regexp.last_match(1)
        width = Regexp.last_match(2)
        conversion = Regexp.last_match(3)
        directive(flags, width, conversion) || @time_source.strftime(Regexp.last_match(0))
      end
    end

    private

    def directive(flags, width, conversion)
      return "%" if conversion == "%"

      date_directive(flags, width, conversion) || (@ethiopian_clock && clock_directive(flags, width, conversion))
    end

    def date_directive(flags, width, conversion)
      if (composite = COMPOSITES[conversion])
        pad(format(composite), flags, width, " ")
      elsif (spec = NUMERIC[conversion])
        number(value(spec[0]), flags, width.empty? ? spec[1] : width.to_i, spec[2] || "0")
      elsif (spec = NAMES[conversion])
        pad(@names.fetch(spec[0])[value(spec[1])], flags, width, " ")
      end
    end

    def clock_directive(flags, width, conversion)
      if (padding = ETHIOPIAN_HOURS[conversion])
        hour = Clock.hour(@time_source)
        number(hour, flags, width.empty? ? 2 : width.to_i, padding, numerals: :arabic)
      elsif %w[p P].include?(conversion)
        pad(@names.fetch(:day_periods).fetch(Clock.period(@time_source)), flags, width, " ")
      end
    end

    def value(field)
      case field
      when :century then @date.year.div(100)
      when :short_year then @date.year % 100
      when :cwday then @date.wday.zero? ? 7 : @date.wday
      else @date.public_send(field)
      end
    end

    def number(value, flags, width, default_padding, numerals: @numerals)
      return GeezNumeral.encode(value) if numerals == :geez && value.positive?

      padding = padding_for(flags, default_padding)
      digits = value.abs.to_s
      digits = digits.rjust(width, padding) if padding
      value.negative? ? "-#{digits}" : digits
    end

    def pad(text, flags, width, default_padding)
      text = text.upcase if flags.include?("^")
      padding = padding_for(flags, default_padding)
      return text if width.empty? || padding.nil?

      text.rjust(width.to_i, padding)
    end

    def padding_for(flags, default)
      return nil if flags.include?("-")
      return " " if flags.include?("_")
      return "0" if flags.include?("0")

      default
    end
  end
end
