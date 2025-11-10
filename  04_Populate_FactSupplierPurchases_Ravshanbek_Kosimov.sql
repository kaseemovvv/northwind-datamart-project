
-- STEP 1.4: POPULATE FactSupplierPurchases
-- Purpose: Load aggregated purchase data into fact table
-- Aggregates order details by supplier for analytical queries


-- Insert aggregated supplier purchase data
INSERT INTO FactSupplierPurchases (
    SupplierID,
    TotalPurchaseAmount,
    PurchaseDate,
    NumberOfProducts
)
SELECT
    p.SupplierID,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalPurchaseAmount,
    CURRENT_DATE AS PurchaseDate, -- Using current date as simplified demonstration
    COUNT(DISTINCT od.ProductID) AS NumberOfProducts
FROM staging_order_details od
         INNER JOIN staging_products p ON od.ProductID = p.ProductID
WHERE p.SupplierID IS NOT NULL -- Ensure data quality
GROUP BY p.SupplierID
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) > 0; -- Only include meaningful transactions

-- Verify data loaded successfully
SELECT
    COUNT(*) AS TotalRecords,
    SUM(TotalPurchaseAmount) AS TotalRevenue,
    AVG(NumberOfProducts) AS AvgProductsPerSupplier
FROM FactSupplierPurchases;