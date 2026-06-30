SELECT 
    (SELECT SUM(top_customer_revenue) 
     FROM (
         SELECT customer_id, SUM(quantity*price) AS top_customer_revenue
         FROM retail_transactions_clean
         WHERE quantity > 0 AND customer_id IS NOT NULL AND customer_id != ''
         GROUP BY customer_id
         ORDER BY top_customer_revenue DESC
         LIMIT 100
     ) AS top_customers) AS top_100_revenue,
    (SELECT SUM(quantity*price) FROM retail_transactions_clean WHERE quantity > 0) AS total_revenue,
    (SELECT SUM(top_customer_revenue) 
     FROM (
         SELECT customer_id, SUM(quantity*price) AS top_customer_revenue
         FROM retail_transactions_clean
         WHERE quantity > 0 AND customer_id IS NOT NULL AND customer_id != ''
         GROUP BY customer_id
         ORDER BY top_customer_revenue DESC
         LIMIT 100
     ) AS top_customers2) 
     / (SELECT SUM(quantity*price) FROM retail_transactions_clean WHERE quantity > 0) * 100 
     AS pct_revenue_from_top_100;