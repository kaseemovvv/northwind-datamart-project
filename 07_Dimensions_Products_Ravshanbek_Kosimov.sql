
-- STEP 2.2: DIMENSION TABLES FOR PRODUCTS DATA MART
-- Purpose: Create dimension tables for products, dates, and categories

CREATE TABLE IF NOT EXISTS DimProduct (
                                          ProductID INT PRIMARY KEY,
                                          ProductName VARCHAR(40) NOT NULL,
                                          SupplierID INT,
                                          CategoryID INT,
                                          QuantityPerUnit VARCHAR(20),
                                          UnitPrice DECIMAL(10, 2),
                                          UnitsInStock SMALLINT,
                                          UnitsOnOrder SMALLINT,
                                          ReorderLevel SMALLINT,
                                          Discontinued BOOLEAN DEFAULT FALSE
);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_dimproduct_categoryid ON DimProduct(CategoryID);
CREATE INDEX IF NOT EXISTS idx_dimproduct_supplierid ON DimProduct(SupplierID);

COMMENT ON TABLE DimProduct IS 'Dimension table containing product master data for analytical queries';
COMMENT ON COLUMN DimProduct.Discontinued IS 'Flag indicating if product is discontinued';



-- DimDate: Date dimension for time-based analysis

CREATE TABLE IF NOT EXISTS DimDate (
                                       DateID SERIAL PRIMARY KEY,
                                       Date DATE NOT NULL UNIQUE,
                                       Day INT NOT NULL,
                                       Month INT NOT NULL,
                                       Year INT NOT NULL,
                                       Quarter INT NOT NULL,
                                       WeekOfYear INT NOT NULL,
                                       DayOfWeek INT,
                                       MonthName VARCHAR(20),
                                       QuarterName VARCHAR(10),
                                       IsWeekend BOOLEAN
);

-- Create indexes for time-based filtering
CREATE INDEX IF NOT EXISTS idx_dimdate_date ON DimDate(Date);
CREATE INDEX IF NOT EXISTS idx_dimdate_year_month ON DimDate(Year, Month);
CREATE INDEX IF NOT EXISTS idx_dimdate_quarter ON DimDate(Quarter);

COMMENT ON TABLE DimDate IS 'Date dimension table for time-series analysis with calendar attributes';
COMMENT ON COLUMN DimDate.IsWeekend IS 'Boolean flag indicating weekend days';



-- DimCategory: Category dimension with descriptions

CREATE TABLE IF NOT EXISTS DimCategory (
                                           CategoryID INT PRIMARY KEY,
                                           CategoryName VARCHAR(15) NOT NULL,
                                           Description TEXT
);

COMMENT ON TABLE DimCategory IS 'Dimension table for product categories with descriptive information';



-- Populate DimCategory from staging

INSERT INTO DimCategory (CategoryID, CategoryName, Description)
SELECT CategoryID, CategoryName, Description
FROM staging_categories
ON CONFLICT (CategoryID) DO UPDATE
    SET
        CategoryName = EXCLUDED.CategoryName,
        Description = EXCLUDED.Description;



-- Populate DimProduct from staging (non-discontinued products)

INSERT INTO DimProduct (
    ProductID,
    ProductName,
    SupplierID,
    CategoryID,
    QuantityPerUnit,
    UnitPrice,
    UnitsInStock,
    UnitsOnOrder,
    ReorderLevel,
    Discontinued
)
SELECT
    ProductID,
    ProductName,
    SupplierID,
    CategoryID,
    QuantityPerUnit,
    UnitPrice,
    UnitsInStock,
    UnitsOnOrder,
    ReorderLevel,
    CASE WHEN Discontinued = 0 THEN FALSE ELSE TRUE END
FROM staging_products
WHERE Discontinued = 0  -- Only active products
ON CONFLICT (ProductID) DO UPDATE
    SET
        ProductName = EXCLUDED.ProductName,
        UnitPrice = EXCLUDED.UnitPrice,
        UnitsInStock = EXCLUDED.UnitsInStock;



-- Populate DimDate with date range from orders
-- Helper function to generate date dimension

INSERT INTO DimDate (Date, Day, Month, Year, Quarter, WeekOfYear, DayOfWeek, MonthName, QuarterName, IsWeekend)
SELECT
    date_series AS Date,
    EXTRACT(DAY FROM date_series) AS Day,
    EXTRACT(MONTH FROM date_series) AS Month,
    EXTRACT(YEAR FROM date_series) AS Year,
    EXTRACT(QUARTER FROM date_series) AS Quarter,
    EXTRACT(WEEK FROM date_series) AS WeekOfYear,
    EXTRACT(DOW FROM date_series) AS DayOfWeek,
    TO_CHAR(date_series, 'Month') AS MonthName,
    'Q' || EXTRACT(QUARTER FROM date_series) AS QuarterName,
    CASE WHEN EXTRACT(DOW FROM date_series) IN (0, 6) THEN TRUE ELSE FALSE END AS IsWeekend
FROM generate_series(
             (SELECT MIN(OrderDate) FROM staging_orders),
             (SELECT MAX(OrderDate) FROM staging_orders),
             '1 day'::interval
     ) AS date_series
ON CONFLICT (Date) DO NOTHING;


-- Verifying dimension tables are populated
SELECT 'DimProduct' AS TableName, COUNT(*) AS RecordCount FROM DimProduct
UNION ALL
SELECT 'DimCategory' AS TableName, COUNT(*) AS RecordCount FROM DimCategory
UNION ALL
SELECT 'DimDate' AS TableName, COUNT(*) AS RecordCount FROM DimDate;