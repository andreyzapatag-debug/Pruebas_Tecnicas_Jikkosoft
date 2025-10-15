#!/bin/bash
## /mnt/c/Users/user/Desktop/Pruebas_Tecnicas_Jikkosoft
source ../lib/credentials/credentials.sh

CSV_FILE="../data/hired_employees.csv"
TABLE_NAME="jikksoft.hired_employees"
BATCH_SIZE=1000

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

TOTAL_LINES=$(wc -l < "$CSV_FILE")
DATA_LINES=$(( TOTAL_LINES - 1 ))
if [ "$DATA_LINES" -le 0 ]; then
  echo "No hay datos para cargar."
  exit 0
fi

NUM_BATCHES=$(( (DATA_LINES + BATCH_SIZE - 1) / BATCH_SIZE ))

for (( batch = 0; batch < NUM_BATCHES; batch++ )); do
  start=$(( batch * BATCH_SIZE + 2 ))
  end=$(( (batch + 1) * BATCH_SIZE + 1 ))
  if [ $end -gt $TOTAL_LINES ]; then
    end=$TOTAL_LINES
  fi

  echo "Lote $(( batch + 1 )): líneas $start a $end"

  tail -n +$start "$CSV_FILE" | head -n $(( end - start + 1 )) > /tmp/partial_batch.csv

  if [ $batch -eq 0 ]; then
    # Primer lote: incluye encabezado
    head -n 1 "$CSV_FILE" > /tmp/partial_with_header.csv
    cat /tmp/partial_batch.csv >> /tmp/partial_with_header.csv
    BATCH_FILE="/tmp/partial_with_header.csv"
    HEADER_OPTION="HEADER true"
  else
    # Lotes siguientes: solo datos, no encabezado
    BATCH_FILE="/tmp/partial_batch.csv"
    HEADER_OPTION="HEADER false"
  fi

  echo "  Cargando usando archivo $BATCH_FILE con opción $HEADER_OPTION (líneas: $(wc -l < $BATCH_FILE))"

  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" <<EOF
\COPY $TABLE_NAME FROM '$BATCH_FILE' WITH (FORMAT csv, $HEADER_OPTION, DELIMITER ',');
EOF

  if [ $? -ne 0 ]; then
    echo "Error durante la carga del lote $(( batch + 1 ))"
    exit 1
  else
    echo "Lote $(( batch + 1 )) cargado correctamente."
  fi
done

echo "Carga por lotes completada."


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