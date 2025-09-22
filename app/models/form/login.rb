module Form
  class LoginValidator < ActiveModel::Validator
    def validate(record)
      return true unless record.name.present? && record.password.present?

      user = User.find_by(name: record.name)
      return if user&.authenticate(record.password)

      record.errors.add(:email, 'かパスワードのいずれかが間違っています')
    end
  end

  class Login
    include ActiveModel::Model
    include ActiveModel::Validations

    validates_with Form::LoginValidator
    attr_accessor :name, :password
    validates :name, presence: true
    validates :password, presence: true
  end
end
