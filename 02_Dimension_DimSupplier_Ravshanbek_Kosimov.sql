-- STEP 1.2: DIMENSION TABLE - DimSupplier
-- Purpose: Create dimension table for supplier details
-- This table provides descriptive context for supplier analysis

-- Dimension table for suppliers with detailed attributes
CREATE TABLE IF NOT EXISTS DimSupplier (
                                           SupplierID INT PRIMARY KEY,
                                           CompanyName VARCHAR(255) NOT NULL,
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

-- Adding comment to table for documentation
COMMENT ON TABLE DimSupplier IS 'Dimension table containing supplier master data for analytical queries';


-- STEP 1.2: POPULATE DimSupplier FROM STAGING
-- Purpose: Load supplier data from staging into dimension table

-- Insert supplier data from staging table
INSERT INTO DimSupplier (
    SupplierID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone,
    Fax,
    HomePage
)
SELECT
    SupplierID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone,
    Fax,
    HomePage
FROM staging_suppliers
ON CONFLICT (SupplierID) DO NOTHING; -- Prevent duplicate inserts

-- Verify the data loaded
SELECT COUNT(*) as TotalSuppliers FROM DimSupplier;