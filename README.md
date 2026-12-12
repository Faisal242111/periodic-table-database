# Periodic Table Database

Database Systems course project, Jazan University.
An Oracle database of the 118 elements and common compounds, with a website that searches and displays the relationships between them.

**Team:** Faisal Mohammed Al-Faifi, Anas Hamood Ballah, Sultan Hasan Hakami  
**Supervisor:** Dr. Hussain Al-Hassan Atoudi

## Features
- 118 elements and 27+ common compounds (water, salt, glucose, aspirin, caffeine, and more)
- Interactive periodic table with search by name, symbol or number
- Click an element to see the compounds that contain it; click a compound to highlight its elements
- Arabic and English interface, with fun facts about elements and everyday uses of each compound
- Two user levels enforced by Oracle roles: **student** (read only) and **teacher** (can add and delete compounds)

![Website](docs/website.png)

## Public demo
The `docs/` folder also holds a read-only copy of the website (`docs/index.html` with `docs/data.json`, exported from the Oracle database) so it can be opened by anyone through GitHub Pages without installing Oracle. The full version, running live against Oracle, is in `app/`.

## Database design
Three tables. `compound_component` resolves the many-to-many relationship between `element` and `compound`, and uses a composite primary key (`atomic_number`, `compound_id`).

![ERD](docs/erd.png)

Example: water (H2O) has two component rows: hydrogen with atom count 2, and oxygen with atom count 1.

The demo queries (a three-table JOIN, compounds containing oxygen, atoms per compound) are in `sql/queries.sql`.

## SQL command types used
| Type | Commands | Where |
|---|---|---|
| DDL | CREATE, ALTER, DROP, TRUNCATE | `sql/schema.sql`, `sql/commands_demo.sql` |
| DML | SELECT, INSERT, UPDATE, DELETE | `sql/data*.sql`, `sql/queries.sql`, website |
| TCL | COMMIT, ROLLBACK, SAVEPOINT | data scripts, website saves, `sql/commands_demo.sql` |
| DCL | CREATE ROLE, GRANT, REVOKE | `sql/roles.sql`, `sql/commands_demo.sql` |

## Roles
| Account | Role | Permissions |
|---|---|---|
| `periodic` | schema owner | full control of the tables |
| `teacher_user` | `periodic_teacher` | SELECT on all tables; INSERT, UPDATE, DELETE on compounds and components |
| `student_user` | `periodic_viewer` | SELECT only |

Passwords are not stored in this repository. `sql/roles.sql` asks for them when it runs, and the website reads its connection details from a local `.env` file that is not uploaded (see `app/.env.example`).

## How to run
Requirements: Oracle Database Free (service `FREEPDB1`) and Node.js.

1. Create the schema owner (as SYSTEM on `FREEPDB1`): 
   ```sql
   ALTER SESSION SET CONTAINER = FREEPDB1;
   CREATE USER periodic IDENTIFIED BY "<choose a password>" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
   GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO periodic;
   ```
2. As `periodic`, run in order: `sql/schema.sql`, `sql/data.sql`, `sql/data_elements.sql`, `sql/data_compounds.sql` (in SQL*Plus: `@sql/schema.sql`).
3. As SYSTEM, run `sql/roles.sql` (it prompts for the two passwords).
4. In `app/`, copy `.env.example` to `.env` and set the student password, then:
   ```
   npm install
   npm start
   ```
5. Open http://localhost:3000. Use **Teacher login** with `teacher_user` to add compounds.

Browsers cannot connect to Oracle directly, so the Node.js API in `app/server.js` sits between the website and the database. It uses bind variables for all queries.

## Documentation and testing
- [Normalization, 1NF to BCNF](docs/normalization.md)
- [Test plan and results](docs/testing.md)
- `sql/tests.sql` checks referential integrity and constraints; `sql/commands_demo.sql` demonstrates the SQL command types.

## Copyright
Copyright (c) 2026 Faisal Mohammed Al-Faifi, Anas Hamood Ballah, Sultan Hasan Hakami. All rights reserved. See [LICENSE](LICENSE).
