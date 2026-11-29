-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 01_create_kimberly.sql
--  Author : Kimberly Sanchez-Lozada  (Task 5 - DDL for VENDOR, RECIPE)
--  Target : MySQL 8.0.16+
--  Status : TEMPLATE - replace every TODO, then paste the blocks over the
--           matching [PROVISIONAL] blocks in integration/01_create.sql.
--  Rules  : SCHEMA_CONTRACT.md
--  Order  : VENDOR is the FIRST table of the group script.
--           RECIPE comes AFTER DISH and INGREDIENT (it references both).
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  VENDOR  (base entity, no parents)
-- ---------------------------------------------------------------------
CREATE TABLE VENDOR (
    VendorID      INT           NOT NULL,
    VendorName    VARCHAR(60)   NOT NULL,
    ContactName   VARCHAR(60)   NULL,
    Phone         VARCHAR(20)   NULL,     -- text: keeps dashes / leading zeros
    Email         VARCHAR(100)  NULL,
    CONSTRAINT VENDOR_PK            PRIMARY KEY (VendorID)
    -- TODO: decide whether two vendors may share a name; if not:
    -- , CONSTRAINT VENDOR_VendorName_UQ UNIQUE (VendorName)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
--  RECIPE  (associative entity resolving DISH M:N INGREDIENT)
--  Composite primary key: a dish lists an ingredient once, with an amount.
-- ---------------------------------------------------------------------
CREATE TABLE RECIPE (
    DishID            INT           NOT NULL,
    IngredientID      INT           NOT NULL,
    QuantityRequired  DECIMAL(8,3)  NOT NULL,   -- per ONE serving, in the ingredient's UnitOfMeasure
    CONSTRAINT RECIPE_PK             PRIMARY KEY (/* TODO: both key columns */ DishID, IngredientID),
    CONSTRAINT RECIPE_DISH_FK        FOREIGN KEY (DishID)
        REFERENCES DISH (DishID),
    CONSTRAINT RECIPE_INGREDIENT_FK  FOREIGN KEY (IngredientID)
        REFERENCES INGREDIENT (IngredientID),
    -- TODO: an amount must be positive
    CONSTRAINT RECIPE_Qty_CK         CHECK (/* TODO */ QuantityRequired > 0)
) ENGINE = InnoDB;

-- TODO (for the report): say why RECIPE is in 3NF - QuantityRequired
-- depends on the WHOLE composite key (no partial dependency) and no dish
-- or ingredient attribute is copied in (no transitive dependency).
-- End of 01_create_kimberly.sql
