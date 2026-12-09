-- Decisão 10: recompra exige data POSTERIOR ao primeiro dia (mesmo dia = mesma compra).
select customer_unique_id, first_order_date, second_purchase_date
from {{ ref('fct_customer_retention') }}
where second_purchase_date is not null
  and second_purchase_date <= first_order_date
