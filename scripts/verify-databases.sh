#!/usr/bin/env bash
# verify-databases.sh
# Database administration lab: check the services on each Ubuntu VM.
#
# Usage:   ./verify-databases.sh mariadb [database]
#          ./verify-databases.sh sqlserver
# Example: ./verify-databases.sh mariadb nation
#
# mariadb   : service running, database exists, tables loaded, largest-area query works
# sqlserver : service running, port 1433 listening, sqlcmd can run a query
#             (set MSSQL_SA_PASSWORD in the environment first; it is never passed as an argument)
#
# Written by: Avraham Abel

mode="${1:-}"
db="${2:-nation}"
pass=0
fail=0

check() {
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        printf '[ OK ]   %s\n' "$name"; pass=$((pass + 1))
    else
        printf '[FAIL]   %s\n' "$name"; fail=$((fail + 1))
    fi
}

if [[ "$mode" != "mariadb" && "$mode" != "sqlserver" ]]; then
    echo "Usage: $0 mariadb [database] | sqlserver"
    exit 2
fi

# --- Splash screen -----------------------------------------------------------
printf '#%.0s' {1..50}; echo
echo "  Database administration lab - Verification"
echo "  Mode:     $mode"
[[ "$mode" == "mariadb" ]] && echo "  Database: $db"
printf '#%.0s' {1..50}; echo

if [[ "$mode" == "mariadb" ]]; then
    echo; echo "1. MariaDB service"
    check "mariadb service is active" systemctl is-active --quiet mariadb
    check "root can run a query"      sudo mysql -e "SELECT 1"

    echo; echo "2. Database and tables"
    check "database $db exists"       sudo mysql -e "USE \`$db\`"
    tables=$(sudo mysql -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$db'" 2>/dev/null)
    check "tables loaded (found ${tables:-0})" test "${tables:-0}" -gt 0

    echo; echo "3. Queries"
    check "country with the largest area returns one row" \
        test "$(sudo mysql -N -e "SELECT COUNT(*) FROM \`$db\`.countries WHERE area = (SELECT MAX(area) FROM \`$db\`.countries)" 2>/dev/null)" -ge 1
else
    echo; echo "1. SQL Server service"
    check "mssql-server service is active" systemctl is-active --quiet mssql-server
    check "port 1433 is listening"         bash -c "ss -ltn | grep -q ':1433 '"

    echo; echo "2. Query test"
    if command -v sqlcmd >/dev/null 2>&1 && [[ -n "${MSSQL_SA_PASSWORD:-}" ]]; then
        check "sqlcmd runs a query as sa" \
            sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -Q "SELECT @@VERSION"
    else
        echo "[SKIP]   sqlcmd not installed or MSSQL_SA_PASSWORD not set"
    fi
fi

echo
echo "Result: $pass passed, $fail failed"
exit "$fail"
