{{ config(materialized='table') }}

select
    price_observation_key,
    price_date,
    station_key,
    sha2(product_name, 256) as product_key,
    price_cents_per_litre,
    source_file,
    source_row_number,
    loaded_at
from {{ ref('stg_fuel_prices') }}
