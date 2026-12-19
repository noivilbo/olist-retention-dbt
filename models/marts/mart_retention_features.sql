{{ config(post_hook="{{ export_csv() }}") }}

-- Uma linha por cliente, com as características do primeiro dia de compra.
-- Alimenta a regressão logística e as curvas de Kaplan-Meier do notebook.
--   * repurchased: recompra dentro da janela (para a regressão; só vale em is_in_retention_base)
--   * event / duration_days: recompra observada e dias até ela. Quem não recomprou
--     fica "censurado" no fim da janela de dados (window_end).
with first_day_orders as (

    select
        r.customer_unique_id,
        sum(o.items_value)                         as first_order_items_value,
        sum(o.freight_value)                       as first_order_freight_value,
        any_value(o.customer_state)                as customer_state,
        arg_max(o.product_category, o.items_value) as product_category
    from {{ ref('fct_customer_retention') }} r
    inner join {{ ref('fct_orders') }} o
        on  o.customer_unique_id = r.customer_unique_id
        and o.purchase_date      = r.first_order_date
    group by r.customer_unique_id

)

select
    r.customer_unique_id,
    r.cohort_month,
    r.is_in_retention_base,
    r.first_order_late,
    r.first_order_delay_days,
    r.repurchased_within_window::int                          as repurchased,
    (r.days_to_repurchase is not null)::int                   as event,
    coalesce(
        r.days_to_repurchase,
        date_diff('day', r.first_order_date, date '{{ var("window_end") }}')
    )                                                         as duration_days,
    f.first_order_items_value,
    f.first_order_freight_value,
    f.customer_state,
    f.product_category
from {{ ref('fct_customer_retention') }} r
inner join first_day_orders f using (customer_unique_id)
