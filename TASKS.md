# Task Log

## 2026-03-13

- Configured RSpec setup:
  - Ran `bin/rails generate rspec:install`
  - Replaced `spec/spec_helper.rb` with FactoryBot, Shoulda Matchers, and DatabaseCleaner config
  - Added `spec/support/factory_bot.rb`
  - Updated `spec/rails_helper.rb` to auto-require support files
- Configured local services and DB setup:
  - Added `docker-compose.yml` with PostgreSQL and Redis services
  - Added `.env` with `ANTHROPIC_API_KEY`, `DATABASE_URL`, `REDIS_URL`, and `RAILS_ENV`
  - Replaced `config/database.yml` with URL-based PostgreSQL configuration
  - Ran `docker-compose up -d`
  - Ran `rails db:create`
