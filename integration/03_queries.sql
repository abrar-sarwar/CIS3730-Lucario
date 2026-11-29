-- =====================================================================
--  CIS 3730 - Group Lucario - Restaurant Inventory & Sales Database
--  File   : 03_queries.sql  (Task 6 - data retrieval)
--  Target : MySQL 8.0.16+, strict mode, ONLY_FULL_GROUP_BY
--  Run after 01_create.sql and 02_insert.sql.
--
--  STATUS
--    [FINAL - Abrar Sarwar]  Q7, Q8, Q10
--    [PROVISIONAL]           Q1-Q6, Q9, Q11 - drafted by Abrar so the whole
--                            technique list can be tested end to end.
--                            Owners who must write/own the final versions:
--                            Maximilian Q1-Q3, Kimberly Q4/Q5/Q9, Khoi Q6/Q11.
--
--  Each query block lists: business question, required technique(s),
--  the SQL, and a one-sentence manager interpretation.
--
--  TECHNIQUE COVERAGE (see integration/technique_coverage.md)
--    1  WHERE compound condition .......... Q3  (also Q2)
--    2  LIKE or BETWEEN .................... Q3 BETWEEN  (Q6a BETWEEN)
--    3  Aggregate with GROUP BY ............ Q4, Q6, Q8, Q10
--    4  HAVING ............................. Q5  (also Q10)
--    5  ORDER BY on two columns ............ Q1, Q4, Q8
--    6  INNER JOIN of 3+ tables ............ Q6b (3), Q8 (5)
--    7  OUTER JOIN, unmatched rows matter .. Q7, Q5
--    8  Subquery in WHERE .................. Q2 (IN), Q9 (correlated)
--    9  Correlated subquery / ALL / ANY .... Q9
--   10  UNION .............................. Q10
-- =====================================================================

USE cis3730_lucario;

-- =====================================================================
-- Q1  [PROVISIONAL]
-- Business question : What is the current inventory count of every
--                     ingredient, and which vendor supplies it?
-- Techniques        : INNER JOIN (2 tables), ORDER BY on two columns
-- =====================================================================
SELECT  V.VendorName,
        I.IngredientID,
        I.IngredientName,
        I.CurrentStockQty,
        I.UnitOfMeasure,
        I.ReorderThreshold,
        V.Phone                 AS VendorPhone
FROM    INGREDIENT I
        INNER JOIN VENDOR V ON V.VendorID = I.VendorID
ORDER BY V.VendorName, I.IngredientName;
-- Manager: the full stock list is grouped by vendor, so one glance shows
-- what each supplier delivers and the phone number to call about it.

-- =====================================================================
-- Q2  [PROVISIONAL]
-- Business question : Which ingredients are running low and need to be
--                     reordered, and from whom?
-- Techniques        : Subquery in WHERE (IN), compound WHERE
-- Note: "low" = CurrentStockQty <= ReorderThreshold.  Items with no
--       threshold set (0) are excluded - nothing to compare against.
-- =====================================================================
SELECT  I.IngredientID,
        I.IngredientName,
        I.CurrentStockQty,
        I.ReorderThreshold,
        (I.ReorderThreshold - I.CurrentStockQty) AS Shortfall,
        I.UnitOfMeasure,
        V.VendorName,
        V.Email                                  AS OrderEmail
FROM    INGREDIENT I
        INNER JOIN VENDOR V ON V.VendorID = I.VendorID
WHERE   I.ReorderThreshold > 0
  AND   I.IngredientID IN (SELECT IngredientID
                           FROM   INGREDIENT
                           WHERE  CurrentStockQty <= ReorderThreshold)
ORDER BY Shortfall DESC, I.IngredientName;
-- Manager: these are the items to put on today's purchase orders, largest
-- shortfall first, with the vendor e-mail already attached.

-- =====================================================================
-- Q3  [PROVISIONAL]
-- Business question : Which perishable ingredients that we still have in
--                     stock will expire within the next seven days?
-- Techniques        : WHERE with compound condition (AND), BETWEEN on dates
-- Note: stock must be > 0 - an item with nothing on the shelf cannot
--       spoil, so flagging it would be noise for the kitchen manager.
-- =====================================================================
SELECT  I.IngredientID,
        I.IngredientName,
        P.ExpirationDate,
        DATEDIFF(P.ExpirationDate, CURDATE()) AS DaysLeft,
        I.CurrentStockQty,
        I.UnitOfMeasure,
        P.StorageTemperature
FROM    PERISHABLE_INGREDIENT P
        INNER JOIN INGREDIENT I ON I.IngredientID = P.IngredientID
WHERE   P.ExpirationDate BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
  AND   I.CurrentStockQty > 0
ORDER BY P.ExpirationDate, I.IngredientName;
-- Manager: use these items first (specials, staff meals) or they become
-- waste within the week.

-- =====================================================================
-- Q4  [PROVISIONAL]
-- Business question : Which vendors supply the most ingredients?
-- Techniques        : Aggregate COUNT with GROUP BY, ORDER BY two columns
-- =====================================================================
SELECT  V.VendorID,
        V.VendorName,
        COUNT(I.IngredientID)  AS IngredientsSupplied
FROM    VENDOR V
        INNER JOIN INGREDIENT I ON I.VendorID = V.VendorID
GROUP BY V.VendorID, V.VendorName
ORDER BY IngredientsSupplied DESC, V.VendorName;
-- Manager: the vendors at the top are the ones a delivery failure would
-- hurt most, so they deserve a backup supplier and the best contract terms.

-- =====================================================================
-- Q5  [PROVISIONAL]
-- Business question : Which vendors supply two or fewer ingredients
--                     (including none), and how many of their items are
--                     currently low on stock?
-- Techniques        : LEFT OUTER JOIN (vendors with zero items must appear),
--                     GROUP BY, HAVING
-- =====================================================================
SELECT  V.VendorID,
        V.VendorName,
        COUNT(I.IngredientID)                                   AS IngredientsSupplied,
        SUM(CASE WHEN I.CurrentStockQty <= I.ReorderThreshold
                 THEN 1 ELSE 0 END)                             AS LowStockItems
FROM    VENDOR V
        LEFT OUTER JOIN INGREDIENT I ON I.VendorID = V.VendorID
GROUP BY V.VendorID, V.VendorName
HAVING  COUNT(I.IngredientID) <= 2
ORDER BY IngredientsSupplied, V.VendorName;
-- Manager: these accounts are candidates for consolidation - moving their
-- one or two items to a larger vendor cuts deliveries and invoices.

-- =====================================================================
-- Q6a [PROVISIONAL]
-- Business question : What is the total revenue generated each month?
-- Techniques        : Aggregate SUM/COUNT with GROUP BY, BETWEEN on a
--                     date range (the reporting period)
-- =====================================================================
SELECT  YEAR(T.TransactionDateTime)                 AS SalesYear,
        MONTH(T.TransactionDateTime)                AS SalesMonth,
        DATE_FORMAT(T.TransactionDateTime, '%M')    AS MonthName,
        COUNT(*)                                    AS TicketCount,
        SUM(T.TotalAmount)                          AS MonthlyRevenue,
        ROUND(AVG(T.TotalAmount), 2)                AS AvgTicket
FROM    `TRANSACTION` T
WHERE   T.TransactionDateTime BETWEEN '2026-09-01 00:00:00' AND '2026-11-30 23:59:59'
GROUP BY YEAR(T.TransactionDateTime), MONTH(T.TransactionDateTime),
         DATE_FORMAT(T.TransactionDateTime, '%M')
ORDER BY SalesYear, SalesMonth;
-- Manager: revenue has grown each month of the quarter, and the average
-- ticket tells whether that growth came from more guests or bigger checks.

-- =====================================================================
-- Q6b [PROVISIONAL]
-- Business question : Which dishes generate the highest sales revenue?
-- Techniques        : INNER JOIN of three tables, SUM with GROUP BY,
--                     ORDER BY two columns
-- =====================================================================
SELECT  D.DishID,
        D.DishName,
        D.MenuCategory,
        SUM(TL.QuantitySold)        AS UnitsSold,
        SUM(TL.LineSubtotal)        AS TotalRevenue,
        COUNT(DISTINCT T.TransactionID) AS TicketsAppearingOn
FROM    `TRANSACTION` T
        INNER JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
        INNER JOIN DISH D              ON D.DishID         = TL.DishID
GROUP BY D.DishID, D.DishName, D.MenuCategory
ORDER BY TotalRevenue DESC, D.DishName;
-- Manager: the top three dishes drive most of the revenue, so their
-- ingredients should never be allowed to run out.

-- =====================================================================
-- Q7  [FINAL - Abrar Sarwar]
-- Business question : Which dishes have never been ordered by customers?
-- Techniques        : LEFT OUTER JOIN with IS NULL (the unmatched DISH
--                     rows ARE the answer - an inner join would drop them)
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
-- Q8  [FINAL - Abrar Sarwar]
-- Business question : Which ingredients are used the most each day,
--                     based on the dishes sold that day?
-- Techniques        : INNER JOIN of five tables, SUM of an expression,
--                     GROUP BY, ORDER BY on multiple columns
-- Join path (a single chain, so no row is multiplied):
--     `TRANSACTION` 1-M TRANSACTION_LINE M-1 DISH 1-M RECIPE M-1 INGREDIENT
--   Each (ticket line, recipe row) pair contributes exactly once:
--   QuantitySold x QuantityRequired = ingredient used by that line.
-- Units: grouping by IngredientID keeps every total in that ingredient's
--   own UnitOfMeasure; totals are never summed across different units.
-- Interpretation: this is ESTIMATED recipe-based consumption, not a
--   measured physical inventory count (waste, prep loss and over-portioning
--   are not captured).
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
-- burned through fastest, which is the basis for daily prep lists and for
-- reconciling expected depletion against the physical count.

-- =====================================================================
-- Q9  [PROVISIONAL - depends on INGREDIENT.UnitCost, pending group approval]
-- Business question : Which ingredients cost more per unit than the
--                     average unit cost of the other items we buy from
--                     the same vendor?
-- Techniques        : Correlated subquery (the inner AVG is re-evaluated
--                     for each outer row's VendorID), subquery in WHERE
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
                      WHERE  I2.VendorID = I.VendorID)
ORDER BY V.VendorName, I.UnitCost DESC;
-- Manager: these are each vendor's premium-priced items - the first place
-- to negotiate or to shop for an alternative supplier.

-- =====================================================================
-- Q10 [FINAL - Abrar Sarwar]
-- Business question : Which dishes have the highest and the lowest total
--                     sales quantities?
-- Techniques        : UNION, aggregate SUM with GROUP BY, subqueries
--                     (nested derived-table subquery supplies the MAX/MIN)
-- Assumptions (documented):
--   * Only dishes that have been ordered at least once are compared.
--     Never-ordered dishes (zero units) are already reported by Q7, and
--     including them would make "lowest selling" trivially the Q7 list.
--   * Ties are preserved: every dish equal to the max (or min) is returned,
--     which is why the comparison is "= (subquery)" and not LIMIT 1.
--   * UNION (not UNION ALL) is correct here: the two halves can never
--     produce the same row unless every dish sold the same amount.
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
-- Manager: one dish is the runaway favourite and should anchor the menu,
-- while the dishes tied at the bottom are the ones to promote, re-price,
-- or drop next.

-- =====================================================================
-- Q11 [PROVISIONAL - optional]
-- Business question : Which dishes earn a gross margin of at least 70%
--                     and how much gross profit has each one produced?
-- Techniques        : Expression-based WHERE with compound condition,
--                     LEFT OUTER JOIN (never-sold dishes still show margin
--                     with 0 profit), GROUP BY, ORDER BY two columns
-- =====================================================================
SELECT  D.DishID,
        D.DishName,
        D.MenuCategory,
        D.StandardPrice,
        D.CostToMake,
        ROUND((D.StandardPrice - D.CostToMake) / D.StandardPrice * 100, 1) AS MarginPct,
        COALESCE(SUM(TL.QuantitySold), 0)                                   AS UnitsSold,
        COALESCE(SUM(TL.QuantitySold), 0) * (D.StandardPrice - D.CostToMake) AS GrossProfit
FROM    DISH D
        LEFT OUTER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
WHERE   (D.StandardPrice - D.CostToMake) / D.StandardPrice >= 0.70
  AND   D.MenuCategory <> 'Beverage'
GROUP BY D.DishID, D.DishName, D.MenuCategory, D.StandardPrice, D.CostToMake
ORDER BY GrossProfit DESC, MarginPct DESC;
-- Manager: high-margin food items with low units sold are the ones worth
-- a server upsell push; high margin AND high volume are the menu's stars.

-- End of 03_queries.sql
