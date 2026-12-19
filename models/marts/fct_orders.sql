{{ config(post_hook="{{ export_csv() }}") }}

-- Uma linha por pedido válido, com nota, atraso, itens e pagamentos.
-- Todas as tabelas auxiliares já estão agregadas em 1 linha por order_id,
-- então os joins são 1:1 e não duplicam linhas (testado em _marts.yml).
select
    o.order_id,
    o.customer_unique_id,
    o.purchase_date,
    o.delivery_date,
    o.estimated_delivery_date,
    o.is_late,
    r.review_score,
    r.review_score <= {{ var('low_score_threshold') }}   as is_low_score,
    i.n_items,
    i.items_value,
    i.freight_value,
    p.payment_value,
    d.customer_state,
    m.product_category,
    m.seller_state,
    d.customer_state = m.seller_state                    as is_same_state
from {{ ref('int_valid_orders') }} o
left join {{ ref('int_order_reviews_latest') }}  r using (order_id)
left join {{ ref('int_order_items_agg') }}       i using (order_id)
left join {{ ref('int_order_payments_agg') }}    p using (order_id)
left join {{ ref('int_order_main_item') }}       m using (order_id)
left join {{ ref('dim_customers') }}             d using (customer_unique_id)
