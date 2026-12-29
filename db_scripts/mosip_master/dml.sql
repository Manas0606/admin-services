-- Oracle SQL*Loader configuration for the PostgreSQL masterdata CSVs.
-- Run through the standalone Windows runner or deploy.sh in a temporary working directory.
-- No seed values are embedded here. This script creates transient control files
-- and an ordered manifest for the native loader.
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK OFF
SET HEADING OFF
SET PAGESIZE 0
SET LINESIZE 32767
SET TRIMSPOOL ON
SET TAB OFF
SET SERVEROUTPUT ON SIZE UNLIMITED FORMAT WRAPPED

SET TERMOUT OFF
SPOOL seed_controls.sql REPLACE
DECLARE
  n NUMBER;
  TYPE manifest_type IS TABLE OF VARCHAR2(4000) INDEX BY PLS_INTEGER;
  manifest manifest_type;
  PROCEDURE seed(p_table VARCHAR2, p_columns VARCHAR2) IS
    columns_list VARCHAR2(4000) := LOWER(p_columns);
    seed_column VARCHAR2(128);
    field VARCHAR2(4000);
    bind_name VARCHAR2(140);
    target_type VARCHAR2(128);
    field_bytes PLS_INTEGER;
    pos PLS_INTEGER := 1;
    comma_pos PLS_INTEGER;
    use_deleted_default BOOLEAN := INSTR(',' || LOWER(p_columns) || ',', ',is_deleted,') = 0;
    PROCEDURE line(p_text VARCHAR2) IS
    BEGIN
      DBMS_OUTPUT.PUT_LINE('PROMPT ' || p_text);
    END;
  BEGIN
    -- All seed tables must be empty before SQL*Loader runs.
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM "master"."' || p_table ||
                      '" WHERE ROWNUM = 1' INTO n;
    IF n <> 0 THEN
      RAISE_APPLICATION_ERROR(-20003, 'Seed table not empty: ' || p_table);
    END IF;

    DBMS_OUTPUT.PUT_LINE('SPOOL seed_' || p_table || '.ctl REPLACE');
    -- Conventional bulk loading retains constraints, indexes and triggers.
    line('OPTIONS (ROWS=5000, BINDSIZE=8388608, READSIZE=8388608, SKIP=1, ERRORS=0, DIRECT=FALSE, SILENT=(HEADER,FEEDBACK))');
    line('LOAD DATA');
    line('CHARACTERSET AL32UTF8');
    line('INFILE ''dml/master-' || p_table || '.csv''');
    line('INSERT');
    line('PRESERVE BLANKS');
    line('INTO TABLE "master"."' || p_table || '"');
    line('FIELDS CSV WITH EMBEDDED');
    line('TRAILING NULLCOLS');
    line('(');
    LOOP
      comma_pos := INSTR(columns_list, ',', pos);
      IF comma_pos = 0 THEN
        seed_column := SUBSTR(columns_list, pos);
      ELSE
        seed_column := SUBSTR(columns_list, pos, comma_pos - pos);
      END IF;
      SELECT data_type, data_length INTO target_type, field_bytes
        FROM user_tab_columns
        WHERE table_name = p_table AND user_tab_columns.column_name = seed_column;
      -- The bind-array size depends on field widths, not just actual CSV size.
      IF target_type = 'BOOLEAN' THEN
        field_bytes := 16;
      ELSIF target_type LIKE 'TIMESTAMP%' THEN
        field_bytes := 64;
      ELSIF target_type = 'NUMBER' THEN
        field_bytes := 40;
      ELSIF target_type = 'CLOB' THEN
        -- Read JSON directly from the primary CSV, including embedded line breaks.
        -- The 1 MiB field limit accommodates large JSON documents without
        -- VARCHAR2 conversion or row-by-row SQL.
        field_bytes := 1048576;
      ELSIF target_type NOT IN ('VARCHAR2', 'CHAR') THEN
        RAISE_APPLICATION_ERROR(-20005, 'Unsupported seed field type: ' || target_type);
      END IF;
      field := '"' || seed_column || '" CHAR(' || TO_CHAR(field_bytes, 'FM9999990') || ')';
      bind_name := ':\"' || seed_column || '\"';
      IF target_type = 'BOOLEAN' THEN
        field := field || ' "TO_BOOLEAN(' || bind_name || ')"';
      ELSIF target_type LIKE 'TIMESTAMP%' THEN
        field := field || ' "CASE WHEN ' || bind_name ||
                 ' = ''now()'' THEN LOCALTIMESTAMP(6) ELSE TO_TIMESTAMP(' ||
                 bind_name || ', ''YYYY-MM-DD HH24:MI:SS.FF'') END"';
      ELSIF seed_column IN ('method_seq', 'priority', 'id_version', 'version', 'identity_schema_version') THEN
        field := field || ' "TO_NUMBER(' || bind_name || ')"';
      END IF;
      IF comma_pos <> 0 OR use_deleted_default THEN
        field := field || ',';
      END IF;
      line('  ' || field);
      EXIT WHEN comma_pos = 0;
      pos := comma_pos + 1;
    END LOOP;
    -- Preserve the DDL default just as COPY does for omitted columns.
    IF use_deleted_default THEN
      line('  "is_deleted" EXPRESSION "DEFAULT"');
    END IF;
    line(')');
    DBMS_OUTPUT.PUT_LINE('SPOOL OFF');
    manifest(manifest.COUNT + 1) := 'PROMPT ' || p_table || '|' || p_columns;
  END;
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'master'
     OR SYS_CONTEXT('USERENV','CON_NAME') = 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as lowercase master in the target PDB.');
  END IF;
  SELECT COUNT(*) INTO n FROM nls_database_parameters
    WHERE parameter = 'NLS_CHARACTERSET' AND value = 'AL32UTF8';
  IF n <> 1 THEN
    RAISE_APPLICATION_ERROR(-20002,'AL32UTF8 database character set required.');
  END IF;

  SELECT COUNT(*) INTO n FROM user_tables WHERE table_name <> 'mv_syncjob_max_times';
  IF n <> 63 THEN RAISE_APPLICATION_ERROR(-20006, 'Expected 63 masterdata tables.'); END IF;
  SELECT COUNT(*) INTO n FROM user_sequences;
  IF n <> 3 THEN RAISE_APPLICATION_ERROR(-20007, 'Expected 3 masterdata sequences.'); END IF;
  SELECT COUNT(*) INTO n FROM user_mviews WHERE mview_name = 'mv_syncjob_max_times';
  IF n <> 1 THEN RAISE_APPLICATION_ERROR(-20008, 'Expected mv_syncjob_max_times.'); END IF;

  -- Same table order and source column mappings as PostgreSQL COPY.
  seed('app_detail', 'id,name,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('authentication_method', 'code,method_seq,lang_code,is_active,cr_by,cr_dtimes');
  seed('biometric_type', 'code,name,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('module_detail', 'id,name,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('process_list', 'id,name,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('reason_category', 'code,name,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('role_list', 'code,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('template_file_format', 'code,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('template_type', 'code,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('sync_job_def', 'ID,NAME,API_NAME,PARENT_SYNCJOB_ID,SYNC_FREQ,LOCK_DURATION,LANG_CODE,IS_ACTIVE,CR_BY,CR_DTIMES,UPD_BY,UPD_DTIMES,IS_DELETED,DEL_DTIMES');
  seed('app_authentication_method', 'app_id,process_id,role_code,auth_method_code,method_seq,lang_code,is_active,cr_by,cr_dtimes');
  seed('app_role_priority', 'app_id,process_id,role_code,priority,lang_code,is_active,cr_by,cr_dtimes');
  seed('biometric_attribute', 'code,name,descr,bmtyp_code,lang_code,is_active,cr_by,cr_dtimes');
  seed('screen_detail', 'id,app_id,name,descr,lang_code,is_active,cr_by,cr_dtimes');
  seed('screen_authorization', 'screen_id,role_code,lang_code,is_permitted,is_active,cr_by,cr_dtimes');
  -- Supplied PostgreSQL configuration export; identity schemas precede UI specs.
  seed('identity_schema', 'id,id_version,title,description,schema_json,status_code,add_props,effective_from,lang_code,is_active,cr_by,cr_dtimes,upd_by,upd_dtimes,is_deleted,del_dtimes');
  seed('ui_spec', 'id,version,domain,title,description,type,json_spec,identity_schema_id,identity_schema_version,effective_from,status_code,is_active,cr_by,cr_dtimes,upd_by,upd_dtimes,is_deleted,del_dtimes');

  DBMS_OUTPUT.PUT_LINE('SPOOL seed_manifest.lst REPLACE');
  FOR i IN 1 .. manifest.COUNT LOOP
    DBMS_OUTPUT.PUT_LINE(manifest(i));
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('SPOOL OFF');
END;
/
SPOOL OFF
SET TERMOUT OFF
@seed_controls.sql

-- Run only after SQL*Loader has loaded every CSV and row counts are verified.
SPOOL seed_finish.sql REPLACE
PROMPT WHENEVER SQLERROR EXIT FAILURE ROLLBACK
PROMPT BEGIN
PROMPT   DBMS_MVIEW.REFRESH('"master"."mv_syncjob_max_times"', 'C');
PROMPT END;
PROMPT /
PROMPT EXIT SUCCESS
SPOOL OFF
SET TERMOUT ON
SET FEEDBACK ON
SET HEADING ON
