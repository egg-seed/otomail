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

require 'rails_helper'

RSpec.describe AttachedFile, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
