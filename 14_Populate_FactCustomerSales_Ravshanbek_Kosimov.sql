
-- STEP 3.4: POPULATE FactCustomerSales
-- Purpose: Load customer sales data from staging into fact table
-- Aggregates sales by customer and date with discount calculations


-- Insert aggregated customer sales data
INSERT INTO FactCustomerSales (
    DateID,
    CustomerID,
    TotalAmount,
    TotalQuantity,
    NumberOfTransactions,
    AvgOrderValue
)
SELECT
    d.DateID,
    c.CustomerID,
    ROUND(
            SUM(od.UnitPrice * od.Quantity * (1 - od.Discount))::NUMERIC,
            2
    ) AS TotalAmount,
    SUM(od.Quantity) AS TotalQuantity,
    COUNT(DISTINCT o.OrderID) AS NumberOfTransactions,
    ROUND(
            AVG(od.UnitPrice * od.Quantity * (1 - od.Discount))::NUMERIC,
            2
    ) AS AvgOrderValue
FROM staging_orders o
         INNER JOIN staging_order_details od ON o.OrderID = od.OrderID
         INNER JOIN DimDate d ON d.Date = o.OrderDate
         INNER JOIN DimCustomer c ON c.CustomerID = o.CustomerID
WHERE
    o.OrderDate IS NOT NULL
  AND od.Quantity > 0
  AND od.UnitPrice > 0
GROUP BY
    d.DateID,
    c.CustomerID
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) > 0;

-- Comprehensive verification with business metrics
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    COUNT(DISTINCT DateID) AS UniqueDates,
    SUM(TotalQuantity) AS TotalUnitsSold,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS TotalRevenue,
    ROUND(AVG(TotalAmount)::NUMERIC, 2) AS AvgRevenuePerRecord,
    ROUND(AVG(AvgOrderValue)::NUMERIC, 2) AS OverallAvgOrderValue,
    SUM(NumberOfTransactions) AS TotalTransactions
FROM FactCustomerSales;

-- Data quality check: Identify customers without sales
SELECT
    'Customers without sales' AS CheckType,
    COUNT(*) AS Count
FROM DimCustomer c
         LEFT JOIN FactCustomerSales fcs ON c.CustomerID = fcs.CustomerID
WHERE fcs.CustomerID IS NULL;