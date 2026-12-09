select
    order_id,
    cast(order_item_id as integer)      as order_item_id,
    product_id,
    seller_id,
    try_cast(price as double)           as price,
    try_cast(freight_value as double)   as freight_value
from {{ source('olist', 'order_items') }}
