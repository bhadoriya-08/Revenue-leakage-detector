USE revenue_leakage_db;

WITH calc AS (
    SELECT
        *,
        CASE
            WHEN leak_type = 'Unpaid Order' THEN GREATEST(expected_net - total_paid, 0)
            WHEN leak_type = 'Over-Refund' THEN GREATEST(total_refunded - total_paid, 0)
            WHEN leak_type = 'Duplicate Refund' THEN GREATEST(total_refunded - total_paid, 0)
            WHEN leak_type = 'Excess Discount' THEN GREATEST(discount_amount - (order_amount * 0.30), 0)
            ELSE 0
        END AS loss_amount
    FROM vw_revenue_reconciliation
)
SELECT
    leak_type,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    SUM(expected_net) AS expected_net_sum,
    SUM(total_paid) AS total_paid_sum,
    SUM(total_refunded) AS total_refunded_sum,
    ROUND(SUM(loss_amount), 2) AS money_lost
FROM calc
GROUP BY leak_type
ORDER BY money_lost DESC;