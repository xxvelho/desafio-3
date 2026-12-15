# 🐷 Cofrinho

- **Projeto:** Desafio 3 — Meu Gerenciador Financeiro
- **Integrantes:** Elivelton Botelho Pinheiro e Mikael Cauã Silva Diniz Almeida
- **Trilha:** Desenvolvimento Mobile

## O gerenciador

O **Cofrinho** é um gerenciador financeiro que roda no terminal. Nele você registra o que entra e o que sai, consulta e filtra as movimentações e vê um resumo com o saldo e os gastos por categoria.

As movimentações ficam na memória: ao sair do programa, elas são apagadas.

### Exemplo do resumo

```
⏳ Carregando o resumo financeiro...

>> RESUMO FINANCEIRO
  Receitas                     R$ 2.000,00
  Despesas                     R$ 1.350,50
  Saldo                          R$ 649,50
🟢 Saldo positivo: o cofrinho está engordando!

>> GASTOS POR CATEGORIA
  Moradia                        R$ 900,00
  Alimentação                    R$ 350,50  (limite: R$ 300,00) 🚨 passou!
  Lazer                          R$ 100,00
```

## Demonstração

🎬 [Assista ao vídeo de demonstração](video_demonstracao.mp4) com o programa em execução no terminal.

## Como executar

É preciso ter o [Dart SDK](https://dart.dev/get-dart) 3.8 ou mais recente. Dentro da pasta do projeto:

```bash
dart run
```

Para rodar os testes automatizados:

```bash
dart test
```

## Funcionalidades

**Obrigatórias**

- Nome do gerenciador, mensagem de boas-vindas e menu que continua até a pessoa escolher sair.
- Cadastro de receitas e despesas com identificador único, descrição, valor, tipo e categoria.
- Listagem de todas as movimentações em uma tabela.
- Filtro por tipo (receita ou despesa) e por categoria.
- Remoção pelo identificador, com confirmação e saldo atualizado.
- Resumo com receitas, despesas, saldo e gastos por categoria, carregado de forma assíncrona.
- Validação: valores numéricos, positivos e finitos; descrição e categoria não podem ficar vazias; opções inválidas e identificadores inexistentes são avisados sem encerrar o programa.
- Valores em reais com duas casas decimais, incluindo saldo negativo.

**Extras**

- **Editar movimentação:** corrige descrição, valor ou categoria. Enter mantém o dado atual.
- **Limite por categoria:** define um teto de gasto e avisa quando uma despesa faz a categoria passar dele.

### Como digitar os valores

| Digitado | Entendido como |
|---|---|
| `1250` | R$ 1.250,00 |
| `1250,90` ou `1250.90` | R$ 1.250,90 |
| `1.250,90` ou `R$ 1.250,90` | R$ 1.250,90 |
| `1.500` | R$ 1.500,00 (o ponto separa os milhares) |

Na categoria, dá para escolher uma sugestão pelo número ou digitar outro nome. Maiúsculas e acentos não criam categorias repetidas: `alimentacao` e `Alimentação` são a mesma.

## Organização do código

```
desafio-3/
├── bin/
│   └── desafio_3.dart                # ponto de entrada: cria o gerenciador e abre o menu
├── lib/
│   ├── movimentacao.dart             # classe Movimentacao, tipos e validações
│   ├── gerenciador_financeiro.dart   # regras: cadastro, filtros, remoção, totais e limites
│   ├── resumo_financeiro.dart        # dados mostrados no resumo
│   ├── categorias.dart               # categorias sugeridas e comparação de nomes
│   ├── formatacao.dart               # leitura e exibição de valores em reais
│   ├── entrada.dart                  # leitura do terminal e validação das respostas
│   ├── telas.dart                    # textos e tabelas mostrados no terminal
│   ├── menu.dart                     # fluxo de cada opção do menu
│   └── desafio_3.dart                # exporta os arquivos da lib
└── test/                             # testes automatizados
```

### Onde está cada conceito

| Conceito | Onde |
|---|---|
| Classe com atributos e construtor | `Movimentacao` |
| Serviço com as regras financeiras | `GerenciadorFinanceiro` |
| `List` de movimentações | `_movimentacoes`, em `GerenciadorFinanceiro` |
| `Map` de despesas por categoria | `gastosPorCategoria()` |
| `Future`, `async`, `await` e `Future.delayed` | `carregarResumo()` e `Menu.executar()` |
| `try/catch` | `perguntar()`, `lerLinha()` e `Menu._executarOpcao()` |

## Testes realizados

Além dos testes automatizados (`dart test`, 46 testes passando), o programa foi executado no terminal com dados fictícios:

| Teste | Resultado |
|---|---|
| Cadastrar receitas e despesas e listar | Aparecem na tabela com ID, tipo, descrição, categoria e valor |
| Filtrar por receita, despesa e categoria | Mostra só os registros esperados |
| Filtrar por categoria sem registros | "Nenhuma movimentação encontrada." |
| Remover uma despesa | Pede confirmação e atualiza saldo e gastos por categoria |
| Remover ou editar o ID 99, que não existe | Avisa e pede outro ID |
| Despesas maiores que receitas | Saldo negativo, como `-R$ 150,00` |
| Abrir o resumo | "Carregando o resumo financeiro..." aparece antes do resultado |
| Valores `abc`, `-10`, `0`, `Infinity` e vazio | Avisa o problema e pergunta de novo |
| Descrição ou categoria vazia | Avisa e pergunta de novo |
| Opção `x` ou `99` no menu | "Opção inválida" e volta ao menu |
| Gasto igual ao limite e acima dele | Só avisa quando passa do limite |
| Ctrl+D no meio de um cadastro | Encerra com mensagem, sem erro |

## Uso de IA

Usamos o **Claude Code** (IA da Anthropic) no desenvolvimento.

- **Como ajudou:** Ajudou com o código, os testes e esta documentação a partir do enunciado do desafio e das nossas escolhas.
- **O que definimos:** o nome Cofrinho e os extras do projeto (edição de movimentações e limite por categoria).
- **Como o resultado foi verificado:** com `dart analyze`, `dart test` e execuções do programa no terminal, conferindo os totais com os valores cadastrados e testando entradas inválidas.
