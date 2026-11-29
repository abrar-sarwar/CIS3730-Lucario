-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 02_insert_maximilian.sql
--  Author : Maximilian Shenise  (Task 5 - sample data for INGREDIENT,
--           PERISHABLE_INGREDIENT, DRY_GOOD)
--  Status : TEMPLATE - replace the TODO rows, then paste the three blocks
--           over the matching [PROVISIONAL] blocks in integration/02_insert.sql.
--
--  Targets (SCHEMA_CONTRACT.md §7-8)
--    * >= 20 ingredients; >= 10 perishable AND >= 10 dry goods
--    * every IngredientID in EXACTLY ONE subtype table
--    * VendorID must exist in Kimberly's VENDOR rows (1-10)
--    * >= 5 ingredients with CurrentStockQty <= ReorderThreshold (Q2)
--    * >= 5 perishables expiring within 7 days WITH stock > 0, one exactly
--      7 days out, one expiring soon with stock 0 (Q3 boundary tests)
--    * ID ranges: 101-199 perishable, 201-299 dry goods (agreed with
--      Kimberly, whose RECIPE rows reference these IDs)
--    * invented data only
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  INGREDIENT
--  Columns: IngredientID, IngredientName, UnitOfMeasure, CurrentStockQty,
--           ReorderThreshold, [UnitCost - only if Decision 1 adopts it], VendorID
-- ---------------------------------------------------------------------
INSERT INTO INGREDIENT (IngredientID, IngredientName, UnitOfMeasure, CurrentStockQty, ReorderThreshold, VendorID) VALUES
(101, 'TODO perishable item 1', 'lb',   0.000, 0.000, 1),   -- TODO
(102, 'TODO perishable item 2', 'oz',   0.000, 0.000, 1),   -- TODO
-- TODO ... at least 10 perishable rows (101-1xx)
(201, 'TODO dry good 1',        'lb',   0.000, 0.000, 5),   -- TODO
(202, 'TODO dry good 2',        'lb',   0.000, 0.000, 6);   -- TODO
-- TODO ... at least 10 dry-good rows (201-2xx)

-- ---------------------------------------------------------------------
--  PERISHABLE_INGREDIENT  (one row per perishable IngredientID above)
--  Tip: DATE_ADD(CURDATE(), INTERVAL n DAY) keeps Q3 meaningful on any
--  grading date (Decision 7 - confirm with the group).
-- ---------------------------------------------------------------------
INSERT INTO PERISHABLE_INGREDIENT (IngredientID, ExpirationDate, StorageTemperature, MaximumHoldingDays) VALUES
(101, DATE_ADD(CURDATE(), INTERVAL 3 DAY), 36.0, 7),    -- TODO
(102, DATE_ADD(CURDATE(), INTERVAL 7 DAY), 38.0, 14);   -- TODO (exactly 7 days out)
-- TODO ... one row for EVERY perishable ingredient, none for dry goods

-- ---------------------------------------------------------------------
--  DRY_GOOD  (one row per dry-good IngredientID above)
-- ---------------------------------------------------------------------
INSERT INTO DRY_GOOD (IngredientID, PantryAisle, BulkBagWeightLbs, SupplierPackageSize) VALUES
(201, 'A1', 50.00, '50 lb bag'),            -- TODO
(202, 'A2', NULL,  'Case of 20 x 1 lb');    -- TODO
-- TODO ... one row for EVERY dry good, none for perishables

-- Self-check after loading (should both return 0):
--   SELECT COUNT(*) FROM INGREDIENT I LEFT JOIN PERISHABLE_INGREDIENT P ON P.IngredientID=I.IngredientID
--     LEFT JOIN DRY_GOOD G ON G.IngredientID=I.IngredientID WHERE P.IngredientID IS NULL AND G.IngredientID IS NULL;
--   SELECT COUNT(*) FROM PERISHABLE_INGREDIENT P JOIN DRY_GOOD G ON G.IngredientID=P.IngredientID;
-- End of 02_insert_maximilian.sql
