-- =====================================================================
--  CIS 3730 - Group Lucario - Restaurant Inventory & Sales Database
--  File   : 01_create.sql  (DDL)
--  Target : MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16)
--  Run in : DBeaver, SQL Editor -> Execute Script (Alt+X)
--
--  Execution order: 00_reset_test_database.sql -> 01_create.sql
--                   -> 02_insert.sql -> 03_queries.sql -> 04_verify.sql
--
--  STATUS OF EACH SECTION
--    [FINAL - Abrar Sarwar]  DISH, TRANSACTION_LINE  (Phase 2, Task 5)
--    [PROVISIONAL]           VENDOR, INGREDIENT, PERISHABLE_INGREDIENT,
--                            DRY_GOOD, RECIPE, TRANSACTION
--        Written by Abrar as test fixtures so the whole database can be
--        built and tested end to end.  Owners of the official versions:
--          Kimberly   -> VENDOR, RECIPE
--          Maximilian -> INGREDIENT, PERISHABLE_INGREDIENT, DRY_GOOD
--          Khoi       -> `TRANSACTION`
--        Each owner pastes their final block over the matching provisional
--        block (see <name>_contribution/README.md and SCHEMA_CONTRACT.md).
--        Table/column names follow the Deliverable 1 proposal exactly.
--
--  PROVISIONAL SCHEMA ADDITION FLAGGED FOR GROUP APPROVAL
--    INGREDIENT.UnitCost  DECIMAL(8,2)  - not in the proposal, but query
--    Q9 ("ingredient cost compared with average ingredient cost") cannot
--    be answered without a cost attribute.  If the group rejects it, drop
--    the column here, in 02_insert.sql, and rewrite Q9.  The ERD and the
--    data dictionary must be updated to match whichever way we decide.
--
--  Naming conventions
--    Tables       : UPPER_SNAKE_CASE, exactly as in the proposal
--    Columns      : PascalCase, exactly as in the proposal
--    Constraints  : <Table>_PK, <Table>_<Ref>_FK, <Table>_<Rule>_CK,
--                   <Table>_<Col>_UQ
--    TRANSACTION is a MySQL keyword, so it is always written `TRANSACTION`.
-- =====================================================================

USE cis3730_lucario;

-- Drop in child-to-parent order so the script can be re-run on its own.
DROP TABLE IF EXISTS TRANSACTION_LINE;
DROP TABLE IF EXISTS RECIPE;
DROP TABLE IF EXISTS `TRANSACTION`;
DROP TABLE IF EXISTS DISH;
DROP TABLE IF EXISTS DRY_GOOD;
DROP TABLE IF EXISTS PERISHABLE_INGREDIENT;
DROP TABLE IF EXISTS INGREDIENT;
DROP TABLE IF EXISTS VENDOR;

-- =====================================================================
--  [PROVISIONAL]  VENDOR  (base entity, no parents)
-- =====================================================================
CREATE TABLE VENDOR (
    VendorID      INT           NOT NULL,
    VendorName    VARCHAR(60)   NOT NULL,
    ContactName   VARCHAR(60)   NULL,
    Phone         VARCHAR(20)   NULL,
    Email         VARCHAR(100)  NULL,
    CONSTRAINT VENDOR_PK           PRIMARY KEY (VendorID),
    CONSTRAINT VENDOR_VendorName_UQ UNIQUE (VendorName)
) ENGINE = InnoDB;

-- =====================================================================
--  [PROVISIONAL]  INGREDIENT  (supertype; FK to VENDOR, mandatory)
-- =====================================================================
CREATE TABLE INGREDIENT (
    IngredientID      INT            NOT NULL,
    IngredientName    VARCHAR(60)    NOT NULL,
    UnitOfMeasure     VARCHAR(15)    NOT NULL,
    CurrentStockQty   DECIMAL(10,3)  NOT NULL DEFAULT 0.000,
    ReorderThreshold  DECIMAL(10,3)  NOT NULL DEFAULT 0.000,
    UnitCost          DECIMAL(8,2)   NOT NULL DEFAULT 0.00,  -- PROVISIONAL (needed by Q9)
    VendorID          INT            NOT NULL,
    CONSTRAINT INGREDIENT_PK              PRIMARY KEY (IngredientID),
    CONSTRAINT INGREDIENT_VENDOR_FK       FOREIGN KEY (VendorID)
        REFERENCES VENDOR (VendorID),
    CONSTRAINT INGREDIENT_Stock_CK        CHECK (CurrentStockQty  >= 0),
    CONSTRAINT INGREDIENT_Threshold_CK    CHECK (ReorderThreshold >= 0),
    CONSTRAINT INGREDIENT_UnitCost_CK     CHECK (UnitCost         >= 0)
) ENGINE = InnoDB;

-- =====================================================================
--  [PROVISIONAL]  PERISHABLE_INGREDIENT  (subtype; shares supertype key)
-- =====================================================================
CREATE TABLE PERISHABLE_INGREDIENT (
    IngredientID         INT           NOT NULL,
    ExpirationDate       DATE          NOT NULL,
    StorageTemperature   DECIMAL(5,1)  NOT NULL,   -- degrees Fahrenheit
    MaximumHoldingDays   INT           NOT NULL,
    CONSTRAINT PERISHABLE_INGREDIENT_PK            PRIMARY KEY (IngredientID),
    CONSTRAINT PERISHABLE_INGREDIENT_INGREDIENT_FK FOREIGN KEY (IngredientID)
        REFERENCES INGREDIENT (IngredientID),
    CONSTRAINT PERISHABLE_INGREDIENT_HoldDays_CK   CHECK (MaximumHoldingDays > 0)
) ENGINE = InnoDB;

-- =====================================================================
--  [PROVISIONAL]  DRY_GOOD  (subtype; shares supertype key)
-- =====================================================================
CREATE TABLE DRY_GOOD (
    IngredientID          INT           NOT NULL,
    PantryAisle           VARCHAR(10)   NOT NULL,
    BulkBagWeightLbs      DECIMAL(7,2)  NULL,
    SupplierPackageSize   VARCHAR(30)   NULL,
    CONSTRAINT DRY_GOOD_PK             PRIMARY KEY (IngredientID),
    CONSTRAINT DRY_GOOD_INGREDIENT_FK  FOREIGN KEY (IngredientID)
        REFERENCES INGREDIENT (IngredientID),
    CONSTRAINT DRY_GOOD_BagWeight_CK   CHECK (BulkBagWeightLbs IS NULL OR BulkBagWeightLbs > 0)
) ENGINE = InnoDB;

-- =====================================================================
--  [FINAL - Abrar Sarwar]  DISH  (base entity, no parents)
--  Attributes exactly as in the proposal: DishID, DishName,
--  MenuCategory, StandardPrice, CostToMake.
-- =====================================================================
CREATE TABLE DISH (
    DishID         INT            NOT NULL,
    DishName       VARCHAR(60)    NOT NULL,
    MenuCategory   VARCHAR(20)    NOT NULL DEFAULT 'Entree',
    StandardPrice  DECIMAL(8,2)   NOT NULL,              -- money: DECIMAL, never FLOAT
    CostToMake     DECIMAL(8,2)   NOT NULL DEFAULT 0.00,
    CONSTRAINT DISH_PK              PRIMARY KEY (DishID),
    CONSTRAINT DISH_DishName_UQ     UNIQUE (DishName),
    CONSTRAINT DISH_Category_CK     CHECK (MenuCategory IN
        ('Appetizer', 'Entree', 'Side', 'Dessert', 'Beverage')),
    CONSTRAINT DISH_Price_CK        CHECK (StandardPrice > 0),
    CONSTRAINT DISH_Cost_CK         CHECK (CostToMake >= 0 AND CostToMake <= StandardPrice)
) ENGINE = InnoDB;

-- =====================================================================
--  [PROVISIONAL]  RECIPE  (associative: DISH M:N INGREDIENT)
-- =====================================================================
CREATE TABLE RECIPE (
    DishID            INT           NOT NULL,
    IngredientID      INT           NOT NULL,
    QuantityRequired  DECIMAL(8,3)  NOT NULL,   -- in the ingredient's UnitOfMeasure
    CONSTRAINT RECIPE_PK             PRIMARY KEY (DishID, IngredientID),
    CONSTRAINT RECIPE_DISH_FK        FOREIGN KEY (DishID)
        REFERENCES DISH (DishID),
    CONSTRAINT RECIPE_INGREDIENT_FK  FOREIGN KEY (IngredientID)
        REFERENCES INGREDIENT (IngredientID),
    CONSTRAINT RECIPE_Qty_CK         CHECK (QuantityRequired > 0)
) ENGINE = InnoDB;

-- =====================================================================
--  [PROVISIONAL]  `TRANSACTION`  (base entity; POS ticket header)
--  TRANSACTION is a MySQL keyword -> always backticked.
-- =====================================================================
CREATE TABLE `TRANSACTION` (
    TransactionID        INT            NOT NULL,
    TransactionDateTime  DATETIME       NOT NULL,
    TotalAmount          DECIMAL(10,2)  NOT NULL,
    PaymentType          VARCHAR(10)    NOT NULL DEFAULT 'Credit',
    CONSTRAINT TRANSACTION_PK          PRIMARY KEY (TransactionID),
    CONSTRAINT TRANSACTION_Total_CK    CHECK (TotalAmount >= 0),
    CONSTRAINT TRANSACTION_PayType_CK  CHECK (PaymentType IN
        ('Cash', 'Credit', 'Debit', 'Mobile'))
) ENGINE = InnoDB;

-- =====================================================================
--  [FINAL - Abrar Sarwar]  TRANSACTION_LINE
--  (associative: `TRANSACTION` M:N DISH; one line per dish per ticket)
--  Attributes exactly as in the proposal: TransactionID, DishID,
--  QuantitySold, LineSubtotal.
--  FK data types (INT) match the referenced primary keys exactly.
-- =====================================================================
CREATE TABLE TRANSACTION_LINE (
    TransactionID  INT            NOT NULL,
    DishID         INT            NOT NULL,
    QuantitySold   INT            NOT NULL DEFAULT 1,
    LineSubtotal   DECIMAL(10,2)  NOT NULL,
    CONSTRAINT TRANSACTION_LINE_PK             PRIMARY KEY (TransactionID, DishID),
    CONSTRAINT TRANSACTION_LINE_TRANSACTION_FK FOREIGN KEY (TransactionID)
        REFERENCES `TRANSACTION` (TransactionID),
    CONSTRAINT TRANSACTION_LINE_DISH_FK        FOREIGN KEY (DishID)
        REFERENCES DISH (DishID),
    CONSTRAINT TRANSACTION_LINE_Qty_CK         CHECK (QuantitySold > 0),
    CONSTRAINT TRANSACTION_LINE_Subtotal_CK    CHECK (LineSubtotal > 0)
) ENGINE = InnoDB;

-- =====================================================================
--  WHAT SQL ENFORCES vs. WHAT NEEDS APPLICATION LOGIC
--  Enforced by the DDL above:
--    * Every INGREDIENT has exactly one VENDOR (NOT NULL FK).
--    * A subtype row cannot exist without its supertype row (FK + shared PK).
--    * An ingredient appears at most once in each subtype (PK on IngredientID).
--    * A dish appears at most once per ticket (composite PK on TRANSACTION_LINE).
--    * All CHECK rules on prices, costs, quantities, categories, payment types.
--  NOT enforced by SQL (documented in 04_verify.sql and the report):
--    * Total/complete specialization: every INGREDIENT must be in exactly one
--      subtype.  MySQL cannot stop an ingredient from being in zero or both
--      subtype tables; the insert data is built to satisfy it and
--      04_verify.sql checks it.
--    * Mandatory participation: every `TRANSACTION` must have >= 1 line and
--      every DISH must have >= 1 RECIPE row.  A row cannot reference its
--      children at insert time, so this is a data-load / application rule.
--    * LineSubtotal = QuantitySold * StandardPrice and
--      TotalAmount = SUM(LineSubtotal) are derived values stored for POS
--      auditability; they are checked by 04_verify.sql, not by a constraint.
-- =====================================================================
