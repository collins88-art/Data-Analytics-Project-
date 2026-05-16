--Let's see some trends in our business over time
SELECT 
DATENAME(MONTH,order_date) AS order_month,
SUM(amount) AS total_amount,
AVG(price) AS average_price,
COUNT(DISTINCT customer_id) as total_customers
FROM orders_details
GROUP BY DATENAME(MONTH,order_date)
ORDER BY order_month 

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
--average sales performance and the previous year's sales.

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


-- Let's solve the same business with CTE I really love CTE because of the flexibility
--Let's start now !!!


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











