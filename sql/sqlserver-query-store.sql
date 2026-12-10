-- sqlserver-query-store.sql
-- Task 2: after restoring AdventureWorksLT2019, set the Query Store to read-only.
-- Written by: Avraham Abel

ALTER DATABASE AdventureWorksLT2019
SET QUERY_STORE (OPERATION_MODE = READ_ONLY);
GO

-- Check the result
SELECT actual_state_desc, desired_state_desc
FROM sys.database_query_store_options;
GO
