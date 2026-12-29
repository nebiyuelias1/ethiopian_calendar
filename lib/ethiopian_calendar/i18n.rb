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
  # Formats are still looked up from your locale files (date.formats.* and
  # time.formats.*), but month and weekday names come from this gem, so the
  # Gregorian date.month_names / date.day_names entries are not used for the
  # enabled locales.
  module I18n
    @locales = {}

    class << self
      # Enables Ethiopian dates for the given I18n locales. Each I18n locale
      # can be mapped to a names locale and numeral system:
      #
      #   enable!(:am)                                  # names from :am
      #   enable!(:am, :"am-ET")                        # several locales
      #   enable!(ti: { names: :ti, numerals: :geez })  # custom mapping
      def enable!(*locales, **mapped)
        locales.each { |locale| @locales[locale.to_sym] = { names: locale.to_sym, numerals: :arabic } }
        mapped.each do |locale, options|
          @locales[locale.to_sym] = { names: locale.to_sym, numerals: :arabic }.merge(options)
        end
        ::I18n::Backend::Base.prepend(Backend) unless ::I18n::Backend::Base <= Backend
        @locales.each_value { |options| Locales.fetch(options[:names]) } # fail fast on typos
        self
      end

      def disable!(*locales)
        locales.empty? ? @locales.clear : locales.each { |locale| @locales.delete(locale.to_sym) }
        self
      end

      def options_for(locale)
        @locales[locale.to_sym]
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

        EthiopianCalendar.strftime(object, format, locale: settings[:names], numerals: settings[:numerals])
      end

      private

      def ethiopian_localizable?(object)
        object.is_a?(EthiopianCalendar::Date) ||
          (object.respond_to?(:strftime) && %i[year month day].all? { |m| object.respond_to?(m) })
      end
    end
  end
end
