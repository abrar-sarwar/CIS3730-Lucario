#!/usr/bin/env bash
# ---------------------------------------------------------------------
#  Disposable local MySQL instance for testing the Lucario scripts.
#  Data lives in testing/local_mysql/ (git-ignored), listens on
#  127.0.0.1:3307, user root with NO password.  It never touches a
#  system-wide MySQL install, so dropping cis3730_lucario here is safe.
#
#  Usage:   testing/local_mysql.sh init     # one time: create data dir
#           testing/local_mysql.sh start    # start server in background
#           testing/local_mysql.sh status
#           testing/local_mysql.sh stop
#           testing/local_mysql.sh client   # open mysql shell
#           testing/local_mysql.sh test     # = testing/run_all.sh on it
#  Requires: brew install mysql   (adds mysqld/mysql to PATH below)
#  DBeaver connection: Host 127.0.0.1, Port 3307, User root, empty password,
#  Database cis3730_lucario, Driver property allowPublicKeyRetrieval=true.
# ---------------------------------------------------------------------
set -u
cd "$(dirname "$0")/.." || exit 1
export PATH="/opt/homebrew/opt/mysql/bin:/usr/local/mysql/bin:$PATH"
DIR="$PWD/testing/local_mysql"
CNF="$DIR/my.cnf"
PORT=3307
case "${1:-}" in
  init)
    mkdir -p "$DIR"
    cat > "$CNF" <<CNF
[mysqld]
datadir=$DIR/data
socket=$DIR/mysql.sock
port=$PORT
bind-address=127.0.0.1
pid-file=$DIR/mysqld.pid
log-error=$DIR/mysqld.err
mysqlx=OFF
# Same defaults as a fresh MySQL 8 install (strict + ONLY_FULL_GROUP_BY)
sql_mode=STRICT_TRANS_TABLES,ONLY_FULL_GROUP_BY,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION
[client]
socket=$DIR/mysql.sock
port=$PORT
user=root
CNF
    [ -d "$DIR/data" ] && { echo "data dir already exists: $DIR/data"; exit 0; }
    mysqld --defaults-file="$CNF" --initialize-insecure && echo "initialized $DIR/data";;
  start)
    nohup mysqld --defaults-file="$CNF" > /dev/null 2>&1 &
    for i in $(seq 1 30); do mysqladmin --defaults-file="$CNF" ping >/dev/null 2>&1 && break; sleep 1; done
    mysqladmin --defaults-file="$CNF" ping && mysql --defaults-file="$CNF" -e "SELECT @@version AS MySQLVersion, @@port AS Port, @@sql_mode AS SqlMode;";;
  stop)    mysqladmin --defaults-file="$CNF" shutdown && echo "stopped";;
  status)  mysqladmin --defaults-file="$CNF" ping;;
  client)  mysql --defaults-file="$CNF" "${@:2}";;
  test)    testing/run_all.sh --defaults-file="$CNF";;
  *) sed -n '2,17p' "$0";;
esac
