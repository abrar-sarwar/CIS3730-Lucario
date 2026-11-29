-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 02_insert_khoi.sql
--  Author : Khoi Truong  (Task 5 - sample data for `TRANSACTION`)
--  Status : TEMPLATE - replace the TODO rows, then paste the block over the
--           [PROVISIONAL] `TRANSACTION` block in integration/02_insert.sql.
--
--  HARD CONSTRAINTS (from Abrar's final TRANSACTION_LINE rows)
--    * TransactionIDs 1001-1027 must all exist (the lines reference them).
--    * TotalAmount must equal the sum of that ticket's lines - the required
--      amounts are listed in khoi_contribution/README.md (Step 2).
--    * Dates must span >= 3 different months (Q6); keep >= 2 tickets on the
--      same calendar day (Q8 groups by day).
--    * PaymentType in ('Cash','Credit','Debit','Mobile') unless Decision 4
--      changes the list.
--  Order  : this block goes AFTER the DISH/RECIPE data and BEFORE the
--           TRANSACTION_LINE data.
-- =====================================================================

USE cis3730_lucario;

INSERT INTO `TRANSACTION` (TransactionID, TransactionDateTime, TotalAmount, PaymentType) VALUES
(1001, 'TODO 2026-09-03 18:15:00',  43.00, 'Credit'),   -- total fixed by lines
(1002, 'TODO 2026-09-05 12:40:00',  29.50, 'Cash'),
(1003, 'TODO',                      72.00, 'Debit'),
(1004, 'TODO',                      51.50, 'Mobile'),
(1005, 'TODO',                      64.50, 'Credit'),
(1006, 'TODO',                      23.00, 'Credit'),
(1007, 'TODO',                      51.00, 'Cash'),
(1008, 'TODO',                      79.50, 'Credit'),
(1009, 'TODO',                      37.50, 'Debit'),
(1010, 'TODO',                      61.00, 'Credit'),
(1011, 'TODO',                      36.00, 'Mobile'),
(1012, 'TODO',                      76.00, 'Credit'),
(1013, 'TODO same day as 1012',     45.50, 'Cash'),
(1014, 'TODO',                      53.00, 'Credit'),
(1015, 'TODO',                      70.00, 'Debit'),
(1016, 'TODO',                      51.50, 'Credit'),
(1017, 'TODO',                      20.00, 'Mobile'),
(1018, 'TODO',                      89.00, 'Credit'),
(1019, 'TODO',                      38.00, 'Cash'),
(1020, 'TODO',                      64.00, 'Credit'),
(1021, 'TODO',                      75.00, 'Debit'),
(1022, 'TODO',                      28.50, 'Credit'),
(1023, 'TODO',                      80.00, 'Mobile'),
(1024, 'TODO',                      39.00, 'Credit'),
(1025, 'TODO',                      62.50, 'Cash'),
(1026, 'TODO same day as 1027',    102.00, 'Credit'),
(1027, 'TODO',                      49.50, 'Debit');

-- Self-check after loading the lines (must return 0 rows):
--   SELECT T.TransactionID, T.TotalAmount, SUM(L.LineSubtotal) AS LineTotal
--   FROM `TRANSACTION` T JOIN TRANSACTION_LINE L ON L.TransactionID = T.TransactionID
--   GROUP BY T.TransactionID, T.TotalAmount
--   HAVING T.TotalAmount <> SUM(L.LineSubtotal);
-- End of 02_insert_khoi.sql
