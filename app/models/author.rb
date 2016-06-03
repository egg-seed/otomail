# == Schema Information
#
# Table name: authors
#
#  id            :integer          not null, primary key
#  name          :string(255)      not null
#  email         :string(255)      not null
#  email_enable  :boolean          default(TRUE)
#  spoofed_email :string(255)
#  forward_email :string(255)
#  private_id    :string(64)
#  created_at    :datetime
#  updated_at    :datetime
#

class Author < ActiveRecord::Base
  validates :name, presence: true
  validates :email, uniqueness: true, on: :create
  validates :email, presence: true
  validates :email, :spoofed_email, :forward_email,
            allow_blank: true, format: { with:  /\A((?:[^@\s]+)@(?:[^@\s]+))\z/}
  validates :private_id, presence: true
  validates :private_id, allow_blank: true, format: { with:  /\A(?:[a-zA-Z0-9]+)\z/}
end
