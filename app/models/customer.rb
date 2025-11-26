class Customer < ApplicationRecord
  has_many :email_messages, dependent: :nullify

  # Validações conforme requisitos: ao menos e-mail OU telefone deve estar presente
  validates :email, uniqueness: { case_sensitive: false }, allow_blank: true
  validates :phone, uniqueness: { case_sensitive: false }, allow_blank: true
  validate :contact_information_present

  scope :recent, -> { order(created_at: :desc) }

  private

  def contact_information_present
    return if email.present? || phone.present?

    errors.add(:base, "É necessário informar ao menos e-mail ou telefone do cliente")
  end
end
