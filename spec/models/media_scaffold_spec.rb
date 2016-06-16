# == Schema Information
#
# Table name: media_scaffolds
#
#  id             :integer          not null, primary key
#  name           :string(255)      not null
#  icon           :string(255)      not null
#  time_span      :integer          default(0)
#  max_characters :integer          default(0)
#  email          :string(255)      not null
#  enable         :boolean          default(TRUE)
#  created_at     :datetime
#  updated_at     :datetime
#

require 'rails_helper'

RSpec.describe MediaScaffold, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
