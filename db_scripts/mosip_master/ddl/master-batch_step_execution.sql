-- Table: master.batch_step_execution

-- DROP TABLE master.batch_step_execution;

CREATE TABLE "master"."batch_step_execution"
(
	"step_execution_id" NUMBER(19,0)  NOT NULL CONSTRAINT "batch_step_execution_pkey" PRIMARY KEY CHECK ("step_execution_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"version" NUMBER(19,0) NOT NULL CHECK ("version" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"step_name" VARCHAR2(100 CHAR) NOT NULL,
	"job_execution_id" NUMBER(19,0) NOT NULL CHECK ("job_execution_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"create_time" TIMESTAMP(6) NOT NULL,
	"start_time" TIMESTAMP(6) DEFAULT NULL ,
	"end_time" TIMESTAMP(6) DEFAULT NULL ,
	"status" VARCHAR2(10 CHAR) ,
	"commit_count" NUMBER(19,0) CHECK ("commit_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"read_count" NUMBER(19,0) CHECK ("read_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"filter_count" NUMBER(19,0) CHECK ("filter_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"write_count" NUMBER(19,0) CHECK ("write_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"read_skip_count" NUMBER(19,0) CHECK ("read_skip_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"write_skip_count" NUMBER(19,0) CHECK ("write_skip_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"process_skip_count" NUMBER(19,0) CHECK ("process_skip_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"rollback_count" NUMBER(19,0) CHECK ("rollback_count" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"exit_code" VARCHAR2(2500 CHAR) ,
	"exit_message" VARCHAR2(2500 CHAR) ,
	"last_updated" TIMESTAMP(6),
	constraint "job_exec_step_fk" foreign key ("job_execution_id")
	references "master"."batch_job_execution"("job_execution_id")
);