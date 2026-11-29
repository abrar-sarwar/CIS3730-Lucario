-- =====================================================================
--  CIS 3730 - Group Lucario - Restaurant Inventory & Sales Database
--  File   : 02_insert.sql  (DML - sample data)
--  Target : MySQL 8.0.16+   Run after 01_create.sql
--
--  STATUS OF EACH SECTION
--    [FINAL - Abrar Sarwar]  DISH, TRANSACTION_LINE
--    [PROVISIONAL]           VENDOR, INGREDIENT, PERISHABLE_INGREDIENT,
--                            DRY_GOOD, RECIPE, `TRANSACTION`
--        Provisional rows are Abrar's test fixtures.  Owners of the
--        official sample data: Kimberly (VENDOR, RECIPE), Maximilian
--        (INGREDIENT and both subtypes), Khoi (`TRANSACTION`).  Each owner
--        pastes their rows over the matching provisional block; ID ranges
--        and cross-table dependencies are in SCHEMA_CONTRACT.md sections 4 and 7.
--
--  Design notes for the data set (so every query has something to find)
--    * 10 vendors; vendor 10 supplies nothing, vendor 3 supplies one item (Q4, Q5).
--    * 33 ingredients: 17 perishable + 16 dry goods, each in exactly ONE subtype.
--    * 8 ingredients sit at/below their reorder threshold (Q2).
--    * Perishable expiration dates are written relative to CURDATE() so Q3
--      ("expiring within 7 days") returns rows on whatever day the grader
--      runs the scripts: 8 items expire within 7 days, 1 of them (Fresh
--      Basil) has zero stock and is excluded by Q3's compound condition.
--    * 15 dishes in 5 categories; DishIDs 9, 12 and 15 are NEVER ordered (Q7).
--    * 65 RECIPE rows; every dish has at least 2 ingredients (Q8).
--    * 27 transactions across Sep / Oct / Nov 2026 (Q6), 84 lines; two dates
--      (2026-10-08 and 2026-11-26) carry two tickets each so Q8 really
--      aggregates across tickets within a day.
--    * Margherita Pizza is the clear top seller (31 units); Tomato Basil Soup
--      and Mushroom Risotto TIE for lowest (2 units each) so Q10 must keep
--      both rows (Q10).
--    * LineSubtotal = QuantitySold * StandardPrice (no discounts modelled);
--      TotalAmount = SUM(LineSubtotal) for the ticket.  Both were computed
--      by a generator script, and 04_verify.sql re-checks them.
--    * All names, phones and e-mails are invented (.example domains).
-- =====================================================================

USE cis3730_lucario;

-- Parent tables first, children last (same order as 01_create.sql).

-- ---------------------------------------------------------------------
-- [PROVISIONAL]  VENDOR  (10 rows)
-- ---------------------------------------------------------------------
INSERT INTO VENDOR (VendorID, VendorName, ContactName, Phone, Email) VALUES
(1, 'Peach State Produce', 'Dana Whitlock', '404-555-0142', 'orders@peachstateproduce.example'),
(2, 'Southern Dairy Cooperative', 'Marcus Pell', '770-555-0187', 'sales@southerndairycoop.example'),
(3, 'Atlanta Seafood Supply', 'Lena Ortiz', '404-555-0119', 'lena@atlseafood.example'),
(4, 'Blue Ridge Meats', 'Terrence Hale', '706-555-0163', 'accounts@blueridgemeats.example'),
(5, 'Golden Grain Mills', 'Priya Natarajan', '678-555-0128', 'wholesale@goldengrainmills.example'),
(6, 'Mediterranean Imports Co.', 'Giulia Ferrante', '404-555-0171', 'giulia@medimports.example'),
(7, 'Sweetwater Beverage Distributors', 'Owen Castillo', '770-555-0195', 'orders@sweetwaterbev.example'),
(8, 'Piedmont Spice Traders', 'Harriet Boone', '678-555-0136', 'harriet@piedmontspice.example'),
(9, 'Magnolia Bakery Supply', 'Samuel Okafor', '404-555-0158', 'sam@magnoliabakerysupply.example'),
(10, 'Capital City Restaurant Depot', 'Rosa Lindqvist', '404-555-0109', 'rosa@capcitydepot.example');

-- ---------------------------------------------------------------------
-- [PROVISIONAL]  INGREDIENT  (33 rows)  UnitCost is PROVISIONAL (see Q9)
-- ---------------------------------------------------------------------
INSERT INTO INGREDIENT (IngredientID, IngredientName, UnitOfMeasure, CurrentStockQty, ReorderThreshold, UnitCost, VendorID) VALUES
(101, 'Roma Tomatoes', 'lb', 40.000, 15.000, 1.20, 1),
(102, 'Fresh Basil', 'oz', 0.000, 12.000, 0.45, 1),
(103, 'Romaine Lettuce', 'head', 18.000, 10.000, 1.10, 1),
(104, 'Garlic', 'lb', 6.000, 5.000, 2.80, 1),
(105, 'Button Mushrooms', 'lb', 8.000, 10.000, 3.20, 1),
(106, 'Eggplant', 'lb', 12.000, 6.000, 1.60, 1),
(107, 'Whole Milk', 'gal', 9.000, 6.000, 3.90, 2),
(108, 'Heavy Cream', 'qt', 5.000, 8.000, 2.75, 2),
(109, 'Mozzarella Cheese', 'lb', 22.000, 10.000, 4.10, 2),
(110, 'Parmesan Cheese', 'lb', 7.000, 5.000, 7.80, 2),
(111, 'Mascarpone', 'lb', 4.000, 4.000, 6.20, 2),
(112, 'Unsalted Butter', 'lb', 14.000, 8.000, 3.60, 2),
(113, 'Eggs', 'dozen', 10.000, 6.000, 2.90, 2),
(114, 'Atlantic Salmon Fillet', 'lb', 11.000, 8.000, 11.50, 3),
(115, 'Chicken Breast', 'lb', 25.000, 12.000, 3.40, 4),
(116, 'Ground Beef', 'lb', 16.000, 10.000, 4.60, 4),
(117, 'Lemons', 'each', 60.000, 30.000, 0.35, 1),
(201, 'All-Purpose Flour', 'lb', 80.000, 40.000, 0.55, 5),
(202, 'Arborio Rice', 'lb', 15.000, 10.000, 2.10, 6),
(203, 'Fettuccine Pasta', 'lb', 30.000, 15.000, 1.40, 6),
(204, 'Lasagna Noodles', 'lb', 9.000, 10.000, 1.65, 6),
(205, 'Extra Virgin Olive Oil', 'liter', 12.000, 6.000, 9.80, 6),
(206, 'Canned Crushed Tomatoes', 'can', 36.000, 20.000, 2.30, 6),
(207, 'Granulated Sugar', 'lb', 50.000, 20.000, 0.62, 5),
(208, 'Cocoa Powder', 'lb', 6.000, 4.000, 5.40, 9),
(209, 'Dark Chocolate', 'lb', 7.000, 5.000, 8.90, 9),
(210, 'Ladyfinger Biscuits', 'pkg', 6.000, 8.000, 3.25, 9),
(211, 'Ground Coffee', 'lb', 5.000, 4.000, 7.50, 7),
(212, 'Black Tea Bags', 'box', 10.000, 5.000, 4.20, 7),
(213, 'Kosher Salt', 'lb', 20.000, 5.000, 0.90, 8),
(214, 'Black Pepper', 'oz', 24.000, 12.000, 0.85, 8),
(215, 'Dried Oregano', 'oz', 8.000, 6.000, 0.70, 8),
(216, 'Breadcrumbs', 'lb', 11.000, 6.000, 1.30, 5);

-- ---------------------------------------------------------------------
-- [PROVISIONAL]  PERISHABLE_INGREDIENT  (17 rows)
-- ExpirationDate is relative to CURDATE() so Q3 always has data.
-- ---------------------------------------------------------------------
INSERT INTO PERISHABLE_INGREDIENT (IngredientID, ExpirationDate, StorageTemperature, MaximumHoldingDays) VALUES
(101, DATE_ADD(CURDATE(), INTERVAL 5 DAY), 55.0, 7),
(102, DATE_ADD(CURDATE(), INTERVAL 4 DAY), 50.0, 5),
(103, DATE_ADD(CURDATE(), INTERVAL 3 DAY), 36.0, 7),
(104, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 60.0, 60),
(105, DATE_ADD(CURDATE(), INTERVAL 2 DAY), 36.0, 5),
(106, DATE_ADD(CURDATE(), INTERVAL 6 DAY), 50.0, 7),
(107, DATE_ADD(CURDATE(), INTERVAL 9 DAY), 38.0, 14),
(108, DATE_ADD(CURDATE(), INTERVAL 7 DAY), 38.0, 14),
(109, DATE_ADD(CURDATE(), INTERVAL 12 DAY), 38.0, 21),
(110, DATE_ADD(CURDATE(), INTERVAL 45 DAY), 38.0, 90),
(111, DATE_ADD(CURDATE(), INTERVAL 10 DAY), 38.0, 14),
(112, DATE_ADD(CURDATE(), INTERVAL 40 DAY), 38.0, 60),
(113, DATE_ADD(CURDATE(), INTERVAL 18 DAY), 40.0, 28),
(114, DATE_ADD(CURDATE(), INTERVAL 1 DAY), 32.0, 3),
(115, DATE_ADD(CURDATE(), INTERVAL 2 DAY), 34.0, 3),
(116, DATE_ADD(CURDATE(), INTERVAL 3 DAY), 34.0, 3),
(117, DATE_ADD(CURDATE(), INTERVAL 14 DAY), 45.0, 21);

-- ---------------------------------------------------------------------
-- [PROVISIONAL]  DRY_GOOD  (16 rows)
-- ---------------------------------------------------------------------
INSERT INTO DRY_GOOD (IngredientID, PantryAisle, BulkBagWeightLbs, SupplierPackageSize) VALUES
(201, 'A1', 50.00, '50 lb bag'),
(202, 'A2', 25.00, '25 lb bag'),
(203, 'A2', NULL, 'Case of 20 x 1 lb boxes'),
(204, 'A2', NULL, 'Case of 12 x 1 lb boxes'),
(205, 'B1', NULL, '3 L tin'),
(206, 'B1', NULL, 'Case of 6 x #10 cans'),
(207, 'A1', 25.00, '25 lb bag'),
(208, 'C1', 5.00, '5 lb bag'),
(209, 'C1', 11.00, '11 lb block'),
(210, 'C1', NULL, 'Case of 12 packs'),
(211, 'C2', 5.00, '5 lb bag'),
(212, 'C2', NULL, 'Box of 100 bags'),
(213, 'B2', 3.00, '3 lb box'),
(214, 'B2', NULL, '1 lb tin'),
(215, 'B2', NULL, '5 oz jar'),
(216, 'B1', NULL, 'Case of 12 x 24 oz');

-- ---------------------------------------------------------------------
-- [FINAL - Abrar Sarwar]  DISH  (15 rows, 5 menu categories)
-- DishIDs 9 (Eggplant Parmesan), 12 (Lemon Sorbet) and 15 (Roasted
-- Vegetables) are deliberately never sold so Q7 has rows to return.
-- ---------------------------------------------------------------------
INSERT INTO DISH (DishID, DishName, MenuCategory, StandardPrice, CostToMake) VALUES
( 1, 'Garlic Bread'          , 'Appetizer' ,   6.50,  1.40),
( 2, 'Caesar Salad'          , 'Appetizer' ,   9.00,  2.60),
( 3, 'Tomato Basil Soup'     , 'Appetizer' ,   7.50,  1.90),
( 4, 'Margherita Pizza'      , 'Entree'    ,  14.00,  3.80),
( 5, 'Chicken Alfredo'       , 'Entree'    ,  17.50,  5.20),
( 6, 'Grilled Salmon'        , 'Entree'    ,  24.00,  9.50),
( 7, 'Beef Lasagna'          , 'Entree'    ,  18.00,  6.10),
( 8, 'Mushroom Risotto'      , 'Entree'    ,  16.50,  4.30),
( 9, 'Eggplant Parmesan'     , 'Entree'    ,  15.50,  4.00),
(10, 'Tiramisu'              , 'Dessert'   ,   8.00,  2.10),
(11, 'Chocolate Lava Cake'   , 'Dessert'   ,   8.50,  2.40),
(12, 'Lemon Sorbet'          , 'Dessert'   ,   6.00,  1.20),
(13, 'Fresh Lemonade'        , 'Beverage'  ,   3.50,  0.60),
(14, 'Iced Tea'              , 'Beverage'  ,   3.00,  0.40),
(15, 'Roasted Vegetables'    , 'Side'      ,   6.00,  1.80);

-- ---------------------------------------------------------------------
-- [PROVISIONAL]  RECIPE  (65 rows)  QuantityRequired is per ONE serving,
-- in the ingredient's UnitOfMeasure.
-- ---------------------------------------------------------------------
INSERT INTO RECIPE (DishID, IngredientID, QuantityRequired) VALUES
    -- Garlic Bread
( 1, 201, 0.300),
( 1, 104, 0.050),
( 1, 112, 0.100),
( 1, 213, 0.010),
    -- Caesar Salad
( 2, 103, 1.000),
( 2, 110, 0.100),
( 2, 205, 0.020),
( 2, 216, 0.050),
( 2, 117, 0.500),
    -- Tomato Basil Soup
( 3, 206, 1.000),
( 3, 102, 0.500),
( 3, 108, 0.100),
( 3, 104, 0.030),
( 3, 213, 0.010),
    -- Margherita Pizza
( 4, 201, 0.500),
( 4, 109, 0.400),
( 4, 206, 0.500),
( 4, 102, 0.500),
( 4, 205, 0.020),
    -- Chicken Alfredo
( 5, 203, 0.350),
( 5, 115, 0.400),
( 5, 108, 0.250),
( 5, 110, 0.100),
( 5, 104, 0.030),
    -- Grilled Salmon
( 6, 114, 0.500),
( 6, 117, 1.000),
( 6, 205, 0.020),
( 6, 214, 0.050),
( 6, 213, 0.010),
    -- Beef Lasagna
( 7, 204, 0.300),
( 7, 116, 0.500),
( 7, 206, 1.000),
( 7, 109, 0.300),
( 7, 215, 0.100),
    -- Mushroom Risotto
( 8, 202, 0.300),
( 8, 105, 0.300),
( 8, 110, 0.080),
( 8, 112, 0.080),
    -- Eggplant Parmesan
( 9, 106, 0.750),
( 9, 216, 0.150),
( 9, 109, 0.250),
( 9, 206, 0.750),
( 9, 113, 0.170),
    -- Tiramisu
(10, 210, 0.250),
(10, 111, 0.250),
(10, 211, 0.050),
(10, 208, 0.020),
(10, 113, 0.170),
(10, 207, 0.100),
    -- Chocolate Lava Cake
(11, 209, 0.200),
(11, 112, 0.100),
(11, 113, 0.170),
(11, 207, 0.100),
(11, 201, 0.050),
    -- Lemon Sorbet
(12, 117, 3.000),
(12, 207, 0.250),
    -- Fresh Lemonade
(13, 117, 2.000),
(13, 207, 0.100),
    -- Iced Tea
(14, 212, 0.020),
(14, 207, 0.050),
    -- Roasted Vegetables
(15, 106, 0.250),
(15, 105, 0.150),
(15, 205, 0.020),
(15, 213, 0.010),
(15, 214, 0.020);

-- ---------------------------------------------------------------------
-- [PROVISIONAL]  `TRANSACTION`  (27 rows, Sep-Nov 2026)
-- TotalAmount = SUM(LineSubtotal) of the ticket's lines below.
-- ---------------------------------------------------------------------
INSERT INTO `TRANSACTION` (TransactionID, TransactionDateTime, TotalAmount, PaymentType) VALUES
(1001, '2026-09-03 18:15:00',   43.00, 'Credit'),
(1002, '2026-09-05 12:40:00',   29.50, 'Cash'),
(1003, '2026-09-07 19:05:00',   72.00, 'Debit'),
(1004, '2026-09-10 13:20:00',   51.50, 'Mobile'),
(1005, '2026-09-12 20:10:00',   64.50, 'Credit'),
(1006, '2026-09-15 12:05:00',   23.00, 'Credit'),
(1007, '2026-09-19 18:45:00',   51.00, 'Cash'),
(1008, '2026-09-23 19:30:00',   79.50, 'Credit'),
(1009, '2026-09-27 13:00:00',   37.50, 'Debit'),
(1010, '2026-10-02 18:20:00',   61.00, 'Credit'),
(1011, '2026-10-04 12:30:00',   36.00, 'Mobile'),
(1012, '2026-10-08 19:15:00',   76.00, 'Credit'),
(1013, '2026-10-08 20:40:00',   45.50, 'Cash'),
(1014, '2026-10-14 12:50:00',   53.00, 'Credit'),
(1015, '2026-10-17 18:35:00',   70.00, 'Debit'),
(1016, '2026-10-21 19:40:00',   51.50, 'Credit'),
(1017, '2026-10-25 13:10:00',   20.00, 'Mobile'),
(1018, '2026-10-30 18:55:00',   89.00, 'Credit'),
(1019, '2026-11-02 12:15:00',   38.00, 'Cash'),
(1020, '2026-11-05 19:25:00',   64.00, 'Credit'),
(1021, '2026-11-08 18:05:00',   75.00, 'Debit'),
(1022, '2026-11-12 13:30:00',   28.50, 'Credit'),
(1023, '2026-11-15 20:15:00',   80.00, 'Mobile'),
(1024, '2026-11-19 12:45:00',   39.00, 'Credit'),
(1025, '2026-11-22 19:00:00',   62.50, 'Cash'),
(1026, '2026-11-26 18:30:00',  102.00, 'Credit'),
(1027, '2026-11-26 13:05:00',   49.50, 'Debit');

-- ---------------------------------------------------------------------
-- [FINAL - Abrar Sarwar]  TRANSACTION_LINE  (84 rows)
-- LineSubtotal = QuantitySold * DISH.StandardPrice at time of sale.
-- Composite PK (TransactionID, DishID): a dish appears once per ticket.
-- ---------------------------------------------------------------------
INSERT INTO TRANSACTION_LINE (TransactionID, DishID, QuantitySold, LineSubtotal) VALUES
    -- ticket 1001  (2026-09-03)  total 43.00
(1001,  4, 2,  28.00),
(1001, 13, 2,   7.00),
(1001, 10, 1,   8.00),
    -- ticket 1002  (2026-09-05)  total 29.50
(1002,  2, 1,   9.00),
(1002,  5, 1,  17.50),
(1002, 14, 1,   3.00),
    -- ticket 1003  (2026-09-07)  total 72.00
(1003,  4, 3,  42.00),
(1003,  1, 2,  13.00),
(1003, 11, 2,  17.00),
    -- ticket 1004  (2026-09-10)  total 51.50
(1004,  6, 2,  48.00),
(1004, 13, 1,   3.50),
    -- ticket 1005  (2026-09-12)  total 64.50
(1005,  7, 2,  36.00),
(1005,  1, 1,   6.50),
(1005, 14, 2,   6.00),
(1005, 10, 2,  16.00),
    -- ticket 1006  (2026-09-15)  total 23.00
(1006,  4, 1,  14.00),
(1006,  2, 1,   9.00),
    -- ticket 1007  (2026-09-19)  total 51.00
(1007,  5, 2,  35.00),
(1007,  3, 1,   7.50),
(1007, 11, 1,   8.50),
    -- ticket 1008  (2026-09-23)  total 79.50
(1008,  4, 4,  56.00),
(1008, 13, 3,  10.50),
(1008,  1, 2,  13.00),
    -- ticket 1009  (2026-09-27)  total 37.50
(1009,  8, 1,  16.50),
(1009,  2, 2,  18.00),
(1009, 14, 1,   3.00),
    -- ticket 1010  (2026-10-02)  total 61.00
(1010,  4, 2,  28.00),
(1010,  7, 1,  18.00),
(1010, 10, 1,   8.00),
(1010, 13, 2,   7.00),
    -- ticket 1011  (2026-10-04)  total 36.00
(1011,  6, 1,  24.00),
(1011,  2, 1,   9.00),
(1011, 14, 1,   3.00),
    -- ticket 1012  (2026-10-08)  total 76.00
(1012,  5, 3,  52.50),
(1012,  1, 1,   6.50),
(1012, 11, 2,  17.00),
    -- ticket 1013  (2026-10-08)  total 45.50
(1013,  4, 3,  42.00),
(1013, 13, 1,   3.50),
    -- ticket 1014  (2026-10-14)  total 53.00
(1014,  7, 2,  36.00),
(1014,  2, 1,   9.00),
(1014, 10, 1,   8.00),
    -- ticket 1015  (2026-10-17)  total 70.00
(1015,  6, 2,  48.00),
(1015,  1, 1,   6.50),
(1015, 13, 2,   7.00),
(1015, 11, 1,   8.50),
    -- ticket 1016  (2026-10-21)  total 51.50
(1016,  4, 2,  28.00),
(1016,  5, 1,  17.50),
(1016, 14, 2,   6.00),
    -- ticket 1017  (2026-10-25)  total 20.00
(1017,  3, 1,   7.50),
(1017,  2, 1,   9.00),
(1017, 13, 1,   3.50),
    -- ticket 1018  (2026-10-30)  total 89.00
(1018,  4, 3,  42.00),
(1018,  7, 1,  18.00),
(1018, 10, 2,  16.00),
(1018,  1, 2,  13.00),
    -- ticket 1019  (2026-11-02)  total 38.00
(1019,  5, 2,  35.00),
(1019, 14, 1,   3.00),
    -- ticket 1020  (2026-11-05)  total 64.00
(1020,  4, 2,  28.00),
(1020,  6, 1,  24.00),
(1020, 11, 1,   8.50),
(1020, 13, 1,   3.50),
    -- ticket 1021  (2026-11-08)  total 75.00
(1021,  7, 3,  54.00),
(1021,  1, 2,  13.00),
(1021, 10, 1,   8.00),
    -- ticket 1022  (2026-11-12)  total 28.50
(1022,  8, 1,  16.50),
(1022,  2, 1,   9.00),
(1022, 14, 1,   3.00),
    -- ticket 1023  (2026-11-15)  total 80.00
(1023,  4, 4,  56.00),
(1023, 13, 2,   7.00),
(1023, 11, 2,  17.00),
    -- ticket 1024  (2026-11-19)  total 39.00
(1024,  5, 1,  17.50),
(1024,  2, 2,  18.00),
(1024, 13, 1,   3.50),
    -- ticket 1025  (2026-11-22)  total 62.50
(1025,  6, 2,  48.00),
(1025,  1, 1,   6.50),
(1025, 10, 1,   8.00),
    -- ticket 1026  (2026-11-26)  total 102.00
(1026,  4, 5,  70.00),
(1026, 13, 3,  10.50),
(1026, 11, 1,   8.50),
(1026,  1, 2,  13.00),
    -- ticket 1027  (2026-11-26)  total 49.50
(1027,  7, 1,  18.00),
(1027,  5, 1,  17.50),
(1027, 14, 2,   6.00),
(1027, 10, 1,   8.00);

-- End of 02_insert.sql