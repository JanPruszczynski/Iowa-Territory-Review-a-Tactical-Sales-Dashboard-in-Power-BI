-- Iowa Territory Review: validation queries
-- Run after 01 to 03. Each query states the result to expect. Run them in any order.

-- ============================================================
-- Part 1: snapshot tables (Stage 5)
-- ============================================================

-- S2. dim_store: one row per store, no missing names or counties.
-- Expected: total_rows 2,496; distinct_stores 2,496; null_county 0; null_name 0.
SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT store_number) AS distinct_stores,
	COUNTIF(county IS NULL) AS null_county,
	COUNTIF(store_name IS NULL) AS null_name
	FROM `lucky-wonder-509711-c4.iowa_tactical.dim_store`;

-- V1. Stores with more than one non-null county across all vendors' rows (checks the MAX(county) rule).
-- Expected: stores_with_two_counties 0.
SELECT
	COUNT(*) AS stores_with_two_counties
	FROM (
		SELECT
			store_number
		FROM `bigquery-public-data.iowa_liquor_sales.sales`
		WHERE date BETWEEN DATE '2023-01-01' AND DATE '2026-04-30'
			AND county IS NOT NULL
		GROUP BY store_number
		HAVING COUNT(DISTINCT county) > 1
	);

-- I2. dim_item: items per family, no 'Unmapped'.
-- Expected: Whisky 146, Vodka 103, Gift & Specialty Packs 91, Tequila & Mezcal 65, Other 40,
-- Liqueurs & Schnapps 32, Rum 26, Gin 19 (522 in total).
SELECT
	category_family,
	COUNT(*) AS items
	FROM `lucky-wonder-509711-c4.iowa_tactical.dim_item`
	GROUP BY category_family
	ORDER BY items DESC;

-- I3. Spot check of the latest-category rule.
-- Expected: 10785 Crown Royal Blackberry = CANADIAN WHISKIES / Whisky;
-- 68024 Baileys Vanilla Mint Shake and 102092 Captain Morgan tin cup = TEMPORARY & SPECIALTY PACKAGES.
SELECT
	item_number,
	item_description,
	category_name,
	category_family
	FROM `lucky-wonder-509711-c4.iowa_tactical.dim_item`
	WHERE item_number IN ('10785', '68024', '102092');

-- F2. fact_sales: key is unique, date range, total, returns.
-- Expected: total_rows 1,257,545; distinct_keys 1,257,545; first_date 2023-01-02; last_date 2026-04-30;
-- net_sales 295,549,905.84; return_rows 1,344; return_dollars -280,312.87.
SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT invoice_and_item_number) AS distinct_keys,
	MIN(date) AS first_date,
	MAX(date) AS last_date,
	ROUND(SUM(sale_dollars), 2) AS net_sales,
	COUNTIF(sale_dollars < 0) AS return_rows,
	ROUND(SUM(IF(sale_dollars < 0, sale_dollars, 0)), 2) AS return_dollars
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales`;

-- F2b. Reconcile the snapshot total with the public source, same scope.
-- Expected: source_net_sales 295,549,905.84, equal to net_sales in F2.
SELECT
	ROUND(SUM(sale_dollars), 2) AS source_net_sales
	FROM `bigquery-public-data.iowa_liquor_sales.sales`
	WHERE vendor_number = '260'
		AND date BETWEEN DATE '2023-01-01' AND DATE '2026-04-30';

-- F3. Orphan keys: fact rows with no matching store, then with no matching item.
-- Expected: 0 and 0.
SELECT
	COUNT(*) AS rows_without_store
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales` AS f
	WHERE NOT EXISTS (
		SELECT 1
		FROM `lucky-wonder-509711-c4.iowa_tactical.dim_store` AS s
		WHERE s.store_number = f.store_number
	);

SELECT
	COUNT(*) AS rows_without_item
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales` AS f
	WHERE NOT EXISTS (
		SELECT 1
		FROM `lucky-wonder-509711-c4.iowa_tactical.dim_item` AS i
		WHERE i.item_number = f.item_number
	);

-- F4. Effect of the latest-category rule on the two categories it moves most.
-- Expected: CANADIAN WHISKIES 98,001,583 (89,022,712 + 9,154,969 - 176,097 = 98,001,584; $1 from rounding per group);
-- TEMPORARY & SPECIALTY PACKAGES 10,257,739 (18,657,494 - 9,164,194 + 764,439).
SELECT
	i.category_name,
	ROUND(SUM(f.sale_dollars), 0) AS net_sales
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales` AS f
	JOIN `lucky-wonder-509711-c4.iowa_tactical.dim_item` AS i
		ON f.item_number = i.item_number
	WHERE i.category_name IN ('CANADIAN WHISKIES', 'TEMPORARY & SPECIALTY PACKAGES')
	GROUP BY i.category_name;

-- ============================================================
-- Part 2: independent numbers for the Power BI measures (Stages 6 and 8)
-- ============================================================

-- Q1. Net sales by year.
-- Expected: 2023 89,008,980.60; 2024 94,656,428.14; 2025 86,299,501.71; 2026 25,584,995.39.
SELECT
	EXTRACT(YEAR FROM date) AS sales_year,
	ROUND(SUM(sale_dollars), 2) AS net_sales
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales`
	GROUP BY sales_year
	ORDER BY sales_year;

-- Q2. 2026 actual and target by family (target = same dates of 2025 x 1.03).
-- Expected (actual / target): Whisky 10,344,040.92 / 12,200,410.31; Tequila & Mezcal 3,040,500.30 / 3,466,524.48;
-- Vodka 3,152,402.25 / 3,517,275.67; Liqueurs & Schnapps 1,576,544.53 / 1,727,228.16; Gin 661,005.25 / 738,322.94;
-- Other 531,149.41 / 344,982.56; Rum 5,636,253.45 / 5,381,292.80; Gift & Specialty Packs 643,099.28 / 208,819.85.
SELECT
	i.category_family,
	ROUND(SUM(IF(f.date BETWEEN DATE '2026-01-01' AND DATE '2026-04-30', f.sale_dollars, 0)), 2) AS actual_2026,
	ROUND(SUM(IF(f.date BETWEEN DATE '2025-01-01' AND DATE '2025-04-30', f.sale_dollars, 0)) * 1.03, 2) AS target_2026
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales` AS f
	JOIN `lucky-wonder-509711-c4.iowa_tactical.dim_item` AS i
		ON f.item_number = i.item_number
	GROUP BY i.category_family
	ORDER BY actual_2026 - target_2026;

-- Q3. Store 2633 (Hy-Vee #3 / BDI / Des Moines): months of the latest 12 below the same month a year earlier.
-- Expected: months_below 7 (of 12).
WITH monthly AS (
	SELECT
		DATE_TRUNC(date, MONTH) AS sales_month,
		SUM(sale_dollars) AS net_sales
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales`
	WHERE store_number = '2633'
	GROUP BY sales_month
)
SELECT
	COUNTIF(cur.net_sales < prev.net_sales) AS months_below,
	COUNT(*) AS months_compared
	FROM monthly AS cur
	JOIN monthly AS prev
		ON prev.sales_month = DATE_SUB(cur.sales_month, INTERVAL 1 YEAR)
	WHERE cur.sales_month BETWEEN DATE '2025-05-01' AND DATE '2026-04-01';

-- Q4. Rolling 12 months and accounts: May 2025 to April 2026 against May 2024 to April 2025.
-- Expected: sales_latest 85,103,083; sales_prior 92,798,104; active_latest 2,249; active_prior 2,156;
-- new_accounts 199; lost_accounts 106; retained_accounts 2,050.
WITH store_windows AS (
	SELECT
		store_number,
		SUM(IF(date BETWEEN DATE '2025-05-01' AND DATE '2026-04-30', sale_dollars, 0)) AS sales_latest,
		SUM(IF(date BETWEEN DATE '2024-05-01' AND DATE '2025-04-30', sale_dollars, 0)) AS sales_prior,
		COUNTIF(date BETWEEN DATE '2025-05-01' AND DATE '2026-04-30' AND sale_dollars > 0) > 0 AS active_latest,
		COUNTIF(date BETWEEN DATE '2024-05-01' AND DATE '2025-04-30' AND sale_dollars > 0) > 0 AS active_prior
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales`
	GROUP BY store_number
)
SELECT
	ROUND(SUM(sales_latest), 0) AS sales_latest,
	ROUND(SUM(sales_prior), 0) AS sales_prior,
	COUNTIF(active_latest) AS active_latest,
	COUNTIF(active_prior) AS active_prior,
	COUNTIF(active_latest AND NOT active_prior) AS new_accounts,
	COUNTIF(active_prior AND NOT active_latest) AS lost_accounts,
	COUNTIF(active_latest AND active_prior) AS retained_accounts
	FROM store_windows;

-- Q5. Ten largest drops among stores that bought in both windows (the Falling table on the Accounts page).
-- Expected: store 2633 first at about -334K; the ten drops together about -1.65M.
WITH store_windows AS (
	SELECT
		store_number,
		SUM(IF(date BETWEEN DATE '2025-05-01' AND DATE '2026-04-30', sale_dollars, 0)) AS sales_latest,
		SUM(IF(date BETWEEN DATE '2024-05-01' AND DATE '2025-04-30', sale_dollars, 0)) AS sales_prior,
		COUNTIF(date BETWEEN DATE '2025-05-01' AND DATE '2026-04-30' AND sale_dollars > 0) > 0 AS active_latest,
		COUNTIF(date BETWEEN DATE '2024-05-01' AND DATE '2025-04-30' AND sale_dollars > 0) > 0 AS active_prior
	FROM `lucky-wonder-509711-c4.iowa_tactical.fact_sales`
	GROUP BY store_number
)
SELECT
	w.store_number,
	s.store_name,
	s.county,
	ROUND(w.sales_latest, 0) AS sales_latest,
	ROUND(w.sales_latest - w.sales_prior, 0) AS sales_change
	FROM store_windows AS w
	JOIN `lucky-wonder-509711-c4.iowa_tactical.dim_store` AS s
		ON w.store_number = s.store_number
	WHERE w.active_latest
		AND w.active_prior
	ORDER BY sales_change
	LIMIT 10;
