-- As faixas de atraso devem cobrir exatamente a base de retenção (nenhum cliente perdido ou repetido).
with bands as (
    select sum(n_customers) as n from {{ ref('mart_repurchase_by_delay_band') }}
),
base as (
    select count(*) as n from {{ ref('fct_customer_retention') }} where is_in_retention_base
)
select bands.n as n_bands, base.n as n_base
from bands, base
where bands.n <> base.n
