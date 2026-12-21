# Entrega atrasada faz o cliente não voltar?

[![ci](https://github.com/noivilbo/olist-retention-dbt/actions/workflows/ci.yml/badge.svg)](https://github.com/noivilbo/olist-retention-dbt/actions/workflows/ci.yml)
[Documentação do dbt e grafo de linhagem](https://noivilbo.github.io/olist-retention-dbt/)

**Quando a entrega atrasa, o cliente volta a comprar?**
Este projeto responde a pergunta com o primeiro pedido de cerca de 93 mil clientes do marketplace brasileiro Olist (2017-2018).
A comparação de recompra usa os 56.192 que tiveram 180 dias completos de observação.

Ele refaz, com **dbt + DuckDB**, a análise do repositório
[noivilbo/olist-customer-retention-analysis](https://github.com/noivilbo/olist-customer-retention-analysis).

## A resposta, em poucas palavras

Resultado desta análise:

- **A nota despenca.** Entre os pedidos atrasados, 62% recebem nota 1 ou 2. Entre os pontuais, só 9%.
- **A recompra cai pouco, e não dá para ter certeza.** Os clientes com pedido atrasado voltam um pouco menos (1,6% contra 2,0% em 180 dias). A margem de erro mal exclui o zero.
- **Quase ninguém volta, atrasado ou não.** Menos de 3% dos clientes compram de novo em 6 meses.

Conclusão: melhorar a entrega vale pela satisfação do cliente, mas não resolve sozinho a baixa recompra.

| Pergunta | Atrasados | No prazo | Diferença | IC 95% da diferença |
| --- | --- | --- | --- | --- |
| Nota 1 ou 2 (H1) | 62,4% | 9,3% | +53,2 p.p. | [52,0; 54,4] |
| Recompra em 180 dias (H2) | 1,6% | 2,0% | −0,4 p.p. | [−0,8; −0,01] |

IC 95% é a margem de erro da diferença (método de Agresti-Caffo, calculado em SQL em `mart_delay_effect_summary`). Se a margem inclui zero, a diferença pode ser acaso.

### A conclusão depende da janela de 180 dias?

Não. Repeti a conta da recompra com janelas de 90, 120 e 180 dias (`python scripts/sensitivity.py`):

| Janela (dias) | Atrasados | No prazo | Recompra atrasados | Recompra no prazo | Diferença | IC 95% |
| --- | --- | --- | --- | --- | --- | --- |
| 90 | 5.727 | 69.719 | 1,01% | 1,32% | −0,31 p.p. | [−0,57; −0,02] |
| 120 | 5.328 | 64.103 | 1,18% | 1,57% | −0,39 p.p. | [−0,68; −0,07] |
| 180 | 3.958 | 52.234 | 1,57% | 2,01% | −0,44 p.p. | [−0,83; −0,01] |

Em todas as janelas, os atrasados recompram menos (cerca de 22% a 25% menos). Mas a diferença é pequena, e em 180 dias a margem de erro chega a −0,01, colada no zero. Isso mostra uma associação, não prova que o atraso causa a perda.

### O resultado muda se compararmos clientes parecidos?

Pouco. A regressão compara atrasados e pontuais descontando valor, frete, estado e produto. A razão de chances é 0,77, quase igual à de antes (0,78). Abaixo de 1, o cliente atrasado recompra menos. A margem de erro vai de 0,59 a 1,00, encostando no 1, então a evidência continua fraca.

![Razão de chances de recompra, bruta e ajustada](images/regressao_logistica.png)

### Atraso maior afasta mais o cliente?

Não de forma clara. No gráfico, os grupos com atraso (1 a 3, 4 a 7 e 8 dias ou mais) voltam um pouco menos que o grupo no prazo. Mas as faixas de erro se misturam, e atrasos grandes não parecem afastar mais do que os pequenos.

![Tempo até a segunda compra, por atraso do primeiro pedido](images/kaplan_meier.png)

![Notas por pontualidade da entrega e recompra em 180 dias](images/h1_h2.png)

## Como o projeto está montado

```mermaid
flowchart LR
    A["CSVs do Kaggle<br/>data/raw"] --> B["staging<br/>tipagem"]
    B --> C["intermediate<br/>regras de negócio"]
    C --> D["marts<br/>fatos, dimensões e métricas"]
    D --> E["Notebook Jupyter<br/>estatística e figuras"]
    D --> F["exports/*.csv"]
    F --> G["Tableau Public<br/>dashboard"]
    subgraph dbt + DuckDB
        B
        C
        D
    end
```

## Por que este repositório existe

O [olist-customer-retention-analysis](https://github.com/noivilbo/olist-customer-retention-analysis) responde a pergunta em pandas.
Este repositório torna a análise reproduzível (regras em SQL versionado, testes automáticos, parâmetros que se mudam por linha de comando)
e acrescenta o que o original não tem: análise por faixa de atraso, controles estatísticos, curvas de tempo até a recompra e um dashboard.

## Como rodar

Você precisa de Python instalado, do `make` e dos arquivos do
[dataset no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

**1. Instale** (cria o ambiente e instala dbt, DuckDB e as demais dependências)

```bash
python -m venv .venv
source .venv/bin/activate          # no Windows: .venv\Scripts\Activate.ps1
make setup
```

**2. Teste sem baixar nada** (dados inventados, só para ver o projeto funcionando)

```bash
make build-sample
```

**3. Rode com os dados reais:** coloque os arquivos `.csv` do Kaggle na pasta `data/raw/` e rode

```bash
make build
```

Isso prepara os dados e confere se está tudo certo. O resultado fica no arquivo `olist.duckdb`.

**4. Veja os resultados**

```bash
make notebook
```

Abra o `01_analise.ipynb` e clique em "Run All". Ele responde às perguntas em português e gera os gráficos na pasta `images/`.

> Sem `make`? Os comandos de cada passo estão em [`docs/detalhes_tecnicos.md`](docs/detalhes_tecnicos.md).

## Exportação para o Tableau

Os marts também são exportados em CSV para a pasta `exports/` a cada `dbt build`, para alimentar um dashboard
no Tableau (em desenvolvimento). Para desligar: `dbt build --profiles-dir . --vars "{export_csv: false}"` (aspas duplas funcionam no PowerShell, no cmd e no bash).

## Documentação

- [`docs/resumo_executivo.md`](docs/resumo_executivo.md): resumo de uma página, com achados, recomendação, impacto estimado e limitações.
- [`docs/decisions.md`](docs/decisions.md): cada regra de negócio (quem é "cliente", o que é "pedido válido", janela de observação, o que conta como recompra) justificada com números. Os comentários no código citam essas regras como "decisão N".
- [`docs/detalhes_tecnicos.md`](docs/detalhes_tecnicos.md): arquitetura dbt, setup do DuckDB, testes e onde cada decisão foi implementada.

## Dados e licença

Dados: [Olist no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), licença CC BY-NC-SA 4.0 (não estão neste repositório).
Análise original: noivilbo/olist-customer-retention-analysis (MIT).
