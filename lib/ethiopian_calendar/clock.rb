# frozen_string_literal: true

module EthiopianCalendar
  # The Ethiopian 12-hour clock, which starts counting at dawn (06:00)
  # instead of midnight: 07:00 is 1 o'clock, noon is 6, 18:00 is 12 and
  # midnight is 6 again.
  #
  #   time = Time.new(2026, 12, 29, 18, 30)
  #   EthiopianCalendar::Clock.hour(time)   # => 12
  #   EthiopianCalendar::Clock.period(time) # => :evening
  #
  # Periods follow everyday usage, in six-hour blocks:
  #   :night (00–06), :morning (06–12), :afternoon (12–18), :evening (18–24).
  #
  # Calendar dates still change at midnight, as in civil usage.
  module Clock
    PERIODS = %i[night morning afternoon evening].freeze

    module_function

    # Ethiopian hour, 1..12.
    def hour(time)
      hour = (hour_of_day(time) - 6) % 12
      hour.zero? ? 12 : hour
    end

    def period(time)
      PERIODS[hour_of_day(time) / 6]
    end

    # Plain dates count as midnight.
    def hour_of_day(time)
      time.respond_to?(:hour) ? time.hour : 0
    end
  end
end
