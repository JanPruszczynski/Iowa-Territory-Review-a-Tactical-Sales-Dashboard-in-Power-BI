-- Iowa Territory Review: dim_store (one row per store that bought Diageo in the window)
-- Expected: 2,496 rows, 2,496 distinct store_number, 0 null county, 0 null store_name.
-- Name: each store's latest store_name (newest date, then invoice_and_item_number as tie-breaker).
-- County: MAX(county) over all vendors' rows; each store has one county, MAX skips NULLs (check V1 in 04).
CREATE OR REPLACE TABLE `lucky-wonder-509711-c4.iowa_tactical.dim_store` AS
WITH diageo_stores AS (
	SELECT DISTINCT
		store_number
	FROM `bigquery-public-data.iowa_liquor_sales.sales`
	WHERE vendor_number = '260'
		AND date BETWEEN DATE '2023-01-01' AND DATE '2026-04-30'
),
store_rows AS (
	SELECT
		s.store_number,
		s.store_name,
		s.county,
		s.date,
		s.invoice_and_item_number
	FROM `bigquery-public-data.iowa_liquor_sales.sales` AS s
	JOIN diageo_stores AS d
		ON s.store_number = d.store_number
	WHERE s.date BETWEEN DATE '2023-01-01' AND DATE '2026-04-30'
),
latest_name AS (
	SELECT
		store_number,
		store_name,
		ROW_NUMBER() OVER (PARTITION BY store_number ORDER BY date DESC, invoice_and_item_number DESC) AS row_num
	FROM store_rows
),
store_county AS (
	SELECT
		store_number,
		MAX(county) AS county
	FROM store_rows
	GROUP BY store_number
)
SELECT
	n.store_number,
	n.store_name,
	c.county
	FROM latest_name AS n
	JOIN store_county AS c
		ON n.store_number = c.store_number
	WHERE n.row_num = 1;
