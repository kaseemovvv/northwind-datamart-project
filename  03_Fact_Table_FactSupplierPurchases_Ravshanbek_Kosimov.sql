
-- STEP 1.3: FACT TABLE - FactSupplierPurchases
-- Purpose: Create fact table to store supplier purchase metrics
-- This table contains measurable facts about transactions with suppliers

-- Fact table for supplier purchases with aggregated metrics
CREATE TABLE IF NOT EXISTS FactSupplierPurchases (
                                                     PurchaseID SERIAL PRIMARY KEY,
                                                     SupplierID INT NOT NULL,
                                                     TotalPurchaseAmount DECIMAL(12, 2) NOT NULL,
                                                     PurchaseDate DATE NOT NULL,
                                                     NumberOfProducts INT NOT NULL,

    -- Foreign key constraint to maintain referential integrity
                                                     CONSTRAINT fk_supplier
                                                         FOREIGN KEY (SupplierID)
                                                             REFERENCES DimSupplier(SupplierID)
                                                             ON DELETE CASCADE
                                                             ON UPDATE CASCADE
);

-- Create index on SupplierID for faster joins
CREATE INDEX IF NOT EXISTS idx_factsupplierpurchases_supplierid
    ON FactSupplierPurchases(SupplierID);

-- Create index on PurchaseDate for time-based queries
CREATE INDEX IF NOT EXISTS idx_factsupplierpurchases_purchasedate
    ON FactSupplierPurchases(PurchaseDate);

-- Adding table comment for documentation
COMMENT ON TABLE FactSupplierPurchases IS 'Fact table storing aggregated purchase transactions by supplier for performance analysis';

-- Adding column comments for clarity
COMMENT ON COLUMN FactSupplierPurchases.PurchaseID IS 'Unique identifier for each purchase record';
COMMENT ON COLUMN FactSupplierPurchases.SupplierID IS 'Foreign key to DimSupplier dimension';
COMMENT ON COLUMN FactSupplierPurchases.TotalPurchaseAmount IS 'Total monetary value of purchases';
COMMENT ON COLUMN FactSupplierPurchases.NumberOfProducts IS 'Count of distinct products in the purchase';