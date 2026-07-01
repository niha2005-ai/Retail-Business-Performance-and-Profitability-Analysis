-- ============================================================================
-- RETAIL BUSINESS ANALYTICS - 50+ SQL ANALYTICS QUERIES (FIXED)
-- File: 03_analytics_queries.sql
-- Covers: Aggregates, Window Functions, CTEs, Views, Stored Procs, Triggers
-- ============================================================================

USE retail_analytics;

-- ============================================================================
-- SECTION A: SALES PERFORMANCE ANALYSIS (Queries 1-8)
-- ============================================================================

-- Q1: Total KPIs Overview
SELECT
    COUNT(DISTINCT f.order_id)                       AS total_orders,
    COUNT(*)                                          AS total_line_items,
    ROUND(SUM(f.sales), 2)                           AS total_revenue,
    ROUND(SUM(f.profit), 2)                          AS total_profit,
    ROUND(SUM(f.profit) / SUM(f.sales) * 100, 2)    AS overall_margin_pct,
    ROUND(AVG(f.sales), 2)                           AS avg_order_value,
    ROUND(AVG(f.discount) * 100, 2)                  AS avg_discount_pct,
    ROUND(SUM(f.shipping_cost), 2)                   AS total_shipping_cost,
    COUNT(DISTINCT f.customer_id)                     AS unique_customers,
    COUNT(DISTINCT f.product_id)                      AS unique_products
FROM fact_orders f;

-- Q2: Year-over-Year Revenue & Profit Growth
SELECT
    YEAR(order_date)                                  AS yr,
    ROUND(SUM(sales), 2)                             AS revenue,
    ROUND(SUM(profit), 2)                            AS profit,
    ROUND(SUM(profit)/SUM(sales)*100, 2)             AS margin_pct,
    ROUND(SUM(sales) - LAG(SUM(sales)) OVER (ORDER BY YEAR(order_date)), 2)   AS revenue_yoy_change,
    ROUND((SUM(sales) - LAG(SUM(sales)) OVER (ORDER BY YEAR(order_date)))
          / LAG(SUM(sales)) OVER (ORDER BY YEAR(order_date)) * 100, 2)        AS revenue_growth_pct
FROM fact_orders
GROUP BY YEAR(order_date)
ORDER BY yr;

-- Q3: Monthly Revenue Trend with 3-Month Moving Average
WITH monthly AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS yr_month,
        YEAR(order_date)  AS yr,
        MONTH(order_date) AS mo,
        SUM(sales)        AS monthly_sales,
        SUM(profit)       AS monthly_profit
    FROM fact_orders
    GROUP BY yr_month, yr, mo
)
SELECT
    yr_month,
    ROUND(monthly_sales, 2)  AS sales,
    ROUND(monthly_profit, 2) AS profit,
    ROUND(AVG(monthly_sales) OVER (
        ORDER BY yr, mo
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS sales_3mo_ma,
    ROUND(SUM(monthly_sales) OVER (ORDER BY yr, mo), 2) AS cumulative_sales
FROM monthly
ORDER BY yr_month;

-- Q4: Quarterly Performance
SELECT
    YEAR(order_date)                              AS yr,
    CONCAT('Q', QUARTER(order_date))             AS quarter,
    COUNT(DISTINCT order_id)                      AS orders,
    ROUND(SUM(sales), 2)                         AS revenue,
    ROUND(SUM(profit), 2)                        AS profit,
    ROUND(SUM(profit)/SUM(sales)*100, 2)         AS margin_pct,
    ROUND(AVG(sales), 2)                         AS avg_order_value
FROM fact_orders
GROUP BY yr, quarter
ORDER BY yr, quarter;

-- Q5: Day-of-Week Sales Pattern
SELECT
    DAYNAME(order_date)                          AS day_name,
    DAYOFWEEK(order_date)                        AS day_num,
    COUNT(DISTINCT order_id)                     AS orders,
    ROUND(SUM(sales), 2)                        AS revenue,
    ROUND(AVG(sales), 2)                        AS avg_sale
FROM fact_orders
GROUP BY day_name, day_num
ORDER BY day_num;

-- Q6: Sales by Segment
SELECT
    ds.segment_name,
    COUNT(DISTINCT f.order_id)                   AS orders,
    COUNT(DISTINCT f.customer_id)                AS customers,
    ROUND(SUM(f.sales), 2)                      AS revenue,
    ROUND(SUM(f.profit), 2)                     AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2)    AS margin_pct,
    ROUND(AVG(f.sales), 2)                      AS avg_order_value
FROM fact_orders f
JOIN dim_customer dc  ON dc.customer_id = f.customer_id
JOIN dim_segment  ds  ON ds.segment_id  = dc.segment_id
GROUP BY ds.segment_name
ORDER BY revenue DESC;

-- Q7: Shipping Mode Performance
SELECT
    sm.ship_mode_name,
    COUNT(DISTINCT f.order_id)                   AS orders,
    ROUND(SUM(f.sales), 2)                      AS revenue,
    ROUND(SUM(f.shipping_cost), 2)              AS total_ship_cost,
    ROUND(AVG(f.shipping_cost), 2)              AS avg_ship_cost_per_item,
    ROUND(SUM(f.shipping_cost)/SUM(f.sales)*100, 2) AS shipping_as_pct_of_sales,
    ROUND(AVG(DATEDIFF(f.ship_date, f.order_date)), 1) AS avg_ship_days
FROM fact_orders f
JOIN dim_ship_mode sm ON sm.ship_mode_id = f.ship_mode_id
GROUP BY sm.ship_mode_name
ORDER BY revenue DESC;

-- Q8: Order Size Distribution (CASE bucketing)
SELECT
    CASE
        WHEN sales < 50    THEN 'Micro (<$50)'
        WHEN sales < 200   THEN 'Small ($50-$200)'
        WHEN sales < 500   THEN 'Medium ($200-$500)'
        WHEN sales < 1000  THEN 'Large ($500-$1K)'
        ELSE                    'Enterprise (>$1K)'
    END AS order_bucket,
    COUNT(*)                                AS transactions,
    ROUND(SUM(sales), 2)                   AS revenue,
    ROUND(SUM(profit), 2)                  AS profit,
    ROUND(AVG(profit_margin), 2)           AS avg_margin_pct
FROM fact_orders
GROUP BY order_bucket
ORDER BY MIN(sales);

-- ============================================================================
-- SECTION B: PROFITABILITY ANALYSIS (Queries 9-15)
-- ============================================================================

-- Q9: Category Profitability
SELECT
    dc.category_name,
    COUNT(*)                                   AS transactions,
    ROUND(SUM(f.sales), 2)                    AS revenue,
    ROUND(SUM(f.cost), 2)                     AS total_cost,
    ROUND(SUM(f.shipping_cost), 2)            AS total_shipping,
    ROUND(SUM(f.profit), 2)                   AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2)  AS margin_pct,
    ROUND(AVG(f.discount)*100, 2)             AS avg_discount_pct
FROM fact_orders f
JOIN dim_product      dp  ON dp.product_id    = f.product_id
JOIN dim_sub_category dsc ON dsc.sub_category_id = dp.sub_category_id
JOIN dim_category     dc  ON dc.category_id   = dsc.category_id
GROUP BY dc.category_name
ORDER BY profit DESC;

-- Q10: Sub-category Profitability
SELECT
    dc.category_name,
    dsc.sub_category_name,
    COUNT(*)                                    AS transactions,
    ROUND(SUM(f.sales), 2)                     AS revenue,
    ROUND(SUM(f.profit), 2)                    AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2)   AS margin_pct,
    ROUND(AVG(f.discount)*100, 2)              AS avg_discount_pct,
    CASE
        WHEN SUM(f.profit)/SUM(f.sales) < 0     THEN 'Loss-Making'
        WHEN SUM(f.profit)/SUM(f.sales) < 0.10  THEN 'Low Margin'
        WHEN SUM(f.profit)/SUM(f.sales) < 0.25  THEN 'Healthy'
        ELSE                                          'High Margin'
    END AS profitability_flag
FROM fact_orders f
JOIN dim_product      dp  ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc ON dsc.sub_category_id = dp.sub_category_id
JOIN dim_category     dc  ON dc.category_id      = dsc.category_id
GROUP BY dc.category_name, dsc.sub_category_name
ORDER BY profit DESC;

-- Q11: Top 10 Most Profitable Products
SELECT
    f.product_id,
    dp.product_name,
    dsc.sub_category_name,
    COUNT(*) AS orders,
    ROUND(SUM(f.sales), 2)  AS revenue,
    ROUND(SUM(f.profit), 2) AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2) AS margin_pct
FROM fact_orders f
JOIN dim_product dp         ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc   ON dsc.sub_category_id = dp.sub_category_id
GROUP BY f.product_id, dp.product_name, dsc.sub_category_name
ORDER BY profit DESC
LIMIT 10;

-- Q12: Bottom 10 Loss-Making Products
SELECT
    f.product_id,
    dp.product_name,
    dsc.sub_category_name,
    COUNT(*) AS orders,
    ROUND(SUM(f.sales), 2)  AS revenue,
    ROUND(SUM(f.profit), 2) AS profit,
    ROUND(AVG(f.discount)*100, 2) AS avg_discount_pct
FROM fact_orders f
JOIN dim_product dp         ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc   ON dsc.sub_category_id = dp.sub_category_id
GROUP BY f.product_id, dp.product_name, dsc.sub_category_name
HAVING profit < 0
ORDER BY profit ASC
LIMIT 10;

-- Q13: Profit Margin Ranking by Sub-Category
SELECT
    dsc.sub_category_name,
    ROUND(SUM(f.profit), 2)                    AS total_profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2)   AS margin_pct,
    RANK()      OVER (ORDER BY SUM(f.profit)/SUM(f.sales) DESC) AS margin_rank,
    DENSE_RANK()OVER (ORDER BY SUM(f.profit) DESC)              AS profit_rank
FROM fact_orders f
JOIN dim_product dp         ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc   ON dsc.sub_category_id = dp.sub_category_id
GROUP BY dsc.sub_category_name;

-- Q14: Discount Impact on Profitability
SELECT
    CASE
        WHEN discount = 0    THEN '0% (No Discount)'
        WHEN discount <= 0.1 THEN '1-10%'
        WHEN discount <= 0.2 THEN '11-20%'
        WHEN discount <= 0.3 THEN '21-30%'
        WHEN discount <= 0.5 THEN '31-50%'
        ELSE                      '51%+ (Deep Discount)'
    END AS discount_band,
    COUNT(*)                                AS transactions,
    ROUND(AVG(profit_margin), 2)           AS avg_margin_pct,
    ROUND(SUM(profit), 2)                  AS total_profit,
    ROUND(AVG(profit), 2)                  AS avg_profit_per_txn,
    ROUND(SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END)/COUNT(*)*100, 2) AS loss_rate_pct
FROM fact_orders
GROUP BY discount_band
ORDER BY AVG(discount);

-- Q15: Running Profit Total (Cumulative) by Month
SELECT
    DATE_FORMAT(order_date,'%Y-%m')             AS yr_month,
    ROUND(SUM(profit), 2)                       AS monthly_profit,
    ROUND(SUM(SUM(profit)) OVER (
        ORDER BY DATE_FORMAT(order_date,'%Y-%m')
    ), 2)                                       AS cumulative_profit
FROM fact_orders
GROUP BY yr_month
ORDER BY yr_month;

-- ============================================================================
-- SECTION C: CUSTOMER ANALYSIS (Queries 16-22)
-- ============================================================================

-- Q16: Top 20 Customers by Revenue
SELECT
    f.customer_id,
    dc.customer_name,
    ds.segment_name,
    dci.city_name,
    dst.state_name,
    COUNT(DISTINCT f.order_id)              AS total_orders,
    ROUND(SUM(f.sales), 2)                 AS lifetime_revenue,
    ROUND(SUM(f.profit), 2)                AS lifetime_profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2) AS margin_pct,
    ROUND(AVG(f.sales), 2)                 AS avg_order_value
FROM fact_orders f
JOIN dim_customer dc  ON dc.customer_id = f.customer_id
JOIN dim_segment  ds  ON ds.segment_id  = dc.segment_id
JOIN dim_city    dci  ON dci.city_id    = dc.city_id
JOIN dim_state   dst  ON dst.state_id   = dci.state_id
GROUP BY f.customer_id, dc.customer_name, ds.segment_name, dci.city_name, dst.state_name
ORDER BY lifetime_revenue DESC
LIMIT 20;

-- Q17: Bottom 20 Customers
SELECT
    f.customer_id,
    dc.customer_name,
    ds.segment_name,
    COUNT(DISTINCT f.order_id)  AS total_orders,
    ROUND(SUM(f.sales), 2)     AS lifetime_revenue,
    ROUND(SUM(f.profit), 2)    AS lifetime_profit,
    ROUND(AVG(f.discount)*100, 2) AS avg_discount_pct
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_segment  ds ON ds.segment_id  = dc.segment_id
GROUP BY f.customer_id, dc.customer_name, ds.segment_name
ORDER BY lifetime_profit ASC
LIMIT 20;

-- Q18: RFM Scoring
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(order_date) FROM fact_orders), MAX(order_date)) AS recency_days,
        COUNT(DISTINCT order_id)                                              AS frequency,
        ROUND(SUM(sales), 2)                                                 AS monetary
    FROM fact_orders
    GROUP BY customer_id
),
rfm_scored AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days ASC)  AS R_score,
        NTILE(5) OVER (ORDER BY frequency DESC)    AS F_score,
        NTILE(5) OVER (ORDER BY monetary DESC)     AS M_score
    FROM rfm_base
)
SELECT
    r.customer_id,
    dc.customer_name,
    r.recency_days,
    r.frequency,
    r.monetary,
    r.R_score,
    r.F_score,
    r.M_score,
    (r.R_score + r.F_score + r.M_score) AS rfm_total,
    CASE
        WHEN (r.R_score + r.F_score + r.M_score) >= 13 THEN 'Champions'
        WHEN (r.R_score + r.F_score + r.M_score) >= 10 THEN 'Loyal Customers'
        WHEN (r.R_score + r.F_score + r.M_score) >= 7  THEN 'Potential Loyalist'
        WHEN r.R_score >= 4                             THEN 'Recent Customers'
        WHEN r.R_score <= 2 AND r.F_score >= 3         THEN 'At Risk'
        WHEN r.R_score <= 2 AND r.M_score >= 3         THEN 'Cant Lose Them'
        WHEN (r.R_score + r.F_score + r.M_score) <= 5  THEN 'Lost'
        ELSE 'Hibernating'
    END AS rfm_segment
FROM rfm_scored r
JOIN dim_customer dc ON dc.customer_id = r.customer_id
ORDER BY rfm_total DESC;

-- Q19: Customer Retention - Repeat vs One-Time Buyers
SELECT
    CASE WHEN order_count = 1 THEN 'One-Time Buyer' ELSE 'Repeat Buyer' END AS buyer_type,
    COUNT(*) AS customers,
    ROUND(AVG(lifetime_revenue), 2) AS avg_lifetime_revenue,
    ROUND(AVG(lifetime_profit), 2)  AS avg_lifetime_profit
FROM (
    SELECT customer_id,
           COUNT(DISTINCT order_id) AS order_count,
           SUM(sales)               AS lifetime_revenue,
           SUM(profit)              AS lifetime_profit
    FROM fact_orders
    GROUP BY customer_id
) t
GROUP BY buyer_type;

-- Q20: Month-over-Month Customer Activity (LAG)
WITH monthly_cust AS (
    SELECT
        DATE_FORMAT(order_date,'%Y-%m') AS yr_month,
        COUNT(DISTINCT customer_id)      AS active_customers
    FROM fact_orders
    GROUP BY yr_month
)
SELECT
    yr_month,
    active_customers,
    LAG(active_customers) OVER (ORDER BY yr_month)                         AS prev_month_customers,
    active_customers - LAG(active_customers) OVER (ORDER BY yr_month)      AS mom_change,
    ROUND((active_customers - LAG(active_customers) OVER (ORDER BY yr_month))
          / LAG(active_customers) OVER (ORDER BY yr_month) * 100, 2)      AS mom_growth_pct
FROM monthly_cust
ORDER BY yr_month;

-- Q21: Customer Lifetime Value Percentile Bands (FIXED for MySQL)
SELECT
    clv_tier,
    COUNT(*)            AS customers,
    ROUND(SUM(ltv), 2) AS total_ltv,
    ROUND(AVG(ltv), 2) AS avg_ltv
FROM (
    SELECT
        ltv,
        CASE
            WHEN PERCENT_RANK() OVER (ORDER BY ltv) >= 0.80 THEN 'Top 20% (Platinum)'
            WHEN PERCENT_RANK() OVER (ORDER BY ltv) >= 0.50 THEN 'Mid 30% (Gold)'
            WHEN PERCENT_RANK() OVER (ORDER BY ltv) >= 0.20 THEN 'Lower 30% (Silver)'
            ELSE 'Bottom 20% (Bronze)'
        END AS clv_tier
    FROM (
        SELECT customer_id, SUM(sales) AS ltv
        FROM fact_orders
        GROUP BY customer_id
    ) AS clv_base
) AS ranked
GROUP BY clv_tier
ORDER BY total_ltv DESC;

-- Q22: New vs Returning Customers by Year
WITH first_order AS (
    SELECT customer_id, MIN(YEAR(order_date)) AS first_year
    FROM fact_orders GROUP BY customer_id
)
SELECT
    YEAR(f.order_date) AS yr,
    SUM(CASE WHEN fo.first_year = YEAR(f.order_date) THEN 1 ELSE 0 END) AS new_customers,
    SUM(CASE WHEN fo.first_year < YEAR(f.order_date)  THEN 1 ELSE 0 END) AS returning_customers
FROM fact_orders f
JOIN first_order fo ON fo.customer_id = f.customer_id
GROUP BY yr
ORDER BY yr;

-- ============================================================================
-- SECTION D: REGIONAL & STATE ANALYSIS (Queries 23-28)
-- ============================================================================

-- Q23: Regional Sales Heatmap Data
SELECT
    dr.region_name,
    COUNT(DISTINCT f.customer_id)              AS customers,
    COUNT(DISTINCT f.order_id)                 AS orders,
    ROUND(SUM(f.sales), 2)                    AS revenue,
    ROUND(SUM(f.profit), 2)                   AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2)  AS margin_pct,
    ROUND(AVG(f.discount)*100, 2)             AS avg_discount_pct,
    ROUND(SUM(f.shipping_cost), 2)            AS total_shipping
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_city    dci ON dci.city_id    = dc.city_id
JOIN dim_state   dst ON dst.state_id   = dci.state_id
JOIN dim_region  dr  ON dr.region_id   = dst.region_id
GROUP BY dr.region_name
ORDER BY revenue DESC;

-- Q24: State-wise Performance with Ranking
SELECT
    dst.state_name,
    dr.region_name,
    COUNT(DISTINCT f.order_id)                AS orders,
    ROUND(SUM(f.sales), 2)                   AS revenue,
    ROUND(SUM(f.profit), 2)                  AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2) AS margin_pct,
    RANK() OVER (ORDER BY SUM(f.sales) DESC)  AS revenue_rank,
    RANK() OVER (ORDER BY SUM(f.profit) DESC) AS profit_rank
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_city    dci ON dci.city_id    = dc.city_id
JOIN dim_state   dst ON dst.state_id   = dci.state_id
JOIN dim_region  dr  ON dr.region_id   = dst.region_id
GROUP BY dst.state_name, dr.region_name
ORDER BY revenue DESC;

-- Q25: Top 5 States per Region (ROW_NUMBER partition)
WITH state_perf AS (
    SELECT
        dr.region_name,
        dst.state_name,
        ROUND(SUM(f.sales), 2)  AS revenue,
        ROUND(SUM(f.profit), 2) AS profit,
        ROW_NUMBER() OVER (PARTITION BY dr.region_name ORDER BY SUM(f.sales) DESC) AS rn
    FROM fact_orders f
    JOIN dim_customer dc ON dc.customer_id = f.customer_id
    JOIN dim_city    dci ON dci.city_id    = dc.city_id
    JOIN dim_state   dst ON dst.state_id   = dci.state_id
    JOIN dim_region  dr  ON dr.region_id   = dst.region_id
    GROUP BY dr.region_name, dst.state_name
)
SELECT region_name, state_name, revenue, profit
FROM state_perf
WHERE rn <= 5
ORDER BY region_name, rn;

-- Q26: Bottom 5 Underperforming States
SELECT
    dst.state_name,
    dr.region_name,
    ROUND(SUM(f.sales), 2)  AS revenue,
    ROUND(SUM(f.profit), 2) AS profit,
    ROUND(SUM(f.profit)/SUM(f.sales)*100, 2) AS margin_pct
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_city    dci ON dci.city_id    = dc.city_id
JOIN dim_state   dst ON dst.state_id   = dci.state_id
JOIN dim_region  dr  ON dr.region_id   = dst.region_id
GROUP BY dst.state_name, dr.region_name
ORDER BY profit ASC
LIMIT 5;

-- Q27: City-Level Top 10 Revenue
SELECT
    dci.city_name,
    dst.state_name,
    dr.region_name,
    COUNT(DISTINCT f.order_id) AS orders,
    ROUND(SUM(f.sales), 2)    AS revenue,
    ROUND(SUM(f.profit), 2)   AS profit
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_city    dci ON dci.city_id    = dc.city_id
JOIN dim_state   dst ON dst.state_id   = dci.state_id
JOIN dim_region  dr  ON dr.region_id   = dst.region_id
GROUP BY dci.city_name, dst.state_name, dr.region_name
ORDER BY revenue DESC
LIMIT 10;

-- Q28: Regional Seasonal Pattern (Region x Month)
SELECT
    dr.region_name,
    MONTH(f.order_date) AS month_num,
    MONTHNAME(f.order_date) AS month_name,
    ROUND(SUM(f.sales), 2) AS revenue
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_city    dci ON dci.city_id    = dc.city_id
JOIN dim_state   dst ON dst.state_id   = dci.state_id
JOIN dim_region  dr  ON dr.region_id   = dst.region_id
GROUP BY dr.region_name, month_num, month_name
ORDER BY dr.region_name, month_num;

-- ============================================================================
-- SECTION E: INVENTORY & PRODUCT ANALYSIS (Queries 29-36)
-- ============================================================================

-- Q29: ABC Product Classification
WITH prod_rev AS (
    SELECT
        f.product_id,
        dp.product_name,
        dsc.sub_category_name,
        ROUND(SUM(f.sales), 2)  AS total_revenue,
        ROUND(SUM(f.profit), 2) AS total_profit,
        SUM(f.quantity)         AS total_units_sold
    FROM fact_orders f
    JOIN dim_product dp       ON dp.product_id       = f.product_id
    JOIN dim_sub_category dsc ON dsc.sub_category_id = dp.sub_category_id
    GROUP BY f.product_id, dp.product_name, dsc.sub_category_name
),
cumulative AS (
    SELECT *,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS cum_revenue,
        SUM(total_revenue) OVER ()                             AS grand_total
    FROM prod_rev
)
SELECT
    product_id,
    product_name,
    sub_category_name,
    total_revenue,
    total_profit,
    total_units_sold,
    ROUND(cum_revenue / grand_total * 100, 2) AS cumulative_revenue_pct,
    CASE
        WHEN cum_revenue / grand_total <= 0.70 THEN 'A - High Value'
        WHEN cum_revenue / grand_total <= 0.90 THEN 'B - Medium Value'
        ELSE                                        'C - Low Value'
    END AS abc_class
FROM cumulative
ORDER BY total_revenue DESC;

-- Q30: Pareto Analysis - 80/20 Rule Products
WITH prod_rev AS (
    SELECT
        f.product_id,
        dp.product_name,
        ROUND(SUM(f.sales), 2) AS revenue
    FROM fact_orders f
    JOIN dim_product dp ON dp.product_id = f.product_id
    GROUP BY f.product_id, dp.product_name
),
ranked AS (
    SELECT *,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS cum_revenue,
        SUM(revenue) OVER ()                       AS total_revenue,
        ROW_NUMBER() OVER (ORDER BY revenue DESC)  AS rank_num,
        COUNT(*) OVER ()                           AS total_products
    FROM prod_rev
)
SELECT
    product_id, product_name, revenue,
    ROUND(cum_revenue / total_revenue * 100, 2) AS cum_revenue_pct,
    ROUND(rank_num / total_products * 100, 2)   AS cum_product_pct,
    CASE
        WHEN cum_revenue / total_revenue <= 0.80
        THEN 'Top 80% Revenue (Vital Few)'
        ELSE 'Bottom 20% Revenue (Trivial Many)'
    END AS pareto_class
FROM ranked
ORDER BY revenue DESC;

-- Q31: Inventory Health - Overstocked vs Fast-Moving
SELECT
    dp.product_id,
    dp.product_name,
    dsc.sub_category_name,
    dp.inventory_days,
    dp.warehouse_stock,
    COALESCE(SUM(f.quantity), 0) AS units_sold_total,
    ROUND(COALESCE(SUM(f.quantity), 0) / NULLIF(dp.inventory_days, 0), 2) AS daily_velocity,
    CASE
        WHEN dp.inventory_days > 120 AND dp.warehouse_stock > 200 THEN 'Overstocked'
        WHEN dp.inventory_days < 30  AND dp.warehouse_stock < 50  THEN 'Low Stock Risk'
        WHEN dp.inventory_days BETWEEN 30 AND 90                  THEN 'Healthy Turnover'
        ELSE                                                            'Monitor'
    END AS inventory_status
FROM dim_product dp
LEFT JOIN fact_orders f    ON f.product_id       = dp.product_id
JOIN dim_sub_category dsc  ON dsc.sub_category_id = dp.sub_category_id
GROUP BY dp.product_id, dp.product_name, dsc.sub_category_name,
         dp.inventory_days, dp.warehouse_stock
ORDER BY dp.inventory_days DESC;

-- Q32: Inventory Turnover Ratio by Category
SELECT
    dc.category_name,
    ROUND(SUM(f.cost), 2)                             AS cogs,
    ROUND(AVG(dp.warehouse_stock * f.unit_price), 2)  AS avg_inventory_value,
    ROUND(SUM(f.cost) / NULLIF(AVG(dp.warehouse_stock * f.unit_price), 0), 2) AS inventory_turnover_ratio,
    ROUND(365 / NULLIF(
        SUM(f.cost) / NULLIF(AVG(dp.warehouse_stock * f.unit_price), 0), 0
    ), 0) AS days_inventory_outstanding
FROM fact_orders f
JOIN dim_product      dp  ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc ON dsc.sub_category_id = dp.sub_category_id
JOIN dim_category     dc  ON dc.category_id      = dsc.category_id
GROUP BY dc.category_name
ORDER BY inventory_turnover_ratio DESC;

-- Q33: Products to Discontinue
SELECT
    dp.product_id,
    dp.product_name,
    dsc.sub_category_name,
    COUNT(f.row_id)          AS total_orders,
    ROUND(SUM(f.sales), 2)  AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    dp.return_rate,
    dp.warehouse_stock,
    CONCAT('Discontinue: ',
        IF(SUM(f.profit) < 0,     'Loss-making ',  ''),
        IF(dp.return_rate > 0.08, 'High-returns ', ''),
        IF(COUNT(f.row_id) < 5,   'Low-demand',    '')
    ) AS recommendation
FROM dim_product dp
LEFT JOIN fact_orders f    ON f.product_id        = dp.product_id
JOIN dim_sub_category dsc  ON dsc.sub_category_id = dp.sub_category_id
GROUP BY dp.product_id, dp.product_name, dsc.sub_category_name,
         dp.return_rate, dp.warehouse_stock
HAVING total_profit < 0 OR dp.return_rate > 0.08 OR COUNT(f.row_id) < 3
ORDER BY total_profit ASC;

-- Q34: Reorder Recommendations
SELECT
    dp.product_id,
    dp.product_name,
    dp.warehouse_stock AS current_stock,
    ROUND(AVG(f.quantity), 1) AS avg_daily_units_sold,
    dp.delivery_days,
    ROUND(AVG(f.quantity) * dp.delivery_days, 0) AS reorder_point,
    CASE
        WHEN dp.warehouse_stock < AVG(f.quantity) * dp.delivery_days
        THEN 'REORDER NOW'
        WHEN dp.warehouse_stock < AVG(f.quantity) * dp.delivery_days * 1.5
        THEN 'Reorder Soon'
        ELSE 'Adequate Stock'
    END AS reorder_status
FROM dim_product dp
LEFT JOIN fact_orders f ON f.product_id = dp.product_id
GROUP BY dp.product_id, dp.product_name, dp.warehouse_stock, dp.delivery_days
ORDER BY reorder_status, current_stock ASC;

-- Q35: Supplier Performance Scorecard
SELECT
    dsp.supplier_name,
    dc_cat.category_name,
    COUNT(f.row_id)                   AS orders_fulfilled,
    ROUND(SUM(f.sales), 2)           AS revenue_driven,
    ROUND(SUM(f.profit), 2)          AS profit_driven,
    ROUND(AVG(dp.delivery_days), 1)  AS avg_delivery_days,
    ROUND(AVG(dp.return_rate)*100, 2) AS avg_return_rate_pct,
    ROUND(AVG(f.customer_rating), 2) AS avg_customer_rating,
    CASE
        WHEN AVG(dp.delivery_days) <= 5 AND AVG(dp.return_rate) < 0.03 THEN 'A - Top Performer'
        WHEN AVG(dp.delivery_days) <= 8 AND AVG(dp.return_rate) < 0.06 THEN 'B - Average'
        ELSE 'C - Underperformer'
    END AS supplier_grade
FROM dim_supplier dsp
JOIN dim_product dp         ON dp.supplier_id      = dsp.supplier_id
JOIN dim_sub_category dsc   ON dsc.sub_category_id = dp.sub_category_id
JOIN dim_category dc_cat    ON dc_cat.category_id  = dsc.category_id
LEFT JOIN fact_orders f     ON f.product_id        = dp.product_id
GROUP BY dsp.supplier_name, dc_cat.category_name
ORDER BY avg_customer_rating DESC;

-- Q36: Product Affinity - Frequently Co-Ordered Products
SELECT
    a.product_id  AS product_A,
    pa.product_name AS product_A_name,
    b.product_id  AS product_B,
    pb.product_name AS product_B_name,
    COUNT(*)      AS times_ordered_together
FROM fact_orders a
JOIN fact_orders b  ON a.order_id = b.order_id AND a.product_id < b.product_id
JOIN dim_product pa ON pa.product_id = a.product_id
JOIN dim_product pb ON pb.product_id = b.product_id
GROUP BY a.product_id, pa.product_name, b.product_id, pb.product_name
HAVING times_ordered_together >= 3
ORDER BY times_ordered_together DESC
LIMIT 20;

-- ============================================================================
-- SECTION F: ADVANCED WINDOW & CTE QUERIES (Queries 37-44)
-- ============================================================================

-- Q37: Revenue Contribution % by Category
SELECT
    dc.category_name,
    ROUND(SUM(f.sales), 2)                                       AS revenue,
    ROUND(SUM(f.sales) / SUM(SUM(f.sales)) OVER () * 100, 2)   AS revenue_share_pct,
    ROUND(SUM(f.profit) / SUM(SUM(f.profit)) OVER () * 100, 2) AS profit_share_pct
FROM fact_orders f
JOIN dim_product dp       ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc ON dsc.sub_category_id = dp.sub_category_id
JOIN dim_category dc      ON dc.category_id      = dsc.category_id
GROUP BY dc.category_name;

-- Q38: Lead/Lag Monthly Revenue Delta
WITH monthly_rev AS (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS ym,
           SUM(sales) AS rev
    FROM fact_orders
    GROUP BY ym
)
SELECT
    ym,
    ROUND(rev, 2)                                                    AS revenue,
    ROUND(LAG(rev)  OVER (ORDER BY ym), 2)                          AS prev_month,
    ROUND(LEAD(rev) OVER (ORDER BY ym), 2)                          AS next_month,
    ROUND(rev - LAG(rev) OVER (ORDER BY ym), 2)                     AS mom_delta,
    ROUND((rev - LAG(rev) OVER (ORDER BY ym))
          / LAG(rev) OVER (ORDER BY ym) * 100, 2)                   AS mom_pct
FROM monthly_rev
ORDER BY ym;

-- Q39: Seasonal Index by Month
WITH monthly_avg AS (
    SELECT
        MONTH(order_date) AS mo,
        MONTHNAME(order_date) AS month_name,
        AVG(SUM(sales)) OVER () AS overall_monthly_avg,
        SUM(sales) / COUNT(DISTINCT YEAR(order_date)) AS avg_annual_monthly_sales
    FROM fact_orders
    GROUP BY mo, month_name
)
SELECT
    mo, month_name,
    ROUND(avg_annual_monthly_sales, 2) AS avg_monthly_sales,
    ROUND(avg_annual_monthly_sales / overall_monthly_avg, 3) AS seasonal_index,
    CASE
        WHEN avg_annual_monthly_sales / overall_monthly_avg > 1.1 THEN 'Peak Season'
        WHEN avg_annual_monthly_sales / overall_monthly_avg < 0.9 THEN 'Off Season'
        ELSE 'Normal'
    END AS season_flag
FROM monthly_avg
ORDER BY mo;

-- Q40: Correlated Subquery - Customers Above Average Purchase Value
SELECT
    f.customer_id,
    dc.customer_name,
    ROUND(AVG(f.sales), 2) AS avg_purchase_value
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
GROUP BY f.customer_id, dc.customer_name
HAVING AVG(f.sales) > (SELECT AVG(sales) FROM fact_orders)
ORDER BY avg_purchase_value DESC;

-- Q41: UNION - Compare High-Profit vs High-Discount Orders
SELECT 'High Profit' AS group_type,
       order_id,
       ROUND(profit, 2)       AS profit,
       ROUND(discount*100, 2) AS disc_pct
FROM fact_orders
WHERE profit > (SELECT AVG(profit) * 2 FROM fact_orders)

UNION ALL

SELECT 'High Discount',
       order_id,
       ROUND(profit, 2),
       ROUND(discount*100, 2)
FROM fact_orders
WHERE discount > 0.40

ORDER BY group_type, profit DESC
LIMIT 50;
-- Q42: Customer Segment x Region Revenue Matrix (Pivot)
SELECT
    ds.segment_name,
    ROUND(SUM(CASE WHEN dr.region_name='West'    THEN f.sales ELSE 0 END), 2) AS West,
    ROUND(SUM(CASE WHEN dr.region_name='East'    THEN f.sales ELSE 0 END), 2) AS East,
    ROUND(SUM(CASE WHEN dr.region_name='Central' THEN f.sales ELSE 0 END), 2) AS Central,
    ROUND(SUM(CASE WHEN dr.region_name='South'   THEN f.sales ELSE 0 END), 2) AS South,
    ROUND(SUM(f.sales), 2) AS Total
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_segment  ds ON ds.segment_id  = dc.segment_id
JOIN dim_city    dci ON dci.city_id    = dc.city_id
JOIN dim_state   dst ON dst.state_id   = dci.state_id
JOIN dim_region  dr  ON dr.region_id   = dst.region_id
GROUP BY ds.segment_name;

-- Q43: DENSE_RANK Customers Within Each Segment
SELECT
    ds.segment_name,
    f.customer_id,
    dc.customer_name,
    ROUND(SUM(f.sales), 2) AS revenue,
    DENSE_RANK() OVER (PARTITION BY ds.segment_name ORDER BY SUM(f.sales) DESC) AS rank_in_segment
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
JOIN dim_segment  ds ON ds.segment_id  = dc.segment_id
GROUP BY ds.segment_name, f.customer_id, dc.customer_name
ORDER BY ds.segment_name, rank_in_segment;
-- Q44: NTILE Quartile Profit Distribution
SELECT
    quartile,
    COUNT(*)               AS transactions,
    ROUND(MIN(profit), 2) AS min_profit,
    ROUND(MAX(profit), 2) AS max_profit,
    ROUND(AVG(profit), 2) AS avg_profit
FROM (
    SELECT
        profit,
        NTILE(4) OVER (ORDER BY profit) AS quartile
    FROM fact_orders
) AS bucketed
GROUP BY quartile
ORDER BY quartile;

-- Q45: Call the category stored procedure
CALL sp_category_report('2022-01-01', '2022-12-31');

-- Q46: Call top customers procedure
CALL sp_top_customers(15);

-- Q47: Check anomaly log
SELECT * FROM profit_anomaly_log ORDER BY logged_at DESC LIMIT 20;

-- Q48: Cross-year product comparison
SELECT
    dp.product_name,
    dsc.sub_category_name,
    ROUND(SUM(CASE WHEN YEAR(f.order_date)=2020 THEN f.sales ELSE 0 END), 2) AS sales_2020,
    ROUND(SUM(CASE WHEN YEAR(f.order_date)=2021 THEN f.sales ELSE 0 END), 2) AS sales_2021,
    ROUND(SUM(CASE WHEN YEAR(f.order_date)=2022 THEN f.sales ELSE 0 END), 2) AS sales_2022,
    ROUND(SUM(CASE WHEN YEAR(f.order_date)=2023 THEN f.sales ELSE 0 END), 2) AS sales_2023,
    ROUND(SUM(f.sales), 2) AS total_sales
FROM fact_orders f
JOIN dim_product dp       ON dp.product_id       = f.product_id
JOIN dim_sub_category dsc ON dsc.sub_category_id = dp.sub_category_id
GROUP BY dp.product_name, dsc.sub_category_name
ORDER BY total_sales DESC
LIMIT 20;

-- Q49: High-Value Lost Customers (Churned)
SELECT
    f.customer_id,
    dc.customer_name,
    MAX(f.order_date)                    AS last_order_date,
    DATEDIFF(NOW(), MAX(f.order_date))   AS days_since_last_order,
    ROUND(SUM(f.sales), 2)              AS lifetime_revenue,
    COUNT(DISTINCT f.order_id)           AS total_orders
FROM fact_orders f
JOIN dim_customer dc ON dc.customer_id = f.customer_id
GROUP BY f.customer_id, dc.customer_name
HAVING days_since_last_order > 365
   AND lifetime_revenue > (SELECT AVG(sales)*5 FROM fact_orders)
ORDER BY lifetime_revenue DESC;

-- Q50: Executive Summary - Business Health Score
WITH metrics AS (
    SELECT
        ROUND(SUM(profit)/SUM(sales)*100, 2)                       AS margin_pct,
        ROUND(AVG(discount)*100, 2)                                 AS avg_disc,
        ROUND(COUNT(DISTINCT customer_id)/COUNT(DISTINCT order_id), 2) AS orders_per_cust
    FROM fact_orders
)
SELECT
    margin_pct,
    avg_disc,
    orders_per_cust,
    CASE
        WHEN margin_pct > 20 AND avg_disc < 15 THEN 'Excellent'
        WHEN margin_pct > 10 AND avg_disc < 25 THEN 'Good'
        WHEN margin_pct > 5                     THEN 'Needs Attention'
        ELSE 'Critical'
    END AS business_health_score
FROM metrics;