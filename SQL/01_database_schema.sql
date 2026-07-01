-- ============================================================================
-- RETAIL BUSINESS ANALYTICS - DATABASE SCHEMA (DDL)
-- Database: MySQL 8.0+
-- Author: [Your Name] | Internship Project
-- Description: Normalized relational schema for Superstore Retail Analytics
-- ============================================================================

-- Drop and recreate database
DROP DATABASE IF EXISTS retail_analytics;
CREATE DATABASE retail_analytics
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE retail_analytics;

-- ============================================================================
-- TABLE 1: dim_region
-- Dimension table for geographic regions
-- ============================================================================
CREATE TABLE dim_region (
    region_id   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    region_name VARCHAR(20) NOT NULL UNIQUE
);

-- ============================================================================
-- TABLE 2: dim_state
-- Dimension table for US states with region FK
-- ============================================================================
CREATE TABLE dim_state (
    state_id    SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    state_name  VARCHAR(50) NOT NULL UNIQUE,
    region_id   TINYINT UNSIGNED NOT NULL,
    CONSTRAINT fk_state_region FOREIGN KEY (region_id)
        REFERENCES dim_region(region_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ============================================================================
-- TABLE 3: dim_city
-- Dimension table for cities
-- ============================================================================
CREATE TABLE dim_city (
    city_id     MEDIUMINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    city_name   VARCHAR(100) NOT NULL,
    state_id    SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT fk_city_state FOREIGN KEY (state_id)
        REFERENCES dim_state(state_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE KEY uk_city_state (city_name, state_id)
);

-- ============================================================================
-- TABLE 4: dim_segment
-- Customer segment dimension
-- ============================================================================
CREATE TABLE dim_segment (
    segment_id   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    segment_name VARCHAR(20) NOT NULL UNIQUE
);

-- ============================================================================
-- TABLE 5: dim_customer
-- Customer master table
-- ============================================================================
CREATE TABLE dim_customer (
    customer_id     VARCHAR(10) PRIMARY KEY,
    customer_name   VARCHAR(100) NOT NULL,
    segment_id      TINYINT UNSIGNED NOT NULL,
    city_id         MEDIUMINT UNSIGNED NOT NULL,
    CONSTRAINT fk_cust_segment FOREIGN KEY (segment_id)
        REFERENCES dim_segment(segment_id),
    CONSTRAINT fk_cust_city FOREIGN KEY (city_id)
        REFERENCES dim_city(city_id)
);

-- ============================================================================
-- TABLE 6: dim_category
-- Product category dimension
-- ============================================================================
CREATE TABLE dim_category (
    category_id   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

-- ============================================================================
-- TABLE 7: dim_sub_category
-- Sub-category dimension with FK to category
-- ============================================================================
CREATE TABLE dim_sub_category (
    sub_category_id   SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sub_category_name VARCHAR(50) NOT NULL,
    category_id       TINYINT UNSIGNED NOT NULL,
    CONSTRAINT fk_subcat_cat FOREIGN KEY (category_id)
        REFERENCES dim_category(category_id),
    UNIQUE KEY uk_subcat (sub_category_name, category_id)
);

-- ============================================================================
-- TABLE 8: dim_supplier
-- Supplier master table
-- ============================================================================
CREATE TABLE dim_supplier (
    supplier_id   SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL UNIQUE,
    category_id   TINYINT UNSIGNED,
    CONSTRAINT fk_supplier_cat FOREIGN KEY (category_id)
        REFERENCES dim_category(category_id)
);

-- ============================================================================
-- TABLE 9: dim_product
-- Product master table
-- ============================================================================
CREATE TABLE dim_product (
    product_id       VARCHAR(10) PRIMARY KEY,
    product_name     VARCHAR(200) NOT NULL,
    sub_category_id  SMALLINT UNSIGNED NOT NULL,
    supplier_id      SMALLINT UNSIGNED,
    unit_price       DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    inventory_days   SMALLINT UNSIGNED DEFAULT 60,
    warehouse_stock  MEDIUMINT UNSIGNED DEFAULT 0,
    delivery_days    TINYINT UNSIGNED DEFAULT 7,
    return_rate      DECIMAL(5,3) DEFAULT 0.000 CHECK (return_rate BETWEEN 0 AND 1),
    CONSTRAINT fk_prod_subcat FOREIGN KEY (sub_category_id)
        REFERENCES dim_sub_category(sub_category_id),
    CONSTRAINT fk_prod_supplier FOREIGN KEY (supplier_id)
        REFERENCES dim_supplier(supplier_id)
);

-- ============================================================================
-- TABLE 10: dim_ship_mode
-- Shipping mode lookup table
-- ============================================================================
CREATE TABLE dim_ship_mode (
    ship_mode_id   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ship_mode_name VARCHAR(30) NOT NULL UNIQUE
);

-- ============================================================================
-- TABLE 11: fact_orders
-- Central fact table — one row per order-product combination
-- ============================================================================
CREATE TABLE fact_orders (
    row_id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id         VARCHAR(25)    NOT NULL,
    order_date       DATE           NOT NULL,
    ship_date        DATE           NOT NULL,
    ship_mode_id     TINYINT UNSIGNED NOT NULL,
    customer_id      VARCHAR(10)    NOT NULL,
    product_id       VARCHAR(10)    NOT NULL,
    quantity         SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    unit_price       DECIMAL(10,2)  NOT NULL,
    sales            DECIMAL(12,2)  NOT NULL,
    discount         DECIMAL(4,2)   NOT NULL DEFAULT 0.00 CHECK (discount BETWEEN 0 AND 1),
    cost             DECIMAL(12,2)  NOT NULL,
    profit           DECIMAL(12,2)  NOT NULL,
    shipping_cost    DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    profit_margin    DECIMAL(8,4)   NOT NULL,
    customer_rating  DECIMAL(3,1)   CHECK (customer_rating BETWEEN 1.0 AND 5.0),
    CONSTRAINT fk_fact_shipmode FOREIGN KEY (ship_mode_id)
        REFERENCES dim_ship_mode(ship_mode_id),
    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id)
        REFERENCES dim_customer(customer_id),
    CONSTRAINT fk_fact_product FOREIGN KEY (product_id)
        REFERENCES dim_product(product_id),
    CONSTRAINT chk_ship_after_order CHECK (ship_date >= order_date)
);

-- ============================================================================
-- INDEXES for query performance
-- ============================================================================
CREATE INDEX idx_fact_order_date    ON fact_orders(order_date);
CREATE INDEX idx_fact_ship_date     ON fact_orders(ship_date);
CREATE INDEX idx_fact_customer      ON fact_orders(customer_id);
CREATE INDEX idx_fact_product       ON fact_orders(product_id);
CREATE INDEX idx_fact_order_id      ON fact_orders(order_id);
CREATE INDEX idx_fact_profit        ON fact_orders(profit);
CREATE INDEX idx_fact_sales         ON fact_orders(sales);
CREATE INDEX idx_product_subcat     ON dim_product(sub_category_id);
CREATE INDEX idx_customer_segment   ON dim_customer(segment_id);
CREATE INDEX idx_state_region       ON dim_state(region_id);

-- ============================================================================
-- NORMALIZATION NOTES
-- ============================================================================
/*
  1NF  - All attributes are atomic; no repeating groups.
  2NF  - No partial dependencies; every non-key attribute depends on the full PK.
         (Sub-category name depends only on sub_category_id, not on category_id.)
  3NF  - No transitive dependencies; region is stored in dim_state, not in fact_orders.
  BCNF - All determinants are candidate keys.

  Fact table (fact_orders) uses surrogate/natural keys and stores only measures
  + FK references — following the Star Schema pattern for analytics workloads.
*/

-- ============================================================================
-- DATA IMPORT (run after creating tables)
-- Assumes CSV has been uploaded and MySQL LOAD DATA LOCAL INFILE is enabled.
-- For cloud / workbench, use Table Import Wizard instead.
-- ============================================================================

-- Step 1: Create staging table (raw import, all VARCHAR)
DROP TABLE IF EXISTS stg_retail_raw;
CREATE TABLE stg_retail_raw (
    Row_ID          VARCHAR(20),
    Order_ID        VARCHAR(30),
    Order_Date      VARCHAR(20),
    Ship_Date       VARCHAR(20),
    Ship_Mode       VARCHAR(30),
    Customer_ID     VARCHAR(20),
    Customer_Name   VARCHAR(100),
    Segment         VARCHAR(30),
    City            VARCHAR(100),
    State           VARCHAR(50),
    Region          VARCHAR(20),
    Product_ID      VARCHAR(20),
    Category        VARCHAR(50),
    Sub_Category    VARCHAR(50),
    Product_Name    VARCHAR(200),
    Quantity        VARCHAR(10),
    Unit_Price      VARCHAR(20),
    Sales           VARCHAR(20),
    Discount        VARCHAR(10),
    Cost            VARCHAR(20),
    Profit          VARCHAR(20),
    Shipping_Cost   VARCHAR(20),
    Profit_Margin   VARCHAR(20),
    Inventory_Days  VARCHAR(10),
    Warehouse_Stock VARCHAR(10),
    Supplier        VARCHAR(100),
    Delivery_Days   VARCHAR(10),
    Return_Rate     VARCHAR(10),
    Customer_Rating VARCHAR(10)
);

-- Step 2: Load CSV
-- Step 2: Load CSV
/*LOAD DATA LOCAL INFILE '/home/Retail-Business-Analytics/Dataset/superstore_retail_data.csv'
INTO TABLE stg_retail_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS imported_rows FROM stg_retail_raw;*/
