module EmailProcessing
  module Parsers
    class FornecedorAParser < EmailProcessing::BaseParser
      private

      def extract_attributes
        body_text = extract_body_text
        
        {
          name: extract_name(body_text),
          email: extract_email(body_text),
          phone: extract_phone(body_text),
          product_code: extract_product_code(body_text),
          subject: mail.subject
        }
      end

      def extract_body_text
        if mail.text_part
          mail.text_part.body.to_s
        elsif mail.html_part
          # Remove tags HTML básicas para extrair texto
          mail.html_part.body.to_s.gsub(/<[^>]+>/, ' ')
        else
          mail.body.to_s
        end
      end

      def extract_name(body_text)
        # Procura por padrões como "Nome:", "Nome do cliente:", etc.
        patterns = [
          /nome[:\s]+([^\n\r]+)/i,
          /cliente[:\s]+([^\n\r]+)/i,
          /nome\s+do\s+cliente[:\s]+([^\n\r]+)/i
        ]
        
        patterns.each do |pattern|
          match = body_text.match(pattern)
          return match[1].strip if match && match[1]
        end
        
        nil
      end

      def extract_email(body_text)
        # Procura por padrões como "E-mail:", "Email:", ou email direto
        patterns = [
          /e-?mail[:\s]+([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})/i,
          /email[:\s]+([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})/i
        ]
        
        patterns.each do |pattern|
          match = body_text.match(pattern)
          return match[1].strip.downcase if match && match[1]
        end
        
        # Fallback: procura qualquer email no texto
        email_match = body_text.match(/\b([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})\b/)
        email_match[1].strip.downcase if email_match
      end

      def extract_phone(body_text)
        # Procura por padrões como "Telefone:", "Tel:", ou números de telefone
        patterns = [
          /telefone[:\s]+([\d\s\(\)\-\+]+)/i,
          /tel[:\s]+([\d\s\(\)\-\+]+)/i,
          /fone[:\s]+([\d\s\(\)\-\+]+)/i,
          /phone[:\s]+([\d\s\(\)\-\+]+)/i
        ]
        
        patterns.each do |pattern|
          match = body_text.match(pattern)
          if match && match[1]
            # Remove espaços e formata
            phone = match[1].gsub(/\s+/, '').strip
            return phone if phone.length >= 8 # Telefone válido tem pelo menos 8 dígitos
          end
        end
        
        nil
      end

      def extract_product_code(body_text)
        # Procura por padrões como "Produto:", "Código:", "Código do produto:"
        patterns = [
          /produto[:\s]+([A-Z0-9\-]+)/i,
          /código[:\s]+([A-Z0-9\-]+)/i,
          /código\s+do\s+produto[:\s]+([A-Z0-9\-]+)/i,
          /produto\s+([A-Z0-9\-]+)/i
        ]
        
        patterns.each do |pattern|
          match = body_text.match(pattern)
          return match[1].strip.upcase if match && match[1]
        end
        
        # Tenta extrair do assunto se contiver código de produto
        if mail.subject
          product_match = mail.subject.match(/([A-Z]{3,}\d{3,})/)
          return product_match[1] if product_match
        end
        
        nil
      end
    end
  end
end

