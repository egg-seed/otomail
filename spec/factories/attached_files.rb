# == Schema Information
#
# Table name: attached_files
#
#  id         :integer          not null, primary key
#  path       :string(2048)     not null
#  message_id :integer          not null
#  created_at :datetime
#  updated_at :datetime
#

FactoryBot.define do
  factory :attached_file do
    
  end
end
