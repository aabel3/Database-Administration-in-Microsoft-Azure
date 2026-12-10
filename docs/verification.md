# Verification

Run these checks after each part. The scripted checks for the two VMs are in [`scripts/verify-databases.sh`](../scripts/verify-databases.sh).

## Checklist

| # | Check | How | Expected |
|---|-------|-----|----------|
| 1 | MariaDB running | `./verify-databases.sh mariadb nation` on the MariaDB VM | All checks `[ OK ]` |
| 2 | Tables listed | `SHOW TABLES FROM nation;` | The course tables appear |
| 3 | Largest country | Query in `mariadb-nation-queries.sql` | One row, the country with the highest `area` |
| 4 | SQL Server running | `./verify-databases.sh sqlserver` on the SQL Server VM | Service active, port 1433 listening |
| 5 | NSG rule | Portal → VM → Networking | Allow 1433 with a lower priority number than `DenyAllInbound` |
| 6 | SSMS login | Connect as `sa` to the VM's public IP | Connected, Object Explorer shows the databases |
| 7 | Query Store | `sqlserver-query-store.sql` | `READ_ONLY` as actual and desired state |
| 8 | Limited user | Run as `devuser` | Can create tables, views, procedures; cannot do anything else |
| 9 | Masking | `SELECT` as `devuser` | Email values show as `aXXX@XXXX.com` |
| 10 | Key Vault | Portal → Access policies | Key permissions ticked for your account |
| 11 | Always Encrypted | Wizard summary | Master key, encryption key and encryption all succeeded |
| 12 | Point-in-time restore | `SELECT` in `testdb-<group>` | 5 rows |
| 13 | Deleted database restore | `SELECT` in the restored database | 5 rows |
| 14 | Geo-replication | Portal → replicas | Secondary shown; after forced failover the roles are swapped |

## Scripted check

```
$ ./verify-databases.sh mariadb nation

##################################################
  Database administration lab - Verification
  Mode:     mariadb
  Database: nation
##################################################

1. MariaDB service
[ OK ]   mariadb service is active
[ OK ]   root can run a query

2. Database and tables
[ OK ]   database nation exists
[ OK ]   tables loaded (found 9)

3. Queries
[ OK ]   country with the largest area returns one row

Result: 6 passed, 0 failed
```

The table count depends on the data set you load.

## Check the masking and encryption

```
EXECUTE AS USER = 'devuser';
SELECT TOP 3 EmailAddress FROM Person.EmailAddress;
REVERT;
```

Before encryption the values are masked. After Always Encrypted, a normal connection returns unreadable ciphertext unless the connection string includes `Column Encryption Setting=Enabled` and the client can reach the Key Vault.

## What to show when you present it

- Your user name, computer name or server name visible in each screenshot
- Each query next to its output
- The NSG rule, the Key Vault access policy and the restore and failover pages
