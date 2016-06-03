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

FactoryGirl.define do
  factory :manager do
    
  end
end
