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
#  created_at     :datetime
#  updated_at     :datetime
#

class MediaScaffold < ActiveRecord::Base
  validates :name,
            presence: true, length: { in: 1..255 }
  validates :icon,
            presence: true, length: { in: 1..255 }
  validates :email,
            presence: true, length: { in: 1..255 }
  validates :email,
            allow_blank: true, format: { with:  /\A((?:[^@\s]+)@(?:[^@\s]+))\z/}
  validates :time_span,
            presence: true, numericality: { only_integer: true, allow_blank: true, greater_than_or_equal_to: 0 }
  validates :max_characters,
            presence: true, numericality: { only_integer: true, allow_blank: true, greater_than_or_equal_to: 1 }
end
