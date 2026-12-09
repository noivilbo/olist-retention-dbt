{{ config(post_hook="{{ export_csv() }}") }}

-- H1: pedidos atrasados recebem notas menores?
select
    case when is_late then 'atrasado' else 'no_prazo' end as delivery_status,
    count(*)                                              as n_orders,
    round(avg(review_score), 2)                           as avg_score,
    round(100.0 * avg(is_low_score::int), 1)              as pct_low_score,
    count(*) filter (where review_score = 1)              as n_score_1,
    count(*) filter (where review_score = 2)              as n_score_2,
    count(*) filter (where review_score = 3)              as n_score_3,
    count(*) filter (where review_score = 4)              as n_score_4,
    count(*) filter (where review_score = 5)              as n_score_5
from {{ ref('fct_orders') }}
where review_score is not null     -- pedidos sem avaliação ficam fora (decisão 6)
group by is_late
order by is_late desc
