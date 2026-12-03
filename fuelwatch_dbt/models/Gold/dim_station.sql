{{ config(materialized='table') }}

select
    station_key,
    trading_name,
    brand_name,
    address,
    locality,
    postcode,
    area_name,
    region_name
from {{ ref('stg_fuel_prices') }}
qualify row_number() over (
    partition by station_key
    order by price_date desc, loaded_at desc,
             source_file desc, source_row_number desc
) = 1
