
-- STEP 4.1: STAGING TABLES FOR SALES DATA MART
-- Purpose: Verify and create any missing staging tables for sales analysis


-- Staging table for employees (if not exists)
CREATE TABLE IF NOT EXISTS staging_employees (
                                                 EmployeeID INT PRIMARY KEY,
                                                 LastName VARCHAR(20) NOT NULL,
                                                 FirstName VARCHAR(10) NOT NULL,
                                                 Title VARCHAR(30),
                                                 TitleOfCourtesy VARCHAR(25),
                                                 BirthDate DATE,
                                                 HireDate DATE,
                                                 Address VARCHAR(60),
                                                 City VARCHAR(15),
                                                 Region VARCHAR(15),
                                                 PostalCode VARCHAR(10),
                                                 Country VARCHAR(15),
                                                 HomePhone VARCHAR(24),
                                                 Extension VARCHAR(4),
                                                 Notes TEXT,
                                                 ReportsTo INT,
                                                 PhotoPath VARCHAR(255)
);

-- Staging table for shippers (if not exists)
CREATE TABLE IF NOT EXISTS staging_shippers (
                                                ShipperID INT PRIMARY KEY,
                                                CompanyName VARCHAR(40) NOT NULL,
                                                Phone VARCHAR(24)
);

COMMENT ON TABLE staging_employees IS 'Staging table for employee master data';
COMMENT ON TABLE staging_shippers IS 'Staging table for shipping company data';

-- Verify all required staging tables exist
SELECT
    table_name,
    'Staging table exists' AS status
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (
                     'staging_products',
                     'staging_orders',
                     'staging_order_details',
                     'staging_customers',
                     'staging_categories',
                     'staging_suppliers',
                     'staging_employees',
                     'staging_shippers'
    )
ORDER BY table_name;