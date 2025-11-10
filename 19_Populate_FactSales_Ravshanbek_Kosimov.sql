
-- STEP 4.4: POPULATE FactSales
-- Purpose: Load comprehensive sales data from staging into fact table
-- Joins all staging tables to create complete sales transactions


-- Insert sales transactions with all dimension links
INSERT INTO FactSales (
    DateID,
    CustomerID,
    ProductID,
    EmployeeID,
    CategoryID,
    ShipperID,
    SupplierID,
    QuantitySold,
    UnitPrice,
    Discount,
    TotalAmount,
    TaxAmount
)
SELECT
    d.DateID,
    c.CustomerID,
    p.ProductID,
    e.EmployeeID,
    cat.CategoryID,
    COALESCE(s.ShipperID, 1) AS ShipperID,  -- Default shipper if missing
    sup.SupplierID,
    od.Quantity AS QuantitySold,
    od.UnitPrice,
    od.Discount,
    ROUND((od.Quantity * od.UnitPrice * (1 - od.Discount))::NUMERIC, 2) AS TotalAmount,
    ROUND((od.Quantity * od.UnitPrice * (1 - od.Discount) * 0.1)::NUMERIC, 2) AS TaxAmount  -- 10% tax rate
FROM staging_order_details od
         INNER JOIN staging_orders o ON od.OrderID = o.OrderID
         INNER JOIN staging_customers c ON o.CustomerID = c.CustomerID
         INNER JOIN staging_products p ON od.ProductID = p.ProductID
         LEFT JOIN staging_employees e ON o.EmployeeID = e.EmployeeID
         INNER JOIN staging_categories cat ON p.CategoryID = cat.CategoryID
         LEFT JOIN staging_shippers s ON o.ShipVia = s.ShipperID
         INNER JOIN staging_suppliers sup ON p.SupplierID = sup.SupplierID
         INNER JOIN DimDate d ON o.OrderDate = d.Date
WHERE
    o.OrderDate IS NOT NULL
  AND od.Quantity > 0
  AND od.UnitPrice > 0;

-- Comprehensive verification with business intelligence metrics
SELECT
    'FactSales Overview' AS MetricCategory,
    COUNT(*) AS TotalSalesRecords,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    COUNT(DISTINCT ProductID) AS UniqueProducts,
    COUNT(DISTINCT EmployeeID) AS UniqueEmployees,
    COUNT(DISTINCT DateID) AS UniqueDates,
    SUM(QuantitySold) AS TotalUnitsSold,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue,
    ROUND(SUM(TaxAmount)::NUMERIC, 2) AS TotalTaxCollected,
    ROUND(AVG(TotalAmount)::NUMERIC, 2) AS AvgTransactionAmount,
    ROUND(MIN(TotalAmount)::NUMERIC, 2) AS MinTransactionAmount,
    ROUND(MAX(TotalAmount)::NUMERIC, 2) AS MaxTransactionAmount
FROM FactSales;

-- Additional verification: Sales by dimension
SELECT
    'By Category' AS Dimension,
    COUNT(DISTINCT CategoryID) AS UniqueValues,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue
FROM FactSales
UNION ALL
SELECT
    'By Customer' AS Dimension,
    COUNT(DISTINCT CustomerID) AS UniqueValues,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue
FROM FactSales
UNION ALL
SELECT
    'By Product' AS Dimension,
    COUNT(DISTINCT ProductID) AS UniqueValues,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue
FROM FactSales
UNION ALL
SELECT
    'By Employee' AS Dimension,
    COUNT(DISTINCT EmployeeID) AS UniqueValues,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue
FROM FactSales
UNION ALL
SELECT
    'By Supplier' AS Dimension,
    COUNT(DISTINCT SupplierID) AS UniqueValues,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue
FROM FactSales;

-- Data quality check
SELECT
    'Sales with missing employees' AS CheckType,
    COUNT(*) AS Count
FROM FactSales
WHERE EmployeeID IS NULL
UNION ALL
SELECT
    'Sales with missing shippers' AS CheckType,
    COUNT(*) AS Count
FROM FactSales
WHERE ShipperID IS NULL;