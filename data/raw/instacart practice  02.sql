use instacart_analysis;

-- Business scenario
-- The Instacart merchandising team wants to understand how products are distributed across departments.

-- They want to identify the top 5 departments contributing the most products to the overall catalog.

with department_product as (
           select d.department, 
           count(pc.product_id) as total_products 
           from departments as d
           join products_clean as pc
           on d.department_id = pc.department_id
           group by d.department
)

select department,
       total_products,
      round( total_products / sum(total_products) over() * 100,2) as catlog_diff
from department_product
order by total_products desc
limit 5;

-- Business scenario: The Instacart customer analytics team wants to understand how customers are distributed across different levels of purchasing activity.
-- Use the orders table to segment customers based on how many prior orders they have placed.
-- Customer segments
-- Segment	Number of prior orders
-- Light	1–5
-- Regular	6–15
-- Power	16 or more

WITH customer_details AS (
    SELECT
        user_id,
        COUNT(order_id) AS total_orders
    FROM orders
    WHERE eval_set = 'prior'
    GROUP BY user_id
),

customer_purchase_distribution AS (
    SELECT
        user_id,
        total_orders,
        CASE
            WHEN total_orders BETWEEN 1 AND 5 THEN 'Light'
            WHEN total_orders BETWEEN 6 AND 15 THEN 'Regular'
            WHEN total_orders >= 16 THEN 'Power'
        END AS customer_segment
    FROM customer_details
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer
FROM customer_purchase_distribution
GROUP BY customer_segment
ORDER BY FIELD(
    customer_segment,
    'Light',
    'Regular',
    'Power'
);
















