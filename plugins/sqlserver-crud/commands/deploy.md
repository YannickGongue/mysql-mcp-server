---
description: Run the generated SQL scripts against a SQL Server instance with sqlcmd and report the results
argument-hint: [server, e.g. localhost, .\SQLEXPRESS or (localdb)\MSSQLLocalDB]
allowed-tools: Bash(sqlcmd:*), PowerShell(sqlcmd *), Read, Glob
---

Deploy the scripts in `sql/` to SQL Server.

Server: $ARGUMENTS

1. List the `sql/*.sql` files in name order. If there are none, suggest `/sqlserver-crud:new-database` and stop.
2. Check that `sqlcmd` is installed (`sqlcmd -?`). If it is not, tell the user to either open the files in SSMS and press F5 on each in order, or install sqlcmd (`winget install Microsoft.Sqlcmd`), and stop.
3. If no server was given, ask which one (common: `localhost`, `.\SQLEXPRESS`, `(localdb)\MSSQLLocalDB`). Use Windows authentication (`-E`). If the user needs a SQL login, ask them to run the command themselves so they type the password, and never put a password in a command.
4. Show the exact commands and ask for a yes before running them. Then run each file in order with `sqlcmd -S <server> -E -b -i <file>` and stop at the first failure.
5. Report which scripts succeeded, the error text and line for any failure, and a likely fix. Never run DROP, TRUNCATE or unfiltered DELETE statements that are not already in the user's scripts.
