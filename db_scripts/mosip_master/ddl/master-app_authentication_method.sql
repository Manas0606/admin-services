

-- object: master.app_authentication_method | type: TABLE --
-- DROP TABLE IF EXISTS master.app_authentication_method CASCADE;
CREATE TABLE "master"."app_authentication_method"(
	"app_id" VARCHAR2(36 CHAR) NOT NULL,
	"process_id" VARCHAR2(36 CHAR) NOT NULL,
	"role_code" VARCHAR2(36 CHAR) NOT NULL,
	"auth_method_code" VARCHAR2(36 CHAR) NOT NULL,
	"method_seq" NUMBER(5,0) CHECK ("method_seq" BETWEEN -32768 AND 32767),
	"lang_code" VARCHAR2(3 CHAR) ,
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean DEFAULT FALSE,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_appauthm_id" PRIMARY KEY ("app_id","process_id","role_code","auth_method_code")

);

 -- indexes section -------------------------------------------------
-- PostgreSQL permits repeated NULL method_seq values in this unique key.
create unique index "master"."uk_appauthm_id" on "master"."app_authentication_method"
    (CASE WHEN "method_seq" IS NOT NULL THEN "app_id" END,
     CASE WHEN "method_seq" IS NOT NULL THEN "process_id" END,
     CASE WHEN "method_seq" IS NOT NULL THEN "role_code" END,
     CASE WHEN "method_seq" IS NOT NULL THEN "method_seq" END);

-- ddl-end --
COMMENT ON TABLE "master"."app_authentication_method" IS 'App Authentication Method : Store List of application, process, role and their user authentication methods mapped with sequence.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."app_id" IS 'Application ID : of specific application module, for.ex.,  Registration client, Authentication application, Portal App, etc.  refers master.app_detail.id';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."process_id" IS 'Process ID : Process id refers to master.process_list.id';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."role_code" IS 'Role Code: Role code refers to master.role_list.code';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."auth_method_code" IS 'Authentication Method Code :  unique authentication methods supported by the system, for ex., OTP, PASSWORD, BIO etc.  Refers to master.authentication_method.code  ';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."method_seq" IS 'Method Sequence: In case of multiple authentication methods supported by an application, then the sequence number is used to serialized the authentication process';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."lang_code" IS 'Language Code : For multilanguage implementation this attribute Refers master.language.code. The value of some of the attributes in current record is stored in this respective language. ';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."is_active" IS 'IS_Active : Flag to mark whether the record is Active or In-active';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."is_deleted" IS 'IS_Deleted : Flag to mark whether the record is Soft deleted.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_authentication_method"."del_dtimes" IS 'Deleted DateTimestamp : Date and Timestamp when the record is soft deleted with is_deleted=TRUE';
-- ddl-end --
