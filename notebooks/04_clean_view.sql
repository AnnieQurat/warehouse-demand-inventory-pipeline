-- Step 1: create the schema
CREATE SCHEMA IF NOT EXISTS raw; 

-- Step 2: drop the old table so the script can be re-run
DROP TABLE IF EXISTS raw.warehouse_retail_sales;

-- Step 3: create the table (all text, converted later)
CREATE TABLE raw.warehouse_retail_sales (
	year				TEXT, 
	month				TEXT,
	supplier			TEXT,
	item_code			TEXT,
	item_description	TEXT,
	item_type			TEXT,
	retail_sales		TEXT,
	retail_transfers	TEXT,
	warehouse_sales		TEXT
);

-- Step 4
-- Import (done in pgAdmin: Import/Export Data): file export_final.csv, format csv,
-- header yes, delimiter ',', quote '"', escape '"'.
-- Note: Excel saved numbers with thousands commas (e.g. "1,017.00"),
-- so the three sales columns are loaded as TEXT and converted later

-- Step 5: confirm that we have the same number of rows '352419'
SELECT COUNT(*) FROM raw.warehouse_retail_sales;

-- Step 6: confirm data is uploaded correctly and similar to excel
SELECT * FROM raw.warehouse_retail_sales LIMIT 10;

-- Step 7: important step to find missing and distinct values in each column
SELECT 'year' AS column_name,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(year),'') IS NULL) AS missing,
       COUNT(DISTINCT NULLIF(TRIM(year),'')) AS distinct_values
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'month',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(month),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(month),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'supplier',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(supplier),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(supplier),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'item_code',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(item_code),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(item_code),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'item_description',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(item_description),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(item_description),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'item_type',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(item_type),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(item_type),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'retail_sales',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(retail_sales),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(retail_sales),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'retail_transfers',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(retail_transfers),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(retail_transfers),''))
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'warehouse_sales',
       COUNT(*) FILTER (WHERE NULLIF(TRIM(warehouse_sales),'') IS NULL),
       COUNT(DISTINCT NULLIF(TRIM(warehouse_sales),''))
FROM raw.warehouse_retail_sales;

-- Step 8: distinct values for 'year' as i see 5 distinct years, and 'item types'
SELECT 'year' AS column_name, year AS value, COUNT(*) AS row_count
FROM raw.warehouse_retail_sales
GROUP BY year
UNION ALL

SELECT 'month', month, COUNT(*)
FROM raw.warehouse_retail_sales
GROUP BY month
UNION ALL

SELECT 'item_type', item_type, COUNT(*)
FROM raw.warehouse_retail_sales
GROUP BY item_type

ORDER BY column_name, value;

-- Step 9: min and max of each numeric column
SELECT 'retail_sales' AS column_name,
       MIN(NULLIF(TRIM(REPLACE(retail_sales, ',', '')), '')::numeric) AS min_value,
       MAX(NULLIF(TRIM(REPLACE(retail_sales, ',', '')), '')::numeric) AS max_value
FROM raw.warehouse_retail_sales
UNION ALL
SELECT 'retail_transfers',
       MIN(NULLIF(TRIM(REPLACE(retail_transfers, ',', '')), '')::numeric),
       MAX(NULLIF(TRIM(REPLACE(retail_transfers, ',', '')), '')::numeric)
FROM raw.warehouse_retail_sales

UNION ALL
SELECT 'warehouse_sales',
       MIN(NULLIF(TRIM(REPLACE(warehouse_sales, ',', '')), '')::numeric),
       MAX(NULLIF(TRIM(REPLACE(warehouse_sales, ',', '')), '')::numeric)
FROM raw.warehouse_retail_sales;

-- Step 10: find the -7800 min value in warehouse_sales
SELECT *
FROM raw.warehouse_retail_sales
WHERE NULLIF(TRIM(REPLACE(warehouse_sales, ',', '')), '')::numeric = -7800;

-- -7800 'warehouse_sales' belongs to no supplier, 'istore training overview' is its item_description
-- the missing supplier adds up to 217, which I found earlier
-- 21 rows are drinks which is a data quality gap
-- 196 of 217 (STR_SUPPLIES, REF, DUNNAGE) are non-drink types without explaination
-- so 90% of missing suppliers is because 'they aren't drinks'
SELECT item_type, COUNT(*) AS rows_without_supplier
FROM raw.warehouse_retail_sales
WHERE NULLIF(TRIM(supplier), '')IS NULL
GROUP BY item_type
ORDER BY rows_without_supplier DESC; 

-- let's exploroe the 21 rows of drinks that have missing supplier
-- Code 2 is ice sold in store
-- Code 3 is coupon and retail sales are null
-- Code 4 is RMS item or an internal store item
-- Code 172000 is Store distressed or damaged stock 
-- these origniate in store, never pass through warehouse, so have no suppliers
-- these need to be labelled 
SELECT year, month, item_code, item_description, item_type, retail_sales, 
	retail_transfers, warehouse_sales
FROM raw.warehouse_retail_sales
WHERE NULLIF(TRIM(supplier), '')IS NULL
	AND item_type IN ('NON-ALCOHOL', 'LIQUOR')
ORDER BY year, month, item_type, item_description ASC;

-- Step 11: create a clean schema
CREATE SCHEMA IF NOT EXISTS clean; 

CREATE OR REPLACE VIEW clean.sales AS
SELECT
	year::int AS year,
	month::int AS month,
	NULLIF(TRIM(supplier), '') AS supplier,
	item_code, 
	item_description,
	NULLIF(TRIM(item_type), '') AS item_type,
	NULLIF(TRIM(REPLACE(retail_sales, ',', '')), '')::numeric AS retail_sales, 
	NULLIF(TRIM(REPLACE(retail_transfers, ',', '')), '')::numeric AS retail_transfers,
	NULLIF(TRIM(REPLACE(warehouse_sales, ',', '')), '')::numeric AS warehouse_sales,
	CASE
		WHEN item_type IN ('DUNNAGE', 'REF', 'STR_SUPPLIES') THEN 'non-product'
		WHEN NULLIF(TRIM(supplier), '') IS NULL 			 THEN 'store item'
		ELSE 'supplier product'
	END AS item_group
FROM raw.warehouse_retail_sales;

SELECT COUNT(*) FROM clean.sales;
SELECT * FROM clean.sales LIMIT(10);

-- Step 12: answer business questions using clean data
SELECT item_code, 
	   item_description,
	   item_type,
	   SUM(retail_sales) AS total_retail_sales,
	   ROUND(100 * SUM(retail_sales) / SUM(SUM(retail_sales)) OVER (), 2) AS pct_of_total
FROM clean.sales
WHERE item_group = 'supplier product'
GROUP BY item_code, item_description, item_type
ORDER BY total_retail_sales DESC
LIMIT 10;