{{ config(materialized='table') }}

select distinct
    sha2(product_name, 256) as product_key,
    product_name
from {{ ref('stg_fuel_prices') }}
