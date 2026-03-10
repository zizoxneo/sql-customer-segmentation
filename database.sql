-- Database Schema for Customer Segmentation Project
-- ================================================

-- Create Customers Table
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    signup_date DATE NOT NULL,
    segment VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Orders Table
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    product_category VARCHAR(50) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Create Indexes for Performance
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_customers_segment ON customers(segment);
CREATE INDEX idx_customers_country ON customers(country);

-- Sample Data Insert Statements (first 5 rows each)
-- Customers
INSERT INTO customers (customer_id, name, email, signup_date, segment, country) VALUES
(1001, 'Customer_1001', 'customer1001@email.com', '2023-03-15', 'Champions', 'USA'),
(1002, 'Customer_1002', 'customer1002@email.com', '2023-07-22', 'Loyal Customers', 'UK'),
(1003, 'Customer_1003', 'customer1003@email.com', '2023-11-08', 'Potential Loyalist', 'Canada'),
(1004, 'Customer_1004', 'customer1004@email.com', '2023-01-30', 'New Customers', 'Germany'),
(1005, 'Customer_1005', 'customer1005@email.com', '2023-05-12', 'At Risk', 'USA');

-- Orders
INSERT INTO orders (order_id, customer_id, order_date, amount, product_category, payment_method) VALUES
(10001, 1001, '2023-04-10', 245.50, 'Electronics', 'Credit Card'),
(10002, 1001, '2023-05-15', 189.99, 'Clothing', 'PayPal'),
(10003, 1002, '2023-08-01', 156.00, 'Home', 'Credit Card'),
(10004, 1003, '2023-12-05', 89.99, 'Books', 'Apple Pay'),
(10005, 1005, '2023-06-20', 234.50, 'Sports', 'Credit Card');

-- Business Views for Easy Analysis
-- ================================

-- View: Customer Summary
CREATE VIEW customer_summary AS
SELECT 
    c.customer_id,
    c.name,
    c.segment,
    c.country,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.amount), 0) AS total_revenue,
    COALESCE(AVG(o.amount), 0) AS avg_order_value,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name, c.segment, c.country;

-- View: Monthly Revenue
CREATE VIEW monthly_revenue AS
SELECT 
    DATE_TRUNC('month', order_date) AS month,
    COUNT(DISTINCT customer_id) AS active_customers,
    COUNT(order_id) AS total_orders,
    SUM(amount) AS revenue
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
