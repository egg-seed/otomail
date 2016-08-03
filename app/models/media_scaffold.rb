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
  validates :name, :icon, presence: true
  validates :name, allow_blank: true, length: { in: 1..255 }
  validates :icon, allow_blank: true, length: { in: 1..20 }
  validates :email, allow_blank: true, length: { in: 10..50 }
  validates :email, email: true,
            if: Proc.new { |media_scaffold| !media_scaffold.email.nil? && media_scaffold.email.length >= 10 && media_scaffold.email.length <= 50 }
  validates :time_span,
            presence: true, numericality: { only_integer: true, allow_blank: true, greater_than_or_equal_to: 0 }
  validates :max_characters,
            presence: true, numericality: { only_integer: true, allow_blank: true, greater_than_or_equal_to: 1 }
  after_update :media_update,
               if: Proc.new { |media_scaffold| media_scaffold.enable_changed? }
  after_create :media_create
  has_many :media, class_name: 'Medium', foreign_key: 'media_scaffold_id', inverse_of: :media_scaffold, :dependent => :delete_all
  # scope
  scope :enabled, ->  { where(enable: true) }

  private

  # after_insert
  def media_create
    authors = Author.all
    media = []
    authors.each do |author|
      medium = Medium.new
      medium.author = author
      medium.media_scaffold_id = self.id
      medium.email = self.email
      medium.enable = self.enable
      media << medium
    end
    Medium.import media
  end

  # after_update
  def media_update
    # self.media.update_all(enable: self.enable)
  end
end
