USE ROLE FUELWATCH_DBT;
USE WAREHOUSE FUELWATCH_WH;
USE SCHEMA FUELWATCH_DB.ANALYTICS;

SELECT
    (SELECT COUNT(*) FROM STG_FUEL_PRICES) AS silver_rows,
    (SELECT COUNT(*) FROM FCT_FUEL_PRICE) AS fact_rows,
    (SELECT COUNT(*) FROM DIM_PRODUCT) AS products;

SELECT
    region_name,
    ROUND(avg_price_cents_per_litre, 2) AS avg_cents_per_litre,
    lowest_price_cents_per_litre,
    reporting_station_count,
    ROUND(day_over_day_change_cents_per_litre, 2) AS change_cents_per_litre
FROM MART_DAILY_FUEL_PRICES
WHERE product_name = 'ULP'
  AND price_date = DATE '2026-11-30'
ORDER BY avg_cents_per_litre;
