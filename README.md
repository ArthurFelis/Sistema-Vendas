# Sistema de Vendas

Banco de dados relacional de um sistema de vendas, em SQL (MySQL/MariaDB). Cobre clientes, funcionários, produtos, estoque, vendas e pagamentos, com regras de negócio em *triggers* e *stored procedures*.

Todo o projeto está em um único script: [`sistema_vendas.sql`](sistema_vendas.sql). Ele cria o banco `db_sistema_vendas`, as tabelas, os dados de exemplo, as rotinas, as consultas e os testes.

## Como executar

É necessário ter MySQL (5.7 ou superior) ou MariaDB.

```bash
git clone https://github.com/ArthurFelis/Sistema-Vendas.git
cd Sistema-Vendas
mysql -u root -p --force < sistema_vendas.sql
```

No MySQL Workbench, abra o arquivo e execute o script, desmarcando a opção de parar no primeiro erro (*Query > Stop Script Execution on Errors*).

> **Um erro é esperado.** Os testes tentam excluir uma venda finalizada para demonstrar o bloqueio, e o banco responde: `Não é permitido excluir uma venda já finalizada e processada!`. Sem o `--force`, a execução para nesse ponto e os testes seguintes não rodam.

Para executar o script novamente, apague o banco antes:

```sql
DROP DATABASE db_sistema_vendas;
```

## Tabelas

| Tabela | Conteúdo |
|---|---|
| `tb_cargo` | Cargos dos funcionários |
| `tb_funcionario` | Funcionários, admissão e salário |
| `tb_cliente` | Clientes e sua situação |
| `tb_endereco` | Endereços |
| `tb_cliente_endereco` | Ligação entre clientes e endereços (N:N) |
| `tb_categoria` | Categorias de produto |
| `tb_fornecedor` | Fornecedores |
| `tb_produto` | Produtos e preço de venda |
| `tb_historico_preco` | Alterações de preço |
| `tb_estoque` | Quantidade disponível por produto |
| `tb_movimentacao_estoque` | Registro das saídas de estoque |
| `tb_venda` | Cabeçalho das vendas |
| `tb_item_venda` | Itens de cada venda, com subtotal calculado |
| `tb_forma_pagamento` | Formas de pagamento |
| `tb_pagamento` | Pagamentos das vendas |

## Triggers

| Nome | Quando dispara | O que faz |
|---|---|---|
| `trg_baixa_estoque` | Após inserir um item de venda | Baixa o estoque e registra a movimentação |
| `trg_historico_preco` | Após atualizar um produto | Se o preço mudou, grava o valor antigo e o novo |
| `trg_bloqueia_exclusao_venda` | Antes de excluir uma venda | Impede a exclusão de vendas com status `Finalizada` |

## Procedures

| Nome | O que faz |
|---|---|
| `sp_abrir_venda` | Abre uma venda `Em Andamento` e devolve seu código |
| `sp_inserir_item_venda` | Adiciona um item com o preço atual e soma ao total da venda |
| `sp_reajustar_precos_categoria` | Aplica um percentual aos preços de uma categoria |

Exemplo de uso:

```sql
CALL sp_abrir_venda(1, 1, @venda);        -- cliente 1, funcionário 1
CALL sp_inserir_item_venda(@venda, 2, 2); -- produto 2, quantidade 2
CALL sp_reajustar_precos_categoria(1, 10.00); -- +10% na categoria 1
```

## Consultas incluídas

- Produtos com categoria e fornecedor (`INNER JOIN`)
- Todos os clientes e suas vendas (`LEFT JOIN`)
- Todos os funcionários e suas vendas (`RIGHT JOIN`)
- Itens vendidos, com cliente, produto e subtotal

## Limitações conhecidas

- A venda não verifica o saldo, então o estoque pode ficar negativo.
- Excluir um item de venda não devolve o produto ao estoque nem recalcula o total.
- Os itens de exemplo são inseridos antes da criação das triggers, por isso não baixam o estoque.
- Ainda não há procedure para registrar pagamento ou finalizar uma venda.
