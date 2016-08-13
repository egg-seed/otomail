# == Schema Information
#
# Table name: authors
#
#  id            :integer          not null, primary key
#  name          :string(255)      not null
#  kana          :string(255)
#  email         :string(320)      not null
#  email_enable  :boolean          default(TRUE)
#  spoofed_email :string(255)
#  forward_email :string(255)
#  private_id    :string(64)
#  send_at       :string(255)
#  created_at    :datetime
#  updated_at    :datetime
#

FactoryGirl.define do
  factory :author do
    name { Faker::Name.name }
    kana { name.yomi }
    email { Faker::Internet.safe_email }
    email_enable { [true, false].sample }
    spoofed_email { Faker::Internet.safe_email unless email_enable }
    forward_email { ['', Faker::Internet.safe_email].sample }
    send_at { Faker::Time.between(30.days.ago , 0.days.ago) }
  end
end
