# pg_credentials.py

PG_HOST = "localhost"        # O IP del servidor PostgreSQL
PG_PORT = "5432"
PG_USER = "postgres"
PG_PASSWORD = "admin"
PG_DATABASE = "postgres"

# Puedes construir directamente una cadena de conexión si quieres usarlo con psycopg2 o SQLAlchemy
PG_CONNECTION_STRING = (
    f"postgresql://{PG_USER}:{PG_PASSWORD}@{PG_HOST}:{PG_PORT}/{PG_DATABASE}"
)
