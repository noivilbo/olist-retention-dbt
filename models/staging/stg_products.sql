select
    product_id,
    nullif(product_category_name, '') as product_category_name
from {{ source('olist', 'products') }}
