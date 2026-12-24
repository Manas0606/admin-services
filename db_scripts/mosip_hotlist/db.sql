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
  SELECT COUNT(*) INTO existing_user FROM all_users WHERE UPPER(username) = 'HOTLIST';
  IF existing_user <> 0 THEN
    RAISE_APPLICATION_ERROR(-20002,'User hotlist already exists; no user dropped or recreated.');
  END IF;
END;
/
ACCEPT owner_password CHAR PROMPT 'Enter password for hotlist: ' HIDE
CREATE USER "hotlist" IDENTIFIED BY "&owner_password" DEFAULT TABLESPACE USERS TEMPORARY TABLESPACE TEMP QUOTA UNLIMITED ON USERS;
UNDEFINE owner_password
GRANT CREATE SESSION, CREATE TABLE TO "hotlist";
