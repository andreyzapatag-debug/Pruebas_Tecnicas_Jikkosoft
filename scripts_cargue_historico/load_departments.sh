#!/bin/bash
##/mnt/c/Users/user/Desktop/Pruebas_Tecnicas_Jikkosoft
# --- Cargar credenciales ---
source ../lib/credentials/credentials.sh

# --- Parámetros ---
CSV_FILE="../data/departments.csv"
TABLE_NAME="jikksoft.departments"

# --- Validaciones básicas ---
if [ ! -f "$CSV_FILE" ]; then
  echo "El archivo CSV no existe: $CSV_FILE"
  exit 1
fi

echo "🔹 Cargando datos en la tabla '$TABLE_NAME' desde '$CSV_FILE'..."

# --- Comando COPY para cargar el CSV ---
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" <<EOF
\COPY $TABLE_NAME FROM '$CSV_FILE' WITH (FORMAT csv,DELIMITER ',');
EOF

if [ $? -eq 0 ]; then
  echo "Carga completada correctamente."
else
  echo "Error durante la carga del CSV."
fi
