# Entrega atrasada faz o cliente não voltar?

Uma análise de 96 mil pedidos do marketplace brasileiro Olist (2017-2018) para responder uma pergunta simples:
**quando a entrega atrasa, o cliente compra menos de novo?**

Este projeto refaz, com **dbt + DuckDB**, a análise do repositório
[noivilbo/olist-customer-retention-analysis](https://github.com/noivilbo/olist-customer-retention-analysis).

## A resposta, em poucas palavras

Resultado desta análise:

- **A nota despenca.** Entre os pedidos atrasados, 62% recebem nota 1 ou 2. Entre os pontuais, só 9%.
- **A recompra cai pouco.** Os clientes com pedido atrasado voltam um pouco menos (1,6% contra 2,0%), mas são poucos casos, então não dá para ter certeza.
- **Quase ninguém volta, atrasado ou não.** Menos de 3% dos clientes compram de novo em 6 meses.

Conclusão: melhorar a entrega vale pela satisfação do cliente, mas não resolve sozinho a baixa recompra.

![Notas por pontualidade da entrega e recompra em 180 dias](images/h1_h2.png)

## Como rodar

Você precisa de Python instalado e dos arquivos do
[dataset no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

**1. Instale as ferramentas**

```bash
python -m venv .venv
source .venv/bin/activate          # no Windows: .venv\Scripts\Activate.ps1
pip install -r requirements-notebook.txt
```

**2. Coloque os arquivos `.csv` do Kaggle na pasta `data/raw/` e rode:**

```bash
dbt build --profiles-dir .
```

Isso prepara os dados e confere se está tudo certo. O resultado fica no arquivo `olist.duckdb`.

**3. Veja os resultados**

```bash
cd notebooks
jupyter notebook
```

Abra o `01_analise.ipynb` e clique em "Run All". Ele responde às perguntas em português e gera os gráficos na pasta `images/`.

> Quer testar sem baixar o dataset? Rode `python scripts/generate_sample_data.py data/sample` e depois
> `OLIST_RAW_DIR=data/sample dbt build --profiles-dir .`. Os dados são inventados, só servem para ver o projeto funcionando.

## Exportação para o Tableau

Os marts também são exportados em CSV para a pasta `exports/` a cada `dbt build`, para alimentar um dashboard
no Tableau (em desenvolvimento). Para desligar: `dbt build --profiles-dir . --vars '{export_csv: false}'`.

## Documentação

- [`docs/decisions.md`](docs/decisions.md): cada regra de negócio (quem é "cliente", o que é "pedido válido", janela de observação, o que conta como recompra) justificada com números. Os comentários no código citam essas regras como "decisão N".
- [`docs/detalhes_tecnicos.md`](docs/detalhes_tecnicos.md): arquitetura dbt, setup do DuckDB, testes e onde cada decisão foi implementada.

## Dados e licença

Dados: [Olist no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), licença CC BY-NC-SA 4.0 (não estão neste repositório).
Análise original: noivilbo/olist-customer-retention-analysis (MIT).
