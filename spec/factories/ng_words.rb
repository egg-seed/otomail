# == Schema Information
#
# Table name: ng_words
#
#  id         :integer          not null, primary key
#  str        :string(64)       not null
#  other_str  :string(64)       not null
#  created_at :datetime
#  updated_at :datetime
#

FactoryGirl.define do
  factory :ng_word do
    str { Faker::Lorem.word }
    other_str { Faker::Lorem.word }
  end
end
