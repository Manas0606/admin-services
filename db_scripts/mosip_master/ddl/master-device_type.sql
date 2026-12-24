

-- object: master.device_type | type: TABLE --
-- DROP TABLE IF EXISTS master.device_type CASCADE;
CREATE TABLE "master"."device_type"(
	"code" VARCHAR2(36 CHAR) NOT NULL,
	"name" VARCHAR2(64 CHAR) NOT NULL,
	"descr" VARCHAR2(128 CHAR),
	"lang_code" VARCHAR2(3 CHAR) ,
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean DEFAULT FALSE,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_dtyp_code" PRIMARY KEY ("code")

);
-- ddl-end --
COMMENT ON TABLE "master"."device_type" IS 'Device Type : Types of devices that are supported by the system,  like  scanning, printing, photo, biometric etc';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."code" IS 'Code : types of devices used for registration processes, for ex., printer, scanner, etc';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."name" IS 'Name : Device type name';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."descr" IS 'Description : Device type description';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."lang_code" IS 'Language Code : For multilanguage implementation this attribute Refers master.language.code. The value of some of the attributes in current record is stored in this respective language. ';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."is_active" IS 'IS_Active : Flag to mark whether the record is Active or In-active';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."is_deleted" IS 'IS_Deleted : Flag to mark whether the record is Soft deleted.';
-- ddl-end --
COMMENT ON COLUMN "master"."device_type"."del_dtimes" IS 'Deleted DateTimestamp : Date and Timestamp when the record is soft deleted with is_deleted=TRUE';
-- ddl-end --

