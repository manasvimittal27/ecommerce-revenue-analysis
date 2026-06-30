# 📊 E-Commerce Revenue & Cancellation Analytics

**A full-funnel business analytics project — from messy raw data to a published interactive dashboard — analyzing 1M+ e-commerce transactions to surface revenue trends, cancellation risk, and customer concentration.**

🔗 **[View the live Tableau dashboard →](https://public.tableau.com/app/profile/manasvi.mittal5409/viz/EcommerceRevenueandSalesAnalysis/E-CommerceSalesCancellationAnalytics)**

---

## Business Context

Order cancellations and customer concentration are two of the biggest hidden costs in e-commerce — they quietly erode margin and create revenue risk that doesn't show up until you go looking for it. This project replicates that investigation end-to-end: SQL for the core analysis, Python for cross-validation, and Tableau for a dashboard a business stakeholder could actually use.

**Dataset:** [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) (UCI Machine Learning Repository) — 1.07M transaction-level records from a UK-based online retailer, Dec 2009–Dec 2011, across 40+ countries.

---

## Key Findings

| Question | Finding |
|---|---|
| **Revenue trend** | Strong November seasonal peak (~£1.5M) driven by pre-holiday gift buying; apparent December decline is a partial-month artifact in the data, not a real drop |
| **Cancellation rate by country** | UK (94% of volume) holds a low 2.08% cancellation rate; Germany stands out with a statistically meaningful 5.18% rate on a large sample — a real, actionable signal worth investigating operationally |
| **Top products** | Led by "Regency Cakestand 3 Tier" (£330K) — required filtering out non-product admin line items ("Manual," "POSTAGE") that were skewing the raw ranking |
| **Customer concentration** | The top 100 customers (~0.2% of the customer base) drive **32.1%** of total revenue — a meaningful concentration risk |
| **Cancellation impact** | **£1.46M lost to cancellations — 7.2% of gross revenue** |

---

## Data Cleaning — What I Actually Found

This dataset looks clean on the surface and isn't. Three real issues had to be diagnosed and fixed before any analysis was trustworthy:

1. **34,335 duplicate rows (~3.2% of the dataset).** Before deduplicating, I checked *why* rows were duplicated — some duplicate line items could be legitimate (a customer buying the same product twice). Inspecting the duplicate groups showed identical timestamps, quantities, and prices repeated in clean multiples (6, 10, 12, 20×) — the signature of an export artifact, not real purchasing behavior. Removed with `SELECT DISTINCT`, not a blind `DELETE`.
2. **Unquoted commas in `description` corrupted the CSV export.** Product names like `"PAPER CRAFT, LITTLE BIRDIE"` broke column alignment during export, silently shifting `country` and `price` into the wrong fields for thousands of rows downstream. Caught by spot-checking a Tableau field list that showed decimal numbers where country names should be — traced back to the export step and fixed by re-exporting with explicit field quoting.
3. **243,007 rows (22.8%) with missing `customer_id`** — guest checkouts. Excluded from customer-level analysis (Q4) rather than dropped from the dataset entirely, since they're still valid sales for revenue analysis (Q1, Q3, Q5).

---

## Tech Stack & Approach

- **SQL (MySQL)** — all core business-question analysis: aggregation, conditional `CASE WHEN` logic, subqueries for the customer-concentration calculation
- **Python (Pandas, Matplotlib)** — independent cross-validation of the SQL findings using `.groupby()`/`.agg()`, confirming results match across tools
- **Tableau Public** — interactive, published dashboard for stakeholder-facing presentation

---

## Repository Structure

ecommerce-revenue-analysis/

├── sql/                                  # 6 business-question queries, data quality checks

├── python/

│   └── analysis.py                       # Pandas cross-validation + chart generation

├── dashboards/                           # Static chart exports

└── README.md

---

## SQL Highlights

```sql
-- Q4: What % of revenue comes from the top 100 customers?
SELECT
    (SELECT SUM(top_customer_revenue) FROM (
        SELECT customer_id, SUM(quantity*price) AS top_customer_revenue
        FROM retail_transactions_clean
        WHERE quantity > 0 AND customer_id IS NOT NULL AND customer_id != ''
        GROUP BY customer_id
        ORDER BY top_customer_revenue DESC
        LIMIT 100
    ) AS top_customers) / 
    (SELECT SUM(quantity*price) FROM retail_transactions_clean WHERE quantity > 0) * 100 
    AS pct_revenue_from_top_100;
```

See the [`sql/`](./sql) folder for all 6 queries with comments.

---

## Dashboard Preview

**Monthly Revenue Trend** — clear November seasonal peak, validated independently in both SQL and Python.

**Top 10 Products by Revenue** — filtered to exclude non-product administrative line items for an accurate ranking.

🔗 **[Explore the full interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/manasvi.mittal5409/viz/EcommerceRevenueandSalesAnalysis/E-CommerceSalesCancellationAnalytics)**

---

## What I'd Do Next

- Investigate Germany's elevated cancellation rate at the order/delivery level to identify a root cause
- Build a cohort-based retention view for the top 100 customers to understand whether concentration is growing or stable over time
- Add a Tableau parameter to let users toggle between gross and net (post-cancellation) revenue views

---

## Author

**Manasvi Mittal** — [LinkedIn](https://linkedin.com/in/manasvi-mittal-2410a820a) · [GitHub](https://github.com/manasvimittal27)