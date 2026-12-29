# frozen_string_literal: true

require "date"

require_relative "ethiopian_calendar/version"
require_relative "ethiopian_calendar/locales"
require_relative "ethiopian_calendar/geez_numeral"
require_relative "ethiopian_calendar/clock"
require_relative "ethiopian_calendar/date"
require_relative "ethiopian_calendar/formatter"

# Ethiopian (Ge'ez) calendar support: conversion to and from the Gregorian
# calendar, Amharic/English month and day names, strftime-style formatting
# and Ge'ez numerals.
module EthiopianCalendar
  class Error < StandardError; end
  class InvalidDateError < Error; end

  module_function

  # Converts a Gregorian ::Date, ::DateTime, ::Time (or anything responding to
  # #year, #month and #day, e.g. ActiveSupport::TimeWithZone) to an
  # EthiopianCalendar::Date.
  def from_gregorian(object)
    Date.from_gregorian(object)
  end

  # Formats a Gregorian date or time using the Ethiopian calendar.
  #
  # Date directives (%Y %m %d %B %A ...) are rendered in the Ethiopian
  # calendar; time directives (%H %M %S %p %z ...) are taken from the
  # original object, or shown on the Ethiopian clock with clock: :ethiopian.
  #
  #   time = Time.new(2026, 12, 29, 18, 30)
  #   EthiopianCalendar.strftime(time, "%B %-d፣ %Y · %H:%M")
  #   # => "ታኅሣሥ 20፣ 2019 · 18:30"
  #   EthiopianCalendar.strftime(time, "%B %-d፣ %Y · %p %-l:%M", clock: :ethiopian)
  #   # => "ታኅሣሥ 20፣ 2019 · ከምሽቱ 12:30"
  def strftime(object, format, locale: :am, numerals: :arabic, clock: :standard)
    date = object.is_a?(Date) ? object : Date.from_gregorian(object)
    Formatter.new(date, time_source: object, locale: locale, numerals: numerals, clock: clock).format(format)
  end
end
