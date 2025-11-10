
-- STEP 2.4: POPULATE FactProductSales
-- Purpose: Load product sales data from staging into fact table
-- Joins order details with products and dates for comprehensive sales analysis


-- Insert sales transactions into fact table
INSERT INTO FactProductSales (DateID, ProductID, QuantitySold, TotalSales, Discount)
SELECT
    d.DateID,
    p.ProductID,
    sod.Quantity AS QuantitySold,
    ROUND((sod.Quantity * sod.UnitPrice * (1 - sod.Discount))::NUMERIC, 2) AS TotalSales,
    ROUND((sod.Discount * 100)::NUMERIC, 2) AS Discount
FROM staging_order_details sod
         INNER JOIN staging_orders so ON sod.OrderID = so.OrderID
         INNER JOIN staging_products sp ON sod.ProductID = sp.ProductID
         INNER JOIN DimProduct p ON sp.ProductID = p.ProductID
         INNER JOIN DimDate d ON so.OrderDate = d.Date
WHERE
    so.OrderDate IS NOT NULL
  AND sod.Quantity > 0
  AND sod.UnitPrice > 0;

-- Verify data loaded successfully with comprehensive statistics
SELECT
    COUNT(*) AS TotalSalesRecords,
    COUNT(DISTINCT ProductID) AS UniqueProducts,
    COUNT(DISTINCT DateID) AS UniqueDates,
    SUM(QuantitySold) AS TotalUnitsSold,
    ROUND(SUM(TotalSales)::NUMERIC, 2) AS TotalRevenue,
    ROUND(AVG(TotalSales)::NUMERIC, 2) AS AvgSaleAmount,
    ROUND(MIN(TotalSales)::NUMERIC, 2) AS MinSaleAmount,
    ROUND(MAX(TotalSales)::NUMERIC, 2) AS MaxSaleAmount
FROM FactProductSales;

-- Verify data quality: Check for any orphaned records
SELECT
    'Products without sales' AS CheckType,
    COUNT(*) AS Count
FROM DimProduct p
         LEFT JOIN FactProductSales fps ON p.ProductID = fps.ProductID
WHERE fps.ProductID IS NULL
UNION ALL
SELECT
    'Sales with invalid dates' AS CheckType,
    COUNT(*) AS Count
FROM FactProductSales fps
         LEFT JOIN DimDate d ON fps.DateID = d.DateID
WHERE d.DateID IS NULL;