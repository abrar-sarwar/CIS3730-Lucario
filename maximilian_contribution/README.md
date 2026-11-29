# Maximilian — your tasks, step by step

Branch: **`maximilian`** · Folder: `maximilian_contribution/` · Pull requests go to **`integration`**.
Read first: root `README.md` (setup) and `SCHEMA_CONTRACT.md` (names, types, ID ranges). Ask in the group chat the moment something is unclear.

## What you own

| Area | Deliverable |
|---|---|
| Tables | `INGREDIENT`, `PERISHABLE_INGREDIENT`, `DRY_GOOD` — DDL **and** sample data |
| Queries | Q1 current inventory + vendor · Q2 below reorder threshold · Q3 perishables expiring within 7 days |
| Report | ER/EER diagram (full page) + modeling paragraph; Implementation section screenshots (all tables, row counts); your reflection paragraph |
| Slides | 3–4 (ER diagram walk-through; relational schema with one non-obvious mapping; one debated design decision) |

Templates in this folder: `01_create_maximilian.sql`, `02_insert_maximilian.sql`, `03_queries_maximilian.sql`. Each has `TODO` markers.

**About the provisional blocks:** `integration/01_create.sql`, `02_insert.sql` and `03_queries.sql` already contain `[PROVISIONAL]` versions of your three tables, 33 ingredient rows and Q1–Q3. Abrar wrote them only so the database could be tested end to end. They are **not your submission**. Use them as a working reference, but you must write, understand and be able to defend your own version — the professor can ask any member to explain any part.

## Step 0 — before you write SQL (30 min)

1. Set up Git, MySQL and DBeaver (root README §5–8). Clone, `git switch maximilian`.
2. Build the provisional database once: run `integration/00_reset_test_database.sql`, `01_create.sql`, `02_insert.sql`, `04_verify.sql` (Alt+X each). All 30 checks should PASS. Now you have a working baseline to compare against.
3. Open `SCHEMA_CONTRACT.md` §2 and copy the three table definitions that are yours into a note.
4. **Coordinate two things now, not later:**
   - **IngredientID list** with Kimberly: her RECIPE rows reference your IDs. Easiest: keep the provisional IDs (101–117 perishable, 201–216 dry goods) and names, or send her your final list before she writes RECIPE.
   - **`UnitCost`** (⚠ Decision 1 in the contract): the proposal has no cost column, Kimberly's Q9 needs one. Agree with Kimberly whether to adopt `UnitCost DECIMAL(8,2)` on INGREDIENT. Whatever you decide must appear identically in your ERD, her data dictionary and your DDL.

## Step 1 — DDL: `01_create_maximilian.sql`

Order inside the group script: VENDOR (Kimberly) → **INGREDIENT → PERISHABLE_INGREDIENT → DRY_GOOD** → DISH → RECIPE → `TRANSACTION` → TRANSACTION_LINE. Your three come right after VENDOR because INGREDIENT references it.

Requirements checklist (rubric: named constraints, ≥ 2 CHECK, ≥ 1 DEFAULT, DECIMAL money, parent before child):

- [ ] `INGREDIENT`: PK `IngredientID INT`; `VendorID INT NOT NULL` with `CONSTRAINT INGREDIENT_VENDOR_FK FOREIGN KEY (VendorID) REFERENCES VENDOR (VendorID)`; `CurrentStockQty` and `ReorderThreshold` as `DECIMAL(10,3)` with `DEFAULT 0` and `CHECK (… >= 0)`; `UnitOfMeasure VARCHAR(15) NOT NULL`.
- [ ] `PERISHABLE_INGREDIENT`: `IngredientID INT` is **both** PK and FK → INGREDIENT (this is how a subtype shares the supertype's key); `ExpirationDate DATE NOT NULL`; `StorageTemperature DECIMAL(5,1)`; `MaximumHoldingDays INT` with `CHECK (> 0)`.
- [ ] `DRY_GOOD`: same PK/FK pattern; `PantryAisle VARCHAR(10) NOT NULL`; `BulkBagWeightLbs DECIMAL(7,2) NULL`; `SupplierPackageSize VARCHAR(30) NULL`.
- [ ] Every constraint named per the contract (`INGREDIENT_PK`, `PERISHABLE_INGREDIENT_INGREDIENT_FK`, `DRY_GOOD_BagWeight_CK`, …).
- [ ] `ENGINE = InnoDB` on all three.
- [ ] **Disjoint + total specialization:** explain in a comment that MySQL cannot enforce "exactly one subtype"; the data will satisfy it and `04_verify.sql` checks 17–18 prove it. (A `CHECK` cannot look at another table and MySQL has no `ASSERTION`.)

**How to test:** paste your three CREATE TABLE blocks over the three `[PROVISIONAL]` blocks in `integration/01_create.sql` (keep the headers, change `[PROVISIONAL]` to `[FINAL - Maximilian Shenise]`). Run reset → 01 → 02 → 04. If 02 fails, your column names/types differ from what the data expects — fix the DDL or the data, not the other person's file.

## Step 2 — Sample data: `02_insert_maximilian.sql`

Targets: **≥ 20 ingredients**, **≥ 10 perishable and ≥ 10 dry goods**, each ingredient in **exactly one** subtype, every `VendorID` existing in Kimberly's VENDOR (1–10), and:

- [ ] at least 5 ingredients at or below their reorder threshold (so Q2 returns rows), including one with stock 0;
- [ ] at least 5 perishables expiring within 7 days of the demo **with stock > 0**, one expiring exactly 7 days out, and some well beyond (so Q3's BETWEEN boundary is visible). Tip used in the provisional data: `DATE_ADD(CURDATE(), INTERVAL 3 DAY)` makes the data work on whatever day the grader runs it (⚠ Decision 7 — confirm with the group);
- [ ] realistic units (lb, oz, each, gal, qt, can, box, pkg), temperatures in °F, holding days that match the item (fish 3 days, flour 365);
- [ ] invented data only.

**How to test:** paste over the `[PROVISIONAL]` INSERT blocks for your three tables in `integration/02_insert.sql`, run reset → 01 → 02 → 04. Checks 4–6 (row counts), 11–13 (FK orphans), 17–18 (subtypes), 28 (Q3 has data) must PASS. If Kimberly's RECIPE rows reference an ID you removed, 02 fails at the RECIPE block — agree the ID list (Step 0).

## Step 3 — Queries: `03_queries_maximilian.sql`

Each query block needs: number, business question in English, the required technique(s), the SQL with clear column aliases and a meaningful ORDER BY, and a one-sentence manager interpretation.

| # | Question | Required technique | What the result must show |
|---|---|---|---|
| Q1 | What is the current inventory of every ingredient, and which vendor supplies it? | INNER JOIN INGREDIENT–VENDOR; **ORDER BY two columns** (VendorName, IngredientName) | one row per ingredient (33 on the test data) |
| Q2 | Which ingredients are at or below their reorder threshold, and who do we reorder from? | **subquery in WHERE** (`IngredientID IN (SELECT …)`) or a compound WHERE; show the shortfall | the low-stock items, biggest shortfall first |
| Q3 | Which perishables that we still have in stock expire within the next seven days? | **WHERE with compound condition** (`AND CurrentStockQty > 0`) and **BETWEEN** on the date | expiring items; an item with 0 stock must be excluded; an item exactly 7 days out included |

Why each technique is essential (you will be asked): Q1's two-column sort groups a vendor's items together for a phone call; Q2's subquery defines the low-stock set once and the outer query decorates it with vendor contact info; Q3's compound condition removes items that cannot spoil because there is nothing on the shelf, and BETWEEN *is* the seven-day window.

**How to test:** run each with Ctrl+Enter on the full database; check the row count and sanity-check 2–3 rows against your data by hand. Then paste over the `[PROVISIONAL]` Q1–Q3 blocks in `integration/03_queries.sql`. Mind `ONLY_FULL_GROUP_BY` (not relevant to Q1–Q3 unless you add aggregates).

## Step 4 — ER/EER diagram (17 points — the biggest single item you own)

Tool: draw.io (or whatever was used in class), notation as taught. Must include:

- [ ] all 8 entities with attributes, identifiers underlined; associative entities RECIPE and TRANSACTION_LINE with their own attributes (`QuantityRequired`; `QuantitySold`, `LineSubtotal`);
- [ ] every relationship named with a verb phrase and min/max cardinality on **both** ends — VENDOR *supplies* INGREDIENT (1 mandatory : M optional), DISH *uses* INGREDIENT via RECIPE (dish side mandatory ≥ 1), `TRANSACTION` *contains* DISH via TRANSACTION_LINE (transaction side mandatory ≥ 1);
- [ ] INGREDIENT supertype → PERISHABLE_INGREDIENT / DRY_GOOD subtypes with **total** completeness and **disjoint** constraint marked;
- [ ] attribute names identical to `SCHEMA_CONTRACT.md` (include `UnitCost` only if Decision 1 adopts it);
- [ ] legible when printed on one page; export PNG + keep the `.drawio` source in this folder.

Write the one-paragraph "non-obvious modeling decisions" text (why ingredients are a supertype/subtype, why two associative entities).

## Step 5 — Screenshots and report pieces

| Screenshot | How |
|---|---|
| `Impl_all_tables.png` | DBeaver navigator, `cis3730_lucario → Tables` expanded showing all 8 |
| `Impl_rowcounts.png` | run section B of `integration/04_verify.sql` (the `COUNT(*)` UNION) and capture the grid |
| `Q01_inventory.png`, `Q02_reorder.png`, `Q03_expiring.png` | editor with full SQL + result grid + "N row(s) fetched" |

Save to `maximilian_contribution/screenshots/`. Report text you owe Khoi: the ERD page + paragraph; Implementation section text (one short paragraph pointing to the DDL appendix and the two screenshots); Q1–Q3 blocks (question, SQL, screenshot, one sentence, technique); your reflection paragraph (what changed since the proposal in the model, what you would do differently, what you did).

## Step 6 — Slides 3–4 (about 2 minutes)

Slide 3: the ERD at the level "these are the entities and how they connect"; name the two M:N relationships and how they were resolved; the supertype. Slide 4: the relation list with keys; point out one non-obvious mapping (subtype sharing the supertype key, or the composite key on RECIPE) and why it is 3NF; one design decision debated (e.g. `UnitCost`, or storing `LineSubtotal`).

## Step 7 — Hand in

```bash
git switch maximilian
git add maximilian_contribution/ integration/01_create.sql integration/02_insert.sql integration/03_queries.sql
git commit -m "Add INGREDIENT, PERISHABLE_INGREDIENT, DRY_GOOD DDL, data and Q1-Q3"
git pull && git push
```

Then open a pull request **into `integration`** (template fills in). Post the link in the chat. Reviewer reruns the five scripts before merging.

## Definition of done

- [ ] 3 CREATE TABLE blocks, named constraints, ≥ 2 CHECK, ≥ 1 DEFAULT, InnoDB
- [ ] ≥ 20 ingredients, exactly one subtype each, ≥ 10 per subtype, Q2/Q3 have data
- [ ] Q1–Q3 run, correct, labelled, interpreted; pasted into `integration/03_queries.sql`
- [ ] `04_verify.sql` 30/30 PASS on a fresh database
- [ ] ERD PNG + source in this folder, names match the contract
- [ ] 5 screenshots in `screenshots/`
- [ ] Report text + reflection sent to Khoi; slides 3–4 drafted
- [ ] PR merged into `integration`
