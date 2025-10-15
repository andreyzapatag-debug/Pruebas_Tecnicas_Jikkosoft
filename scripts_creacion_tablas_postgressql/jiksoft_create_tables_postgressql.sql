CREATE SCHEMA IF NOT EXISTS jikksoft;

drop table IF  exists jikksoft.departments;  
CREATE TABLE jikksoft.departments  
(
	id bigint primary key
	,department_name  varchar(80)
);


drop table IF  exists  jikksoft.jobs;
CREATE TABLE jikksoft.jobs  
(
	id bigint primary key
	,job_name  varchar(80)
);


drop table IF  exists  jikksoft.hired_employees;
CREATE TABLE jikksoft.hired_employees  
(
	id bigint primary key
	,employee_name  varchar(200)
	,hired_date timestamp
	,department_id bigint
	,job_id bigint
);











