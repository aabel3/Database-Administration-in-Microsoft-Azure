-- azure-sql-backup-restore.sql
-- Task 4: sample data for the backup and restore exercise.
-- Run in the database proddb-<group> on your Azure SQL logical server.
-- Written by: Avraham Abel

CREATE TABLE SampleMembers (
    PersonID  INT,
    FirstName VARCHAR(255)
);
GO

INSERT INTO SampleMembers VALUES (101, 'Alice');
INSERT INTO SampleMembers VALUES (102, 'Bob');
INSERT INTO SampleMembers VALUES (103, 'Carol');
INSERT INTO SampleMembers VALUES (104, 'Dave');
INSERT INTO SampleMembers VALUES (105, 'Erin');
GO

SELECT * FROM SampleMembers;
GO

-- After the point-in-time restore into testdb-<group>, run the same SELECT there.
-- The restore must show all 5 rows.
