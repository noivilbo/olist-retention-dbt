select
    order_id,
    cast(payment_sequential as integer)    as payment_sequential,
    payment_type,
    try_cast(payment_value as double)      as payment_value
from {{ source('olist', 'order_payments') }}
