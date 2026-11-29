-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 02_insert_abrar.sql
--  Author : Abrar Sarwar   (Phase 2, Task 5 - DML for DISH, TRANSACTION_LINE)
--  Target : MySQL 8.0.16+
--
--  HOW TO INTEGRATE INTO THE GROUP 02_insert.sql
--    1. Paste the DISH block after VENDOR / INGREDIENT and before RECIPE
--       (RECIPE references DishID).
--    2. Paste the TRANSACTION_LINE block LAST, after `TRANSACTION`.
--    3. TRANSACTION_LINE references TransactionIDs 1001-1027.  Kimberly's
--       `TRANSACTION` rows must use the same IDs, datetimes and totals, OR
--       the TransactionID values below must be re-keyed to hers.  A
--       provisional `TRANSACTION` fixture that matches these lines is at
--       the bottom of this file, commented out, so this file can be tested
--       on its own.
--
--  Data design
--    * 15 dishes in 5 categories (Appetizer, Entree, Side, Dessert, Beverage).
--    * DishIDs 9, 12 and 15 are NEVER ordered -> Q7 returns them.
--    * Margherita Pizza (DishID 4) is the clear top seller: 31 units.
--    * Tomato Basil Soup (3) and Mushroom Risotto (8) TIE for lowest: 2 each.
--      Q10 must return both, which is why it uses a subquery, not LIMIT 1.
--    * 84 lines on 27 tickets spanning Sep, Oct and Nov 2026; every ticket
--      has 2-4 lines with mixed quantities.
--    * LineSubtotal = QuantitySold * StandardPrice; ticket totals are the
--      sum of their lines.  Values were computed by a generator script.
-- =====================================================================

USE cis3730_lucario;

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


-- =====================================================================
--  PROVISIONAL `TRANSACTION` FIXTURE  (commented out)
--  Uncomment ONLY when testing this file without Kimberly's data.  It
--  must run BEFORE the TRANSACTION_LINE block above.
-- =====================================================================

-- -- ---------------------------------------------------------------------
-- -- [PROVISIONAL]  `TRANSACTION`  (27 rows, Sep-Nov 2026)
-- -- TotalAmount = SUM(LineSubtotal) of the ticket's lines below.
-- -- ---------------------------------------------------------------------
-- INSERT INTO `TRANSACTION` (TransactionID, TransactionDateTime, TotalAmount, PaymentType) VALUES
-- (1001, '2026-09-03 18:15:00',   43.00, 'Credit'),
-- (1002, '2026-09-05 12:40:00',   29.50, 'Cash'),
-- (1003, '2026-09-07 19:05:00',   72.00, 'Debit'),
-- (1004, '2026-09-10 13:20:00',   51.50, 'Mobile'),
-- (1005, '2026-09-12 20:10:00',   64.50, 'Credit'),
-- (1006, '2026-09-15 12:05:00',   23.00, 'Credit'),
-- (1007, '2026-09-19 18:45:00',   51.00, 'Cash'),
-- (1008, '2026-09-23 19:30:00',   79.50, 'Credit'),
-- (1009, '2026-09-27 13:00:00',   37.50, 'Debit'),
-- (1010, '2026-10-02 18:20:00',   61.00, 'Credit'),
-- (1011, '2026-10-04 12:30:00',   36.00, 'Mobile'),
-- (1012, '2026-10-08 19:15:00',   76.00, 'Credit'),
-- (1013, '2026-10-08 20:40:00',   45.50, 'Cash'),
-- (1014, '2026-10-14 12:50:00',   53.00, 'Credit'),
-- (1015, '2026-10-17 18:35:00',   70.00, 'Debit'),
-- (1016, '2026-10-21 19:40:00',   51.50, 'Credit'),
-- (1017, '2026-10-25 13:10:00',   20.00, 'Mobile'),
-- (1018, '2026-10-30 18:55:00',   89.00, 'Credit'),
-- (1019, '2026-11-02 12:15:00',   38.00, 'Cash'),
-- (1020, '2026-11-05 19:25:00',   64.00, 'Credit'),
-- (1021, '2026-11-08 18:05:00',   75.00, 'Debit'),
-- (1022, '2026-11-12 13:30:00',   28.50, 'Credit'),
-- (1023, '2026-11-15 20:15:00',   80.00, 'Mobile'),
-- (1024, '2026-11-19 12:45:00',   39.00, 'Credit'),
-- (1025, '2026-11-22 19:00:00',   62.50, 'Cash'),
-- (1026, '2026-11-26 18:30:00',  102.00, 'Credit'),
-- (1027, '2026-11-26 13:05:00',   49.50, 'Debit');

-- End of 02_insert_abrar.sql