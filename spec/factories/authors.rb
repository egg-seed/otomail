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
#  created_at    :datetime
#  updated_at    :datetime
#

FactoryGirl.define do
  factory :author do
    name { Faker::Name.name }
    email { Faker::Internet.safe_email }
    email_enable { [true, false].sample }
    spoofed_email { ['', Faker::Internet.safe_email].sample }
    forward_email { ['', Faker::Internet.safe_email].sample }
    # after mediaのデータを作る
    after(:create) do |author|
      media_scaffolds = MediaScaffold.where(enable: true).all
      media_scaffolds.each do |ms|
        medium = Medium.new
        medium.author = author
        medium.media_scaffold = ms
        medium.email = [ms.email, Faker::Internet.safe_email].sample
        medium.enable = [true, false].sample
        medium.save
      end
    end
  end
end
