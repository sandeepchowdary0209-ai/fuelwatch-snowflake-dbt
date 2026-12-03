# fuelwatch-snowflake-dbt
WA FuelWatch data pipeline and reporting using Snowflake and dbt

# I generated below content from AI - using CHATGPT

# WA FuelWatch Data Pipeline

This project uses Snowflake and dbt to turn Western Australian FuelWatch retail price data into a reporting dataset. It answers questions such as how much ULP costs across regions, how many stations reported a price, and how the regional average changed from the previous day.

## Results

| Check | Result |
|---|---:|
| Source period | 1–30 November 2026 |
| Bronze rows | 102,019 |
| Silver rows | 102,019 |
| Gold fact rows | 102,019 |
| Fuel products | 7 |
| dbt data tests passed | 16 |

On 30 November 2026, Metro had the lowest regional average ULP price at **187.53 cents per litre**, based on **450 reporting stations**. Kimberley had the highest at **300.09 cents per litre**, based on **43 stations**. Metro’s average fell **1.52 cents per litre** from the previous day.

## Source and architecture

The input is `FuelWatchRetail-11-2026.csv` from [WA FuelWatch historical retail data](https://www.fuelwatch.wa.gov.au/retail/historic). The monthly CSV provided a reproducible starting point for the assessment. It contains published prices and station details.

```text
FuelWatch CSV → Snowflake stage → Bronze raw table → Silver dbt view
             → Gold fact and dimensions → Daily regional reporting view
```

| Layer | Objects and purpose |
|---|---|
| Bronze | `FUELWATCH_DB.BRONZE.RAW_FUEL_PRICES` preserves source values as text and records the source filename, row number, and load timestamp. |
| Silver | `FUELWATCH_DB.ANALYTICS.STG_FUEL_PRICES` parses dates and prices, standardizes text fields, and generates station and price observation keys. |
| Gold | `DIM_STATION`, `DIM_PRODUCT`, and `FCT_FUEL_PRICE` form the dimensional model. `MART_DAILY_FUEL_PRICES` provides regional reporting. The Gold objects are in `FUELWATCH_DB.ANALYTICS`. |

## Data model and metrics

The fact grain is **one published price per station, date, and fuel product**. The fact joins to the station and product dimensions using `station_key` and `product_key`.

The CSV has no stable station ID, so `station_key` is derived from normalized trading name, address, locality, and postcode. A rename or address correction can generate a new key. The station dimension uses the latest observed station attributes in the loaded data.

The reporting mart has one row per **date, region, and product**.

| Metric | Definition |
|---|---|
| Average price | Simple average of published station prices in cents per litre. The source has no sales volume for weighting. |
| Lowest price | Minimum published station price for the selected region, date, and product. |
| Day-over-day change | Current day’s average minus the previous calendar day’s average. A missing previous day returns `NULL`. |
| Station coverage | Distinct count of stations reporting the selected product in a region on that date. |
| Product coverage | Distinct count of fuel products observed for the selected date range and geography. Calculate from the fact joined to the relevant dimensions. |

## How to reproduce

1. Download `FuelWatchRetail-11-2026.csv` from the FuelWatch historical retail data page.
2. In Snowsight, run `sql/01_setup.sql` with an account role that can create the project objects. Grant `FUELWATCH_DBT` to the Snowflake user who will run dbt.
3. Upload the CSV to the internal stage `FUELWATCH_DB.BRONZE.FUELWATCH_STAGE`, then run `sql/02_load_bronze.sql`. Confirm that the initial load contains 102,019 rows.
4. Open the `fuelwatch_dbt` project in Snowsight Workspaces. Select the **dev** profile and run **Build**. The profile uses the `FUELWATCH_DBT` role, the `FUELWATCH_WH` warehouse, and the `FUELWATCH_DB.ANALYTICS` target schema.
5. Run `sql/03_verify_silver.sql` and `sql/04_verify_gold.sql` as regular Snowflake SQL scripts. The Gold verification includes the regional ULP comparison for 30 November.

## Data quality

The 16 passing dbt tests cover required fields, unique observation and dimension keys, valid fact-to-dimension relationships, and positive fuel prices. Row-count checks reconcile the November extract across the raw, staging, and fact tables. The regional ULP query verifies that the reporting view returns a usable business result.

## Refresh and recovery

The implemented load stages and loads one monthly CSV. For recurring refreshes, I would land each file or revision under a versioned name and track its checksum, load status, and row count. A retry would skip an already processed checksum, while a failed batch could be replayed from the staged file.

I would compare incoming observations by station, date, and product. Identical observations can be deduplicated. Revised observations should update the published fact only after the file version is verified. Conflicting prices without a clear revision order should be quarantined for review. The Bronze layer would retain the original rows for audit and recovery.

## ABR enrichment and governance

Live ABR enrichment was not verified as part of the demonstrated run. The proposed approach is to search ABN Lookup for distinct trading names and review candidate matches using the normalized name, WA location, postcode, and active status. A unique exact name with supporting location evidence would be a high-confidence candidate. Ambiguous candidates would require review, and unmatched stations would retain a null ABN. A registered business address may differ from the retail outlet.

The dbt role reads Bronze and builds models in the analytics schema. In a shared deployment, reporting users would receive access to the curated outputs. ABR credentials would be kept outside GitHub, and any sensitive enrichment fields would be classified and access-controlled before publication.

## AI Usage Note

I used ChatGPT to help interpret the assessment, plan the Snowflake and dbt setup, draft SQL and YAML, and troubleshoot the dbt 1.9.4 relationship-test syntax. I ran the pipeline in Snowsight and checked the source-to-fact row counts, product count, regional ULP output, and the final results of all 16 dbt data tests.
