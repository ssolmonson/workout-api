# frozen_string_literal: true

module Authentication
  extend ActiveSupport::Concern

  TOKEN_LIFETIME = 7.days

  module ClassMethods
    def authenticate(email, password)
      user = find_by(email: email)
      return unless user && user.authenticate(password)
      return unless user.send(:new_token)

      user
    end
  end

  included do
    has_secure_password

    before_create :set_token

    validates :email, uniqueness: true
    validates :email, presence: true
    validates :password_confirmation, presence: true, on: :create
  end

  def logout
    new_token
  end

  def token_expired?
    updated_at.nil? || updated_at < TOKEN_LIFETIME.ago
  end

  # FIXME: Do I need to validate that token doesn't exist? (improbable)
  def set_token
    self.token = SecureRandom.hex(16)
  end

  # unconditionally create and set a new token
  def new_token
    update_columns(token: set_token, updated_at: Time.current)
  end

  private :set_token, :new_token
end
