-- Iowa Territory Review: dim_item (one row per Diageo item)
-- Expected: 522 rows in 8 families, none 'Unmapped' (check I2 in 04).
-- Latest description and category per item (newest date, then invoice_and_item_number), applied to the whole history.
-- This moves Crown Royal Blackberry (10785) from Temporary & Specialty Packages to Canadian Whiskies.
CREATE OR REPLACE TABLE `lucky-wonder-509711-c4.iowa_tactical.dim_item` AS
WITH latest_item AS (
	SELECT
		item_number,
		item_description,
		category_name,
		ROW_NUMBER() OVER (PARTITION BY item_number ORDER BY date DESC, invoice_and_item_number DESC) AS row_num
	FROM `bigquery-public-data.iowa_liquor_sales.sales`
	WHERE vendor_number = '260'
		AND date BETWEEN DATE '2023-01-01' AND DATE '2026-04-30'
)
SELECT
	item_number,
	item_description,
	category_name,
	CASE
		WHEN category_name IN ('CANADIAN WHISKIES', 'SCOTCH WHISKIES', 'STRAIGHT BOURBON WHISKIES', 'BLENDED WHISKIES', 'STRAIGHT RYE WHISKIES', 'SINGLE MALT SCOTCH', 'TENNESSEE WHISKIES', 'SINGLE BARREL BOURBON WHISKIES', 'IRISH WHISKIES', 'CORN WHISKIES') THEN 'Whisky'
		WHEN category_name IN ('AMERICAN VODKAS', 'AMERICAN FLAVORED VODKA', 'IMPORTED VODKAS', 'IMPORTED FLAVORED VODKA') THEN 'Vodka'
		WHEN category_name IN ('SPICED RUM', 'FLAVORED RUM', 'WHITE RUM', 'AGED DARK RUM') THEN 'Rum'
		WHEN category_name IN ('100% AGAVE TEQUILA', 'MIXTO TEQUILA', 'MEZCAL') THEN 'Tequila & Mezcal'
		WHEN category_name IN ('IMPORTED DRY GINS', 'AMERICAN DRY GINS') THEN 'Gin'
		WHEN category_name IN ('CREAM LIQUEURS', 'IMPORTED SCHNAPPS', 'IMPORTED CORDIALS & LIQUEURS', 'COFFEE LIQUEURS', 'WHISKEY LIQUEUR') THEN 'Liqueurs & Schnapps'
		WHEN category_name = 'TEMPORARY & SPECIALTY PACKAGES' THEN 'Gift & Specialty Packs'
		WHEN category_name IN ('COCKTAILS/RTD', 'IMPORTED BRANDIES', 'SPECIAL ORDER ITEMS') THEN 'Other'
		ELSE 'Unmapped'
	END AS category_family
	FROM latest_item
	WHERE row_num = 1;
