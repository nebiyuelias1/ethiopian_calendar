# frozen_string_literal: true

require "test_helper"

class TestClock < Minitest::Test
  # Gregorian hour => [Ethiopian hour, period]
  HOURS = {
    0 => [6, :night], 1 => [7, :night], 5 => [11, :night],
    6 => [12, :morning], 7 => [1, :morning], 11 => [5, :morning],
    12 => [6, :afternoon], 13 => [7, :afternoon], 17 => [11, :afternoon],
    18 => [12, :evening], 19 => [1, :evening], 23 => [5, :evening]
  }.freeze

  def test_hour_and_period
    HOURS.each do |hour, (ethiopian_hour, period)|
      time = Time.new(2026, 12, 29, hour, 59)

      assert_equal ethiopian_hour, EthiopianCalendar::Clock.hour(time), "hour for #{hour}:59"
      assert_equal period, EthiopianCalendar::Clock.period(time), "period for #{hour}:59"
    end
  end

  def test_plain_dates_are_midnight
    assert_equal 6, EthiopianCalendar::Clock.hour(Date.new(2026, 12, 29))
    assert_equal :night, EthiopianCalendar::Clock.period(Date.new(2026, 12, 29))
  end

  def test_formatting_on_the_ethiopian_clock
    evening = Time.new(2026, 12, 29, 18, 30, 5)
    morning = Time.new(2026, 12, 29, 7, 5)

    assert_equal "ከምሽቱ 12:30", EthiopianCalendar.strftime(evening, "%p %-l:%M", clock: :ethiopian)
    assert_equal "12:30", EthiopianCalendar.strftime(evening, "%H:%M", clock: :ethiopian)
    assert_equal "ከጠዋቱ 1:05", EthiopianCalendar.strftime(morning, "%p %-I:%M", clock: :ethiopian)
    assert_equal "01:05 / 1:05 / 01:05:00",
                 EthiopianCalendar.strftime(morning, "%H:%M / %k:%M / %T", clock: :ethiopian).squeeze(" ")
    assert_equal "12:30:05 ከምሽቱ", EthiopianCalendar.strftime(evening, "%r", clock: :ethiopian)
  end

  def test_english_periods
    evening = Time.new(2026, 12, 29, 18, 30)

    assert_equal "12:30 in the evening",
                 EthiopianCalendar.strftime(evening, "%-l:%M %p", locale: :en, clock: :ethiopian)
    assert_equal "IN THE EVENING", EthiopianCalendar.strftime(evening, "%^p", locale: :en, clock: :ethiopian)
  end

  def test_full_amharic_datetime
    time = Time.new(2026, 12, 29, 14, 0)

    assert_equal "ማክሰኞ፣ ታኅሣሥ 20፣ 2019 ከቀኑ 8:00 ሰዓት",
                 EthiopianCalendar.strftime(time, "%A፣ %B %-d፣ %Y %p %-l:%M ሰዓት", clock: :ethiopian)
  end

  def test_hours_stay_arabic_with_geez_numerals
    time = Time.new(2026, 12, 29, 18, 30)

    assert_equal "፳ ከምሽቱ 12:30", EthiopianCalendar.strftime(time, "%-d %p %-l:%M", clock: :ethiopian, numerals: :geez)
  end

  def test_standard_clock_is_the_default
    time = Time.new(2026, 12, 29, 18, 30)

    assert_equal "18:30 PM 06", EthiopianCalendar.strftime(time, "%H:%M %p %I")
    assert_raises(ArgumentError) { EthiopianCalendar.strftime(time, "%H", clock: :martian) }
  end

  def test_ethiopian_date_objects_are_midnight
    assert_equal "ከሌሊቱ 6:00", EthiopianCalendar::Date.new(2019, 4, 20).strftime("%p %-l:%M", clock: :ethiopian)
  end
end
