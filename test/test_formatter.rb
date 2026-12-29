# frozen_string_literal: true

require "test_helper"

class TestFormatter < Minitest::Test
  DATE = EthiopianCalendar::Date.new(2019, 4, 2) # Gregorian 2026-12-11, a Friday

  def test_amharic_names
    assert_equal "ዓርብ፣ ታኅሣሥ 2፣ 2019", DATE.strftime("%A፣ %B %-d፣ %Y")
    assert_equal "ዓርብ ታኅሣ 02", DATE.strftime("%a %b %d")
  end

  def test_english_names
    assert_equal "Friday, Tahsas 2, 2019", DATE.strftime("%A, %B %-d, %Y", locale: :en)
    assert_equal "FRI TAH", DATE.strftime("%^a %^b", locale: :en)
  end

  def test_numeric_directives_and_flags
    assert_equal "2019-04-02", DATE.strftime
    assert_equal "02/04/2019", DATE.strftime("%D")
    assert_equal "4 04  4 2", DATE.strftime("%-m %m %_2m %-d")
    assert_equal " 2|092|5|5|20|19", DATE.strftime("%e|%j|%u|%w|%C|%y")
    assert_equal "100%", DATE.strftime("100%%")
    assert_equal "Pag", EthiopianCalendar::Date.new(2015, 13, 6).strftime("%b", locale: :en)
  end

  def test_sunday_is_seven_for_u
    sunday = EthiopianCalendar::Date.from_gregorian(Date.new(2026, 12, 13))

    assert_equal "7 0", sunday.strftime("%u %w")
  end

  def test_geez_numerals
    assert_equal "ታኅሣሥ ፪ ቀን ፳፻፲፱ ዓ.ም.", DATE.strftime("%B %-d ቀን %Y ዓ.ም.", numerals: :geez)
    assert_raises(ArgumentError) { DATE.strftime("%Y", numerals: :roman) }
  end

  def test_time_directives_come_from_the_time_source
    time = Time.new(2026, 12, 11, 18, 5, 9, "+03:00")

    assert_equal "ዓርብ፣ ታኅሣ 2፣ 2019 · 18:05", EthiopianCalendar.strftime(time, "%a፣ %b %-d፣ %Y · %H:%M")
    assert_equal "06:05 PM +0300", EthiopianCalendar.strftime(time, "%I:%M %p %z")
    assert_equal "Fri Tah  2 18:05:09 2019", EthiopianCalendar.strftime(time, "%c", locale: :en)
  end

  def test_plain_dates_have_midnight_time
    assert_equal "2019-04-02 00:00", EthiopianCalendar.strftime(Date.new(2026, 12, 11), "%F %H:%M")
    assert_equal "00:00", DATE.strftime("%H:%M")
  end

  def test_custom_locale
    EthiopianCalendar::Locales.register(:test_custom, month_names: [nil, *Array.new(13) { |i| "M#{i + 1}" }])

    assert_equal "M4 ዓርብ", DATE.strftime("%B %A", locale: :test_custom)
    assert_raises(ArgumentError) { DATE.strftime("%B", locale: :nope) }
    assert_raises(ArgumentError) { EthiopianCalendar::Locales.register(:bad, months: []) }
  end
end
