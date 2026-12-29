USE revenue_leakage_db;

DROP TABLE IF EXISTS orders_stage;
CREATE TABLE orders_stage (
    order_id VARCHAR(50),
    order_date VARCHAR(50),
    customer_id VARCHAR(50),
    order_amount VARCHAR(50),
    discount_amount VARCHAR(50),
    status VARCHAR(50),
    Expected_net Varchar(50),
    Discount_pct VARCHAR(50)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Orders.csv'
INTO TABLE orders_stage
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

TRUNCATE TABLE orders;

INSERT INTO orders (order_id, order_date, customer_id, order_amount, discount_amount, status,Expected_net,Discount_pct)
SELECT
    TRIM(order_id),
    STR_TO_DATE(TRIM(order_date), '%Y-%m-%d'),
    TRIM(customer_id),
    ROUND(CAST(REPLACE(REPLACE(TRIM(order_amount), ',', ''), '$', '') AS DECIMAL(12,2))),
    ROUND(CAST(REPLACE(REPLACE(TRIM(discount_amount), ',', ''), '$', '') AS DECIMAL(12,2))),
    TRIM(status),
    ROUND(CAST(REPLACE(REPLACE(TRIM(Expected_net), ',', ''), '$', '')AS DECIMAL(12,2))),
    CAST(NULLIF(REPLACE(REPLACE(TRIM(Discount_pct), '%', ''), ',', ''), '') AS DECIMAL(6,2))
FROM orders_stage
WHERE order_id IS NOT NULL AND TRIM(order_id) <> '';


DROP TABLE IF EXISTS payments_stage;
CREATE TABLE payments_stage (
    payment_id VARCHAR(50),
    order_id VARCHAR(50),
    gateway VARCHAR(50),
    payment_status VARCHAR(50),
    paid_amount VARCHAR(50)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Payments.csv'
INTO TABLE payments_stage
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

TRUNCATE TABLE payments;

INSERT INTO payments(payment_id, order_id, gateway, payment_status, paid_amount)
SELECT
    TRIM(payment_id),
    TRIM(order_id),
    TRIM(gateway),
    TRIM(payment_status),
    ROUND(CAST(REPLACE(REPLACE(TRIM(paid_amount), ',', ''), '$', '') AS DECIMAL(12,2)))
FROM payments_stage;

DROP TABLE IF EXISTS refunds_stage;
CREATE TABLE refunds_stage (
    refund_id VARCHAR(50),
    order_id VARCHAR(50),
    refund_date VARCHAR(50),
    refund_reason VARCHAR(100),
    refund_amount VARCHAR(50),
    dup_order_flag VARCHAR(50)
   );
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Refunds.csv'
INTO TABLE refunds_stage
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

TRUNCATE TABLE refunds;

INSERT INTO refunds(refund_id, order_id, refund_date, refund_reason, refund_amount,dup_order_flag)
SELECT
    TRIM(refund_id),
    TRIM(order_id),
    STR_TO_DATE(TRIM(refund_date), '%Y-%m-%d'),
    TRIM(refund_reason),
    ROUND(CAST(REPLACE(REPLACE(TRIM(refund_amount), ',', ''), '$', '') AS DECIMAL(12,2))),
    TRIM(dup_order_flag)
FROM refunds_stage;

SELECT * FROM orders LIMIT 5;
SELECT * FROM payments LIMIT 5;
SELECT * FROM refunds LIMIT 5;
