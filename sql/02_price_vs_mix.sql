-- Question: why did dollars per liter rise: same-item prices, bottle sizes, or a shift to pricier products?
-- Method: year-over-year Tornqvist indexes. Columns are log changes x 100, so the three effects add up to the total.
-- Assumptions: an item is item_number + bottle size. New and dropped items count as mix, not price.
--   matched_sales_pct is the share of sales in items sold in both years; low values weaken the split.
-- Review note: bottle_size_effect is the shift between sizes, including brand differences between them.
--   product_mix_effect is the remainder, including new and dropped items. It is not proof of premiumization.
-- Prices are what stores pay the state, not shelf prices.
WITH item_year AS (
  SELECT EXTRACT(YEAR FROM date) AS yr, item_number, bottle_volume_ml,
         SUM(sale_dollars) AS sales, SUM(volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
  GROUP BY yr, item_number, bottle_volume_ml
  HAVING SUM(sale_dollars) > 0 AND SUM(volume_sold_liters) > 0
),
size_year AS (
  SELECT yr, bottle_volume_ml, SUM(sales) AS sales, SUM(liters) AS liters
  FROM item_year GROUP BY yr, bottle_volume_ml
),
total_year AS (
  SELECT yr, SUM(sales) AS sales, SUM(liters) AS liters FROM item_year GROUP BY yr
),
item_pairs AS (
  SELECT c.yr, LN((c.sales / c.liters) / (p.sales / p.liters)) AS chg,
         (c.sales / tc.sales + p.sales / tp.sales) / 2 AS w
  FROM item_year c
  JOIN item_year p ON p.item_number = c.item_number
    AND p.bottle_volume_ml = c.bottle_volume_ml AND p.yr = c.yr - 1
  JOIN total_year tc ON tc.yr = c.yr
  JOIN total_year tp ON tp.yr = p.yr
),
size_pairs AS (
  SELECT c.yr, LN((c.sales / c.liters) / (p.sales / p.liters)) AS chg,
         (c.sales / tc.sales + p.sales / tp.sales) / 2 AS w
  FROM size_year c
  JOIN size_year p ON p.bottle_volume_ml = c.bottle_volume_ml AND p.yr = c.yr - 1
  JOIN total_year tc ON tc.yr = c.yr
  JOIN total_year tp ON tp.yr = p.yr
),
item_index AS (SELECT yr, SUM(w * chg) / SUM(w) AS price, SUM(w) AS matched FROM item_pairs GROUP BY yr),
size_index AS (SELECT yr, SUM(w * chg) / SUM(w) AS within_size FROM size_pairs GROUP BY yr)
SELECT
  c.yr AS year,
  ROUND(c.sales / c.liters, 2) AS dollars_per_liter,
  ROUND(100 * LN((c.sales / c.liters) / (p.sales / p.liters)), 2) AS total_change,
  ROUND(100 * i.price, 2) AS same_item_price_effect,
  ROUND(100 * (LN((c.sales / c.liters) / (p.sales / p.liters)) - s.within_size), 2) AS bottle_size_effect,
  ROUND(100 * (s.within_size - i.price), 2) AS product_mix_effect,
  ROUND(100 * i.matched, 1) AS matched_sales_pct
FROM total_year c
JOIN total_year p ON p.yr = c.yr - 1
JOIN item_index i ON i.yr = c.yr
JOIN size_index s ON s.yr = c.yr
ORDER BY year;
