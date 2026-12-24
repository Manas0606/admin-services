
-- object: master.mid_seq | type: TABLE --
-- DROP TABLE IF EXISTS master.mid_seq CASCADE;
CREATE TABLE "master"."mid_seq"(
	"curr_seq_no" NUMBER(10,0) NOT NULL CHECK ("curr_seq_no" BETWEEN -2147483648 AND 2147483647),
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	CONSTRAINT "pk_midseq_id" PRIMARY KEY ("curr_seq_no")

);
-- ddl-end --
COMMENT ON TABLE "master"."mid_seq" IS 'Machine ID Sequence : Maintains latest sequence number available for Machine ID generation';
-- ddl-end --
COMMENT ON COLUMN "master"."mid_seq"."curr_seq_no" IS 'Current Sequence Number : Latest sequence number available for Machine ID generation';
-- ddl-end --
COMMENT ON COLUMN "master"."mid_seq"."cr_by" IS 'Created By : ID or name of the user who create / insert record';
-- ddl-end --
COMMENT ON COLUMN "master"."mid_seq"."cr_dtimes" IS 'Created DateTimestamp : Date and Timestamp when the record is created/inserted';
-- ddl-end --
COMMENT ON COLUMN "master"."mid_seq"."upd_by" IS 'Updated By : ID or name of the user who update the record with new values';
-- ddl-end --
COMMENT ON COLUMN "master"."mid_seq"."upd_dtimes" IS 'Updated DateTimestamp : Date and Timestamp when any of the fields in the record is updated with new values.';
-- ddl-end --
