{{ config(post_hook="{{ export_csv() }}") }}

-- H2: clientes cujo primeiro pedido atrasou recompram menos?
select
    case when first_order_late then 'atrasado' else 'no_prazo' end as first_order_status,
    count(*)                                                        as n_customers,
    count(*) filter (where repurchased_within_window)               as n_repurchasers,
    round(100.0 * avg(repurchased_within_window::int), 2)           as repurchase_rate_pct
from {{ ref('fct_customer_retention') }}
where is_in_retention_base
group by first_order_late
order by first_order_late desc
