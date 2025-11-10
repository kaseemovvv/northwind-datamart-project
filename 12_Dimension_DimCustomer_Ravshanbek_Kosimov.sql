
-- STEP 3.2: DIMENSION TABLE - DimCustomer
-- Purpose: Create dimension table for customer details


-- Dimension table for customers with detailed attributes
CREATE TABLE IF NOT EXISTS DimCustomer (
                                           CustomerID VARCHAR(5) PRIMARY KEY,
                                           CompanyName VARCHAR(255) NOT NULL,
                                           ContactName VARCHAR(255),
                                           ContactTitle VARCHAR(255),
                                           Address VARCHAR(255),
                                           City VARCHAR(100),
                                           Region VARCHAR(100),
                                           PostalCode VARCHAR(20),
                                           Country VARCHAR(100) NOT NULL,
                                           Phone VARCHAR(50),
                                           Fax VARCHAR(50)
);

-- Create indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_dimcustomer_country ON DimCustomer(Country);
CREATE INDEX IF NOT EXISTS idx_dimcustomer_city ON DimCustomer(City);
CREATE INDEX IF NOT EXISTS idx_dimcustomer_region ON DimCustomer(Region);

COMMENT ON TABLE DimCustomer IS 'Dimension table containing customer master data for behavioral analysis';
COMMENT ON COLUMN DimCustomer.CustomerID IS 'Unique customer identifier';
COMMENT ON COLUMN DimCustomer.Country IS 'Customer country for geographic segmentation';


-- ============================================
-- Populate DimCustomer from staging
-- ============================================
INSERT INTO DimCustomer (
    CustomerID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone,
    Fax
)
SELECT
    CustomerID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone,
    Fax
FROM staging_customers
ON CONFLICT (CustomerID) DO UPDATE
    SET
        CompanyName = EXCLUDED.CompanyName,
        ContactName = EXCLUDED.ContactName,
        Address = EXCLUDED.Address,
        City = EXCLUDED.City,
        Country = EXCLUDED.Country,
        Phone = EXCLUDED.Phone;

-- Verify dimension populated
SELECT
    'DimCustomer' AS TableName,
    COUNT(*) AS RecordCount,
    COUNT(DISTINCT Country) AS UniqueCountries,
    COUNT(DISTINCT City) AS UniqueCities
FROM DimCustomer;