
-- STEP 2.5: BUSINESS INTELLIGENCE REPORTS - PRODUCTS DATA MART
-- Purpose: Analytical queries for product performance, inventory, and sales insights


-- ============================================
-- REPORT 1: Top-Selling Products
-- Purpose: Identify best-performing products by revenue and quantity
-- Business Value: Focus marketing and inventory on top performers
-- ============================================
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    SUM(fps.QuantitySold) AS TotalQuantitySold,
    ROUND(SUM(fps.TotalSales)::NUMERIC, 2) AS TotalRevenue,
    ROUND(AVG(fps.TotalSales)::NUMERIC, 2) AS AvgOrderValue,
    COUNT(fps.FactSalesID) AS NumberOfTransactions,
    -- Add performance ranking
    RANK() OVER (ORDER BY SUM(fps.TotalSales) DESC) AS RevenueRank
FROM FactProductSales fps
         INNER JOIN DimProduct p ON fps.ProductID = p.ProductID
         INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
GROUP BY p.ProductID, p.ProductName, c.CategoryName
ORDER BY TotalRevenue DESC
LIMIT 10;


-- ============================================
-- REPORT 2: Products With Low Stock Levels
-- Purpose: Identify products at risk of stockout
-- Business Value: Prevent lost sales due to inventory shortages
-- ============================================
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.UnitsInStock,
    p.UnitsOnOrder,
    p.ReorderLevel,
    -- Calculate days of inventory remaining (simplified)
    CASE
        WHEN SUM(fps.QuantitySold) > 0 THEN
            ROUND((p.UnitsInStock::NUMERIC / (SUM(fps.QuantitySold)::NUMERIC / 365)), 0)
        ELSE NULL
        END AS EstimatedDaysOfStock,
    -- Flag critical stock levels
    CASE
        WHEN p.UnitsInStock < p.ReorderLevel THEN 'CRITICAL - Below Reorder Level'
        WHEN p.UnitsInStock < 10 THEN 'WARNING - Low Stock'
        ELSE 'OK'
        END AS StockStatus
FROM DimProduct p
         INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
         LEFT JOIN FactProductSales fps ON p.ProductID = fps.ProductID
WHERE p.Discontinued = FALSE
GROUP BY
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.UnitsInStock,
    p.UnitsOnOrder,
    p.ReorderLevel
HAVING p.UnitsInStock < 20  -- Focus on products with less than 20 units
ORDER BY p.UnitsInStock ASC, EstimatedDaysOfStock ASC;


-- ============================================
-- REPORT 3: Sales Trends by Product Category
-- Purpose: Analyze sales performance across categories over time
-- Business Value: Identify seasonal trends and category performance
-- ============================================
SELECT
    c.CategoryName,
    d.Year,
    d.Month,
    d.MonthName,
    d.Quarter,
    SUM(fps.QuantitySold) AS TotalQuantitySold,
    ROUND(SUM(fps.TotalSales)::NUMERIC, 2) AS TotalRevenue,
    ROUND(AVG(fps.TotalSales)::NUMERIC, 2) AS AvgTransactionValue,
    COUNT(DISTINCT fps.ProductID) AS UniqueProductsSold,
    -- Calculate month-over-month growth (simplified)
    ROUND(
            (SUM(fps.TotalSales) / NULLIF(
                            LAG(SUM(fps.TotalSales)) OVER (
                        PARTITION BY c.CategoryName
                        ORDER BY d.Year, d.Month
                        ), 0
                                   ) - 1) * 100, 2
    ) AS MoMGrowthPercent
FROM FactProductSales fps
         INNER JOIN DimProduct p ON fps.ProductID = p.ProductID
         INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
         INNER JOIN DimDate d ON fps.DateID = d.DateID
GROUP BY c.CategoryName, d.Year, d.Month, d.MonthName, d.Quarter
ORDER BY d.Year DESC, d.Month DESC, TotalRevenue DESC;


-- ============================================
-- REPORT 4: Inventory Valuation
-- Purpose: Calculate total value of current inventory by product
-- Business Value: Financial reporting and working capital management
-- ============================================
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.UnitsInStock,
    ROUND(p.UnitPrice::NUMERIC, 2) AS CurrentUnitPrice,
    ROUND((p.UnitsInStock * p.UnitPrice)::NUMERIC, 2) AS InventoryValue,
    p.UnitsOnOrder,
    ROUND((p.UnitsOnOrder * p.UnitPrice)::NUMERIC, 2) AS PendingInventoryValue,
    -- Calculate inventory turnover indicator
    CASE
        WHEN p.UnitsInStock > 50 THEN 'High Inventory'
        WHEN p.UnitsInStock BETWEEN 20 AND 50 THEN 'Normal Inventory'
        WHEN p.UnitsInStock BETWEEN 10 AND 19 THEN 'Low Inventory'
        ELSE 'Critical Inventory'
        END AS InventoryLevel,
    -- Add percentage of total inventory value
    ROUND(
            (p.UnitsInStock * p.UnitPrice) /
            NULLIF((SELECT SUM(UnitsInStock * UnitPrice) FROM DimProduct), 0) * 100,
            2
    ) AS PercentOfTotalInventoryValue
FROM DimProduct p
         INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
WHERE p.Discontinued = FALSE
ORDER BY InventoryValue DESC;


-- ============================================
-- REPORT 5: Supplier Performance Based on Product Sales
-- Purpose: Evaluate supplier contribution through product sales performance
-- Business Value: Identify strategic suppliers and optimize procurement
-- ============================================
SELECT
    s.CompanyName AS SupplierName,
    s.Country AS SupplierCountry,
    COUNT(DISTINCT p.ProductID) AS NumberOfProducts,
    COUNT(DISTINCT fps.FactSalesID) AS NumberOfSalesTransactions,
    SUM(fps.QuantitySold) AS TotalProductsSold,
    ROUND(SUM(fps.TotalSales)::NUMERIC, 2) AS TotalRevenueGenerated,
    ROUND(AVG(fps.TotalSales)::NUMERIC, 2) AS AvgTransactionValue,
    -- Calculate revenue per product
    ROUND(
            SUM(fps.TotalSales) / NULLIF(COUNT(DISTINCT p.ProductID), 0),
            2
    ) AS AvgRevenuePerProduct,
    -- Rank suppliers by performance
    DENSE_RANK() OVER (ORDER BY SUM(fps.TotalSales) DESC) AS RevenueRank,
    -- Categorize supplier importance
    CASE
        WHEN SUM(fps.TotalSales) > 100000 THEN 'Top Tier Supplier'
        WHEN SUM(fps.TotalSales) > 50000 THEN 'Strategic Supplier'
        WHEN SUM(fps.TotalSales) > 20000 THEN 'Regular Supplier'
        ELSE 'Small Supplier'
        END AS SupplierTier
FROM FactProductSales fps
         INNER JOIN DimProduct p ON fps.ProductID = p.ProductID
         INNER JOIN DimSupplier s ON p.SupplierID = s.SupplierID
GROUP BY s.CompanyName, s.Country
ORDER BY TotalRevenueGenerated DESC;


-- ============================================
-- BONUS REPORT: Product Profitability Analysis with Discount Impact
-- Purpose: Analyze how discounts affect product profitability
-- Business Value: Optimize pricing and discount strategies
-- ============================================
SELECT
    p.ProductName,
    c.CategoryName,
    COUNT(fps.FactSalesID) AS TotalTransactions,
    SUM(fps.QuantitySold) AS TotalUnitsSold,
    ROUND(AVG(fps.Discount)::NUMERIC, 2) AS AvgDiscountPercent,
    ROUND(SUM(fps.TotalSales)::NUMERIC, 2) AS ActualRevenue,
    -- Calculate revenue if no discounts were applied
    ROUND(SUM(fps.QuantitySold * p.UnitPrice)::NUMERIC, 2) AS PotentialRevenue,
    ROUND(
            (SUM(fps.QuantitySold * p.UnitPrice) - SUM(fps.TotalSales))::NUMERIC,
            2
    ) AS DiscountImpact,
    -- Calculate discount effectiveness
    ROUND(
            ((SUM(fps.QuantitySold * p.UnitPrice) - SUM(fps.TotalSales)) /
             NULLIF(SUM(fps.QuantitySold * p.UnitPrice), 0) * 100)::NUMERIC,
            2
    ) AS DiscountPercentage
FROM FactProductSales fps
         INNER JOIN DimProduct p ON fps.ProductID = p.ProductID
         INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
GROUP BY p.ProductName, c.CategoryName
HAVING SUM(fps.TotalSales) > 0
ORDER BY DiscountImpact DESC
LIMIT 20;