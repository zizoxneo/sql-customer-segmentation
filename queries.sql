-- SQL Customer Segmentation Analysis
-- ================================
-- Author: Azzeddine Betar
-- Date: 2024
-- Database: PostgreSQL (compatible with MySQL, SQLite)

-- =====================================================
-- 1. CUSTOMER LIFETIME VALUE (CLV) ANALYSIS
-- =====================================================
-- Who are the most valuable customers?

SELECT 
    c.customer_id,
    c.name,
    c.segment,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.amount), 2) AS total_revenue,
    ROUND(AVG(o.amount), 2) AS avg_order_value,
    ROUND(SUM(o.amount) / COUNT(o.order_id), 2) AS clv_contribution
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name, c.segment
ORDER BY total_revenue DESC
LIMIT 20;

-- =====================================================
-- 2. SEGMENT PERFORMANCE ANALYSIS
-- =====================================================
-- Which customer segments drive the most revenue?

SELECT 
    c.segment,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.amount), 2) AS segment_revenue,
    ROUND(AVG(o.amount), 2) AS avg_order_value,
    ROUND(SUM(o.amount) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.segment
ORDER BY segment_revenue DESC;

-- =====================================================
-- 3. RFM ANALYSIS (Recency, Frequency, Monetary)
-- =====================================================
-- Identify best customers by purchase behavior

WITH customer_rfm AS (
    SELECT 
        c.customer_id,
        c.name,
        c.segment,
        MAX(o.order_date) AS last_order_date,
        COUNT(o.order_id) AS frequency,
        ROUND(SUM(o.amount), 2) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.name, c.segment
),
rfm_scores AS (
    SELECT 
        *,
        -- Recency: Days since last order (lower is better)
        (SELECT MAX(order_date) FROM orders) - last_order_date AS recency_days,

        -- Frequency Score (1-5)
        NTILE(5) OVER (ORDER BY frequency DESC) AS f_score,

        -- Monetary Score (1-5)
        NTILE(5) OVER (ORDER BY monetary DESC) AS m_score
    FROM customer_rfm
)
SELECT 
    customer_id,
    name,
    segment,
    last_order_date,
    recency_days,
    frequency,
    monetary,
    f_score,
    m_score,
    CASE 
        WHEN f_score >= 4 AND m_score >= 4 THEN 'VIP'
        WHEN f_score >= 3 AND m_score >= 3 THEN 'Loyal'
        WHEN f_score >= 2 AND m_score >= 2 THEN 'Regular'
        ELSE 'At Risk'
    END AS rfm_segment
FROM rfm_scores
ORDER BY monetary DESC
LIMIT 30;

-- =====================================================
-- 4. COHORT ANALYSIS (Customer Retention)
-- =====================================================
-- How well do we retain customers over time?

WITH first_orders AS (
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM orders
    GROUP BY customer_id
),
cohort_analysis AS (
    SELECT 
        fo.cohort_month,
        DATE_TRUNC('month', o.order_date) AS order_month,
        COUNT(DISTINCT o.customer_id) AS active_customers,
        COUNT(o.order_id) AS total_orders,
        ROUND(SUM(o.amount), 2) AS total_revenue
    FROM first_orders fo
    JOIN orders o ON fo.customer_id = o.customer_id
    GROUP BY fo.cohort_month, DATE_TRUNC('month', o.order_date)
)
SELECT 
    cohort_month,
    order_month,
    active_customers,
    total_orders,
    total_revenue,
    -- Calculate period (months since cohort start)
    EXTRACT(YEAR FROM order_month) * 12 + EXTRACT(MONTH FROM order_month) -
    (EXTRACT(YEAR FROM cohort_month) * 12 + EXTRACT(MONTH FROM cohort_month)) AS periods_since_first
FROM cohort_analysis
ORDER BY cohort_month, order_month;

-- =====================================================
-- 5. CHURN RISK IDENTIFICATION
-- =====================================================
-- Which customers haven't purchased recently?

WITH customer_activity AS (
    SELECT 
        c.customer_id,
        c.name,
        c.segment,
        MAX(o.order_date) AS last_order_date,
        COUNT(o.order_id) AS total_orders,
        ROUND(SUM(o.amount), 2) AS total_spent,
        -- Days since last order
        (SELECT MAX(order_date) FROM orders) - MAX(o.order_date) AS days_since_last_order
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.name, c.segment
)
SELECT 
    customer_id,
    name,
    segment,
    last_order_date,
    days_since_last_order,
    total_orders,
    total_spent,
    CASE 
        WHEN days_since_last_order > 180 THEN 'High Risk - 6+ months'
        WHEN days_since_last_order > 90 THEN 'Medium Risk - 3+ months'
        WHEN days_since_last_order > 30 THEN 'Low Risk - 1+ month'
        ELSE 'Active'
    END AS churn_risk
FROM customer_activity
WHERE days_since_last_order > 30
ORDER BY total_spent DESC, days_since_last_order DESC
LIMIT 25;

-- =====================================================
-- 6. PRODUCT CATEGORY PREFERENCES BY SEGMENT
-- =====================================================
-- What do different customer segments buy?

SELECT 
    c.segment,
    o.product_category,
    COUNT(o.order_id) AS orders_count,
    ROUND(SUM(o.amount), 2) AS category_revenue,
    ROUND(AVG(o.amount), 2) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.segment, o.product_category
ORDER BY c.segment, category_revenue DESC;

-- =====================================================
-- 7. HIGH-VALUE CUSTOMER CHARACTERISTICS
-- =====================================================
-- What defines our best customers?

WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        c.country,
        COUNT(o.order_id) AS order_count,
        ROUND(SUM(o.amount), 2) AS total_revenue,
        ROUND(AVG(o.amount), 2) AS avg_order_value,
        MIN(o.order_date) AS first_order,
        MAX(o.order_date) AS last_order
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.country
)
SELECT 
    country,
    COUNT(customer_id) AS customer_count,
    ROUND(AVG(total_revenue), 2) AS avg_customer_value,
    ROUND(AVG(order_count), 1) AS avg_orders_per_customer,
    ROUND(AVG(avg_order_value), 2) AS avg_order_size,
    ROUND(MAX(total_revenue), 2) AS highest_customer_value
FROM customer_metrics
GROUP BY country
ORDER BY avg_customer_value DESC;

-- =====================================================
-- 8. MARKETING SEGMENT RECOMMENDATIONS
-- =====================================================
-- Actionable insights for marketing campaigns

SELECT 
    segment,
    COUNT(customer_id) AS customer_count,
    ROUND(AVG( CASE 
        WHEN (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) > 5 
        THEN (SELECT SUM(amount) FROM orders o WHERE o.customer_id = c.customer_id)
        ELSE 0 
    END), 2) AS avg_revenue_active,
    CASE 
        WHEN segment IN ('Champions', 'Loyal Customers') THEN 'Reward & Retain'
        WHEN segment IN ('Potential Loyalist', 'New Customers') THEN 'Nurture & Grow'
        WHEN segment IN ('At Risk', 'Cannot Lose Them') THEN 'Win-back Campaign'
        WHEN segment IN ('Hibernating', 'Lost') THEN 'Re-activation'
        ELSE 'Monitor'
    END AS recommended_action
FROM customers c
GROUP BY segment
ORDER BY customer_count DESC;

-- =====================================================
-- KEY INSIGHTS SUMMARY
-- =====================================================
-- Run these queries to get quick business insights:

-- Q1: Top 10% customers generate what % of revenue?
-- (Use Query 1, look at cumulative revenue of top 10 customers)

-- Q2: Which segment has highest churn risk?
-- (Use Query 5, filter by 'High Risk')

-- Q3: What's our customer retention by cohort?
-- (Use Query 4, track active_customers over periods_since_first)

-- Q4: Which product category drives VIP segment?
-- (Use Query 6, filter for Champions segment)
