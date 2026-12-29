# frozen_string_literal: true

module EthiopianCalendar
  # Converts positive integers to Ge'ez (Ethiopic) numerals.
  #
  #   EthiopianCalendar::GeezNumeral.encode(2019) # => "፳፻፲፱"
  #
  # The system has no zero. Digits are grouped in pairs from the right; each
  # pair is written with the ones (፩–፱) and tens (፲–፺) signs and followed,
  # alternately, by ፻ (hundred) and ፼ (ten thousand).
  module GeezNumeral
    ONES = ["", "፩", "፪", "፫", "፬", "፭", "፮", "፯", "፰", "፱"].freeze
    TENS = ["", "፲", "፳", "፴", "፵", "፶", "፷", "፸", "፹", "፺"].freeze
    HUNDRED = "፻"
    TEN_THOUSAND = "፼"

    module_function

    def encode(number)
      unless number.is_a?(Integer) && number.positive?
        raise ArgumentError, "Ge'ez numerals represent positive integers only, got #{number.inspect}"
      end

      groups = number.digits(100) # least significant pair first
      out = +""
      groups.each_index.reverse_each do |position|
        out << encode_group(groups, position, leading: out.empty?)
      end
      out
    end

    def encode_group(groups, position, leading:)
      value = groups[position]
      return pair(value) if position.zero?

      if position.odd?
        return "" if value.zero?

        (value == 1 ? "" : pair(value)) + HUNDRED
      else
        # Always written, even for an empty pair, because a higher pair is
        # present (1_000_000 is ፻፼, "a hundred ten-thousands"). A leading
        # one is implied: 10_000 is ፼, but 1_010_000 is ፻፩፼.
        (value == 1 && leading ? "" : pair(value)) + TEN_THOUSAND
      end
    end

    def pair(value)
      TENS[value / 10] + ONES[value % 10]
    end

    private_class_method :encode_group, :pair
  end
end
