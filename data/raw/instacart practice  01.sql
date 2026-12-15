use instacart_analysis;

-- Business question

-- Identify departments that contain more than 1,000 products in the Instacart product catalog.

select * 
from products_clean
limit 10;

select department_id,
      count(product_id) as total_product 
from products_clean
group by department_id 
having count(product_id) > 1000
order by total_product desc;

-- Business question:

-- The Instacart operations team wants to identify which days of the week have the highest number of prior orders.
-- Using the orders table, find the days of the week that have more than 450,000 prior orders.

select order_dow , 
       count(*) as prior_orders
from orders
where eval_set ="prior"
group by order_dow
having prior_orders > 450000
order by prior_orders desc;


-- Business question:

-- The Instacart merchandising team wants to identify the top 5 departments with the highest number of products.
-- This time, instead of displaying department_id, they want the actual department name.

select d.department, 
       count(pc.product_id) as total_products
from departments as d 
join products_clean as pc 
on d.department_id = pc.department_id 
group by d.department
order by total_products desc
limit 5;

-- Business question:

-- The Instacart merchandising team wants to identify departments containing fewer than 500 products, including departments that have no products.

select d.department,
	   count(pc.product_id) as total_products 
from departments as d
left join products_clean as pc 
on d.department_id = pc.department_id
group by d.department 
having total_products < 500
order by total_products ;


-- Business question:

-- The Instacart operations team wants to understand customer ordering activity across different periods of the day.
-- Using the orders table, classify each prior order into the following time periods:
-- Time period	order_hour_of_day
-- Night	0–5
-- Morning	6–11
-- Afternoon	12–17
-- Evening	18–23

with order_details as (
		select  case when order_hour_of_day between 0 and 5 then "Night"
					when order_hour_of_day between 6 and 11 then "Morning"
					when order_hour_of_day between 12 and 17 then "Afternoon"
					when order_hour_of_day between 18 and 23 then "Evening"
				end as Time_period,
                count(order_id) as total_orders
		from orders 
		where eval_set = "prior"
        group by time_period
        order by total_orders desc
)
select time_period ,
       total_orders
from order_details;

              
-- Business scenario: 
-- The Instacart merchandising team wants to identify products belonging to the same aisle as "Banana", to explore related products within that aisle.

select aisle_id,
       product_id ,
       product_name
from products_clean
where aisle_id = (
                  select aisle_id 
				  from products_clean
                  where product_name = "Banana"
                 )
AND product_name <> 'Banana'
order by product_name 
limit 10;




-- The Instacart merchandising team wants to identify the top 5 aisles containing the highest number of products.

-- Unlike Question 3, where you used a JOIN, try solving this question using a correlated subquery.

select a.aisle , 
    (
	select  count(pc.product_id) as total_products
	 from products_clean as pc
     where pc.aisle_id = a.aisle_id
      )  as total_products 
from aisles	as a 
order by total_products desc
limit 5;

-- Business scenario:
--  The Instacart merchandising team wants to rank departments based on the number of products listed in each department.

select d.department ,
       count(pc.product_id) as total_products,
       dense_rank() over( order by count(pc.product_id) desc) as department_rank
from departments as d
join products_clean as pc 
on d.department_id = pc.department_id 
group by d.department 
order by total_products desc
limit 5;

-- Business scenario:

-- The Instacart merchandising team wants to identify the top 2 aisles with the highest number of products within each department.
-- Unlike Question 8, where you ranked all departments together, this time you must rank aisles separately within every department.

WITH aisle_ranking AS (

    SELECT
        d.department,
        a.aisle,
        COUNT(pc.product_id) AS total_products,

        DENSE_RANK() OVER (
            PARTITION BY d.department_id
            ORDER BY COUNT(pc.product_id) DESC
        ) AS aisle_rank

    FROM departments AS d
    JOIN products_clean AS pc
        ON d.department_id = pc.department_id
    JOIN aisles AS a
        ON pc.aisle_id = a.aisle_id

    GROUP BY
        d.department_id,
        d.department,
        a.aisle_id,
        a.aisle
)

SELECT *
FROM aisle_ranking
WHERE aisle_rank <= 2
ORDER BY department, aisle_rank;

-- Business scenario
-- The Instacart operations team wants to understand how order volume changes from one hour of the day to the next.

-- They want to identify the hours where orders increase or decrease compared with the preceding hour.


with order_hour_of_day_details as (
               select order_hour_of_day ,
					  count(order_id) as total_orders,
                      lag(count(order_id)) over (
                                             order by order_hour_of_day
                                                ) as previous_hour_order
                      from orders
                      where eval_set = "prior"
                      group by order_hour_of_day
)

select order_hour_of_day,
       total_orders,
       previous_hour_order,
       total_orders - previous_hour_order as order_difference 
from order_hour_of_day_details
order by order_hour_of_day;































