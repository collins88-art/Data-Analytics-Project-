--Let's first explore our database structure
--Let's explore the number of  tables 
--even though we created from the start

SELECT * FROM INFORMATION_SCHEMA.TABLES

--After the tables let's drill down to columns

SELECT * FROM INFORMATION_SCHEMA.COLUMNS 

--Now that we know the columns for the various table
--Let's explore the columns for a specific table like orders

SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='orders'


--Exploring our datasets

--First Let's explore the dimension tables vs measure tables

SELECT 
customer_id,     --Since this table consist of information about the
name,           -- customer and it does not make sense to aggregate
city            -- Then this table is considered as a dimension table
FROM customers

--Our next table(employees)
SELECT 
employee_id,  -- Since this table also provide descriptive information
name,         -- about the employee then is considered as dimension table
department
FROM employees

--Orders table
SELECT 
order_id,
customer_id,       --Because this table contains id's from different
product_id,        --and some makes like amount make sense to aggregate 
employee_id,       -- then is considered as measure 
amount,
order_date
FROM orders


--Last table 
SELECT 
product_id,
product_name, -- this table provides information about products
price         -- as well help to do some aggregation 
FROM products


--NOW that we know the basic information about our dimensions and measures
-- Now let's explore distinct dimensions in various tables
--This will helps in segmentation or group in our later analysis


-- Explore all the cities our customers come from
SELECT DISTINCT city FROM customers

-- Explore all the department of  the employees
SELECT DISTINCT department FROM  employees

-- Explore all the distinct product names
SELECT DISTINCT product_name FROM products

--Now that we all some distinct columns 
--in our tables to help our analysis
--Let's now explore one special dimension type the date

--Let's explore the first and the last order
SELECT
MIN(order_date) AS First_order,
MAX(order_date) AS Last_order
FROM orders

--Now that we know the first and last order 
--Let's the number of  years  of sales availabe
--Let's explore the first and the last order
SELECT
MIN(order_date) AS First_order,
MAX(order_date) AS Last_order,
DATEDIFF(MONTH, MIN(order_date),MAX(order_date)) AS date_range_months
FROM orders

-- Now that we know the business is only 12 months old
-- we can say the business is new startup and this will
-- help us in our later analysis

--Now let's shift our attention from the dimensions to the meaures

--Explore some measures in our tables 
--Because all of our tables are in seperate ways
--Let's join into on table to get overall overview and the extract information
-- about the data

SELECT 
ord.order_id,
ord.customer_id,
cus.name as customer_name,
cus.city,
ord.employee_id,
emp.department,
emp.name as employee_name,
ord.product_id,
pro.product_name,
pro.price,
ord.amount,
ord.order_date
FROM orders as ord
LEFT JOIN customers as cus
ON ord.customer_id=cus.customer_id           --Joining customers table
LEFT JOIN employees as emp   
ON ord.employee_id= emp.employee_id        --Joining employees table
LEFT JOIN products as pro
ON ord.product_id=pro.product_id  -- Joining products table
ORDER BY order_id ;

--In order to explore our measures from this uniform table 
--Let's create a view object or vitual table to be able to query from it 

--check for existence of it
IF OBJECT_ID('dbo.orders_details','V') IS NOT NULL
DROP VIEW orders_details
GO 
/*
Before we create the view let's first apply some business rules
Rule1: if price of a product is null then 0
reason: Intensive promotion,advertsing buy one get one free
Rule 2: if amount is null then leave it 
Reason: The customer didn't order anything
Rule3: IF any other categotical variable is null then Unknown
*/
CREATE VIEW orders_details  AS (
SELECT 
ord.order_id,
ord.customer_id,
cus.name as customer_name,
CASE WHEN TRIM(cus.city) IS NULL THEN 'Unknown'
     ELSE TRIM(cus.city)
END AS 	 customer_city,
ord.employee_id,
CASE WHEN TRIM(emp.department) IS NULL THEN 'Unknown'
     ELSE TRIM(emp.department)
END AS employee_department,     
emp.name as employee_name,
ord.product_id,
CASE WHEN TRIM(pro.product_name) IS NULL THEN 'Unknown'
     ELSE TRIM(pro.product_name)
END AS product_name,
CASE WHEN pro.price IS NULL THEN 0
     ELSE pro.price
END AS price,
ord.amount,
ord.order_date
FROM orders as ord
LEFT JOIN customers as cus
ON ord.customer_id=cus.customer_id        
LEFT JOIN employees as emp   
ON ord.employee_id= emp.employee_id       
LEFT JOIN products as pro
ON ord.product_id=pro.product_id 
)
-- check for the correctness of the data
SELECT * FROM orders_details

--LET'S CONTINUE TO EXPLORE OUR MEASURES 

--Find the Total Amount
SELECT SUM(amount) AS Total_amount FROM orders_details

--Find average selling price
SELECT AVG(price) AS Average_price FROM orders_details

--Find the total number of orders
SELECT COUNT(order_id) AS Total_orders FROM orders_details
--Use distinct to the one customer can have multiple orders
SELECT COUNT(DISTINCT order_id) AS Total_orders FROM orders_details

--Find the total number of products
SELECT COUNT( product_id) AS total_products FROM products

--Find the total number of employees
SELECT COUNT(employee_id) AS total_employees FROM employees

--Find the total number of customers
SELECT COUNT(customer_id) AS total_customers FROM customers

--Find the total number of customers that has place an order
SELECT COUNT( DISTINCT customer_id) AS Total_customers FROM orders_details

-- Meaning 5 customers did not place an order

--Now that we have our key business metrics,
--LET'S GENERATE A REPORT FOR ALL OF THEM 

SELECT 'Total Amount' as measure_name,
SUM(amount) AS measure_value FROM orders_details
UNION ALL
SELECT 'Average Price' as measure_name,
AVG(price) AS measure_value FROM orders_details
UNION ALL
SELECT 'Total Orders' as measure_name, 
COUNT(DISTINCT order_id) AS measure_value FROM orders_details
UNION ALL
SELECT 'Total Products'as measure_name,
COUNT( product_id) measure_value  FROM products
UNION ALL
SELECT 'Total Employees',
COUNT(employee_id) AS measure_name FROM employees
UNION ALL 
SELECT 'Total Customers', 
COUNT(customer_id) AS measure_name FROM customers


--Let's continue our analysis 

--Total number of customers by city
SELECT 
city,
COUNT(customer_id) as Total_Customers
FROM customers
GROUP BY city
ORDER BY Total_Customers DESC

--Total employee in each department
SELECT 
department,
COUNT(employee_id) as Total_Employees
FROM employees
GROUP BY department
ORDER BY Total_Employees DESC

--Total revenue generated by each customer
SELECT 
customer_id,
SUM(amount) AS Total_revenue
FROM orders_details
GROUP BY customer_id

--Total number of orders by each  customer
SELECT 
customer_id,
COUNT(order_id) AS Total_Orders
FROM orders_details
GROUP BY customer_id
ORDER BY Total_Orders DESC

--Total revenue generated by each city
SELECT 
customer_city,
SUM(amount) AS Total_revenue
FROM orders_details
GROUP BY customer_city
ORDER BY Total_revenue DESC

--What is the average price of each order
SELECT 
order_id,
AVG(price) AS Average_Price
FROM orders_details
GROUP BY order_id
ORDER BY Average_Price DESC

--Which 5 customers generated the most revenue ?
SELECT TOP 5
customer_id,
customer_name,
SUM(amount) AS Total_revenue
FROM orders_details
GROUP BY customer_id,customer_name
ORDER BY Total_revenue DESC

--Which 5 product generated the highest revenue?
SELECT TOP 5
product_id,
product_name,
SUM(amount) AS Total_revenue
FROM orders_details
GROUP BY product_id,product_name
ORDER BY Total_revenue DESC

-- 5 worst performing products
SELECT TOP 5
product_id,
product_name,
SUM(amount) AS Total_revenue
FROM orders_details
GROUP BY product_id,product_name
ORDER BY Total_revenue 

--Which 10 cities  contribute low of our revenue generated ?
SELECT TOP 10
customer_city,
SUM(amount) AS Total_revenue
FROM orders_details
GROUP BY customer_city
ORDER BY Total_revenue ASC

--The 3 worst customers that place orders
SELECT TOP 3
customer_id,
customer_name,
COUNT(order_id) AS Total_orders
FROM orders_details
GROUP BY customer_id,customer_name
ORDER BY Total_orders 