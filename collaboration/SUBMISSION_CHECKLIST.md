# Final Integration & Grading Checklist — Group Lucario

Work through this top to bottom in the final group meeting (allow two hours). Two people tick each box: the owner and one other member. Point values are the professor's packet rubric (100 total).

## A. Rebuild from scratch (gate for everything below)

- [ ] Khoi has merged `integration` → `main`; `main` holds the final `01_create.sql`, `02_insert.sql`, `03_queries.sql` (plus `04_verify.sql` for us, not for submission).
- [ ] Person 1 (macOS) and Person 2 (Windows, if available) each: fresh `DROP DATABASE` / `CREATE DATABASE cis3730_lucario;` → run the three scripts in order with Alt+X → **zero errors**.
- [ ] `04_verify.sql`: 30 of 30 `PASS`.
- [ ] No `[PROVISIONAL]` or `TODO` text remains in the three submitted scripts (`grep -n "PROVISIONAL\|TODO" integration/0*.sql` returns nothing).
- [ ] Every statement uses the names in `SCHEMA_CONTRACT.md`; no renamed tables or columns.

## B. Business scenario and assumptions — 8 pts (Kimberly)

- [ ] Final scenario revised per proposal feedback; who uses the data and what it tracks.
- [ ] Explicit assumptions list, including the rules SQL cannot enforce (one subtype per ingredient; ≥ 1 line per transaction; ≥ 1 recipe row per dish; stored `LineSubtotal`/`TotalAmount` as derived values; one primary vendor per ingredient).
- [ ] Any schema change since the proposal (e.g. `UnitCost`) stated here and in the reflection.

## C. ER/EER diagram — 17 pts (Maximilian)

- [ ] All 8 entities, identifiers underlined, every attribute shown.
- [ ] Every relationship named with a verb phrase and min/max cardinality on **both** sides (−2 per missing cardinality).
- [ ] Both M:N relationships resolved as associative entities (RECIPE, TRANSACTION_LINE) with their own attributes.
- [ ] INGREDIENT supertype with PERISHABLE_INGREDIENT / DRY_GOOD subtypes, marked **total** and **disjoint**.
- [ ] Legible on one printed page; a paragraph explains the subtype and the two associative entities.
- [ ] Attribute names in the diagram match the DDL exactly (including `UnitCost` if adopted).

## D. Relational schema, FDs, 3NF — 17 pts (Kimberly)

- [ ] One line per relation `RELATION(PK, attr, …, FK)` with PKs bold/underlined and FKs marked, 8 relations.
- [ ] 1:M mapped with FK on the many side (VendorID in INGREDIENT); M:N as associative relations with composite keys; subtypes share the supertype key.
- [ ] Functional dependencies listed per relation; one-line 3NF justification each ("no partial dependency" for composite keys, "no transitive dependency" where a parent's attributes could have been copied).
- [ ] Data dictionary: relation, attribute, type, allowed values/range, NULL?, meaning — matches the DDL column for column.

## E. DDL script — 12 pts (all owners; Khoi merges)

- [ ] Parent tables before child tables: VENDOR → INGREDIENT → PERISHABLE_INGREDIENT → DRY_GOOD → DISH → RECIPE → `TRANSACTION` → TRANSACTION_LINE.
- [ ] Money as DECIMAL, dates as DATE/DATETIME, sensible VARCHAR lengths, InnoDB.
- [ ] Named PRIMARY KEY, FOREIGN KEY, UNIQUE where the business needs it, **≥ 2 CHECK**, **≥ 1 DEFAULT** (we have 13 CHECK and 5 DEFAULT).
- [ ] FK column types identical to the referenced PK types.
- [ ] `TRANSACTION` backticked everywhere.

## F. Data script — 8 pts (all owners)

- [ ] Row counts: VENDOR ≥ 10, INGREDIENT ≥ 20 (≥ 10 in each subtype), DISH ≥ 12, `TRANSACTION` ≥ 24, RECIPE ≥ 30, TRANSACTION_LINE ≥ 40.
- [ ] Every FK value exists in its parent; no duplicate keys; every ingredient in exactly one subtype.
- [ ] Dates make sense (transactions across ≥ 3 months; expirations around the demo date); quantities and prices realistic; totals equal line sums.
- [ ] Invented names/addresses only; no real personal data.

## G. Queries — 30 pts (owners: Q1–3 Maximilian, Q4/5/9 Kimberly, Q6/11 Khoi, Q7/8/10 Abrar)

- [ ] Ten queries (Q1–Q10; Q11 optional), each preceded by a comment with the business question in English.
- [ ] Each answers its question correctly on the final data (owner checked the result by hand against the data).
- [ ] All ten techniques present **and essential** — tick each: compound WHERE ☐ · LIKE/BETWEEN ☐ · GROUP BY aggregate ☐ · HAVING ☐ · ORDER BY two columns ☐ · 3+ table inner join ☐ · outer join (unmatched rows matter) ☐ · subquery in WHERE ☐ · correlated subquery or ALL/ANY ☐ · UNION ☐ (matrix: `integration/technique_coverage.md`).
- [ ] Report: for every query the SQL, a DBeaver screenshot with the result, one sentence for a manager, and the technique(s) named.
- [ ] Traps checked: `IS NULL` not `= NULL`; parentheses around AND/OR; N tables with N−1 join conditions; no alias used in WHERE; `NOT IN` not used against a nullable subquery; every non-aggregated column in GROUP BY.

## H. Report quality and reflection — 8 pts (Khoi assembles; everyone writes their part)

- [ ] Order: cover + TOC → executive summary (tables, rows, queries counts) → scenario + assumptions → ERD → relational schema/FDs/3NF/dictionary → implementation (DDL appendix, all-tables screenshot, `COUNT(*)` per table) → queries → reflection → appendices.
- [ ] Reflection one page: what changed since the proposal and why; what we'd do differently; **each member's contribution** stated honestly.
- [ ] Appendices contain the three scripts **exactly** as submitted.
- [ ] Exported as `Report.pdf`; diagrams legible in the PDF.

## I. Package and submit

- [ ] `Lucario_Packet.zip` contains **only**: `Report.pdf`, `01_create.sql`, `02_insert.sql`, `03_queries.sql` (no folders, no `00_reset`, no `04_verify`, no `.md`).
- [ ] Unzip it in a new folder and run the three scripts once more from that copy.
- [ ] Khoi submits on iCollege; screenshot of the confirmation in the group chat; one copy of the ZIP committed to `main` under `submission/`.

## J. Presentation (Deliverable 3)

- [ ] Slides 1–2 Khoi · 3–4 Maximilian · 5 Kimberly · 6–7 Abrar; 6–8 slides total; every member speaks.
- [ ] Live demo rehearsed on the presenting laptop with the database **already loaded** and DBeaver open; backup screenshots in the deck.
- [ ] Timed rehearsal ≤ 8 minutes; each member ready for one question on any part.
- [ ] Slides uploaded to iCollege the same day; peer evaluation by every member within 48 hours.
