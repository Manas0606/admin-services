-- -------------------------------------------------------------------------------------------------
-- Database Name: mosip_hotlist
-- Table Name 	: hotlist.hotlist_h
-- Purpose    	: Hotlisting Transaction : To track history of Hotlisted ids in MOSIP
--           
-- Created By   : Ram Bhatt
-- Created Date	: Feb-2021
-- 
-- Modified Date        Modified By         Comments / Remarks
-- ------------------------------------------------------------------------------------------
-- 12/08/2021			Manoj SP			Updated id_value to varchar	
-- ------------------------------------------------------------------------------------------

-- object: hotlist.hotlist_h | type: TABLE --
-- DROP TABLE IF EXISTS hotlist.hotlist_h CASCADE;
CREATE TABLE "hotlist"."hotlist_h" (
	"id_hash" VARCHAR2(128 CHAR) NOT NULL,
	"id_value" CLOB NOT NULL,
	"id_type" VARCHAR2(128 CHAR) NOT NULL,
	"status" VARCHAR2(64 CHAR),
	"start_timestamp" TIMESTAMP(6) NOT NULL,
	"expiry_timestamp" TIMESTAMP(6),
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean,
	"del_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_idHashidTypestarttimestamp" PRIMARY KEY ("id_hash","id_type","start_timestamp")

);
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist_h"."id_hash" IS 'idHash : Hashed value of ID, This can be UIN or VID or any other id which needs to be hotlisted. Hash value is stored.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist_h"."id_value" IS 'idValue: This can be UIN or VID or any other id which needs to be hotlisted.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist_h"."id_type" IS 'idType: Type of ID such as UIN, VID, DeviceID etc';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist_h"."status" IS 'status: status to denote whether the respective ID is blocked or unblocked.';
-- ddl-end --
COMMENT ON COLUMN "hotlist"."hotlist_h"."start_timestamp" IS 'startTimestamp: Timestamp when respective ID is hotlisted.';
-- ddl-end --



