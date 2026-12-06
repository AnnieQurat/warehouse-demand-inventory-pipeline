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