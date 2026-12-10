# Geo-Replication

Active geo-replication keeps a readable secondary copy of a database in another region, ready for failover.

## 1. Create the replica

1. In the Azure Portal search for **SQL databases** and open `proddb-<group>` (or another database on your server).
2. Under **Data management** choose **Replicas** (or **Geo-Replication**) and select **Create replica**.
3. Select a **target region** different from the primary.
4. Under **Server** choose **Create new**. Enter a unique server name (`<prefix>-sql-secondary`), an admin login, a strong password, and the target region, then **OK**.
5. Choose **Review + create**, then **Create**.

## 2. Check the replica

When the deployment finishes, use **Go to resource** to open the secondary database. In the **Features** section of the Overview the geo-replication setting shows it as the **Secondary**.

## 3. Forced failover

1. Open the replicas page for the secondary database. The primary and the secondary servers are listed.
2. Select the **…** menu of the secondary server and choose **Forced failover**, then confirm.
3. When it completes, the roles are swapped: the former secondary is now the primary.

A forced failover can lose transactions that had not reached the secondary yet, so use it only for the exercise or in a real outage. A planned failover waits for the data to sync first and loses nothing.
