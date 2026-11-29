# Integration Guide — merging teammate SQL with Abrar's work

**Audience:** Maximilian (INGREDIENT, PERISHABLE_INGREDIENT, DRY_GOOD; Q1–Q3), Kimberly (VENDOR, RECIPE; Q4, Q5, Q9), Khoi (`TRANSACTION`; Q6, Q11; merger and submitter). Each member's step-by-step guide is in `<name>_contribution/README.md`; the shared rules are in `SCHEMA_CONTRACT.md`.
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

## 3. How each owner merges their work

Every owner does the same four things for **their own tables and queries only**:

1. Write and test in `<name>_contribution/` (templates with TODOs are there).
2. Paste each finished block over the matching `[PROVISIONAL]` block in `integration/01_create.sql`, `02_insert.sql`, `03_queries.sql`, keeping the block's position (contract §5–6 order) and changing the header to `[FINAL - <Name>]`.
3. Rebuild from scratch (section 6 below) until `04_verify.sql` is 30/30 PASS.
4. Open a pull request into `integration`. Khoi merges in the order Maximilian → Kimberly → Khoi → Abrar's updates.

| Owner | Blocks they replace | Dependencies to respect |
|---|---|---|
| Maximilian | INGREDIENT, PERISHABLE_INGREDIENT, DRY_GOOD (DDL + data); Q1–Q3 | VendorIDs must exist in Kimberly's VENDOR; IngredientIDs agreed with Kimberly (RECIPE); `UnitCost` Decision 1 |
| Kimberly | VENDOR, RECIPE (DDL + data); Q4, Q5, Q9 | RECIPE needs DishID 1–15 (all present) and Maximilian's IngredientIDs; Q9 depends on Decision 1 |
| Khoi | `TRANSACTION` (DDL + data); Q6a, Q6b, Q11 | TransactionIDs 1001–1027 with totals equal to Abrar's line sums (table in `khoi_contribution/README.md`) |
| Abrar | DISH, TRANSACTION_LINE; Q7, Q8, Q10 — already final | re-runs verify after each merge |

## 4. Queries lead and report assembly

- After all schema/data PRs are merged, Abrar re-runs Q1–Q11 and refreshes `technique_coverage.md`; owners re-capture screenshots if their results changed.
- Khoi assembles the report (`khoi_contribution/report_assembly.md`), using each owner's query sections and `abrar_contribution/report_contribution.md` for Q7/Q8/Q10.

## 5. Final merge to `main`

Khoi merges `integration` → `main` only when: no `[PROVISIONAL]`/`TODO` text remains in the three scripts, two people have rebuilt from scratch with zero errors, and `04_verify.sql` is 30/30. The provisional fixtures never reach `main` as fixtures — they are replaced, not promoted.

## 6. The merge test everyone runs before approving a pull request

DBeaver: **Execute Script (⌥X)** on `00_reset_test_database.sql` → `01_create.sql` → `02_insert.sql` → `03_queries.sql` → `04_verify.sql`, against a disposable database. No red errors; all 30 verify rows `PASS`.
Command line (macOS): `testing/local_mysql.sh start && testing/local_mysql.sh test`.

## 7. Git workflow

- Work on your own branch (`kimberly`, `maximilian`, `khoi`), pulled from `main`.
- Open a pull request into `main`; the reviewer runs the merge test above before approving.
- Do not merge the provisional `integration/` fixtures into `main` as if they were final; `main` gets the integrated, agreed scripts only.
- Submission packet = `01_create.sql`, `02_insert.sql`, `03_queries.sql` from `main` + `Report.pdf`, zipped as `Lucario_Packet.zip`.
