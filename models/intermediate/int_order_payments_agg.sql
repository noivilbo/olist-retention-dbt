select
    order_id,
    count(*)                         as n_payments,
    sum(payment_value)               as payment_value
from {{ ref('stg_order_payments') }}
group by order_id
