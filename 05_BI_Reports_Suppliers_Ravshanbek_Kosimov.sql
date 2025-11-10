
-- STEP 1.5: BUSINESS INTELLIGENCE REPORTS - SUPPLIERS DATA MART
-- Purpose: Analytical queries for supplier performance and procurement insights


-- ============================================
-- REPORT 1: Supplier Performance Report
-- Purpose: Assess supplier performance by order volumes and expenditures
-- Business Value: Identifies key suppliers and supports procurement strategy
-- ============================================
SELECT
    s.CompanyName AS SupplierName,
    s.Country AS SupplierCountry,
    COUNT(fsp.PurchaseID) AS TotalOrders,
    SUM(fsp.TotalPurchaseAmount) AS TotalPurchaseValue,
    AVG(fsp.NumberOfProducts) AS AvgProductsPerOrder,
    -- Add ranking for top performers
    RANK() OVER (ORDER BY SUM(fsp.TotalPurchaseAmount) DESC) AS SpendingRank
FROM FactSupplierPurchases fsp
         INNER JOIN DimSupplier s ON fsp.SupplierID = s.SupplierID
GROUP BY s.CompanyName, s.Country
ORDER BY TotalPurchaseValue DESC, TotalOrders DESC;


-- ============================================
-- REPORT 2: Supplier Spending Analysis
-- Purpose: Analyze spending trends over time by supplier
-- Business Value: Identifies cost reduction and negotiation opportunities
-- ============================================
SELECT
    s.CompanyName AS SupplierName,
    SUM(fsp.TotalPurchaseAmount) AS TotalSpend,
    EXTRACT(YEAR FROM fsp.PurchaseDate) AS Year,
    EXTRACT(MONTH FROM fsp.PurchaseDate) AS Month,
    -- Calculate percentage of total spend
    ROUND(
            (SUM(fsp.TotalPurchaseAmount) /
             (SELECT SUM(TotalPurchaseAmount) FROM FactSupplierPurchases) * 100),
            2
    ) AS PercentageOfTotalSpend
FROM FactSupplierPurchases fsp
         INNER JOIN DimSupplier s ON fsp.SupplierID = s.SupplierID
GROUP BY s.CompanyName, Year, Month
ORDER BY TotalSpend DESC;


-- ============================================
-- REPORT 3: Product Cost Breakdown by Supplier
-- Purpose: Detailed cost analysis of products by supplier
-- Business Value: Supports cost control and budgeting decisions
-- ============================================
SELECT
    s.CompanyName AS SupplierName,
    p.ProductName,
    p.CategoryID,
    AVG(od.UnitPrice) AS AvgUnitPrice,
    SUM(od.Quantity) AS TotalQuantityPurchased,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalSpend,
    -- Calculate cost per unit
    ROUND(
            SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) / NULLIF(SUM(od.Quantity), 0),
            2
    ) AS EffectiveCostPerUnit
FROM staging_order_details od
         INNER JOIN staging_products p ON od.ProductID = p.ProductID
         INNER JOIN DimSupplier s ON p.SupplierID = s.SupplierID
GROUP BY s.CompanyName, p.ProductName, p.CategoryID
ORDER BY s.CompanyName, TotalSpend DESC;


-- ============================================
-- REPORT 4: Supplier Reliability Evaluation
-- Purpose: Measure supplier importance through transaction volume and spend
-- Business Value: Proxy measure for supplier reliability and strategic importance
-- ============================================
SELECT
    s.CompanyName AS SupplierName,
    s.City,
    s.Country,
    COUNT(fsp.PurchaseID) AS TotalTransactions,
    SUM(fsp.TotalPurchaseAmount) AS TotalSpent,
    AVG(fsp.TotalPurchaseAmount) AS AvgTransactionValue,
    -- Categorize suppliers by spend level
    CASE
        WHEN SUM(fsp.TotalPurchaseAmount) > 50000 THEN 'Strategic Partner'
        WHEN SUM(fsp.TotalPurchaseAmount) > 20000 THEN 'Major Supplier'
        WHEN SUM(fsp.TotalPurchaseAmount) > 5000 THEN 'Regular Supplier'
        ELSE 'Minor Supplier'
        END AS SupplierCategory
FROM FactSupplierPurchases fsp
         INNER JOIN DimSupplier s ON fsp.SupplierID = s.SupplierID
GROUP BY s.CompanyName, s.City, s.Country
ORDER BY TotalTransactions DESC, TotalSpent DESC;


-- ============================================
-- REPORT 5: Top Five Products by Total Purchases per Supplier
-- Purpose: Identify top procurement focus areas for each supplier
-- Business Value: Highlights key product-supplier relationships
-- ============================================
WITH RankedProducts AS (
    SELECT
        s.CompanyName AS SupplierName,
        p.ProductName,
        SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalSpend,
        ROW_NUMBER() OVER (
            PARTITION BY s.CompanyName
            ORDER BY SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) DESC
            ) AS ProductRank
    FROM staging_order_details od
             INNER JOIN staging_products p ON od.ProductID = p.ProductID
             INNER JOIN DimSupplier s ON p.SupplierID = s.SupplierID
    GROUP BY s.CompanyName, p.ProductName
)
SELECT
    SupplierName,
    ProductName,
    TotalSpend,
    ProductRank
FROM RankedProducts
WHERE ProductRank <= 5
ORDER BY SupplierName, ProductRank;