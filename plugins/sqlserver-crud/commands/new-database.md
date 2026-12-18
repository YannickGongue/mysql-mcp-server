---
description: Design a new SQL Server database from a description and generate its tables, CRUD procedures, sample data and tests
argument-hint: <database name and what it stores, e.g. "LibraryDb for books, members and loans">
---

Build a new Microsoft SQL Server database for SSMS from this description:

$ARGUMENTS

Follow the `sqlserver-crud` skill and its `crud-template.sql` exactly.

1. If the description is empty, ask what the database is for and stop.
2. Pick a PascalCase database name (use the one given if any). List the tables, their columns and relationships in a short outline. If the business meaning is unclear (which entities, one-to-many vs many-to-many), ask one round of questions before writing anything.
3. Write `sql/01_create_database.sql` through `sql/05_tests.sql` and `sql/README.md` in the current project folder, as the skill describes, with all five CRUD procedures for every table.
4. Re-read the scripts once to check: parents created before children, every `GO` in place, every foreign key indexed, procedure parameters match column types.
5. Finish with the table list, the procedure list, and how to run the scripts in SSMS (and the `/sqlserver-crud:deploy` command if they want Claude to run them).
