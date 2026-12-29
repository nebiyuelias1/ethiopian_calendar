# frozen_string_literal: true

require "test_helper"

class TestGeezNumeral < Minitest::Test
  CASES = {
    1 => "፩", 9 => "፱", 10 => "፲", 11 => "፲፩", 20 => "፳", 99 => "፺፱",
    100 => "፻", 101 => "፻፩", 123 => "፻፳፫", 200 => "፪፻", 1000 => "፲፻",
    1888 => "፲፰፻፹፰", 2019 => "፳፻፲፱", 9999 => "፺፱፻፺፱",
    10_000 => "፼", 10_100 => "፼፻", 12_345 => "፼፳፫፻፵፭", 100_000 => "፲፼",
    1_000_000 => "፻፼", 1_010_000 => "፻፩፼", 100_000_000 => "፼፼", 123_456_789 => "፼፳፫፻፵፭፼፷፯፻፹፱"
  }.freeze

  def test_encode
    CASES.each { |number, geez| assert_equal geez, EthiopianCalendar::GeezNumeral.encode(number), "for #{number}" }
  end

  def test_rejects_non_positive_numbers
    [0, -1, 1.5, "1"].each do |value|
      assert_raises(ArgumentError) { EthiopianCalendar::GeezNumeral.encode(value) }
    end
  end
end
