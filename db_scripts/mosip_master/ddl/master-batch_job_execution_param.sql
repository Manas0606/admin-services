-- Table: master.batch_job_execution_params

-- DROP TABLE master.batch_job_execution_params;

CREATE TABLE "master"."batch_job_execution_params"
(
	"job_execution_id" NUMBER(19,0) NOT NULL CHECK ("job_execution_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"parameter_name" VARCHAR2(100 CHAR) NOT NULL ,
	"parameter_type" VARCHAR2(100 CHAR) NOT NULL ,
	"parameter_value" VARCHAR2(2500 CHAR) ,
	"identifying" CHAR(1 CHAR) NOT NULL ,
	constraint "job_exec_params_fk" foreign key ("job_execution_id")
	references "master"."batch_job_execution"("job_execution_id")
);

