# == Schema Information
#
# Table name: messages
#
#  id          :integer          not null, primary key
#  raw_mail    :text(4294967295) not null
#  sender      :string(255)      not null
#  addressee   :string(255)      not null
#  return_path :string(255)
#  send_at     :datetime         not null
#  completed   :boolean          default(FALSE)
#  author_id   :integer          not null
#  medium_id   :integer          not null
#  created_at  :datetime
#  updated_at  :datetime
#

FactoryGirl.define do
  factory :message do
    
  end
end
