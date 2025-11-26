# Sistema de Processamento de E-mails

Sistema desenvolvido em Ruby on Rails para processar arquivos `.eml` (e-mails) e extrair informações estruturadas, salvando os resultados em banco de dados.

## 📋 Requisitos

- Docker e Docker Compose instalados
- Git (para clonar o repositório)

## 🚀 Instalação

### 1. Clone o repositório

```bash
git clone <url-do-repositorio>
cd desafio-tecnico-1
```

### 2. Suba os serviços com Docker Compose

```bash
docker compose up -d postgres redis
```

Isso irá iniciar:
- **PostgreSQL** na porta `5432`
- **Redis** na porta `6379`

### 3. Configure o banco de dados

```bash
docker compose run --rm web bundle exec rails db:create db:migrate
```

Ou se preferir rodar localmente (sem Docker):

```bash
bundle install
bundle exec rails db:create db:migrate
```

## ▶️ Execução

### Opção 1: Usando Docker Compose (Recomendado)

Suba todos os serviços necessários:

```bash
docker compose up
```

Isso iniciará:
- **Rails** (servidor web) em `http://localhost:3000`
- **Sidekiq** (processamento em background)
- **PostgreSQL** e **Redis** (já rodando em background)

### Opção 2: Rodar localmente (sem Docker)

1. Certifique-se de que PostgreSQL e Redis estão rodando localmente
2. Configure as variáveis de ambiente:

```bash
export DATABASE_URL=postgresql://postgres:postgres@localhost:5432/desafio_tecnico_1_development
export REDIS_URL=redis://localhost:6379/0
```

3. Inicie o servidor Rails:

```bash
bundle exec rails server
```

4. Em outro terminal, inicie o Sidekiq:

```bash
bundle exec sidekiq
```

## 📖 Como usar o sistema

### 1. Acessar a aplicação

Abra seu navegador e acesse: **http://localhost:3000**

### 2. Enviar um arquivo .eml para processamento

1. Na página inicial, você verá o formulário de upload
2. Os campos **Remetente** e **Assunto** são opcionais (serão extraídos automaticamente do arquivo .eml se não informados)
3. Selecione um arquivo `.eml` no campo "Arquivo .eml"
4. Clique em "Enviar para processamento"
5. O processamento será executado em background via Sidekiq

### 3. Visualizar os resultados

#### Lista de Clientes (`/customers`)

Acesse a aba **"Customers"** no menu de navegação para ver:
- Todos os clientes extraídos automaticamente dos e-mails processados
- Informações como nome, e-mail, telefone, código do produto e assunto
- Quantidade de e-mails associados a cada cliente

#### Logs de Processamento (`/processing_logs`)

Acesse a aba **"Logs"** no menu de navegação para ver:
- Histórico completo de todos os processamentos
- Status de cada processamento (sucesso ou falha)
- Dados extraídos de cada e-mail
- Mensagens de erro (quando houver)
- Possibilidade de associar um cliente manualmente a um e-mail processado

#### Sidekiq Web UI (`/sidekiq`)

Acesse a aba **"Sidekiq"** no menu de navegação para:
- Monitorar jobs em processamento
- Ver estatísticas (processados, falhas, retries)
- Gerenciar filas de jobs

## 🔧 Como subir o ambiente completo

### Usando Docker Compose (Recomendado)

```bash
# 1. Subir PostgreSQL e Redis
docker compose up -d postgres redis

# 2. Criar e migrar o banco de dados
docker compose run --rm web bundle exec rails db:create db:migrate

# 3. Subir Rails e Sidekiq
docker compose up web sidekiq
```

### Verificar se os serviços estão rodando

```bash
docker compose ps
```

Você deve ver:
- `desafio_postgres` - rodando e saudável
- `desafio_redis` - rodando e saudável
- `desafio_web` - rodando (Rails)
- `desafio_sidekiq` - rodando (Sidekiq)

## 🧪 Executar testes

O projeto utiliza RSpec para testes. Para executar:

```bash
# Todos os testes
bundle exec rspec

# Testes de um arquivo específico
bundle exec rspec spec/models/customer_spec.rb

# Testes de um diretório
bundle exec rspec spec/models/

# Com formatação detalhada
bundle exec rspec --format documentation
```

Para mais informações sobre testes, consulte o arquivo `COMO_RODAR_TESTES.md`.

## 📁 Estrutura do Projeto

```
app/
├── controllers/          # Controllers da aplicação
│   ├── uploads_controller.rb
│   ├── customers_controller.rb
│   └── processing_logs_controller.rb
├── models/               # Modelos do banco de dados
│   ├── customer.rb
│   ├── email_message.rb
│   └── processing_log.rb
├── jobs/                 # Background jobs
│   └── email_processing_job.rb
└── services/             # Lógica de negócio
    └── email_processing/
        ├── processor.rb           # Classe de processamento
        ├── base_parser.rb         # Classe base de parser
        ├── parser_registry.rb     # Registro de parsers
        └── parsers/
            ├── fornecedor_a_parser.rb
            └── parceiro_b_parser.rb

spec/                     # Testes RSpec
config/
├── database.yml         # Configuração do banco
└── routes.rb            # Rotas da aplicação
```

## 🔍 Funcionalidades Principais

### Processamento de E-mails

- Upload de arquivos `.eml`
- Processamento assíncrono via Sidekiq
- Extração automática de informações (nome, e-mail, telefone, código do produto, assunto)
- Criação automática de clientes a partir dos dados extraídos
- Armazenamento do arquivo `.eml` para permitir reprocessamento

### Parsers

O sistema suporta múltiplos parsers para diferentes formatos de e-mail:
- **FornecedorAParser**: Para e-mails do Fornecedor A
- **ParceiroBParser**: Para e-mails do Parceiro B

Novos parsers podem ser facilmente adicionados criando uma nova classe que herda de `EmailProcessing::BaseParser`.

### Logs Persistentes

Todos os processamentos são registrados em logs persistentes, incluindo:
- Arquivo processado
- Informações extraídas
- Erros (se houver)
- Status do processamento

## 🛠️ Comandos Úteis

### Docker Compose

```bash
# Parar todos os serviços
docker compose down

# Parar e remover volumes (apaga dados)
docker compose down -v

# Ver logs
docker compose logs -f web
docker compose logs -f sidekiq

# Reiniciar um serviço específico
docker compose restart sidekiq
```

### Rails

```bash
# Console Rails
docker compose run --rm web bundle exec rails console
# ou localmente: bundle exec rails console

# Limpar métricas do Sidekiq
docker compose run --rm web bundle exec rails runner "require 'sidekiq/api'; Sidekiq::Stats.new.reset; Sidekiq::Queue.all.each(&:clear)"
```

## 📝 Notas Importantes

- Os campos **Remetente** e **Assunto** no formulário de upload são opcionais
- O remetente será extraído automaticamente do arquivo `.eml` se não for informado
- O processamento ocorre em background, então pode levar alguns segundos para aparecer nos resultados
- Se um e-mail não tiver parser configurado, o processamento falhará com mensagem apropriada
- É necessário extrair ao menos **e-mail ou telefone** do cliente para que o processamento seja considerado bem-sucedido

## 🐛 Solução de Problemas

### Erro ao conectar no banco de dados

Verifique se o PostgreSQL está rodando:
```bash
docker compose ps postgres
```

### Jobs não estão sendo processados

Verifique se o Sidekiq está rodando:
```bash
docker compose ps sidekiq
docker compose logs sidekiq
```

### Erro de autoload de módulos

Se encontrar erros como `NameError: uninitialized constant EmailProcessing`, reinicie o Sidekiq:
```bash
docker compose restart sidekiq
```

## 📚 Tecnologias Utilizadas

- **Ruby 3.4.5**
- **Rails 8.1.1**
- **PostgreSQL 15**
- **Redis 7**
- **Sidekiq** (processamento em background)
- **Active Storage** (armazenamento de arquivos)
- **RSpec** (testes)

# desafio-tecnico
