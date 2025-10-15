drop table IF  exists jikksoft._logs_incomplete_departments;  
CREATE TABLE jikksoft._logs_incomplete_departments  
(
	id bigint primary key
	,department_name  varchar(80)
);


drop table IF  exists  jikksoft._logs_incomplete_jobs;
CREATE TABLE jikksoft._logs_incomplete_jobs  
(
	id bigint primary key
	,job_name  varchar(80)
);


drop table IF  exists  jikksoft._logs_incomplete_hired_employees;
CREATE TABLE jikksoft._logs_incomplete_hired_employees  
(
	id bigint primary key
	,employee_name  varchar(200)
	,hired_date timestamp
	,department_id bigint
	,job_id bigint
);



-- 1. Mover registros incompletos de hired_employees
INSERT INTO jikksoft._logs_incomplete_hired_employees (id, employee_name, hired_date, department_id, job_id)
SELECT id, employee_name, hired_date, department_id, job_id
FROM jikksoft.hired_employees
WHERE id IS NULL
   OR employee_name IS NULL
   OR hired_date IS NULL
   OR department_id IS NULL
   OR job_id IS NULL;

-- 2. Eliminar esos registros de la tabla original
DELETE FROM jikksoft.hired_employees
WHERE id IS NULL
   OR employee_name IS NULL
   OR hired_date IS NULL
   OR department_id IS NULL
   OR job_id IS NULL;

-- 3. Mover registros incompletos de jobs
INSERT INTO jikksoft._logs_incomplete_jobs (id, job_name)
SELECT id, job_name
FROM jikksoft.jobs
WHERE id IS NULL
   OR job_name IS NULL;

-- 4. Eliminar esos registros de la tabla original
DELETE FROM jikksoft.jobs
WHERE id IS NULL
   OR job_name IS NULL;

-- 5. Mover registros incompletos de departments
INSERT INTO jikksoft._logs_incomplete_departments (id, department_name)
SELECT id, department_name
FROM jikksoft.departments
WHERE id IS NULL
   OR department_name IS NULL;

-- 6. Eliminar esos registros de la tabla original
DELETE FROM jikksoft.departments
WHERE id IS NULL
   OR department_name IS NULL;
