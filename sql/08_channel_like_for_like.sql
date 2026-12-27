-- Question: which channels grew through new stores, and which grew like-for-like (LFL)?
-- Method: each store gets ONE channel for all years, from its most recent name, so renames cannot double count it.
--   LFL compares only stores that ordered in all 12 months of both the current and prior year.
-- Assumptions: channels come from name keywords, first match wins. Names that match nothing are 'Unclassified'.
--   News reports say Kum & Go stores were renamed Maverik or sold to Mega Saver from 2025; all three names count as Convenience & gas.
--   Distilleries, casinos, hotels and delivery warehouses (GoPuff, DashMart) are left Unclassified.
--   Hy-Vee Wine & Spirits stores count as Liquor & tobacco because that is their format.
--   Sales are store orders from the state wholesaler, not consumer purchases.
WITH latest_name AS (
  SELECT store_number,
         -- The towns of Spirit Lake and Shell Rock would otherwise match 'SPIRIT' and 'SHELL'.
         REPLACE(REPLACE(UPPER(ARRAY_AGG(store_name IGNORE NULLS ORDER BY date DESC LIMIT 1)[OFFSET(0)]), 'SPIRIT LAKE', ''), 'SHELL ROCK', '') AS nm
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY store_number
),
store_channel AS (
  SELECT store_number, nm,
    CASE
      WHEN REGEXP_CONTAINS(nm, r"SAM'?S CLUB|COSTCO") THEN 'Club'
      WHEN REGEXP_CONTAINS(nm, r'HY-?\s?VEE.*(WINE|SPIRIT)') THEN 'Liquor & tobacco'
      WHEN REGEXP_CONTAINS(nm, r'HY-?\s?VEE.*(FAST|GAS|C-STORE|CONVENIENCE)') THEN 'Convenience & gas'
      WHEN REGEXP_CONTAINS(nm, r'HY-?\s?VEE|FAREWAY') THEN 'Grocery'
      WHEN REGEXP_CONTAINS(nm, r'WAL-?\s?MART|TARGET|DOLLAR GENERAL|FAMILY DOLLAR|DOLLAR TREE|KMART|SHOPKO') THEN 'Mass & dollar'
      WHEN REGEXP_CONTAINS(nm, r'WALGREEN|\bCVS\b|PHARMACY|\bDRUG') THEN 'Drug'
      WHEN REGEXP_CONTAINS(nm, r"CASEY'?S|KUM\s?(&|AND)\s?GO|KWIK\s?(STAR|TRIP|SHOP)|QUIK\s?TRIP|YESWAY") THEN 'Convenience & gas'
      WHEN REGEXP_CONTAINS(nm, r'LIQUOR|SPIRIT|WINE|TOBACCO|SMOKE|VAPOR|\bVAPE|CIGAR|BEER|BEVERAGE|BOTTLE|LIQOUR|BOOZE|BOOTLEGG|CORK IT|CELLAR|CENTRAL CITY 2|BENZ DISTRIBUTING') THEN 'Liquor & tobacco'
      WHEN REGEXP_CONTAINS(nm, r"KWIK|QUIK|QUICK|CONVENIENCE|\bGAS|FUEL|\bOIL\b|PETRO|TRAVEL|TRUCK\s?(STOP|PLAZA)|STOP\b|KONVENIENCE|FILLING STATION|COUNTRY STORE|FAST\s?TRAK|FAST AND FRESH|\bSHELL\b|SINCLAIR|\bBP\b|CONOCO|PHILLIPS|CENEX|AMOCO|\bPUMP|XPRESS|\bC[ -]?STORE\b|\bMART\b|MINIMART|FOODMART|FLASHMART|\bWMART\b|MAVERIK|MEGA SAVER|CIRCLE K\b|7-ELEVEN|AMPRIDE|CUBBY'?S|DYNO'?S|GUPPY'?S|KIMMES|FAST BREAK|INDY 66|BUCKY'?S|NEW STAR|WHITE OAK STATION|GIT-N-GO") THEN 'Convenience & gas'
      WHEN REGEXP_CONTAINS(nm, r"GROCER|\bFOOD|SUPER\s?(MARKET|VALU)|\bALDI\b|PRICE CHOPPER|FRESH THYME|TRADER JOE|WHOLE FOODS|JEWEL|NEW PIONEER|\bCO-?OP\b|SAVE[ -]A[ -]LOT|MARKET|CASH SAVER|SAVE MORE|SUPER SAVER|FAMILY FARE|\bOSCO\b|SUPERFOODS|SCHNUCKS|\bIGA\b|QUILLINS|THRIFTWAY|JACK (N|&|AND) JILL") THEN 'Grocery'
      ELSE 'Unclassified'
    END AS channel
  FROM latest_name
),
store_year AS (
  SELECT EXTRACT(YEAR FROM s.date) AS yr, s.store_number, c.channel,
         COUNT(DISTINCT EXTRACT(MONTH FROM s.date)) AS months,
         SUM(s.sale_dollars) AS sales, SUM(s.volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales` s
  JOIN store_channel c ON c.store_number = s.store_number
  WHERE s.date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY yr, s.store_number, c.channel
),
totals AS (
  SELECT yr, channel, COUNT(*) AS stores, SUM(sales) AS sales, SUM(liters) AS liters
  FROM store_year GROUP BY yr, channel
),
lfl AS (
  SELECT c.yr, c.channel, COUNT(*) AS lfl_stores, SUM(c.sales) AS lfl_sales,
         SUM(c.liters) / SUM(p.liters) - 1 AS liters_growth,
         SUM(c.sales) / SUM(p.sales) - 1 AS sales_growth
  FROM store_year c
  JOIN store_year p ON p.store_number = c.store_number AND p.yr = c.yr - 1
  WHERE c.months = 12 AND p.months = 12
  GROUP BY c.yr, c.channel
)
SELECT
  t.yr AS year, t.channel, t.stores,
  ROUND(t.sales, 2) AS sales,
  ROUND(t.liters, 2) AS liters,
  ROUND(100 * t.sales / SUM(t.sales) OVER (PARTITION BY t.yr), 2) AS sales_share_pct,
  l.lfl_stores,
  ROUND(100 * l.lfl_sales / t.sales, 1) AS lfl_sales_coverage_pct,
  ROUND(100 * l.liters_growth, 2) AS lfl_liters_growth_pct,
  ROUND(100 * l.sales_growth, 2) AS lfl_sales_growth_pct
FROM totals t
LEFT JOIN lfl l ON l.yr = t.yr AND l.channel = t.channel
ORDER BY year, channel;
