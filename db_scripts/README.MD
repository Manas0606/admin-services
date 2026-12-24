## MOSIP Admin Services database scripts — Oracle 26ai

The existing PostgreSQL folder/file structure is retained for the mosip_master and
mosip_hotlist schemas. Connect to an existing Oracle 26ai pluggable database
(PDB); mosip_master and mosip_hotlist are schema folders, not Oracle databases.

### Prerequisites

- Oracle 26ai (native SQL BOOLEAN support); SQL Developer or SQL*Plus for DDL.
- Masterdata seed load: Python 3 (standard library only), Oracle SQL*Plus and
  SQL*Loader (sqlldr). For Windows, use the matching Instant Client Basic,
  SQL*Plus and Tools packages in one directory on PATH. The Docker option
  uses the SQL*Plus and SQL*Loader clients inside the Oracle container.
- An existing PDB, e.g. local Oracle Free FREEPDB1, with an AL32UTF8 database
  character set, USERS and TEMP tablespaces, and an administrator connection as SYSTEM.
- A fresh schema installation; no script automatically drops existing users or
  truncates data. Use a disposable local PDB for migration testing.

### Manual deployment (SQL Developer: Run Script / F5)

In the respective schema directory, run the existing scripts in this order:

1. Connect as SYSTEM to the selected PDB and run db.sql (creates the schema owner).
2. As SYSTEM in the same PDB, run role_dbuser.sql (creates the runtime user).
3. Connect as the schema owner ("master" or "hotlist", case-sensitive).
4. Run ddl.sql, then grants.sql. DDL includes the original individual SQL files
   via relative @@ paths; open the wrapper from the repository's schema directory.
5. For master only, from the mosip_master directory run
   `python3 load_csv.py --connect //host:port/service` (Windows: `py -3` instead
   of `python3`). Enter the existing lowercase master password. As with
   PostgreSQL COPY, the original CSV files in dml/ are read at deployment time.
   The existing dml.sql contains their ordered file/column manifest and the
   post-load materialized-view refresh; do not run it alone to load data.
   The shared helper prepares temporary SQL*Loader control files (not checked
   in), handles Boolean and timestamp conversion including CSV now(), and
   verifies each table against its actual CSV row count. The original UTF-8
   CSVs and all values are unchanged.
   SQL*Loader commits during each load; a failed or interrupted run can leave
   committed rows. No automatic truncation or cleanup is performed, and the
   loader refuses to run against any populated seed table.
   Hotlist has no static seed DML.

### Shell deployment

Edit the existing deploy.properties in the schema directory; set
DB_SERVERIP, DB_PORT, and DEFAULT_DB_NAME to the PDB service (e.g. port 1522
for a local Docker port mapping, service FREEPDB1). Keep SU_USER=SYSTEM.
DML_FLAG=1 loads master seed data, and DML_FLAG=0 skips it.

Run bash deploy.sh deploy.properties in the respective directory.
On Windows, deploy.bat supports fresh installation, existing empty schema,
and seed-only modes. It uses the same CSV loader and prompts again for the
master password before loading. For direct remote Oracle, Docker is not needed.
SQL*Plus is required. Set SU_USER_PWD, SCHEMA_PWD, and DBUSER_PWD in the
environment or enter them at the hidden terminal prompts. Passwords are never
stored in the properties file. The shell entry point does not accept double
quotes, ampersands, or line breaks in passwords because of SQL*Plus substitution.

### Oracle differences

- Quoted lowercase object names preserve PostgreSQL's unquoted lowercase
  catalog names; use the exact names when querying or supplying ORM/native SQL.
  The original quoted hotlist constraint names retain their case.
- PostgreSQL varchar lengths use Oracle VARCHAR2(n CHAR); Oracle still has a
  byte limit controlled by MAX_STRING_SIZE. Unbounded text uses CLOB.
- SQL BOOLEAN is retained; timestamp precision is six fractional digits;
  time-only columns use INTERVAL DAY TO SECOND, and small/integer/big integer
  mappings include range checks. Oracle treats empty strings as NULL.
- Oracle has no PostgreSQL-style partial index, MATCH FULL syntax, or schema
  TRUNCATE privilege. Function-based indexes preserve conditional uniqueness
  and PostgreSQL NULL-distinct uniqueness for nullable composite keys.
  Duplicate equivalent indexes are not recreated. MATCH FULL is redundant
  for the affected NOT NULL keys.
- Masterdata CRUD uses Oracle 26ai schema-level grants for current and future
  tables, matching the PostgreSQL schema-wide approach. REFERENCES remains an
  object privilege and is granted to existing application tables in a loop.
  For new tables, rerun grants.sql if REFERENCES is required. Sequence SELECT
  and materialized-view SELECT remain explicit. Hotlist retains object-level
  grants. Do not use DROP ANY TABLE to emulate TRUNCATE.
- drop_db.sql and drop_role.sql are inspection-only with commented destructive
  statements. Do not uncomment or run those statements on a shared database.
- Java code, entities, repositories, services, CSVs, and spreadsheet sources
  are unchanged. Application/JDBC/ORM execution is a separate compatibility test.
- Historical PostgreSQL-only cleanup scripts are not part of the fresh Oracle deployment.
