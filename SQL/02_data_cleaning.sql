-- ============================================================================
-- RETAIL BUSINESS ANALYTICS - DATA CLEANING & ETL
-- File: 02_data_cleaning.sql
-- Purpose: Validate, clean, and transform staging data into normalized tables
-- ============================================================================

USE retail_analytics;

-- ============================================================================
-- STEP 1: DATA VALIDATION ON STAGING TABLE
-- ============================================================================

-- 1.1 Total row count
SELECT COUNT(*) AS total_rows FROM stg_retail_raw;

-- 1.2 Check for NULL or empty critical fields
SELECT
    SUM(CASE WHEN Order_ID IS NULL OR Order_ID = '' THEN 1 ELSE 0 END)      AS null_order_id,
    SUM(CASE WHEN Customer_ID IS NULL OR Customer_ID = '' THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN Product_ID IS NULL OR Product_ID = '' THEN 1 ELSE 0 END)   AS null_product_id,
    SUM(CASE WHEN Sales IS NULL OR Sales = '' THEN 1 ELSE 0 END)             AS null_sales,
    SUM(CASE WHEN Profit IS NULL OR Profit = '' THEN 1 ELSE 0 END)           AS null_profit,
    SUM(CASE WHEN Order_Date IS NULL OR Order_Date = '' THEN 1 ELSE 0 END)   AS null_order_date
FROM stg_retail_raw;

-- 1.3 Detect duplicate Row_IDs
SELECT Row_ID, COUNT(*) AS cnt
FROM stg_retail_raw
GROUP BY Row_ID
HAVING cnt > 1;

-- 1.4 Detect duplicate Order_ID + Product_ID combinations (true duplicates)
SELECT Order_ID, Product_ID, COUNT(*) AS cnt
FROM stg_retail_raw
GROUP BY Order_ID, Product_ID
HAVING cnt > 1
ORDER BY cnt DESC
LIMIT 20;

-- 1.5 Data type sanity checks
SELECT
    SUM(CASE WHEN Sales NOT REGEXP '^-?[0-9]+\\.?[0-9]*$' THEN 1 ELSE 0 END)   AS bad_sales,
    SUM(CASE WHEN Profit NOT REGEXP '^-?[0-9]+\\.?[0-9]*$' THEN 1 ELSE 0 END)  AS bad_profit,
    SUM(CASE WHEN Quantity NOT REGEXP '^[0-9]+$' THEN 1 ELSE 0 END)             AS bad_quantity,
    SUM(CASE WHEN Discount NOT REGEXP '^[0-9]+\\.?[0-9]*$' THEN 1 ELSE 0 END)  AS bad_discount
FROM stg_retail_raw;

-- 1.6 Validate date formats (YYYY-MM-DD)
SELECT COUNT(*) AS invalid_dates
FROM stg_retail_raw
WHERE Order_Date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
   OR Ship_Date  NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';

-- 1.7 Ship date before order date (logical error)
SELECT COUNT(*) AS ship_before_order
FROM stg_retail_raw
WHERE STR_TO_DATE(Ship_Date,'%Y-%m-%d') < STR_TO_DATE(Order_Date,'%Y-%m-%d');

-- 1.8 Discount out of range
SELECT COUNT(*) AS bad_discount_range
FROM stg_retail_raw
WHERE CAST(Discount AS DECIMAL(4,2)) < 0 OR CAST(Discount AS DECIMAL(4,2)) > 1;

-- 1.9 Negative quantity
SELECT COUNT(*) AS negative_qty
FROM stg_retail_raw
WHERE CAST(Quantity AS SIGNED) <= 0;

-- ============================================================================
-- STEP 2: CLEAN STAGING DATA IN-PLACE
-- ============================================================================

-- 2.1 Remove true duplicates (keep lowest Row_ID)
DELETE t1 FROM stg_retail_raw t1
INNER JOIN stg_retail_raw t2
  ON t1.Order_ID = t2.Order_ID
 AND t1.Product_ID = t2.Product_ID
 AND t1.Customer_ID = t2.Customer_ID
 AND CAST(t1.Row_ID AS UNSIGNED) > CAST(t2.Row_ID AS UNSIGNED);

-- 2.2 Trim whitespace from all text columns
UPDATE stg_retail_raw SET
    Order_ID      = TRIM(Order_ID),
    Customer_ID   = TRIM(Customer_ID),
    Customer_Name = TRIM(Customer_Name),
    Segment       = TRIM(Segment),
    City          = TRIM(City),
    State         = TRIM(State),
    Region        = TRIM(Region),
    Product_ID    = TRIM(Product_ID),
    Category      = TRIM(Category),
    Sub_Category  = TRIM(Sub_Category),
    Product_Name  = TRIM(Product_Name),
    Supplier      = TRIM(Supplier),
    Ship_Mode     = TRIM(Ship_Mode);

-- 2.3 Standardize Region casing
UPDATE stg_retail_raw
SET Region = CASE
    WHEN UPPER(Region) = 'WEST'    THEN 'West'
    WHEN UPPER(Region) = 'EAST'    THEN 'East'
    WHEN UPPER(Region) = 'CENTRAL' THEN 'Central'
    WHEN UPPER(Region) = 'SOUTH'   THEN 'South'
    ELSE Region
END;

-- 2.4 Fix Ship_Mode to standard values
UPDATE stg_retail_raw
SET Ship_Mode = CASE
    WHEN Ship_Mode LIKE '%Same%'     THEN 'Same Day'
    WHEN Ship_Mode LIKE '%First%'    THEN 'First Class'
    WHEN Ship_Mode LIKE '%Second%'   THEN 'Second Class'
    WHEN Ship_Mode LIKE '%Standard%' THEN 'Standard Class'
    ELSE Ship_Mode
END;

-- 2.5 Handle missing Customer_Rating — set to category median proxy (4.0)
UPDATE stg_retail_raw
SET Customer_Rating = '4.0'
WHERE Customer_Rating IS NULL OR Customer_Rating = '';

-- 2.6 Cap Return_Rate between 0 and 1
UPDATE stg_retail_raw
SET Return_Rate = '0.000'
WHERE CAST(Return_Rate AS DECIMAL(5,3)) < 0 OR Return_Rate = '';

-- 2.7 Remove rows with negative or zero Sales (data corruption)
DELETE FROM stg_retail_raw
WHERE CAST(Sales AS DECIMAL(12,2)) <= 0;

-- ============================================================================
-- STEP 3: POPULATE DIMENSION TABLES
-- ============================================================================

-- 3.1 dim_region
INSERT IGNORE INTO dim_region (region_name)
SELECT DISTINCT TRIM(Region) FROM stg_retail_raw WHERE Region IS NOT NULL AND Region <> '';

-- 3.2 dim_state
INSERT IGNORE INTO dim_state (state_name, region_id)
SELECT DISTINCT s.State, r.region_id
FROM stg_retail_raw s
JOIN dim_region r ON r.region_name = s.Region
WHERE s.State IS NOT NULL AND s.State <> '';

-- 3.3 dim_city
INSERT IGNORE INTO dim_city (city_name, state_id)
SELECT DISTINCT s.City, st.state_id
FROM stg_retail_raw s
JOIN dim_state st ON st.state_name = s.State
WHERE s.City IS NOT NULL AND s.City <> '';

-- 3.4 dim_segment
INSERT IGNORE INTO dim_segment (segment_name)
SELECT DISTINCT Segment FROM stg_retail_raw WHERE Segment IS NOT NULL AND Segment <> '';

-- 3.5 dim_ship_mode
INSERT IGNORE INTO dim_ship_mode (ship_mode_name)
SELECT DISTINCT Ship_Mode FROM stg_retail_raw WHERE Ship_Mode IS NOT NULL AND Ship_Mode <> '';

-- 3.6 dim_category
INSERT IGNORE INTO dim_category (category_name)
SELECT DISTINCT Category FROM stg_retail_raw WHERE Category IS NOT NULL AND Category <> '';

-- 3.7 dim_sub_category
INSERT IGNORE INTO dim_sub_category (sub_category_name, category_id)
SELECT DISTINCT s.Sub_Category, c.category_id
FROM stg_retail_raw s
JOIN dim_category c ON c.category_name = s.Category
WHERE s.Sub_Category IS NOT NULL AND s.Sub_Category <> '';

-- 3.8 dim_supplier
INSERT IGNORE INTO dim_supplier (supplier_name, category_id)
SELECT DISTINCT s.Supplier, c.category_id
FROM stg_retail_raw s
JOIN dim_category c ON c.category_name = s.Category
WHERE s.Supplier IS NOT NULL AND s.Supplier <> '';

-- 3.9 dim_product (use AVG unit_price and latest inventory info per product)
INSERT IGNORE INTO dim_product
    (product_id, product_name, sub_category_id, supplier_id, unit_price,
     inventory_days, warehouse_stock, delivery_days, return_rate)
SELECT
    s.Product_ID,
    s.Product_Name,
    sc.sub_category_id,
    sp.supplier_id,
    ROUND(AVG(CAST(s.Unit_Price AS DECIMAL(10,2))), 2),
    ROUND(AVG(CAST(s.Inventory_Days AS UNSIGNED)), 0),
    MAX(CAST(s.Warehouse_Stock AS UNSIGNED)),
    ROUND(AVG(CAST(s.Delivery_Days AS UNSIGNED)), 0),
    ROUND(AVG(CAST(s.Return_Rate AS DECIMAL(5,3))), 3)
FROM stg_retail_raw s
JOIN dim_sub_category sc ON sc.sub_category_name = s.Sub_Category
LEFT JOIN dim_supplier sp ON sp.supplier_name = s.Supplier
GROUP BY s.Product_ID, s.Product_Name, sc.sub_category_id, sp.supplier_id;

-- 3.10 dim_customer
INSERT IGNORE INTO dim_customer (customer_id, customer_name, segment_id, city_id)
SELECT DISTINCT
    s.Customer_ID,
    s.Customer_Name,
    seg.segment_id,
    c.city_id
FROM stg_retail_raw s
JOIN dim_segment seg ON seg.segment_name = s.Segment
JOIN dim_city c      ON c.city_name = s.City
JOIN dim_state st    ON st.state_name = s.State AND st.state_id = c.state_id;

-- ============================================================================
-- STEP 4: POPULATE FACT TABLE
-- ============================================================================

INSERT INTO fact_orders
    (order_id, order_date, ship_date, ship_mode_id, customer_id, product_id,
     quantity, unit_price, sales, discount, cost, profit, shipping_cost,
     profit_margin, customer_rating)
SELECT
    s.Order_ID,
    STR_TO_DATE(s.Order_Date,'%Y-%m-%d'),
    STR_TO_DATE(s.Ship_Date,'%Y-%m-%d'),
    sm.ship_mode_id,
    s.Customer_ID,
    s.Product_ID,
    CAST(s.Quantity AS UNSIGNED),
    CAST(s.Unit_Price AS DECIMAL(10,2)),
    CAST(s.Sales AS DECIMAL(12,2)),
    CAST(s.Discount AS DECIMAL(4,2)),
    CAST(s.Cost AS DECIMAL(12,2)),
    CAST(s.Profit AS DECIMAL(12,2)),
    CAST(s.Shipping_Cost AS DECIMAL(10,2)),
    CAST(s.Profit_Margin AS DECIMAL(8,4)),
    CAST(s.Customer_Rating AS DECIMAL(3,1))
FROM stg_retail_raw s
JOIN dim_ship_mode sm ON sm.ship_mode_name = s.Ship_Mode;

-- ============================================================================
-- STEP 5: FINAL VALIDATION
-- ============================================================================

SELECT 'fact_orders'     AS tbl, COUNT(*) AS rows FROM fact_orders   UNION ALL
SELECT 'dim_customer',             COUNT(*)        FROM dim_customer  UNION ALL
SELECT 'dim_product',              COUNT(*)        FROM dim_product   UNION ALL
SELECT 'dim_region',               COUNT(*)        FROM dim_region    UNION ALL
SELECT 'dim_state',                COUNT(*)        FROM dim_state     UNION ALL
SELECT 'dim_city',                 COUNT(*)        FROM dim_city      UNION ALL
SELECT 'dim_category',             COUNT(*)        FROM dim_category  UNION ALL
SELECT 'dim_sub_category',         COUNT(*)        FROM dim_sub_category;

-- KPI sanity check
SELECT
    COUNT(*)                              AS total_transactions,
    COUNT(DISTINCT order_id)              AS total_orders,
    COUNT(DISTINCT customer_id)           AS total_customers,
    ROUND(SUM(sales),2)                   AS total_sales,
    ROUND(SUM(profit),2)                  AS total_profit,
    ROUND(AVG(profit_margin),2)           AS avg_profit_margin_pct,
    ROUND(AVG(discount)*100,2)            AS avg_discount_pct,
    MIN(order_date)                       AS first_order,
    MAX(order_date)                       AS last_order
FROM fact_orders;
