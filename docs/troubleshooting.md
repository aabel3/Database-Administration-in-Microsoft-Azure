# Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `ssh` times out | NSG has no rule for port 22, or the VM is stopped | Add an inbound rule for your public IP, and start the VM |
| `source nation.sql` says file not found | Wrong path, or the file was not copied | Check the path with `ls`, and copy the file again with `scp` |
| MariaDB asks for a password you never set | `sudo mysql` uses the socket account | Use `sudo mysql` or set a root password with `ALTER USER` |
| SSMS cannot connect to the VM | Port 1433 blocked, or service not running | Add the NSG rule and run `sudo systemctl start mssql-server` |
| SSMS says the certificate chain is not trusted | The server uses a self-signed certificate | Tick **Trust server certificate** or add `TrustServerCertificate=True` |
| NSG rule has no effect | Its priority number is higher than `DenyAllInbound` | Use a lower number so it is evaluated first |
| `RESTORE DATABASE` fails | Wrong file path or insufficient permissions | Copy the `.bak` into `/var/opt/mssql/data` and check the logical file names |
| `devuser` cannot read the table | Missing `SELECT` grant | `GRANT SELECT ON Person.EmailAddress TO devuser` |
| Mask not applied | The user has `UNMASK`, or is a member of `db_owner` | Test with a plain user without those rights |
| Always Encrypted wizard cannot see the Key Vault | Access policy missing or wrong account | Add the policy with the key permissions and sign in with the same account |
| Restore shows **No restore point available** | The database is new | Wait at least 10 minutes |
| Deleted database not listed | Wrong server, or the server was deleted | Look under **Deleted databases** on the same logical server |
| No target region for geo-replication | Region not available for your subscription | Pick another region with a green hexagon |
| Cannot connect to Azure SQL | Server firewall blocks your IP | Add your public IP in the server's networking settings |
