-- security-devuser.sql
-- Task 3: create a limited user, mask a column, then let the user read the masked data.
-- Run as an administrator (for example sa) in SSMS.
-- Replace <strong-password> with your own password. Never commit a real password.
-- Written by: Avraham Abel

USE AdventureWorks2019;
GO

-- 1. Login and database user
CREATE LOGIN devuser WITH PASSWORD = '<strong-password>';
CREATE USER devuser FOR LOGIN devuser;
GO

-- 2. Privileges: create tables and views, create and run procedures,
--    select and update on the HumanResources schema
GRANT CREATE TABLE     TO devuser;
GRANT CREATE VIEW      TO devuser;
GRANT CREATE PROCEDURE TO devuser;
GRANT EXECUTE          TO devuser;
GRANT SELECT, UPDATE ON SCHEMA::HumanResources TO devuser;
GO

-- 3. Dynamic data mask on the email column (shows aXXX@XXXX.com)
ALTER TABLE Person.EmailAddress
ALTER COLUMN EmailAddress ADD MASKED WITH (FUNCTION = 'email()');
GO

-- 4. Let devuser read the table; the column comes back masked
GRANT SELECT ON Person.EmailAddress TO devuser;
GO

-- 5. Prove it: run as devuser
EXECUTE AS USER = 'devuser';
SELECT TOP 10 EmailAddress FROM Person.EmailAddress;
REVERT;
GO

-- 6. Before encrypting the column, remove the mask
ALTER TABLE Person.EmailAddress
ALTER COLUMN EmailAddress DROP MASKED;
GO
-- Then encrypt EmailAddress with the Always Encrypted wizard in SSMS
-- (Deterministic encryption, Azure Key Vault as the key store provider).
-- See docs/security.md.
