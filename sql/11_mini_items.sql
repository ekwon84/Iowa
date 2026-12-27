-- Question: is one recorded "bottle" of a mini really one mini, or a sleeve of several?
-- Why: minis went from about $16 to $75 per recorded liter. If a sleeve of ten 50ml bottles is recorded as one
--   50ml bottle, its liters are understated ten times and dollars per liter is overstated.
-- Method: one row per item and year for the 150 items of 100ml or less with the most sales.
--   share_of_mini_sales_pct shows how much of that year's mini sales each item covers.
--   liters_vs_label compares recorded liters with bottles x bottle size; 1.0 means liters count one bottle each.
-- Assumptions: descriptions may say 'sleeve' or 'mini'. pack may mean bottles per case, not per sleeve,
--   so units per sleeve still need checking against the state's product list.
WITH mini_year AS (
  SELECT item_number, bottle_volume_ml, EXTRACT(YEAR FROM date) AS yr,
         ARRAY_AGG(item_description IGNORE NULLS ORDER BY date DESC LIMIT 1)[SAFE_OFFSET(0)] AS description,
         MIN(pack) AS min_pack, MAX(pack) AS max_pack,
         SUM(bottles_sold) AS bottles, SUM(sale_dollars) AS sales, SUM(volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
    AND bottle_volume_ml > 0 AND bottle_volume_ml <= 100
  GROUP BY item_number, bottle_volume_ml, yr
),
with_totals AS (
  SELECT *,
         SUM(sales) OVER (PARTITION BY yr) AS year_mini_sales,
         SUM(sales) OVER (PARTITION BY item_number, bottle_volume_ml) AS item_total_sales
  FROM mini_year
),
ranked AS (
  SELECT *, DENSE_RANK() OVER (ORDER BY item_total_sales DESC, item_number, bottle_volume_ml) AS item_rank
  FROM with_totals
)
SELECT item_rank, item_number, description, bottle_volume_ml, min_pack, max_pack, yr AS year, bottles,
       ROUND(sales, 2) AS sales, ROUND(liters, 2) AS liters,
       ROUND(100 * sales / year_mini_sales, 2) AS share_of_mini_sales_pct,
       ROUND(SAFE_DIVIDE(sales, bottles), 2) AS dollars_per_bottle,
       ROUND(SAFE_DIVIDE(liters, bottles * bottle_volume_ml / 1000), 2) AS liters_vs_label
FROM ranked
WHERE item_rank <= 150
ORDER BY item_rank, year;
