
-- STEP 2.3: FACT TABLE - FactProductSales
-- Purpose: Create fact table for product sales metrics
-- This table stores measurable sales transactions by product and date


-- Fact table for product sales with foreign keys to dimensions
CREATE TABLE IF NOT EXISTS FactProductSales (
                                                FactSalesID SERIAL PRIMARY KEY,
                                                DateID INT NOT NULL,
                                                ProductID INT NOT NULL,
                                                QuantitySold INT NOT NULL,
                                                TotalSales DECIMAL(10, 2) NOT NULL,
                                                Discount DECIMAL(5, 2) DEFAULT 0,

    -- Foreign key constraints for referential integrity
                                                CONSTRAINT fk_factproductsales_date
                                                    FOREIGN KEY (DateID)
                                                        REFERENCES DimDate(DateID)
                                                        ON DELETE CASCADE
                                                        ON UPDATE CASCADE,

                                                CONSTRAINT fk_factproductsales_product
                                                    FOREIGN KEY (ProductID)
                                                        REFERENCES DimProduct(ProductID)
                                                        ON DELETE CASCADE
                                                        ON UPDATE CASCADE
);

-- Create composite index for common query patterns
CREATE INDEX IF NOT EXISTS idx_factproductsales_date_product
    ON FactProductSales(DateID, ProductID);

-- Create individual indexes for filtering
CREATE INDEX IF NOT EXISTS idx_factproductsales_productid
    ON FactProductSales(ProductID);

CREATE INDEX IF NOT EXISTS idx_factproductsales_dateid
    ON FactProductSales(DateID);

-- Add table and column comments
COMMENT ON TABLE FactProductSales IS 'Fact table storing product sales transactions for performance analysis';
COMMENT ON COLUMN FactProductSales.QuantitySold IS 'Number of units sold in the transaction';
COMMENT ON COLUMN FactProductSales.TotalSales IS 'Total revenue from the sale after discounts';
COMMENT ON COLUMN FactProductSales.Discount IS 'Discount percentage applied to the sale';

-- Verifying table created successfully
SELECT
    'FactProductSales' AS TableName,
    COUNT(*) AS CurrentRecordCount
FROM FactProductSales;