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

class MediaScaffold < ActiveRecord::Base
  validates :name, :icon, :email, presence: true
  validates :name, allow_blank: true, length: { in: 1..255 }
  validates :icon, allow_blank: true, length: { in: 1..20 }
  validates :email, allow_blank: true, length: { in: 10..30 }
  validates :email, email: true,
            if: Proc.new { |media_scaffold| !media_scaffold.email.nil? && media_scaffold.email.length >= 10 && media_scaffold.email.length <= 30 }
  validates :time_span,
            presence: true, numericality: { only_integer: true, allow_blank: true, greater_than_or_equal_to: 0 }
  validates :max_characters,
            presence: true, numericality: { only_integer: true, allow_blank: true, greater_than_or_equal_to: 1 }
  after_update :media_update,
               if: Proc.new { |media_scaffold| media_scaffold.enable_changed? }
  has_many :media, class_name: 'Medium', foreign_key: 'media_scaffold_id', :dependent => :delete_all
  # scope
  scope :enabled, ->  { where(enable: true) }
  # after_update
  def media_update
    self.media.update_all(enable: self.enable)
  end
end
