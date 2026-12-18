-- Um pedido pode ter vários itens, categorias e vendedores.
-- Para análise por categoria e estado do vendedor, usamos o item de maior preço
-- (desempate pelo menor order_item_id). Resultado: uma linha por order_id.
select
    i.order_id,
    coalesce(t.product_category_name_english, p.product_category_name, 'unknown') as product_category,
    s.seller_state
from {{ ref('stg_order_items') }} i
left join {{ ref('stg_products') }} p using (product_id)
left join {{ ref('stg_product_category_translation') }} t
    on p.product_category_name = t.product_category_name
left join {{ ref('stg_sellers') }} s using (seller_id)
qualify row_number() over (
    partition by i.order_id
    order by i.price desc nulls last, i.order_item_id
) = 1
