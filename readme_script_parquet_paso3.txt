Este proyecto implementa un script en Python que realiza copias de seguridad de tablas específicas de una base de datos PostgreSQL.
Las copias se generan en formato Parquet, un estándar eficiente y columnar compatible con herramientas como Spark, Pandas y Hadoop.
Requisitos previos

Python 3.10 o superior

Dependencias instaladas:
pip install pandas sqlalchemy psycopg2-binary pyarrow

El script realiza las siguientes tareas:

Se conecta a la base de datos PostgreSQL utilizando SQLAlchemy.

Consulta los datos de cada tabla en bloques (chunks) para evitar el uso excesivo de memoria.

Normaliza los tipos de datos para mantener la coherencia entre los diferentes bloques.

Genera un archivo .parquet por tabla, con nombre dinámico basado en la fecha y hora de ejecución.

Guarda los respaldos en la carpeta ./respaldos.


cd scripts_respaldo
python3 backup_parquet.py


Notas adicionales

El script maneja automáticamente discrepancias de tipo de dato entre bloques (por ejemplo, columnas float convertidas a Int64 si contienen valores nulos).

Si una tabla presenta un error durante el respaldo, las demás continuarán su proceso.


PARA EJECUTAR SE PUEDE EJECUTAR CON PYTHON3 backup_parquet