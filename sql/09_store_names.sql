-- Question: do the channel rules in query 08 work on every store, not just the largest 500 names?
-- Method: one row per store with its most recent name, the name query 08 classifies.
-- Assumption: used only to test the rules. No finding is based on this file.
SELECT store_number,
       ARRAY_AGG(store_name IGNORE NULLS ORDER BY date DESC LIMIT 1)[OFFSET(0)] AS latest_name,
       COUNT(DISTINCT store_name) AS names_used,
       ROUND(SUM(sale_dollars), 2) AS sales
FROM `bigquery-public-data.iowa_liquor_sales.sales`
WHERE date BETWEEN '2016-01-01' AND '2025-12-31'
GROUP BY store_number
ORDER BY sales DESC;
