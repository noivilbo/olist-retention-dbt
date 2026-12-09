-- Falha se algum pedido válido estiver fora da janela de análise.
select order_id, purchase_date
from {{ ref('fct_orders') }}
where purchase_date < date '{{ var("window_start") }}'
   or purchase_date > date '{{ var("window_end") }}'
