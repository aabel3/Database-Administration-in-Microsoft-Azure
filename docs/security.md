# Security

All steps run against `AdventureWorks2019` on the SQL Server VM, connected in SSMS as `sa`.

## 1. Create `devuser` and grant privileges

Run the first part of [../sql/security-devuser.sql](../sql/security-devuser.sql). It creates the login and user, then grants:

| Privilege | Statement |
|---|---|
| Create tables | `GRANT CREATE TABLE TO devuser` |
| Create views | `GRANT CREATE VIEW TO devuser` |
| Create procedures | `GRANT CREATE PROCEDURE TO devuser` |
| Run procedures | `GRANT EXECUTE TO devuser` |
| Select and update on `HumanResources` | `GRANT SELECT, UPDATE ON SCHEMA::HumanResources TO devuser` |

> Use your own password for the login and never commit it.

## 2. Dynamic data masking

1. Add the mask to the email column:

```
ALTER TABLE Person.EmailAddress
ALTER COLUMN EmailAddress ADD MASKED WITH (FUNCTION = 'email()');
```

2. Grant `devuser` read access to the table, then read it as that user:

```
GRANT SELECT ON Person.EmailAddress TO devuser;
EXECUTE AS USER = 'devuser';
SELECT TOP 10 EmailAddress FROM Person.EmailAddress;
REVERT;
```

The column comes back in the masked form `aXXX@XXXX.com`, while an administrator still sees the real values.

> The same steps work on `SalesLT.Customer` if you use `AdventureWorksLT2019` instead.

## 3. Azure Key Vault

1. In the Azure Portal create a Key Vault named `<prefix>-kv` in your resource group.
2. Open **Access policies** and add a policy for your own account. Under **Key permissions** tick **Select all** (or at least Decrypt, Encrypt, Unwrap Key, Wrap Key, Verify and Sign, plus Get, List and Create). Save.

## 4. Always Encrypted on the email column

1. Remove the mask first:

```
ALTER TABLE Person.EmailAddress
ALTER COLUMN EmailAddress DROP MASKED;
```

2. In SSMS right-click the table or column and choose **Encrypt Columns**.
3. Select `EmailAddress` and set the encryption type to **Deterministic**.
4. For the master key choose **Azure Key Vault**, sign in, select `<prefix>-kv` and let the wizard create the column master key and the column encryption key.
5. Finish the wizard. The summary should show the master key, the encryption key and the encryption operation as successful.

Deterministic encryption always turns the same value into the same ciphertext, so the column can still be used in equality searches and joins. Randomised encryption is stronger but does not allow them.
