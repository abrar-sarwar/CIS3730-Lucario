-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 01_create_abrar.sql
--  Author : Abrar Sarwar   (Phase 2, Task 5 - DDL for DISH, TRANSACTION_LINE)
--  Target : MySQL 8.0.16+ (CHECK constraints are enforced from 8.0.16)
--
--  HOW TO INTEGRATE INTO THE GROUP 01_create.sql  (Maximilian)
--    * DISH has no parents -> it can go anywhere before RECIPE and
--      TRANSACTION_LINE (both reference DishID).
--    * TRANSACTION_LINE references `TRANSACTION`(TransactionID) and
--      DISH(DishID) -> it must be the LAST table created.
--    * FK columns are INT to match the referenced PKs exactly.  If the group
--      DDL defines TransactionID or DishID with a different type (e.g.
--      SMALLINT, INT UNSIGNED) the FK columns here must change to match or
--      MySQL raises errno 3780 (incompatible foreign key columns).
--    * TRANSACTION is a MySQL keyword; it is always written `TRANSACTION`.
--
--  Attributes are exactly those in the Deliverable 1 proposal:
--    DISH(DishID, DishName, MenuCategory, StandardPrice, CostToMake)
--    TRANSACTION_LINE(TransactionID (fk), DishID (fk), QuantitySold, LineSubtotal)
--
--  Design decisions that the group should confirm (see report_contribution.md)
--    * MenuCategory is restricted by CHECK to five values.  If the ERD's
--      data dictionary lists different categories, edit DISH_Category_CK.
--    * DishName is UNIQUE - two menu items should not share a name.
--    * LineSubtotal is stored (not derived) so a ticket keeps the price
--      actually charged even if StandardPrice changes later.
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  DISH  (base entity, no parents)
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
--  TRANSACTION_LINE  (associative entity: `TRANSACTION` M:N DISH)
--  Create AFTER `TRANSACTION` and DISH.
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
--  Constraint summary
--    PK   : DISH_PK (DishID); TRANSACTION_LINE_PK (TransactionID, DishID)
--    FK   : TRANSACTION_LINE_TRANSACTION_FK -> `TRANSACTION`(TransactionID)
--           TRANSACTION_LINE_DISH_FK        -> DISH(DishID)
--    UQ   : DISH_DishName_UQ
--    CK   : DISH_Price_CK      StandardPrice > 0
--           DISH_Cost_CK       0 <= CostToMake <= StandardPrice
--           DISH_Category_CK   MenuCategory in the five menu sections
--           TRANSACTION_LINE_Qty_CK       QuantitySold > 0
--           TRANSACTION_LINE_Subtotal_CK  LineSubtotal > 0
--    DEFAULT : MenuCategory 'Entree', CostToMake 0.00, QuantitySold 1
--  Note: MySQL reports every primary key under the name PRIMARY in
--  information_schema even when the CONSTRAINT clause names it; the
--  names above are still the documented ones.
-- =====================================================================
