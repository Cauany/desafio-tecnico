# Garantir que os serviços sejam carregados corretamente em todos os contextos
# Isso é especialmente importante para Sidekiq e outros processos em background

# Helper para carregar serviços de forma consistente
def load_services
  services_path = Rails.root.join("app", "services")
  return unless services_path.exist?
  
  # Carrega todos os arquivos .rb em ordem alfabética para garantir dependências
  Dir[services_path.join("**", "*.rb")].sort.each do |file|
    # Usa require_dependency para permitir reload em desenvolvimento
    require_dependency file.to_s
  end
end

# Carregar serviços após inicialização do Rails
Rails.application.config.after_initialize do
  # Em desenvolvimento e test, sempre carrega os serviços
  # Em produção, o eager_load já faz isso, mas garantimos mesmo assim
  if Rails.env.development? || Rails.env.test?
    load_services
  elsif Rails.env.production?
    # Em produção, apenas se eager_load não tiver carregado
    load_services unless defined?(EmailProcessing::Processor)
  end
end

# Garantir que o módulo EmailProcessing seja definido
# Isso funciona como fallback caso o autoload não funcione
module EmailProcessing
  # Este módulo será definido aqui se ainda não foi carregado
end unless defined?(EmailProcessing)

