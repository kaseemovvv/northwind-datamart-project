
-- STEP 3.3: FACT TABLE - FactCustomerSales
-- Purpose: Create fact table for customer sales transactions
-- This table tracks customer purchase behavior and spending patterns


-- Fact table for customer sales with aggregated metrics
CREATE TABLE IF NOT EXISTS FactCustomerSales (
                                                 FactCustomerSalesID SERIAL PRIMARY KEY,
                                                 DateID INT NOT NULL,
                                                 CustomerID VARCHAR(5) NOT NULL,
                                                 TotalAmount DECIMAL(12, 2) NOT NULL,
                                                 TotalQuantity INT NOT NULL,
                                                 NumberOfTransactions INT NOT NULL,
                                                 AvgOrderValue DECIMAL(10, 2),

    -- Foreign key constraints for referential integrity
                                                 CONSTRAINT fk_factcustomersales_date
                                                     FOREIGN KEY (DateID)
                                                         REFERENCES DimDate(DateID)
                                                         ON DELETE CASCADE
                                                         ON UPDATE CASCADE,

                                                 CONSTRAINT fk_factcustomersales_customer
                                                     FOREIGN KEY (CustomerID)
                                                         REFERENCES DimCustomer(CustomerID)
                                                         ON DELETE CASCADE
                                                         ON UPDATE CASCADE
);

-- Create composite index for optimal query performance
CREATE INDEX IF NOT EXISTS idx_factcustomersales_date_customer
    ON FactCustomerSales(DateID, CustomerID);

-- Create individual indexes for filtering
CREATE INDEX IF NOT EXISTS idx_factcustomersales_customerid
    ON FactCustomerSales(CustomerID);

CREATE INDEX IF NOT EXISTS idx_factcustomersales_dateid
    ON FactCustomerSales(DateID);

-- Create index for amount-based queries
CREATE INDEX IF NOT EXISTS idx_factcustomersales_totalamount
    ON FactCustomerSales(TotalAmount DESC);

-- Add comprehensive documentation
COMMENT ON TABLE FactCustomerSales IS 'Fact table storing customer sales transactions for behavioral and value analysis';
COMMENT ON COLUMN FactCustomerSales.TotalAmount IS 'Total revenue from customer after discounts';
COMMENT ON COLUMN FactCustomerSales.TotalQuantity IS 'Total units purchased by customer';
COMMENT ON COLUMN FactCustomerSales.NumberOfTransactions IS 'Count of distinct orders by customer';
COMMENT ON COLUMN FactCustomerSales.AvgOrderValue IS 'Average order value for the customer';

-- Verify table created
SELECT 'FactCustomerSales' AS TableName, COUNT(*) AS CurrentRecordCount
FROM FactCustomerSales;