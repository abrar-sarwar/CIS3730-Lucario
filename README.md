# CIS3730-Lucario — Restaurant Inventory & Sales Database

**Course:** CIS 3730, Georgia State University · **Group:** Lucario
**Members:** Kimberly Sanchez-Lozada · Abrar Sarwar · Maximilian Shenise · Khoi Truong
**Repository (private):** https://github.com/abrar-sarwar/CIS3730-Lucario

> **New here? Read in this order:** 1) this page top to bottom · 2) `SCHEMA_CONTRACT.md` (the rules everyone's SQL must follow) · 3) your own folder `<yourname>_contribution/README.md` on the `integration` branch · 4) `PROJECT_CHECKLIST.md` to see what is done and what is yours.

## Table of contents

1. [Project overview](#1-project-overview)
2. [Professor's requirements and rubric](#2-professors-requirements-and-rubric)
3. [Who does what](#3-who-does-what)
4. [Current progress](#4-current-progress)
5. [Install the software (Windows and macOS)](#5-install-the-software)
6. [Accept the GitHub invitation and clone the repo](#6-accept-the-invitation-and-clone)
7. [Branches: which one is yours](#7-branches)
8. [Set up MySQL and DBeaver](#8-set-up-mysql-and-dbeaver)
9. [Create, populate and query the database](#9-create-populate-and-query-the-database)
10. [Screenshots for the report](#10-screenshots-for-the-report)
11. [Commit, push and open a pull request](#11-commit-push-and-open-a-pull-request)
12. [Final submission checklist](#12-final-submission-checklist)
13. [Repository map](#13-repository-map)

---

## 1. Project overview

A mid-sized independent restaurant needs one database that connects the **back of house** (wholesale vendors, ingredient stock, perishable vs. dry-good storage rules, recipes) to the **front of house** (menu dishes, POS transactions and their line items). The kitchen manager uses it to see what is low or about to expire; the general manager uses it for monthly revenue, vendor dependence, and dishes nobody orders.

Database name: **`cis3730_lucario`** · MySQL 8.0.16 or newer · run through DBeaver.

Eight tables: `VENDOR`, `INGREDIENT` (supertype), `PERISHABLE_INGREDIENT` and `DRY_GOOD` (subtypes), `DISH`, `RECIPE` (M:N dish–ingredient), `` `TRANSACTION` ``, `TRANSACTION_LINE` (M:N transaction–dish). The approved proposal with the entity list is in `docs/CIS 3730_ Project Proposal .pdf`.

## 2. Professor's requirements and rubric

Full text: `docs/2d189ad50903ad6f0b57a3e98020349b.pdf` (Project Details). Short version:

**Deliverable 2 — packet** `Lucario_Packet.zip` = `Report.pdf` + `01_create.sql` + `02_insert.sql` + `03_queries.sql`. The grader runs the three scripts **in order on a fresh database**; a script that fails is graded on what ran before the failure.

| Rubric component | Points | Full credit looks like | Typical deductions |
|---|---:|---|---|
| Business scenario & assumptions | 8 | clear, revised per feedback, assumptions listed | vague scenario, no assumptions |
| ER/EER diagram | 17 | all entities, identifiers, relationships, cardinalities; M:N and subtype correctly notated | missing cardinality (−2 each), M:N drawn as 1:M, subtype without completeness/disjointness |
| Relational schema, FDs, 3NF | 17 | every relationship mapped, keys marked, FDs listed, 3NF justified, data dictionary complete | FK on wrong side, no associative relation, transitive dependency, schema ≠ ERD |
| DDL script | 12 | runs clean; sensible types; PK/FK/NOT NULL/UNIQUE/CHECK/DEFAULT; names match schema | errors (−4 each), money as FLOAT, no CHECK/DEFAULT, child before parent |
| Data script | 8 | runs clean after DDL; ≥10 rows per main table, ≥20 per associative; FKs resolve; realistic | FK violations, too few rows, nonsense dates/quantities |
| Queries (10) | 30 | each correct; all ten techniques demonstrated and essential; results shown and interpreted | wrong answer (−3), technique missing (−2), decorative technique, no interpretation |
| Report quality & reflection | 8 | organized per structure, legible diagrams, honest reflection, contributions stated | illegible ERD, missing sections, generic reflection |

**The ten required SQL techniques:** compound WHERE · LIKE or BETWEEN · aggregate with GROUP BY · HAVING · ORDER BY on two columns · inner join of 3+ tables · outer join whose unmatched rows matter · subquery in WHERE · correlated subquery or ALL/ANY · UNION. Current mapping: `integration/technique_coverage.md` (on the `integration` branch).

**Report structure (12–20 pages):** cover + TOC · executive summary · business scenario + assumptions · ER/EER diagram · relational schema (relations, FDs, 3NF, data dictionary) · implementation (DDL in appendix + DBeaver screenshot of all tables + row counts) · queries (question, SQL, screenshot, one-sentence interpretation, technique) · reflection (one page, what each member contributed) · appendices with the three scripts.

**Deliverable 3 — presentation:** 8 minutes + 2 minutes questions, every member speaks, live DBeaver demo of 2–3 join/subquery queries, slides uploaded same day.
**Deliverable 4 — peer evaluation** within 48 h of the presentation.

## 3. Who does what

This is the group's current division of work (it refines the coarser plan in the proposal).

| Member | Tables (DDL + data) | Queries | Report sections | Slides | Guide |
|---|---|---|---|---|---|
| **Maximilian** | `INGREDIENT`, `PERISHABLE_INGREDIENT`, `DRY_GOOD` | Q1, Q2, Q3 | ER/EER diagram + modeling paragraph; DDL and row-count screenshots; reflection | 3–4 | `maximilian_contribution/README.md` |
| **Kimberly** | `VENDOR`, `RECIPE` | Q4, Q5, Q9 | final business scenario + assumptions; relational schema, FDs, 3NF, data dictionary; reflection | 5 | `kimberly_contribution/README.md` |
| **Khoi** | `` `TRANSACTION` `` | Q6, Q11 (optional) | cover, TOC, executive summary, appendices; merges the three final scripts; builds the ZIP; submits on iCollege; reflection | 1–2 | `khoi_contribution/README.md` |
| **Abrar** | `DISH`, `TRANSACTION_LINE` | Q7, Q8, Q10 | queries section for Q7/Q8/Q10; technique matrix; end-to-end verification; reflection | 6–7 (live demo) | `abrar_contribution/README.md` |

Guides live on the `integration` branch: <https://github.com/abrar-sarwar/CIS3730-Lucario/tree/integration>.

## 4. Current progress

As of 2026-11-29:

| Piece | Status |
|---|---|
| Abrar: `DISH`, `TRANSACTION_LINE` DDL + data, Q7/Q8/Q10, verify script, test report, demo script | **Done and tested** (0 errors, 30/30 checks pass) |
| Provisional stand-ins for the other six tables and for Q1–Q6, Q9, Q11 | Exist **only so the database can be built and tested end to end**. They are **not** anyone's graded work and must be replaced by the owners above. |
| Maximilian, Kimberly, Khoi contributions | **Not started in the repo** (no files received yet). Each has a folder with a guide and TODO templates. |
| ERD, relational schema / FDs / data dictionary, report, slides | Not started in the repo |
| Open schema decisions (see `SCHEMA_CONTRACT.md` §9) | **Need a group vote** — notably the `UnitCost` column |

Live tracker: `PROJECT_CHECKLIST.md`.

## 5. Install the software

You need three things: **Git** (version control), **MySQL 8.0** (the database server), **DBeaver Community** (the graphical SQL tool used in class). Optional: **GitHub Desktop** if you prefer buttons to commands.

### macOS

Open Terminal (⌘+Space, type *Terminal*). Install Homebrew first if `brew --version` says "command not found":

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Then:

```bash
brew install git
brew install --cask dbeaver-community
brew install mysql@8.0          # or download "MySQL Community Server 8.0 (macOS DMG)" from dev.mysql.com/downloads/mysql
brew services start mysql@8.0   # starts the server now and at login
```

If you used the DMG instead, the installer asks you to choose a **root password** — write it down; you need it for DBeaver. With the Homebrew install the root password is empty until you set one.

Optional GUI for Git: download **GitHub Desktop** from <https://desktop.github.com>.

### Windows

1. **Git:** <https://git-scm.com/download/win> → run the installer, accept the defaults. This also gives you *Git Bash*.
2. **MySQL 8.0:** <https://dev.mysql.com/downloads/installer/> → "MySQL Installer for Windows" → choose **Server only** (or *Developer Default*) → during setup pick **Use Strong Password Encryption** and set a **root password** — write it down. Leave the port at 3306. Finish so the *MySQL80* Windows service is running.
3. **DBeaver Community:** <https://dbeaver.io/download/> → Windows installer → defaults.
4. Optional: **GitHub Desktop** <https://desktop.github.com>.

### Check the installs

```bash
git --version        # e.g. git version 2.4x
mysql --version      # on Windows use "MySQL 8.0 Command Line Client" from the Start menu instead
```

DBeaver opens from Applications / Start menu. If it asks "Create sample database?", click **No**.

## 6. Accept the invitation and clone

1. Abrar adds you as a collaborator. You get an **e-mail from GitHub** ("abrar-sarwar invited you to CIS3730-Lucario") and a notification at <https://github.com/notifications>. Click **Accept invitation**. Until you accept, the repository link shows 404.
2. Make a folder for school work, open a terminal **in that folder** (macOS: Terminal, `cd ~/Documents`; Windows: right-click the folder → *Open Git Bash here*).
3. Clone (download) the repository:

   ```bash
   git clone https://github.com/abrar-sarwar/CIS3730-Lucario.git
   cd CIS3730-Lucario
   ```

   The first time, Git opens a browser window to sign you in to GitHub. Sign in and approve.
4. Tell Git who you are (once per computer):

   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "the-email-on-your-github-account"
   ```

**GitHub Desktop instead:** File → Clone repository → pick `abrar-sarwar/CIS3730-Lucario` → choose the folder → Clone.

## 7. Branches

A branch is a separate copy of the project where you can work without disturbing anyone else.

| Branch | What it is | Who writes to it |
|---|---|---|
| `main` | **Submission-ready only.** Documentation and, at the very end, the final merged scripts. | Khoi merges `integration` into it when everything is verified |
| `integration` | **The shared working copy** of the whole database: all eight tables, all queries, the test scripts. Your pull requests go **here**. | via pull requests only |
| `abrar`, `maximilian`, `kimberly`, `khoi` | Personal branches, each started from `integration`. You edit only on yours. | its owner |

Switch to your branch right after cloning (replace the name):

```bash
git switch maximilian      # or kimberly / khoi / abrar
git pull                   # make sure it is up to date
ls                         # you should now see maximilian_contribution/ etc.
```

**GitHub Desktop:** Current Branch (top bar) → pick your name → *Fetch origin* / *Pull origin*.

Your folder `<yourname>_contribution/` contains a **README with your step-by-step tasks** and SQL template files with `TODO` markers. Everything else in the repo is reference material; do not edit other people's folders.

## 8. Set up MySQL and DBeaver

1. Open DBeaver → **Database → New Database Connection → MySQL → Next**.
2. Host `localhost` · Port `3306` · Database *(leave empty for now)* · Username `root` · Password: the one you chose during install (empty for a Homebrew install).
3. Tab **Driver properties** → set `allowPublicKeyRetrieval` = `true` (avoids the "Public Key Retrieval is not allowed" error). If you get an SSL error, also set `useSSL` = `false`.
4. **Test Connection** → accept the driver download → "Connected" → **Finish**.
5. Create the project database once: open a SQL editor on the connection (**SQL Editor → New SQL script**) and run

   ```sql
   CREATE DATABASE IF NOT EXISTS cis3730_lucario;
   ```

   Then right-click the connection → **Edit Connection** → set Database to `cis3730_lucario` so new editors default to it.

Keyboard: **Ctrl+Enter** (Windows) / **⌘+Enter** (Mac) runs the *one statement under the cursor*. **Alt+X** / **⌥X** runs the **whole file** as a script. Use Alt+X for the create/insert scripts and Ctrl+Enter for individual queries.

## 9. Create, populate and query the database

The scripts live in `integration/` on the `integration` branch (and on your personal branch).

| Step | File | How | Expect |
|---|---|---|---|
| 0 | `integration/00_reset_test_database.sql` | Open → Alt+X | **Deletes and recreates `cis3730_lucario`.** Only ever run this on your own computer. |
| 1 | `integration/01_create.sql` | Alt+X | eight tables appear under the connection (press F5 to refresh the navigator) |
| 2 | `integration/02_insert.sql` | Alt+X | no red errors in the Output pane |
| 3 | `integration/03_queries.sql` | Alt+X, or Ctrl+Enter per query | one result tab per query |
| 4 | `integration/04_verify.sql` | Alt+X | first result: 30 rows, every `Status` = `PASS`; second result: row count per table |

If a script shows an error, the Output/Execution Log pane names the statement and line. Fix the cause and rerun **from step 0** (the scripts are designed to be rerun from scratch).

The idea is: build the whole provisional database once, then **replace your own `[PROVISIONAL]` blocks** in `01_create.sql` / `02_insert.sql` / `03_queries.sql` with your real work and rerun steps 0–4 until everything passes. Your README has the exact blocks that are yours.

**macOS shortcut (optional):** `testing/local_mysql.sh init && testing/local_mysql.sh start && testing/local_mysql.sh test` runs the whole sequence on a throwaway MySQL on port 3307 (needs Homebrew MySQL).

## 10. Screenshots for the report

Every query needs **one screenshot** showing the SQL in the editor **and** the result grid **and** the status bar "N row(s) fetched". Steps:

1. Open `03_queries.sql`, click inside your query, Ctrl+Enter / ⌘Enter.
2. Drag the divider between editor and results so both are fully visible. If a result is long, maximize the DBeaver window or filter to a smaller slice and say so in the caption.
3. Capture: **Windows** `Win+Shift+S` and drag · **macOS** `Shift+⌘+4` and drag.
4. Save as `Q01_short_name.png` (two-digit number) into your folder `<yourname>_contribution/screenshots/`. Commit them with your SQL.

Also needed once for the Implementation section (Maximilian): the Database Navigator expanded to show all eight tables, and the row-count result from `04_verify.sql`.

Detailed walkthrough with the exact expectations per query: `abrar_contribution/demo_walkthrough.md` (Part A).

## 11. Commit, push and open a pull request

Short version (full version with GitHub Desktop steps and conflict handling: `collaboration/WORKFLOW.md`).

```bash
git switch maximilian                      # be on YOUR branch
git status                                 # see what you changed
git add maximilian_contribution/ integration/01_create.sql   # stage the files you changed
git commit -m "Add INGREDIENT and subtype DDL with CHECK constraints"
git pull                                   # bring in anything new on your branch
git push                                   # upload to GitHub
```

Then on GitHub: the repository page shows a yellow banner "**maximilian had recent pushes**" → **Compare & pull request** → set **base: `integration`** (not `main`) → title + a sentence about what you did and that steps 0–4 pass → **Create pull request**. Abrar or Khoi reviews, runs the scripts, and merges.

Rules that keep everyone out of trouble:

- Commit small and often, with messages that say what and why.
- Only edit your own folder and your own `[PROVISIONAL]` blocks.
- Never commit passwords, `.env` files, DBeaver connection exports, or MySQL data folders (`.gitignore` already blocks the common ones).
- Never force-push, never push to `main` directly.

## 12. Final submission checklist

Rubric-based, item by item: `collaboration/SUBMISSION_CHECKLIST.md`. The headline items:

- [ ] `01_create.sql`, `02_insert.sql`, `03_queries.sql` on `main` run **in order on a fresh database** with zero errors (two people confirm independently, one on Windows if possible).
- [ ] ERD, relational schema, data dictionary and CREATE TABLE statements name the **same tables and columns**.
- [ ] All ten techniques labelled in `03_queries.sql` and in the report; every query has a screenshot and a one-sentence interpretation.
- [ ] Report follows the professor's structure, reflection names each member's contribution.
- [ ] `Lucario_Packet.zip` contains exactly `Report.pdf`, `01_create.sql`, `02_insert.sql`, `03_queries.sql`.
- [ ] Slides uploaded to iCollege the day of the presentation; peer evaluation within 48 hours.

## 13. Repository map

```text
main (docs only)
├── README.md                     ← you are here
├── SCHEMA_CONTRACT.md            ← names, types, keys, ID ranges, order — everyone follows this
├── PROJECT_CHECKLIST.md          ← who owes what, status
├── collaboration/WORKFLOW.md     ← Git & GitHub Desktop, step by step
├── collaboration/SUBMISSION_CHECKLIST.md
├── docs/                         ← professor's hand-outs and our proposal
└── .github/pull_request_template.md

integration (shared working copy) = main +
├── integration/                  ← 00_reset, 01_create, 02_insert, 03_queries, 04_verify, technique matrix, INTEGRATION_GUIDE
├── testing/                      ← test runner, local MySQL helper, test_results.md
├── abrar_contribution/           ← done: DISH, TRANSACTION_LINE, Q7/Q8/Q10, report + demo docs
├── maximilian_contribution/      ← README (tasks) + TODO templates
├── kimberly_contribution/        ← README (tasks) + TODO templates
└── khoi_contribution/            ← README (tasks) + TODO templates
```
