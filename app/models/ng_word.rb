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

class NotEqualValidator < ActiveModel::Validator
  def validate(record)
    if record.str == record.other_str
      record.errors[:base] << '使用禁止する語句と置換した語句が一致しています。'
    end
  end
end

class NgWord < ActiveRecord::Base
  validates_with NotEqualValidator
  validates :str, :other_str, presence: true
  validates :str, :other_str, allow_blank: true, length: { in: 1..64 }
  validates :str, uniqueness: true, on: :create
end
