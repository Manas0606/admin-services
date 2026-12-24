SET DEFINE OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
-- Run as the schema owner after ddl.sql.
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'master' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as master.');
  END IF;
END;
/
-- Oracle 26ai schema privileges cover current and future tables in master.
GRANT SELECT ANY TABLE, INSERT ANY TABLE, UPDATE ANY TABLE, DELETE ANY TABLE
    ON SCHEMA "master" TO "masteruser";

-- REFERENCES is an object privilege; apply it to all existing application tables.
-- Do not grant REFERENCES on materialized-view backing tables.
BEGIN
  FOR t IN (
    SELECT table_name
    FROM user_tables
    WHERE table_name NOT IN (SELECT mview_name FROM user_mviews)
      AND nested = 'NO'
      AND secondary = 'N'
    ORDER BY table_name
  ) LOOP
    EXECUTE IMMEDIATE 'GRANT REFERENCES ON "master".'
      || DBMS_ASSERT.ENQUOTE_NAME(t.table_name, FALSE)
      || ' TO "masteruser"';
  END LOOP;
END;
/

-- Retain the existing sequence and materialized-view access.
GRANT SELECT ON "master"."batch_step_execution_seq" TO "masteruser";
GRANT SELECT ON "master"."batch_job_execution_seq" TO "masteruser";
GRANT SELECT ON "master"."batch_job_seq" TO "masteruser";
GRANT SELECT ON "master"."mv_syncjob_max_times" TO "masteruser";
