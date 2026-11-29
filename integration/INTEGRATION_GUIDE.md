# Integration Guide — merging teammate SQL with Abrar's work

**Audience:** Kimberly (02_insert), Maximilian (01_create), Khoi (report/slides).
**Goal:** one `01_create.sql`, `02_insert.sql`, `03_queries.sql` that run cleanly, in order, on a fresh `cis3730_lucario`.

## 1. What already exists and its status

| Location | Content | Status |
|---|---|---|
| `abrar_contribution/01_create_abrar.sql` | DDL for `DISH`, `TRANSACTION_LINE` | **Final** |
| `abrar_contribution/02_insert_abrar.sql` | 15 DISH rows, 84 TRANSACTION_LINE rows | **Final** |
| `abrar_contribution/03_queries_abrar.sql` | Q7, Q8, Q10 | **Final** |
| `integration/01_create.sql` | all 8 tables | 2 final + **6 provisional stand-ins** (`[PROVISIONAL]` headers) |
| `integration/02_insert.sql` | all 8 tables | 2 final + **6 provisional stand-ins** |
| `integration/03_queries.sql` | Q1–Q11 | Q7/Q8/Q10 final; the rest are **drafts for group review** |
| `integration/04_verify.sql` | 30 PASS/FAIL checks | use it after every merge |

The provisional stand-ins exist only so the database could be tested end to end. They are **not** anyone's finished work and should be replaced, not kept.

## 2. Rules that must hold after the merge

1. **Names identical to the proposal and the ERD**: `VENDOR`, `INGREDIENT`, `PERISHABLE_INGREDIENT`, `DRY_GOOD`, `DISH`, `RECIPE`, `` `TRANSACTION` ``, `TRANSACTION_LINE`; columns in PascalCase exactly as in the proposal table. Abrar's queries reference these names; a renamed column breaks them.
2. **Key types match**: `DishID INT`, `TransactionID INT`, `IngredientID INT`, `VendorID INT`. TRANSACTION_LINE's FKs are `INT`; if the group DDL uses something else, change it *everywhere* in the same commit.
3. **Order in `01_create.sql`**: VENDOR → INGREDIENT → PERISHABLE_INGREDIENT → DRY_GOOD → DISH → RECIPE → `TRANSACTION` → TRANSACTION_LINE (parents first; TRANSACTION_LINE last). Same order in `02_insert.sql`.
4. **Every ingredient in exactly one subtype**, every ticket with ≥ 1 line, every dish with ≥ 1 recipe row. `04_verify.sql` checks 17–20 fail otherwise.
5. **Open decisions to settle first** (change the ERD and data dictionary in the same step):
   - `INGREDIENT.UnitCost DECIMAL(8,2)` — not in the proposal; needed by Q9. Keep it or replace Q9.
   - `DISH.MenuCategory` CHECK list: Appetizer / Entree / Side / Dessert / Beverage.
   - `UNIQUE (DishName)`.

## 3. Maximilian — merging the DDL

1. Open `integration/01_create.sql`. Replace each `[PROVISIONAL]` CREATE TABLE block with your version, keeping the block order above.
2. Leave the two `[FINAL - Abrar Sarwar]` blocks (`DISH`, `TRANSACTION_LINE`) untouched, or copy them from `abrar_contribution/01_create_abrar.sql` (identical text).
3. Keep the `DROP TABLE IF EXISTS` list at the top (child-to-parent order) so the script is re-runnable.
4. Check your `TRANSACTION` table is created **before** `TRANSACTION_LINE` and that `TransactionID` is `INT`.

## 4. Kimberly — merging the data

1. Open `integration/02_insert.sql`. Replace each `[PROVISIONAL]` INSERT block with your rows, in the same table order.
2. Abrar's `TRANSACTION_LINE` rows reference `TransactionID` **1001–1027** and `DishID` **1–15**, and each ticket's `TotalAmount` must equal the sum of its lines. Two options:
   - **Easiest:** use the 27 provisional `TRANSACTION` rows as your `TRANSACTION` data (they are at the bottom of `abrar_contribution/02_insert_abrar.sql`, commented out) and build the rest of your data around them; or
   - Keep your own tickets and tell Abrar the ID → date/total mapping; the lines get re-keyed by regenerating them (`testing/generate_insert_data.py` holds the line definitions).
3. `RECIPE` rows must reference `DishID` 1–15 (the dish list is in the DISH block) and every one of the 15 dishes needs at least one recipe row, or check 20 fails and Q8 under-reports.
4. Keep at least: 10 vendors (one supplying nothing helps Q5), 20 ingredients split across both subtypes, some ingredients at/below their reorder threshold (Q2), some perishables expiring within 7 days of the demo date (Q3).

## 5. Queries (Abrar) and report (Khoi)

- After the schema and data are final, Abrar re-runs Q1–Q11, updates the draft queries if the data changed the answers, and re-captures screenshots.
- Khoi takes `integration/technique_coverage.md` for the "technique demonstrated" labels and `abrar_contribution/report_contribution.md` for Q7/Q8/Q10 sections.

## 6. The merge test everyone runs before approving a pull request

DBeaver: **Execute Script (⌥X)** on `00_reset_test_database.sql` → `01_create.sql` → `02_insert.sql` → `03_queries.sql` → `04_verify.sql`, against a disposable database. No red errors; all 30 verify rows `PASS`.
Command line (macOS): `testing/local_mysql.sh start && testing/local_mysql.sh test`.

## 7. Git workflow

- Work on your own branch (`kimberly`, `maximilian`, `khoi`), pulled from `main`.
- Open a pull request into `main`; the reviewer runs the merge test above before approving.
- Do not merge the provisional `integration/` fixtures into `main` as if they were final; `main` gets the integrated, agreed scripts only.
- Submission packet = `01_create.sql`, `02_insert.sql`, `03_queries.sql` from `main` + `Report.pdf`, zipped as `Lucario_Packet.zip`.
