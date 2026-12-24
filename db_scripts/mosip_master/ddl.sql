WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET SQLBLANKLINES ON
SET DEFINE OFF

-- Run as the schema owner in the target PDB.
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'master'
     OR SYS_CONTEXT('USERENV','CON_NAME') = 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as master in the target PDB.');
  END IF;
  DECLARE n NUMBER;
  BEGIN
    SELECT COUNT(*) INTO n FROM user_objects
      WHERE object_type IN ('TABLE','VIEW','SEQUENCE','INDEX','MATERIALIZED VIEW');
    IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20004, 'Schema already contains objects.'); END IF;
  END;
END;
/

@@ddl/master-app_authentication_method.sql
@@ddl/master-app_detail.sql
@@ddl/master-app_role_priority.sql
@@ddl/master-authentication_method.sql
@@ddl/master-authentication_type.sql
@@ddl/master-applicant_valid_document.sql
@@ddl/master-biometric_attribute.sql
@@ddl/master-biometric_type.sql
@@ddl/master-blocklisted_words.sql
@@ddl/master-device_master.sql
@@ddl/master-device_master_h.sql
@@ddl/master-device_spec.sql
@@ddl/master-device_type.sql
@@ddl/master-doc_category.sql
@@ddl/master-doc_type.sql
@@ddl/master-language.sql
@@ddl/master-location.sql
@@ddl/master-loc_holiday.sql
@@ddl/master-machine_master.sql
@@ddl/master-machine_master_h.sql
@@ddl/master-machine_spec.sql
@@ddl/master-machine_type.sql
@@ddl/master-mid_seq.sql
@@ddl/master-module_detail.sql
@@ddl/master-process_list.sql
@@ddl/master-rcid_seq.sql
@@ddl/master-reason_category.sql
@@ddl/master-reason_list.sql
@@ddl/master-registration_center.sql
@@ddl/master-registration_center_h.sql
@@ddl/master-reg_center_type.sql
@@ddl/master-role_list.sql
@@ddl/master-screen_authorization.sql
@@ddl/master-screen_detail.sql
@@ddl/master-template_type.sql
@@ddl/master-template_file_format.sql
@@ddl/master-template.sql
@@ddl/master-title.sql
@@ddl/master-tspid_seq.sql
@@ddl/master-user_detail.sql
@@ddl/master-user_detail_h.sql
@@ddl/master-valid_document.sql

@@ddl/master-zone.sql
@@ddl/master-zone_user.sql
@@ddl/master-zone_user_h.sql

@@ddl/master-daysofweek_list.sql
@@ddl/master-reg_working_nonworking.sql
@@ddl/master-reg_exceptional_holiday.sql

@@ddl/master-loc_hierarchy_list.sql

@@ddl/master-dynamic_field.sql
@@ddl/master-identity_schema.sql

@@ddl/master-bulkupload_transaction.sql
@@ddl/master-sync_job_def.sql

@@ddl/master-batch_job_instance.sql
@@ddl/master-batch_job_execution.sql
@@ddl/master-batch_job_execution_param.sql
@@ddl/master-batch_step_execution.sql
@@ddl/master-batch_step_execution_context.sql
@@ddl/master-batch_job_execution_context.sql

@@ddl/master-fk.sql
@@ddl/master-batch-fk.sql

@@ddl/master-ui_spec.sql

@@ddl/master-ca_cert_store.sql

@@ddl/master-permitted_local_config.sql

@@ddl/master-applicant_login_detail.sql

-- Verify the original application objects before moving on to grants and data.
DECLARE n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM user_tables WHERE table_name <> 'mv_syncjob_max_times';
  IF n <> 63 THEN RAISE_APPLICATION_ERROR(-20005, 'Expected 63 masterdata tables.'); END IF;
  SELECT COUNT(*) INTO n FROM user_sequences;
  IF n <> 3 THEN RAISE_APPLICATION_ERROR(-20006, 'Expected 3 masterdata sequences.'); END IF;
  SELECT COUNT(*) INTO n FROM user_mviews WHERE mview_name = 'mv_syncjob_max_times';
  IF n <> 1 THEN RAISE_APPLICATION_ERROR(-20007, 'Expected mv_syncjob_max_times.'); END IF;
END;
/
