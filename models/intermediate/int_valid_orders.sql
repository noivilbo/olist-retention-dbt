-- Pedidos válidos para a análise (decisões 1, 4, 5, 7, 8, 13).
--   * entregues e com data de entrega preenchida
--   * compra dentro da janela [window_start, window_end]
--   * cliente identificado por customer_unique_id
--   * atraso medido por DATA (a data estimada vem sempre às 00:00)
with orders as (

    select
        o.order_id,
        o.customer_id,
        c.customer_unique_id,
        c.customer_state,
        cast(o.purchased_at as date)           as purchase_date,
        cast(o.delivered_at as date)           as delivery_date,
        cast(o.estimated_delivery_at as date)  as estimated_delivery_date
    from {{ ref('stg_orders') }} o
    inner join {{ ref('stg_customers') }} c using (customer_id)
    where o.order_status = 'delivered'
      and o.delivered_at is not null
      and cast(o.purchased_at as date)
          between date '{{ var("window_start") }}' and date '{{ var("window_end") }}'

)

select
    *,
    delivery_date > estimated_delivery_date                          as is_late,
    date_diff('day', estimated_delivery_date, delivery_date)         as delay_days  -- positivo = dias de atraso
from orders
