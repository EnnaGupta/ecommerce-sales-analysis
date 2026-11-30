-- Analytical SQL Queries & Cross-Tool Reconciliation
-- 0. Reconciliation Check (Must match Python cleaned_retail.csv)
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT invoice_no) AS total_orders,
    COUNT(DISTINCT customer_id) FILTER (WHERE customer_id IS NOT NULL) AS unique_customers,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM retail_sales;

-- 1. Total Revenue by Country (with UK vs International & Revenue Share)
SELECT
    country,
    CASE WHEN is_uk THEN 'UK' ELSE 'International' END AS market,
    COUNT(DISTINCT invoice_no) AS total_orders,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM retail_sales
GROUP BY country, is_uk
ORDER BY total_revenue DESC;

-- 2. Monthly Revenue Trend & MoM Growth % (Window Function + Partial Month Flag)
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', invoice_date)::DATE AS month_start,
        BOOL_OR(is_partial_month) AS is_partial_month,
        COUNT(DISTINCT invoice_no) AS total_orders,
        ROUND(SUM(revenue), 2) AS monthly_revenue
    FROM retail_sales
    GROUP BY DATE_TRUNC('month', invoice_date)
)
SELECT
    month_start,
    is_partial_month,
    total_orders,
    monthly_revenue,
    LAG(monthly_revenue) OVER (ORDER BY month_start) AS prev_month_revenue,
    ROUND(
        100.0 * (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month_start))
        / NULLIF(LAG(monthly_revenue) OVER (ORDER BY month_start), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY month_start;

-- 3. Top 10 Products by Revenue
WITH product_rev AS (
    SELECT
        stock_code,
        MAX(description) AS description,
        SUM(quantity) AS total_units_sold,
        ROUND(SUM(revenue), 2) AS total_revenue
    FROM retail_sales
    GROUP BY stock_code
)
SELECT
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    stock_code,
    description,
    total_units_sold,
    total_revenue
FROM product_rev
ORDER BY total_revenue DESC
LIMIT 10;

-- 4. Top 10 Customers by Spending (Excluding NULL CustomerID)
SELECT
    customer_id,
    MAX(country) AS country,
    COUNT(DISTINCT invoice_no) AS total_orders,
    ROUND(SUM(revenue), 2) AS total_spent,
    ROUND(SUM(revenue) / COUNT(DISTINCT invoice_no), 2) AS avg_order_value
FROM retail_sales
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

-- 5. Average Order Value (Mean & Median via PERCENTILE_CONT)
WITH order_values AS (
    SELECT
        invoice_no,
        SUM(revenue) AS order_revenue
    FROM retail_sales
    GROUP BY invoice_no
)
SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(order_revenue), 2) AS mean_aov,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY order_revenue)::NUMERIC, 2) AS median_aov
FROM order_values;

-- 6. High-Frequency Customers (> 5 Distinct Invoices)
SELECT
    customer_id,
    MAX(country) AS country,
    COUNT(DISTINCT invoice_no) AS distinct_orders,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM retail_sales
WHERE customer_id IS NOT NULL
GROUP BY customer_id
HAVING COUNT(DISTINCT invoice_no) > 5
ORDER BY distinct_orders DESC, total_revenue DESC;
