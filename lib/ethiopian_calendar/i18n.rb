# frozen_string_literal: true

require "i18n"
require "ethiopian_calendar"

module EthiopianCalendar
  # Opt-in integration with the i18n gem (and therefore Rails' `l` helper).
  #
  #   # config/initializers/ethiopian_calendar.rb
  #   require "ethiopian_calendar/i18n"
  #   EthiopianCalendar::I18n.enable!(:am)
  #
  #   I18n.with_locale(:am) { I18n.l(Date.new(2026, 12, 29), format: :long) }
  #   # => "ታኅሣሥ 20፣ 2019" with a "%B %-d፣ %Y" long format
  #
  # With enable!(am: { clock: :ethiopian }), times use the Ethiopian clock:
  # a "%p %-l:%M" time format renders 18:30 as "ከምሽቱ 12:30".
  #
  # Formats are still looked up from your locale files (date.formats.* and
  # time.formats.*), but month and weekday names come from this gem, so the
  # Gregorian date.month_names / date.day_names entries are not used for the
  # enabled locales.
  module I18n
    DEFAULTS = { names: nil, numerals: :arabic, clock: :standard }.freeze
    @locales = {}

    class << self
      # Enables Ethiopian dates for the given I18n locales. Each I18n locale
      # can be mapped to a names locale, numeral system and clock:
      #
      #   enable!(:am)                                   # names from :am
      #   enable!(:am, :"am-ET")                         # several locales
      #   enable!(am: { clock: :ethiopian })             # Ethiopian clock for times
      #   enable!(ti: { names: :ti, numerals: :geez })   # custom mapping
      def enable!(*locales, **mapped)
        entries = locales.to_h { |locale| [locale.to_sym, defaults(locale)] }
        mapped.each { |locale, options| entries[locale.to_sym] = defaults(locale).merge(options) }
        entries.each_value { |options| validate!(options) } # nothing is enabled if any entry is invalid

        @locales = @locales.merge(entries)
        ::I18n::Backend::Base.prepend(Backend) unless ::I18n::Backend::Base <= Backend
        self
      end

      def disable!(*locales)
        locales.empty? ? @locales.clear : locales.each { |locale| @locales.delete(locale.to_sym) }
        self
      end

      def options_for(locale)
        @locales[locale.to_sym]
      end

      private

      # Fail at boot rather than on the first localized date.
      def validate!(options)
        unknown = options.keys - DEFAULTS.keys
        raise ArgumentError, "unknown options: #{unknown.join(", ")}" if unknown.any?

        Locales.fetch(options[:names])
        unless Formatter::NUMERALS.include?(options[:numerals])
          raise ArgumentError, "unknown numerals #{options[:numerals].inspect}"
        end
        return if Formatter::CLOCKS.include?(options[:clock])

        raise ArgumentError, "unknown clock #{options[:clock].inspect}"
      end

      def defaults(locale)
        DEFAULTS.merge(names: locale.to_sym)
      end
    end

    # Prepended to I18n::Backend::Base; mirrors its #localize but formats
    # with EthiopianCalendar.strftime for enabled locales.
    module Backend
      def localize(locale, object, format = :default, options = {})
        settings = EthiopianCalendar::I18n.options_for(locale)
        return super unless settings && ethiopian_localizable?(object)

        if format.is_a?(Symbol)
          type = object.respond_to?(:sec) ? "time" : "date"
          options = options.merge(raise: true, object: object, locale: locale)
          format = ::I18n.t(:"#{type}.formats.#{format}", **options)
        end

        EthiopianCalendar.strftime(object, format, locale: settings[:names], numerals: settings[:numerals],
                                                   clock: settings[:clock])
      end

      private

      def ethiopian_localizable?(object)
        object.is_a?(EthiopianCalendar::Date) ||
          (object.respond_to?(:strftime) && %i[year month day].all? { |m| object.respond_to?(m) })
      end
    end
  end
end
