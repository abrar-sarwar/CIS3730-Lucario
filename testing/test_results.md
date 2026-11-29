# End-to-End Test Results — Group Lucario, `cis3730_lucario`

**Tested by:** Abrar Sarwar  
**Date:** 2026-11-29  
**Scope:** full reset → `01_create.sql` → `02_insert.sql` → `03_queries.sql` → `04_verify.sql`, plus negative constraint tests and a standalone run of the `abrar_contribution/` files.  
**Verdict:** every script ran with zero errors; all 30 verification checks PASS; all 11 negative tests were rejected by the intended named constraint.

> Everything below was actually executed. Raw console captures are in `testing/output/`
> (`00_reset_test_database.txt`, `01_create.txt`, `02_insert.txt`, `03_queries.txt`,
> `04_verify.txt`, `queries/Q*.txt`, `negative_tests.txt`, `run_all_console.txt`).

## 1. Test environment

| Item | Value |
|---|---|
| Machine | macOS (Apple Silicon), Homebrew |
| MySQL server | `mysqld 26.10.0` from `brew install mysql` (Homebrew's current MySQL release; the course target is MySQL 8.0.16+ and every statement used is standard 8.0 syntax) |
| Instance | disposable, data dir `testing/local_mysql/` (git-ignored), port 3307, user `root`, no password, started with `testing/local_mysql.sh start` |
| `sql_mode` | `ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION` (the MySQL 8 defaults the grader will have) |
| `lower_case_table_names` | 2 (macOS, case-insensitive FS). All scripts spell table names identically everywhere, so they also run on Linux where names are case-sensitive. |
| Client | `mysql` CLI via `testing/run_all.sh`; DBeaver was **not** used for this run, so no DBeaver screenshots exist yet (instructions in `abrar_contribution/report_contribution.md`). |
| Teammate files | **Not available.** All tables other than DISH and TRANSACTION_LINE, and all queries other than Q7/Q8/Q10, are Abrar's provisional fixtures. |

The database was confirmed disposable before the destructive reset: it was created by this test harness minutes earlier in a fresh data directory and contained nothing else.

## 2. Procedure executed

```text
testing/local_mysql.sh init      # fresh data dir, strict sql_mode in my.cnf
testing/local_mysql.sh start     # server on 127.0.0.1:3307
testing/local_mysql.sh test      # = testing/run_all.sh --defaults-file=testing/local_mysql/my.cnf
```

`run_all.sh` output (verbatim, `testing/output/run_all_console.txt`):

```text
Runner started 2026-11-29 13:17:02
MySQLVersion  SqlMode
26.10.0       ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION
integration/00_reset_test_database.sql  OK   (5 output lines)
integration/01_create.sql               OK   (0 output lines)
integration/02_insert.sql               OK   (0 output lines)
integration/03_queries.sql              OK   (461 output lines)
integration/04_verify.sql               OK   (80 output lines)
FAIL count: 0
```

(The run was repeated after a final comment-only edit to `01_create.sql`; result unchanged.)

## 3. Verification checks (`04_verify.sql`, section A)

| # | Check | Expected | Actual | Status |
|---|---|---|---|---|
| 1 | All eight tables exist | 8 | 8 | PASS |
| 2 | All tables use InnoDB | 8 | 8 | PASS |
| 3 | VENDOR rows | ≥10 | 10 | PASS |
| 4 | INGREDIENT rows | ≥20 | 33 | PASS |
| 5 | PERISHABLE_INGREDIENT rows | ≥10 | 17 | PASS |
| 6 | DRY_GOOD rows | ≥10 | 16 | PASS |
| 7 | DISH rows | ≥12 | 15 | PASS |
| 8 | RECIPE rows | ≥30 | 65 | PASS |
| 9 | TRANSACTION rows | ≥24 | 27 | PASS |
| 10 | TRANSACTION_LINE rows | ≥40 | 84 | PASS |
| 11 | FK orphans: INGREDIENT.VendorID | 0 | 0 | PASS |
| 12 | FK orphans: PERISHABLE_INGREDIENT.IngredientID | 0 | 0 | PASS |
| 13 | FK orphans: DRY_GOOD.IngredientID | 0 | 0 | PASS |
| 14 | FK orphans: RECIPE.DishID / IngredientID | 0 | 0 | PASS |
| 15 | FK orphans: TRANSACTION_LINE.TransactionID / DishID | 0 | 0 | PASS |
| 16 | Duplicate composite PKs | 0 | 0 | PASS |
| 17 | Ingredients in NO subtype (total specialization) | 0 | 0 | PASS |
| 18 | Ingredients in BOTH subtypes (disjointness) | 0 | 0 | PASS |
| 19 | Transactions with zero lines | 0 | 0 | PASS |
| 20 | Dishes with zero recipe rows | 0 | 0 | PASS |
| 21 | LineSubtotal ≠ QuantitySold × StandardPrice | 0 | 0 | PASS |
| 22 | TotalAmount ≠ SUM(LineSubtotal) | 0 | 0 | PASS |
| 23 | Transactions span ≥3 distinct months | ≥3 | 3 | PASS |
| 24 | Q7: never-ordered dishes | ≥2 | 3 | PASS |
| 25 | Q8: daily consumption rows | >0 | 309 | PASS |
| 26 | Q8: five-table join does not multiply rows | 0 diff | 0 | PASS |
| 27 | Q10: highest total > lowest total | max > min | 31 > 2 | PASS |
| 28 | Q3: perishables expiring ≤7 days with stock | >0 | 8 | PASS |
| 29 | Session has STRICT_TRANS_TABLES | yes | yes | PASS |
| 30 | Session has ONLY_FULL_GROUP_BY | yes | yes | PASS |

Row counts (section B, the `SELECT COUNT(*)` table the report needs):

| Table | Rows | Minimum |
|---|---:|---:|
| VENDOR | 10 | 10 |
| INGREDIENT | 33 | 20 |
| PERISHABLE_INGREDIENT | 17 | 10 |
| DRY_GOOD | 16 | 10 |
| DISH | 15 | 12 |
| RECIPE | 65 | 30 |
| TRANSACTION | 27 | 24 |
| TRANSACTION_LINE | 84 | 40 |

Section C listed 30 named constraints across the 8 tables (8 PK, 7 FK, 2 UNIQUE, 13 CHECK). MySQL reports every primary key as `PRIMARY` regardless of the name in the `CONSTRAINT` clause; this is normal MySQL behaviour, not an error.

## 4. Query execution (`03_queries.sql`)

| Query | Status | Rows | Spot check performed |
|---|---|---:|---|
| Q1 | OK | 33 | one row per ingredient, sorted vendor → ingredient |
| Q2 | OK | 6 | Fresh Basil (0 of 12 oz) first; Mascarpone at exactly its threshold included (`<=`) |
| Q3 | OK | 8 | Fresh Basil (expires in 4 days, stock 0) correctly **excluded** by the compound condition; Heavy Cream at exactly +7 days included (BETWEEN is inclusive) |
| Q4 | OK | 9 | vendor 10 absent (inner join); tie at 7 broken alphabetically |
| Q5 | OK | 4 | vendor 10 present with 0 (outer join); vendors with 1–2 items listed |
| Q6a | OK | 3 | Sep 451.50 + Oct 502.00 + Nov 538.50 = 1,492.00 = SUM(TotalAmount) |
| Q6b | OK | 12 | Margherita Pizza 31 units / 434.00 = 31 × 14.00 |
| **Q7** | OK | 3 | Lemon Sorbet (12), Eggplant Parmesan (9), Roasted Vegetables (15): the three dishes absent from TRANSACTION_LINE |
| **Q8** | OK | 309 | 2026-09-03 (ticket 1001: 2 pizza, 2 lemonade, 1 tiramisu): Lemons 4.000 each (2 × 2), Flour 1.000 lb (2 × 0.5), Mozzarella 0.800 lb (2 × 0.4). 2026-11-26 (two tickets) aggregates both: Lemons 6.000 (3 lemonades × 2). Check 26 proves the five-table chain returns the same total as a direct line × recipe join. |
| Q9 | OK | 12 | Peach State avg 1.53: Mushrooms 3.20, Garlic 2.80, Eggplant 1.60 above; Lemons 0.35 below |
| **Q10** | OK | 3 | Highest: Margherita Pizza 31. Lowest: Mushroom Risotto **and** Tomato Basil Soup at 2 (tie preserved). 31 ≠ 2, extremes meaningfully different |
| Q11 | OK | 11 | never-sold dishes appear with 0 units (outer join); beverages excluded |

Actual Q7, Q8 (one day) and Q10 result tables are reproduced in `abrar_contribution/report_contribution.md`.

## 5. Negative tests (constraints must reject bad data)

Executed against the loaded database (`testing/output/negative_tests.txt`); row counts were unchanged afterwards (DISH 15, TRANSACTION_LINE 84).

| Statement | Result |
|---|---|
| DISH with StandardPrice 0.00 | ERROR 3819 `DISH_Price_CK` violated |
| DISH with CostToMake 6.00 > price 5.00 | ERROR 3819 `DISH_Cost_CK` violated |
| DISH with MenuCategory 'Brunch' | ERROR 3819 `DISH_Category_CK` violated |
| DISH with duplicate name 'Margherita Pizza' | ERROR 1062 duplicate for key `DISH_DishName_UQ` |
| TRANSACTION_LINE (1001, 4) again | ERROR 1062 duplicate entry '1001-4' for PRIMARY |
| TRANSACTION_LINE with DishID 99 | ERROR 1452 `TRANSACTION_LINE_DISH_FK` fails |
| TRANSACTION_LINE with TransactionID 9999 | ERROR 1452 `TRANSACTION_LINE_TRANSACTION_FK` fails |
| TRANSACTION_LINE with QuantitySold 0 | ERROR 3819 `TRANSACTION_LINE_Qty_CK` violated |
| TRANSACTION_LINE with LineSubtotal −1.00 | ERROR 3819 `TRANSACTION_LINE_Subtotal_CK` violated |
| DELETE DISH 4 (has children) | ERROR 1451 parent row has child rows (`RECIPE_DISH_FK` fires first) |
| DISH without DishName | ERROR 1364 field has no default (NOT NULL) |
| DISH with only DishID, DishName, StandardPrice | **Accepted**, row showed `MenuCategory='Entree'`, `CostToMake=0.00` (DEFAULTs work); rolled back |

## 6. Standalone test of `abrar_contribution/` files

In a throwaway schema containing only the parent `TRANSACTION` table:

| Step | Result |
|---|---|
| `01_create_abrar.sql` | OK |
| Commented-out `TRANSACTION` fixture (uncommented) | OK, 27 rows |
| `02_insert_abrar.sql` (DISH 15 rows, TRANSACTION_LINE 84 rows) | OK, 0 total mismatches |
| `03_queries_abrar.sql` Q7 | OK, same 3 rows as integration |
| `03_queries_abrar.sql` Q8 | **Expected failure**: RECIPE/INGREDIENT do not exist in isolation (teammates' tables); passes in the integrated run |
| `03_queries_abrar.sql` Q10 | OK, same 3 rows as integration |

A text diff confirmed the DISH and TRANSACTION_LINE `CREATE TABLE` blocks, both `INSERT` blocks and the Q7/Q8/Q10 statements are **byte-identical** between `abrar_contribution/` and `integration/`.

## 7. What is *not* covered by this run

- **No DBeaver execution and no screenshots.** The SQL is identical whichever client runs it, but the report requires DBeaver screenshots; see the capture instructions in `report_contribution.md`.
- **Teammates' real DDL and data were not tested** because they were not in the project folder. When they arrive, re-run `testing/run_all.sh`; expect to re-key `TransactionID` (fixture uses 1001–1027) and `DishID` (1–15) if their numbering differs.
- **Q9 depends on `INGREDIENT.UnitCost`**, which is a provisional column not in the proposal (see `integration/technique_coverage.md`).
- The MySQL build used is newer than the classroom's 8.0.x. No feature beyond 8.0.16 was used (no window functions, no CTEs, no JSON), but the final packet should still be run once on the classroom MySQL 8.0 install.

## 8. Reproducing in DBeaver (recommended before submission)

1. Connect to a **test** MySQL server (e.g. the local instance: Host `127.0.0.1`, Port `3307`, User `root`, empty password, driver property `allowPublicKeyRetrieval=true`). Run `SELECT @@hostname, @@port, DATABASE();` and confirm it is not a shared server.
2. File → Open File → `integration/00_reset_test_database.sql`, then **Execute Script** (Alt+X / ⌥X). The result grid shows version and `sql_mode`.
3. Repeat Execute Script for `01_create.sql`, `02_insert.sql`, `03_queries.sql`, `04_verify.sql` **in that order**. DBeaver opens one result tab per statement; the Output/Statistics pane must show no red errors.
4. In the `04_verify.sql` tab, every row of the first result must read `PASS`; screenshot it and the row-count result.
5. For the negative tests, uncomment one line at a time in section D of `04_verify.sql`, run it with Ctrl+Enter, and screenshot the error dialog naming the constraint.
