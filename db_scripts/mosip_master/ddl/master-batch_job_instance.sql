-- Table: master.batch_job_instance

-- DROP TABLE master.batch_job_instance;

CREATE TABLE "master"."batch_job_instance"
(
	"job_instance_id" NUMBER(19,0)  NOT NULL CONSTRAINT "batch_job_instance_pkey" PRIMARY KEY CHECK ("job_instance_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"version" NUMBER(19,0) CHECK ("version" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"job_name" VARCHAR2(100 CHAR) NOT NULL,
	"job_key" VARCHAR2(32 CHAR) NOT NULL,
	constraint "job_inst_un" unique ("job_name", "job_key")
);


