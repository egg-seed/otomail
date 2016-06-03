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

class NgWord < ActiveRecord::Base
  validates :str, :other_str,
            presence: true, lnegth: { in: 1..64 }
end
