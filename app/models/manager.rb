# == Schema Information
#
# Table name: managers
#
#  id              :integer          not null, primary key
#  name            :string(255)      not null
#  email           :string(255)      not null
#  password_digest :string(255)      not null
#  type            :string(20)
#  created_at      :datetime
#  updated_at      :datetime
#

class Manager < ActiveRecord::Base
  has_secure_password
  validates :name,
            presence: true, length: { in: 1..255 }
  validates :email, uniqueness: true, on: :create
  validates :email,
            presence: true, length: { in: 1..255 }
  validates :email, allow_blank: true, format: { with:  /\A((?:[^@\s]+)@(?:[^@\s]+))\z/}
end
