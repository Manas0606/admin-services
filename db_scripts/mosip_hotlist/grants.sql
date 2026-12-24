SET DEFINE OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
-- Run as the schema owner after ddl.sql.
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'hotlist' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as hotlist.');
  END IF;
END;
/
GRANT SELECT ANY TABLE, INSERT ANY TABLE, UPDATE ANY TABLE, DELETE ANY TABLE
    ON SCHEMA "hotlist" TO "hotlistuser";
GRANT REFERENCES ON "hotlist"."hotlist" TO "hotlistuser";
GRANT REFERENCES ON "hotlist"."hotlist_h" TO "hotlistuser";
