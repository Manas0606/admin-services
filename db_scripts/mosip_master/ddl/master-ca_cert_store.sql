


-- object: master.ca_cert_store | type: TABLE --
-- DROP TABLE IF EXISTS master.ca_cert_store CASCADE;
CREATE TABLE "master"."ca_cert_store" (
	"cert_id" VARCHAR2(36 CHAR) NOT NULL,
	"cert_subject" VARCHAR2(500 CHAR) NOT NULL,
	"cert_issuer" VARCHAR2(500 CHAR) NOT NULL,
	"issuer_id" VARCHAR2(36 CHAR) NOT NULL,
	"cert_not_before" TIMESTAMP(6),
	"cert_not_after" TIMESTAMP(6),
	"crl_uri" VARCHAR2(120 CHAR),
	"cert_data" CLOB,
	"cert_thumbprint" VARCHAR2(100 CHAR),
	"cert_serial_no" VARCHAR2(50 CHAR),
	"partner_domain" VARCHAR2(36 CHAR),
	"cr_by" VARCHAR2(256 CHAR) NOT NULL,
	"cr_dtimes" TIMESTAMP(6) NOT NULL,
	"upd_by" VARCHAR2(256 CHAR),
	"upd_dtimes" TIMESTAMP(6),
	"is_deleted" boolean,
	"del_dtimes" TIMESTAMP(6),
	"ca_cert_type" VARCHAR2(25 CHAR),
	CONSTRAINT "ca_cert_store_pk" PRIMARY KEY ("cert_id")

);

-- indexes section -------------------------------------------------
-- pk_cacs_id: redundant index omitted (same key already indexed in Oracle).

-- ddl-end --


-- PERFORMANCE OPTIMIZATION INDEXES
CREATE INDEX "master"."idx_ca_cert_store_cr_dtimes" ON "master"."ca_cert_store" ("cr_dtimes");
CREATE INDEX "master"."idx_ca_cert_store_upd_dtimes" ON "master"."ca_cert_store" ("upd_dtimes");
CREATE INDEX "master"."idx_ca_cert_store_del_dtimes" ON "master"."ca_cert_store" ("del_dtimes");
CREATE INDEX "master"."idx_ca_cert_times" ON "master"."ca_cert_store" ("cr_dtimes", "upd_dtimes", "del_dtimes");
CREATE INDEX IF NOT EXISTS "master"."idx_ca_cert_domain" ON "master"."ca_cert_store" ("partner_domain");
CREATE INDEX IF NOT EXISTS "master"."idx_ca_cert_isdeleted" ON "master"."ca_cert_store" ("is_deleted");