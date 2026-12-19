{{ config(post_hook="{{ export_csv() }}") }}

-- Uma linha por pessoa (customer_unique_id), com cidade e estado do pedido mais recente.
-- A mesma pessoa pode ter mudado de cidade; o desempate é feito pelo pedido mais recente.
select
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
from {{ ref('stg_customers') }} c
inner join {{ ref('stg_orders') }} o using (customer_id)
qualify row_number() over (
    partition by c.customer_unique_id
    order by o.purchased_at desc nulls last, o.order_id desc
) = 1
