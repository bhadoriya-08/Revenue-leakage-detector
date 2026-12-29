USE revenue_leakage_db;

SELECT 'orders' AS tbl,
       COUNT(*) AS rows_cnt,
       COUNT(DISTINCT order_id) AS unique_ids,
       SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_dates
FROM orders
UNION ALL
SELECT 'payments',
       COUNT(*),
       COUNT(DISTINCT payment_id),
       SUM(CASE WHEN paid_amount IS NULL THEN 1 ELSE 0 END)
FROM payments
UNION ALL
SELECT 'refunds',
       COUNT(*),
       COUNT(DISTINCT refund_id),
       SUM(CASE WHEN refund_date IS NULL THEN 1 ELSE 0 END)
FROM refunds;