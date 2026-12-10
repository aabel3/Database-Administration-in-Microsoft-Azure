# Database Administration in Microsoft Azure

A hands-on **Microsoft Azure** project that covers the main database administration tasks across **MariaDB**, **SQL Server on Linux** and **Azure SQL Database**. It installs MariaDB on an Ubuntu VM and queries a sample data set, runs SQL Server on a second Ubuntu VM, secures a sample database with a limited user, **dynamic data masking** and **Always Encrypted** with **Azure Key Vault**, restores Azure SQL databases from **point-in-time and deleted-database backups**, and finishes with **geo-replication** and a failover.

![Platform](https://img.shields.io/badge/Platform-Microsoft%20Azure-0078D4)
![Databases](https://img.shields.io/badge/Databases-MariaDB%20and%20SQL%20Server-5C2D91)
![Security](https://img.shields.io/badge/Security-Masking%20and%20Always%20Encrypted-2E7D32)

**Last updated:** December 10, 2026

---

## 📚 Project Objectives

- Deploy an Ubuntu VM, install MariaDB, load a sample database and answer questions with SQL
- Deploy SQL Server on Ubuntu, open port 1433 with a network security group rule and connect with SSMS
- Restore the AdventureWorks sample databases and change the Query Store mode
- Create a limited database user and grant only the privileges it needs
- Hide sensitive data with dynamic data masking
- Protect a column with Always Encrypted, with the keys held in Azure Key Vault
- Back up and restore Azure SQL databases: point-in-time restore and recovery of a deleted database
- Replicate a database to another region with geo-replication and run a failover

---

## 🗺️ Network Topology

[![Architecture](docs/images/topology.svg)](docs/images/topology.svg)

---

## 📂 Repository Layout

```
Database-Administration-in-Microsoft-Azure/
├── README.md
├── .gitignore
├── docs/
│   ├── images/topology.svg
│   ├── topology.md                    # resources, databases, security settings
│   ├── setup.md                       # full walkthrough (Parts 1-7)
│   ├── security.md                    # devuser, masking, Key Vault, Always Encrypted
│   ├── backup-and-restore.md          # point-in-time and deleted-database restore
│   ├── geo-replication.md             # replica and forced failover
│   ├── verification.md                # tests and final checklist
│   └── troubleshooting.md
├── sql/
│   ├── mariadb-nation-queries.sql
│   ├── sqlserver-query-store.sql
│   ├── security-devuser.sql
│   └── azure-sql-backup-restore.sql
└── scripts/
    └── verify-databases.sh            # checks each Ubuntu VM
```

---

## 🧰 Requirements

- An Azure subscription with permission to create VMs, Key Vaults and Azure SQL resources
- Quota for two small Ubuntu VMs and one Azure SQL logical server in each of two regions
- SQL Server Management Studio (SSMS) on a Windows computer, and an SSH client
- Your own copy of the `nation.sql` data file and the `AdventureWorks2019` and `AdventureWorksLT2019` backups (not included in this repo)
- A browser for the Azure Portal

---

## ⚙️ Setup

The full walkthrough is in [docs/setup.md](docs/setup.md). The build order is:

1. **MariaDB:** create an Ubuntu VM, install MariaDB, load `nation.sql` and run the queries in [sql/mariadb-nation-queries.sql](sql/mariadb-nation-queries.sql):

   ```
   $ sudo apt-get -y install mariadb-server
   $ sudo mysql -u root -p
   ```

2. **SQL Server:** create the free SQL Server on Ubuntu VM, add an inbound NSG rule for port 1433, run the setup and connect with SSMS:

   ```
   $ sudo /opt/mssql/bin/mssql-conf setup
   $ sudo systemctl start mssql-server
   ```

3. **Sample databases:** restore `AdventureWorksLT2019` and `AdventureWorks2019`, then set the Query Store to read only.
4. **Security:** create `devuser`, add a dynamic data mask, then remove it and encrypt the column with a key in Azure Key Vault ([docs/security.md](docs/security.md)).
5. **Backup and restore:** create `proddb-<group>`, restore it into `testdb-<group>`, delete it and restore it again ([docs/backup-and-restore.md](docs/backup-and-restore.md)).
6. **Geo-replication:** create a replica in another region and run a forced failover ([docs/geo-replication.md](docs/geo-replication.md)).
7. **Test:** run [scripts/verify-databases.sh](scripts/verify-databases.sh) on each VM and complete the checklist.

---

## 🖥️ Configuration

Key settings (the complete tables are in [docs/topology.md](docs/topology.md)):

| Resource | Name | Role |
|---|---|---|
| Ubuntu VM | `<prefix>-mariadb-vm` | MariaDB with the `nation` database |
| Ubuntu VM | `<prefix>-sqlserver-vm` | SQL Server on Linux with the AdventureWorks databases |
| Key Vault | `<prefix>-kv` | Holds the Always Encrypted column master key |
| Azure SQL server | `<prefix>-sql-primary` | `proddb-<group>` and `testdb-<group>` |
| Azure SQL server | `<prefix>-sql-secondary` | Geo-replica in a second region |

| Item | Value |
|---|---|
| NSG rule | Allow TCP 1433 from your own IP, priority lower than `DenyAllInbound` |
| SSMS connection | `sa` login with **Trust server certificate** |
| Limited user | `devuser` with create, execute and `HumanResources` select and update |
| Mask | `email()` function, shows `aXXX@XXXX.com` |
| Encryption | Always Encrypted, deterministic, Azure Key Vault key store |
| Restore tests | Point-in-time restore to `testdb-<group>`, restore of the deleted `proddb-<group>` |

---

## ✅ Usage & Verification

**On the MariaDB VM:**

```
MariaDB [nation]> SELECT name, area FROM countries WHERE area = (SELECT MAX(area) FROM countries);
```

**On the SQL Server VM, as `devuser` in SSMS:**

```
EXECUTE AS USER = 'devuser';
SELECT TOP 10 EmailAddress FROM Person.EmailAddress;
REVERT;
```

The values come back masked (`aXXX@XXXX.com`).

Or run the scripted check on each VM:

```
$ ./verify-databases.sh mariadb nation
Result: 6 passed, 0 failed
```

In the Azure Portal confirm that `testdb-<group>` holds the five rows after the restore and that the replica shows as the primary after the failover. The full checklist is in [docs/verification.md](docs/verification.md).

---

## 🔍 How It Works

1. **Two engines, two VMs** – MariaDB and SQL Server run on separate Ubuntu VMs, each reached over its own port (22 for SSH, 1433 for SQL Server).
2. **Network rule** – the NSG rule for port 1433 must have a lower priority number than `DenyAllInbound`, because Azure evaluates rules from the lowest number up.
3. **Least privilege** – `devuser` gets only the permissions its tasks need, not membership in a powerful role.
4. **Dynamic data masking** – the data stays as it is in the table, and the engine hides it in query results for users without the `UNMASK` permission.
5. **Always Encrypted** – the column is encrypted on the client side. The column master key lives in Azure Key Vault, so the database server never sees the key or the plain values.
6. **Automatic backups** – Azure SQL Database keeps backups for every database. Point-in-time restore creates a new database from any moment in the retention window, and a deleted database can be restored from its last restore point.
7. **Geo-replication** – a readable secondary copy in another region follows the primary. A failover swaps the two roles.

---

## 💰 Cost & Cleanup

- The VMs, the Azure SQL servers and the replica bill while they exist. Stop (deallocate) the VMs between sessions.
- Wait at least 10 minutes before the first restore, and take your screenshots before deleting anything.
- Delete the geo-replica, then the databases and servers, the Key Vault, both VMs and the resource groups when you finish. Deleting a resource group removes everything in it.

---

## 🔐 Security Notes

This is a lab build. A few settings are deliberate shortcuts and should not be copied into production:

- The VMs have public IP addresses and the SQL Server port is reachable from the internet. Restrict the rule to your own IP, or use a private network or a VPN.
- The `sa` account and the SQL Server certificate trust setting are for lab convenience. Use named accounts and a trusted certificate in production.
- Never commit passwords, connection strings, `.bak` backups or key files. The `.gitignore` excludes `*.bak`, `*.bacpac` and `nation.sql`.
- A forced failover can lose recent transactions. Use a planned failover when you can.

---

## 📖 References

- [Install MariaDB on Ubuntu](https://mariadb.com/kb/en/installing-mariadb-deb-files/)
- [SQL Server on Linux quickstart](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-ubuntu)
- [AdventureWorks sample databases](https://learn.microsoft.com/en-us/sql/samples/adventureworks-install-configure)
- [Dynamic data masking](https://learn.microsoft.com/en-us/sql/relational-databases/security/dynamic-data-masking)
- [Always Encrypted with Azure Key Vault](https://learn.microsoft.com/en-us/sql/relational-databases/security/encryption/always-encrypted-database-engine)
- [Recover an Azure SQL database using backups](https://learn.microsoft.com/en-us/azure/azure-sql/database/recovery-using-backups)
- [Active geo-replication](https://learn.microsoft.com/en-us/azure/azure-sql/database/active-geo-replication-overview)
