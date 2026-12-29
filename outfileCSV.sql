USE revenue_leakage_db;

SELECT
    'order_id', 'order_date', 'order_month', 'customer_id', 'status',
    'order_amount', 'discount_amount', 'expected_net', 'total_paid',
    'refund_count', 'total_refunded', 'leak_type', 'loss_amount'
UNION ALL
SELECT
    order_id,
    order_date,
    DATE_FORMAT(order_date, '%Y-%m'),
    customer_id,
    status,
    order_amount,
    discount_amount,
    expected_net,
    total_paid,
    refund_count,
    total_refunded,
    leak_type,
    ROUND(
        CASE
            WHEN leak_type = 'Unpaid Order' THEN GREATEST(expected_net - total_paid, 0)
            WHEN leak_type = 'Over-Refund' THEN GREATEST(total_refunded - total_paid, 0)
            WHEN leak_type = 'Duplicate Refund' THEN GREATEST(total_refunded - total_paid, 0)
            WHEN leak_type = 'Excess Discount' THEN GREATEST(discount_amount - (order_amount * 0.30), 0)
            ELSE 0
        END,
        2
    )
FROM vw_revenue_reconciliation
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/vw_revenue_reconciliation.csv'
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n';