WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET SQLBLANKLINES ON
SET DEFINE OFF

-- Run as the schema owner in the target PDB.
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'hotlist' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as hotlist in the target PDB.');
  END IF;
END;
/

@@ddl/hotlist-hotlist.sql
@@ddl/hotlist-hotlist_h.sql
