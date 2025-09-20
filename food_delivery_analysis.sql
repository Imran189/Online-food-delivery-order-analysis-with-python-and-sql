select * from orders;

#--Monthly Active Customers (MAC)
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(DISTINCT customer_id) AS active_customers
FROM orders
WHERE cancelled = 0
GROUP BY month;

#--Average Orders per Active Customer
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    count(distinct order_id)/COUNT(DISTINCT customer_id) AS afg_order_active_customers
FROM orders
WHERE cancelled = 0
GROUP BY month;

#--Churn Rate (customers inactive this month but active last month)
WITH monthly_customers AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, customer_id
    FROM orders
    WHERE cancelled = 0
    GROUP BY 1, customer_id
),
customer_pairs AS (
    SELECT a.customer_id, a.month AS this_month, b.month AS last_month
    FROM monthly_customers a
    LEFT JOIN monthly_customers b
      ON a.customer_id = b.customer_id
     AND PERIOD_DIFF(REPLACE(a.month, '-', ''), REPLACE(b.month, '-', '')) = 1
)
SELECT this_month,
       COUNT(CASE WHEN last_month IS NULL THEN customer_id END) * 1.0 
       / COUNT(DISTINCT customer_id) AS churn_rate
FROM customer_pairs
GROUP BY this_month;

#--Average Delivery Time per Month
select DATE_FORMAT(order_date, '%Y-%m') as month,
	  avg(delivery_time) as average_delivery_time
from orders
where cancelled = 0
group by month;

#-- Cancellation Rate
select DATE_FORMAT(order_date, '%Y-%m') as month,
	   round(sum(cancelled) / count(cancelled) * 100,2) as cancalation_rate_perantage
from orders
group by month;

#-- Failed Deliveries Impact on revenue 
select DATE_FORMAT(order_date, '%Y-%m') as month,
	sum(case when cancelled = 1 then 1 else 0 end) as total_cancelled_orders,
    round(sum(case when cancelled = 1 then total_spend else 0 end),2) as cancelled_order_value
from orders
group by month;

#--Discount Usage Rate
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    round(count(case when discount > 0 then order_id end)/count(order_id)*100,2) as Discount_Usage_Rate
FROM orders
WHERE cancelled = 0
GROUP BY month;

#--Average Net Order Value (after discount + fees)
select DATE_FORMAT(order_date, '%Y-%m') AS month,
	  round(sum(total_spend)/count(distinct order_id),2) as avg_net_order_value
from orders
where cancelled = 0
group by month;

#-- Compare Frequency of Discount vs Non-Discount Customers
select DATE_FORMAT(order_date, '%Y-%m') AS month,
	   count(order_id) as total_order_placed,
       count(case when discount = 0 then order_id end) as non_discounted_orders,
       count(case when discount > 0 then order_id end) as discounted_order
from orders
group by month;

SELECT 
    CASE WHEN discount > 0 THEN 'Discounted' ELSE 'Full Price' END AS order_type,
    COUNT(order_id) * 1.0 / COUNT(DISTINCT customer_id) AS avg_orders_per_customer
FROM orders
WHERE cancelled = 0
GROUP BY order_type;
