

-- object: master.registration_center_h | type: TABLE --
-- DROP TABLE IF EXISTS master.registration_center_h CASCADE;
CREATE TABLE "master"."registration_center_h"(
	"id" VARCHAR2(10 CHAR) NOT NULL,
	"name" VARCHAR2(128 CHAR) NOT NULL,
	"cntrtyp_code" VARCHAR2(36 CHAR),
	"addr_line1" VARCHAR2(256 CHAR),
	"addr_line2" VARCHAR2(256 CHAR),
	"addr_line3" VARCHAR2(256 CHAR),
	"latitude" VARCHAR2(32 CHAR),
	"longitude" VARCHAR2(32 CHAR),
	"location_code" VARCHAR2(36 CHAR) NOT NULL,
	"contact_phone" VARCHAR2(16 CHAR),
	"contact_person" VARCHAR2(128 CHAR),
	"number_of_kiosks" NUMBER(5,0) CHECK ("number_of_kiosks" BETWEEN -32768 AND 32767),
	"working_hours" VARCHAR2(32 CHAR),
	"per_kiosk_process_time" INTERVAL DAY(1) TO SECOND(6) CHECK ("per_kiosk_process_time" >= INTERVAL '0' SECOND AND "per_kiosk_process_time" <= INTERVAL '1' DAY),
	"center_start_time" INTERVAL DAY(1) TO SECOND(6) CHECK ("center_start_time" >= INTERVAL '0' SECOND AND "center_start_time" <= INTERVAL '1' DAY),
	"center_end_time" INTERVAL DAY(1) TO SECOND(6) CHECK ("center_end_time" >= INTERVAL '0' SECOND AND "center_end_time" <= INTERVAL '1' DAY),
	"lunch_start_time" INTERVAL DAY(1) TO SECOND(6) CHECK ("lunch_start_time" >= INTERVAL '0' SECOND AND "lunch_start_time" <= INTERVAL '1' DAY),
	"lunch_end_time" INTERVAL DAY(1) TO SECOND(6) CHECK ("lunch_end_time" >= INTERVAL '0' SECOND AND "lunch_end_time" <= INTERVAL '1' DAY),
	"time_zone" VARCHAR2(64 CHAR),
	"holiday_loc_code" VARCHAR2(36 CHAR),
	"zone_code" VARCHAR2(36 CHAR) NOT NULL,
	"lang_code" VARCHAR2(3 CHAR) NOT NULL,
	"is_active" boolean NOT NULL,
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean DEFAULT FALSE ,
	"del_dtimes" TIMESTAMP(6),
	"eff_dtimes" TIMESTAMP(6) NOT NULL,
	CONSTRAINT "pk_regcntr_h_code" PRIMARY KEY ("id","lang_code","eff_dtimes")

);
-- ddl-end --
COMMENT ON TABLE "master"."registration_center_h" IS 'Registration Center History : This to track changes to master record whenever there is an INSERT/UPDATE/DELETE ( soft delete ), Effective DateTimestamp is used for identifying latest or point in time information. Refer master.registration_center table description for details.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."id" IS 'Registration Center ID : Unique ID generated / assigned for a registration center';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."name" IS 'Name : Registration center name';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."cntrtyp_code" IS 'Center Type Code : different types of registration centers. Refers master.reg_center_type.code';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."addr_line1" IS 'Registration Center Address Line1 :  for ex. Number, street name, locality, etc.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."addr_line2" IS 'Registration Center Address Line2 :  for ex. Number, street name, locality, etc.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."addr_line3" IS 'Registration Center Address Line3 :  for ex.  locality, landmark, area etc.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."latitude" IS 'Latitude: Latitude of the registration center location as per GPS standards / format';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."longitude" IS 'Longitude: Longitude of the registration center location as per GPS standards / format';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."location_code" IS 'Location Code: Location code of the registration center located. Refers to master.location.code';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."contact_phone" IS 'Contact Phone :  Phone number of of the person to be contacted for any additional details.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."contact_person" IS 'Contact Person :  Name of the person to be contacted for any additional details.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."number_of_kiosks" IS 'Number of Kiosks: Total number of kiosks available at a registration center';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."working_hours" IS 'Working hours: Working hours of a registration center (8.00 AM - 6.00 PM) ';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."per_kiosk_process_time" IS 'Process Time Per Registration: Average process time for registration process per kiosk';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."center_start_time" IS 'Center Start Time : registration center working opening hour / start time.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."center_end_time" IS 'Center End Time : registration center working closing hour / end time.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."lunch_start_time" IS 'Lunch Start Time: Registration centers lunch break start time';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."lunch_end_time" IS 'Lunch End Time: Registration centers lunch break end time';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."time_zone" IS 'Time Zone: Registration centers local timezone GMT, PST, IST';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."holiday_loc_code" IS 'Holiday Location Code: Location code at which holidays are defined';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."zone_code" IS 'Zone Code : Unique zone code generated or entered by admin while creating zones, It is referred to master.zone.code. ';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."lang_code" IS 'Language Code : For multilanguage implementation this attribute Refers master.language.code. The value of some of the attributes in current record is stored in this respective language. ';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."is_active" IS 'IS_Active : Flag to mark whether the record is Active or In-active';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."is_deleted" IS 'IS_Deleted : Flag to mark whether the record is Soft deleted.';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."del_dtimes" IS 'Deleted DateTimestamp : Date and Timestamp when the record is soft deleted with is_deleted=TRUE';
-- ddl-end --
COMMENT ON COLUMN "master"."registration_center_h"."eff_dtimes" IS 'Effective Date Timestamp : This to track master record whenever there is an INSERT/UPDATE/DELETE ( soft delete ).  The current record is effective from this date-time. ';
-- ddl-end --

