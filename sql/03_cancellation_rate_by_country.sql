SELECT 
    country,
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN quantity < 0 THEN 1 ELSE 0 END) AS cancelled_transactions,
    SUM(CASE WHEN quantity < 0 THEN 1 ELSE 0 END) / COUNT(*) * 100 AS cancellation_rate_pct
FROM retail_transactions_clean
GROUP BY country
HAVING COUNT(*) >= 500
ORDER BY cancellation_rate_pct DESC;