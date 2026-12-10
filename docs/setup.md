# Setup Guide

Walkthrough in build order. Replace `<prefix>`, `<group>`, `<user>` and `<vm-public-ip>` with your own values. The course data file `nation.sql` and the `AdventureWorks` backups are not included here; download or request them yourself. Portal labels change from time to time, so match on the setting names.

| Part | Topic |
|---|---|
| 1 | [MariaDB on an Ubuntu VM](#part-1-mariadb-on-an-ubuntu-vm) |
| 2 | [SQL Server on an Ubuntu VM](#part-2-sql-server-on-an-ubuntu-vm) |
| 3 | [Security](#part-3-security) |
| 4 | [Backup and restore in Azure SQL Database](#part-4-backup-and-restore-in-azure-sql-database) |
| 5 | [Geo-replication](#part-5-geo-replication) |
| 6 | [Testing](#part-6-testing) |
| 7 | [Cleanup](#part-7-cleanup) |

Steps that have a command-line equivalent show it as an optional alternative to the GUI. Parts 3 to 5 have their own pages: [security.md](security.md), [backup-and-restore.md](backup-and-restore.md) and [geo-replication.md](geo-replication.md).

---

## Part 1: MariaDB on an Ubuntu VM

1. In the Azure Portal, create an Ubuntu Server VM (latest available version) named `<prefix>-mariadb-vm` with a public IP and SSH key or password sign-in.
2. Connect from PowerShell:

```
PS> ssh <user>@<vm-public-ip>
```

3. Install and open MariaDB:

```
$ sudo su -
# apt-get update
# apt-get -y install mariadb-server
# mysql -u root -p
```

4. Copy your `nation.sql` from your computer to the VM, for example with `scp`:

```
PS> scp .\nation.sql <user>@<vm-public-ip>:/home/<user>/
```

5. Load the database inside the `mysql` prompt (use your own path):

```
MariaDB> source /home/<user>/nation.sql
```

6. Run the queries in [../sql/mariadb-nation-queries.sql](../sql/mariadb-nation-queries.sql): list the tables, show `country_id`, `name`, `area` and `population`, and find the country with the largest area.

---

## Part 2: SQL Server on an Ubuntu VM

1. In the Azure Portal search for **Azure SQL**, select **Free SQL Server on Ubuntu** and create the VM `<prefix>-sqlserver-vm`.
2. Open the VM, then **Networking** (under Settings) and add an inbound rule:

| Setting | Value |
|---|---|
| Source | your own public IP |
| Destination port | `1433` |
| Protocol | TCP |
| Priority | a lower number than the default `DenyAllInbound` rule, so it is evaluated first |

3. Connect to the VM with SSH and finish the SQL Server setup:

```
$ sudo /opt/mssql/bin/mssql-conf setup
$ sudo systemctl start mssql-server
```

4. In SSMS choose **SQL Server Authentication**, enter the VM's public IP, the `sa` login and its password. On the connection properties add `TrustServerCertificate=True` (or tick **Trust server certificate**).
5. Download the `AdventureWorksLT2019.bak` sample from Microsoft and restore it (**Databases → Restore Database**, or `RESTORE DATABASE`). Restore `AdventureWorks2019` the same way for Part 3.
6. Set the Query Store to read only with [../sql/sqlserver-query-store.sql](../sql/sqlserver-query-store.sql).

---

## Part 3: Security

Follow [security.md](security.md): create `devuser`, mask the email column, create the Key Vault with its access policy, then remove the mask and encrypt the column with Always Encrypted. The T-SQL is in [../sql/security-devuser.sql](../sql/security-devuser.sql).

---

## Part 4: Backup and Restore in Azure SQL Database

Follow [backup-and-restore.md](backup-and-restore.md): create `proddb-<group>` with a five-row table, wait at least 10 minutes, restore it to `testdb-<group>` from a point in time, delete `proddb-<group>` and restore it from the deleted databases list. The T-SQL is in [../sql/azure-sql-backup-restore.sql](../sql/azure-sql-backup-restore.sql).

---

## Part 5: Geo-Replication

Follow [geo-replication.md](geo-replication.md): add a geo-replica in another region, check it shows as secondary, then run a forced failover.

---

## Part 6: Testing

1. On each Ubuntu VM run the scripted check:

```
$ ./scripts/verify-databases.sh mariadb nation
$ ./scripts/verify-databases.sh sqlserver
```

2. Complete the checklist in [verification.md](verification.md).

---

## Part 7: Cleanup

Take any screenshots first, then delete both VMs, the Key Vault, both Azure SQL servers and the resource groups. See [README.md](../README.md#-cost--cleanup).
