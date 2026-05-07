source "https://rubygems.org"
ruby "3.2.0"

gem "rails", "~> 7.2"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "bootsnap", require: false

# AI
gem "anthropic", "~> 1.39"

# Background jobs
gem "sidekiq", "~> 7.0"
gem "redis", "~> 5.0"

# Frontend integration
gem "vite_rails"

# CORS (not needed for same-origin, but useful for mobile clients later)
gem "rack-cors"

group :development, :test do
  gem "dotenv-rails"
  gem "rspec-rails", "~> 6.0"
  gem "factory_bot_rails"
  gem "faker"
end

group :development do
  gem "annotate"
end

group :test do
  gem "shoulda-matchers"
  gem "database_cleaner-active_record"
end
