
-- STEP 3.1: STAGING TABLES FOR CUSTOMERS DATA MART
-- Purpose: Create staging table for customer data


-- Staging table for customers
CREATE TABLE IF NOT EXISTS staging_customers (
                                                 CustomerID VARCHAR(5) PRIMARY KEY,
                                                 CompanyName VARCHAR(255) NOT NULL,
                                                 ContactName VARCHAR(255),
                                                 ContactTitle VARCHAR(255),
                                                 Address VARCHAR(255),
                                                 City VARCHAR(100),
                                                 Region VARCHAR(100),
                                                 PostalCode VARCHAR(20),
                                                 Country VARCHAR(100),
                                                 Phone VARCHAR(50),
                                                 Fax VARCHAR(50)
);

COMMENT ON TABLE staging_customers IS 'Staging table for customer master data';

-- Verify all required staging tables exist
SELECT
    table_name,
    'Staging table exists' AS status
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN ('staging_customers', 'staging_orders', 'staging_order_details')
ORDER BY table_name;