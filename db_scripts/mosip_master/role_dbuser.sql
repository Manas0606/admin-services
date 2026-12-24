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
  SELECT COUNT(*) INTO existing_user FROM all_users WHERE UPPER(username) = 'MASTERUSER';
  IF existing_user <> 0 THEN
    RAISE_APPLICATION_ERROR(-20002,'User masteruser already exists; no user dropped or recreated.');
  END IF;
END;
/
ACCEPT app_password CHAR PROMPT 'Enter password for masteruser: ' HIDE
CREATE USER "masteruser" IDENTIFIED BY "&app_password" DEFAULT TABLESPACE USERS TEMPORARY TABLESPACE TEMP;
UNDEFINE app_password
GRANT CREATE SESSION TO "masteruser";
