-- O estado do cliente deve ser o do próprio pedido, não o do pedido mais recente da pessoa.
select f.order_id, f.customer_state as state_in_fct, c.customer_state as state_in_source
from {{ ref('fct_orders') }} f
inner join {{ ref('stg_orders') }} o using (order_id)
inner join {{ ref('stg_customers') }} c using (customer_id)
where f.customer_state is distinct from c.customer_state
