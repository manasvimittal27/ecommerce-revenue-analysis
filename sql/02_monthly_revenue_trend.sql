SELECT DATE_FORMAT(invoice_date, '%Y-%m') AS month, SUM(quantity*price) AS monthly_revenue
FROM retail_transactions_clean
WHERE quantity > 0
GROUP BY month
ORDER BY month;