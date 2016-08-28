# == Schema Information
#
# Table name: users
#
#  id              :integer          not null, primary key
#  name            :string(255)      not null
#  email           :string(320)      not null
#  role            :string(255)
#  password_digest :string(255)      not null
#  created_at      :datetime
#  updated_at      :datetime
#

class User < ActiveRecord::Base
  has_secure_password
  USER_ROLES = %w(admin write read)
  before_validation :set_password_confirmation
  after_initialize :set_methods_for_role
  validates :name, presence: true
  # 半角英数字 + 記号を許可
  validates :name, allow_blank: true, format: {message: '3文字以上255文字以下の半角英数字を入力して下さい。', with: /\A(?:[A-Za-z0-9_-]{3,255})\z/}
  validates :name, uniqueness: true, on: :create
  # validates :email, uniqueness: true, on: :create
  # role admin write read
  validates :role, presence: true
  validates :role, allow_blank: true, inclusion: { in: %w(admin write read) }
  validates :email, presence: true
  validates :email, allow_blank: true, length: { in: 10..30 }
  validates :email, email: true,
            if: Proc.new { |user| !user.email.nil? && user.email.length >= 10 && user.email.length <= 30 }

  def set_methods_for_role
    (class << self; self; end).class_eval do
      USER_ROLES.each do |role|
        define_method("#{role}?") {
          self.role && self.role == role
        }
      end
    end
  end

  private

  def set_password_confirmation

    if self.password.present?
      self.password_confirmation = self.password
    end
  end

end
