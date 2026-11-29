-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 03_queries_maximilian.sql
--  Author : Maximilian Shenise  (Task 6 - Q1, Q2, Q3)
--  Status : TEMPLATE - write each query, test it with Ctrl+Enter on the
--           full database, then paste the block over the matching
--           [PROVISIONAL] block in integration/03_queries.sql.
--  Each block needs: number, business question, technique(s), SQL with
--  clear aliases and a meaningful ORDER BY, one-sentence interpretation.
--  A provisional draft exists in integration/03_queries.sql for reference;
--  you must understand and own whatever you submit.
-- =====================================================================

USE cis3730_lucario;

-- =====================================================================
-- Q1
-- Business question : What is the current inventory count of every
--                     ingredient, and which vendor supplies it?
-- Techniques        : INNER JOIN (INGREDIENT - VENDOR),
--                     ORDER BY on two columns
-- =====================================================================
SELECT  -- TODO: VendorName, IngredientID, IngredientName, CurrentStockQty,
        --       UnitOfMeasure, ReorderThreshold, vendor phone
        1
FROM    INGREDIENT I
        INNER JOIN VENDOR V ON V.VendorID = I.VendorID
ORDER BY /* TODO: V.VendorName, I.IngredientName */ 1;
-- Manager: TODO one sentence.

-- =====================================================================
-- Q2
-- Business question : Which ingredients are at or below their reorder
--                     threshold, and from which vendor do we reorder?
-- Techniques        : Subquery in WHERE (IN), compound WHERE
-- Note: "low" = CurrentStockQty <= ReorderThreshold (Decision 6).
-- =====================================================================
SELECT  -- TODO: IngredientID, IngredientName, CurrentStockQty, ReorderThreshold,
        --       (ReorderThreshold - CurrentStockQty) AS Shortfall, UnitOfMeasure,
        --       VendorName, vendor e-mail
        1
FROM    INGREDIENT I
        INNER JOIN VENDOR V ON V.VendorID = I.VendorID
WHERE   I.ReorderThreshold > 0
  AND   I.IngredientID IN (SELECT IngredientID
                           FROM   INGREDIENT
                           WHERE  /* TODO */ CurrentStockQty <= ReorderThreshold)
ORDER BY /* TODO: Shortfall DESC, I.IngredientName */ 1;
-- Manager: TODO one sentence.

-- =====================================================================
-- Q3
-- Business question : Which perishable ingredients that we still have in
--                     stock will expire within the next seven days?
-- Techniques        : WHERE with compound condition (AND), BETWEEN on dates
-- Note: stock > 0 matters - an empty shelf cannot spoil.
-- =====================================================================
SELECT  -- TODO: IngredientID, IngredientName, ExpirationDate,
        --       DATEDIFF(ExpirationDate, CURDATE()) AS DaysLeft,
        --       CurrentStockQty, UnitOfMeasure, StorageTemperature
        1
FROM    PERISHABLE_INGREDIENT P
        INNER JOIN INGREDIENT I ON I.IngredientID = P.IngredientID
WHERE   P.ExpirationDate BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
  AND   /* TODO */ I.CurrentStockQty > 0
ORDER BY /* TODO: P.ExpirationDate, I.IngredientName */ 1;
-- Manager: TODO one sentence.

-- End of 03_queries_maximilian.sql
