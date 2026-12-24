-- Table: master.batch_job_execution

-- DROP TABLE master.batch_job_execution;

CREATE TABLE "master"."batch_job_execution"
(
    "job_execution_id" NUMBER(19,0)  NOT NULL CONSTRAINT "batch_job_execution_pkey" PRIMARY KEY CHECK ("job_execution_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"version" NUMBER(19,0) CHECK ("version" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"job_instance_id" NUMBER(19,0) NOT NULL CHECK ("job_instance_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"create_time" TIMESTAMP(6) NOT NULL,
	"start_time" TIMESTAMP(6) DEFAULT NULL ,
	"end_time" TIMESTAMP(6) DEFAULT NULL ,
	"status" VARCHAR2(10 CHAR) ,
	"exit_code" VARCHAR2(2500 CHAR) ,
	"exit_message" VARCHAR2(2500 CHAR) ,
	"last_updated" TIMESTAMP(6),
	constraint "job_inst_exec_fk" foreign key ("job_instance_id")
	references "master"."batch_job_instance"("job_instance_id")
);

