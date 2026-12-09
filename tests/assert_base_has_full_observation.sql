-- Decisão 9: todo cliente da base teve a janela inteira de observação.
select customer_unique_id, first_order_date
from {{ ref('fct_customer_retention') }}
where is_in_retention_base
  and first_order_date > date '{{ var("window_end") }}' - {{ var('repurchase_window_days') }}
