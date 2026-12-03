
{{ config(materialized='view') }}

with cleaned as (
    select
        try_to_date(publish_date, 'DD/MM/YYYY') as price_date,
        upper(trim(trading_name)) as trading_name,
        upper(trim(brand_description)) as brand_name,
        upper(trim(product_description)) as product_name,
        try_to_decimal(trim(product_price), 12, 2) as price_cents_per_litre,
        upper(trim(address)) as address,
        upper(trim(location)) as locality,
        trim(postcode) as postcode,
        upper(trim(area_description)) as area_name,
        upper(trim(region_description)) as region_name,
        source_file,
        source_row_number,
        loaded_at
    from {{ source('fuelwatch_bronze', 'raw_fuel_prices') }}
),
keyed as (
    select
        sha2(to_json(array_construct(
            trading_name, address, locality, postcode
        )), 256) as station_key,
        *
    from cleaned
)
select
    sha2(to_json(array_construct(
        to_char(price_date, 'YYYY-MM-DD'), station_key, product_name
    )), 256) as price_observation_key,
    *
from keyed
