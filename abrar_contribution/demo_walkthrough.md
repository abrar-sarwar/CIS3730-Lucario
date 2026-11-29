# Demo & Report Walkthrough — Abrar Sarwar (Group Lucario)

This is the "know it cold" document for the live demo and the report. It covers:
connecting DBeaver, running and screenshotting Q7 / Q8 / Q10, the DDL line by line,
and each query step by step.

---

## Part A — DBeaver setup and screenshots

### A1. Connect DBeaver to the local test database

The local MySQL runs from `testing/local_mysql.sh` on port 3307. Start it if needed:

```bash
testing/local_mysql.sh status     # "mysqld is alive" means it is running
testing/local_mysql.sh start      # only if it is not
```

In DBeaver:

1. **Database → New Database Connection** → choose **MySQL** → Next.
2. Fill in: Server Host `127.0.0.1`, Port `3307`, Database `cis3730_lucario`, Username `root`, Password *(leave empty)*.
3. Click **Driver properties** tab → find `allowPublicKeyRetrieval` → set to `true`. (MySQL 8's default authentication needs this for a passwordless local login; without it you get "Public Key Retrieval is not allowed".)
4. Click **Test Connection**. The first time, DBeaver offers to download the MySQL driver; accept. Expect "Connected".
5. Finish. In the Database Navigator expand **cis3730_lucario → Tables**: all eight tables should be listed.

If the database is empty (fresh instance), open and run the scripts with **Execute Script** (⌥X) in order: `integration/00_reset_test_database.sql`, `01_create.sql`, `02_insert.sql`.

### A2. Running one query at a time

1. **File → Open File** → `abrar_contribution/03_queries_abrar.sql`.
2. Make sure the editor's active connection (toolbar dropdown, top left of the editor) says `cis3730_lucario`.
3. Click anywhere **inside** the query text (between its first `SELECT` and the `;`).
4. Press **⌘⏎ (Cmd+Enter)** = *Execute SQL statement*. Only that one statement runs. Do **not** press ⌥X here; that runs the whole file and you get three result tabs.
5. The result grid appears below. The status bar reads e.g. `3 row(s) fetched`.

For **Q8**, the full result is 309 rows. For the demo and the screenshot, use the one-day version so the whole grid fits one screen: paste this line directly **above** `GROUP BY` and run again:

```sql
WHERE   DATE(T.TransactionDateTime) = '2026-11-26'
```

Say in the caption that the screenshot is the full query filtered to one day; show the unfiltered row count (309) in a second, smaller screenshot or mention it.

### A3. What each screenshot must contain (professor's requirement: SQL + result for every query)

| File name | Must show |
|---|---|
| `Q07_never_ordered.png` | editor with the complete Q7 SQL, result grid with 3 rows, status bar "3 row(s) fetched" |
| `Q08_daily_ingredients.png` | editor with Q8 SQL including the one-day filter, result grid with 24 rows, status bar |
| `Q08_full_rowcount.png` *(optional)* | Q8 without the filter, status bar showing 309 rows |
| `Q10_high_low.png` | editor with the complete Q10 SQL (both halves and UNION visible), grid with 3 rows |
| `Impl_tables.png` | Database Navigator expanded to show all eight tables |
| `Impl_rowcounts.png` | result of section B of `integration/04_verify.sql` (the COUNT(*) per table) |
| `Verify_pass.png` *(strong extra)* | section A of `04_verify.sql`: 30 rows, every Status = PASS |
| `Constraint_error.png` *(optional)* | one uncommented negative test from section D with the error dialog naming the constraint |

How to capture on macOS: drag the divider so the full SQL and all rows are visible, then **⇧⌘4** and drag over the editor + grid. Keep the DBeaver window at a readable zoom; 1 screenshot per query. Store them in `abrar_contribution/screenshots/` (create the folder; PNGs are fine to commit).

Report placement (Deliverable 2 structure, section 7 "Queries"): for each of Q7, Q8, Q10 the order is **business question → SQL → screenshot → one-sentence interpretation → technique(s) demonstrated**. The row-count and all-tables screenshots go in section 6 "Implementation".

---

## Part B — DISH and TRANSACTION_LINE, line by line

```sql
CREATE TABLE DISH (
```
Creates the base entity for menu items. No foreign keys, so it can be created early (it must exist before RECIPE and TRANSACTION_LINE, which reference it).

```sql
    DishID         INT            NOT NULL,
```
Surrogate identifier, whole number. `NOT NULL` is required for a primary key column anyway; writing it makes the intent explicit.

```sql
    DishName       VARCHAR(60)    NOT NULL,
```
Variable-length text up to 60 characters. Every dish needs a name.

```sql
    MenuCategory   VARCHAR(20)    NOT NULL DEFAULT 'Entree',
```
Which menu section the dish is in. If an INSERT omits it, MySQL fills in `'Entree'` (this is one of the required DEFAULTs).

```sql
    StandardPrice  DECIMAL(8,2)   NOT NULL,
```
Selling price. `DECIMAL(8,2)` = up to 8 digits with 2 after the point (max 999,999.99), stored exactly. FLOAT is binary and would give 14.00 × 3 = 41.999999; the rubric explicitly deducts for FLOAT money.

```sql
    CostToMake     DECIMAL(8,2)   NOT NULL DEFAULT 0.00,
```
Ingredient cost per serving, same exact type. Defaults to 0.00 so a dish can be entered before costing is done.

```sql
    CONSTRAINT DISH_PK              PRIMARY KEY (DishID),
```
Named primary key: unique, not null, indexed. (MySQL shows every PK as `PRIMARY` in `information_schema`; the name is still documented.)

```sql
    CONSTRAINT DISH_DishName_UQ     UNIQUE (DishName),
```
Two different dishes cannot share a name; prevents duplicate menu entries.

```sql
    CONSTRAINT DISH_Category_CK     CHECK (MenuCategory IN
        ('Appetizer', 'Entree', 'Side', 'Dessert', 'Beverage')),
```
Restricts the category to five spellings so a GROUP BY category never splits on a typo ("Entrée" vs "Entree").

```sql
    CONSTRAINT DISH_Price_CK        CHECK (StandardPrice > 0),
```
A dish must have a positive price. (Required CHECK #1.)

```sql
    CONSTRAINT DISH_Cost_CK         CHECK (CostToMake >= 0 AND CostToMake <= StandardPrice)
```
Cost can be zero but not negative, and cannot exceed the price; otherwise margin analysis (Q11) is nonsense. Note the compound condition inside one CHECK. (Required CHECK #2.)

```sql
) ENGINE = InnoDB;
```
InnoDB is the engine that actually enforces foreign keys and supports transactions; MyISAM silently ignores FK clauses.

---

```sql
CREATE TABLE TRANSACTION_LINE (
```
The associative entity that resolves the many-to-many between `TRANSACTION` and `DISH`: one row per dish per ticket.

```sql
    TransactionID  INT            NOT NULL,
    DishID         INT            NOT NULL,
```
The two foreign keys. Both `INT` because the parent primary keys are `INT`; MySQL rejects a foreign key whose type differs from the referenced column.

```sql
    QuantitySold   INT            NOT NULL DEFAULT 1,
```
How many of that dish were on the ticket. Defaults to 1 because most POS lines are a single item.

```sql
    LineSubtotal   DECIMAL(10,2)  NOT NULL,
```
Quantity × price at the time of sale. Stored (not computed on the fly) so a ticket keeps the price actually charged if `StandardPrice` is changed later. Two more digits than price because it is a product.

```sql
    CONSTRAINT TRANSACTION_LINE_PK             PRIMARY KEY (TransactionID, DishID),
```
**Composite primary key.** The pair identifies a line: a ticket can list a dish only once (you record quantity instead of repeating the row). This is how the M:N is mapped, exactly as taught for associative relations.

```sql
    CONSTRAINT TRANSACTION_LINE_TRANSACTION_FK FOREIGN KEY (TransactionID)
        REFERENCES `TRANSACTION` (TransactionID),
```
A line must belong to an existing ticket. `TRANSACTION` is a MySQL keyword, hence the backticks.

```sql
    CONSTRAINT TRANSACTION_LINE_DISH_FK        FOREIGN KEY (DishID)
        REFERENCES DISH (DishID),
```
A line must refer to an existing dish. Together the two FKs are why this table is created **last** and dropped **first**.

```sql
    CONSTRAINT TRANSACTION_LINE_Qty_CK         CHECK (QuantitySold > 0),
    CONSTRAINT TRANSACTION_LINE_Subtotal_CK    CHECK (LineSubtotal > 0)
```
No zero or negative quantities or amounts; a refund would be a separate business process, not a negative line.

```sql
) ENGINE = InnoDB;
```

**Why 3NF:** in DISH every non-key column depends only on `DishID`. In TRANSACTION_LINE, `QuantitySold` and `LineSubtotal` depend on the whole pair (TransactionID, DishID), not on either half alone, so there is no partial dependency; and nothing about the ticket (date, payment type) or the dish (name, price) is copied in, so there is no transitive dependency.

**What the DDL cannot enforce** (say this if asked): every ticket must have ≥ 1 line and every dish ≥ 1 recipe row. A parent row cannot check for children at insert time, so those are data-loading rules verified by `04_verify.sql`.

---

## Part C — The three queries, step by step

### Q7 — Which dishes have never been ordered?

```sql
SELECT  D.DishID, D.DishName, D.MenuCategory, D.StandardPrice
FROM    DISH D
        LEFT OUTER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
WHERE   TL.TransactionID IS NULL
ORDER BY D.MenuCategory, D.StandardPrice DESC, D.DishName;
```

1. **`FROM DISH D`** — start from the menu, because the answer is a list of dishes.
2. **`LEFT OUTER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID`** — attach every sale line to its dish. *Left outer* means: keep every DISH row even when no line matches; for those rows every TL column is NULL. An INNER JOIN would drop unsold dishes, which are exactly the ones we want.
3. **`WHERE TL.TransactionID IS NULL`** — keep only the rows where the join found nothing. `TransactionID` is part of TL's primary key, so it can only be NULL when there was no match (never because the data itself is NULL). Must be `IS NULL`, never `= NULL`.
4. **`ORDER BY`** — group the result by menu section, priciest first, then by name, so a manager sees the expensive unsold items at the top of each section.

Result: 3 rows (Lemon Sorbet, Eggplant Parmesan, Roasted Vegetables).
**Alternative you may be asked about:** `WHERE DishID NOT IN (SELECT DishID FROM TRANSACTION_LINE)` gives the same answer here, but `NOT IN` returns nothing if the subquery ever contains a NULL; the outer join is the technique the rubric asks for and is NULL-safe.

### Q8 — Which ingredients are used the most each day, based on dishes sold?

```sql
SELECT  DATE(T.TransactionDateTime)                 AS SalesDate,
        I.IngredientID, I.IngredientName, I.UnitOfMeasure,
        SUM(TL.QuantitySold * R.QuantityRequired)   AS TotalIngredientUsed
FROM    `TRANSACTION` T
        INNER JOIN TRANSACTION_LINE TL ON TL.TransactionID = T.TransactionID
        INNER JOIN DISH D              ON D.DishID         = TL.DishID
        INNER JOIN RECIPE R            ON R.DishID         = D.DishID
        INNER JOIN INGREDIENT I        ON I.IngredientID   = R.IngredientID
GROUP BY DATE(T.TransactionDateTime), I.IngredientID, I.IngredientName, I.UnitOfMeasure
ORDER BY SalesDate, TotalIngredientUsed DESC, I.IngredientName;
```

Why five tables: the **date** is on the ticket, the **quantity sold** is on the line, the **recipe quantity** is in RECIPE, and the **ingredient name and unit** are in INGREDIENT. DISH sits between line and recipe (both reference DishID), so it is the bridge.

1. **`TRANSACTION` → `TRANSACTION_LINE`** on TransactionID: one ticket, many lines. Gives each line its date.
2. **→ `DISH`** on DishID: many lines → one dish each.
3. **→ `RECIPE`** on DishID: one dish → many recipe rows. This is the only deliberate fan-out: a pizza line should produce one row per pizza ingredient. Every join is on a key, so no line is counted twice for the same ingredient.
4. **→ `INGREDIENT`** on IngredientID: puts the name and unit on each recipe row.
5. **`TL.QuantitySold * R.QuantityRequired`** — ingredient used by that one line (2 pizzas × 0.5 lb flour = 1.0 lb).
6. **`SUM(...)` with `GROUP BY date, ingredient`** — adds those products across all lines of all tickets that day, one total per ingredient per day. `DATE()` strips the time so two tickets on the same day fall in one group.
7. **Grouping also by IngredientID** keeps every total in that ingredient's own unit; the query never adds pounds to ounces because different ingredients are different groups.
8. **ONLY_FULL_GROUP_BY**: every non-aggregated SELECT column (date, ID, name, unit) is in the GROUP BY, so the query is legal in strict mode.
9. **`ORDER BY SalesDate, TotalIngredientUsed DESC, IngredientName`** — chronological, heaviest use first within each day, ties alphabetical.

Hand check for 2026-11-26 (tickets 1026 and 1027): 5 pizzas × 0.5 + 2 garlic breads × 0.3 + 1 lava cake × 0.05 = **3.15 lb flour**; the query returns 3.150.
**Say in the demo:** this is estimated recipe-based consumption, not a physical count; waste and over-portioning are not in it.

### Q10 — Which dishes have the highest and the lowest total sales quantities?

```sql
SELECT  D.DishID, D.DishName, SUM(TL.QuantitySold) AS TotalQuantitySold,
        'Highest Selling' AS SalesCategory
FROM    DISH D INNER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
GROUP BY D.DishID, D.DishName
HAVING  SUM(TL.QuantitySold) = (SELECT MAX(DT.UnitsSold)
                                FROM (SELECT SUM(QuantitySold) AS UnitsSold
                                      FROM TRANSACTION_LINE GROUP BY DishID) AS DT)
UNION
SELECT  D.DishID, D.DishName, SUM(TL.QuantitySold), 'Lowest Selling'
FROM    DISH D INNER JOIN TRANSACTION_LINE TL ON TL.DishID = D.DishID
GROUP BY D.DishID, D.DishName
HAVING  SUM(TL.QuantitySold) = (SELECT MIN(DT.UnitsSold)
                                FROM (SELECT SUM(QuantitySold) AS UnitsSold
                                      FROM TRANSACTION_LINE GROUP BY DishID) AS DT)
ORDER BY TotalQuantitySold DESC, DishName;
```

Read it inside-out:

1. **Innermost subquery** `SELECT SUM(QuantitySold) ... GROUP BY DishID` — one total per dish (12 rows: the 12 dishes that were sold).
2. **`SELECT MAX(DT.UnitsSold) FROM (...) AS DT`** — the largest of those totals (31). MySQL requires a derived table to have an alias, hence `AS DT`. The second half does the same with `MIN` (2).
3. **Outer query, first half** — join DISH to its lines (**INNER**: unsold dishes are intentionally excluded; Q7 already reports them, and including them would make "lowest" trivially zero), **GROUP BY dish** to get each dish's total, and **`HAVING SUM(...) = (max)`** to keep only the dish(es) whose total equals the maximum. HAVING, not WHERE, because the condition is on an aggregate.
4. **Literal column** `'Highest Selling' AS SalesCategory` tags the rows so the two halves can be told apart after they are combined.
5. **`UNION`** — stacks the two result sets. Both SELECTs have the same four columns in the same order with compatible types, which UNION requires. UNION removes duplicates; a row could only appear in both halves if max = min (every dish sold the same), in which case one row is correct.
6. **Why `= (subquery)` instead of `ORDER BY ... LIMIT 1`** — LIMIT 1 picks one row arbitrarily when there is a tie. Equality with the MAX/MIN returns every dish that shares the extreme, which the data shows: two dishes tie at 2 units and both appear.
7. **`ORDER BY TotalQuantitySold DESC, DishName`** — applies to the combined result; in a UNION you order by the column aliases of the first SELECT.

Result: Margherita Pizza 31 (Highest), Mushroom Risotto 2 and Tomato Basil Soup 2 (Lowest).

---

## Part D — Thirty-second answers to keep in your pocket

- *Why composite key?* A ticket lists a dish once; the pair (ticket, dish) is the natural identifier of the associative entity and makes duplicate lines impossible.
- *Why is LineSubtotal stored?* Price at time of sale; verified against quantity × price by the verify script.
- *Why is `TRANSACTION` in backticks?* Reserved keyword in MySQL.
- *Why parent before child?* The FK clause references a table that must already exist; drop order is the reverse.
- *What can't SQL enforce?* Mandatory participation (ticket ≥ 1 line, dish ≥ 1 recipe) and the total/disjoint subtype rule; checked by `04_verify.sql`.
