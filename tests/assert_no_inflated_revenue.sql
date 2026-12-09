-- Decisão 2: agregar itens antes de juntar não pode alterar a soma de preços.
-- Falha se a soma em fct_orders diferir da soma direta dos itens dos mesmos pedidos.
with direct as (
    select sum(i.price) as total
    from {{ ref('stg_order_items') }} i
    where i.order_id in (select order_id from {{ ref('fct_orders') }})
),
modeled as (
    select sum(items_value) as total from {{ ref('fct_orders') }}
)
select d.total as direct_total, m.total as modeled_total
from direct d, modeled m
where abs(d.total - m.total) > 0.01
