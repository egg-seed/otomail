# == Schema Information
#
# Table name: authors
#
#  id            :integer          not null, primary key
#  name          :string(255)      not null
#  kana          :string(255)
#  email         :string(320)      not null
#  email_enable  :boolean          default(TRUE)
#  spoofed_email :string(255)
#  forward_email :string(255)
#  private_id    :string(64)
#  send_at       :string(255)
#  created_at    :datetime
#  updated_at    :datetime
#

class Author < ActiveRecord::Base
  validates :name, :kana, presence: true
  validates :name, allow_blank: true, length: { in: 1..64 }
  # ふりがな
  validates :kana, allow_blank: true, length: { in: 1..128 }, format: {with: /\A[\p{hiragana}\p{blank}\-ー]+\z/, message: 'はひらがなで入力して下さい。'}
  validates :email, uniqueness: true, on: :create
  validates :email, presence: true
  validates :email, :forward_email, allow_blank: true, length: { in: 10..50 }
  validates :email, :forward_email, email: true,
            if: Proc.new { |author| !author.email.nil? && author.email.length >= 10 && author.email.length <= 50 }
  validates :spoofed_email, allow_blank: true, length: { in: 10..320 } # ダミーが使用される可能性があるので長めに
  validates :spoofed_email, email: true,
            if: Proc.new { |author| !author.email.nil? && author.email.length >= 10 && author.email.length <= 320 }
  validates :private_id, presence: true, on: :create
  validates :private_id, allow_blank: true, format: { with:  /\A(?:[a-zA-Z0-9]+)\z/}
  has_many :media, class_name: 'Medium', foreign_key: 'author_id', inverse_of: :author, dependent: :delete_all
  # after_initialize :set_default_value, if: :new_record?
  before_validation :set_default_value, if: :new_record?
  after_create :media_create
  accepts_nested_attributes_for :media

  private

  # after_insert
  def media_create
    return if self.media.present?
    media_scaffolds = MediaScaffold.all
    media = []
    media_scaffolds.each do |media_scaffold|
      medium = Medium.new
      medium.author = self
      medium.media_scaffold = media_scaffold
      medium.email = media_scaffold.email
      medium.enable = media_scaffold.enable
      media << medium
    end
    Medium.import media

    ActiveRecord::Import::Result
  end

  def set_default_value
    self.private_id  ||= Author.maximum('id').nil? ? 0:Author.maximum('id')  + 1
  end
end
