# Schema Contract — `cis3730_lucario` (Group Lucario)

**Purpose:** every member writes SQL against the *same* names, types, keys and ID ranges, so the four contributions fit together without rework. The grader's biggest deduction is the ERD, schema and scripts disagreeing; this file is how we prevent that.

**Source of truth for names:** the Deliverable 1 proposal (`docs/CIS 3730_ Project Proposal .pdf`, Candidate Entity List). Nothing below renames anything from it. Items marked **⚠ DECISION** are *not* finalized and need a group vote (see §9).

## 1. Naming conventions

| Thing | Convention | Example |
|---|---|---|
| Table | `UPPER_SNAKE_CASE`, singular, exactly as in the proposal | `PERISHABLE_INGREDIENT` |
| Column | `PascalCase`, exactly as in the proposal | `CurrentStockQty` |
| Primary key constraint | `<TABLE>_PK` | `DISH_PK` |
| Foreign key constraint | `<CHILD>_<PARENT>_FK` | `RECIPE_DISH_FK` |
| CHECK constraint | `<TABLE>_<Rule>_CK` | `DISH_Price_CK` |
| UNIQUE constraint | `<TABLE>_<Column>_UQ` | `VENDOR_VendorName_UQ` |
| Keyword clash | always backticked | `` `TRANSACTION` `` |
| Money | `DECIMAL(p,2)` — **never** FLOAT/DOUBLE | `DECIMAL(8,2)` |
| Quantities that can be fractional | `DECIMAL(10,3)` / `DECIMAL(8,3)` | stock, recipe amounts |
| Engine | `ENGINE = InnoDB` on every table | |
| Table/column spelling | identical in ERD, data dictionary, DDL, queries, report | |

Write table names in the same case everywhere: Linux MySQL is case-sensitive about table names, macOS/Windows are not, and the grader's machine is unknown.

## 2. Tables, columns, types

### VENDOR — owner Kimberly
| Column | Type | Null | Key / rule |
|---|---|---|---|
| VendorID | INT | no | **PK** |
| VendorName | VARCHAR(60) | no | UNIQUE recommended |
| ContactName | VARCHAR(60) | yes | |
| Phone | VARCHAR(20) | yes | text, not number (keeps dashes) |
| Email | VARCHAR(100) | yes | |

### INGREDIENT (supertype) — owner Maximilian
| Column | Type | Null | Key / rule |
|---|---|---|---|
| IngredientID | INT | no | **PK** |
| IngredientName | VARCHAR(60) | no | |
| UnitOfMeasure | VARCHAR(15) | no | e.g. lb, oz, each, gal, qt, can |
| CurrentStockQty | DECIMAL(10,3) | no | DEFAULT 0, CHECK ≥ 0 |
| ReorderThreshold | DECIMAL(10,3) | no | DEFAULT 0, CHECK ≥ 0 |
| **UnitCost** | DECIMAL(8,2) | no | **⚠ DECISION 1** — not in the proposal; needed by Q9 |
| VendorID | INT | no | **FK → VENDOR(VendorID)** (mandatory: every ingredient has one primary vendor) |

### PERISHABLE_INGREDIENT (subtype) — owner Maximilian
| Column | Type | Null | Key / rule |
|---|---|---|---|
| IngredientID | INT | no | **PK** and **FK → INGREDIENT(IngredientID)** |
| ExpirationDate | DATE | no | |
| StorageTemperature | DECIMAL(5,1) | no | °F |
| MaximumHoldingDays | INT | no | CHECK > 0 |

### DRY_GOOD (subtype) — owner Maximilian
| Column | Type | Null | Key / rule |
|---|---|---|---|
| IngredientID | INT | no | **PK** and **FK → INGREDIENT(IngredientID)** |
| PantryAisle | VARCHAR(10) | no | |
| BulkBagWeightLbs | DECIMAL(7,2) | yes | CHECK > 0 when present |
| SupplierPackageSize | VARCHAR(30) | yes | |

### DISH — owner Abrar — **FINAL**
| Column | Type | Null | Key / rule |
|---|---|---|---|
| DishID | INT | no | **PK** |
| DishName | VARCHAR(60) | no | UNIQUE (**⚠ DECISION 3**) |
| MenuCategory | VARCHAR(20) | no | DEFAULT 'Entree'; CHECK IN (Appetizer, Entree, Side, Dessert, Beverage) (**⚠ DECISION 2**) |
| StandardPrice | DECIMAL(8,2) | no | CHECK > 0 |
| CostToMake | DECIMAL(8,2) | no | DEFAULT 0.00; CHECK 0 ≤ cost ≤ price |

### RECIPE (associative DISH–INGREDIENT) — owner Kimberly
| Column | Type | Null | Key / rule |
|---|---|---|---|
| DishID | INT | no | **PK part 1**, **FK → DISH(DishID)** |
| IngredientID | INT | no | **PK part 2**, **FK → INGREDIENT(IngredientID)** |
| QuantityRequired | DECIMAL(8,3) | no | CHECK > 0; per **one serving**, in the ingredient's UnitOfMeasure |

### `TRANSACTION` — owner Khoi
| Column | Type | Null | Key / rule |
|---|---|---|---|
| TransactionID | INT | no | **PK** |
| TransactionDateTime | DATETIME | no | |
| TotalAmount | DECIMAL(10,2) | no | CHECK ≥ 0; **must equal SUM(LineSubtotal) of its lines** |
| PaymentType | VARCHAR(10) | no | DEFAULT 'Credit'; CHECK IN (Cash, Credit, Debit, Mobile) (**⚠ DECISION 4**) |

### TRANSACTION_LINE (associative TRANSACTION–DISH) — owner Abrar — **FINAL**
| Column | Type | Null | Key / rule |
|---|---|---|---|
| TransactionID | INT | no | **PK part 1**, **FK → `TRANSACTION`(TransactionID)** |
| DishID | INT | no | **PK part 2**, **FK → DISH(DishID)** |
| QuantitySold | INT | no | DEFAULT 1; CHECK > 0 |
| LineSubtotal | DECIMAL(10,2) | no | CHECK > 0; = QuantitySold × StandardPrice at time of sale |

## 3. Keys at a glance

| Table | Primary key | Foreign keys |
|---|---|---|
| VENDOR | VendorID | — |
| INGREDIENT | IngredientID | VendorID → VENDOR |
| PERISHABLE_INGREDIENT | IngredientID | IngredientID → INGREDIENT |
| DRY_GOOD | IngredientID | IngredientID → INGREDIENT |
| DISH | DishID | — |
| RECIPE | (DishID, IngredientID) | DishID → DISH; IngredientID → INGREDIENT |
| `TRANSACTION` | TransactionID | — |
| TRANSACTION_LINE | (TransactionID, DishID) | TransactionID → `TRANSACTION`; DishID → DISH |

All FK columns are `INT`, matching their parent PK exactly. No `ON DELETE CASCADE` (default RESTRICT) — a parent with children cannot be deleted, which is the behaviour we want for an audit trail.

## 4. Identifier ranges (agreed so FKs line up)

| Table | Range | Status |
|---|---|---|
| VendorID | 1–10 (extend upward if needed) | proposed; Kimberly confirms |
| IngredientID | **101–199 perishable**, **201–299 dry goods** | proposed; Maximilian confirms. The provisional fixture uses 101–117 and 201–216 and RECIPE rows already reference them, so keeping these exact IDs avoids re-keying RECIPE |
| DishID | **1–15** | **final** (Abrar) — see list in `integration/02_insert.sql` DISH block |
| TransactionID | **1001–1027** | **final** for the 27 tickets Abrar's 84 lines reference; Khoi may add more tickets only together with new lines |

## 5. Creation order (`01_create.sql`) — parents before children

1. `VENDOR`
2. `INGREDIENT`
3. `PERISHABLE_INGREDIENT`
4. `DRY_GOOD`
5. `DISH`
6. `RECIPE`
7. `` `TRANSACTION` ``
8. `TRANSACTION_LINE`

`DROP TABLE IF EXISTS` at the top of the script in the **reverse** order (8 → 1).

## 6. Insertion order (`02_insert.sql`)

Same as creation order. Within that: `TRANSACTION_LINE` is last and must only reference tickets and dishes already inserted; `RECIPE` only ingredients and dishes already inserted; subtype rows only after their `INGREDIENT` row.

## 7. Sample-data dependencies between members

| Dependency | Who must agree | Why |
|---|---|---|
| RECIPE.DishID ∈ DISH (1–15) and **every** dish has ≥ 1 recipe row | Kimberly ↔ Abrar | Q8 skips any dish without a recipe; verify check 20 |
| RECIPE.IngredientID ∈ INGREDIENT | Kimberly ↔ Maximilian | FK; agree the ID list before writing rows |
| Every INGREDIENT in **exactly one** of PERISHABLE_INGREDIENT / DRY_GOOD | Maximilian | total + disjoint subtype rule; verify checks 17–18 |
| INGREDIENT.VendorID ∈ VENDOR; at least one vendor with **zero** ingredients | Maximilian ↔ Kimberly | FK; Q5 needs an unmatched vendor |
| Some ingredients with stock ≤ threshold; some perishables expiring within 7 days of the demo | Maximilian | Q2, Q3 must return rows |
| `TRANSACTION` rows 1001–1027 with totals equal to the line sums | Khoi ↔ Abrar | verify check 22; table of required totals in `khoi_contribution/README.md` |
| Dates span ≥ 3 months | Khoi | Q6 monthly revenue |
| ≥ 10 rows per main table, ≥ 20 per associative table | everyone | rubric |

## 8. Minimum row counts

VENDOR 10 · INGREDIENT 20 · PERISHABLE_INGREDIENT 10 · DRY_GOOD 10 · DISH 12 · RECIPE 30 · TRANSACTION 24 · TRANSACTION_LINE 40 (these are the group's targets; the rubric minimum is 10 / 20).

## 9. ⚠ Unresolved decisions — need a group vote, then ERD + data dictionary + DDL change together

| # | Decision | Options | Affects |
|---|---|---|---|
| 1 | **`INGREDIENT.UnitCost`** — the proposal has no cost attribute, but Q9 ("ingredient cost vs. average") cannot be written without one | (a) adopt `UnitCost DECIMAL(8,2) NOT NULL DEFAULT 0` on INGREDIENT; (b) drop it and rewrite Q9 around an existing attribute (e.g. stock vs. the vendor's average stock) | Maximilian (DDL, ERD), Kimberly (Q9, data dictionary) |
| 2 | `DISH.MenuCategory` CHECK list | keep the five values, or match whatever the ERD lists | Abrar (DDL), Maximilian (ERD) |
| 3 | `UNIQUE (DishName)` | keep / drop | Abrar, ERD |
| 4 | `PaymentType` CHECK list (Cash, Credit, Debit, Mobile) | keep / change | Khoi, ERD |
| 5 | Q10 excludes never-ordered dishes (Q7 reports them) | keep / include with 0 | Abrar, report |
| 6 | "Low stock" means `CurrentStockQty <= ReorderThreshold` | `<=` / `<` | Maximilian (Q2) |
| 7 | Perishable `ExpirationDate` values relative to `CURDATE()` so Q3 returns rows on grading day | keep / fixed dates + fixed window in Q3 | Maximilian |

Record the outcome of each vote in `PROJECT_CHECKLIST.md` and update this file in the same pull request as the SQL change.

## 10. What SQL enforces and what it cannot

Enforced by the DDL: all PK/FK/UNIQUE/CHECK/NOT NULL/DEFAULT rules above; a subtype row cannot exist without its supertype row.
**Not enforceable in MySQL** (data-loading rules, checked by `integration/04_verify.sql`): every ingredient in exactly one subtype; every transaction has ≥ 1 line; every dish has ≥ 1 recipe row; `TotalAmount` = sum of lines; `LineSubtotal` = quantity × price. Say this in the report's assumptions.
