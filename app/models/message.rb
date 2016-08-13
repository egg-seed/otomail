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

  # 関連先
  # medium_id

  private

  def set_send_at
    self.send_at = Time.now
  end
end
