CREATE DATABASE IF NOT EXISTS revenue_leakage_db;
USE revenue_leakage_db;

CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    order_date DATE,
    customer_id VARCHAR(20),
    order_amount FLOAT,
    discount_amount FLOAT,
    status VARCHAR(20),
    expected_net INT,
    discount_pct FLOAT
);

CREATE TABLE Payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20),
    gateway VARCHAR(20),
    payment_status VARCHAR(20),
    paid_amount FLOAT
);

CREATE TABLE Refunds (
    refund_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20),
    refund_date DATE,
    refund_reason VARCHAR(50),
    refund_amount FLOAT,
    dup_order_flag varchar(20)
);
