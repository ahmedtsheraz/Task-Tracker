require 'logger' # Rails 6.0 needs this loaded before ActiveSupport with concurrent-ruby >= 1.3.5

ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../Gemfile', __dir__)

require 'bundler/setup' # Set up gems listed in the Gemfile.
require 'bootsnap/setup' # Speed up boot time by caching expensive operations.
