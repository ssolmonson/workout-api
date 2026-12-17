# frozen_string_literal: true

# Be sure to restart your server when you modify this file.

# Configure sensitive parameters which will be filtered from the log file.
Rails.application.config.filter_parameters += [
    :password,
    :password_confirmation,
    :token,
    :authorization,
    :secret,
    :api_key,
    :password_digest,
    'passwords.old',
    'passwords.new'
]
