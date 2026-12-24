

-- object: master.app_role_priority | type: TABLE --
-- DROP TABLE IF EXISTS master.app_role_priority CASCADE;
CREATE TABLE "master"."app_role_priority"(
	"app_id" VARCHAR2(36 CHAR) NOT NULL,
	"process_id" VARCHAR2(36 CHAR) NOT NULL,
	"role_code" VARCHAR2(36 CHAR) NOT NULL,
	"priority" NUMBER(5,0) CHECK ("priority" BETWEEN -32768 AND 32767),
	"lang_code" VARCHAR2(3 CHAR),
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean DEFAULT FALSE,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_roleprt_id" PRIMARY KEY ("app_id","process_id","role_code")

);

-- indexes section -------------------------------------------------
-- PostgreSQL permits repeated NULL priority values in this unique key.
create unique index "master"."uk_roleprt_id" on "master"."app_role_priority"
    (CASE WHEN "priority" IS NOT NULL THEN "app_id" END,
     CASE WHEN "priority" IS NOT NULL THEN "process_id" END,
     CASE WHEN "priority" IS NOT NULL THEN "priority" END);

-- ddl-end --
COMMENT ON TABLE "master"."app_role_priority" IS 'Application Role Priority : Defines role priority for each application and processes for application user.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."app_id" IS 'Application ID : of specific application module, for.ex.,  Registration client, Authentication application, Portal App, etc.  refers master.app_detail.id';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."process_id" IS 'Process ID : Process id refers to master.process_list.id';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."role_code" IS 'Role Code: Role code refers to master.role_list.code';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."priority" IS 'Priority: In case of multiple roles assigned to a user, then the role with highest priority will be considered for application process.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."lang_code" IS 'Language Code : For multilanguage implementation this attribute Refers master.language.code. The value of some of the attributes in current record is stored in this respective language. ';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."is_active" IS 'IS_Active : Flag to mark whether the record is Active or In-active';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."is_deleted" IS 'IS_Deleted : Flag to mark whether the record is Soft deleted.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_role_priority"."del_dtimes" IS 'Deleted DateTimestamp : Date and Timestamp when the record is soft deleted with is_deleted=TRUE';
-- ddl-end --
