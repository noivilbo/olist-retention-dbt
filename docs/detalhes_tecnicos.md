# Detalhes técnicos (dbt + DuckDB)

> Este é o material de referência para quem quer entender o projeto por dentro. Para começar, leia o [README](../README.md).

## Visão geral

Reimplementação em **dbt + DuckDB** do projeto
[noivilbo/olist-customer-retention-analysis](https://github.com/noivilbo/olist-customer-retention-analysis),
que originalmente usa notebooks Python (pandas). Toda a preparação dos dados, as regras de negócio e as métricas
agora são SQL versionado, testado e documentado.

Duas hipóteses, as mesmas do projeto original:

1. **H1**: pedidos atrasados recebem notas menores.
2. **H2**: clientes cujo primeiro pedido atrasou recompram menos (janela de 180 dias).

## Como reproduzir

```bash
python -m venv .venv && source .venv/bin/activate     # Windows: .venv\Scripts\Activate.ps1
make setup          # sem make: pip install -r requirements-notebook.txt
```

1. Baixe o [dataset no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e coloque os CSVs em `data/raw/`.
2. Rode o pipeline completo (modelos + testes):

```bash
make build          # sem make: dbt deps --profiles-dir . && dbt build --profiles-dir .
```

3. Consulte os resultados no arquivo `olist.duckdb` (veja "Setup do DuckDB" abaixo):

```bash
python scripts/show_summary.py
```

Para ver a documentação e o grafo de linhagem: `dbt docs generate --profiles-dir . && dbt docs serve --profiles-dir .`

## Setup do DuckDB

O DuckDB é um banco **embutido**: não há servidor, instalação de banco nem usuário/senha. O "banco" é um único arquivo.

- **Instalação:** já vem com `make setup` (ou `pip install -r requirements-notebook.txt`); o pacote `dbt-duckdb` traz o `duckdb` Python.
- **Onde fica o banco:** `profiles.yml` aponta para `olist.duckdb` na raiz (mude com `DUCKDB_PATH`). O dbt cria o arquivo na primeira execução.
- **De onde vêm os dados:** os CSVs não são "carregados". Os modelos `staging` os leem com `read_csv` (via `external_location` em `models/sources.yml`) e gravam tabelas tipadas dentro do `olist.duckdb`.
- **CLI (opcional):** o comando `duckdb` é um programa separado (`brew install duckdb`, `winget install DuckDB.cli` ou [duckdb.org/install](https://duckdb.org/install)). Depois: `duckdb olist.duckdb` abre um shell SQL.
- **Uma regra importante:** o DuckDB aceita **um processo com escrita por vez**. Enquanto o `dbt build` roda, ninguém pode abrir o arquivo para escrita. Por isso o notebook conecta com `read_only=True` (vários leitores ao mesmo tempo são permitidos, e ele não bloqueia o dbt). Se aparecer erro de "lock", feche o outro processo (um shell do DuckDB aberto, por exemplo).
- **Para recomeçar do zero:** apague `olist.duckdb` e rode `dbt build` de novo.

## Notebook de análise estatística

`notebooks/01_analise.ipynb` lê os marts do DuckDB e faz o que o SQL não cobre:

- H1: Mann-Whitney e probabilidade de superioridade (o pontual tem nota maior em X% dos pares)
- H2: teste z de duas proporções, menor efeito detectável (80% de poder) e correção de Bonferroni
- Regressão logística da recompra, bruta e ajustada por valor, frete, estado e categoria (`mart_retention_features`)
- Curvas de Kaplan-Meier do tempo até a segunda compra, por faixa de atraso
- Receita de recompra em jogo, como faixa (melhor caso, estimativa e pior caso) a partir do IC 95%
- Figuras salvas em `images/`: `nota_por_atraso.png`, `recompra_por_atraso.png`, `margem_de_erro.png`, `coortes_recompra.png`, `regressao_logistica.png` e `kaplan_meier.png`
- Os testes estatísticos (Mann-Whitney, teste z, efeito mínimo detectável, Bonferroni) ficam no apêndice do notebook

```bash
make setup                          # instala as dependências e os pacotes do dbt (dbt deps)
make build                          # gera olist.duckdb (sem make: dbt build --profiles-dir .)
make notebook                       # abre o Jupyter; execute 01_analise.ipynb
```

O notebook não recalcula regras de negócio: elas ficam nos modelos dbt (uma única fonte de verdade).

### Sem o dataset real (teste do pipeline)

```bash
make build-sample
```

O `make build-sample` gera os dados e roda o pipeline em um banco separado (`olist_sample.duckdb`), então não toca no seu `olist.duckdb` nem na pasta `exports/`.

Sem `make`, no PowerShell:

```powershell
python scripts/generate_sample_data.py data/sample 6000
$env:OLIST_RAW_DIR = "data/sample"
$env:DUCKDB_PATH = "olist_sample.duckdb"
dbt build --profiles-dir . --vars "{export_csv: false}"
Remove-Item Env:OLIST_RAW_DIR, Env:DUCKDB_PATH
```

No bash: `OLIST_RAW_DIR=data/sample DUCKDB_PATH=olist_sample.duckdb dbt build --profiles-dir . --vars "{export_csv: false}"`.

Os dados sintéticos têm o mesmo esquema do Olist e incluem casos de borda (avaliações duplicadas,
pedidos cancelados, recompra no mesmo dia, comentários com quebra de linha), mas **os números não têm valor analítico**.

### Variáveis de ambiente

| Variável | Padrão | Uso |
| --- | --- | --- |
| `OLIST_RAW_DIR` | `data/raw` | pasta com os CSVs (relativa a onde o dbt roda) |
| `DUCKDB_PATH` | `olist.duckdb` | arquivo do banco DuckDB |

## Arquitetura

```mermaid
flowchart LR
    A["CSVs do Kaggle<br/>lidos direto pelo DuckDB"] --> B["staging<br/>tipagem (table)"]
    B --> C["intermediate<br/>regras de negócio (view)"]
    C --> D["marts<br/>tabelas finais (table)"]
    D --> E["Notebook Jupyter"]
    D --> F["exports/*.csv"]
    F --> G["Tableau Public"]
    subgraph dbt + DuckDB
        B
        C
        D
    end
```

| Camada | Modelo | O que faz |
| --- | --- | --- |
| staging | `stg_orders`, `stg_customers`, `stg_order_items`, `stg_order_payments`, `stg_order_reviews`, `stg_products`, `stg_sellers`, `stg_product_category_translation` | Lê os CSVs (via `external_location` do dbt-duckdb) e converte os tipos |
| intermediate | `int_order_reviews_latest` | Última avaliação por pedido |
| | `int_order_items_agg`, `int_order_payments_agg` | Itens e pagamentos agregados em 1 linha por pedido |
| | `int_order_main_item` | Item de maior preço de cada pedido, com categoria (traduzida) e estado do vendedor |
| | `int_valid_orders` | Pedidos entregues, na janela, com `customer_unique_id`, flag `is_late` e `delay_days` |
| marts | `fct_orders` | Um pedido por linha: nota, atraso, itens, pagamentos, estado do cliente, categoria do produto e estado do vendedor |
| | `dim_customers` | Um cliente por linha, com o estado do pedido mais recente |
| | `dim_date` | Calendário (uma linha por dia) |
| | `fct_customer_retention` | Um cliente por linha: primeiro pedido, atraso, recompra |
| | `mart_review_by_delay` | H1: notas por pontualidade |
| | `mart_repurchase_by_delay` | H2: recompra por pontualidade do 1º pedido |
| | `mart_delay_effect_summary` | Diferença em p.p. com IC 95% (Agresti-Caffo) para H1 e H2 |
| | `mart_cohort_repurchase` | Recompra acumulada (30 a 180 dias) por coorte mensal |
| | `mart_repurchase_by_delay_band` | Recompra por faixa de atraso (no prazo, 1 a 3, 4 a 7, 8+ dias), com IC de Wilson |
| | `mart_retention_features` | Um cliente por linha, com atraso, valor, frete, estado, categoria, evento e duração (regressão e Kaplan-Meier) |

## De onde vem cada decisão do projeto original

| Decisão original | Onde está implementada |
| --- | --- |
| Cliente = `customer_unique_id` (1) | `stg_customers`, `int_valid_orders` |
| Agregar itens/pagamentos antes de juntar (2) | `int_order_items_agg`, `int_order_payments_agg`; testes `unique` e `assert_no_inflated_revenue` |
| Só pedidos `delivered` com data de entrega (4, 5) | `int_valid_orders` |
| Última avaliação; pedidos sem nota fora de H1 (6) | `int_order_reviews_latest`, filtro em `mart_review_by_delay` |
| Janela 2017-01 a 2018-08 (7, 8) | vars `window_start` / `window_end` em `dbt_project.yml` |
| Primeiro pedido até `window_end - 180d` (9) | `is_in_retention_base` em `fct_customer_retention`; teste `assert_base_has_full_observation` |
| Mesmo dia = mesma compra (10) | `fct_customer_retention`; teste `assert_repurchase_after_first_day` |
| Janela de 180 dias (11) | var `repurchase_window_days` |
| Atrasado se qualquer pedido do 1º dia atrasou (12) | `bool_or(is_late)` em `fct_customer_retention` |
| Atraso por data, não por hora (13) | `int_valid_orders` |
| Primeiro pedido = primeiro entregue (14) | `fct_customer_retention` parte só de pedidos válidos |

Os parâmetros podem ser alterados sem mexer no SQL, por exemplo uma janela de 90 dias:

```bash
dbt build --profiles-dir . --vars "{repurchase_window_days: 90}"
```

## Testes

Ao todo, `dbt build` roda 79 testes de dados e 5 testes unitários.

- **Genéricos** (`unique`, `not_null`, `accepted_values`) nos modelos e nas fontes. O `unique` em `order_id` de `fct_orders` faz o papel do `validate="1:1"` do pandas.
- **Integridade** (`relationships` e `dbt_utils`): chaves entre fatos e dimensões, faixas de valores e intervalos de confiança coerentes.
- **Singulares** em `tests/`: janela de datas, recompra só em dia posterior, base com 180 dias completos de observação, soma de preços sem inflar, estado do cliente igual ao do próprio pedido e faixas de atraso que cobrem toda a base.
- **Unitários** (dbt 1.8 ou mais, em `models/marts/_unit_tests.yml`): cinco casos de borda de `fct_customer_retention`, como recompra no mesmo dia, no dia 180 e no dia 181.

## Scripts, CI e documentação publicada

- `scripts/generate_sample_data.py`: gera dados sintéticos (usados no CI e no `make build-sample`).
- `scripts/show_summary.py`: mostra o resumo de H1 e H2 com IC 95%.
- `scripts/sensitivity.py`: repete a H2 com janelas de 90, 120 e 180 dias.
- GitHub Actions (`.github/workflows/ci.yml`): a cada push e PR roda `dbt deps` e `dbt build` com dados sintéticos. Na `main`, também publica a documentação do dbt no GitHub Pages.

## Divisão de trabalho: dbt × notebook

O dbt cuida de tudo que é transformação e regra de negócio (incluindo o IC 95% da diferença de proporções, em SQL).
A inferência estatística (Mann-Whitney, poder e efeito mínimo detectável, Bonferroni, regressão logística e Kaplan-Meier) e as figuras ficam no notebook.

## Dataset e licenças

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — licença
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Os dados não estão neste repositório e não são cobertos pela licença do código.
Projeto original: noivilbo/olist-customer-retention-analysis (MIT).
