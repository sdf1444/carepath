ENV["RAILS_ENV"] ||= "test"
require File.expand_path("../config/environment", __dir__)
abort("Production mode!") if Rails.env.production?
require "rspec/rails"
require "factory_bot_rails"
require "capybara/rspec"
ActiveRecord::Migration.maintain_test_schema!
RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.include FactoryBot::Syntax::Methods
  config.infer_spec_type_from_file_location!
  config.before(:each) do
    Rails.cache.clear
  end
  config.before(:each, type: :system) do
    driven_by(:rack_test)
  end
end

Capybara.default_driver = :rack_test
Capybara.javascript_driver = :rack_test
