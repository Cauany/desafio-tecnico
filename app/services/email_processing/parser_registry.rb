module EmailProcessing
  class ParserRegistry
    # Mapeamento de remetentes para parsers
    # Pode ser por domínio, e-mail completo ou palavra-chave
    PARSER_MAP = {
      fornecedor_a: "EmailProcessing::Parsers::FornecedorAParser",
      parceiro_b: "EmailProcessing::Parsers::ParceiroBParser"
    }.freeze

    # Domínios ou e-mails específicos que devem usar cada parser
    # 
    # COMO CONFIGURAR:
    # 1. Para mapear um e-mail específico: "email@exemplo.com" => :fornecedor_a
    # 2. Para mapear um domínio inteiro: "@exemplo.com" => :parceiro_b
    # 3. Se não encontrar mapeamento, usa busca por palavra-chave (fornecedor/parceiro)
    #
    # Exemplo de uso:
    # SENDER_MAPPINGS = {
    #   "vendas@fornecedor.com" => :fornecedor_a,
    #   "contato@parceiro.com" => :parceiro_b,
    #   "@fornecedor.com" => :fornecedor_a,  # Qualquer e-mail deste domínio
    #   "@parceiro.com" => :parceiro_b        # Qualquer e-mail deste domínio
    # }.freeze
    SENDER_MAPPINGS = {
      # Mapeamento dos remetentes reais
      "loja@fornecedora.com" => :fornecedor_a,
      "@fornecedora.com" => :fornecedor_a,  # Qualquer e-mail deste domínio
      # Adicione outros remetentes conforme necessário
      # "parceiro@example.com" => :parceiro_b,
      # "@parceiro.com" => :parceiro_b
    }.freeze

    def initialize(sender)
      @sender = sender.to_s.downcase.strip
    end

    def fetch
      parser_class = resolve_parser_class
      return nil if parser_class.blank?

      parser_class.constantize
    end

    private

    attr_reader :sender

    def resolve_parser_class
      # 1. Primeiro tenta mapeamento exato por e-mail
      if SENDER_MAPPINGS.key?(sender)
        return PARSER_MAP[SENDER_MAPPINGS[sender]]
      end

      # 2. Tenta mapeamento por domínio
      domain = extract_domain(sender)
      if domain && SENDER_MAPPINGS.key?("@#{domain}")
        return PARSER_MAP[SENDER_MAPPINGS["@#{domain}"]]
      end

      # 3. Fallback: busca por palavra-chave no e-mail ou domínio
      if sender.include?("fornecedor") || domain&.include?("fornecedor")
        return PARSER_MAP[:fornecedor_a]
      end

      if sender.include?("parceiro") || domain&.include?("parceiro")
        return PARSER_MAP[:parceiro_b]
      end

      nil
    end

    def extract_domain(email)
      return nil unless email.include?("@")
      
      email.split("@").last
    end
  end
end

