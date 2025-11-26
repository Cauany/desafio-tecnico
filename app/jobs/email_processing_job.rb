class EmailProcessingJob < ApplicationJob
  queue_as :default

  def perform(email_message_id)
    # Garantir que o módulo esteja carregado antes de usar
    ensure_services_loaded
    
    EmailProcessing::Processor.new(email_message_id).call
  rescue NameError => e
    # Se ainda houver erro de carregamento, log e re-raise
    Rails.logger.error "Erro ao carregar EmailProcessing: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    raise
  end

  private

  def ensure_services_loaded
    return if defined?(EmailProcessing::Processor)
    
    # Força o carregamento se ainda não estiver disponível
    services_path = Rails.root.join("app", "services")
    if services_path.exist?
      Dir[services_path.join("**", "*.rb")].sort.each do |file|
        require_dependency file.to_s
      end
    end
  end
end
