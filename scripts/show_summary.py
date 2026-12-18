"""Mostra o resumo de H1 e H2 (com intervalo de confiança de 95%) direto do banco.

Uso, na raiz do projeto, depois de `make build`:
    python scripts/show_summary.py
"""
import os

import duckdb

banco = os.environ.get("DUCKDB_PATH", "olist.duckdb")
con = duckdb.connect(banco, read_only=True)
con.sql(
    "select metric, n_late, n_ontime, rate_late_pct, rate_ontime_pct, "
    "diff_pp, ci95_low_pp, ci95_high_pp from mart_delay_effect_summary"
).show()
