# == Schema Information
#
# Table name: media
#
#  id                :integer          not null, primary key
#  email             :string(255)
#  author_id         :integer
#  media_scaffold_id :integer
#  enable            :boolean          default(TRUE)
#  created_at        :datetime
#  updated_at        :datetime
#

class Medium < ActiveRecord::Base
  validates :email, allow_blank: true, length: { in: 10..50 }
  validates :email, email: true,
            if: Proc.new { |media_scaffold| !media_scaffold.email.nil? && media_scaffold.email.length >= 10 && media_scaffold.email.length <= 50 }
  validates :author, presence: true
  validates :media_scaffold, presence: true
  belongs_to :author, class_name: 'Author', inverse_of: :media, foreign_key: 'author_id'
  belongs_to :media_scaffold, class_name: 'MediaScaffold', inverse_of: :media, foreign_key: 'media_scaffold_id'
  has_many :messages, class_name: 'Message', foreign_key: 'medium_id'
  scope :enabled, ->  { where(enable: true) }
end
