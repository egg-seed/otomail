# config/initializers/aws_ses.rb
Aws::Rails.add_action_mailer_delivery_method(:aws_sdk, { region: 'us-west-2' })
# log level defaults to :info
Aws.config[:log_level] = :debug
