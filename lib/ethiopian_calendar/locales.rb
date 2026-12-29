# frozen_string_literal: true

module EthiopianCalendar
  # Month and weekday names, keyed by locale.
  #
  # Months are indexed 1..13 (index 0 is nil, matching Ruby's Date::MONTHNAMES).
  # Weekdays are indexed 0..6 starting on Sunday, matching Date#wday.
  #
  # Register additional locales with EthiopianCalendar::Locales.register.
  module Locales
    BUILT_IN = {
      am: {
        month_names: [nil, "መስከረም", "ጥቅምት", "ኅዳር", "ታኅሣሥ", "ጥር", "የካቲት", "መጋቢት",
                      "ሚያዝያ", "ግንቦት", "ሰኔ", "ሐምሌ", "ነሐሴ", "ጳጉሜ"],
        abbr_month_names: [nil, "መስከ", "ጥቅም", "ኅዳር", "ታኅሣ", "ጥር", "የካቲ", "መጋቢ",
                           "ሚያዝ", "ግንቦ", "ሰኔ", "ሐምሌ", "ነሐሴ", "ጳጉሜ"],
        day_names: %w[እሑድ ሰኞ ማክሰኞ ረቡዕ ሐሙስ ዓርብ ቅዳሜ],
        abbr_day_names: %w[እሑድ ሰኞ ማክሰ ረቡዕ ሐሙስ ዓርብ ቅዳሜ],
        day_periods: { night: "ከሌሊቱ", morning: "ከጠዋቱ", afternoon: "ከቀኑ", evening: "ከምሽቱ" }
      },
      en: {
        month_names: [nil, "Meskerem", "Tikimt", "Hidar", "Tahsas", "Tir", "Yekatit", "Megabit",
                      "Miyazya", "Ginbot", "Sene", "Hamle", "Nehase", "Pagume"],
        abbr_month_names: [nil, "Mes", "Tik", "Hid", "Tah", "Tir", "Yek", "Meg",
                           "Miy", "Gin", "Sen", "Ham", "Neh", "Pag"],
        day_names: %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday],
        abbr_day_names: %w[Sun Mon Tue Wed Thu Fri Sat],
        day_periods: { night: "at night", morning: "in the morning", afternoon: "in the afternoon",
                       evening: "in the evening" }
      }
    }.freeze

    KEYS = %i[month_names abbr_month_names day_names abbr_day_names day_periods].freeze

    @registry = BUILT_IN.dup

    class << self
      # Registers (or replaces) a locale. Any key that is left out falls back
      # to the given +fallback+ locale (Amharic by default).
      #
      #   EthiopianCalendar::Locales.register(:ti, month_names: [nil, "መስከረም", ...])
      def register(locale, fallback: :am, **names)
        unknown = names.keys - KEYS
        raise ArgumentError, "unknown name keys: #{unknown.join(", ")}" if unknown.any?

        base = fetch(fallback)
        @registry = @registry.merge(locale.to_sym => base.merge(names).freeze)
      end

      def fetch(locale)
        @registry.fetch(locale.to_sym) do
          raise ArgumentError, "unknown locale #{locale.inspect}; available: #{available.join(", ")}"
        end
      end

      def available
        @registry.keys
      end
    end
  end
end
