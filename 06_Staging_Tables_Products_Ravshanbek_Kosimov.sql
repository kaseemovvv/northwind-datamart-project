
-- STEP 2.1: STAGING TABLES FOR PRODUCTS DATA MART
-- Purpose: Create staging tables to hold raw data for products analysis


-- Staging table for orders (if not exists)
CREATE TABLE IF NOT EXISTS staging_orders (
                                              OrderID INT PRIMARY KEY,
                                              CustomerID VARCHAR(5),
                                              EmployeeID INT,
                                              OrderDate DATE,
                                              RequiredDate DATE,
                                              ShippedDate DATE,
                                              ShipVia INT,
                                              Freight DECIMAL(10, 2),
                                              ShipName VARCHAR(255),
                                              ShipAddress VARCHAR(255),
                                              ShipCity VARCHAR(100),
                                              ShipRegion VARCHAR(100),
                                              ShipPostalCode VARCHAR(20),
                                              ShipCountry VARCHAR(100)
);

-- Staging table for categories
CREATE TABLE IF NOT EXISTS staging_categories (
                                                  CategoryID INT PRIMARY KEY,
                                                  CategoryName VARCHAR(15) NOT NULL,
                                                  Description TEXT,
                                                  Picture BYTEA  -- For storing category images if needed
);

-- Adding comments for documentation
COMMENT ON TABLE staging_orders IS 'Staging table for order header information';
COMMENT ON TABLE staging_categories IS 'Staging table for product category master data';

-- Verifying all required staging tables exist
SELECT
    table_name,
    'Staging table exists' AS status
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN ('staging_products', 'staging_orders', 'staging_categories', 'staging_order_details')
ORDER BY table_name;