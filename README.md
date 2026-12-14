# Cofrinho Digital

Projeto do **Desafio 3 — Meu Gerenciador Financeiro**.

- **Integrante:** Marcos André Lima Pinheiro


## Descrição

O Cofrinho Digital é um gerenciador financeiro feito em Dart que roda no terminal.
Com ele dá pra cadastrar receitas e despesas, ver todas as movimentações, filtrar,
remover e acompanhar o saldo e os gastos de cada categoria.

Os dados ficam salvos só na memória enquanto o programa está aberto (não usei banco de dados).

## Funcionalidades

- Cadastro de receitas e despesas (descrição, valor e categoria)
- Cada movimentação recebe um ID único
- Listagem de todas as movimentações
- Filtro por tipo (receita ou despesa) e por categoria
- Remoção pelo ID, com confirmação
- Resumo com total de receitas, total de despesas, saldo e gastos por categoria
- O resumo tem uma simulação de carregamento usando `Future.delayed`
- Opção para carregar dados de exemplo e testar mais rápido
- Validação das entradas:
  - o valor tem que ser um número positivo (aceita `150`, `150.75`, `150,75` ou `1.500,75`)
  - descrição e categoria não podem ser vazias
  - opção inválida ou ID que não existe mostram uma mensagem de erro e o programa continua
- Valores mostrados em reais com duas casas decimais (o saldo pode ficar negativo)

## Organização do projeto

- `bin/gerenciador_financeiro.dart`: arquivo principal (função `main`)
- `lib/src/models/movimentacao.dart`: classe `Movimentacao` e o enum `TipoMovimentacao`
- `lib/src/services/gerenciador_financeiro.dart`: regras financeiras (List das movimentações, Map dos gastos por categoria e o resumo assíncrono)
- `lib/src/ui/app_console.dart`: menu e telas do terminal
- `lib/src/utils/`: funções para validar as entradas e formatar os valores
- `lib/src/excecoes.dart`: exceções usadas no tratamento de erros
- `test/`: testes automatizados

## Como executar

É preciso ter o Dart SDK instalado.

```bash
cd gerenciador_financeiro
dart pub get
dart run
```

Para rodar os testes:

```bash
dart test
```
