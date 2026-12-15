create database instacart_analysis;

USE instacart_analysis;

SHOW TABLES;

SHOW VARIABLES LIKE 'local_infile';

-- ============================================
-- TABLE 1: order_products__prior
-- ============================================

CREATE TABLE order_products__prior (
    order_id INT,
    product_id INT,
    add_to_cart_order INT,
    reordered TINYINT
);

describe order_products__prior;

SET GLOBAL local_infile = ON;

SHOW GLOBAL VARIABLES LIKE 'local_infile';

SELECT COUNT(*) AS current_rows
FROM instacart_analysis.order_products__prior;

USE instacart_analysis;

LOAD DATA LOCAL INFILE
'C:/Instacart/data/raw/order_products__prior.csv'
INTO TABLE order_products__prior
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, product_id, add_to_cart_order, reordered);

SHOW GLOBAL VARIABLES LIKE 'local_infile';

SELECT COUNT(*) AS current_rows
FROM instacart_analysis.order_products__prior;

USE instacart_analysis;

-- ============================================
-- TABLE 2: ORDERS
-- ============================================

CREATE TABLE IF NOT EXISTS orders (
    order_id INT,
    user_id INT,
    eval_set VARCHAR(10),
    order_number INT,
    order_dow TINYINT,
    order_hour_of_day TINYINT,
    days_since_prior_order FLOAT NULL
);

LOAD DATA LOCAL INFILE
'C:/Instacart/data/raw/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    user_id,
    eval_set,
    order_number,
    order_dow,
    order_hour_of_day,
    @days_since
)
SET days_since_prior_order =
    NULLIF(TRIM(TRAILING '\r' FROM @days_since), '');
    
-- ============================================
-- TABLE 3: ORDER PRODUCTS TRAIN
-- ============================================

CREATE TABLE IF NOT EXISTS order_products__train (
    order_id INT,
    product_id INT,
    add_to_cart_order INT,
    reordered TINYINT
);

LOAD DATA LOCAL INFILE
'C:/Instacart/data/raw/order_products__train.csv'
INTO TABLE order_products__train
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    product_id,
    add_to_cart_order,
    @reordered
)
SET reordered =
    CAST(TRIM(TRAILING '\r' FROM @reordered) AS UNSIGNED);
    

-- ============================================
-- TABLE 4: PRODUCTS CLEAN
-- ============================================

CREATE TABLE IF NOT EXISTS products_clean (
    product_id INT,
    product_name VARCHAR(512),
    aisle_id INT,
    department_id INT,
    classification_missing TINYINT,
    product_name_clean VARCHAR(512),
    product_name_encoding_issue TINYINT
) CHARACTER SET utf8mb4;

LOAD DATA LOCAL INFILE
'C:/Instacart/data/processed/products_clean.csv'
INTO TABLE products_clean
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    product_id,
    @product_name,
    aisle_id,
    department_id,
    @classification_missing,
    @product_name_clean,
    @encoding_issue
)
SET
    product_name = NULLIF(@product_name, ''),
    product_name_clean = NULLIF(@product_name_clean, ''),
    classification_missing =
        CASE
            WHEN LOWER(TRIM(@classification_missing))
                 IN ('true', '1') THEN 1
            ELSE 0
        END,
    product_name_encoding_issue =
        CASE
            WHEN LOWER(TRIM(TRAILING '\r' FROM @encoding_issue))
                 IN ('true', '1') THEN 1
            ELSE 0
        END;
        
-- Validate all six tables

SELECT 'aisles' AS table_name, COUNT(*) AS total_rows
FROM aisles

UNION ALL

SELECT 'departments', COUNT(*)
FROM departments

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_products__prior', COUNT(*)
FROM order_products__prior

UNION ALL

SELECT 'order_products__train', COUNT(*)
FROM order_products__train

UNION ALL

SELECT 'products_clean', COUNT(*)
FROM products_clean;

