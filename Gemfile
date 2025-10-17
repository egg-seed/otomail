source 'https://rubygems.org'

ruby '>= 3.4.0'

# Core Rails stack
gem 'rails', '~> 8.0.0'

gem 'kamal'

# Database drivers and tooling
# gem 'activerecord-mysql-awesome' # Rails 8では不要
gem 'ridgepole'

# Application servers
gem 'puma', '~> 7.1'
gem 'unicorn', '~> 6.1'

# Asset pipeline / front-end dependencies
gem 'sprockets-rails'
gem 'sassc-rails'
gem 'uglifier', '>= 4.2'
gem 'jquery-rails'
gem 'jbuilder'
gem 'simple_form', '~> 5.3'
gem 'slim-rails'
gem 'carrierwave', '~> 3.0'

# Domain libraries
gem 'bcrypt', '~> 3.1'
gem 'cancancan', '~> 3.6'
gem 'rails-i18n', '>= 7.0'
gem 'seed-fu', '~> 2.3'
gem 'faker', '~> 3.2'
gem 'activerecord-import', '~> 1.7'
gem 'aws-sdk-rails', '~> 3.10'
gem 'mail-iso-2022-jp', '~> 2.0'

gem 'dotenv-rails', groups: [:development, :test]
gem 'bootsnap', require: false

# Development and test
group :development, :test do
  gem 'rspec-rails', '~> 6.1'
  gem 'factory_bot_rails', '~> 6.4'
  #gem 'pry-rails'
  gem 'database_rewinder'
  gem 'timecop'
  gem 'awesome_print'
  gem 'tapp'
  gem 'sqlite3', '~> 2.6'
end

group :production do
  gem 'mysql2', '~> 0.5'
end

group :development do
  gem 'web-console', '~> 4.2'
  gem 'listen', '~> 3.9'
  gem 'spring'
  gem 'spring-commands-rspec'
  gem 'capistrano', '~> 3.18', require: false
  gem 'capistrano-rails', '~> 1.6', require: false
  gem 'capistrano-bundler', '~> 2.0', require: false
  gem 'capistrano-rbenv', '~> 2.2', require: false
  gem 'capistrano3-unicorn', '~> 0.2', require: false
end
