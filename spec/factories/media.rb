# == Schema Information
#
# Table name: media
#
#  id             :integer          not null, primary key
#  name           :string(255)      not null
#  icon           :string(255)      not null
#  time_span      :integer          default(0)
#  max_characters :integer          default(0)
#  email          :string(255)      not null
#  author_id      :integer
#  enable         :boolean          default(TRUE)
#  created_at     :datetime
#  updated_at     :datetime
#

FactoryGirl.define do
  factory :medium do
    
  end
end
