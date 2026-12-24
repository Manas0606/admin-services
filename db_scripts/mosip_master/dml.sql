WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SQLBLANKLINES ON
SET DEFINE OFF

-------------- Level 1 data load scripts ------------------------

@@dml/master-app_detail.sql

@@dml/master-authentication_method.sql

@@dml/master-biometric_type.sql

@@dml/master-module_detail.sql

@@dml/master-process_list.sql

@@dml/master-reason_category.sql

@@dml/master-role_list.sql

@@dml/master-template_file_format.sql

@@dml/master-template_type.sql

@@dml/master-sync_job_def.sql

-------------- Level 2 data load scripts ------------------------

@@dml/master-app_authentication_method.sql

@@dml/master-app_role_priority.sql

@@dml/master-biometric_attribute.sql

@@dml/master-screen_detail.sql

-------------- Level 3 data load scripts ------------------------

@@dml/master-screen_authorization.sql

BEGIN
  DBMS_MVIEW.REFRESH('MASTER.MV_SYNCJOB_MAX_TIMES');
END;
/
COMMIT;
