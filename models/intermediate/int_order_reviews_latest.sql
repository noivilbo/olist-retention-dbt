-- Decisão 6: 547 pedidos têm mais de uma avaliação; fica a mais recente.
select
    order_id,
    review_id,
    review_score,
    review_answered_at
from {{ ref('stg_order_reviews') }}
qualify row_number() over (
    partition by order_id
    order by review_answered_at desc nulls last,
             review_created_at  desc nulls last,
             review_id desc
) = 1
