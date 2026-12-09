-- customer_id muda a cada pedido; a pessoa real é customer_unique_id (decisão 1).
select
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
from {{ source('olist', 'customers') }}
