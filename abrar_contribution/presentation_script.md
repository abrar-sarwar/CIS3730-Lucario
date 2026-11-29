# Presentation Script — Slides 6 & 7 (Abrar Sarwar)

Target: ~2 minutes total (≈ 70 s for slide 6, ≈ 50 s for slide 7). About 350 spoken words, which is two minutes at a normal presenting pace; the stage directions in italics are not spoken.  
Before the slot: database loaded, DBeaver open on `03_queries.sql`, connection to `cis3730_lucario` tested, backup screenshots in the deck.

---

## Slide 6 — Live DBeaver demonstration (≈ 70 seconds)

*(Click into Q7, Ctrl+Enter.)*

"Three queries a manager would actually run. First, **dishes never ordered**. A LEFT OUTER JOIN from DISH to TRANSACTION_LINE keeps every dish, and WHERE IS NULL keeps the ones with no sale. An inner join would hide exactly those rows. Three dishes come back, and they are the candidates to re-price or cut."

*(Run Q8 with the one-day filter for 2026-11-26.)*

"Second, **daily ingredient usage**. Five tables in one chain, ticket to line to dish to recipe to ingredient, summing quantity sold times quantity required, grouped by day and ingredient. Grouping by ingredient keeps each total in its own unit, so pounds are never added to ounces. On this day: about three pounds of flour and six lemons. It is a recipe-based estimate, not a physical count, but it sets tomorrow's prep list."

*(Run Q10.)*

"Third, **best and worst sellers together**. Two GROUP BY queries, one matching the maximum and one the minimum, joined with UNION. Because we compare to a subquery instead of LIMIT 1, ties survive: pizza wins at 31 units, and two dishes tie at the bottom with two each."

## Slide 7 — Lessons learned (≈ 50 seconds)

"Five things we learned.

**Foreign keys are the backbone.** Every line must point at a real ticket and a real dish; we proved it by inserting bad rows and watching MySQL reject them.

**Composite primary keys** on RECIPE and TRANSACTION_LINE make a duplicate line impossible by design.

**Order matters.** Parents before children for CREATE and INSERT, children first for DROP; TRANSACTION_LINE comes last because it has two parents.

**Design the data for the questions.** Q7 needs dishes nobody bought and Q10 needs a tie, so we built the data backwards from the queries and generated the totals with a script.

**Test from zero.** Drop the database, run all three scripts, then thirty verification checks, so the grader runs what we ran. And we kept the proposal's names in the ERD, the schema and the SQL, flagging the one attribute we added instead of changing the diagram quietly."

---

## Five likely instructor questions, with answers

**1. Why a LEFT OUTER JOIN in Q7 instead of `NOT IN (SELECT DishID FROM TRANSACTION_LINE)`?**  
Both give the same answer on this data. The outer join is the technique the rubric asks for, and it is safer: `NOT IN` returns no rows at all if the subquery ever contains a NULL, whereas the outer join with `IS NULL` is not affected. `DishID` is NOT NULL here, so `NOT IN` would also work, and `NOT EXISTS` is a third correct option.

**2. In Q8, how do you know the five-table join is not double-counting?**  
Each join is on a key: line to ticket on `TransactionID`, line to dish on `DishID`, recipe to dish on `DishID`, recipe to ingredient on `IngredientID`. The only fan-out is dish → recipe, and that is intended: one line for a pizza should produce one row per pizza ingredient. Our verify script compares the five-table total with a direct `TRANSACTION_LINE × RECIPE` total and they match exactly. If a table were joined without its key, the row count would explode and the two totals would differ.

**3. Why does Q10 use `HAVING SUM(...) = (subquery)` rather than `ORDER BY … LIMIT 1`?**  
`LIMIT 1` picks one arbitrary row when there is a tie, which hides information. Comparing the group total with the overall MAX or MIN returns every dish that shares the extreme value. The data shows it: two dishes tie for lowest and both appear. HAVING is used because the condition is on an aggregate, which WHERE cannot see.

**4. `LineSubtotal` can be computed from `QuantitySold × StandardPrice`. Isn't storing it a normalization problem?**  
`LineSubtotal` depends on the full composite key, not on part of it, so the table is still in 3NF; it is a stored derived value, not a transitive dependency. We keep it because it records the price actually charged at the time of sale, which may later differ from `StandardPrice` after a menu price change. The trade-off is that it can drift, so the verify script checks it against the price. The same reasoning applies to `TotalAmount` on the ticket.

**5. Which business rules could MySQL not enforce, and how did you handle them?**  
Three: every transaction must have at least one line, every dish at least one recipe ingredient (mandatory participation on the many side), and every ingredient must be in exactly one of the two subtypes (total, disjoint specialization). A row cannot reference its own future children at insert time, and MySQL has no cross-table CHECK, so these are data-loading rules. We built the sample data to satisfy them and wrote queries in `04_verify.sql` that count violations and return zero. In an application you would enforce them in the POS code or with triggers.

**Bonus — Why did you add `UnitCost` to INGREDIENT when it is not in the proposal?**  
Q9 compares ingredient cost to an average and no cost attribute existed. We added it as a clearly labelled provisional column and flagged it for a group decision, so the ERD and schema can be updated together rather than drifting apart.
