---
description: Add a table with its five CRUD stored procedures to an existing SQL Server database script set
argument-hint: <table and its columns, e.g. "Supplier with name, email, phone; Product gets a SupplierId">
---

Add to the existing SQL Server scripts in this project:

$ARGUMENTS

Follow the `sqlserver-crud` skill and its `crud-template.sql` exactly.

1. Read the existing files in `sql/` first to learn the database name, naming style and existing tables. If there is no `sql/` folder, suggest `/sqlserver-crud:new-database` instead and stop.
2. Append the new table (and any new foreign keys on existing tables, using `ALTER TABLE ... ADD` guarded by `IF COL_LENGTH(...) IS NULL` / `IF OBJECT_ID(...) IS NULL`) to `sql/02_tables.sql`, after any table it references.
3. Append its five procedures to `sql/03_crud_procedures.sql`. If an existing table gained a column, update that table's Create, Update, GetById and List procedures too.
4. Add sample rows to `sql/04_sample_data.sql`, test calls to `sql/05_tests.sql`, and the table to `sql/README.md`.
5. Summarise what changed and remind the user to re-run scripts 02 to 05 in SSMS (they are idempotent).
