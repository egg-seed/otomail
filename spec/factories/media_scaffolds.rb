# == Schema Information
#
# Table name: media_scaffolds
#
#  id             :integer          not null, primary key
#  name           :string(255)      not null
#  icon           :string(255)      not null
#  time_span      :integer          default(0)
#  max_characters :integer          default(0)
#  email          :string(255)      not null
#  enable         :boolean          default(TRUE)
#  created_at     :datetime
#  updated_at     :datetime
#

FactoryGirl.define do
  factory :media_scaffold do
    name { Faker::Name.last_name }
    icon { Faker::Lorem.word }
    time_span {Faker::Number.between(1, 10)}
    max_characters {Faker::Number.between(600, 2000)}
    email { Faker::Internet.safe_email }
    enable { [true, false].sample }
  end
end
