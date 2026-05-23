/*******************************************************************************
  Olist E-Commerce Retail Performance: End-to-End Analytics Pipeline
  Author: Business & Data Analyst Candidate
  Database: olist_retail_project
  
  Description:
  This script contains the production-grade SQL queries engineered to extract, 
  clean, and transform raw transactional data. These queries serve as the 
  back-end operational engine for the Power BI Executive Dashboard.
*******************************************************************************/

-- =============================================================================
-- QUERY 1: EXECUTIVE KPI SUMMARY (Revenue, Order Counts, and Average Order Value)
-- Business Value: Establishes base-level performance indicators. Used to track 
-- overall health and historical cash flow of the retail marketplace.
-- =============================================================================

SELECT 
    -- Compute gross marketplace sales (Sum of all completed monetary actions)
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS total_revenue,
    
    -- Count actual unique transactions while ignoring incomplete/abandoned order rows
    COUNT(DISTINCT o.order_id) AS total_orders_placed,
    
    -- Calculate average transaction yield (AOV) to measure customer cart size
    ROUND((SUM(p.payment_value) / COUNT(DISTINCT o.order_id))::NUMERIC, 2) AS avg_order_value
FROM 
    olist_orders_dataset o
INNER JOIN 
    olist_order_payments_dataset p ON o.order_id = p.order_id
WHERE 
    o.order_status = 'delivered';


-- =============================================================================
-- QUERY 2: GEOGRAPHIC LOGISTICS ANALYSIS & BOTTLENECK FINDER
-- Business Value: Pinpoints regions with delivery congestion or heavy shipment volumes. 
-- Helps operations managers decide where to allocate local fulfillment hubs.
-- =============================================================================

SELECT 
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS regional_revenue,
    
    -- Analyze average days taken to fulfill shipment vs. carrier promises
    ROUND(AVG(EXTRACT(DAY FROM (o.order_delivered_customer_date::TIMESTAMP - o.order_purchase_timestamp::TIMESTAMP)))::NUMERIC, 1) AS avg_delivery_days,
    ROUND(AVG(EXTRACT(DAY FROM (o.order_estimated_delivery_date::TIMESTAMP - o.order_delivered_customer_date::TIMESTAMP)))::NUMERIC, 1) AS avg_days_ahead_of_schedule
FROM 
    olist_orders_dataset o
INNER JOIN 
    olist_customers_dataset c ON o.customer_id = c.customer_id
INNER JOIN 
    olist_order_payments_dataset p ON o.order_id = p.order_id
WHERE 
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 
    c.customer_state
ORDER BY 
    total_orders DESC;


-- =============================================================================
-- QUERY 3: INVENTORY OPTIMIZATION & HERO CATEGORY REVENUE
-- Business Value: Translates product categories to English, calculates revenue 
-- shares, and identifies underperforming "dead stock" categories.
-- =============================================================================

SELECT 
    COALESCE(t.product_category_name_english, p.product_category_name, 'Unknown/Uncategorized') AS category_name,
    COUNT(DISTINCT oi.order_id) AS items_sold,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS direct_product_revenue,
    
    -- Compute the proportion of total product sales this single category commands
    ROUND(
        (SUM(oi.price) * 100.0 / SUM(SUM(oi.price)) OVER())::NUMERIC, 
        2
    ) AS revenue_contribution_percentage
FROM 
    olist_order_items_dataset oi
INNER JOIN 
    olist_products_dataset p ON oi.product_id = p.product_id
LEFT JOIN 
    product_category_name_translation t ON p.product_category_name = t.product_category_name
GROUP BY 
    COALESCE(t.product_category_name_english, p.product_category_name, 'Unknown/Uncategorized')
ORDER BY 
    direct_product_revenue DESC;


-- =============================================================================
-- QUERY 4: TEMPORAL TRAFFIC ANALYSIS & PEAK SHOPPING HOURS
-- Business Value: Maps chronological consumer behavior trends. Used to coordinate 
-- hosting server scale-ups, email marketing blasts, and customer support shifts.
-- =============================================================================

SELECT 
    -- Isolate the hour portion from purchase timestamp text strings
    EXTRACT(HOUR FROM o.order_purchase_timestamp::TIMESTAMP) AS purchase_hour,
    COUNT(DISTINCT o.order_id) AS hourly_order_count,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS hourly_revenue_generated
FROM 
    olist_orders_dataset o
INNER JOIN 
    olist_order_payments_dataset p ON o.order_id = p.order_id
GROUP BY 
    purchase_hour
ORDER BY 
    purchase_hour ASC;


-- =============================================================================
-- QUERY 5: FINANCIAL ANALYTICS & REVENUE SHARE BY PAYMENT METHOD
-- Business Value: Investigates payment method preferences and average transaction size.
-- Guides checkout optimizations and merchant transaction-fee negotiations.
-- =============================================================================

SELECT 
    p.payment_type,
    COUNT(DISTINCT p.order_id) AS total_transactions,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS gross_payment_value,
    
    -- Find out if card users buy bigger items than cash voucher (Boleto) users
    ROUND(AVG(p.payment_value)::NUMERIC, 2) AS average_ticket_value,
    
    -- Calculate percentage breakdown of entire platforms payments
    ROUND(
        (SUM(p.payment_value) * 100.0 / SUM(SUM(p.payment_value)) OVER())::NUMERIC,
        2
    ) AS payment_market_share_percentage
FROM 
    olist_order_payments_dataset p
GROUP BY 
    p.payment_type
ORDER BY 
    gross_payment_value DESC;


-- =============================================================================
-- QUERY 6: MONTH-OVER-MONTH REVENUE GROWTH TRENDS
-- Business Value: Tracks corporate scalability. Evaluates historical growth rates
-- and seasonality trends over the e-commerce lifecycle (2017 - 2018).
-- =============================================================================

WITH MonthlyRevenue AS (
    SELECT 
        DATE_TRUNC('month', o.order_purchase_timestamp::TIMESTAMP) AS sales_month,
        SUM(p.payment_value) AS monthly_revenue
    FROM 
        olist_orders_dataset o
    INNER JOIN 
        olist_order_payments_dataset p ON o.order_id = p.order_id
    WHERE 
        o.order_status = 'delivered'
    GROUP BY 
        DATE_TRUNC('month', o.order_purchase_timestamp::TIMESTAMP)
)
SELECT 
    TO_CHAR(sales_month, 'YYYY-MM') AS fiscal_month,
    ROUND(monthly_revenue::NUMERIC, 2) AS total_revenue,
    
    -- Leverage Window analytic functions to calculate performance comparisons
    ROUND(LAG(monthly_revenue, 1) OVER (ORDER BY sales_month)::NUMERIC, 2) AS prior_month_revenue,
    
    -- Compute Month-over-Month Growth Rate
    ROUND(
        ((monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY sales_month)) * 100.0 / 
        LAG(monthly_revenue, 1) OVER (ORDER BY sales_month))::NUMERIC, 
        2
    ) AS mom_growth_rate_pct
FROM 
    MonthlyRevenue
ORDER BY 
    sales_month ASC;