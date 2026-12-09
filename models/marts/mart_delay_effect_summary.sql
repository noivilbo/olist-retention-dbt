{{ config(post_hook="{{ export_csv() }}") }}

-- Diferença entre atrasados e no prazo, com intervalo de confiança de 95%
-- (Agresti-Caffo para diferença de proporções), para as duas hipóteses.
-- Valores em pontos percentuais.
with counts as (

    select
        'H1_nota_baixa'                                           as metric,
        count(*) filter (where is_late)                           as n_late,
        count(*) filter (where is_late and is_low_score)          as x_late,
        count(*) filter (where not is_late)                       as n_ontime,
        count(*) filter (where not is_late and is_low_score)      as x_ontime
    from {{ ref('fct_orders') }}
    where review_score is not null

    union all

    select
        'H2_recompra_' || {{ var('repurchase_window_days') }} || 'd',
        count(*) filter (where first_order_late),
        count(*) filter (where first_order_late and repurchased_within_window),
        count(*) filter (where not first_order_late),
        count(*) filter (where not first_order_late and repurchased_within_window)
    from {{ ref('fct_customer_retention') }}
    where is_in_retention_base

),

adjusted as (

    select
        *,
        (x_late   + 1.0) / (n_late   + 2) as p_late_adj,
        (x_ontime + 1.0) / (n_ontime + 2) as p_ontime_adj
    from counts

)

select
    metric,
    n_late,
    x_late,
    round(100.0 * x_late   / n_late,   2) as rate_late_pct,
    n_ontime,
    x_ontime,
    round(100.0 * x_ontime / n_ontime, 2) as rate_ontime_pct,
    round(100.0 * (x_late::double / n_late - x_ontime::double / n_ontime), 2) as diff_pp,
    round(100.0 * ((p_late_adj - p_ontime_adj) - 1.96 * sqrt(
        p_late_adj   * (1 - p_late_adj)   / (n_late   + 2) +
        p_ontime_adj * (1 - p_ontime_adj) / (n_ontime + 2))), 2) as ci95_low_pp,
    round(100.0 * ((p_late_adj - p_ontime_adj) + 1.96 * sqrt(
        p_late_adj   * (1 - p_late_adj)   / (n_late   + 2) +
        p_ontime_adj * (1 - p_ontime_adj) / (n_ontime + 2))), 2) as ci95_high_pp
from adjusted
order by metric
