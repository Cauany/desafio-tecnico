require "mail"

module EmailProcessing
  class BaseParser
    attr_reader :mail

    def initialize(mail)
      @mail = mail
    end

    def call
      data = extract_attributes
      validate_contact_information!(data)
      EmailProcessing::Result.success(data)
    rescue EmailProcessing::Errors::MissingContactInformation => e
      EmailProcessing::Result.failure(e.message)
    rescue NotImplementedError => e
      EmailProcessing::Result.failure("#{self.class} precisa ser implementada: #{e.message}")
    rescue StandardError => e
      EmailProcessing::Result.failure("Falha ao processar e-mail: #{e.message}")
    end

    private

    def extract_attributes
      raise NotImplementedError, "implemente o método #extract_attributes"
    end

    def validate_contact_information!(data)
      return if data[:email].present? || data[:phone].present?

      raise EmailProcessing::Errors::MissingContactInformation,
            "É necessário extrair ao menos e-mail ou telefone do cliente"
    end
  end
end

