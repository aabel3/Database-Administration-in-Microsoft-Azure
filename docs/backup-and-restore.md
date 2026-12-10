# Backup and Restore in Azure SQL Database

Azure SQL Database takes automatic backups of every database. This page walks through a point-in-time restore and the recovery of a deleted database.

## 1. Create the database and a table

1. In the Azure Portal create an Azure SQL logical server `<prefix>-sql-primary` and a database `proddb-<group>` (smallest tier).
2. Add your public IP to the server's firewall, connect in SSMS and run [../sql/azure-sql-backup-restore.sql](../sql/azure-sql-backup-restore.sql). It creates a table with two columns and inserts five rows.

## 2. Wait for a restore point

Open the server, then **Backups**. A new database shows **No restore point available** at first. Wait at least 10 minutes until an earliest restore point appears.

## 3. Point-in-time restore into `testdb-<group>`

1. Open `proddb-<group>` and select **Restore**.
2. Source: **Point-in-time**. Pick the latest restore point.
3. Database name: `testdb-<group>`, on the same server.
4. Create it and wait for the deployment to finish.
5. Connect to `testdb-<group>` and run `SELECT * FROM SampleMembers;`. All five rows must be there.

## 4. Delete the database and restore it

1. Delete `proddb-<group>` and wait 5 to 10 minutes.
2. Open the server, then **Deleted databases**.
3. Select `proddb-<group>` and choose **Restore**. Keep the restore point of the deleted database.
4. Name the restored database and create it.
5. Connect and run the `SELECT` again to prove the table is back.

> A deleted database can only be restored from the server's **Deleted databases** list, so do not delete the logical server before restoring.
