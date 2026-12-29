# frozen_string_literal: true

require_relative "lib/ethiopian_calendar/version"

Gem::Specification.new do |spec|
  spec.name = "ethiopian_calendar"
  spec.version = EthiopianCalendar::VERSION
  spec.authors = ["Nebiyu"]

  spec.summary = "Ethiopian calendar dates for Ruby: conversion, Amharic formatting and Ge'ez numerals."
  spec.description = "Converts between the Gregorian and Ethiopian calendars, formats Ethiopian dates with a " \
                     "strftime-style API in Amharic or English, renders Ge'ez numerals, and optionally " \
                     "plugs into I18n.l / Rails so localized dates use the Ethiopian calendar."
  spec.homepage = "https://github.com/nebiyuelias1/ethiopian_calendar"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3.0"
  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore test/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
end
