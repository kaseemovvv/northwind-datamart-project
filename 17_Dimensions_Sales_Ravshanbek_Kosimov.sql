-- ============================================
-- STEP 4.2: DIMENSION TABLES FOR SALES DATA MART
-- Purpose: Create dimension tables for employees and shippers
-- Author: [Your Name]
-- Date: 2025-11-10
-- ============================================

-- ============================================
-- DimEmployee: Employee dimension with attributes
-- ============================================
CREATE TABLE IF NOT EXISTS DimEmployee (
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
                                           ReportsTo INT,
                                           FullName VARCHAR(50) GENERATED ALWAYS AS (FirstName || ' ' || LastName) STORED
);

-- Create indexes for employee queries
CREATE INDEX IF NOT EXISTS idx_dimemployee_reportsto ON DimEmployee(ReportsTo);
CREATE INDEX IF NOT EXISTS idx_dimemployee_title ON DimEmployee(Title);

COMMENT ON TABLE DimEmployee IS 'Dimension table containing employee data for sales performance analysis';
COMMENT ON COLUMN DimEmployee.FullName IS 'Computed full name for display purposes';


-- ============================================
-- DimShipper: Shipper dimension with attributes
-- ============================================
CREATE TABLE IF NOT EXISTS DimShipper (
                                          ShipperID INT PRIMARY KEY,
                                          CompanyName VARCHAR(40) NOT NULL,
                                          Phone VARCHAR(24)
);

COMMENT ON TABLE DimShipper IS 'Dimension table for shipping company information';


-- ============================================
-- Populate DimEmployee from staging
-- ============================================
INSERT INTO DimEmployee (
    EmployeeID,
    LastName,
    FirstName,
    Title,
    TitleOfCourtesy,
    BirthDate,
    HireDate,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    HomePhone,
    Extension,
    ReportsTo
)
SELECT
    EmployeeID,
    LastName,
    FirstName,
    Title,
    TitleOfCourtesy,
    BirthDate,
    HireDate,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    HomePhone,
    Extension,
    ReportsTo
FROM staging_employees
ON CONFLICT (EmployeeID) DO UPDATE
    SET
        Title = EXCLUDED.Title,
        Address = EXCLUDED.Address,
        City = EXCLUDED.City,
        Country = EXCLUDED.Country,
        HomePhone = EXCLUDED.HomePhone;


-- ============================================
-- Populate DimShipper from staging
-- ============================================
INSERT INTO DimShipper (ShipperID, CompanyName, Phone)
SELECT ShipperID, CompanyName, Phone
FROM staging_shippers
ON CONFLICT (ShipperID) DO UPDATE
    SET
        CompanyName = EXCLUDED.CompanyName,
        Phone = EXCLUDED.Phone;


-- Verify dimension tables populated
SELECT 'DimEmployee' AS TableName, COUNT(*) AS RecordCount FROM DimEmployee
UNION ALL
SELECT 'DimShipper' AS TableName, COUNT(*) AS RecordCount FROM DimShipper
UNION ALL
SELECT 'DimProduct' AS TableName, COUNT(*) AS RecordCount FROM DimProduct
UNION ALL
SELECT 'DimCustomer' AS TableName, COUNT(*) AS RecordCount FROM DimCustomer
UNION ALL
SELECT 'DimCategory' AS TableName, COUNT(*) AS RecordCount FROM DimCategory
UNION ALL
SELECT 'DimSupplier' AS TableName, COUNT(*) AS RecordCount FROM DimSupplier
UNION ALL
SELECT 'DimDate' AS TableName, COUNT(*) AS RecordCount FROM DimDate;