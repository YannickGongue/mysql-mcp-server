---
name: sqlserver-crud
description: Design Microsoft SQL Server databases and write T-SQL CRUD code (tables, keys, indexes, Create/Read/Update/Delete stored procedures) to run in SQL Server Management Studio (SSMS) or sqlcmd. Use when the user wants to build, extend or fix a SQL Server / SSMS / MSSQL / T-SQL database, schema, table or CRUD procedure. Not for MySQL, PostgreSQL or SQLite.
---

# SQL Server CRUD

Produce T-SQL that runs as-is in SQL Server Management Studio (SSMS) on SQL Server 2016 SP1 or later (including Express and Developer editions).

If the user says "MySQL Server Management" or similar, they almost always mean **Microsoft SQL Server Management Studio**. Say that you are assuming SQL Server, and switch only if they confirm they use MySQL.

## Output layout

Write the scripts to a `sql/` folder in the current project (create it if needed), numbered so they run in order:

| File | Contents |
|---|---|
| `01_create_database.sql` | `CREATE DATABASE` (only if missing), then `USE` |
| `02_tables.sql` | Schemas, tables, primary keys, foreign keys, checks, indexes |
| `03_crud_procedures.sql` | Create / GetById / List / Update / Delete procedure for every table |
| `04_sample_data.sql` | A few realistic rows per table, inserted **through the Create procedures** |
| `05_tests.sql` | Script that calls every procedure and prints the results |
| `README.md` | How to run the scripts in SSMS, and the list of tables and procedures |

Every file starts with `USE [<DatabaseName>]; GO` (except `01`, which creates it) so each one can be opened and run on its own in SSMS.

## Design rules

- **Ask, don't guess, on business meaning.** If the description leaves the entities or their relationships unclear, ask one short round of questions before writing. Column types, keys and naming you decide yourself.
- **Names:** PascalCase singular tables (`Customer`, `OrderItem`) in the `dbo` schema unless the user asks for schemas. Primary key `<Table>Id`. Foreign key column named the same as the key it points to.
- **Keys:** `INT IDENTITY(1,1)` primary keys by default; `BIGINT` for tables expected to exceed ~2 billion rows. Name constraints: `PK_<Table>`, `FK_<Table>_<RefTable>`, `UQ_<Table>_<Col>`, `CK_<Table>_<Rule>`, `DF_<Table>_<Col>`, `IX_<Table>_<Cols>`.
- **Types:** `NVARCHAR(n)` for text (never `TEXT`/`NTEXT`), `DECIMAL(19,4)` for money, `DATETIME2(0)` for timestamps, `DATE` for dates, `BIT` for flags. Use `NVARCHAR(MAX)` only for genuinely long text.
- **Audit columns on every table:** `CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME()`, `UpdatedAt DATETIME2(0) NULL`, and `RowVer ROWVERSION` for optimistic concurrency.
- **Index every foreign key column.** Add `UNIQUE` constraints for natural keys (email, SKU, code).
- **Idempotent scripts:** guard creation with `IF DB_ID(...) IS NULL`, `IF OBJECT_ID(...) IS NULL`; use `CREATE OR ALTER PROCEDURE`. Re-running a script must never fail or duplicate data (sample data: insert only if the table is empty).
- **Order:** create parent tables before child tables; separate batches with `GO`.

## CRUD procedure rules

Generate five procedures per table, following [crud-template.sql](crud-template.sql) exactly:

| Procedure | Behaviour |
|---|---|
| `usp_<Table>_Create` | Inserts one row, returns it with `OUTPUT INSERTED.*` |
| `usp_<Table>_GetById` | Returns one row, or no rows if not found |
| `usp_<Table>_List` | Paged list (`@PageNumber`, `@PageSize`) with optional `@Search` on the main text column, plus `TotalCount` |
| `usp_<Table>_Update` | Updates all editable columns; requires `@RowVer`; raises error `50001` if the row is missing and `50002` if someone else changed it |
| `usp_<Table>_Delete` | Deletes by id; raises `50001` if missing; raises `50003` with a clear message if child rows still reference it |

Every procedure: `SET NOCOUNT ON; SET XACT_ABORT ON;`, parameters typed exactly like their columns, `TRY...CATCH` with `THROW` on writes, no `SELECT *` except `OUTPUT INSERTED.*`/`DELETED.*`, no dynamic SQL.

## Running the scripts

- **SSMS:** File → Open → each file in order → Execute (F5).
- **Command line** (if `sqlcmd` is installed): `sqlcmd -S <server> -E -b -i sql\01_create_database.sql` (`-E` = Windows login; use `-U <user> -P` for SQL login, and let the user type the password themselves). Common servers: `localhost`, `.\SQLEXPRESS`, `(localdb)\MSSQLLocalDB`.
- Never run `DROP DATABASE`, `DROP TABLE`, `TRUNCATE` or a `DELETE` without a `WHERE` against the user's server without asking first.

After writing, tell the user which files were created, the tables and procedures, and how to run them.
