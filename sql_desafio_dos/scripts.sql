/*DESAFIO 2 PARTE UNO*/
WITH employees as (
	SELECT id, employee_name, hired_date, department_id, job_id
	FROM jikksoft.hired_employees
	group by 1,2,3,4,5
),
jobs as (
	SELECT id,job_name FROM jikksoft.jobs
	WHERE job_name IS NOT null
	group by 1,2
),
departments as (
	SELECT id,department_name FROM jikksoft.departments
	WHERE department_name IS NOT null
	group by 1,2
)
SELECT 
    d.department_name AS department,
    j.job_name AS job,
    SUM(CASE WHEN EXTRACT(QUARTER FROM e.hired_date) = 1 THEN 1 ELSE 0 END) AS q1,
    SUM(CASE WHEN EXTRACT(QUARTER FROM e.hired_date) = 2 THEN 1 ELSE 0 END) AS q2,
    SUM(CASE WHEN EXTRACT(QUARTER FROM e.hired_date) = 3 THEN 1 ELSE 0 END) AS q3,
    SUM(CASE WHEN EXTRACT(QUARTER FROM e.hired_date) = 4 THEN 1 ELSE 0 END) AS q4
FROM employees e
JOIN jobs j ON e.job_id = j.id
JOIN departments d ON e.department_id = d.id
WHERE EXTRACT(YEAR FROM e.hired_date) = 2021 /*CAMBIAR DE ACUERDO AL AÑO*/   
GROUP BY d.department_name, j.job_name
ORDER BY d.department_name ASC, j.job_name ASC;


/***/

/*DESAFIO 2 PARTE DOS*/
WITH employees AS (
	SELECT id, employee_name, hired_date, department_id, job_id
	FROM jikksoft.hired_employees
	GROUP BY 1,2,3,4,5
),
departments AS (
	SELECT id, department_name 
	FROM jikksoft.departments
	WHERE department_name IS NOT NULL
	GROUP BY 1,2
),
hires_per_department AS (
	SELECT 
		d.id AS department_id,
		d.department_name,
		COUNT(e.id) AS hired
	FROM employees e
	JOIN departments d ON e.department_id = d.id
	WHERE EXTRACT(YEAR FROM e.hired_date) = 2021   
	GROUP BY d.id, d.department_name
)
SELECT 
	department_id AS id,
	department_name AS department,
	hired
FROM hires_per_department
WHERE hired > (SELECT AVG(hired) FROM hires_per_department)
ORDER BY hired DESC;

