## What this pull request delivers

<!-- one or two sentences, e.g. "INGREDIENT, PERISHABLE_INGREDIENT and DRY_GOOD DDL plus 33 ingredient rows; replaces the [PROVISIONAL] blocks." -->

**Owner:** <!-- your name -->  **Base branch:** `integration` (never `main`)

## Checklist (tick honestly — the reviewer will rerun everything)

- [ ] I ran, on a fresh database and in this order: `00_reset_test_database.sql` → `01_create.sql` → `02_insert.sql` → `03_queries.sql` → `04_verify.sql`
- [ ] Zero errors in DBeaver's Output pane
- [ ] `04_verify.sql` shows 30 / 30 `PASS`
- [ ] Table and column names match `SCHEMA_CONTRACT.md`
- [ ] I only changed my own folder and my own `[PROVISIONAL]` blocks
- [ ] No passwords, connection exports, MySQL data folders or other generated files are included
- [ ] If I changed the schema: `SCHEMA_CONTRACT.md`, the ERD and the data dictionary are updated in this same PR (or the decision is logged in `PROJECT_CHECKLIST.md` §6)

## Queries in this PR (if any)

| # | Technique(s) demonstrated | Rows returned on the test data | Hand-checked? |
|---|---|---|---|
|  |  |  |  |

## Anything the reviewer should look at closely

<!-- open questions, decisions you'd like the group to confirm -->
