-- Iowa Territory Review: fact_sales (one row per Diageo invoice line, returns kept)
-- Expected: 1,257,545 rows = 1,257,545 distinct invoice_and_item_number; dates 2023-01-02 to 2026-04-30;
-- SUM(sale_dollars) = 295,549,905.84; 1,344 rows with negative sale_dollars.
CREATE OR REPLACE TABLE `lucky-wonder-509711-c4.iowa_tactical.fact_sales` AS
SELECT
	invoice_and_item_number,
	date,
	store_number,
	item_number,
	bottles_sold,
	volume_sold_liters,
	sale_dollars
	FROM `bigquery-public-data.iowa_liquor_sales.sales`
	WHERE vendor_number = '260'
		AND date BETWEEN DATE '2023-01-01' AND DATE '2026-04-30';
