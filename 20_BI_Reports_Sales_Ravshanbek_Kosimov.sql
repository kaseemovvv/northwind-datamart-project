
-- STEP 4.5: BUSINESS INTELLIGENCE REPORTS - SALES DATA MART
-- Purpose: Comprehensive analytical queries for sales performance across all dimensions


-- ============================================
-- REPORT 1: Aggregate Sales by Month and Category
-- Purpose: Analyze sales performance by time period and product category
-- Business Value: Identify seasonal trends and category performance
-- ============================================
SELECT
    d.Year,
    d.Month,
    d.MonthName,
    d.Quarter,
    c.CategoryName,
    SUM(fs.TotalAmount) AS TotalSales,
    SUM(fs.QuantitySold) AS TotalUnitsSold,
    COUNT(fs.FactSalesID) AS NumberOfTransactions,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS AvgTransactionValue,
    -- Calculate percentage of monthly total
    ROUND(
            (SUM(fs.TotalAmount) /
             SUM(SUM(fs.TotalAmount)) OVER (PARTITION BY d.Year, d.Month) * 100)::NUMERIC,
            2
    ) AS PercentOfMonthlyTotal,
    -- Month-over-month growth by category
    ROUND(
            ((SUM(fs.TotalAmount) / NULLIF(
                            LAG(SUM(fs.TotalAmount)) OVER (
                        PARTITION BY c.CategoryName
                        ORDER BY d.Year, d.Month
                        ), 0
                                    ) - 1) * 100)::NUMERIC,
            2
    ) AS MoMGrowthPercent
FROM FactSales fs
         INNER JOIN DimDate d ON fs.DateID = d.DateID
         INNER JOIN DimCategory c ON fs.CategoryID = c.CategoryID
GROUP BY d.Year, d.Month, d.MonthName, d.Quarter, c.CategoryName
ORDER BY d.Year DESC, d.Month DESC, TotalSales DESC;


-- ============================================
-- REPORT 2: Top-Selling Products per Quarter
-- Purpose: Identify best-performing products by quarter
-- Business Value: Focus inventory and marketing on top performers
-- ============================================
WITH QuarterlyProductSales AS (
    SELECT
        d.Year,
        d.Quarter,
        d.QuarterName,
        p.ProductID,
        p.ProductName,
        c.CategoryName,
        SUM(fs.QuantitySold) AS TotalQuantitySold,
        SUM(fs.TotalAmount) AS TotalRevenue,
        ROW_NUMBER() OVER (
            PARTITION BY d.Year, d.Quarter
            ORDER BY SUM(fs.QuantitySold) DESC
            ) AS ProductRank
    FROM FactSales fs
             INNER JOIN DimDate d ON fs.DateID = d.DateID
             INNER JOIN DimProduct p ON fs.ProductID = p.ProductID
             INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
    GROUP BY d.Year, d.Quarter, d.QuarterName, p.ProductID, p.ProductName, c.CategoryName
)
SELECT
    Year,
    Quarter,
    QuarterName,
    ProductName,
    CategoryName,
    TotalQuantitySold,
    ROUND(TotalRevenue::NUMERIC, 2) AS TotalRevenue,
    ProductRank
FROM QuarterlyProductSales
WHERE ProductRank <= 10  -- Top 10 per quarter
ORDER BY Year DESC, Quarter DESC, ProductRank;


-- ============================================
-- REPORT 3: Sales Performance by Employee
-- Purpose: Evaluate individual employee sales performance
-- Business Value: Identify top performers and training needs
-- ============================================
SELECT
    e.EmployeeID,
    e.FullName,
    e.Title,
    e.City AS EmployeeCity,
    e.Country AS EmployeeCountry,
    COUNT(fs.FactSalesID) AS NumberOfSales,
    SUM(fs.QuantitySold) AS TotalUnitsSold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS TotalSales,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS AvgSaleAmount,
    COUNT(DISTINCT fs.CustomerID) AS UniqueCustomers,
    COUNT(DISTINCT fs.ProductID) AS UniqueProductsSold,
    -- Calculate performance rank
    DENSE_RANK() OVER (ORDER BY SUM(fs.TotalAmount) DESC) AS SalesRank,
    -- Calculate percentage of total company sales
    ROUND(
            (SUM(fs.TotalAmount) /
             (SELECT SUM(TotalAmount) FROM FactSales) * 100)::NUMERIC,
            2
    ) AS PercentOfTotalSales,
    -- Performance tier
    CASE
        WHEN SUM(fs.TotalAmount) > 200000 THEN 'Top Performer'
        WHEN SUM(fs.TotalAmount) > 100000 THEN 'High Performer'
        WHEN SUM(fs.TotalAmount) > 50000 THEN 'Good Performer'
        ELSE 'Needs Improvement'
        END AS PerformanceTier
FROM FactSales fs
         INNER JOIN DimEmployee e ON fs.EmployeeID = e.EmployeeID
GROUP BY e.EmployeeID, e.FullName, e.Title, e.City, e.Country
ORDER BY TotalSales DESC;


-- ============================================
-- REPORT 4: Customer Sales Overview with RFM Analysis
-- Purpose: Comprehensive customer analysis with Recency, Frequency, Monetary metrics
-- Business Value: Customer segmentation for targeted marketing
-- ============================================
WITH CustomerRFM AS (
    SELECT
        cu.CustomerID,
        cu.CompanyName,
        cu.Country,
        cu.City,
        SUM(fs.TotalAmount) AS TotalSpent,
        COUNT(DISTINCT fs.FactSalesID) AS TransactionsCount,
        COUNT(DISTINCT fs.ProductID) AS UniqueProductsPurchased,
        MAX(d.Date) AS LastPurchaseDate,
        CURRENT_DATE - MAX(d.Date) AS DaysSinceLastPurchase,
        ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS AvgTransactionValue
    FROM FactSales fs
             INNER JOIN DimCustomer cu ON fs.CustomerID = cu.CustomerID
             INNER JOIN DimDate d ON fs.DateID = d.DateID
    GROUP BY cu.CustomerID, cu.CompanyName, cu.Country, cu.City
)
SELECT
    CustomerID,
    CompanyName,
    Country,
    City,
    TotalSpent,
    TransactionsCount,
    UniqueProductsPurchased,
    LastPurchaseDate,
    DaysSinceLastPurchase,
    AvgTransactionValue,
    -- RFM Segmentation
    CASE
        WHEN DaysSinceLastPurchase <= 30 THEN 'Very Recent'
        WHEN DaysSinceLastPurchase <= 90 THEN 'Recent'
        WHEN DaysSinceLastPurchase <= 180 THEN 'Moderate'
        ELSE 'At Risk'
        END AS RecencySegment,
    CASE
        WHEN TransactionsCount > 20 THEN 'Very Frequent'
        WHEN TransactionsCount > 10 THEN 'Frequent'
        WHEN TransactionsCount > 5 THEN 'Regular'
        ELSE 'Occasional'
        END AS FrequencySegment,
    CASE
        WHEN TotalSpent > 50000 THEN 'Platinum'
        WHEN TotalSpent > 30000 THEN 'Gold'
        WHEN TotalSpent > 15000 THEN 'Silver'
        ELSE 'Bronze'
        END AS MonetarySegment
FROM CustomerRFM
ORDER BY TotalSpent DESC;


-- ============================================
-- REPORT 5: Monthly Sales Growth Rate with Trend Analysis
-- Purpose: Calculate and visualize sales growth trends over time
-- Business Value: Forecast future performance and identify growth patterns
-- ============================================
WITH MonthlySales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        SUM(fs.TotalAmount) AS TotalSales,
        SUM(fs.QuantitySold) AS TotalUnits,
        COUNT(DISTINCT fs.CustomerID) AS ActiveCustomers,
        COUNT(fs.FactSalesID) AS TotalTransactions
    FROM FactSales fs
             INNER JOIN DimDate d ON fs.DateID = d.DateID
    GROUP BY d.Year, d.Month, d.MonthName
),
     MonthlyGrowth AS (
         SELECT
             Year,
             Month,
             MonthName,
             TotalSales,
             TotalUnits,
             ActiveCustomers,
             TotalTransactions,
             LAG(TotalSales) OVER (ORDER BY Year, Month) AS PreviousMonthSales,
             ROUND(
                     ((TotalSales - LAG(TotalSales) OVER (ORDER BY Year, Month)) /
                      NULLIF(LAG(TotalSales) OVER (ORDER BY Year, Month), 0) * 100)::NUMERIC,
                     2
             ) AS GrowthRate,
             -- Moving average (3-month)
             ROUND(
                             AVG(TotalSales) OVER (
                         ORDER BY Year, Month
                         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
                         )::NUMERIC,
                             2
             ) AS ThreeMonthMovingAvg
         FROM MonthlySales
     )
SELECT
    Year,
    Month,
    MonthName,
    ROUND(TotalSales::NUMERIC, 2) AS TotalSales,
    TotalUnits,
    ActiveCustomers,
    TotalTransactions,
    ROUND(PreviousMonthSales::NUMERIC, 2) AS PreviousMonthSales,
    GrowthRate AS MoMGrowthPercent,
    ThreeMonthMovingAvg,
    CASE
        WHEN GrowthRate > 10 THEN 'Strong Growth'
        WHEN GrowthRate > 5 THEN 'Moderate Growth'
        WHEN GrowthRate > 0 THEN 'Slight Growth'
        WHEN GrowthRate > -5 THEN 'Slight Decline'
        ELSE 'Significant Decline'
        END AS GrowthTrend
FROM MonthlyGrowth
ORDER BY Year DESC, Month DESC;


-- ============================================
-- BONUS REPORT 1: Product Performance with Profitability Analysis
-- Purpose: Analyze product profitability including discount impact
-- Business Value: Optimize product mix and pricing strategies
-- ============================================
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    s.CompanyName AS SupplierName,
    COUNT(fs.FactSalesID) AS TotalTransactions,
    SUM(fs.QuantitySold) AS TotalUnitsSold,
    ROUND(AVG(fs.UnitPrice)::NUMERIC, 2) AS AvgSellingPrice,
    ROUND(AVG(fs.Discount * 100)::NUMERIC, 2) AS AvgDiscountPercent,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS TotalRevenue,
    ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS TotalTaxCollected,
    -- Calculate potential revenue without discounts
    ROUND(SUM(fs.QuantitySold * fs.UnitPrice)::NUMERIC, 2) AS PotentialRevenue,
    ROUND(
            (SUM(fs.QuantitySold * fs.UnitPrice) - SUM(fs.TotalAmount))::NUMERIC,
            2
    ) AS DiscountImpact,
    -- Performance indicators
    RANK() OVER (ORDER BY SUM(fs.TotalAmount) DESC) AS RevenueRank,
    ROUND(
            (SUM(fs.TotalAmount) /
             (SELECT SUM(TotalAmount) FROM FactSales) * 100)::NUMERIC,
            2
    ) AS PercentOfTotalRevenue
FROM FactSales fs
         INNER JOIN DimProduct p ON fs.ProductID = p.ProductID
         INNER JOIN DimCategory c ON p.CategoryID = c.CategoryID
         INNER JOIN DimSupplier s ON fs.SupplierID = s.SupplierID
GROUP BY p.ProductID, p.ProductName, c.CategoryName, s.CompanyName
ORDER BY TotalRevenue DESC
LIMIT 30;


-- ============================================
-- BONUS REPORT 2: Geographic Sales Analysis by Country
-- Purpose: Analyze sales performance across different geographic markets
-- Business Value: Guide international expansion and market strategies
-- ============================================
SELECT
    cu.Country,
    COUNT(DISTINCT cu.CustomerID) AS NumberOfCustomers,
    COUNT(fs.FactSalesID) AS TotalTransactions,
    SUM(fs.QuantitySold) AS TotalUnitsSold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS TotalRevenue,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS AvgTransactionValue,
    COUNT(DISTINCT fs.ProductID) AS UniqueProductsSold,
    COUNT(DISTINCT fs.CategoryID) AS CategoriesSold,
    -- Calculate market share
    ROUND(
            (SUM(fs.TotalAmount) /
             (SELECT SUM(TotalAmount) FROM FactSales) * 100)::NUMERIC,
            2
    ) AS MarketSharePercent,
    -- Calculate revenue per customer
    ROUND(
            (SUM(fs.TotalAmount) / COUNT(DISTINCT cu.CustomerID))::NUMERIC,
            2
    ) AS RevenuePerCustomer,
    -- Market classification
    CASE
        WHEN SUM(fs.TotalAmount) > 100000 THEN 'Strategic Market'
        WHEN SUM(fs.TotalAmount) > 50000 THEN 'Major Market'
        WHEN SUM(fs.TotalAmount) > 20000 THEN 'Growth Market'
        ELSE 'Emerging Market'
        END AS MarketTier
FROM FactSales fs
         INNER JOIN DimCustomer cu ON fs.CustomerID = cu.CustomerID
GROUP BY cu.Country
ORDER BY TotalRevenue DESC;