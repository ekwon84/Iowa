-- Question: did stores shift toward pricier products? Tests premiumization directly.
-- Method: 750ml bottles only. Items are put into four price tiers by their 2019 price and stay there.
-- Assumptions: tiers hold equal numbers of items, not equal volume. Items not sold in 2019 are shown separately.
WITH base AS (
  SELECT item_number,
         NTILE(4) OVER (ORDER BY SUM(sale_dollars) / SUM(volume_sold_liters)) AS tier
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2019-01-01' AND '2019-12-31' AND bottle_volume_ml = 750
  GROUP BY item_number
  HAVING SUM(sale_dollars) > 0 AND SUM(volume_sold_liters) > 0
),
tier_year AS (
  SELECT EXTRACT(YEAR FROM s.date) AS yr,
         IFNULL(CAST(b.tier AS STRING), 'not sold in 2019') AS price_tier,
         SUM(s.sale_dollars) AS sales, SUM(s.volume_sold_liters) AS liters
  FROM `bigquery-public-data.iowa_liquor_sales.sales` s
  LEFT JOIN base b ON b.item_number = s.item_number
  WHERE s.date BETWEEN '2016-01-01' AND '2025-12-31' AND s.bottle_volume_ml = 750
  GROUP BY yr, price_tier
)
SELECT yr AS year, price_tier, ROUND(sales, 2) AS sales, ROUND(liters, 2) AS liters,
       ROUND(100 * liters / SUM(liters) OVER (PARTITION BY yr), 2) AS liters_share_pct,
       ROUND(sales / liters, 2) AS dollars_per_liter
FROM tier_year
ORDER BY year, price_tier;
