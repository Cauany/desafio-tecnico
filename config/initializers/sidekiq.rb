Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
  
  # O carregamento dos serviços é feito pelo initializer autoload_services.rb
  # Este bloco garante que os serviços estejam carregados quando o Sidekiq iniciar
  Rails.application.config.after_initialize do
    # Força o carregamento dos serviços no contexto do Sidekiq se necessário
    unless defined?(EmailProcessing::Processor)
      services_path = Rails.root.join("app", "services")
      if services_path.exist?
        Dir[services_path.join("**", "*.rb")].sort.each do |file|
          require_dependency file.to_s
        end
      end
    end
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
end

