class ProcessingLog < ApplicationRecord
  belongs_to :email_message

  enum :status, { queued: 0, processing: 1, completed: 2, failed: 3 }

  scope :recent, -> { order(created_at: :desc) }
end
