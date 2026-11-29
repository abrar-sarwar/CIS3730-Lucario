-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 03_queries_kimberly.sql
--  Author : Kimberly Sanchez-Lozada  (Task 6 - Q4, Q5, Q9)
--  Status : TEMPLATE - write each query, test with Ctrl+Enter on the full
--           database, then paste over the matching [PROVISIONAL] block in
--           integration/03_queries.sql.
--  Each block needs: number, business question, technique(s), SQL with
--  clear aliases and a meaningful ORDER BY, one-sentence interpretation.
--  Strict mode / ONLY_FULL_GROUP_BY: every non-aggregated SELECT column
--  must appear in GROUP BY.
-- =====================================================================

USE cis3730_lucario;

-- =====================================================================
-- Q4
-- Business question : Which vendors supply the most ingredients?
-- Techniques        : Aggregate COUNT with GROUP BY, ORDER BY two columns
-- =====================================================================
SELECT  V.VendorID,
        V.VendorName,
        COUNT(I.IngredientID)  AS IngredientsSupplied
FROM    VENDOR V
        INNER JOIN INGREDIENT I ON I.VendorID = V.VendorID
GROUP BY /* TODO: V.VendorID, V.VendorName */ V.VendorID, V.VendorName
ORDER BY /* TODO: IngredientsSupplied DESC, V.VendorName */ 1;
-- Manager: TODO one sentence.

-- =====================================================================
-- Q5
-- Business question : Which vendors supply two or fewer ingredients
--                     (including none), and how many of their items are
--                     currently low on stock?
-- Techniques        : LEFT OUTER JOIN (vendors with zero items must
--                     appear), GROUP BY, HAVING
-- Note: COUNT(I.IngredientID), not COUNT(*): an unmatched vendor's NULL
--       row must count as 0.
-- =====================================================================
SELECT  V.VendorID,
        V.VendorName,
        COUNT(I.IngredientID)                                   AS IngredientsSupplied,
        SUM(CASE WHEN /* TODO low-stock test */ I.CurrentStockQty <= I.ReorderThreshold
                 THEN 1 ELSE 0 END)                             AS LowStockItems
FROM    VENDOR V
        LEFT OUTER JOIN INGREDIENT I ON I.VendorID = V.VendorID
GROUP BY V.VendorID, V.VendorName
HAVING  /* TODO */ COUNT(I.IngredientID) <= 2
ORDER BY IngredientsSupplied, V.VendorName;
-- Manager: TODO one sentence.

-- =====================================================================
-- Q9   *** DEPENDS ON DECISION 1 (INGREDIENT.UnitCost) - coordinate with
--          Maximilian before finalizing; see kimberly_contribution/README.md ***
-- Business question : Which ingredients cost more per unit than the
--                     average unit cost of the items we buy from the same
--                     vendor?
-- Techniques        : Correlated subquery (inner AVG re-evaluated for each
--                     outer row's VendorID), subquery in WHERE
-- =====================================================================
SELECT  V.VendorName,
        I.IngredientID,
        I.IngredientName,
        I.UnitOfMeasure,
        I.UnitCost,
        (SELECT ROUND(AVG(I2.UnitCost), 2)
         FROM   INGREDIENT I2
         WHERE  I2.VendorID = I.VendorID)      AS VendorAvgUnitCost
FROM    INGREDIENT I
        INNER JOIN VENDOR V ON V.VendorID = I.VendorID
WHERE   I.UnitCost > (SELECT AVG(I2.UnitCost)
                      FROM   INGREDIENT I2
                      WHERE  /* TODO: correlate on the outer row's vendor */ I2.VendorID = I.VendorID)
ORDER BY V.VendorName, I.UnitCost DESC;
-- Manager: TODO one sentence.
-- If Decision 1 REJECTS UnitCost, replace this with another correlated
-- subquery question, e.g. ingredients whose CurrentStockQty is below the
-- average CurrentStockQty of their vendor's items.

-- End of 03_queries_kimberly.sql
