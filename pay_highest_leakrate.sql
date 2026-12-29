WITH primary_gateway AS (
    SELECT
        order_id,
        MIN(gateway) AS gateway
    FROM payments
    GROUP BY order_id
),
calc AS (
    SELECT
        v.order_id,
        COALESCE(pg.gateway, 'No Payment') AS gateway,
        v.leak_type,
        CASE
            WHEN v.leak_type = 'Unpaid Order' THEN GREATEST(v.expected_net - v.total_paid, 0)
            WHEN v.leak_type = 'Over-Refund' THEN GREATEST(v.total_refunded - v.total_paid, 0)
            WHEN v.leak_type = 'Duplicate Refund' THEN GREATEST(v.total_refunded - v.total_paid, 0)
            WHEN v.leak_type = 'Excess Discount' THEN GREATEST(v.discount_amount - (v.order_amount * 0.30), 0)
            ELSE 0
        END AS loss_amount
    FROM vw_revenue_reconciliation v
    LEFT JOIN primary_gateway pg ON v.order_id = pg.order_id
)
SELECT
    gateway,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN leak_type <> 'Clean' THEN 1 ELSE 0 END) AS flagged_orders,
    ROUND(SUM(CASE WHEN leak_type <> 'Clean' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS leak_rate_pct,
    ROUND(SUM(loss_amount), 2) AS money_lost
FROM calc
GROUP BY gateway
ORDER BY leak_rate_pct DESC, money_lost DESC;