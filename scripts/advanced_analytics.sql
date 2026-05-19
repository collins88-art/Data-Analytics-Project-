--Let's see some trends in our business over time
SELECT 
DATENAME(MONTH,order_date) AS order_month,
SUM(amount) AS total_amount,
--AVG(price) AS average_price,
COUNT(DISTINCT customer_id) as total_customers
FROM orders_details
GROUP BY DATENAME(MONTH,order_date)
ORDER BY total_amount desc

--Now let's perform some cumulative analysis to see whether
--the business is growing or declining

--calculate the amount generate per month and
--the running total of ammount over the time

SELECT
order_month,
total_amount,
SUM(total_amount) OVER(ORDER BY order_month) AS running_total_amount
FROM (
	SELECT
	DATETRUNC(MONTH,order_date) AS order_month,
	SUM(amount) as total_amount
	FROM orders_details
	GROUP BY DATETRUNC(MONTH,order_date)
)t

-- moving average price

SELECT
order_month,
average_price,
AVG(average_price) OVER(ORDER BY order_month) AS moving_average_price
FROM (
	SELECT
	DATETRUNC(MONTH,order_date) AS order_month,
	AVG(price) as average_price
	FROM orders_details
	GROUP BY DATETRUNC(MONTH,order_date)
)t
--Let's now deep dive into comparing our months 
--Analyze the monthly performance of products by comparing their sales to both the 
--average sales performance and the previous month's sales.

SELECT 
order_month,
product_name,
current_sales,
AVG(current_sales) OVER(PARTITION BY product_name ) AS average_sales,
--Let's make it more interesting to know wether we above average or below or equal to average
CASE WHEN current_sales > AVG(current_sales) OVER(PARTITION BY product_name ) THEN 'Above Average'
     WHEN current_sales < AVG(current_sales) OVER(PARTITION BY product_name ) THEN 'Below Average'
	 ELSE 'Average'
END AS Average_change,
--Now let's compare our current sales to the previous month sales 
LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) as previous_month_sales,
--let's track the change over month
CASE WHEN current_sales > LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) THEN 'Increase'
     WHEN current_sales < LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) THEN 'Decrease'
	 ELSE 'Unchanged'
END AS change_over_month
FROM (
	SELECT 
	MONTH(order_date) AS order_month,
	product_name,
	SUM(amount) AS current_sales
	FROM orders_details
	GROUP BY MONTH(order_date),product_name
	)t


-- Let's solve the same business question with CTE I really love CTE because of the flexibility
--Let's start now !!!

/*
WITH Order_sales AS (
	SELECT 
	MONTH(order_date) AS order_month, --let's select our order date for the extract the month
	product_name,
	SUM(amount) AS current_sales      -- our measure 
	FROM orders_details 
	GROUP BY MONTH(order_date), product_name
)
SELECT 
order_month,
product_name,
current_sales,
AVG(current_sales) OVER(PARTITION BY product_name) AS Average_sales,
--compare the average sales to the current sales
current_sales- AVG(current_sales) OVER(PARTITION BY product_name) as Avg_Diff,
--let's check wether  current sales is below or not 
CASE WHEN current_sales- AVG(current_sales) OVER(PARTITION BY product_name) >0 THEN 'Above Average'
     WHEN current_sales- AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Average'
	 ELSE 'Average'
END AS Average_Change,
--Now we done with second part of the question 
--Let's now derive the previous month sales
LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) AS previous_month_sales,
--compare the current sales to previous month sales
current_sales -LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) AS month_diff,
---Let's check wether our sales is increasing or decreasing over the time
CASE WHEN current_sales -LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) > 0 THEN 'Increase'
     WHEN current_sales -LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_month) < 0 THEN 'Decrease'
	 ELSE 'No Change'
END AS mon_on_mon_changes
FROM Order_sales

*/
--So Let's do some proportional analysis here
--Which city contribute the most of the overall amount generated


WITH city_amount AS (
SELECT 
customer_city,
SUM(amount) AS total_amount
FROM orders_details
GROUP BY customer_city
--Now find the overall total amount across all cities
)
SELECT 
customer_city,
total_amount,
SUM(total_amount) OVER() AS Overall_amount,
--let's find percenatge contribution 
concat((total_amount/ SUM(total_amount) OVER())*100, '%') AS percentage_contribution
FROM city_amount
order by total_amount DESC

--Let's do same for product name 

WITH product_amount AS (
SELECT 
product_name,
SUM(amount) AS total_amount
FROM orders_details
GROUP BY product_name
--Now find the overall total amount across all cities
)
SELECT 
product_name,
total_amount,
SUM(total_amount) OVER() AS Overall_amount,
--let's find percenatge contribution 
concat((total_amount/ SUM(total_amount) OVER())*100, '%') AS percentage_contribution
FROM product_amount
order by total_amount DESC


--Now let's  do some segmentation of orders to see customers  with most orders base on the segment
--OUR TASK
--segment order amount generated into High , medium and Low  and 
--count how many orders fall under each 
--Business rule
--amount <= 500 -Low  , amount >500 amount <=2000 - medium  else High
WITH Orders_segment AS (
SELECT
order_id,
amount,
CASE WHEN amount <=500 THEN 'Low'
	 WHEN amount BETWEEN 500 AND 2000 THEN 'Medium'
	 ELSE 'High'
END AS order_ranges
FROM orders_details
WHERE amount IS NOT NULL --meaning those customers didn't order anything
),
order_range_segment AS (
SELECT
order_ranges,
COUNT(order_id) AS total_orders
FROM Orders_segment
GROUP BY order_ranges
)  -- Let's the find percentage by each order range --optional one base on our problem
SELECT 
order_ranges,
total_orders,
SUM(total_orders) OVER() AS Overall_orders,
CONCAT(ROUND((CAST(total_orders AS FLOAT)/SUM(total_orders) OVER()) * 100,2),'%') AS [%_per_range]
FROM order_range_segment
ORDER BY total_orders 

-- Let's move the another task by the business
/* 
Group customers into three segments based on thier spending behaviour 
--VIP: Customers with at least 6 months of history and spending more than	5,000
--Regular: Customers with at least 6 months of history but spending 5,000 or less
New: Customers with a lifespan less than 6 months
And find the total number of customers by each group 
*/
--step 4 now let's build our segmentation

WITH customer_spending AS (
SELECT 
customer_id,
--step 2
--Let's the sum of amount between the orders
SUM(amount) AS total_spending,
--step 1
--Let's find the first order and last order to able to know how many months between them
MIN(order_date) AS first_order,
MAX(order_date) AS last_order,
--step 3
--now let's find the customer lifespan between the orders
DATEDIFF(month,MIN(order_date),MAX(order_date)) AS lifespan
FROM orders_details
GROUP BY customer_id
),
--our second CTE for customer category
customer_category AS (
SELECT
customer_id,
total_spending,
lifespan,
--let's build various segment
CASE WHEN lifespan >= 6 AND total_spending > 5000 THEN 'V.I.P'
	WHEN lifespan >=6 AND total_spending <=5000 THEN 'Regular'
	ELSE 'New'
END AS customer_segement
FROM customer_spending
)
--Now last step let's count the total customers by segment
SELECT 
customer_segement,
COUNT(customer_id) AS total_customers
FROM customer_category
GROUP BY customer_segement
ORDER BY total_customers DESC













