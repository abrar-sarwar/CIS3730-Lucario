# CIS3730-Lucario — Restaurant Inventory & Sales Database

Group project for **CIS 3730 (Georgia State University)**, group **Lucario**:
Kimberly Sanchez-Lozada, Abrar Sarwar, Maximilian Shenise, Khoi Truong.

A MySQL 8 database (`cis3730_lucario`) for a mid-sized independent restaurant that
links kitchen inventory (vendors, ingredients, perishable/dry-good subtypes) to
front-of-house sales (dishes, recipes, POS transactions and their line items).

## Repository layout

```text
Lucario/
├── README.md
├── .gitignore                      # credentials, env files, DBeaver state, local MySQL data
├── docs/                           # course hand-outs: proposal, project details, worked example
├── abrar_contribution/             # FINAL work owned by Abrar, ready to hand to the integrator
│   ├── 01_create_abrar.sql         #   DDL: DISH, TRANSACTION_LINE
│   ├── 02_insert_abrar.sql         #   DML: 15 dishes, 84 transaction lines
│   ├── 03_queries_abrar.sql        #   Q7, Q8, Q10
│   ├── report_contribution.md      #   report sections, results, screenshot + test instructions
│   └── presentation_script.md      #   slides 6-7 script and Q&A prep
├── integration/                    # COMPLETE test environment (final + provisional pieces)
│   ├── 00_reset_test_database.sql  #   DEV ONLY: DROP + CREATE DATABASE
│   ├── 01_create.sql               #   all 8 tables, parents first
│   ├── 02_insert.sql               #   all sample data (row counts below)
│   ├── 03_queries.sql              #   Q1-Q11 with technique labels and interpretations
│   ├── 04_verify.sql               #   30 PASS/FAIL integrity checks + row counts
│   └── technique_coverage.md       #   required-technique matrix
└── testing/
    ├── test_results.md             # what was executed and what happened (2026-11-29)
    ├── run_all.sh                  # runs 00→04 in order against any MySQL
    ├── local_mysql.sh              # disposable local MySQL on port 3307 (init/start/stop/test)
    ├── generate_insert_data.py     # generator that produced 02_insert.sql (keeps totals consistent)
    └── output/                     # raw console output of the last run
```

### What is final and what is provisional

| Piece | Status | Owner |
|---|---|---|
| `DISH`, `TRANSACTION_LINE` DDL + data; Q7, Q8, Q10 | **Final** (in `abrar_contribution/` and byte-identical in `integration/`) | Abrar |
| `VENDOR`, `INGREDIENT`, `PERISHABLE_INGREDIENT`, `DRY_GOOD`, `RECIPE`, `TRANSACTION` DDL | Provisional fixture, follows the proposal's names | Maximilian (official) |
| Sample data for those six tables | Provisional fixture | Kimberly (official) |
| Q1–Q6, Q9, Q11 | Provisional drafts for group review | Abrar (queries lead) |
| `INGREDIENT.UnitCost` column | **Not in the proposal** — added provisionally so Q9 is answerable; needs a group decision | group |

Every provisional section is marked `[PROVISIONAL]` in the SQL. Final sections are marked `[FINAL - Abrar Sarwar]`.

## Running it in DBeaver

1. Connect to a **disposable** MySQL 8.0.16+ server. Check with `SELECT @@hostname, @@port, DATABASE();`.
2. Open each file and run it with **Execute Script** (Alt+X / ⌥X), in this order:
   `integration/00_reset_test_database.sql` → `01_create.sql` → `02_insert.sql` → `03_queries.sql` → `04_verify.sql`.
3. In the `04_verify.sql` result, every check should read `PASS`.

For submission only `01_create.sql`, `02_insert.sql`, `03_queries.sql` are delivered (the grader creates the empty database).

## Running it from the command line (macOS, Homebrew)

```bash
brew install mysql                 # once
testing/local_mysql.sh init        # once: creates testing/local_mysql/ (git-ignored)
testing/local_mysql.sh start       # 127.0.0.1:3307, user root, no password, strict sql_mode
testing/local_mysql.sh test        # reset → create → insert → queries → verify
testing/local_mysql.sh stop
```

DBeaver can connect to that instance too: Host `127.0.0.1`, Port `3307`, User `root`,
empty password, driver property `allowPublicKeyRetrieval=true`.

## Current test status

Last full run 2026-11-29 (see `testing/test_results.md`): all five scripts executed with
0 errors under `STRICT_TRANS_TABLES` + `ONLY_FULL_GROUP_BY`; 30/30 verification checks
PASS; 11/11 negative constraint tests rejected.

| Table | Rows | Table | Rows |
|---|---:|---|---:|
| VENDOR | 10 | DISH | 15 |
| INGREDIENT | 33 | RECIPE | 65 |
| PERISHABLE_INGREDIENT | 17 | TRANSACTION | 27 |
| DRY_GOOD | 16 | TRANSACTION_LINE | 84 |

## Team workflow (GitHub, private)

- `main` holds reviewed, integrated work only. Protect it: require a pull request and one approval.
- Each member works on their own branch (`abrar`, `kimberly`, `maximilian`, `khoi`) or a task branch (`feature/q9-unit-cost`).
- Open a pull request into `main`; the reviewer runs `testing/run_all.sh` (or the DBeaver sequence) before approving.
- Never commit credentials, `.env` files, DBeaver connection exports or local MySQL data directories; `.gitignore` already excludes them.
- Keep the ERD, data dictionary and SQL names identical. If a column changes, change all three in the same pull request.

### Creating the private remote (to be done by Abrar after approval; nothing has been pushed)

1. On GitHub: **New repository** → name `CIS3730-Lucario` → **Private** → do *not* initialize with README.
2. Locally:

   ```bash
   git remote add origin git@github.com:<your-user>/CIS3730-Lucario.git
   git push -u origin main
   git push -u origin abrar
   ```

3. Settings → Collaborators → add the three teammates. Settings → Branches → add a protection rule for `main` (require pull request, 1 approval).
