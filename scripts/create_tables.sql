USE master;
--Creating database for our tables
CREATE DATABASE DataAnalytics;

USE DataAnalytics;

--Creating tables for our four datasets

--check if table orders  exist already 
IF OBJECT_ID('dbo.orders','U') IS NOT NULL
DROP TABLE orders
GO
-- check if table customers exits
IF OBJECT_ID('dbo.customers','U') IS NOT NULL
DROP TABLE customers
GO

-- check if table customers exits
IF OBJECT_ID('dbo.employees','U') IS NOT NULL
DROP TABLE employees
GO

--check if table products exist already 
IF OBJECT_ID('products','U') IS NOT NULL
DROP TABLE products
GO

--=================
-- Create tables 
--=================

--create table customers
CREATE TABLE customers(
customer_id INT PRIMARY KEY,
name NVARCHAR(50),
city NVARCHAR(50)
);

--Create table for employees

CREATE TABLE employees(
employee_id INT PRIMARY KEY,
name NVARCHAR(50),
department NVARCHAR(50)
);


--create tables for products

CREATE TABLE products(
product_id INT PRIMARY KEY,
product_name NVARCHAR(50),
price DECIMAL(8,2)
);


--create tables for Orders
CREATE TABLE orders(
order_id INT PRIMARY KEY,
customer_id INT NOT NULL,
product_id INT NOT NULL,
employee_id INT NOT NULL,
amount DECIMAL(8,2),
order_date DATE,
FOREIGN KEY(customer_id) REFERENCES customers,
FOREIGN KEY(product_id) REFERENCES products,
FOREIGN KEY(employee_id) REFERENCES employees,
);