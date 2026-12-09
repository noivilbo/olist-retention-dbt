{{ config(post_hook="{{ export_csv() }}") }}

-- Recompra acumulada (%) por coorte mensal do primeiro pedido.
-- Equivalente à figura "coortes_recompra" do projeto original.
select
    cohort_month,
    count(*) as n_customers,
    {% for d in [30, 60, 90, 120, 150, 180] -%}
    round(100.0 * avg(case when days_to_repurchase <= {{ d }} then 1.0 else 0.0 end), 2)
        as cum_repurchase_{{ d }}d_pct{{ "," if not loop.last }}
    {% endfor %}
from {{ ref('fct_customer_retention') }}
where is_in_retention_base
group by cohort_month
order by cohort_month
