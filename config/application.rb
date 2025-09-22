require_relative 'boot'

require 'rails/all'

Bundler.require(*Rails.groups)

module Otomail
  class Application < Rails::Application
    config.load_defaults 8.0

    config.time_zone = 'Tokyo'
    config.active_record.default_timezone = :local

    config.i18n.default_locale = :ja

    %w[validators uploaders].each do |path|
      full_path = Rails.root.join('app', path)
      config.autoload_paths << full_path
      config.eager_load_paths << full_path
    end

    config.generators.system_tests = nil
  end
end
