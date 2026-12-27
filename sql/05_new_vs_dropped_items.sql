-- Question: are new items pricier per liter than the ones they replace?
-- Method: new = not sold the year before; dropped = not sold the year after, listed under the year it disappeared.
-- Assumption: an item is item_number + bottle size, so a relisted product counts as new.
WITH item_year AS (
  SELECT EXTRACT(YEAR FROM date) AS yr, item_number, bottle_volume_ml,
         SUM(sale_dollars) AS sales, SUM(volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY yr, item_number, bottle_volume_ml
  HAVING SUM(sale_dollars) > 0 AND SUM(volume_sold_liters) > 0
),
flagged AS (
  SELECT c.yr, 'new' AS item_status, c.sales, c.liters
  FROM item_year c
  LEFT JOIN item_year p ON p.item_number = c.item_number
    AND p.bottle_volume_ml = c.bottle_volume_ml AND p.yr = c.yr - 1
  WHERE p.yr IS NULL AND c.yr > 2016
  UNION ALL
  SELECT p.yr + 1 AS yr, 'dropped' AS item_status, p.sales, p.liters
  FROM item_year p
  LEFT JOIN item_year c ON p.item_number = c.item_number
    AND p.bottle_volume_ml = c.bottle_volume_ml AND c.yr = p.yr + 1
  WHERE c.yr IS NULL AND p.yr < 2025
)
SELECT yr AS year, item_status, COUNT(*) AS items, ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(liters), 2) AS liters, ROUND(SUM(sales) / SUM(liters), 2) AS dollars_per_liter
FROM flagged
GROUP BY yr, item_status
ORDER BY year, item_status;
