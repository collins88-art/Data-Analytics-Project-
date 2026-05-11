--INSERTING DATA TO VARIOUS TABLES

--Inserting into customers table
BULK INSERT customers
FROM 'C:\Users\COLLINS\Desktop\Data-Analytics-Project\datasets\customers.csv'
WITH (
FIRSTROW=2,
FIELDTERMINATOR=',',
TABLOCK
)

--checking for correct data insert
SELECT TOP 100 * FROM customers

--Inserting into employees
BULK INSERT employees
FROM 'C:\Users\COLLINS\Desktop\Data-Analytics-Project\datasets\employees.csv'
WITH (
FIRSTROW=2,
FIELDTERMINATOR=',',
TABLOCK
)
--checking for correct data insert
SELECT TOP 100 * FROM employees

--INSERTING INTO Products table
BULK INSERT products
FROM 'C:\Users\COLLINS\Desktop\Data-Analytics-Project\datasets\products.csv'
WITH (
FIRSTROW=2,
FIELDTERMINATOR=',',
TABLOCK
)

--checking for correct data insert
SELECT TOP 100 * FROM products

--INSERTING INTO Orders Table
BULK INSERT orders
FROM 'C:\Users\COLLINS\Desktop\Data-Analytics-Project\datasets\orders.csv'
WITH (
FIRSTROW=2,
FIELDTERMINATOR=',',
TABLOCK
)

--checking for correct data insert
SELECT TOP 100 * FROM orders