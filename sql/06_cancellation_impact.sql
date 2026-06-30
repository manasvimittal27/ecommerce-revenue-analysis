SELECT 
    SUM(CASE WHEN quantity > 0 THEN quantity*price ELSE 0 END) AS gross_completed_revenue,
    SUM(CASE WHEN quantity < 0 THEN quantity*price*-1 ELSE 0 END) AS revenue_lost_to_cancellations,
    SUM(CASE WHEN quantity < 0 THEN quantity*price*-1 ELSE 0 END) 
        / SUM(CASE WHEN quantity > 0 THEN quantity*price ELSE 0 END) * 100 AS cancellation_impact_pct
FROM retail_transactions_clean;