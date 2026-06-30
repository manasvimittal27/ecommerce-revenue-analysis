-- Check for missing customer IDs (guest checkouts)
SELECT COUNT(*) FROM retail_transactions 
WHERE customer_id IS NULL OR customer_id = '';

-- Check for cancelled orders (negative quantity)
SELECT COUNT(*) FROM retail_transactions WHERE quantity < 0;

-- Check for duplicate rows
SELECT COUNT(*) AS duplicate_groups
FROM (
    SELECT invoice, stock_code, description, quantity, invoice_date, price, customer_id, country
    FROM retail_transactions
    GROUP BY invoice, stock_code, description, quantity, invoice_date, price, customer_id, country
    HAVING COUNT(*) > 1
) AS dups;

-- Confirm date range
SELECT MIN(invoice_date), MAX(invoice_date) FROM retail_transactions;

-- Remove duplicates into a clean table
CREATE TABLE retail_transactions_clean AS
SELECT DISTINCT invoice, stock_code, description, quantity, invoice_date, price, customer_id, country
FROM retail_transactions;