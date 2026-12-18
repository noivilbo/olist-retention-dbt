"""Roda o pipeline com várias janelas de recompra e imprime uma tabela em Markdown.

Mostra se a conclusão de H2 muda quando a janela muda (decisão 11).
Usa um banco temporário por janela, então não mexe no olist.duckdb.

Uso (na raiz do projeto, com o ambiente virtual ativo):
    python scripts/sensitivity.py 90 120 180
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

import duckdb

dbt = shutil.which("dbt")
if dbt is None:
    sys.exit("dbt não encontrado. Ative o ambiente virtual antes de rodar.")

janelas = [int(x) for x in sys.argv[1:]] or [90, 120, 180]
linhas = []

for dias in janelas:
    banco = Path(f"sensibilidade_{dias}.duckdb")
    banco.unlink(missing_ok=True)
    env = {**os.environ, "DUCKDB_PATH": str(banco)}
    # Os testes unitários fixam a janela em 180 dias, por isso ficam de fora aqui.
    subprocess.run(
        [dbt, "build", "--profiles-dir", ".", "--exclude", "test_type:unit",
         "--vars", f"{{repurchase_window_days: {dias}, export_csv: false}}"],
        check=True, env=env, stdout=subprocess.DEVNULL,
    )
    con = duckdb.connect(str(banco), read_only=True)
    linhas.append((dias, *con.execute(
        "select n_late, n_ontime, rate_late_pct, rate_ontime_pct, diff_pp, ci95_low_pp, ci95_high_pp "
        "from mart_delay_effect_summary where metric like 'H2%'").fetchone()))
    con.close()
    banco.unlink(missing_ok=True)

print("| Janela (dias) | Clientes atrasados | Clientes no prazo | Recompra atrasados | Recompra no prazo | Diferença (p.p.) | IC 95% (p.p.) |")
print("| --- | --- | --- | --- | --- | --- | --- |")
for d, n_a, n_p, r_a, r_p, diff, lo, hi in linhas:
    print(f"| {d} | {n_a:,} | {n_p:,} | {r_a:.2f}% | {r_p:.2f}% | {diff:+.2f} | [{lo:+.2f}; {hi:+.2f}] |")
