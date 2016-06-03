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

FactoryGirl.define do
  factory :author do
    
  end
end
