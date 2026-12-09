-- Decisão 2: agregar itens ANTES de juntar com pagamentos.
-- Juntar as duas tabelas direto multiplica linhas e infla a receita (~4,5%).
select
    order_id,
    count(*)                         as n_items,
    sum(price)                       as items_value,
    sum(freight_value)               as freight_value
from {{ ref('stg_order_items') }}
group by order_id
