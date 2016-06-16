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

require 'rails_helper'

RSpec.describe Medium, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
