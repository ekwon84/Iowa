-- Question: can we trust the data, especially 2025?
-- Checks: duplicate order lines, stores that changed name within a year, and whether December is fully loaded.
WITH store_names AS (
  SELECT EXTRACT(YEAR FROM date) AS yr, store_number, COUNT(DISTINCT store_name) AS names
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY yr, store_number
),
renamed AS (
  SELECT yr, COUNTIF(names > 1) AS stores_with_multiple_names FROM store_names GROUP BY yr
),
yearly AS (
  SELECT EXTRACT(YEAR FROM date) AS yr, COUNT(*) AS order_lines,
         COUNT(*) - COUNT(DISTINCT invoice_and_item_number) AS duplicate_lines,
         COUNT(DISTINCT date) AS order_days, MAX(date) AS last_order_date,
         ROUND(SUM(IF(EXTRACT(MONTH FROM date) = 11, volume_sold_liters, 0)), 2) AS november_liters,
         ROUND(SUM(IF(EXTRACT(MONTH FROM date) = 12, volume_sold_liters, 0)), 2) AS december_liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY yr
)
SELECT y.yr AS year, y.order_lines, y.duplicate_lines, r.stores_with_multiple_names,
       y.order_days, y.last_order_date, y.november_liters, y.december_liters
FROM yearly y
JOIN renamed r ON r.yr = y.yr
ORDER BY year;
