-- Question: are smaller bottles growing faster than larger ones, and how much more do they cost per liter?
-- Method: yearly orders grouped into bottle-size bands.
-- Assumptions: bands use bottle_volume_ml, the size of one bottle. Rows with no size or a size of zero are shown as 'Unknown'.
--   bottle_volume_ml may not reflect multi-packs, so liters for minis may be too low (see query 11).
--   Sales are store orders from the state wholesaler, not consumer purchases.
WITH sized AS (
  SELECT EXTRACT(YEAR FROM date) AS yr,
         CASE
           WHEN bottle_volume_ml IS NULL OR bottle_volume_ml <= 0 THEN 'Unknown'
           WHEN bottle_volume_ml <= 100 THEN '1. Up to 100ml (minis)'
           WHEN bottle_volume_ml <= 375 THEN '2. 101-375ml'
           WHEN bottle_volume_ml < 750 THEN '3. 376-749ml'
           WHEN bottle_volume_ml = 750 THEN '4. 750ml'
           WHEN bottle_volume_ml <= 1000 THEN '5. 751ml-1L'
           ELSE '6. Over 1L'
         END AS size_band,
         sale_dollars, volume_sold_liters, bottles_sold
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
),
band_year AS (
  SELECT yr, size_band, SUM(sale_dollars) AS sales, SUM(volume_sold_liters) AS liters,
         SUM(bottles_sold) AS bottles
  FROM sized
  GROUP BY yr, size_band
)
SELECT yr AS year, size_band, bottles, ROUND(sales, 2) AS sales, ROUND(liters, 2) AS liters,
       ROUND(100 * sales / SUM(sales) OVER (PARTITION BY yr), 2) AS sales_share_pct,
       ROUND(100 * liters / SUM(liters) OVER (PARTITION BY yr), 2) AS liters_share_pct,
       ROUND(SAFE_DIVIDE(sales, liters), 2) AS dollars_per_liter
FROM band_year
ORDER BY year, size_band;
