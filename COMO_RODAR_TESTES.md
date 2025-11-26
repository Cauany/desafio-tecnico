# Como Rodar os Testes

## Comandos Básicos

### Rodar todos os testes
```bash
bundle exec rspec
```

### Rodar um arquivo específico
```bash
bundle exec rspec spec/models/customer_spec.rb
```

### Rodar um teste específico (por linha)
```bash
bundle exec rspec spec/models/customer_spec.rb:10
```

### Rodar testes de um diretório
```bash
bundle exec rspec spec/models/
bundle exec rspec spec/services/
bundle exec rspec spec/jobs/
```

### Rodar com formatação detalhada
```bash
bundle exec rspec --format documentation
```

### Rodar apenas testes que falharam na última execução
```bash
bundle exec rspec --only-failures
```

### Rodar testes em modo watch (re-executa quando arquivos mudam)
```bash
bundle exec rspec --watch
```

## Opções Úteis

- `--format documentation` - Mostra descrições dos testes
- `--color` - Mostra cores no output
- `--fail-fast` - Para na primeira falha
- `--seed 1234` - Usa seed específico para reproduzir ordem aleatória

## Exemplo Completo
```bash
bundle exec rspec spec/models/customer_spec.rb --format documentation --color
```

