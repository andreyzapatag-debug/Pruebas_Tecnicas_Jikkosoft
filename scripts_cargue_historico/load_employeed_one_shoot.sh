#!/bin/bash
##/mnt/c/Users/user/Desktop/Pruebas_Tecnicas_Jikkosoft
# --- Cargar credenciales ---
source ../lib/credentials/credentials.sh

# --- Parámetros ---
CSV_FILE="../data/hired_employees.csv"
TABLE_NAME="jikksoft.hired_employees"

# --- Validaciones básicas ---
if [ ! -f "$CSV_FILE" ]; then
  echo "El archivo CSV no existe: $CSV_FILE"
  exit 1
fi


echo "🔹 Truncando tabla '$TABLE_NAME'..."
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -c "TRUNCATE TABLE $TABLE_NAME;"
if [ $? -ne 0 ]; then
  echo "Error al truncar la tabla. Abortando."
  exit 1
fi

echo "🔹 Cargando datos en la tabla '$TABLE_NAME' desde '$CSV_FILE'..."

# --- Comando COPY para cargar el CSV ---
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" <<EOF
\COPY $TABLE_NAME FROM '$CSV_FILE' WITH (FORMAT csv,HEADER true ,DELIMITER ',');
EOF

if [ $? -eq 0 ]; then
  echo "Carga completada correctamente."
else
  echo "Error durante la carga del CSV."
fi


echo "🔹 Limpieza de tabla tabla '$TABLE_NAME'..."
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -c "
drop table IF  exists  jikksoft._logs_incomplete_hired_employees;
CREATE TABLE jikksoft._logs_incomplete_hired_employees  
(
	id bigint primary key
	,employee_name  varchar(200)
	,hired_date timestamp
	,department_id bigint
	,job_id bigint
);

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
"
