select price_observation_key, price_cents_per_litre
from {{ ref('fct_fuel_price') }}
where price_cents_per_litre is null
   or price_cents_per_litre <= 0
