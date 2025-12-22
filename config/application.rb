require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module EventRegistration
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1 # Or 8.0, keep your current number

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    
    # --- TIME ZONE SETTING ---
    config.time_zone = "Asia/Manila"
    # -------------------------

    config.autoload_lib(ignore: %w(assets tasks))
  end
end