require "mail"

module EmailProcessing
  class Processor
    def initialize(email_message_id)
      @email_message_id = email_message_id
    end

    def call
      email_message.update!(status: :processing)

      mail = Mail.read_from_string(email_body)
      
      # Extrair o sender do próprio arquivo .eml se não estiver definido
      extracted_sender = extract_sender_from_mail(mail)
      email_message.update!(
        sender: extracted_sender,
        subject: mail.subject || email_message.subject,
        raw_metadata: metadata_for(mail)
      )

      parser_class = ParserRegistry.new(extracted_sender).fetch
      result = execute_parser(parser_class, mail)

      persist_log(result)
      finalize_processing(result)
    rescue StandardError => e
      persist_log(EmailProcessing::Result.failure(e.message))
      email_message.update!(status: :failed, failure_reason: e.message, processed_at: Time.current)
    end

    private

    attr_reader :email_message_id

    def email_message
      @email_message ||= EmailMessage.find(email_message_id)
    end

    def email_body
      email_message.raw_email.download
    end

    def extract_sender_from_mail(mail)
      # Extrai o sender do campo 'from' do e-mail
      # Pode ser um array ou string, então normalizamos
      sender = mail.from
      sender = sender.first if sender.is_a?(Array)
      sender.to_s.strip.downcase
    end

    def metadata_for(mail)
      {
        from: mail.from,
        to: mail.to,
        subject: mail.subject,
        date: mail.date
      }
    end

    def execute_parser(parser_class, mail)
      unless parser_class
        return EmailProcessing::Result.failure(
          "Nenhum parser configurado para o remetente '#{email_message.sender}'. " \
          "Configure o mapeamento em EmailProcessing::ParserRegistry::SENDER_MAPPINGS " \
          "ou use um e-mail que contenha 'fornecedor' ou 'parceiro' no endereço."
        )
      end

      parser_class.new(mail).call
    end

    def persist_log(result)
      email_message.processing_logs.create!(
        status: result.status,
        data: result.data,
        error: result.error
      )
    end

    def finalize_processing(result)
      if result.success?
        customer = upsert_customer(result.data)
        email_message.update!(
          status: :completed,
          customer: customer,
          processed_at: Time.current,
          subject: result.data[:subject] || email_message.subject
        )
      else
        email_message.update!(
          status: :failed,
          failure_reason: result.error,
          processed_at: Time.current
        )
      end
    end

    def upsert_customer(data)
      # Garantir que temos pelo menos e-mail ou telefone (já validado pelo parser)
      lookup_attributes = if data[:email].present?
                            { email: data[:email] }
                          elsif data[:phone].present?
                            { phone: data[:phone] }
                          else
                            raise ArgumentError, "Dados do cliente devem conter e-mail ou telefone"
                          end

      Customer.find_or_initialize_by(lookup_attributes).tap do |customer|
        # Atualiza apenas os campos que foram extraídos (não sobrescreve com nil)
        customer.name = data[:name] if data[:name].present?
        customer.email = data[:email] if data[:email].present?
        customer.phone = data[:phone] if data[:phone].present?
        customer.product_code = data[:product_code] if data[:product_code].present?
        customer.subject = data[:subject] if data[:subject].present?
        
        customer.save!
      end
    end
  end
end

