class EmailMessage < ApplicationRecord
  attr_accessor :eml_file

  belongs_to :customer, optional: true
  has_many :processing_logs, dependent: :destroy

  has_one_attached :raw_email

  enum :status, { queued: 0, processing: 1, completed: 2, failed: 3 }

  before_validation :attach_eml_file
  before_validation :set_default_status, on: :create

  validates :sender, presence: true
  validates :status, presence: true
  validate :eml_file_presence

  private

  def attach_eml_file
    return if eml_file.blank?

    raw_email.attach(eml_file)
  end

  def eml_file_presence
    errors.add(:base, "Selecione um arquivo .eml para processamento") unless raw_email.attached?
  end

  def set_default_status
    self.status ||= :queued
  end
end
