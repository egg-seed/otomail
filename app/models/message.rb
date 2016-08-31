# == Schema Information
#
# Table name: messages
#
#  id          :integer          not null, primary key
#  raw_mail    :text(4294967295) not null
#  sender      :string(255)      not null
#  addressee   :string(255)      not null
#  return_path :string(255)
#  send_at     :datetime         not null
#  completed   :boolean          default(FALSE)
#  author_id   :integer          not null
#  medium_id   :integer          not null
#  created_at  :datetime
#  updated_at  :datetime
#

class Message < ActiveRecord::Base
  before_create :set_send_at

  validates :raw_mail, presence: true

  validates :sender, :addressee,
            presence: true, length: {in: 1..255}
  # メールアドレスの検証
  validates :sender, :addressee, :return_path, allow_blank: true, email: true

  belongs_to :medium, class_name: 'Medium', foreign_key: 'medium_id'

  # 関連先
  # medium_id
  scope :past, -> { where('send_at <= ?', DateTime.now.to_s) }

  scope :not_send, ->  { where(completed: false) }
  scope :sent, ->  { where(completed: true) }

  private

  def set_send_at
    # self.send_at = Time.now
  end
end
