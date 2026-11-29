# Collaboration Workflow — Git, GitHub and GitHub Desktop for beginners

Everything you type goes in a terminal: **Git Bash** on Windows (right-click a folder → *Open Git Bash here*) or **Terminal** on macOS. Lines starting with `#` are comments, don't type them. Replace `maximilian` with your own branch name (`kimberly`, `khoi`, `abrar`).

## The ten steps

### 1. Clone the private repository (once)

Accept the GitHub invitation first (e-mail from GitHub, or <https://github.com/notifications>). Then:

```bash
cd ~/Documents                      # or wherever you keep schoolwork
git clone https://github.com/abrar-sarwar/CIS3730-Lucario.git
cd CIS3730-Lucario
git config --global user.name "Your Name"
git config --global user.email "your-github-email@example.com"
```

The first `git clone` opens a browser to log you in to GitHub (Git Credential Manager). Approve it once; it remembers you.

### 2. Switch to your assigned branch

```bash
git fetch                           # learn about all branches on GitHub
git switch maximilian               # move onto your branch
git pull                            # make sure you have the latest version
git branch                          # the * shows which branch you are on
```

Always check `git branch` before you start editing. If the `*` is next to `main` or `integration`, switch first.

### 3. Open the project folder

Open the folder `CIS3730-Lucario` in Finder / File Explorer. Your work goes in `<yourname>_contribution/`. Open `README.md` in that folder — it is your task list.

### 4. Edit your SQL files

Edit with DBeaver (File → Open File), VS Code, Notepad++, TextEdit (plain text mode) — any plain-text editor. **Not Word.** Save with the `.sql` extension.

Two kinds of files you touch:
- your templates in `<yourname>_contribution/` (replace the `TODO` lines), and
- your own `[PROVISIONAL]` blocks in `integration/01_create.sql`, `02_insert.sql`, `03_queries.sql` (paste your finished block over the provisional one, keep the section header).

Do not touch other people's blocks or folders.

### 5. Run your SQL locally in DBeaver

Connection setup is in the main README §8. Then, in this order, open each file and press **Alt+X** (Windows) / **⌥X** (Mac) = *Execute script*:

1. `integration/00_reset_test_database.sql` (wipes and recreates the local test DB)
2. `integration/01_create.sql`
3. `integration/02_insert.sql`
4. `integration/03_queries.sql`
5. `integration/04_verify.sql` → every row `PASS`

### 6. Check for errors

- DBeaver shows errors in red in the **Output** / **Execution Log** tab under the editor, with the failing statement and line.
- Common causes: a missing comma between VALUES rows; an FK pointing at an ID that does not exist yet (insertion order); a CHECK constraint rejecting a value; a table name spelled differently from the contract.
- Fix, then **rerun from step 1** (reset) so you test exactly what the grader will run.
- A query that returns 0 rows is usually a data problem, not an SQL problem.

### 7. Commit your changes

```bash
git status                          # red = changed but not staged
git add maximilian_contribution/    # stage your folder
git add integration/01_create.sql   # and any integration file you edited
git status                          # green = staged
git commit -m "Add INGREDIENT, PERISHABLE_INGREDIENT, DRY_GOOD DDL with named constraints"
```

A good message says what changed and, if not obvious, why. Commit every time something works; small commits are easy to review and easy to undo.

### 8. Push to your branch

```bash
git pull                            # first bring in anything new (normally nothing)
git push                            # upload your commits to GitHub
```

First push on a brand-new branch may ask for `git push -u origin maximilian`; just run what it suggests. Refresh the repo page on GitHub: your branch now shows your commit.

### 9. Open a pull request

1. On <https://github.com/abrar-sarwar/CIS3730-Lucario> a yellow banner says *"maximilian had recent pushes"* → **Compare & pull request**. (Or: *Pull requests* tab → *New pull request*.)
2. Set **base: `integration`** and **compare: `maximilian`**. Never base on `main`.
3. Title: what the PR delivers. Description: the template appears automatically — tick the boxes honestly (did steps 1–5 pass on a fresh database?).
4. **Create pull request**. Post the link in the group chat.
5. A reviewer (Abrar or Khoi) pulls your branch, runs steps 1–5, comments or approves, then **Merge pull request**.
6. After the merge, everyone updates:

   ```bash
   git switch maximilian
   git pull origin integration       # bring the merged work into your branch
   ```

### 10. Resolve integration issues with the team

**"Updates were rejected because the remote contains work you do not have"** → someone pushed to your branch. Run `git pull`, then `git push` again.

**Merge conflict** (after `git pull origin integration`): Git marks the file like

```text
<<<<<<< HEAD
your version
=======
their version
>>>>>>> origin/integration
```

Open the file, keep the correct lines, delete the three marker lines, save, then:

```bash
git add integration/01_create.sql
git commit -m "Resolve merge conflict in 01_create.sql"
git push
```

If unsure, do not guess — message the group with the file name and the two versions; Khoi (merger) or Abrar will resolve it with you in a call.

**Something broke and you want to undo** uncommitted edits to one file: `git restore integration/02_insert.sql`. To undo everything uncommitted: `git restore .` (careful: this discards your unsaved work).

**Never:** `git push --force`, committing directly on `main` or `integration`, committing passwords or MySQL data folders.

## GitHub Desktop (graphical alternative)

1. **Clone:** File → Clone repository → GitHub.com tab → `abrar-sarwar/CIS3730-Lucario` → Local path → Clone.
2. **Switch branch:** top bar *Current Branch* → choose `maximilian` → *Fetch origin* → *Pull origin*.
3. **Edit** files in your editor as usual; Desktop lists changed files on the left.
4. **Commit:** tick the files that are yours, write a *Summary* (the commit message) bottom-left → **Commit to maximilian**.
5. **Push:** top bar → **Push origin**.
6. **Pull request:** top bar → *Preview Pull Request* / *Create Pull Request* → browser opens → set base `integration` → Create.
7. **Update after a merge:** Branch menu → *Merge into current branch* → pick `origin/integration`.
8. **Conflicts:** Desktop shows "Resolve conflicts", opens the file in your editor; fix the markers as above, then *Continue merge*.

## Cheat sheet

| I want to… | Command |
|---|---|
| See which branch I'm on | `git branch` |
| Switch branch | `git switch kimberly` |
| See what I changed | `git status` / `git diff` |
| Save a snapshot | `git add <files>` then `git commit -m "msg"` |
| Upload | `git push` |
| Download others' work on my branch | `git pull` |
| Bring merged team work into my branch | `git pull origin integration` |
| See history | `git log --oneline --graph --all` |
| Throw away edits to one file | `git restore <file>` |
