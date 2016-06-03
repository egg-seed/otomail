# == Schema Information
#
# Table name: messages
#
#  id             :integer          not null, primary key
#  subject        :string(255)      not null
#  body           :text(65535)      not null
#  attached_files :binary(65535)
#  send_at        :datetime
#  real_send_at   :datetime
#  completed      :boolean          default(FALSE)
#  author_id      :integer
#  created_at     :datetime
#  updated_at     :datetime
#

require 'rails_helper'

RSpec.describe Message, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
