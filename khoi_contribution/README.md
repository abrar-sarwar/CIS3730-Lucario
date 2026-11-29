# Khoi — your tasks, step by step

Branch: **`khoi`** · Folder: `khoi_contribution/` · Pull requests go to **`integration`**. You are also the **merger and submitter**: the person who turns everyone's pull requests into the three final scripts on `main`, builds `Lucario_Packet.zip`, and submits on iCollege.
Read first: root `README.md` (setup) and `SCHEMA_CONTRACT.md`. Ask in the group chat the moment something is unclear.

## What you own

| Area | Deliverable |
|---|---|
| Table | `` `TRANSACTION` `` — DDL **and** sample data (Kimberly owns VENDOR and RECIPE; Abrar owns DISH and TRANSACTION_LINE; Maximilian the ingredient tables) |
| Queries | Q6 monthly revenue + top revenue-driving dishes · Q11 (optional) high-margin dish analysis |
| Integration | merge all contributions into the final `01_create.sql`, `02_insert.sql`, `03_queries.sql`; enforce parent-before-child order; run the end-to-end test |
| Report | cover page, table of contents, executive summary, appendices (the three scripts), assemble everyone's sections, export `Report.pdf`; your reflection paragraph |
| Submission | `Lucario_Packet.zip` and the iCollege upload |
| Slides | 1–2 (the organization and its problem; the 2–3 questions it most wants answered) |

Templates in this folder: `01_create_khoi.sql`, `02_insert_khoi.sql`, `03_queries_khoi.sql`, `report_assembly.md`.

**About the provisional blocks:** `integration/` already contains a `[PROVISIONAL]` `TRANSACTION` table, 27 provisional tickets and provisional Q6/Q11, written by Abrar only so the database could be tested end to end. They are **not your submission**. Use them as a reference and write your own — you must be able to explain every line.

## Step 0 — before you write SQL (30 min)

1. Set up Git, MySQL and DBeaver (root README §5–8). Clone, `git switch khoi`.
2. Build the provisional database once: run `integration/00_reset_test_database.sql`, `01_create.sql`, `02_insert.sql`, `04_verify.sql`. All 30 checks PASS = your baseline.
3. Read `SCHEMA_CONTRACT.md` §2 (`TRANSACTION`), §5–6 (order), §9 (open decisions — PaymentType list is yours, Decision 4).

## Step 1 — DDL: `01_create_khoi.sql`

- [ ] `TRANSACTION` is a **MySQL keyword** → always `` `TRANSACTION` `` in backticks, in CREATE, INSERT, DROP and every query.
- [ ] Position in the group script: **after DISH and RECIPE, before TRANSACTION_LINE** (TRANSACTION_LINE references it, so it must exist first).
- [ ] `TransactionID INT` PK (`TRANSACTION_PK`); `TransactionDateTime DATETIME NOT NULL`; `TotalAmount DECIMAL(10,2) NOT NULL` with `CHECK (TotalAmount >= 0)`; `PaymentType VARCHAR(10) NOT NULL DEFAULT 'Credit'` with `CHECK (PaymentType IN ('Cash','Credit','Debit','Mobile'))` (change the list only via Decision 4).
- [ ] `ENGINE = InnoDB`; constraints named per the contract.
- [ ] **Type must be `INT`** — Abrar's `TRANSACTION_LINE.TransactionID INT` references it; a different type makes `01_create.sql` fail (errno 3780).

**How to test:** paste over the `[PROVISIONAL]` `TRANSACTION` block in `integration/01_create.sql`, run reset → 01 → 02 → 04.

## Step 2 — Sample data: `02_insert_khoi.sql` — the totals are fixed by Abrar's lines

Abrar's 84 `TRANSACTION_LINE` rows (final) reference **TransactionID 1001–1027** and every ticket's `TotalAmount` **must equal the sum of its lines** (verify check 22). You choose the date/time and payment type; the IDs and totals below are not negotiable unless Abrar regenerates the lines. Dates must span **at least three different months** (Q6).

| TransactionID | Required TotalAmount | Lines | Month used in the provisional data |
|---:|---:|---:|---|
| 1001 | 43.00 | 3 | Sep 2026 |
| 1002 | 29.50 | 3 | Sep |
| 1003 | 72.00 | 3 | Sep |
| 1004 | 51.50 | 2 | Sep |
| 1005 | 64.50 | 4 | Sep |
| 1006 | 23.00 | 2 | Sep |
| 1007 | 51.00 | 3 | Sep |
| 1008 | 79.50 | 3 | Sep |
| 1009 | 37.50 | 3 | Sep |
| 1010 | 61.00 | 4 | Oct |
| 1011 | 36.00 | 3 | Oct |
| 1012 | 76.00 | 3 | Oct |
| 1013 | 45.50 | 2 | Oct (same day as 1012) |
| 1014 | 53.00 | 3 | Oct |
| 1015 | 70.00 | 4 | Oct |
| 1016 | 51.50 | 3 | Oct |
| 1017 | 20.00 | 3 | Oct |
| 1018 | 89.00 | 4 | Oct |
| 1019 | 38.00 | 2 | Nov |
| 1020 | 64.00 | 4 | Nov |
| 1021 | 75.00 | 3 | Nov |
| 1022 | 28.50 | 3 | Nov |
| 1023 | 80.00 | 3 | Nov |
| 1024 | 39.00 | 3 | Nov |
| 1025 | 62.50 | 3 | Nov |
| 1026 | 102.00 | 4 | Nov (same day as 1027) |
| 1027 | 49.50 | 4 | Nov |

Keep at least two tickets on the same calendar day (Q8 groups by day). Realistic times (lunch 11:30–14:00, dinner 17:30–21:00). If you want more than 27 tickets, tell Abrar so lines are added for them (a ticket with zero lines fails check 19).

**How to test:** paste over the `[PROVISIONAL]` `TRANSACTION` INSERT block in `integration/02_insert.sql`, run reset → 01 → 02 → 04. Checks 9, 15, 19, 22, 23 must PASS. Quick manual check: `SELECT T.TransactionID, T.TotalAmount, SUM(L.LineSubtotal) FROM `TRANSACTION` T JOIN TRANSACTION_LINE L ON L.TransactionID=T.TransactionID GROUP BY T.TransactionID, T.TotalAmount HAVING T.TotalAmount <> SUM(L.LineSubtotal);` must return no rows.

## Step 3 — Queries: `03_queries_khoi.sql`

| # | Question | Required technique | Result must show |
|---|---|---|---|
| Q6a | What is the total revenue generated each month? | **aggregate SUM/COUNT with GROUP BY** on YEAR/MONTH; **BETWEEN** on the reporting period | one row per month (3 on the test data): tickets, revenue, average ticket |
| Q6b | Which dishes generate the highest sales revenue? | **INNER JOIN of three tables** (`TRANSACTION` – TRANSACTION_LINE – DISH), SUM with GROUP BY, ORDER BY two columns | one row per sold dish, revenue DESC |
| Q11 (optional) | Which dishes earn a gross margin of at least 70 % and how much gross profit has each produced? | expression in WHERE with a compound condition, LEFT OUTER JOIN (never-sold dishes still appear with 0), GROUP BY | margin %, units, gross profit |

Why essential: Q6a is a per-month total — only GROUP BY produces it and BETWEEN *is* the reporting window; Q6b's revenue per dish needs the line (amount), the ticket (date filter/count) and the dish (name) — three tables; Q11's outer join keeps zero-sales dishes, which is exactly the "high margin but nobody buys it" insight.

`ONLY_FULL_GROUP_BY`: in Q6a group by the same expressions you select (`YEAR(...)`, `MONTH(...)`, `DATE_FORMAT(...)`); in Q6b group by `D.DishID, D.DishName, D.MenuCategory`.

**How to test:** Ctrl+Enter each; check Q6a's three monthly totals add up to `SELECT SUM(TotalAmount) FROM `TRANSACTION``; check one dish's revenue by hand (units × price). Paste over the `[PROVISIONAL]` Q6a/Q6b/Q11 blocks in `integration/03_queries.sql`.

## Step 4 — Merging everyone's SQL (you are the integrator)

Order of pull requests into `integration`: Maximilian → Kimberly → you → Abrar's final updates. For each PR:

1. `git fetch`, `git switch <their branch>`, rebuild from scratch: reset → 01 → 02 → 03 → 04 in DBeaver. Zero errors, 30/30 PASS, else comment on the PR with the error text and line.
2. Check names against `SCHEMA_CONTRACT.md` and that only their blocks/folder changed.
3. Merge on GitHub. Ask everyone to `git pull origin integration` on their branch.
4. Conflicts (two people edited adjacent lines of the same file): resolve following `collaboration/WORKFLOW.md` step 10, rebuild, then merge.

Final assembly checklist for the three submitted scripts (do this on `integration`, then merge `integration` → `main`):

- [ ] `01_create.sql`: `USE cis3730_lucario;` first; `DROP TABLE IF EXISTS` child-to-parent; CREATE in the contract order VENDOR → INGREDIENT → PERISHABLE_INGREDIENT → DRY_GOOD → DISH → RECIPE → `TRANSACTION` → TRANSACTION_LINE; no `[PROVISIONAL]` or `TODO` text left.
- [ ] `02_insert.sql`: same table order; no `[PROVISIONAL]`/`TODO`.
- [ ] `03_queries.sql`: Q1–Q10 (+Q11) in order, each with question, technique label, SQL, interpretation; technique header matrix at the top updated.
- [ ] `04_verify.sql` 30/30 PASS; two people rebuild independently from `main` (one Windows if possible).
- [ ] The grader creates the database themselves: confirm the three scripts work when the grader has already run `CREATE DATABASE cis3730_lucario;` (they do — each starts with `USE`).

## Step 5 — Report assembly and packaging

Use `report_assembly.md` in this folder (outline with owners per section). You write: cover page (group name, member names + campus IDs, date), table of contents, executive summary (half page: the organization, what the database does, headline numbers — 8 tables, row counts from `04_verify.sql` section B, 10–11 queries), appendices (the three scripts reproduced in full, exactly as submitted), and your reflection paragraph. Collect the other sections from the owners (see `PROJECT_CHECKLIST.md` §3), assemble in Word/Google Docs, export `Report.pdf`.

Package:

```text
Lucario_Packet.zip
├── Report.pdf
├── 01_create.sql
├── 02_insert.sql
└── 03_queries.sql
```

Nothing else inside (no `00_reset`, no `04_verify`, no folders, no `.md`). Unzip into an empty folder and run the three scripts one last time from that copy. Commit the final ZIP to `main` under `submission/`, submit on iCollege, post the confirmation screenshot in the chat.

## Step 6 — Screenshots and slides 1–2

`Q06a_monthly_revenue.png`, `Q06b_top_dishes.png`, `Q11_margins.png` into `khoi_contribution/screenshots/`.
Slides 1–2 (about 1.5 minutes): who the restaurant is, the manual-count / disconnected-tickets problem, what the database tracks, and the two or three questions it most wants answered (never-ordered dishes, low stock / expiring, monthly revenue). Upload the final deck to iCollege on presentation day.

## Step 7 — Hand in

```bash
git switch khoi
git add khoi_contribution/ integration/01_create.sql integration/02_insert.sql integration/03_queries.sql
git commit -m "Add TRANSACTION DDL and data, Q6/Q11"
git pull && git push
```

Open a pull request **into `integration`**.

## Definition of done

- [ ] `TRANSACTION` DDL with named PK/CHECK/DEFAULT, backticked, InnoDB, `TransactionID INT`
- [ ] 27 tickets 1001–1027 with the exact totals above, ≥ 3 months, two on one day
- [ ] Q6a, Q6b (and Q11) run, correct, labelled, interpreted; pasted into `integration/03_queries.sql`
- [ ] `04_verify.sql` 30/30 PASS on a fresh database
- [ ] All PRs merged; `integration` → `main`; two independent rebuilds from `main`
- [ ] `Report.pdf` assembled; `Lucario_Packet.zip` built, re-tested, submitted; confirmation posted
- [ ] 3 screenshots; slides 1–2 drafted; deck uploaded on the day
