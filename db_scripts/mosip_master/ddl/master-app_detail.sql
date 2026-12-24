

-- object: master.app_detail | type: TABLE --
-- DROP TABLE IF EXISTS master.app_detail CASCADE;
CREATE TABLE "master"."app_detail"(
	"id" VARCHAR2(36 CHAR) NOT NULL,
	"name" VARCHAR2(64 CHAR) NOT NULL,
	"descr" VARCHAR2(256 CHAR),
	"lang_code" VARCHAR2(3 CHAR) NOT NULL,
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean DEFAULT FALSE,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_appdtl_id" PRIMARY KEY ("id","lang_code")

);

-- indexes section -------------------------------------------------
create unique index "master"."idx_appdtl_name" on "master"."app_detail" ("name")
;

-- ddl-end --
COMMENT ON TABLE "master"."app_detail" IS 'Application Details : List of MOSIP Applications';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."id" IS 'Application ID :  Unique ID generated / assigned for an application';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."name" IS 'Name : Application name';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."descr" IS 'Description :  Application description';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."lang_code" IS 'Language Code : For multilanguage implementation this attribute Refers master.language.code. The value of some of the attributes in current record is stored in this respective language. ';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."is_active" IS 'IS_Active : Flag to mark whether the record is Active or In-active';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."is_deleted" IS 'IS_Deleted : Flag to mark whether the record is Soft deleted.';
-- ddl-end --
COMMENT ON COLUMN "master"."app_detail"."del_dtimes" IS 'Deleted DateTimestamp : Date and Timestamp when the record is soft deleted with is_deleted=TRUE';
-- ddl-end --



