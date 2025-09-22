# Be sure to restart your server when you modify this file.

Rails.application.config.assets.version = '1.0'

Rails.application.config.assets.paths << Rails.root.join('app', 'assets', 'fonts')

Rails.application.config.assets.precompile += %w[*.js *.css *.png *.jpg *.jpeg *.gif *.svg *.eot *.ttf *.woff *.woff2]
