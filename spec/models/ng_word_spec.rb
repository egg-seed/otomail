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

require 'rails_helper'

RSpec.describe NgWord, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
