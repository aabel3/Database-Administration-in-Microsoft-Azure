# Architecture

Reference tables for every resource in the project. The diagram is in [images/topology.svg](images/topology.svg).

## Resource Hierarchy

```
<resource-group>
├── <prefix>-mariadb-vm       Ubuntu VM running MariaDB (nation database)
├── <prefix>-sqlserver-vm     Ubuntu VM running SQL Server on Linux
├── <prefix>-kv               Azure Key Vault (Always Encrypted column master key)
└── <prefix>-sql-primary      Azure SQL logical server
    ├── proddb-<group>
    └── testdb-<group>
<resource-group-2> (second region)
└── <prefix>-sql-secondary    Azure SQL logical server holding the geo-replica
```

## Naming

Replace `<prefix>` with your name or team name and `<group>` with your group number.

| Resource | Name |
|---|---|
| Resource group | `<resource-group>` (the one assigned to you) |
| MariaDB VM | `<prefix>-mariadb-vm` |
| SQL Server VM | `<prefix>-sqlserver-vm` |
| Key Vault | `<prefix>-kv` |
| Azure SQL server (primary / secondary) | `<prefix>-sql-primary`, `<prefix>-sql-secondary` |
| Databases | `proddb-<group>`, `testdb-<group>` |

## Virtual Machines

| VM | Image | Role | Open ports |
|---|---|---|---|
| `<prefix>-mariadb-vm` | Ubuntu Server (latest available) | MariaDB server, `nation` database | 22 (SSH) |
| `<prefix>-sqlserver-vm` | Free SQL Server on Ubuntu (Azure SQL marketplace offer) | SQL Server on Linux, AdventureWorks databases | 22 (SSH), 1433 (SQL) |

Both VMs have a public IP address for the lab. Restrict every inbound rule to your own public IP.

## Databases

| Database | Where | Purpose |
|---|---|---|
| `nation` | MariaDB VM | Course data set loaded from your own `nation.sql`, queried with SQL |
| `AdventureWorksLT2019` | SQL Server VM | Light sample database, Query Store set to read only |
| `AdventureWorks2019` | SQL Server VM | Used for the `devuser` permissions, data masking and Always Encrypted work |
| `proddb-<group>` | Azure SQL, primary | Table with 5 rows, backed up and later deleted |
| `testdb-<group>` | Azure SQL, primary | Receives the point-in-time restore of the table |

## Security Settings

| Item | Value |
|---|---|
| NSG rule | Allow TCP 1433, priority lower than the default `DenyAllInbound` (a smaller number is evaluated first) |
| SQL Server connection | SSMS with `sa`, **Trust server certificate** ticked |
| Limited user | `devuser`: create tables, views and procedures, execute, select and update on `HumanResources` |
| Dynamic data mask | `email()` on the email column, shown as `aXXX@XXXX.com` |
| Key Vault permissions | Decrypt, Encrypt, Unwrap Key, Wrap Key, Verify, Sign (and Get, List, Create for the wizard) |
| Always Encrypted | Deterministic encryption, Azure Key Vault as the key store |

## Licensing

| Item | Choice | Notes |
|---|---|---|
| MariaDB | Open source | No licence cost |
| SQL Server on Ubuntu | Free (Developer or Express) edition image | Not for production use |
| Azure SQL Database | Billed by compute tier and storage | Use the smallest tier and delete when finished |
