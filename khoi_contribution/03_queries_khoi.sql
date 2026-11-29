-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 03_queries_khoi.sql
--  Author : Khoi Truong  (Task 6 - Q6a, Q6b, Q11 optional)
--  Status : TEMPLATE - write each query, test with Ctrl+Enter on the full
--           database, then paste over the matching [PROVISIONAL] block in
--           integration/03_queries.sql.
--  Strict mode / ONLY_FULL_GROUP_BY: group by the same expressions you
--  select.  `TRANSACTION` always in backticks.
-- =====================================================================

USE cis3730_lucario;

-- =====================================================================
-- Q6a
-- Business question : What is the total revenue generated each month?
-- Techniques        : Aggregate SUM/COUNT with GROUP BY, BETWEEN on the
--                     reporting period
-- =====================================================================
SELECT  YEAR(T.TransactionDateTime)                 AS SalesYear,
        MONTH(T.TransactionDateTime)                AS SalesMonth,
        -- TODO: month name, ticket count, SUM(TotalAmount) AS MonthlyRevenue,
        --       ROUND(AVG(TotalAmount), 2) AS AvgTicket
        COUNT(*)                                    AS TicketCount
FROM    `TRANSACTION` T
WHERE   T.TransactionDateTime BETWEEN /* TODO period start */ '2026-09-01 00:00:00'
                                 AND /* TODO period end   */ '2026-11-30 23:59:59'
GROUP BY YEAR(T.TransactionDateTime), MONTH(T.TransactionDateTime)
ORDER BY SalesYear, SalesMonth;
-- Manager: TODO one sentence.

-- =====================================================================
-- Q6b
-- Business question : Which dishes generate the highest sales revenue?
-- Techniques        : INNER JOIN of three tables, SUM with GROUP BY,
--                     ORDER BY two columns
-- =====================================================================
SELECT  D.DishID,
        D.DishName,
        D.MenuCategory,
        -- TODO: SUM(TL.QuantitySold) AS UnitsSold, SUM(TL.LineSubtotal) AS TotalRevenue,
        --       COUNT(DISTINCT T.TransactionID) AS TicketsAppearingOn
        1 AS TODO_placeholder
FROM    `TRANSACTION` T
        INNER JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
        INNER JOIN DISH D              ON D.DishID         = TL.DishID
GROUP BY D.DishID, D.DishName, D.MenuCategory
ORDER BY /* TODO: TotalRevenue DESC, D.DishName */ 1;
-- Manager: TODO one sentence.

-- =====================================================================
-- Q11  (optional)
-- Business question : Which dishes earn a gross margin of at least 70%
--                     and how much gross profit has each produced?
-- Techniques        : Expression-based compound WHERE, LEFT OUTER JOIN
--                     (never-sold dishes still appear with 0), GROUP BY
-- =====================================================================
SELECT  D.DishID,
        D.DishName,
        D.StandardPrice,
        D.CostToMake,
        ROUND((D.StandardPrice - D.CostToMake) / D.StandardPrice * 100, 1)  AS MarginPct,
        COALESCE(SUM(TL.QuantitySold), 0)                                    AS UnitsSold,
        COALESCE(SUM(TL.QuantitySold), 0) * (D.StandardPrice - D.CostToMake) AS GrossProfit
FROM    DISH D
        LEFT OUTER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
WHERE   /* TODO margin threshold */ (D.StandardPrice - D.CostToMake) / D.StandardPrice >= 0.70
  AND   /* TODO second condition, e.g. exclude beverages */ D.MenuCategory <> 'Beverage'
GROUP BY D.DishID, D.DishName, D.StandardPrice, D.CostToMake
ORDER BY GrossProfit DESC, MarginPct DESC;
-- Manager: TODO one sentence.

-- End of 03_queries_khoi.sql
