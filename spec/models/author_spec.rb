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

require 'rails_helper'

RSpec.describe Author, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
