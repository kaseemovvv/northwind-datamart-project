
-- STEP 3.5: BUSINESS INTELLIGENCE REPORTS - CUSTOMERS DATA MART
-- Purpose: Analytical queries for customer behavior, segmentation, and value analysis


-- ============================================
-- REPORT 1: Customer Sales Overview
-- Purpose: Comprehensive view of customer purchasing behavior
-- Business Value: Identify high-value customers and spending patterns
-- ============================================
SELECT
    c.CustomerID,
    c.CompanyName,
    c.Country,
    c.City,
    SUM(fcs.TotalAmount) AS TotalSpent,
    SUM(fcs.TotalQuantity) AS TotalItemsPurchased,
    SUM(fcs.NumberOfTransactions) AS TransactionCount,
    ROUND(AVG(fcs.AvgOrderValue)::NUMERIC, 2) AS AvgOrderValue,
    ROUND(
            (SUM(fcs.TotalAmount) / NULLIF(SUM(fcs.NumberOfTransactions), 0))::NUMERIC,
            2
    ) AS RevenuePerTransaction,
    -- Calculate customer rank
    DENSE_RANK() OVER (ORDER BY SUM(fcs.TotalAmount) DESC) AS CustomerRank,
    -- Calculate percentage of total revenue
    ROUND(
            (SUM(fcs.TotalAmount) /
             (SELECT SUM(TotalAmount) FROM FactCustomerSales) * 100)::NUMERIC,
            2
    ) AS PercentOfTotalRevenue
FROM FactCustomerSales fcs
         INNER JOIN DimCustomer c ON fcs.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CompanyName, c.Country, c.City
ORDER BY TotalSpent DESC;


-- ============================================
-- REPORT 2: Top 10 Customers by Total Sales
-- Purpose: Identify and highlight top revenue-generating customers
-- Business Value: Focus retention efforts on most valuable customers
-- ============================================
SELECT
    c.CustomerID,
    c.CompanyName,
    c.ContactName,
    c.Country,
    c.City,
    SUM(fcs.TotalAmount) AS TotalSpent,
    SUM(fcs.TotalQuantity) AS TotalItemsPurchased,
    SUM(fcs.NumberOfTransactions) AS TotalOrders,
    ROUND(AVG(fcs.AvgOrderValue)::NUMERIC, 2) AS AvgOrderValue,
    -- Calculate purchase frequency
    CASE
        WHEN SUM(fcs.NumberOfTransactions) > 20 THEN 'Very Frequent'
        WHEN SUM(fcs.NumberOfTransactions) > 10 THEN 'Frequent'
        WHEN SUM(fcs.NumberOfTransactions) > 5 THEN 'Regular'
        ELSE 'Occasional'
        END AS PurchaseFrequency
FROM FactCustomerSales fcs
         INNER JOIN DimCustomer c ON fcs.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CompanyName, c.ContactName, c.Country, c.City
ORDER BY TotalSpent DESC
LIMIT 10;


-- ============================================
-- REPORT 3: Customers by Region
-- Purpose: Analyze customer distribution and spending by geographic region
-- Business Value: Guide regional marketing strategies and resource allocation
-- ============================================
SELECT
    COALESCE(c.Region, 'Unknown') AS Region,
    c.Country,
    COUNT(DISTINCT c.CustomerID) AS NumberOfCustomers,
    SUM(fcs.TotalAmount) AS TotalSpentInRegion,
    ROUND(AVG(fcs.TotalAmount)::NUMERIC, 2) AS AvgSpendPerCustomer,
    SUM(fcs.NumberOfTransactions) AS TotalTransactions,
    ROUND(
            (SUM(fcs.TotalAmount) / NULLIF(COUNT(DISTINCT c.CustomerID), 0))::NUMERIC,
            2
    ) AS RevenuePerCustomer,
    -- Calculate regional contribution
    ROUND(
            (SUM(fcs.TotalAmount) /
             (SELECT SUM(TotalAmount) FROM FactCustomerSales) * 100)::NUMERIC,
            2
    ) AS PercentOfTotalRevenue
FROM FactCustomerSales fcs
         INNER JOIN DimCustomer c ON fcs.CustomerID = c.CustomerID
GROUP BY c.Region, c.Country
ORDER BY TotalSpentInRegion DESC;


-- ============================================
-- REPORT 4: Customer Segmentation Analysis
-- Purpose: Segment customers based on spending for targeted marketing
-- Business Value: Enable personalized marketing campaigns and loyalty programs
-- ============================================
WITH CustomerSpending AS (
    SELECT
        c.CustomerID,
        c.CompanyName,
        c.Country,
        c.ContactName,
        SUM(fcs.TotalAmount) AS TotalSpent,
        SUM(fcs.NumberOfTransactions) AS TotalOrders,
        ROUND(AVG(fcs.AvgOrderValue)::NUMERIC, 2) AS AvgOrderValue
    FROM FactCustomerSales fcs
             INNER JOIN DimCustomer c ON fcs.CustomerID = c.CustomerID
    GROUP BY c.CustomerID, c.CompanyName, c.Country, c.ContactName
)
SELECT
    CustomerID,
    CompanyName,
    Country,
    ContactName,
    TotalSpent,
    TotalOrders,
    AvgOrderValue,
    -- Multi-dimensional segmentation
    CASE
        WHEN TotalSpent > 50000 THEN 'Platinum'
        WHEN TotalSpent > 30000 THEN 'Gold'
        WHEN TotalSpent > 15000 THEN 'Silver'
        WHEN TotalSpent > 5000 THEN 'Bronze'
        ELSE 'Standard'
        END AS SpendingTier,
    CASE
        WHEN TotalOrders > 25 THEN 'Very High Frequency'
        WHEN TotalOrders > 15 THEN 'High Frequency'
        WHEN TotalOrders > 10 THEN 'Medium Frequency'
        WHEN TotalOrders > 5 THEN 'Low Frequency'
        ELSE 'Very Low Frequency'
        END AS OrderFrequencySegment,
    CASE
        WHEN AvgOrderValue > 2000 THEN 'High Value Orders'
        WHEN AvgOrderValue > 1000 THEN 'Medium Value Orders'
        ELSE 'Low Value Orders'
        END AS OrderValueSegment
FROM CustomerSpending
ORDER BY TotalSpent DESC;


-- ============================================
-- REPORT 5: Customer Lifetime Value (CLV) Analysis
-- Purpose: Calculate and analyze customer lifetime value metrics
-- Business Value: Predict future revenue and prioritize customer acquisition costs
-- ============================================
WITH CustomerMetrics AS (
    SELECT
        c.CustomerID,
        c.CompanyName,
        c.Country,
        SUM(fcs.TotalAmount) AS TotalRevenue,
        SUM(fcs.NumberOfTransactions) AS TotalOrders,
        ROUND(AVG(fcs.AvgOrderValue)::NUMERIC, 2) AS AvgOrderValue,
        COUNT(DISTINCT d.Year) AS YearsActive,
        MIN(d.Date) AS FirstPurchaseDate,
        MAX(d.Date) AS LastPurchaseDate,
        MAX(d.Date) - MIN(d.Date) AS CustomerLifespanDays
    FROM FactCustomerSales fcs
             INNER JOIN DimCustomer c ON fcs.CustomerID = c.CustomerID
             INNER JOIN DimDate d ON fcs.DateID = d.DateID
    GROUP BY c.CustomerID, c.CompanyName, c.Country
)
SELECT
    CustomerID,
    CompanyName,
    Country,
    TotalRevenue AS LifetimeValue,
    TotalOrders,
    AvgOrderValue,
    FirstPurchaseDate,
    LastPurchaseDate,
    CustomerLifespanDays,
    YearsActive,
    -- Calculate purchase frequency (orders per year)
    ROUND(
            (TotalOrders::NUMERIC / NULLIF(YearsActive, 0)),
            2
    ) AS OrdersPerYear,
    -- Calculate average revenue per day active
    ROUND(
            (TotalRevenue / NULLIF(CustomerLifespanDays, 0))::NUMERIC,
            2
    ) AS RevenuePerDay,
    -- Customer retention indicator
    CASE
        WHEN CURRENT_DATE - LastPurchaseDate < 90 THEN 'Active'
        WHEN CURRENT_DATE - LastPurchaseDate < 180 THEN 'At Risk'
        ELSE 'Churned'
        END AS CustomerStatus,
    -- Value classification
    CASE
        WHEN TotalRevenue > 50000 THEN 'Very High Value'
        WHEN TotalRevenue > 30000 THEN 'High Value'
        WHEN TotalRevenue > 15000 THEN 'Medium Value'
        ELSE 'Low Value'
        END AS ValueClassification
FROM CustomerMetrics
ORDER BY LifetimeValue DESC;


-- ============================================
-- BONUS REPORT: Customer Purchase Patterns by Time
-- Purpose: Analyze when customers make purchases to optimize engagement
-- Business Value: Schedule promotions and communications at optimal times
-- ============================================
SELECT
    c.Country,
    d.Year,
    d.Quarter,
    d.MonthName,
    COUNT(DISTINCT fcs.CustomerID) AS ActiveCustomers,
    SUM(fcs.TotalAmount) AS TotalRevenue,
    SUM(fcs.NumberOfTransactions) AS TotalOrders,
    ROUND(AVG(fcs.TotalAmount)::NUMERIC, 2) AS AvgRevenuePerCustomer,
    -- Calculate quarter-over-quarter growth
    ROUND(
            ((SUM(fcs.TotalAmount) / NULLIF(
                            LAG(SUM(fcs.TotalAmount)) OVER (
                        PARTITION BY c.Country
                        ORDER BY d.Year, d.Quarter
                        ), 0
                                     ) - 1) * 100)::NUMERIC,
            2
    ) AS QoQGrowthPercent
FROM FactCustomerSales fcs
         INNER JOIN DimCustomer c ON fcs.CustomerID = c.CustomerID
         INNER JOIN DimDate d ON fcs.DateID = d.DateID
GROUP BY c.Country, d.Year, d.Quarter, d.MonthName, d.Month
ORDER BY c.Country, d.Year, d.Month;