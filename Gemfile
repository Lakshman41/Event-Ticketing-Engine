source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '>= 3.1.0'

# Core Rails
gem 'rails', '~> 7.0'
gem 'puma', '~> 6.0'
gem 'bootsnap', '>= 1.4.4', require: false

# Database
gem 'pg', '~> 1.1'
gem 'activerecord-postgresql-adapter'

# Environment variables
gem 'dotenv-rails', groups: [:development, :test]

# Authentication
gem 'devise'

# GraphQL
gem 'graphql', '~> 2.0'
gem 'graphql-batch'
gem 'graphiql-rails', '~> 1.7', group: :development

# Redis & Background Jobs
gem 'redis', '~> 4.0'
gem 'sidekiq', '~> 7.0'
gem 'sidekiq-cron'

# CORS
gem 'rack-cors'

# Testing
group :development, :test do
  gem 'rspec-rails', '~> 6.0'
  gem 'factory_bot_rails', '~> 6.2'
  gem 'faker', '~> 3.0'
  gem 'shoulda-matchers', '~> 5.0'
end

group :development do
  gem 'listen', '~> 3.3'
  gem 'spring'
end

