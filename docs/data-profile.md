## Data profile: Montgomery County (of Maryland) warehouse and retail sales
Row count: 352419 
Column count: 9

I loaded the data into PostgreSQL (`raw.warehouse_retail_sales`) and reconciled against my earlier Excel profile (same row count, same missing values).

## What the data covers
- **Years:** 2017–2020 and 2026. There is nothing for 2021–2025, so a forecast cannot treat this as one continuous series.
- **Months:** all 12 months are present in the data. 
- **Item types (8):** WINE, LIQUOR, BEER, KEGS, NON-ALCOHOL, DUNNAGE, STR_SUPPLIES, REF. Wine is the largest (210,840 rows).

## Data quality findings
| Column | What it means | Missing Values | MIN | MAX | Unique Values | Notes | 
| ------ | ------------- | -------------- | --- | --- | ------------- | ----- | 
| YEAR | Year of sales | 0 | 2017 | 2026 | 2017, 2018, 2019, 2020, 2026 | The data covers 2017 to 2020 and then jumps to 2026. Nothing for 2021 to 2025, so a forecast can't treat it as one continuous series | 
| MONTH | Month of sales | 0 | 1 | 12 | 1 to 12 | All months covered | 
| SUPPLIER | Name of Supplier | 217 | - | - | Several | Why the 217 suppliers are missing? 196 (90%) are non-products (STR_SUPPLIES 114, REF 55, DUNNAGE 27). The other 21 are store-originated items with no warehouse movement: ice, coupons, an internal item code (RMS) and distressed stock. None looks like a data entry error. | 
| ITEM CODE | Numerical code, sometimes alphabets | 0 | - | - | Several | -  | 
| ITEM DESCRIPTION | Alcohol or liquor full name with ml of liquid | 0 | - | - | Several | -  | 
| ITEM TYPE | Type of alcohol or liquor | 1 | - | - | WINE, LIQUOR, BEER, KEGS, NON-ALCOHOL, DUNNAGE, STR-SUPPLIER, REF | Item types include things like DUNNAGE and REF, which look like packaging or refunds, not drinks. These need separating before ranking items  | 
| RETAIL SALES | Units sold by retailers to consumers | 7 | -6.49 | 2923 | Several | Some rows show negative retail and warehouse sales, probably returns or corrections. I'll check before deciding how to treat them  | 
| RETAIL TRANSFERS | Retail transfers | 0 | -38.49 | 1990.83 | Several | Inventory moved from one retail location to another retail location | 
| WAREHOUSE SALES | Units sold from wholesalers to retailers | 0 | -7800 | 18317 | Several | -7800 outlier: one REF row (2019, August) for a training item, with no supplier and zero retail sales. It looks like an internal adjustment rather than a sale, so it is excluded from product analysis. | 

## How I handled the data quality issues
- Raw data was loaded as text, because Excel had saved numbers with thousands commas ("1,017.00").
- `clean.sales.sql` converts the numbers and labels each row: `supplier product`, `store item` or `non-product`.
- Product analysis uses only `supplier product` rows.

## To verify
- The unit of the sales columns (units, cases or dollars) is not confirmed. Dataset documentation was not found online, I look into it. 

## SQL scripts
See the [`sql/`](../sql) folder, run in numbered order.
