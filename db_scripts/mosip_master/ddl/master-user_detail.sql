

-- object: master.user_detail | type: TABLE --
-- DROP TABLE IF EXISTS master.user_detail CASCADE;
CREATE TABLE "master"."user_detail"(
	"id" VARCHAR2(256 CHAR) NOT NULL,
	"name" VARCHAR2(64 CHAR) ,
	"status_code" VARCHAR2(36 CHAR),
	"regcntr_id" VARCHAR2(10 CHAR),
	"lang_code" VARCHAR2(3 CHAR) ,
	"last_login_dtimes" TIMESTAMP(6),
	"last_login_method" VARCHAR2(64 CHAR),
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean DEFAULT FALSE,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_usrdtl_id" PRIMARY KEY ("id")

);
-- ddl-end --
-- index creation starts--
CREATE INDEX IF NOT EXISTS "master"."idx_user_detail_cntr_id" ON "master"."user_detail" ("regcntr_id");
-- index creation ends --
COMMENT ON TABLE "master"."user_detail" IS 'User Detail : List of applicatgion users in the system, who can perform UIN registration functions as per roles assigned.';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."id" IS 'User ID : Unique ID generated / assigned for a user';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."name" IS 'Name : User name';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."regcntr_id" IS 'Registration Center ID : registration center id refers to master.registration_center.id';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."lang_code" IS 'Language Code : For multilanguage implementation this attribute Refers master.language.code. The value of some of the attributes in current record is stored in this respective language. ';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."last_login_dtimes" IS 'Last Login Datetime: Date and time of the last login by the user';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."last_login_method" IS 'Last Login Method: Previous login method in which the user logged into the system';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."is_active" IS 'IS_Active : Flag to mark whether the record is Active or In-active';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."is_deleted" IS 'IS_Deleted : Flag to mark whether the record is Soft deleted.';
-- ddl-end --
COMMENT ON COLUMN "master"."user_detail"."del_dtimes" IS 'Deleted DateTimestamp : Date and Timestamp when the record is soft deleted with is_deleted=TRUE';
-- ddl-end --

-- PERFORMANCE OPTIMIZATION INDEXES
CREATE INDEX "master"."idx_userdetails_regcenter_active" ON "master"."user_detail" (CASE WHEN "is_deleted" = FALSE THEN "regcntr_id" END);
-- Duplicate of idx_userdetails_regcenter_active; omitted because Oracle disallows identical indexes.
CREATE INDEX IF NOT EXISTS "master"."idx_user_detail_sync_window" ON "master"."user_detail" ("regcntr_id", "cr_dtimes", "upd_dtimes", "del_dtimes");
CREATE INDEX IF NOT EXISTS "master"."idx_user_detail_timestamps" ON "master"."user_detail" ("cr_dtimes", "upd_dtimes", "del_dtimes");
CREATE INDEX IF NOT EXISTS "master"."idx_user_detail_active_id" ON "master"."user_detail" (CASE WHEN "is_active" = TRUE AND "is_deleted" = FALSE THEN LOWER("id") END);
-- idx_user_detail_regcntr: redundant index omitted (same key already indexed in Oracle).
CREATE INDEX IF NOT EXISTS "master"."idx_user_detail_regcntr_flags" ON "master"."user_detail"("regcntr_id", "is_deleted", "is_active");
-- idx_user_detail_regcntr_change: redundant index omitted (same key already indexed in Oracle).
