

-- object: master.ui_spec | type: TABLE --
-- DROP TABLE IF EXISTS master.ui_spec CASCADE;
CREATE TABLE "master"."ui_spec" (
	"id" VARCHAR2(36 CHAR) NOT NULL,
	"version" NUMBER(5,3) NOT NULL,
	"domain" VARCHAR2(36 CHAR) NOT NULL,
	"title" VARCHAR2(64 CHAR) NOT NULL,
	"description" VARCHAR2(256 CHAR) NOT NULL,
	"type" VARCHAR2(36 CHAR) NOT NULL,
	"json_spec" CLOB NOT NULL,
	"identity_schema_id" VARCHAR2(36 CHAR) NOT NULL,
	"identity_schema_version" NUMBER(5,3) NOT NULL,
	"effective_from" TIMESTAMP(6),
	"status_code" VARCHAR2(36 CHAR) NOT NULL,
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "unq_dmn_type_vrsn_ischmid" UNIQUE ("domain","type","version","identity_schema_id"),
	CONSTRAINT "ui_spec_pk" PRIMARY KEY ("id")

);
-- ddl-end --
COMMENT ON TABLE "master"."ui_spec" IS 'UI Specifications :  Stores UI Specifications with values used in application modules.';
-- ddl-end --
-- COMMENT ON CONSTRAINT unq_dmn_type_vrsn_ischmid ON master.ui_spec  IS 'Unique Constraint on domain,title,version,identity_schema_id'; (Oracle does not support comments on constraints)
-- ddl-end --
