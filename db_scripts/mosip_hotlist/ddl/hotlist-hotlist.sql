-- -------------------------------------------------------------------------------------------------
-- Database Name: mosip_hotlist
-- Table Name 	: hotlist.hotlist
-- Purpose    	: Hotlisting Transaction : To track all Hotlisted ids in MOSIP
--           
-- Created By   : Ram Bhatt
-- Created Date	: Feb-2021
-- 
-- Modified Date        Modified By         Comments / Remarks
-- ------------------------------------------------------------------------------------------
-- 12/08/2021			Manoj SP			Updated id_value to varchar	
-- ------------------------------------------------------------------------------------------

-- object: hotlist.hotlist | type: TABLE --
-- DROP TABLE IF EXISTS hotlist.hotlist CASCADE;
CREATE TABLE "hotlist"."hotlist" (
	"id_hash" VARCHAR2(128 CHAR) NOT NULL,
	"id_value" CLOB NOT NULL,
	"id_type" VARCHAR2(128 CHAR) NOT NULL,
	"status" VARCHAR2(64 CHAR),
	"start_timestamp" TIMESTAMP(6),
	"expiry_timestamp" TIMESTAMP(6),
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_idHashidType" PRIMARY KEY ("id_hash","id_type")

);
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist"."id_hash" IS 'idHash : Hashed value of ID, This can be UIN or VID or any other id which needs to be hotlisted. Hash value is stored.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist"."id_value" IS 'idValue: This can be UIN or VID or any other id which needs to be hotlisted.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist"."id_type" IS 'idType: Type of ID such as UIN, VID, DeviceID etc';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist"."status" IS 'status: status to denote whether the respective ID is blocked or unblocked.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist"."start_timestamp" IS 'startTimestamp: Timestamp when respective ID is hotlisted.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist"."expiry_timestamp" IS 'expiryTimestamp: Timestamp when respective hotlisted ID will expire.';
-- ddl-end --


