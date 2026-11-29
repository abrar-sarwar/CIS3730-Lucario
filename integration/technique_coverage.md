# SQL Technique Coverage Matrix — Group Lucario

Task 6 requires that the ten queries, together, demonstrate each of the ten
techniques below at least once, and that every technique is **essential** to
its business question rather than decorative. The matrix maps each required
technique to the queries in `integration/03_queries.sql` (and
`abrar_contribution/03_queries_abrar.sql` for Q7, Q8, Q10).

Legend: **P** = primary query that satisfies the requirement. s = also present.
Status: Q7, Q8, Q10 are final (Abrar). All other queries are provisional
drafts for group review.

| # | Required technique | Q1 | Q2 | Q3 | Q4 | Q5 | Q6a | Q6b | Q7 | Q8 | Q9 | Q10 | Q11 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | WHERE with a compound condition | | s | **P** | | | | | | | | | s |
| 2 | LIKE or BETWEEN | | | **P** (BETWEEN) | | | s (BETWEEN) | | | | | | |
| 3 | Aggregate with GROUP BY | | | | **P** | s | s | s | | s | | s | s |
| 4 | HAVING | | | | | **P** | | | | | | s | |
| 5 | ORDER BY on two columns | **P** | s | s | s | s | s | s | s | s | s | s | s |
| 6 | INNER JOIN of three or more tables | | | | | | | s (3) | | **P** (5) | | | |
| 7 | OUTER JOIN where unmatched rows matter | | | | | s | | | **P** | | | | s |
| 8 | Subquery in WHERE | | **P** (IN) | | | | | | | | s | s (HAVING) | |
| 9 | Correlated subquery or ALL/ANY | | | | | | | | | | **P** | | |
| 10 | UNION | | | | | | | | | | | **P** | |

## Why each technique is essential, not decorative

| # | Technique | Query | Why the question cannot be answered without it |
|---|---|---|---|
| 1 | Compound WHERE | Q3 | "Expiring within 7 days **and** still in stock": without `CurrentStockQty > 0` the list includes items with nothing on the shelf, which cannot spoil. |
| 2 | BETWEEN | Q3 | A date **window** (today through today + 7) is the literal business question. |
| 3 | GROUP BY + COUNT | Q4 | "Which vendors supply the most ingredients" is a count per vendor; there is no per-row answer. |
| 4 | HAVING | Q5 | The filter is on the aggregate (`COUNT(...) <= 2`); WHERE cannot see a group's count. |
| 5 | ORDER BY two columns | Q1 | Stock list grouped by vendor then ingredient so one vendor's items sit together in a usable order (a phone call per vendor). Q4 uses it to break ties in a ranking deterministically. |
| 6 | 3+ table INNER JOIN | Q8 | Date lives in `TRANSACTION`, quantity sold in `TRANSACTION_LINE`, quantity required in `RECIPE`, name and unit in `INGREDIENT`; the five-table chain is the only path from a ticket to an ingredient. |
| 7 | OUTER JOIN | Q7 | The dishes with **no** matching line are the answer; an inner join returns only sold dishes. Q5 likewise needs vendors with zero ingredients to appear. |
| 8 | Subquery in WHERE | Q2 | The low-stock set is defined once in the subquery and the outer query enriches it with vendor contact data. |
| 9 | Correlated subquery | Q9 | "More expensive than the average **of the same vendor**" re-computes the average per outer row; a plain subquery would compare against one global average. |
| 10 | UNION | Q10 | Two different filters (equal to the max, equal to the min) must appear in one result with a tag column; UNION is the construct for combining them while keeping ties. |

## Schema dependency to flag

Q9 depends on `INGREDIENT.UnitCost`, an attribute **not in the Deliverable 1
proposal**. It is included in the provisional DDL and data, clearly commented
as provisional. The group must either (a) adopt `UnitCost DECIMAL(8,2)` on
INGREDIENT and add it to the ERD and data dictionary, or (b) drop it and
replace Q9 with a different correlated-subquery question (for example,
"ingredients whose stock is below the average stock of their vendor's
items", which needs no new attribute).

## Proposal business questions → implemented queries

| Proposal question | Query |
|---|---|
| 1 Current inventory count on each ingredient | Q1 |
| 2 Ingredients running low / need reorder | Q2 |
| 3 Ingredients expiring within the next week | Q3 |
| 4 Vendors supplying the most ingredients | Q4 (Q5 shows the opposite end) |
| 5 Total monthly revenue | Q6a |
| 6 Dishes with the highest sales revenue | Q6b |
| 7 Dishes never ordered | Q7 |
| 8 Ingredients used most per day from dishes sold | Q8 |
| (added) Ingredient cost vs. vendor average | Q9 |
| (added) Highest- and lowest-selling dishes | Q10 |
| (optional) High-margin dishes | Q11 |
