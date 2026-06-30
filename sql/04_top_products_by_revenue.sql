SELECT description, SUM(quantity*price) AS total_revenue
FROM retail_transactions_clean
WHERE quantity > 0
  AND description NOT IN ('Manual', 'POSTAGE', 'DOTCOM POSTAGE')
GROUP BY description
ORDER BY total_revenue DESC
LIMIT 10;