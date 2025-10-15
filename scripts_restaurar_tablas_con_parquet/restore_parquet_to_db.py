import os
import sys
import pandas as pd
import pyarrow.parquet as pq
from sqlalchemy import create_engine

# --- Importar configuración desde carpeta superior ---
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "lib/credentials")))
import db_config as db  # Contiene PG_CONNECTION_STRING


# Carpeta por defecto donde se guardan los respaldos
DEFAULT_BACKUP_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "scripts_respaldo", "respaldos")
)

# --- EDITA AQUÍ el nombre del archivo a restaurar ---
PARQUET_FILENAME = "jikksoft_departments_20251013_114441.parquet"


def restore_table_from_parquet(parquet_file: str, if_exists: str = "replace"):
    """
    Restaura una tabla PostgreSQL desde un archivo Parquet.
    El nombre de la tabla se infiere automáticamente a partir del nombre del archivo.
    """
    if not os.path.exists(parquet_file):
        raise FileNotFoundError(f"El archivo {parquet_file} no existe")

    file_name = os.path.basename(parquet_file)
    parts = file_name.split("_")

    if len(parts) < 2:
        raise ValueError(f"Nombre de archivo no válido: {file_name}")

    schema = parts[0]
    table_name = parts[1]
    target_table = f"{schema}.{table_name}"

    print(f"\n--- Restaurando {target_table} desde {file_name} ---")

    # Leer el archivo Parquet
    table = pq.read_table(parquet_file)
    df = table.to_pandas()

    engine = create_engine(db.PG_CONNECTION_STRING)
    df.to_sql(table_name, engine, schema=schema, if_exists=if_exists, index=False, method="multi")

    print(f"Restauración completada para {target_table}")


if __name__ == "__main__":
    parquet_path = os.path.join(DEFAULT_BACKUP_DIR, PARQUET_FILENAME)

    print(f"Usando archivo: {parquet_path}")
    restore_table_from_parquet(parquet_path, if_exists="replace")
