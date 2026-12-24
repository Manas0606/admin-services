SET DEFINE OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
-- Run as the schema owner after ddl.sql.
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'hotlist' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as hotlist.');
  END IF;
END;
/
GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES ON "hotlist"."hotlist" TO "hotlistuser";
GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES ON "hotlist"."hotlist_h" TO "hotlistuser";
