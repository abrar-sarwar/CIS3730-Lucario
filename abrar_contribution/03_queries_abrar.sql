-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 03_queries_abrar.sql
--  Author : Abrar Sarwar   (Phase 3, Task 6 - Q7, Q8, Q10)
--  Target : MySQL 8.0.16+, strict mode, ONLY_FULL_GROUP_BY
--  Tested : integration/ test database, all three return correct rows
--           (see testing/test_results.md).
--
--  Paste these three blocks into the group 03_queries.sql in numeric order.
--  Table/column names follow the Deliverable 1 proposal exactly.
-- =====================================================================

USE cis3730_lucario;

-- =====================================================================
-- Q7
-- Business question : Which dishes have never been ordered by customers?
-- Techniques        : LEFT OUTER JOIN, IS NULL
--   DISH is the preserved (left) table; a dish with no matching
--   TRANSACTION_LINE row comes back with NULLs on the right-hand side,
--   and those NULL rows ARE the answer.  An inner join would silently
--   drop them, which is why the outer join is essential here.
-- =====================================================================
SELECT  D.DishID,
        D.DishName,
        D.MenuCategory,
        D.StandardPrice
FROM    DISH D
        LEFT OUTER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
WHERE   TL.TransactionID IS NULL
ORDER BY D.MenuCategory, D.StandardPrice DESC, D.DishName;
-- Manager: these dishes have produced zero sales, so they are the first
-- candidates to be re-priced, re-positioned on the menu, or removed to
-- stop buying ingredients nobody is eating.

-- =====================================================================
-- Q8
-- Business question : Which ingredients are used the most each day,
--                     based on the dishes sold that day?
-- Techniques        : INNER JOIN of five tables, SUM of an expression,
--                     GROUP BY, ORDER BY on multiple columns
-- Join path (one chain, every table joined on its key, so no row is
-- multiplied):
--   `TRANSACTION` 1-M TRANSACTION_LINE M-1 DISH 1-M RECIPE M-1 INGREDIENT
--   Each (ticket line, recipe row) pair appears exactly once and
--   contributes QuantitySold x QuantityRequired.
-- Units: grouping by IngredientID keeps each total in that ingredient's
--   own UnitOfMeasure (lb, oz, each ...).  Different units are never
--   added together.
-- Interpretation: ESTIMATED recipe-based consumption, not a physical
--   inventory count.  Waste, prep loss and over-portioning are not in it.
-- =====================================================================
SELECT  DATE(T.TransactionDateTime)                 AS SalesDate,
        I.IngredientID,
        I.IngredientName,
        I.UnitOfMeasure,
        SUM(TL.QuantitySold * R.QuantityRequired)   AS TotalIngredientUsed
FROM    `TRANSACTION` T
        INNER JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
        INNER JOIN DISH D              ON D.DishID         = TL.DishID
        INNER JOIN RECIPE R            ON R.DishID         = D.DishID
        INNER JOIN INGREDIENT I        ON I.IngredientID   = R.IngredientID
GROUP BY DATE(T.TransactionDateTime), I.IngredientID, I.IngredientName, I.UnitOfMeasure
ORDER BY SalesDate, TotalIngredientUsed DESC, I.IngredientName;
-- Manager: for each service day this shows which ingredients the kitchen
-- burned through fastest, which drives the daily prep list and lets the
-- kitchen manager compare expected depletion with the physical count.
--
-- Live-demo tip: the full result is one row per ingredient per day (316
-- rows on the test data).  To keep one screen in DBeaver, add a filter
-- for a single busy day (2026-11-26 has two tickets) before GROUP BY:
--     WHERE DATE(T.TransactionDateTime) = '2026-11-26'

-- =====================================================================
-- Q10
-- Business question : Which dishes have the highest and the lowest total
--                     sales quantities?
-- Techniques        : UNION, aggregate SUM with GROUP BY, subqueries
--   The MAX/MIN per-dish total comes from a nested derived-table
--   subquery; each half of the UNION keeps the dishes whose total equals
--   it, so ties are preserved instead of picked arbitrarily by LIMIT 1.
-- Assumptions (documented):
--   * Only dishes ordered at least once are compared.  Never-ordered
--     dishes are reported by Q7; including them would make "lowest
--     selling" simply repeat Q7 with zeros.
--   * UNION (not UNION ALL) is correct: a dish can be in both halves only
--     if every dish sold the same amount, in which case one row is right.
--   * ORDER BY applies to the combined result and uses the column aliases
--     of the first SELECT.
-- =====================================================================
SELECT  D.DishID,
        D.DishName,
        SUM(TL.QuantitySold)    AS TotalQuantitySold,
        'Highest Selling'       AS SalesCategory
FROM    DISH D
        INNER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
GROUP BY D.DishID, D.DishName
HAVING  SUM(TL.QuantitySold) = (SELECT MAX(DT.UnitsSold)
                                FROM (SELECT SUM(QuantitySold) AS UnitsSold
                                      FROM   TRANSACTION_LINE
                                      GROUP BY DishID) AS DT)
UNION
SELECT  D.DishID,
        D.DishName,
        SUM(TL.QuantitySold)    AS TotalQuantitySold,
        'Lowest Selling'        AS SalesCategory
FROM    DISH D
        INNER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
GROUP BY D.DishID, D.DishName
HAVING  SUM(TL.QuantitySold) = (SELECT MIN(DT.UnitsSold)
                                FROM (SELECT SUM(QuantitySold) AS UnitsSold
                                      FROM   TRANSACTION_LINE
                                      GROUP BY DishID) AS DT)
ORDER BY TotalQuantitySold DESC, DishName;
-- Manager: one dish is the runaway favourite and should anchor the menu
-- and the purchasing plan, while the dishes tied at the bottom are the
-- ones to promote, re-price, or drop next.

-- End of 03_queries_abrar.sql
