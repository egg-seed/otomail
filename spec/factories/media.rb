# == Schema Information
#
# Table name: media
#
#  id                :integer          not null, primary key
#  email             :string(255)      not null
#  author_id         :integer
#  media_scaffold_id :integer
#  enable            :boolean          default(TRUE)
#  created_at        :datetime
#  updated_at        :datetime
#

FactoryGirl.define do
  factory :medium do
    email { Faker::Internet.safe_email }
    enable { [true, false].sample }
  end
end
