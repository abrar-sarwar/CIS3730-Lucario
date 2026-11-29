# Kimberly — your tasks, step by step

Branch: **`kimberly`** · Folder: `kimberly_contribution/` · Pull requests go to **`integration`**.
Read first: root `README.md` (setup) and `SCHEMA_CONTRACT.md` (names, types, ID ranges). Ask in the group chat the moment something is unclear.

## What you own

| Area | Deliverable |
|---|---|
| Tables | `VENDOR`, `RECIPE` — DDL **and** sample data |
| Queries | Q4 vendors supplying the most ingredients · Q5 vendors with few/zero ingredients or low-stock items · Q9 ingredient cost vs. average |
| Report | final business scenario + assumptions list; relational schema (relation list with keys), functional dependencies, 3NF justification per relation, data dictionary; your reflection paragraph |
| Slides | 5 (one design decision we debated, or the schema/3NF detail) |

Templates in this folder: `01_create_kimberly.sql`, `02_insert_kimberly.sql`, `03_queries_kimberly.sql`, `schema_documentation.md`. Each has `TODO` markers.

**About the provisional blocks:** `integration/01_create.sql`, `02_insert.sql` and `03_queries.sql` already contain `[PROVISIONAL]` versions of VENDOR (10 rows), RECIPE (65 rows) and Q4/Q5/Q9. Abrar wrote them only so the database could be tested end to end. They are **not your submission**; use them as a reference, write your own, and be ready to explain every line.

## Step 0 — before you write SQL (30 min)

1. Set up Git, MySQL and DBeaver (root README §5–8). Clone, `git switch kimberly`.
2. Build the provisional database once: run `integration/00_reset_test_database.sql`, `01_create.sql`, `02_insert.sql`, `04_verify.sql` (Alt+X each). All 30 checks PASS = your baseline.
3. Open `SCHEMA_CONTRACT.md` §2: VENDOR and RECIPE definitions.
4. **Coordinate now:**
   - **IngredientIDs with Maximilian** — RECIPE references his ingredients. Agree the list before you write rows (easiest: keep the provisional IDs 101–117 and 201–216).
   - **DishIDs are final: 1–15** (Abrar). The dish list is in the DISH block of `integration/02_insert.sql`. **Every one of the 15 dishes must have at least one RECIPE row**, otherwise Q8 under-reports and verify check 20 fails.
   - **`UnitCost` — the unresolved attribute issue (⚠ Decision 1).** Your Q9 compares ingredient cost with an average cost, but the proposal's INGREDIENT has no cost attribute. INGREDIENT belongs to Maximilian, so **you may not add the column yourself**. Agree with him on one of: (a) adopt `UnitCost DECIMAL(8,2) NOT NULL DEFAULT 0` on INGREDIENT — then he adds it to the DDL and the ERD, and you add it to the data dictionary and write Q9 against it; or (b) reject it — then Q9 must be rewritten around an existing attribute (e.g. "ingredients whose stock is below the average stock of their vendor's items", still a correlated subquery). Record the outcome in `PROJECT_CHECKLIST.md` §6. Until it is decided, Q9 stays marked ⚠.

## Step 1 — DDL: `01_create_kimberly.sql`

- [ ] `VENDOR` is the **first** table in the group script (nothing references anything before it): `VendorID INT` PK; `VendorName VARCHAR(60) NOT NULL` (+ `UNIQUE` recommended, `VENDOR_VendorName_UQ`); `ContactName`, `Phone VARCHAR(20)` (text, keeps dashes), `Email VARCHAR(100)` nullable.
- [ ] `RECIPE` comes **after DISH and INGREDIENT**: `DishID INT`, `IngredientID INT`, **composite primary key** `CONSTRAINT RECIPE_PK PRIMARY KEY (DishID, IngredientID)`; two named FKs `RECIPE_DISH_FK` → DISH, `RECIPE_INGREDIENT_FK` → INGREDIENT; `QuantityRequired DECIMAL(8,3) NOT NULL` with `CHECK (QuantityRequired > 0)` — per one serving, in the ingredient's unit.
- [ ] Both `ENGINE = InnoDB`; all constraints named per the contract.
- [ ] Be ready to say why the composite key is right: a dish lists an ingredient once with an amount, so the pair identifies the row, and `QuantityRequired` depends on the whole pair (no partial dependency → 3NF).

**How to test:** paste your two blocks over the `[PROVISIONAL]` VENDOR and RECIPE blocks in `integration/01_create.sql` (keep the headers, change to `[FINAL - Kimberly Sanchez-Lozada]`), run reset → 01 → 02 → 04.

## Step 2 — Sample data: `02_insert_kimberly.sql`

- [ ] **≥ 10 vendors**, IDs 1–10 (more if you like), invented names, 555 phone numbers, `.example` e-mails. Include **one vendor that supplies no ingredient** (Q5 needs an unmatched vendor) and make sure Maximilian's VendorIDs all exist in your list.
- [ ] **≥ 20 RECIPE rows** (target 30+): every DishID 1–15 appears at least once; realistic amounts per serving (0.5 lb salmon, 0.02 L olive oil, 2 lemons); each (DishID, IngredientID) pair only once; IngredientIDs from Maximilian's list.
- [ ] Order inside the group script: VENDOR block first; RECIPE block after DISH and INGREDIENT data.

**How to test:** paste over the `[PROVISIONAL]` VENDOR and RECIPE INSERT blocks in `integration/02_insert.sql`, run reset → 01 → 02 → 04. Checks 3, 8 (row counts), 11, 14 (FK orphans), 16 (duplicate composite keys), 20 (every dish has a recipe) must PASS.

## Step 3 — Queries: `03_queries_kimberly.sql`

| # | Question | Required technique | What the result must show |
|---|---|---|---|
| Q4 | Which vendors supply the most ingredients? | **aggregate COUNT with GROUP BY**, ORDER BY two columns (count DESC, name) | one row per vendor that supplies something, highest first; vendor with 0 absent (inner join) |
| Q5 | Which vendors supply two or fewer ingredients (including none), and how many of their items are low on stock? | **LEFT OUTER JOIN** (the zero-ingredient vendor must appear), GROUP BY, **HAVING** `COUNT(I.IngredientID) <= 2` | includes the vendor with 0; a `LowStockItems` column via `SUM(CASE WHEN stock <= threshold THEN 1 ELSE 0 END)` |
| Q9 | Which ingredients cost more per unit than the average unit cost of the other items from the same vendor? | **correlated subquery** (inner `AVG` re-evaluated per outer row's VendorID), subquery in WHERE | each vendor's premium items; a vendor with one item never qualifies (its item equals its average) — **depends on Decision 1** |

Why each technique is essential: Q4 is a count per vendor — no per-row answer exists; Q5's filter is on an aggregate so it must be HAVING, and the outer join is what lets a vendor with zero rows survive the join; Q9's "same vendor" average changes for every row, which is the definition of a correlated subquery (a plain subquery would compare against one global average).

Watch `ONLY_FULL_GROUP_BY`: every non-aggregated column in SELECT must be in GROUP BY (`V.VendorID, V.VendorName`). `COUNT(I.IngredientID)` not `COUNT(*)` in Q5 — `COUNT(*)` counts the NULL row of an unmatched vendor as 1.

**How to test:** Ctrl+Enter each on the full database; compare 2–3 rows with your data by hand (e.g. count a vendor's rows in INGREDIENT). Paste over the `[PROVISIONAL]` Q4/Q5/Q9 blocks in `integration/03_queries.sql`.

## Step 4 — Scenario, assumptions, relational schema, FDs, 3NF, data dictionary (8 + 17 points)

Fill in `schema_documentation.md` in this folder (template with the exact structure the professor wants):

- [ ] Final business scenario (revised per proposal feedback) — who uses the data, what it tracks.
- [ ] Assumptions list, including what SQL cannot enforce (`SCHEMA_CONTRACT.md` §10) and any schema change since the proposal (`UnitCost` if adopted).
- [ ] Relation list, one line each, PKs bold, FKs marked `(fk)`, 8 relations — **must match Maximilian's ERD and the DDL exactly** (sit together for 15 minutes and compare names).
- [ ] FDs per relation and a one-line 3NF statement each ("composite key, no partial dependency: QuantityRequired depends on the whole pair"; "no transitive dependency: vendor attributes are not copied into INGREDIENT").
- [ ] Data dictionary: relation, attribute, type, allowed values/range, NULL?, meaning — copy types from `SCHEMA_CONTRACT.md` so it matches the DDL column for column.

## Step 5 — Screenshots and report pieces

`Q04_top_vendors.png`, `Q05_few_vendors.png`, `Q09_cost_vs_avg.png` — editor with full SQL + grid + "N row(s) fetched" — into `kimberly_contribution/screenshots/`. Report text you owe Khoi: scenario + assumptions; schema/FD/3NF/dictionary section; Q4/Q5/Q9 blocks (question, SQL, screenshot, one sentence, technique); your reflection paragraph.

## Step 6 — Slide 5 (about 1 minute)

Recommended: "one design decision we debated" = the `UnitCost` attribute (alternative considered, what we chose, why, and that ERD + dictionary + DDL were changed together) **or** the composite keys on the two associative tables and why they are 3NF.

## Step 7 — Hand in

```bash
git switch kimberly
git add kimberly_contribution/ integration/01_create.sql integration/02_insert.sql integration/03_queries.sql
git commit -m "Add VENDOR and RECIPE DDL, data, Q4/Q5/Q9 and schema documentation"
git pull && git push
```

Open a pull request **into `integration`**, post the link in the chat.

## Definition of done

- [ ] VENDOR + RECIPE DDL with named PK/FK/UNIQUE/CHECK, InnoDB
- [ ] ≥ 10 vendors (one with zero ingredients), ≥ 20 recipe rows covering all 15 dishes
- [ ] Q4, Q5, Q9 run, correct, labelled, interpreted; pasted into `integration/03_queries.sql`; Decision 1 recorded
- [ ] `04_verify.sql` 30/30 PASS on a fresh database
- [ ] `schema_documentation.md` complete and name-checked against the ERD and DDL
- [ ] 3 screenshots in `screenshots/`
- [ ] Report text + reflection sent to Khoi; slide 5 drafted
- [ ] PR merged into `integration`
