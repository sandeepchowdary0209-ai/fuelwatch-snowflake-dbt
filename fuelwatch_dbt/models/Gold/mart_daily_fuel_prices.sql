{{ config(materialized='view') }}

with daily as (
    select
        f.price_date,
        s.region_name,
        p.product_name,
        avg(f.price_cents_per_litre) as avg_price_cents_per_litre,
        min(f.price_cents_per_litre) as lowest_price_cents_per_litre,
        count(distinct f.station_key) as reporting_station_count
    from {{ ref('fct_fuel_price') }} f
    join {{ ref('dim_station') }} s
        on f.station_key = s.station_key
    join {{ ref('dim_product') }} p
        on f.product_key = p.product_key
    group by f.price_date, s.region_name, p.product_name
)
select
    current_day.*,
    current_day.avg_price_cents_per_litre
        - previous_day.avg_price_cents_per_litre
        as day_over_day_change_cents_per_litre
from daily current_day
left join daily previous_day
    on previous_day.price_date = dateadd(day, -1, current_day.price_date)
   and previous_day.region_name = current_day.region_name
   and previous_day.product_name = current_day.product_name
