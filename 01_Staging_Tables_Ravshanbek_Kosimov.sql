-- STEP 1.1: STAGING TABLES FOR SUPPLIERS DATA MART
-- Purpose: Create staging tables to hold raw data from NORTHWIND

-- Staging table for products
CREATE TABLE IF NOT EXISTS staging_products (
                                                ProductID INT PRIMARY KEY,
                                                ProductName VARCHAR(255),
                                                SupplierID INT,
                                                CategoryID INT,
                                                QuantityPerUnit VARCHAR(50),
                                                UnitPrice DECIMAL(10, 2),
                                                UnitsInStock INT,
                                                UnitsOnOrder INT,
                                                ReorderLevel INT,
                                                Discontinued INT
);

-- Staging table for suppliers
CREATE TABLE IF NOT EXISTS staging_suppliers (
                                                 SupplierID INT PRIMARY KEY,
                                                 CompanyName VARCHAR(255),
                                                 ContactName VARCHAR(255),
                                                 ContactTitle VARCHAR(255),
                                                 Address VARCHAR(255),
                                                 City VARCHAR(100),
                                                 Region VARCHAR(100),
                                                 PostalCode VARCHAR(20),
                                                 Country VARCHAR(100),
                                                 Phone VARCHAR(50),
                                                 Fax VARCHAR(50),
                                                 HomePage TEXT
);

-- Staging table for order details
CREATE TABLE IF NOT EXISTS staging_order_details (
                                                     OrderID INT,
                                                     ProductID INT,
                                                     UnitPrice DECIMAL(10, 2),
                                                     Quantity INT,
                                                     Discount DECIMAL(3, 2),
                                                     PRIMARY KEY (OrderID, ProductID)
);