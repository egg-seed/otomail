# == Schema Information
#
# Table name: messages
#
#  id             :integer          not null, primary key
#  subject        :string(255)      not null
#  body           :text(65535)      not null
#  attached_files :binary(65535)
#  send_at        :datetime
#  real_send_at   :datetime
#  completed      :boolean          default(FALSE)
#  author_id      :integer
#  created_at     :datetime
#  updated_at     :datetime
#

class Message < ActiveRecord::Base
  validates :subject,
            presence: true, length: {in: 1..255}
  validates :body, presence: true
  # 添付ファイル
  mount_uploaders :attached_files, AttachmentUploader
  serialize :attached_files, JSON
end
