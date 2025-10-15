import os
import sys
import pandas as pd
import pyarrow as pa
import pyarrow.parquet as pq
from datetime import datetime
from sqlalchemy import create_engine

# --- Importar configuración desde carpeta anterior ---
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "lib/credentials")))
import db_config as db  # db_config.py

def normalize_dtypes(df: pd.DataFrame) -> pd.DataFrame:
    """
    Asegura que los tipos de datos sean consistentes entre chunks.
    Convierte floats sin decimales a enteros nulos (Int64) y mantiene coherencia de schema.
    """
    for col in df.select_dtypes(include=["float"]).columns:
        # Si todos los valores no nulos son enteros, convertir a Int64 (soporta NaN)
        if (df[col].dropna() % 1 == 0).all():
            df[col] = df[col].astype("Int64")
    return df


def backup_table_to_parquet(table_name: str, output_dir: str, chunk_size: int = 1000):
    """
    Genera una copia de seguridad de una tabla PostgreSQL en formato Parquet.
    """
    engine = create_engine(db.PG_CONNECTION_STRING)
    os.makedirs(output_dir, exist_ok=True)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    output_path = os.path.join(output_dir, f"{table_name.replace('.', '_')}_{timestamp}.parquet")

    query = f"SELECT * FROM {table_name};"
    writer = None
    total_filas = 0

    with engine.connect() as conn:
        for i, chunk in enumerate(pd.read_sql_query(query, conn, chunksize=chunk_size)):
            # Normalizar tipos de datos
            chunk = normalize_dtypes(chunk)
            table = pa.Table.from_pandas(chunk, preserve_index=False)

            # Crear el archivo si es el primer chunk
            if writer is None:
                writer = pq.ParquetWriter(output_path, table.schema)

            writer.write_table(table)
            total_filas += len(chunk)
            print(f"Escrito chunk {i + 1} con {len(chunk)} filas de {table_name}")

    if writer:
        writer.close()

    print(f"🎉 Backup completado: {output_path} ({total_filas} filas en total)")


# --- Ejemplo de uso -----------------------------------
if __name__ == "__main__":
    OUTPUT_DIR = "./respaldos"

    tablas = [
        "jikksoft.departments",
        "jikksoft.jobs",
        "jikksoft.hired_employees"
    ]

    for tabla in tablas:
        try:
            backup_table_to_parquet(tabla, OUTPUT_DIR)
        except Exception as e:
            print(f"Error al respaldar {tabla}: {e}")
