-- Table: master.batch_step_execution_context

-- DROP TABLE master.batch_step_execution_context;

CREATE TABLE "master"."batch_step_execution_context"
(
	"step_execution_id" NUMBER(19,0) NOT NULL CONSTRAINT "batch_step_execution_context_pkey" PRIMARY KEY CHECK ("step_execution_id" BETWEEN -9223372036854775808 AND 9223372036854775807),
	"short_context" VARCHAR2(2500 CHAR) NOT NULL,
	"serialized_context" CLOB ,
	constraint "step_exec_ctx_fk" foreign key ("step_execution_id")
	references "master"."batch_step_execution"("step_execution_id")
    
);