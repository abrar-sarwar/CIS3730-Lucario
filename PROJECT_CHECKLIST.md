# Project Checklist — Group Lucario

Status key: ☐ not started · ◐ in progress · ☑ done · 🧪 tested on a fresh database · ⚠ blocked / needs decision
**Rule:** a provisional stand-in in `integration/` does **not** count as the owner's work being done. Only the owner (or the reviewer of their pull request) ticks their boxes.

Last updated: 2026-11-29 by Abrar.

## 1. Database work

| Owner | Deliverable | Status | Tested | Integration dependency |
|---|---|---|---|---|
| Maximilian | `INGREDIENT` DDL (PK, FK → VENDOR, CHECKs, DEFAULTs) | ☐ | ☐ | needs VENDOR (Kimberly) to exist first; `UnitCost` decision ⚠ |
| Maximilian | `PERISHABLE_INGREDIENT` DDL | ☐ | ☐ | after INGREDIENT |
| Maximilian | `DRY_GOOD` DDL | ☐ | ☐ | after INGREDIENT |
| Maximilian | ≥ 20 ingredients, each in exactly one subtype (≥ 10 each); some low-stock; some expiring ≤ 7 days | ☐ | ☐ | IDs agreed with Kimberly (RECIPE) |
| Kimberly | `VENDOR` DDL | ☐ | ☐ | none (first table) |
| Kimberly | `RECIPE` DDL (composite PK, two FKs) | ☐ | ☐ | after DISH and INGREDIENT |
| Kimberly | ≥ 10 vendors (one with zero ingredients) | ☐ | ☐ | — |
| Kimberly | ≥ 20 recipe rows; **every one of the 15 dishes** has ≥ 1 row | ☐ | ☐ | DishID 1–15 (Abrar), IngredientIDs (Maximilian) |
| Khoi | `` `TRANSACTION` `` DDL | ☐ | ☐ | before TRANSACTION_LINE |
| Khoi | 27 tickets 1001–1027 with totals = line sums, ≥ 3 months | ☐ | ☐ | totals table in `khoi_contribution/README.md` |
| Abrar | `DISH` DDL + 15 rows | ☑ | 🧪 | — |
| Abrar | `TRANSACTION_LINE` DDL + 84 rows | ☑ | 🧪 | needs `TRANSACTION` 1001–1027 |
| Abrar | `04_verify.sql` (30 checks) | ☑ | 🧪 | rerun after every merge |
| Khoi | Merge all contributions into final `01_create.sql`, `02_insert.sql`, `03_queries.sql` on `main` | ☐ | ☐ | all of the above |

## 2. Queries

| # | Business question | Owner | Required technique(s) | Status | Tested | Screenshot |
|---|---|---|---|---|---|---|
| Q1 | Current inventory + vendor info | Maximilian | inner join, ORDER BY two columns | ☐ | ☐ | ☐ |
| Q2 | Ingredients at/below reorder threshold | Maximilian | subquery in WHERE (or compound WHERE) | ☐ | ☐ | ☐ |
| Q3 | Perishables expiring within 7 days (stock > 0) | Maximilian | compound WHERE, BETWEEN | ☐ | ☐ | ☐ |
| Q4 | Vendors supplying the most ingredients | Kimberly | GROUP BY + COUNT, ORDER BY two columns | ☐ | ☐ | ☐ |
| Q5 | Vendors with ≤ 2 (incl. zero) ingredients / low-stock items | Kimberly | LEFT OUTER JOIN, GROUP BY, HAVING | ☐ | ☐ | ☐ |
| Q6 | Monthly revenue + top revenue dishes | Khoi | GROUP BY, 3-table inner join, BETWEEN | ☐ | ☐ | ☐ |
| Q7 | Dishes never ordered | Abrar | LEFT OUTER JOIN + IS NULL | ☑ | 🧪 | ☐ |
| Q8 | Daily ingredient consumption | Abrar | 5-table inner join, SUM, GROUP BY, ORDER BY multi | ☑ | 🧪 | ☐ |
| Q9 | Ingredient cost vs. vendor average | Kimberly | correlated subquery | ⚠ UnitCost | ☐ | ☐ |
| Q10 | Highest and lowest selling dishes | Abrar | UNION, GROUP BY, subqueries | ☑ | 🧪 | ☐ |
| Q11 | (optional) high-margin dishes | Khoi | — | ☐ | ☐ | ☐ |
| — | Technique coverage matrix in report | Abrar | all ten | ☑ draft | — | — |

Provisional drafts of Q1–Q6, Q9, Q11 exist in `integration/03_queries.sql` for testing only. The owner must review, understand, adapt and sign off (you may be asked to explain any of it).

## 3. Report (Deliverable 2)

| Section | Owner | Status |
|---|---|---|
| Cover page, table of contents | Khoi | ☐ |
| Executive summary (half page; tables, rows, queries counts) | Khoi | ☐ |
| Final business scenario + assumptions list | Kimberly | ☐ |
| ER/EER diagram (full page) + modeling-decisions paragraph | Maximilian | ☐ |
| Relational schema (relation list, keys), FDs, 3NF justification, data dictionary | Kimberly | ☐ |
| Implementation: DDL appendix pointer, DBeaver screenshot of all tables, row counts | Maximilian | ☐ |
| Queries Q1–Q3 (question, SQL, screenshot, interpretation, technique) | Maximilian | ☐ |
| Queries Q4, Q5, Q9 | Kimberly | ☐ |
| Queries Q6, Q11 | Khoi | ☐ |
| Queries Q7, Q8, Q10 | Abrar | ☑ text drafted in `abrar_contribution/report_contribution.md` · screenshots ☐ |
| Reflection (one page): changes since proposal, what we'd do differently, **each member's contribution** | all (Khoi assembles) | Abrar draft ☑ · others ☐ |
| Appendices: the three scripts in full | Khoi | ☐ |
| Export to `Report.pdf`, build `Lucario_Packet.zip` | Khoi | ☐ |

## 4. Presentation (Deliverable 3)

| Slides | Topic | Owner | Status |
|---|---|---|---|
| 1–2 | Organization and problem; the 2–3 questions it most wants answered | Khoi | ☐ |
| 3–4 | ER diagram walk-through; relational schema with one non-obvious mapping; one debated design decision | Maximilian | ☐ |
| 5 | Schema/3NF detail or the UnitCost decision; data design | Kimberly | ☐ |
| 6 | Live DBeaver demo: Q7, Q8, Q10 | Abrar | ☑ script in `abrar_contribution/presentation_script.md` |
| 7 | Lessons learned | Abrar | ☑ script |
| — | Rehearsal with timer (8 min), backup screenshots in deck, DB loaded before the slot | all | ☐ |

## 5. Screenshots required

| Screenshot | Owner | Status |
|---|---|---|
| DBeaver navigator showing all 8 tables | Maximilian | ☐ |
| `SELECT COUNT(*)` per table (section B of `04_verify.sql`) | Maximilian | ☐ |
| Q1, Q2, Q3 | Maximilian | ☐ |
| Q4, Q5, Q9 | Kimberly | ☐ |
| Q6, Q11 | Khoi | ☐ |
| Q7, Q8, Q10 | Abrar | ☐ |
| (nice to have) `04_verify.sql` all-PASS result | Abrar | ☐ |

## 6. Decisions log (from `SCHEMA_CONTRACT.md` §9)

| # | Decision | Outcome | Date | Changed in ERD / dictionary / DDL? |
|---|---|---|---|---|
| 1 | INGREDIENT.UnitCost | ⚠ open | | |
| 2 | MenuCategory CHECK list | ⚠ open | | |
| 3 | UNIQUE DishName | ⚠ open | | |
| 4 | PaymentType CHECK list | ⚠ open | | |
| 5 | Q10 excludes never-ordered dishes | ⚠ open | | |
| 6 | Low stock = `<=` threshold | ⚠ open | | |
| 7 | Relative expiration dates | ⚠ open | | |

## 7. Final gate before submission

- [ ] Khoi merges `integration` → `main`; two members independently rebuild from scratch from `main` with zero errors (one on Windows if possible)
- [ ] `04_verify.sql` 30/30 PASS on the final data
- [ ] Names identical across ERD, schema, dictionary, DDL (side-by-side check, 15 minutes, two people)
- [ ] `Lucario_Packet.zip` = `Report.pdf` + `01_create.sql` + `02_insert.sql` + `03_queries.sql` — nothing else inside
- [ ] Submitted on iCollege by Khoi; confirmation screenshot posted in the group chat
- [ ] Slides uploaded on presentation day; peer evaluations within 48 h
