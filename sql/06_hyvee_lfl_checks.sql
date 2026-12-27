-- Question: does the Hy-Vee like-for-like (LFL) result hold without its largest store, and how much of sales does LFL cover?
-- Method: same as query 03, with "HY-VEE #3 / BDI / DES MOINES" split out and LFL coverage added.
-- Assumption: lfl_sales_coverage_pct is the share of the current year's sales that comes from LFL stores.
WITH store_year AS (
  SELECT EXTRACT(YEAR FROM date) AS yr, store_number,
         CASE
           WHEN NOT REGEXP_CONTAINS(UPPER(MAX(store_name)), r'HY-?\s?VEE') THEN 'All other stores'
           WHEN REGEXP_CONTAINS(UPPER(MAX(store_name)), r'BDI') THEN 'Hy-Vee #3 BDI'
           WHEN REGEXP_CONTAINS(UPPER(MAX(store_name)), r'WINE|SPIRIT') THEN 'Hy-Vee Wine & Spirits'
           WHEN REGEXP_CONTAINS(UPPER(MAX(store_name)), r'FAST|GAS|C-STORE|CONVENIENCE') THEN 'Hy-Vee convenience'
           ELSE 'Hy-Vee food & other'
         END AS store_group,
         COUNT(DISTINCT EXTRACT(MONTH FROM date)) AS months,
         SUM(sale_dollars) AS sales, SUM(volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY yr, store_number
),
totals AS (
  SELECT yr, store_group, COUNT(*) AS stores, SUM(sales) AS sales, SUM(liters) AS liters
  FROM store_year GROUP BY yr, store_group
),
lfl AS (
  SELECT c.yr, c.store_group, COUNT(*) AS lfl_stores,
         SUM(c.sales) AS lfl_sales,
         SUM(c.liters) / SUM(p.liters) - 1 AS liters_growth,
         SUM(c.sales) / SUM(p.sales) - 1 AS sales_growth
  FROM store_year c
  JOIN store_year p ON p.store_number = c.store_number AND p.yr = c.yr - 1
  WHERE c.months = 12 AND p.months = 12
  GROUP BY c.yr, c.store_group
)
SELECT
  t.yr AS year, t.store_group, t.stores,
  ROUND(t.sales, 2) AS sales,
  ROUND(t.liters, 2) AS liters,
  ROUND(100 * t.sales / SUM(t.sales) OVER (PARTITION BY t.yr), 2) AS sales_share_pct,
  ROUND(t.sales / t.liters, 2) AS dollars_per_liter,
  l.lfl_stores,
  ROUND(100 * l.lfl_sales / t.sales, 1) AS lfl_sales_coverage_pct,
  ROUND(100 * l.liters_growth, 2) AS lfl_liters_growth_pct,
  ROUND(100 * l.sales_growth, 2) AS lfl_sales_growth_pct
FROM totals t
LEFT JOIN lfl l ON l.yr = t.yr AND l.store_group = t.store_group
ORDER BY year, store_group;
