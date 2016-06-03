# == Schema Information
#
# Table name: managers
#
#  id              :integer          not null, primary key
#  name            :string(255)      not null
#  email           :string(255)      not null
#  password_digest :string(255)      not null
#  type            :string(20)
#  created_at      :datetime
#  updated_at      :datetime
#

require 'rails_helper'

RSpec.describe Manager, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
