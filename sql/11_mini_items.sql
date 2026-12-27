-- Question: is one "bottle" of a mini really one mini, or a sleeve of several?
-- Method: the 200 largest items of 100ml or less, with price per recorded bottle and per recorded liter.
-- Why: minis went from about $16 to $75 per recorded liter. If a sleeve of ten 50ml bottles is recorded as one
--   50ml bottle, its liters are understated ten times and dollars per liter is overstated.
-- Assumption: item descriptions and the pack column show how an item is sold.
WITH mini_items AS (
  SELECT item_number, bottle_volume_ml, pack,
         ARRAY_AGG(item_description IGNORE NULLS ORDER BY date DESC LIMIT 1)[SAFE_OFFSET(0)] AS latest_description,
         MIN(EXTRACT(YEAR FROM date)) AS first_year, MAX(EXTRACT(YEAR FROM date)) AS last_year,
         SUM(bottles_sold) AS bottles, SUM(sale_dollars) AS sales, SUM(volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
    AND bottle_volume_ml > 0 AND bottle_volume_ml <= 100
  GROUP BY item_number, bottle_volume_ml, pack
)
SELECT item_number, latest_description, bottle_volume_ml, pack, first_year, last_year, bottles,
       ROUND(sales, 2) AS sales, ROUND(liters, 2) AS liters,
       ROUND(SAFE_DIVIDE(sales, bottles), 2) AS dollars_per_bottle,
       ROUND(SAFE_DIVIDE(sales, liters), 2) AS dollars_per_liter
FROM mini_items
ORDER BY sales DESC
LIMIT 200;
