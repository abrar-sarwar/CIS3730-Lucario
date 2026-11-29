-- =====================================================================
--  CIS 3730 - Group Lucario
--  File : 04_verify.sql  (end-to-end integration checks)
--  Run after 03_queries.sql.  Every check prints PASS or FAIL in one
--  result set so a single DBeaver screenshot proves the database is
--  consistent.  Section B prints the row-count table the report needs.
--  Nothing here modifies data.
-- =====================================================================

USE cis3730_lucario;

-- ---------------------------------------------------------------------
--  A. Integrity checks  (expect every Status = PASS)
-- ---------------------------------------------------------------------
SELECT  1 AS CheckNo, 'All eight tables exist' AS CheckName, '8' AS Expected,
        CAST(c.n AS CHAR) AS Actual, IF(c.n = 8, 'PASS', 'FAIL') AS Status
FROM (SELECT COUNT(*) AS n FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE()
        AND UPPER(TABLE_NAME) IN ('VENDOR','INGREDIENT','PERISHABLE_INGREDIENT','DRY_GOOD',
                                  'DISH','RECIPE','TRANSACTION','TRANSACTION_LINE')) AS c
UNION ALL
SELECT 2, 'All tables use InnoDB', '8', CAST(c.n AS CHAR), IF(c.n = 8, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND ENGINE = 'InnoDB') AS c
UNION ALL
SELECT 3, 'VENDOR rows >= 10', '>=10', CAST(c.n AS CHAR), IF(c.n >= 10, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM VENDOR) AS c
UNION ALL
SELECT 4, 'INGREDIENT rows >= 20', '>=20', CAST(c.n AS CHAR), IF(c.n >= 20, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM INGREDIENT) AS c
UNION ALL
SELECT 5, 'PERISHABLE_INGREDIENT rows >= 10', '>=10', CAST(c.n AS CHAR), IF(c.n >= 10, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM PERISHABLE_INGREDIENT) AS c
UNION ALL
SELECT 6, 'DRY_GOOD rows >= 10', '>=10', CAST(c.n AS CHAR), IF(c.n >= 10, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM DRY_GOOD) AS c
UNION ALL
SELECT 7, 'DISH rows >= 12', '>=12', CAST(c.n AS CHAR), IF(c.n >= 12, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM DISH) AS c
UNION ALL
SELECT 8, 'RECIPE rows >= 30', '>=30', CAST(c.n AS CHAR), IF(c.n >= 30, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM RECIPE) AS c
UNION ALL
SELECT 9, 'TRANSACTION rows >= 24', '>=24', CAST(c.n AS CHAR), IF(c.n >= 24, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM `TRANSACTION`) AS c
UNION ALL
SELECT 10, 'TRANSACTION_LINE rows >= 40', '>=40', CAST(c.n AS CHAR), IF(c.n >= 40, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM TRANSACTION_LINE) AS c
UNION ALL
SELECT 11, 'FK orphans: INGREDIENT.VendorID', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM INGREDIENT I LEFT JOIN VENDOR V ON V.VendorID = I.VendorID
      WHERE V.VendorID IS NULL) AS c
UNION ALL
SELECT 12, 'FK orphans: PERISHABLE_INGREDIENT.IngredientID', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM PERISHABLE_INGREDIENT P LEFT JOIN INGREDIENT I ON I.IngredientID = P.IngredientID
      WHERE I.IngredientID IS NULL) AS c
UNION ALL
SELECT 13, 'FK orphans: DRY_GOOD.IngredientID', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM DRY_GOOD G LEFT JOIN INGREDIENT I ON I.IngredientID = G.IngredientID
      WHERE I.IngredientID IS NULL) AS c
UNION ALL
SELECT 14, 'FK orphans: RECIPE.DishID / IngredientID', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM RECIPE R
      LEFT JOIN DISH D ON D.DishID = R.DishID
      LEFT JOIN INGREDIENT I ON I.IngredientID = R.IngredientID
      WHERE D.DishID IS NULL OR I.IngredientID IS NULL) AS c
UNION ALL
SELECT 15, 'FK orphans: TRANSACTION_LINE.TransactionID / DishID', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM TRANSACTION_LINE TL
      LEFT JOIN `TRANSACTION` T ON T.TransactionID = TL.TransactionID
      LEFT JOIN DISH D ON D.DishID = TL.DishID
      WHERE T.TransactionID IS NULL OR D.DishID IS NULL) AS c
UNION ALL
SELECT 16, 'Duplicate PKs in composite-key tables', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT (SELECT COUNT(*) FROM (SELECT TransactionID, DishID FROM TRANSACTION_LINE
                                    GROUP BY TransactionID, DishID HAVING COUNT(*) > 1) AS d1)
           + (SELECT COUNT(*) FROM (SELECT DishID, IngredientID FROM RECIPE
                                    GROUP BY DishID, IngredientID HAVING COUNT(*) > 1) AS d2) AS n) AS c
UNION ALL
SELECT 17, 'Ingredients in NO subtype (total specialization)', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM INGREDIENT I
      LEFT JOIN PERISHABLE_INGREDIENT P ON P.IngredientID = I.IngredientID
      LEFT JOIN DRY_GOOD G ON G.IngredientID = I.IngredientID
      WHERE P.IngredientID IS NULL AND G.IngredientID IS NULL) AS c
UNION ALL
SELECT 18, 'Ingredients in BOTH subtypes (disjointness)', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM PERISHABLE_INGREDIENT P
      INNER JOIN DRY_GOOD G ON G.IngredientID = P.IngredientID) AS c
UNION ALL
SELECT 19, 'Transactions with zero lines (mandatory participation)', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM `TRANSACTION` T
      LEFT JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
      WHERE TL.DishID IS NULL) AS c
UNION ALL
SELECT 20, 'Dishes with zero recipe rows (mandatory participation)', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM DISH D
      LEFT JOIN RECIPE R ON R.DishID = D.DishID
      WHERE R.IngredientID IS NULL) AS c
UNION ALL
SELECT 21, 'LineSubtotal <> QuantitySold * StandardPrice', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM TRANSACTION_LINE TL
      INNER JOIN DISH D ON D.DishID = TL.DishID
      WHERE TL.LineSubtotal <> TL.QuantitySold * D.StandardPrice) AS c
UNION ALL
SELECT 22, 'TotalAmount <> SUM(LineSubtotal)', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM `TRANSACTION` T
      INNER JOIN (SELECT TransactionID, SUM(LineSubtotal) AS LineTotal
                  FROM TRANSACTION_LINE GROUP BY TransactionID) AS L
              ON L.TransactionID = T.TransactionID
      WHERE T.TotalAmount <> L.LineTotal) AS c
UNION ALL
SELECT 23, 'Transactions span >= 3 distinct months', '>=3', CAST(c.n AS CHAR), IF(c.n >= 3, 'PASS', 'FAIL')
FROM (SELECT COUNT(DISTINCT DATE_FORMAT(TransactionDateTime, '%Y-%m')) AS n FROM `TRANSACTION`) AS c
UNION ALL
SELECT 24, 'Q7: never-ordered dishes >= 2', '>=2', CAST(c.n AS CHAR), IF(c.n >= 2, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM DISH D
      LEFT JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
      WHERE TL.TransactionID IS NULL) AS c
UNION ALL
SELECT 25, 'Q8: daily ingredient-consumption rows > 0', '>0', CAST(c.n AS CHAR), IF(c.n > 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM (
        SELECT DATE(T.TransactionDateTime) AS d, I.IngredientID
        FROM `TRANSACTION` T
        INNER JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
        INNER JOIN DISH D ON D.DishID = TL.DishID
        INNER JOIN RECIPE R ON R.DishID = D.DishID
        INNER JOIN INGREDIENT I ON I.IngredientID = R.IngredientID
        GROUP BY DATE(T.TransactionDateTime), I.IngredientID) AS q8) AS c
UNION ALL
SELECT 26, 'Q8: join does not multiply rows (SUM qty = raw qty)', '0', CAST(c.n AS CHAR), IF(c.n = 0, 'PASS', 'FAIL')
FROM (SELECT ABS(
        (SELECT SUM(TL.QuantitySold * R.QuantityRequired)
         FROM TRANSACTION_LINE TL INNER JOIN RECIPE R ON R.DishID = TL.DishID)
      - (SELECT SUM(TL.QuantitySold * R.QuantityRequired)
         FROM `TRANSACTION` T
         INNER JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
         INNER JOIN DISH D ON D.DishID = TL.DishID
         INNER JOIN RECIPE R ON R.DishID = D.DishID
         INNER JOIN INGREDIENT I ON I.IngredientID = R.IngredientID)) AS n) AS c
UNION ALL
SELECT 27, 'Q10: highest total > lowest total', 'max > min',
       CONCAT(c.mx, ' > ', c.mn), IF(c.mx > c.mn, 'PASS', 'FAIL')
FROM (SELECT MAX(s.u) AS mx, MIN(s.u) AS mn
      FROM (SELECT SUM(QuantitySold) AS u FROM TRANSACTION_LINE GROUP BY DishID) AS s) AS c
UNION ALL
SELECT 28, 'Q3: perishables expiring within 7 days (stock > 0) > 0', '>0', CAST(c.n AS CHAR), IF(c.n > 0, 'PASS', 'FAIL')
FROM (SELECT COUNT(*) AS n FROM PERISHABLE_INGREDIENT P
      INNER JOIN INGREDIENT I ON I.IngredientID = P.IngredientID
      WHERE P.ExpirationDate BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
        AND I.CurrentStockQty > 0) AS c
UNION ALL
SELECT 29, 'Session sql_mode includes STRICT_TRANS_TABLES', 'yes',
       IF(@@sql_mode LIKE '%STRICT_TRANS_TABLES%', 'yes', 'no'),
       IF(@@sql_mode LIKE '%STRICT_TRANS_TABLES%', 'PASS', 'FAIL')
UNION ALL
SELECT 30, 'Session sql_mode includes ONLY_FULL_GROUP_BY', 'yes',
       IF(@@sql_mode LIKE '%ONLY_FULL_GROUP_BY%', 'yes', 'no'),
       IF(@@sql_mode LIKE '%ONLY_FULL_GROUP_BY%', 'PASS', 'FAIL');

-- ---------------------------------------------------------------------
--  B. Row count per table  (screenshot this for the report's
--     Implementation section:  SELECT COUNT(*) per table)
-- ---------------------------------------------------------------------
SELECT 'VENDOR'                AS TableName, COUNT(*) AS RowCount_ FROM VENDOR
UNION ALL SELECT 'INGREDIENT',            COUNT(*) FROM INGREDIENT
UNION ALL SELECT 'PERISHABLE_INGREDIENT', COUNT(*) FROM PERISHABLE_INGREDIENT
UNION ALL SELECT 'DRY_GOOD',              COUNT(*) FROM DRY_GOOD
UNION ALL SELECT 'DISH',                  COUNT(*) FROM DISH
UNION ALL SELECT 'RECIPE',                COUNT(*) FROM RECIPE
UNION ALL SELECT 'TRANSACTION',           COUNT(*) FROM `TRANSACTION`
UNION ALL SELECT 'TRANSACTION_LINE',      COUNT(*) FROM TRANSACTION_LINE;

-- ---------------------------------------------------------------------
--  C. Constraint inventory (proves named PK/FK/CHECK/UNIQUE constraints)
-- ---------------------------------------------------------------------
SELECT  TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM    information_schema.TABLE_CONSTRAINTS
WHERE   TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, FIELD(CONSTRAINT_TYPE,'PRIMARY KEY','FOREIGN KEY','UNIQUE','CHECK'), CONSTRAINT_NAME;

-- ---------------------------------------------------------------------
--  D. Negative tests: each statement below MUST FAIL.  They are commented
--     out so the script runs clean; run one at a time in DBeaver to show
--     the constraints working.
-- ---------------------------------------------------------------------
-- INSERT INTO DISH VALUES (99, 'Bad Dish', 'Entree', 0.00, 0.00);            -- DISH_Price_CK
-- INSERT INTO DISH VALUES (99, 'Bad Dish', 'Entree', 5.00, 6.00);            -- DISH_Cost_CK
-- INSERT INTO DISH VALUES (99, 'Bad Dish', 'Brunch', 5.00, 1.00);            -- DISH_Category_CK
-- INSERT INTO TRANSACTION_LINE VALUES (1001, 4, 1, 14.00);                   -- TRANSACTION_LINE_PK (duplicate)
-- INSERT INTO TRANSACTION_LINE VALUES (1001, 99, 1, 14.00);                  -- TRANSACTION_LINE_DISH_FK
-- INSERT INTO TRANSACTION_LINE VALUES (9999, 4, 1, 14.00);                   -- TRANSACTION_LINE_TRANSACTION_FK
-- INSERT INTO TRANSACTION_LINE VALUES (1001, 9, 0, 15.50);                   -- TRANSACTION_LINE_Qty_CK
-- INSERT INTO TRANSACTION_LINE VALUES (1001, 9, 1, -1.00);                   -- TRANSACTION_LINE_Subtotal_CK
-- DELETE FROM DISH WHERE DishID = 4;                                         -- blocked: child rows exist

-- End of 04_verify.sql
