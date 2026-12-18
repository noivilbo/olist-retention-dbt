# Atalhos do projeto. Uso: make <comando>   (make help lista os comandos)
PYTHON  ?= python
DBT     ?= dbt
PROFILE := --profiles-dir .
SAMPLE  := data/sample

.DEFAULT_GOAL := help
.PHONY: help setup sample build build-sample test notebook docs clean

help:
	@echo Comandos disponiveis:
	@echo   make setup         instala as dependencias (Python e pacotes do dbt)
	@echo   make build         roda o pipeline com os dados reais do Kaggle
	@echo   make sample        gera dados sinteticos em $(SAMPLE)
	@echo   make build-sample  roda o pipeline com os dados sinteticos
	@echo   make test          roda so os testes
	@echo   make notebook      abre o Jupyter
	@echo   make docs          gera e abre a documentacao do dbt
	@echo   make clean         apaga target/ e dbt_packages/

setup:
	$(PYTHON) -m pip install -r requirements-notebook.txt
	$(DBT) deps $(PROFILE)

build:
	$(DBT) build $(PROFILE)

sample:
	$(PYTHON) scripts/generate_sample_data.py $(SAMPLE) 6000

# Variaveis so para este comando: nao tocam no banco real nem em exports/
build-sample: export OLIST_RAW_DIR = $(SAMPLE)
build-sample: export DUCKDB_PATH = olist_sample.duckdb
build-sample: sample
	$(DBT) build $(PROFILE) --vars "{export_csv: false}"

test:
	$(DBT) test $(PROFILE)

notebook:
	$(PYTHON) -m jupyter notebook notebooks/01_analise.ipynb

docs:
	$(DBT) docs generate $(PROFILE)
	$(DBT) docs serve $(PROFILE)

clean:
	$(DBT) clean $(PROFILE)
