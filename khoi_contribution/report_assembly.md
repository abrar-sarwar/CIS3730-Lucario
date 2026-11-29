# Report Assembly Plan — TEMPLATE (Khoi)

Target: `Report.pdf`, 12–20 pages, in exactly the professor's order. Collect each section from its owner, paste into one Word/Google Doc, export to PDF. Tick as you receive them.

| # | Section | Owner | Source file / notes | Received |
|---|---|---|---|---|
| 1 | Cover (group name, member names + campus IDs, date) and table of contents | Khoi | TODO | ☐ |
| 2 | Executive summary (half page): the organization, what the database does, headline numbers — 8 tables, row counts (from `04_verify.sql` section B), 10 (+1) queries | Khoi | TODO | ☐ |
| 3 | Business scenario (final) + assumptions list | Kimberly | `kimberly_contribution/schema_documentation.md` §1–2 | ☐ |
| 4 | ER/EER diagram (full page, legible) + modeling-decisions paragraph | Maximilian | `maximilian_contribution/` ERD PNG + text | ☐ |
| 5 | Relational schema, FDs, 3NF justification, data dictionary | Kimberly | `schema_documentation.md` §3–5 | ☐ |
| 6 | Implementation: pointer to DDL appendix; DBeaver screenshot of all 8 tables; `SELECT COUNT(*)` per table | Maximilian | `maximilian_contribution/screenshots/Impl_*.png` | ☐ |
| 7 | Queries — for each: business question, SQL, DBeaver screenshot, one-sentence interpretation, technique(s) demonstrated | Q1–3 Maximilian · Q4/5/9 Kimberly · Q6/11 Khoi · Q7/8/10 Abrar (`abrar_contribution/report_contribution.md` §3) | plus the technique matrix from `integration/technique_coverage.md` | ☐ |
| 8 | Reflection (one page): what changed between proposal and final design and why; what we would do differently; **what each member contributed** | everyone one paragraph; Khoi merges | Abrar's draft in `report_contribution.md` §8 | ☐ |
| 9 | Appendices: `01_create.sql`, `02_insert.sql`, `03_queries.sql` reproduced in full | Khoi | copy from `main` **after** the final merge, never from a branch | ☐ |

## Executive summary — fill-in skeleton

> TODO: *[Restaurant name / description]* is a mid-sized independent restaurant whose kitchen inventory and point-of-sale tickets were tracked separately. The `cis3730_lucario` database links wholesale vendors, ingredient stock with perishable and dry-good subtypes, menu dishes and their recipes, and every customer transaction with its line items. It has **8 tables** holding **TODO rows** (VENDOR TODO, INGREDIENT TODO, PERISHABLE_INGREDIENT TODO, DRY_GOOD TODO, DISH 15, RECIPE TODO, TRANSACTION 27, TRANSACTION_LINE 84) and answers **10 business questions** (plus one optional) covering stock levels, reorder and expiry alerts, vendor dependence, monthly revenue, best and worst sellers, never-ordered dishes and daily ingredient consumption. All ten required SQL techniques are demonstrated.

## Consistency check before export (15 minutes, two people)

- [ ] Table and column names identical in: ERD → relation list → data dictionary → CREATE TABLE statements → queries.
- [ ] Every query in section 7 is the same text as in the appendix `03_queries.sql`.
- [ ] Every screenshot shows the SQL, the result and the row count.
- [ ] Page numbers in the TOC match.
- [ ] PDF opens, diagrams legible at 100 %.

## Packaging

```text
Lucario_Packet.zip
├── Report.pdf
├── 01_create.sql
├── 02_insert.sql
└── 03_queries.sql
```

Unzip into an empty folder → fresh database → run the three scripts → zero errors → submit on iCollege → post confirmation screenshot → commit the ZIP to `main` under `submission/`.
