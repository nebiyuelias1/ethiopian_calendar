## [Unreleased]

## [0.1.0] - 2026-12-29

- Initial release
- `EthiopianCalendar::Date`: Gregorian ⇄ Ethiopian conversion, validation, leap years, arithmetic and comparison
- strftime-style formatting with Amharic and English month/weekday names; time directives delegated to the original `Time`
- Ge'ez numerals (`EthiopianCalendar::GeezNumeral.encode`, `numerals: :geez`)
- Optional `I18n.l` / Rails integration (`require "ethiopian_calendar/i18n"`)
