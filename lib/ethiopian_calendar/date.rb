# frozen_string_literal: true

module EthiopianCalendar
  # An immutable date in the Ethiopian calendar (Amete Mihret era).
  #
  # The Ethiopian year has twelve months of 30 days followed by a thirteenth
  # month, Pagume, of 5 days (6 in a leap year). Every fourth year is a leap
  # year: those with year % 4 == 3, which precede the Gregorian leap year.
  #
  #   date = EthiopianCalendar::Date.new(2019, 4, 20)
  #   date.to_gregorian            # => #<Date: 2026-12-29>
  #   date.strftime("%A፣ %B %-d፣ %Y") # => "ማክሰኞ፣ ታኅሣሥ 20፣ 2019"
  class Date
    include Comparable

    # Julian Day Number of Meskerem 1, 1 E.C. (August 29, 8 A.D. Julian).
    EPOCH = 1_724_221
    MONTHS_IN_YEAR = 13
    PAGUME = 13

    attr_reader :year, :month, :day, :jd

    class << self
      def from_jd(jd)
        raise ArgumentError, "jd must be an Integer, got #{jd.inspect}" unless jd.is_a?(Integer)

        # Calendrical Calculations (Reingold & Dershowitz), ethiopic-from-fixed.
        year = ((4 * (jd - EPOCH)) + 1463).div(1461)
        month = ((jd - start_of_year(year)) / 30) + 1
        day = jd - start_of_year(year) - (30 * (month - 1)) + 1
        new(year, month, day)
      end

      # Accepts ::Date, ::DateTime, ::Time, ActiveSupport::TimeWithZone, or
      # anything responding to #year, #month and #day. Times are converted
      # using their own (local) calendar date, not UTC.
      def from_gregorian(object)
        return from_jd(object.jd) if object.is_a?(::Date)

        unless %i[year month day].all? { |m| object.respond_to?(m) }
          raise ArgumentError, "cannot convert #{object.inspect} to an Ethiopian date"
        end

        from_jd(::Date.new(object.year, object.month, object.day).jd)
      end

      def today
        from_gregorian(::Date.today)
      end

      def valid?(year, month, day)
        [year, month, day].all?(Integer) &&
          month.between?(1, MONTHS_IN_YEAR) &&
          day.between?(1, days_in_month(year, month))
      end

      def leap?(year)
        year % 4 == 3
      end

      def days_in_month(year, month)
        return 30 unless month == PAGUME

        leap?(year) ? 6 : 5
      end

      # Julian Day Number of Meskerem 1 of +year+.
      def start_of_year(year)
        EPOCH + (365 * (year - 1)) + year.div(4)
      end

      def days_in_year(year)
        leap?(year) ? 366 : 365
      end
    end

    def initialize(year, month, day)
      unless self.class.valid?(year, month, day)
        raise InvalidDateError, "invalid Ethiopian date: #{[year, month, day].inspect}"
      end

      @year = year
      @month = month
      @day = day
      @jd = self.class.start_of_year(year) + (30 * (month - 1)) + (day - 1)
      freeze
    end

    def to_gregorian(start = ::Date::ITALY)
      ::Date.jd(jd, start)
    end
    alias to_date to_gregorian

    # 0 = Sunday ... 6 = Saturday, as in ::Date#wday.
    def wday
      (jd + 1) % 7
    end

    # 1..366
    def yday
      (30 * (month - 1)) + day
    end

    def leap?
      self.class.leap?(year)
    end

    def days_in_month
      self.class.days_in_month(year, month)
    end

    def month_name(locale: :am)
      Locales.fetch(locale)[:month_names][month]
    end

    def day_name(locale: :am)
      Locales.fetch(locale)[:day_names][wday]
    end

    def +(other)
      raise TypeError, "expected Integer days, got #{other.class}" unless other.is_a?(Integer)

      self.class.from_jd(jd + other)
    end

    # Subtracting an Integer returns a new date; subtracting a date returns
    # the number of days between them.
    def -(other)
      case other
      when Integer then self + -other
      when Date, ::Date then jd - other.jd
      else raise TypeError, "expected Integer or date, got #{other.class}"
      end
    end

    def next_day(count = 1) = self + count
    def prev_day(count = 1) = self - count

    def <=>(other)
      case other
      when Date, ::Date then jd <=> other.jd
      end
    end

    def eql?(other)
      other.is_a?(Date) && jd == other.jd
    end

    def hash
      [self.class, jd].hash
    end

    def strftime(format = "%F", locale: :am, numerals: :arabic, clock: :standard)
      Formatter.new(self, locale: locale, numerals: numerals, clock: clock).format(format)
    end

    def to_a
      [year, month, day]
    end

    # ISO 8601-style "YYYY-MM-DD" in the Ethiopian calendar.
    def to_s
      format("%04d-%02d-%02d", year, month, day)
    end

    def inspect
      "#<#{self.class.name}: #{self} (#{to_gregorian.iso8601} Gregorian)>"
    end
  end
end
