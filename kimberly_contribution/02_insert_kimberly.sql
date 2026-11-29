-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 02_insert_kimberly.sql
--  Author : Kimberly Sanchez-Lozada  (Task 5 - sample data for VENDOR, RECIPE)
--  Status : TEMPLATE - replace the TODO rows, then paste the two blocks
--           over the matching [PROVISIONAL] blocks in integration/02_insert.sql.
--
--  Targets (SCHEMA_CONTRACT.md §7-8)
--    VENDOR : >= 10 rows, IDs 1-10+, invented data (555 phones, .example
--             e-mails); include ONE vendor that supplies no ingredient (Q5).
--             Every VendorID used by Maximilian's INGREDIENT rows must exist.
--    RECIPE : >= 20 rows (target 30+); EVERY DishID 1-15 appears at least
--             once; IngredientIDs agreed with Maximilian; each
--             (DishID, IngredientID) pair only once; realistic per-serving
--             amounts in the ingredient's unit.
--  Order  : VENDOR block is the first INSERT of the group script;
--           RECIPE block goes after the DISH and INGREDIENT blocks.
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  VENDOR
-- ---------------------------------------------------------------------
INSERT INTO VENDOR (VendorID, VendorName, ContactName, Phone, Email) VALUES
(1,  'TODO Produce vendor',      'TODO Name', '404-555-0100', 'orders@todo1.example'),   -- TODO
(2,  'TODO Dairy vendor',        'TODO Name', '770-555-0101', 'sales@todo2.example'),    -- TODO
-- TODO ... rows 3-9
(10, 'TODO vendor with no ingredients', 'TODO Name', '404-555-0109', 'rosa@todo10.example');  -- TODO (keep one unused vendor)

-- ---------------------------------------------------------------------
--  RECIPE  (DishID 1-15 are final - see DISH block in integration/02_insert.sql)
--  Dish list: 1 Garlic Bread, 2 Caesar Salad, 3 Tomato Basil Soup,
--  4 Margherita Pizza, 5 Chicken Alfredo, 6 Grilled Salmon, 7 Beef Lasagna,
--  8 Mushroom Risotto, 9 Eggplant Parmesan, 10 Tiramisu, 11 Chocolate Lava
--  Cake, 12 Lemon Sorbet, 13 Fresh Lemonade, 14 Iced Tea, 15 Roasted Vegetables
-- ---------------------------------------------------------------------
INSERT INTO RECIPE (DishID, IngredientID, QuantityRequired) VALUES
    -- Garlic Bread
( 1, 201, 0.300),   -- TODO flour (lb)
( 1, 104, 0.050),   -- TODO garlic (lb)
    -- TODO ... every dish 1-15, at least one ingredient each, 20+ rows total
(15, 205, 0.020);   -- TODO olive oil (liter)

-- Self-check after loading (should return 0 rows = every dish has a recipe):
--   SELECT D.DishID, D.DishName FROM DISH D LEFT JOIN RECIPE R ON R.DishID = D.DishID
--   WHERE R.IngredientID IS NULL;
-- End of 02_insert_kimberly.sql
