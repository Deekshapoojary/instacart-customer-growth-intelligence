USE instacart_analysis;

select user_id, count(*) as total_orders
from orders
where eval_set = "prior"
group by user_id 
order by total_orders desc,user_id
limit 10;

with customer_orders as (
	select user_id, count(*) as total_orders,
    case 
          when count(*) between 3 and 9 then "Low-frequency"
          when count(*) between 10 and 19 then "Medium-frequency"
          else "High-frequency"
          end as customer_order_segment
	from orders
	where eval_set = "prior"
	group by user_id 
)

select min(total_orders) as min_orders,
       max(total_orders) as max_orders,
       avg(total_orders) as avg_orders
from customer_orders;




-- Advanced Business Analysis — Question 1 of 5.


-- 1. How does product reorder behavior differ between low-, medium-, and high-frequency Instacart customers?

-- explain
-- with customer_orders as (
-- 	select user_id, count(*) as total_orders
-- 	from orders
-- 	where eval_set = "prior"
-- 	group by user_id 
-- ),

-- customer_segment as (
-- select  user_id ,case 
-- 		  when total_orders between 3 and 9 then "Low-frequency"
-- 		  when total_orders between 10 and 19 then "Medium-frequency"
-- 		  else "High-frequency"
-- 		  end as customer_order_segment,total_orders
-- from customer_orders
-- ),

-- customer_order_product as (
-- 		select  o.user_id,
-- 			   o.order_id,
-- 			   opp.product_id,
-- 			   opp.reordered,
--                cs.customer_order_segment , cs.total_orders
-- 		from order_products__prior as opp
-- 		join orders as o
-- 		on opp.order_id = o.order_id
--         join customer_segment as cs
--         on o.user_id = cs.user_id
-- 		where o.eval_set = "prior"
-- )

-- SELECT  customer_order_segment, 
-- 	     count(distinct user_id) as customer_id,
--          count(*) as total_product_purchased,
--          sum(reordered),
--          sum(reordered)*100/count(*) as reorder_rate
-- FROM customer_order_product
-- GROUP BY  customer_order_segment;


USE instacart_analysis;

WITH customer_orders AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders
    FROM orders
    WHERE eval_set = 'prior'
    GROUP BY user_id
),

customer_segment AS (
    SELECT
        user_id,
        CASE
            WHEN total_orders BETWEEN 3 AND 9 THEN 'Low-frequency'
            WHEN total_orders BETWEEN 10 AND 19 THEN 'Medium-frequency'
            ELSE 'High-frequency'
        END AS customer_order_segment
    FROM customer_orders
),

order_product_summary AS (
    SELECT
        order_id,
        total_products,
        reordered_products
    FROM prior_order_summary
),

segment_purchase_summary AS (
    SELECT
        cs.customer_order_segment,
        SUM(ops.total_products) AS total_products_purchased,
        SUM(ops.reordered_products) AS reordered_products
    FROM orders AS o
    JOIN customer_segment AS cs
        ON o.user_id = cs.user_id
    JOIN order_product_summary AS ops
        ON o.order_id = ops.order_id
    WHERE o.eval_set = 'prior'
    GROUP BY cs.customer_order_segment
),

segment_customer_counts AS (
    SELECT
        customer_order_segment,
        COUNT(*) AS total_customers
    FROM customer_segment
    GROUP BY customer_order_segment
)

SELECT
    sc.customer_order_segment,
    sc.total_customers,
    sp.total_products_purchased,
    sp.reordered_products,
    ROUND(
        sp.reordered_products * 100.0
        / NULLIF(sp.total_products_purchased, 0),
        2
    ) AS reorder_rate
FROM segment_customer_counts AS sc
JOIN segment_purchase_summary AS sp
    ON sc.customer_order_segment = sp.customer_order_segment
ORDER BY FIELD(
    sc.customer_order_segment,
    'Low-frequency',
    'Medium-frequency',
    'High-frequency'
);

SHOW TABLES FROM instacart_analysis
LIKE 'prior_order_summary';

CREATE TABLE prior_order_summary AS
SELECT
    order_id,
    COUNT(*) AS total_products,
    SUM(reordered) AS reordered_products
FROM order_products__prior
GROUP BY order_id;

CREATE INDEX idx_orders_order_id
ON orders(order_id);

CREATE INDEX idx_prior_order_id
ON order_products__prior(order_id);

ANALYZE TABLE orders, order_products__prior;



-- Question 2 of 5 — Basket Size vs. Reorder Behavior
-- Business question:
-- Does the size of a customer's shopping basket relate to the proportion of previously purchased products?




USE instacart_analysis;

WITH basket_details AS (
    SELECT
        order_id,
        total_products,
        reordered_products,

        CASE
            WHEN total_products BETWEEN 1 AND 5 THEN 'Small'
            WHEN total_products BETWEEN 6 AND 15 THEN 'Medium'
            WHEN total_products >= 16 THEN 'Large'
        END AS basket_category

    FROM prior_order_summary
)

SELECT
    basket_category,
    COUNT(*) AS total_orders,
    SUM(total_products) AS total_products,
    SUM(reordered_products) AS reordered_products,

    ROUND(
        SUM(reordered_products) * 100.0
        / NULLIF(SUM(total_products), 0),
        2
    ) AS reorder_rate

FROM basket_details
GROUP BY basket_category

ORDER BY FIELD(
    basket_category,
    'Small',
    'Medium',
    'Large'
);


-- Question 3 of 5 — Customer Reordering Intervals
-- Business question: How does the time between purchases differ as customers progress through their ordering history?

select * from orders
limit 20;


with customer_purchase_time_category as (
             select order_id ,
                    order_number,
                    days_since_prior_order,
                     case when order_number between 2 and 5 then "early"
                         when order_number between 6 and 15 then "developing"
                         when order_number >= 16 then "established"
                         end as order_stage
				from orders
                where eval_set = "prior" and days_since_prior_order is not null 
)



select order_stage,
      count(*) as total_orders,
	  round(avg(days_since_prior_order),2) as avg_days_between_order,
	  round (sum(case 
                         when days_since_prior_order <= 7 then 1 
                         else 0 
                  end )  / count(*) * 100 , 2)as orders_within_7_days_pct
from  customer_purchase_time_category 
group by order_stage
ORDER BY FIELD(
    order_stage,
    'early',
    'developing',
    'established'
);

-- Business interpretation
-- Key finding: Later orders in customers' recorded purchasing histories are associated with shorter intervals between purchases.

-- The average interval falls from 14.90 days in the Early stage to 7.08 days in the Established stage, while the share placed within seven days rises by 35.54 percentage points.

-- Business recommendation: Instacart could test replenishment reminders and Buy Again recommendations tailored to customers' order histories.

-- Limitation: This does not prove that every customer becomes more frequent over time. Customers reaching later order stages are a selected group, and intervals are capped at 30 days.





-- Question 4 of 5 — Peak Ordering Hours by Day
-- Business scenario: Instacart's operations team wants to identify the busiest ordering hours for each day of the week to inform staffing and operational planning.



with busiest_hour_rank as (
         select order_dow,
				order_hour_of_day,
         count(*) as total_orders,
         dense_rank() over(  
                             partition by order_dow
							 order by count(*) desc
						   ) as hour_rank
		from orders  
        where eval_set = "prior"
		group by order_dow , order_hour_of_day 
)
select order_dow,
       order_hour_of_day,
       total_orders,
       hour_rank
from busiest_hour_rank 
where hour_rank <= 2
order by order_dow, hour_rank;



-- Question 5 of 5 — Customer Reordering Patterns by Time of Day
-- Advanced
-- Business scenario: Instacart wants to understand whether customers returning within seven days tend to place orders during particular periods of the day.
-- Business question: How does the percentage of orders placed within seven days of the previous order differ across Night, Morning, Afternoon, and Evening?

select * from orders
limit 10;



with time_of_day_category as (
        select case 
                    when order_hour_of_day between 0 and 5 then "Night"
			        when order_hour_of_day between 6 and 11 then "Morning"
                    when order_hour_of_day between 12 and 17 then "Afternoon"
                    when order_hour_of_day between 18 and 23 then "Evening"
                    end as time_period,
		      count(order_id) as total_orders,
            round(avg(days_since_prior_order),2) as avg_days_between_orders,
           round(sum(   
                 case 
                      when days_since_prior_order <= 7  then 1
					  else 0 
                      end ) /  count(*) * 100 ,2)  as within_7_day_pct
		from orders
	    where eval_set = "prior" and days_since_prior_order is not null 
        group by time_period
)

select time_period,
       total_orders,
	   avg_days_between_orders,
       within_7_day_pct,
       dense_rank() over( 
						  order by within_7_day_pct desc
						 ) as period_rank 
	  from time_of_day_category;
		


        









