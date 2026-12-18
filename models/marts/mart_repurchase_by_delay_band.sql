{{ config(post_hook="{{ export_csv() }}") }}

-- H2 por faixa de atraso do primeiro pedido.
-- IC 95% de Wilson (melhor que o intervalo normal quando a taxa é pequena, como aqui).
with base as (

    select
        case
            when first_order_delay_days <= 0 then 0
            when first_order_delay_days <= 3 then 1
            when first_order_delay_days <= 7 then 2
            else 3
        end as band_order,
        repurchased_within_window
    from {{ ref('fct_customer_retention') }}
    where is_in_retention_base

),

agg as (

    select
        band_order,
        count(*)                                         as n_customers,
        count(*) filter (where repurchased_within_window) as n_repurchasers
    from base
    group by band_order

),

wilson as (

    select
        *,
        n_repurchasers::double / n_customers as p,
        1.96 * 1.96                          as z2
    from agg

)

select
    case band_order
        when 0 then 'No prazo'
        when 1 then '1 a 3 dias'
        when 2 then '4 a 7 dias'
        else '8 dias ou mais'
    end                                                                       as delay_band,
    band_order,
    n_customers,
    n_repurchasers,
    round(100.0 * p, 2)                                                       as repurchase_rate_pct,
    round(100.0 * (p + z2 / (2 * n_customers)
        - 1.96 * sqrt(p * (1 - p) / n_customers + z2 / (4 * n_customers * n_customers)))
        / (1 + z2 / n_customers), 2)                                          as ci95_low_pct,
    round(100.0 * (p + z2 / (2 * n_customers)
        + 1.96 * sqrt(p * (1 - p) / n_customers + z2 / (4 * n_customers * n_customers)))
        / (1 + z2 / n_customers), 2)                                          as ci95_high_pct
from wilson
order by band_order
