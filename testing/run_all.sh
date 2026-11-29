#!/usr/bin/env bash
# ---------------------------------------------------------------------
#  Lucario end-to-end test runner (command-line alternative to DBeaver)
#
#  Usage:  testing/run_all.sh [extra mysql client options]
#    e.g.  testing/run_all.sh -h 127.0.0.1 -P 3306 -u root -p
#          testing/run_all.sh --defaults-file=/path/to/my.cnf
#
#  Runs, in order, against a DISPOSABLE test server:
#    integration/00_reset_test_database.sql   (DROP + CREATE DATABASE)
#    integration/01_create.sql
#    integration/02_insert.sql
#    integration/03_queries.sql
#    integration/04_verify.sql
#  and writes each script's output to testing/output/<script>.txt.
#  Stops at the first script that returns an error.
# ---------------------------------------------------------------------
set -u
cd "$(dirname "$0")/.." || exit 1
MYSQL_BIN="${MYSQL_BIN:-mysql}"
OUT=testing/output
mkdir -p "$OUT"
echo "Runner started $(date '+%Y-%m-%d %H:%M:%S')"
"$MYSQL_BIN" "$@" -e "SELECT @@version AS MySQLVersion, @@sql_mode AS SqlMode;" || { echo "Cannot connect to MySQL"; exit 1; }
for f in 00_reset_test_database 01_create 02_insert 03_queries 04_verify; do
  printf '%-40s' "integration/$f.sql"
  if "$MYSQL_BIN" "$@" --table --comments < "integration/$f.sql" > "$OUT/$f.txt" 2>&1; then
    echo "OK   ($(wc -l < "$OUT/$f.txt" | tr -d ' ') output lines)"
  else
    echo "FAILED - see $OUT/$f.txt"; tail -5 "$OUT/$f.txt"; exit 1
  fi
done
echo "Verify summary:"; grep -E 'PASS|FAIL' "$OUT/04_verify.txt" | awk -F'|' '{print $2"|"$3"|"$6}' | sed 's/  */ /g'
echo "FAIL count: $(grep -c '| FAIL' "$OUT/04_verify.txt")"
