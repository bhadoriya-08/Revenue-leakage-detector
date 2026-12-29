CREATE OR REPLACE VIEW vw_revenue_reconciliation AS
WITH pay_summary AS (
    SELECT
        order_id,
        SUM(paid_amount) AS total_paid
    FROM payments
    WHERE payment_status = 'Success'
    GROUP BY order_id
),
ref_summary AS (
    SELECT
        order_id,
        COUNT(refund_id) AS refund_count,
        SUM(refund_amount) AS total_refunded
    FROM refunds
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.order_date,
    o.customer_id,
    o.status,
    o.order_amount,
    o.discount_amount,
    COALESCE(o.expected_net, o.order_amount - o.discount_amount) AS expected_net,
    COALESCE(p.total_paid, 0) AS total_paid,
    COALESCE(r.refund_count, 0) AS refund_count,
    COALESCE(r.total_refunded, 0) AS total_refunded,
    CASE
        WHEN o.status = 'Delivered' AND COALESCE(p.total_paid, 0) = 0 THEN 'Unpaid Order'
        WHEN COALESCE(r.refund_count, 0) > 1 THEN 'Duplicate Refund'
        WHEN COALESCE(r.total_refunded, 0) > COALESCE(p.total_paid, 0) THEN 'Over-Refund'
        WHEN o.discount_amount > o.order_amount * 0.30 THEN 'Excess Discount'
        ELSE 'Clean'
    END AS leak_type
FROM orders o
LEFT JOIN pay_summary p ON o.order_id = p.order_id
LEFT JOIN ref_summary r ON o.order_id = r.order_id;

SELECT
    leak_type,
    COUNT(*) AS order_count,
    SUM(expected_net) AS expected_net_sum,
    SUM(total_paid) AS total_paid_sum,
    SUM(total_refunded) AS total_refunded_sum
FROM vw_revenue_reconciliation
GROUP BY leak_type
ORDER BY order_count DESC;

DROP TABLE IF EXISTS orders_stage, payments_stage, refunds_stage;