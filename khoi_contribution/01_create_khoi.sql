-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 01_create_khoi.sql
--  Author : Khoi Truong  (Task 5 - DDL for `TRANSACTION`)
--  Target : MySQL 8.0.16+
--  Status : TEMPLATE - replace every TODO, then paste the block over the
--           [PROVISIONAL] `TRANSACTION` block in integration/01_create.sql.
--  Rules  : SCHEMA_CONTRACT.md
--  Order  : after DISH and RECIPE, BEFORE TRANSACTION_LINE (which
--           references TransactionID - so the type MUST stay INT).
--  TRANSACTION is a MySQL keyword: always write `TRANSACTION` in backticks.
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  `TRANSACTION`  (POS ticket header; lines are in TRANSACTION_LINE)
-- ---------------------------------------------------------------------
CREATE TABLE `TRANSACTION` (
    TransactionID        INT            NOT NULL,
    TransactionDateTime  DATETIME       NOT NULL,
    TotalAmount          DECIMAL(10,2)  NOT NULL,   -- = SUM(LineSubtotal) of its lines (checked by 04_verify.sql)
    PaymentType          VARCHAR(10)    NOT NULL DEFAULT 'Credit',
    CONSTRAINT TRANSACTION_PK          PRIMARY KEY (TransactionID),
    -- TODO: a ticket total cannot be negative
    CONSTRAINT TRANSACTION_Total_CK    CHECK (/* TODO */ TotalAmount >= 0),
    -- TODO (Decision 4): confirm the payment-type list with the group
    CONSTRAINT TRANSACTION_PayType_CK  CHECK (PaymentType IN
        ('Cash', 'Credit', 'Debit', 'Mobile'))
) ENGINE = InnoDB;

-- TODO (for the report): TotalAmount is a stored derived value kept for
-- POS auditability; it is verified against the lines, not enforced by a
-- constraint (MySQL CHECK cannot reference another table).
-- End of 01_create_khoi.sql
