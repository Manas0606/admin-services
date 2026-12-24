-- Run as SYSTEM in the target PDB (Oracle users own schemas).
SET DEFINE ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
DECLARE
  existing_user NUMBER;
BEGIN
  IF SYS_CONTEXT('USERENV','CON_NAME') = 'CDB$ROOT'
      OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'SYSTEM' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as SYSTEM in the target PDB.');
  END IF;
  -- PostgreSQL created mosip_master with UTF8 encoding; require the equivalent PDB character set.
  SELECT COUNT(*) INTO existing_user FROM nls_database_parameters
    WHERE parameter = 'NLS_CHARACTERSET' AND value = 'AL32UTF8';
  IF existing_user <> 1 THEN
    RAISE_APPLICATION_ERROR(-20002,'AL32UTF8 database character set required.');
  END IF;
  SELECT COUNT(*) INTO existing_user FROM all_users
    WHERE UPPER(username) IN ('MASTER', 'MASTERUSER');
  IF existing_user <> 0 THEN
    RAISE_APPLICATION_ERROR(-20003,'Existing master/masteruser detected; no user dropped or recreated.');
  END IF;
END;
/
ACCEPT owner_password CHAR PROMPT 'Enter password for master: ' HIDE
CREATE USER "master" IDENTIFIED BY "&owner_password" DEFAULT TABLESPACE USERS TEMPORARY TABLESPACE TEMP QUOTA UNLIMITED ON USERS;
UNDEFINE owner_password
GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE MATERIALIZED VIEW TO "master";
