{{ config(post_hook="{{ export_csv() }}") }}

-- Uma linha por cliente (customer_unique_id).
--
-- Regras (decisões 9-14):
--   * primeiro pedido = primeiro pedido ENTREGUE e válido
--   * pedidos feitos no mesmo DIA do primeiro contam como uma só compra
--   * recompra = novo pedido em data posterior à do primeiro dia
--   * cliente é "atrasado" se QUALQUER pedido do primeiro dia atrasou
--   * só entra na base quem teve a janela inteira de observação
--     (primeiro pedido <= window_end - repurchase_window_days)
with orders as (

    select
        customer_unique_id,
        purchase_date,
        is_late,
        delay_days,
        min(purchase_date) over (partition by customer_unique_id) as first_order_date
    from {{ ref('int_valid_orders') }}

),

first_day as (

    select
        customer_unique_id,
        first_order_date,
        count(*)         as orders_on_first_day,
        bool_or(is_late) as first_order_late,
        max(delay_days)  as first_order_delay_days   -- o maior atraso entre os pedidos do primeiro dia
    from orders
    where purchase_date = first_order_date
    group by 1, 2

),

repurchase as (

    select
        customer_unique_id,
        min(purchase_date) as second_purchase_date
    from orders
    where purchase_date > first_order_date
    group by 1

),

joined as (

    select
        f.customer_unique_id,
        f.first_order_date,
        strftime(f.first_order_date, '%Y-%m')                       as cohort_month,
        f.orders_on_first_day,
        f.first_order_late,
        f.first_order_delay_days,
        r.second_purchase_date,
        date_diff('day', f.first_order_date, r.second_purchase_date) as days_to_repurchase
    from first_day f
    left join repurchase r using (customer_unique_id)

)

select
    *,
    coalesce(days_to_repurchase <= {{ var('repurchase_window_days') }}, false)
        as repurchased_within_window,
    first_order_date <= date '{{ var("window_end") }}' - {{ var('repurchase_window_days') }}
        as is_in_retention_base
from joined
