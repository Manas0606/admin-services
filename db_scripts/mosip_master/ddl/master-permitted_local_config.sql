

-- object: master.permitted_local_config | type: TABLE --
-- DROP TABLE IF EXISTS master.permitted_local_config CASCADE;
CREATE TABLE "master"."permitted_local_config" (
	"code" VARCHAR2(128 CHAR) NOT NULL,
	"name" VARCHAR2(128 CHAR) NOT NULL,
	"config_type" VARCHAR2(128 CHAR) NOT NULL,
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(32 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(32 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "permitted_local_config_pk" PRIMARY KEY ("code")

);
