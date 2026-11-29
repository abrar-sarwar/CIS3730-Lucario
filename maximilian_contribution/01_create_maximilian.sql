-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 01_create_maximilian.sql
--  Author : Maximilian Shenise  (Task 5 - DDL for INGREDIENT,
--           PERISHABLE_INGREDIENT, DRY_GOOD)
--  Target : MySQL 8.0.16+
--  Status : TEMPLATE - replace every TODO, then paste the three blocks over
--           the matching [PROVISIONAL] blocks in integration/01_create.sql.
--  Rules  : SCHEMA_CONTRACT.md  (names, types, constraint naming, order)
--  Order  : these three tables come right after VENDOR (they reference it)
--           and before DISH / RECIPE.
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  INGREDIENT  (supertype; every ingredient has exactly one vendor)
-- ---------------------------------------------------------------------
CREATE TABLE INGREDIENT (
    IngredientID      INT            NOT NULL,
    IngredientName    VARCHAR(60)    NOT NULL,
    UnitOfMeasure     VARCHAR(15)    NOT NULL,
    CurrentStockQty   DECIMAL(10,3)  NOT NULL DEFAULT 0.000,
    ReorderThreshold  DECIMAL(10,3)  NOT NULL DEFAULT 0.000,
    -- TODO (Decision 1, agree with Kimberly): keep or remove UnitCost.
    -- UnitCost       DECIMAL(8,2)   NOT NULL DEFAULT 0.00,
    VendorID          INT            NOT NULL,
    CONSTRAINT INGREDIENT_PK            PRIMARY KEY (IngredientID),
    CONSTRAINT INGREDIENT_VENDOR_FK     FOREIGN KEY (VendorID)
        REFERENCES VENDOR (VendorID),
    -- TODO: CHECK constraints - stock and threshold cannot be negative
    CONSTRAINT INGREDIENT_Stock_CK      CHECK (/* TODO */ CurrentStockQty >= 0),
    CONSTRAINT INGREDIENT_Threshold_CK  CHECK (/* TODO */ ReorderThreshold >= 0)
    -- TODO: if UnitCost is kept, add INGREDIENT_UnitCost_CK CHECK (UnitCost >= 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
--  PERISHABLE_INGREDIENT  (subtype: shares the supertype key)
--  IngredientID is BOTH the primary key and a foreign key to INGREDIENT.
-- ---------------------------------------------------------------------
CREATE TABLE PERISHABLE_INGREDIENT (
    IngredientID         INT           NOT NULL,
    ExpirationDate       DATE          NOT NULL,
    StorageTemperature   DECIMAL(5,1)  NOT NULL,   -- degrees F
    MaximumHoldingDays   INT           NOT NULL,
    CONSTRAINT PERISHABLE_INGREDIENT_PK            PRIMARY KEY (IngredientID),
    CONSTRAINT PERISHABLE_INGREDIENT_INGREDIENT_FK FOREIGN KEY (IngredientID)
        REFERENCES INGREDIENT (IngredientID),
    -- TODO: a holding period must be positive
    CONSTRAINT PERISHABLE_INGREDIENT_HoldDays_CK   CHECK (/* TODO */ MaximumHoldingDays > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
--  DRY_GOOD  (subtype: shares the supertype key)
-- ---------------------------------------------------------------------
CREATE TABLE DRY_GOOD (
    IngredientID          INT           NOT NULL,
    PantryAisle           VARCHAR(10)   NOT NULL,
    BulkBagWeightLbs      DECIMAL(7,2)  NULL,
    SupplierPackageSize   VARCHAR(30)   NULL,
    CONSTRAINT DRY_GOOD_PK             PRIMARY KEY (IngredientID),
    CONSTRAINT DRY_GOOD_INGREDIENT_FK  FOREIGN KEY (IngredientID)
        REFERENCES INGREDIENT (IngredientID),
    -- TODO: weight, when given, must be positive (NULL allowed)
    CONSTRAINT DRY_GOOD_BagWeight_CK   CHECK (/* TODO */ BulkBagWeightLbs IS NULL OR BulkBagWeightLbs > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
--  TODO (comment for the report): MySQL cannot enforce that every
--  INGREDIENT row appears in EXACTLY ONE subtype (total + disjoint).
--  State that the data satisfies it and integration/04_verify.sql
--  checks 17 and 18 prove it.
-- ---------------------------------------------------------------------
-- End of 01_create_maximilian.sql
