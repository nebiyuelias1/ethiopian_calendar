# frozen_string_literal: true

require "test_helper"
require "ethiopian_calendar/i18n"

class TestI18n < Minitest::Test
  def setup
    I18n.backend = I18n::Backend::Simple.new
    I18n.available_locales = %i[en am]
    I18n.backend.store_translations(:am, date: { formats: { default: "%d/%m/%Y", long: "%B %-d፣ %Y" } },
                                         time: { formats: { default: "%a፣ %b %-d፣ %Y · %H:%M" } })
    I18n.backend.store_translations(:en, date: { formats: { default: "%Y-%m-%d" } })
    EthiopianCalendar::I18n.enable!(:am)
  end

  def teardown
    EthiopianCalendar::I18n.disable!
  end

  def test_enabled_locale_uses_ethiopian_calendar
    date = Date.new(2026, 12, 29)

    assert_equal "ታኅሣሥ 20፣ 2019", I18n.l(date, format: :long, locale: :am)
    assert_equal "20/04/2019", I18n.l(date, locale: :am)
    assert_equal "ማክሰ፣ ታኅሣ 20፣ 2019 · 18:30", I18n.l(Time.new(2026, 12, 29, 18, 30), locale: :am)
    assert_equal "20 ታኅሣሥ", I18n.l(date, format: "%-d %B", locale: :am)
  end

  def test_other_locales_are_untouched
    assert_equal "2026-12-29", I18n.l(Date.new(2026, 12, 29), locale: :en)
  end

  def test_missing_format_still_raises
    assert_raises(I18n::MissingTranslationData) { I18n.l(Date.new(2026, 12, 29), format: :nope, locale: :am) }
  end

  def test_geez_mapping_and_ethiopian_date_objects
    EthiopianCalendar::I18n.enable!(am: { numerals: :geez })

    assert_equal "ታኅሣሥ ፳፣ ፳፻፲፱", I18n.l(EthiopianCalendar::Date.new(2019, 4, 20), format: :long, locale: :am)
  end

  def test_ethiopian_clock
    EthiopianCalendar::I18n.enable!(am: { clock: :ethiopian })
    I18n.backend.store_translations(:am, time: { formats: { club_read: "%a፣ %b %-d፣ %Y · %p %-l:%M" } })

    assert_equal "ማክሰ፣ ታኅሣ 20፣ 2019 · ከምሽቱ 12:30",
                 I18n.l(Time.new(2026, 12, 29, 18, 30), format: :club_read, locale: :am)
  end

  def test_invalid_options_fail_fast
    assert_raises(ArgumentError) { EthiopianCalendar::I18n.enable!(xx: { names: :nope }) }
    assert_raises(ArgumentError) { EthiopianCalendar::I18n.enable!(xx: { clock: :nope }) }
    assert_raises(ArgumentError) { EthiopianCalendar::I18n.enable!(xx: { numerals: :nope }) }
    assert_raises(ArgumentError) { EthiopianCalendar::I18n.enable!(xx: { colour: :red }) }
    assert_nil EthiopianCalendar::I18n.options_for(:xx)
  end
end
