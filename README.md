# EthiopianCalendar

Ethiopian calendar dates for Ruby: Gregorian ⇄ Ethiopian conversion, `strftime`-style
formatting in Amharic or English, the Ethiopian clock, Ge'ez numerals, and an optional hook so
`I18n.l` (and Rails' `l` helper) shows Ethiopian dates and times for the locales you choose.

No runtime dependencies.

```ruby
EthiopianCalendar.strftime(Time.new(2026, 12, 29, 18, 30), "%A፣ %B %-d፣ %Y %p %-l:%M", clock: :ethiopian)
# => "ማክሰኞ፣ ታኅሣሥ 20፣ 2019 ከምሽቱ 12:30"
```

## Installation

```bash
bundle add ethiopian_calendar
```

## The calendar in brief

- 12 months of 30 days, then **Pagume** (ጳጉሜ), with 5 days, or 6 in a leap year.
- A year is a leap year when `year % 4 == 3`. That is the year before a Gregorian leap year.
- The new year (Meskerem 1) falls on 11 September, or on 12 September after an Ethiopian leap year.
- Years are counted in the *Amete Mihret* (ዓ.ም.) era, 7–8 years behind the Gregorian count.
- The clock counts 12 hours from dawn: 07:00 is 1 o'clock (ከጠዋቱ 1 ሰዓት), noon is 6, and 18:00 is 12 (ከምሽቱ 12 ሰዓት).

## Usage

### Converting

```ruby
date = EthiopianCalendar::Date.from_gregorian(Date.new(2026, 1, 7)) # also Time, DateTime, TimeWithZone
date.to_a            # => [2018, 4, 29]   (Genna)
date.to_gregorian    # => #<Date: 2026-01-07>

EthiopianCalendar::Date.new(2016, 1, 1).to_gregorian # => #<Date: 2023-09-12>
EthiopianCalendar::Date.today
```

Times are converted using their own local calendar date, so for a `Time` in `Africa/Addis_Ababa`
you get the Ethiopian date in Addis Ababa.

### Dates

```ruby
date = EthiopianCalendar::Date.new(2015, 13, 6) # Pagume 6, leap year
date.leap?          # => true
date.days_in_month  # => 6
date.wday           # => 1 (Monday; 0 = Sunday, as in ::Date)
date.yday           # => 366
date + 1            # => 2016-01-01
date - EthiopianCalendar::Date.new(2015, 1, 1) # => 365 (days)
date.month_name                 # => "ጳጉሜ"
date.month_name(locale: :en)    # => "Pagume"

EthiopianCalendar::Date.valid?(2016, 13, 6)  # => false
EthiopianCalendar::Date.new(2016, 13, 6)     # raises EthiopianCalendar::InvalidDateError
```

Dates are immutable, `Comparable` (including against `::Date`), and can be used as hash keys.

### Formatting

```ruby
date = EthiopianCalendar::Date.new(2019, 4, 20)
date.strftime("%B %-d፣ %Y")                  # => "ታኅሣሥ 20፣ 2019"
date.strftime("%a %d/%m/%Y")                 # => "ማክሰ 20/04/2019"
date.strftime("%A, %B %-d, %Y", locale: :en) # => "Tuesday, Tahsas 20, 2019"
date.strftime("%B %-d ቀን %Y ዓ.ም.", numerals: :geez) # => "ታኅሣሥ ፳ ቀን ፳፻፲፱ ዓ.ም."

# Time directives come from the original object:
EthiopianCalendar.strftime(Time.new(2026, 12, 29, 18, 30), "%a፣ %b %-d፣ %Y · %H:%M")
# => "ማክሰ፣ ታኅሣ 20፣ 2019 · 18:30"
```

| Directive | Meaning | Directive | Meaning |
|---|---|---|---|
| `%Y` | year | `%m` | month, `01`–`13` |
| `%y` / `%C` | year % 100 / century | `%d` / `%e` | day, zero or space padded |
| `%B` | month name | `%b`, `%h` | abbreviated month name |
| `%A` | weekday name | `%a` | abbreviated weekday name |
| `%j` | day of year | `%u` / `%w` | weekday 1–7 (Mon=1) / 0–6 (Sun=0) |
| `%F` | `%Y-%m-%d` | `%D`, `%x` | `%d/%m/%Y` |
| `%c`, `%v`, `%+` | as in Ruby, in Ethiopian | `%%` | literal `%` |

`%R`, `%T`, `%X` and `%r` are expanded the same way, so they follow the `clock:` option.

The flags `-` (no padding), `_` (pad with spaces), `0` (pad with zeros) and `^` (upcase) work as
they do in Ruby, and so do widths. Any other directive, such as `%H %M %S %p %z %Z`, comes from the
original `Time`. Plain dates give midnight. Week numbers (`%U %W %V %G`) remain Gregorian.

### Ethiopian clock

Pass `clock: :ethiopian` and the hour directives follow the Ethiopian clock. `%H` and `%I` give
`01`–`12`, while `%k` and `%l` give `1`–`12` padded with spaces. `%p` and `%P` give the time of day:

| Gregorian | Ethiopian | `%p` (`:am`) | `%p` (`:en`) |
|---|---|---|---|
| 00:00–05:59 | 6–11:59 | ከሌሊቱ | at night |
| 06:00–11:59 | 12–5:59 | ከጠዋቱ | in the morning |
| 12:00–17:59 | 6–11:59 | ከቀኑ | in the afternoon |
| 18:00–23:59 | 12–5:59 | ከምሽቱ | in the evening |

```ruby
time = Time.new(2026, 12, 29, 7, 5)
EthiopianCalendar.strftime(time, "%p %-l:%M ሰዓት", clock: :ethiopian)            # => "ከጠዋቱ 1:05 ሰዓት"
EthiopianCalendar.strftime(time, "%-l:%M %p", locale: :en, clock: :ethiopian)     # => "1:05 in the morning"

EthiopianCalendar::Clock.hour(time)   # => 1
EthiopianCalendar::Clock.period(time) # => :morning
```

Hours are always written with Arabic digits, even with `numerals: :geez`. Calendar dates still
change at midnight, as they do in everyday civil use.

### Ge'ez numerals

```ruby
EthiopianCalendar::GeezNumeral.encode(2019)   # => "፳፻፲፱"
EthiopianCalendar::GeezNumeral.encode(10_000) # => "፼"
```

### Rails / I18n

```ruby
# config/initializers/ethiopian_calendar.rb
require "ethiopian_calendar/i18n"
EthiopianCalendar::I18n.enable!(:am)
```

After this, `I18n.l(date, format: :long)` and Rails' `l` helper still read your format strings from
`date.formats.*` / `time.formats.*` in `am.yml`, but they render the **Ethiopian** date. Month and
weekday names come from this gem, so the Gregorian `date.month_names` entries are no longer used for
that locale. Other locales are not affected. With the Ethiopian clock, put `%p` in your time formats
(for example `"%a፣ %b %-d፣ %Y · %p %-l:%M"`) so readers can tell morning from evening.

```ruby
EthiopianCalendar::I18n.enable!(am: { clock: :ethiopian })            # Ethiopian clock for times
EthiopianCalendar::I18n.enable!(:am, :"am-ET")                        # several locales
EthiopianCalendar::I18n.enable!(am: { numerals: :geez })              # Ge'ez numerals
EthiopianCalendar::I18n.enable!(ti: { names: :ti, numerals: :arabic }) # custom names (see below)
EthiopianCalendar::I18n.disable!
```

`i18n` is not a dependency of this gem; Rails already includes it.

### Custom locales

The gem ships `:am` (Amharic) and `:en` (transliterated) names. You can register more, and any
key you leave out falls back to Amharic:

```ruby
EthiopianCalendar::Locales.register(:ti,
  month_names:      [nil, "መስከረም", "ጥቅምቲ", ...],  # 13 names, index 0 is nil
  abbr_month_names: [nil, ...],
  day_names:        [...],                          # 7 names, Sunday first
  abbr_day_names:   [...],
  day_periods:      { night: "...", morning: "...", afternoon: "...", evening: "..." })
```

## Development

```bash
bin/setup
bundle exec rake   # tests + RuboCop
bin/console
```

## Contributing

Bug reports and pull requests are welcome on GitHub at
https://github.com/nebiyuelias1/ethiopian_calendar.

## License

Available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
