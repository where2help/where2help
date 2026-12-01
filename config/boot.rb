require "logger" # concurrent-ruby >= 1.3.5 no longer loads it; Rails < 7.1 needs it
ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../Gemfile', __dir__)

require 'bundler/setup' # Set up gems listed in the Gemfile.
require 'bootsnap/setup' # Speed up boot time by caching expensive operations.
