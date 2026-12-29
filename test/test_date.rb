# frozen_string_literal: true

require "test_helper"

class TestDate < Minitest::Test
  ED = EthiopianCalendar::Date

  # [Gregorian, Ethiopian] pairs from well-known dates.
  KNOWN = [
    [Date.new(1896, 3, 1), [1888, 6, 23]],  # Battle of Adwa, Yekatit 23
    [Date.new(2026, 3, 2), [2018, 6, 23]],  # Adwa Day today: 1900 was not a Gregorian leap year
    [Date.new(2000, 1, 1), [1992, 4, 22]],
    [Date.new(2007, 9, 12), [2000, 1, 1]],  # Ethiopian millennium
    [Date.new(2023, 9, 11), [2015, 13, 6]], # Pagume 6 of leap year 2015
    [Date.new(2023, 9, 12), [2016, 1, 1]],  # New year after a leap year
    [Date.new(2024, 9, 11), [2017, 1, 1]],
    [Date.new(2025, 9, 27), [2018, 1, 17]], # Meskel
    [Date.new(2026, 1, 7), [2018, 4, 29]],  # Genna
    [Date.new(2026, 12, 29), [2019, 4, 20]]
  ].freeze

  def test_known_dates_from_gregorian
    KNOWN.each do |gregorian, ethiopian|
      assert_equal ethiopian, ED.from_gregorian(gregorian).to_a, "for #{gregorian}"
    end
  end

  def test_known_dates_to_gregorian
    KNOWN.each do |gregorian, ethiopian|
      assert_equal gregorian, ED.new(*ethiopian).to_gregorian, "for #{ethiopian.inspect}"
    end
  end

  def test_round_trip_and_continuity_over_two_centuries
    previous = nil
    (Date.new(1900, 1, 1)..Date.new(2100, 12, 31)).each do |gregorian|
      ethiopian = ED.from_gregorian(gregorian)

      assert_equal gregorian, ethiopian.to_gregorian
      assert_equal gregorian.wday, ethiopian.wday
      assert_equal ethiopian, ED.new(*ethiopian.to_a)
      assert_equal 1, ethiopian - previous if previous
      previous = ethiopian
    end
  end

  def test_epoch
    assert_equal ED::EPOCH, ED.new(1, 1, 1).jd
    assert_equal [1, 1, 1], ED.from_jd(ED::EPOCH).to_a
    assert_equal [0, 13, 5], ED.from_jd(ED::EPOCH - 1).to_a
  end

  def test_from_time_uses_local_calendar_date
    time = Time.new(2026, 12, 29, 23, 30, 0, "+03:00") # already Dec 29 20:30 UTC

    assert_equal [2019, 4, 20], ED.from_gregorian(time).to_a
    assert_equal [2019, 4, 20], EthiopianCalendar.from_gregorian(DateTime.new(2026, 12, 29, 12)).to_a
  end

  def test_from_gregorian_rejects_other_objects
    assert_raises(ArgumentError) { ED.from_gregorian("2026-12-29") }
  end

  def test_leap_years_and_month_lengths
    assert ED.leap?(2015)
    refute ED.leap?(2016)
    assert_equal 6, ED.days_in_month(2015, 13)
    assert_equal 5, ED.days_in_month(2016, 13)
    assert_equal 30, ED.days_in_month(2016, 1)
    assert_equal 366, ED.days_in_year(2015)
    assert_equal 365, ED.days_in_year(2016)
  end

  def test_validation
    assert ED.valid?(2015, 13, 6)
    refute ED.valid?(2016, 13, 6)
    refute ED.valid?(2016, 14, 1)
    refute ED.valid?(2016, 1, 31)
    refute ED.valid?(2016, 0, 1)
    refute ED.valid?(2016, 1, "1")
    assert_raises(EthiopianCalendar::InvalidDateError) { ED.new(2016, 13, 6) }
  end

  def test_arithmetic_and_comparison
    date = ED.new(2015, 13, 5)

    assert_equal ED.new(2015, 13, 6), date + 1
    assert_equal ED.new(2016, 1, 1), date + 2
    assert_equal ED.new(2015, 12, 30), date - 5
    assert_equal ED.new(2016, 1, 1), date.next_day(2)
    assert_equal 2, ED.new(2016, 1, 1) - date
    assert_operator date, :<, ED.new(2016, 1, 1)
    assert_equal 0, date <=> Date.new(2023, 9, 10)
    assert_nil date <=> "x"
    assert_raises(TypeError) { date + 1.5 }
  end

  def test_value_semantics
    a = ED.new(2019, 4, 20)
    b = ED.from_gregorian(Date.new(2026, 12, 29))

    assert a.eql?(b)
    assert_equal 1, { a => 1, b => 1 }.size
    assert_predicate a, :frozen?
  end

  def test_accessors
    date = ED.new(2019, 4, 20)

    assert_equal 2, date.wday
    assert_equal 110, date.yday
    assert_equal 30, date.days_in_month
    assert_equal "ታኅሣሥ", date.month_name
    assert_equal "Tahsas", date.month_name(locale: :en)
    assert_equal "ማክሰኞ", date.day_name
    assert_equal "2019-04-20", date.to_s
    assert_equal "#<EthiopianCalendar::Date: 2019-04-20 (2026-12-29 Gregorian)>", date.inspect
  end

  def test_today
    assert_equal ED.from_gregorian(Date.today), ED.today
  end
end
