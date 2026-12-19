{{ config(post_hook="{{ export_csv() }}") }}

-- Uma linha por dia da janela de análise (window_start a window_end).
select
    cast(d as date)                     as date_day,
    year(d)                             as year,
    month(d)                            as month,
    strftime(d, '%Y-%m')                as year_month,
    isodow(d)                           as iso_day_of_week,   -- 1 = segunda, 7 = domingo
    isodow(d) >= 6                      as is_weekend
from generate_series(
    date '{{ var("window_start") }}',
    date '{{ var("window_end") }}',
    interval 1 day
) as t(d)
