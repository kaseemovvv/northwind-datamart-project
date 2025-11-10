
-- STEP 4.3: FACT TABLE - FactSales
-- Purpose: Create comprehensive fact table for sales transactions
-- This is the central fact table connecting all business dimensions


-- Main fact table for sales with all dimension relationships
CREATE TABLE IF NOT EXISTS FactSales (
                                         FactSalesID SERIAL PRIMARY KEY,
                                         DateID INT NOT NULL,
                                         CustomerID VARCHAR(5) NOT NULL,
                                         ProductID INT NOT NULL,
                                         EmployeeID INT,
                                         CategoryID INT NOT NULL,
                                         ShipperID INT,
                                         SupplierID INT NOT NULL,
                                         QuantitySold INT NOT NULL,
                                         UnitPrice DECIMAL(10, 2) NOT NULL,
                                         Discount DECIMAL(5, 4) NOT NULL DEFAULT 0,
                                         TotalAmount DECIMAL(12, 2) NOT NULL,
                                         TaxAmount DECIMAL(10, 2),

    -- Foreign key constraints for referential integrity
                                         CONSTRAINT fk_factsales_date
                                             FOREIGN KEY (DateID)
                                                 REFERENCES DimDate(DateID)
                                                 ON DELETE CASCADE
                                                 ON UPDATE CASCADE,

                                         CONSTRAINT fk_factsales_customer
                                             FOREIGN KEY (CustomerID)
                                                 REFERENCES DimCustomer(CustomerID)
                                                 ON DELETE CASCADE
                                                 ON UPDATE CASCADE,

                                         CONSTRAINT fk_factsales_product
                                             FOREIGN KEY (ProductID)
                                                 REFERENCES DimProduct(ProductID)
                                                 ON DELETE CASCADE
                                                 ON UPDATE CASCADE,

                                         CONSTRAINT fk_factsales_employee
                                             FOREIGN KEY (EmployeeID)
                                                 REFERENCES DimEmployee(EmployeeID)
                                                 ON DELETE SET NULL
                                                 ON UPDATE CASCADE,

                                         CONSTRAINT fk_factsales_category
                                             FOREIGN KEY (CategoryID)
                                                 REFERENCES DimCategory(CategoryID)
                                                 ON DELETE CASCADE
                                                 ON UPDATE CASCADE,

                                         CONSTRAINT fk_factsales_shipper
                                             FOREIGN KEY (ShipperID)
                                                 REFERENCES DimShipper(ShipperID)
                                                 ON DELETE SET NULL
                                                 ON UPDATE CASCADE,

                                         CONSTRAINT fk_factsales_supplier
                                             FOREIGN KEY (SupplierID)
                                                 REFERENCES DimSupplier(SupplierID)
                                                 ON DELETE CASCADE
                                                 ON UPDATE CASCADE,

    -- Business rule constraints
                                         CONSTRAINT chk_quantity_positive CHECK (QuantitySold > 0),
                                         CONSTRAINT chk_unitprice_positive CHECK (UnitPrice > 0),
                                         CONSTRAINT chk_discount_valid CHECK (Discount >= 0 AND Discount <= 1)
);

-- Create comprehensive indexes for optimal query performance
CREATE INDEX IF NOT EXISTS idx_factsales_dateid ON FactSales(DateID);
CREATE INDEX IF NOT EXISTS idx_factsales_customerid ON FactSales(CustomerID);
CREATE INDEX IF NOT EXISTS idx_factsales_productid ON FactSales(ProductID);
CREATE INDEX IF NOT EXISTS idx_factsales_employeeid ON FactSales(EmployeeID);
CREATE INDEX IF NOT EXISTS idx_factsales_categoryid ON FactSales(CategoryID);
CREATE INDEX IF NOT EXISTS idx_factsales_supplierid ON FactSales(SupplierID);

-- Composite indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_factsales_date_customer
    ON FactSales(DateID, CustomerID);
CREATE INDEX IF NOT EXISTS idx_factsales_date_product
    ON FactSales(DateID, ProductID);
CREATE INDEX IF NOT EXISTS idx_factsales_product_customer
    ON FactSales(ProductID, CustomerID);

-- Index for amount-based queries
CREATE INDEX IF NOT EXISTS idx_factsales_totalamount
    ON FactSales(TotalAmount DESC);

-- Add comprehensive documentation
COMMENT ON TABLE FactSales IS 'Central fact table storing all sales transactions with links to all business dimensions';
COMMENT ON COLUMN FactSales.QuantitySold IS 'Number of units sold in the transaction';
COMMENT ON COLUMN FactSales.UnitPrice IS 'Price per unit at time of sale';
COMMENT ON COLUMN FactSales.Discount IS 'Discount rate applied (0-1 range)';
COMMENT ON COLUMN FactSales.TotalAmount IS 'Total revenue after discount';
COMMENT ON COLUMN FactSales.TaxAmount IS 'Tax amount calculated on the sale';

-- Verify table created
SELECT 'FactSales' AS TableName, COUNT(*) AS CurrentRecordCount
FROM FactSales;