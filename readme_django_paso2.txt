# API Receptor Django

Este proyecto es una API REST desarrollada con Django y Django REST Framework para recibir y almacenar datos en tablas ya existentes en una base de datos PostgreSQL.

---

## Características principales

- Recibe datos en lote (1 a 1000 registros por solicitud) en formato JSON.
- Inserta datos en múltiples tablas (`departments`, `jobs`, `hired_employees`) usando un solo endpoint.
- Valida que cada registro contenga la clave primaria `id`.
- No modifica ni crea tablas, trabaja con tablas ya existentes.

---

## Requisitos

- Python 3.12+
- Django 5.2+
- PostgreSQL
- Django REST Framework

---

## Configuración

1. **Crear y activar un entorno virtual**

Abre una terminal en la carpeta del proyecto y ejecuta:

```bash
python -m venv venv
# Linux/macOS:
source venv/bin/activate
# Windows:
venv\Scripts\activate


##Instalación
pip install -r requirements.txt


##Modificar la base de datos a usar:
Edita el archivo config/settings.py y ubica la sección DATABASES. Cambia los valores para que coincidan con tu base de datos PostgreSQL
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'nombre_bd',
        'USER': 'usuario',
        'PASSWORD': 'tu_password',
        'HOST': 'host_ip_o_dominio',
        'PORT': '5432',
        'OPTIONS': {
            'options': '-c search_path=jikksoft,public'
        }
    }
Importante: Las tablas deben existir previamente en la base de datos, no se crearán ni modificarán desde Django.


###Ejecución del servidor: python manage.py runserver
Por defecto estará disponible en http://127.0.0.1:8000/


Uso de la API
Endpoint para insertar datos en cualquier tabla

URL: /api/receive-data/

Método: POST

Headers: Content-Type: application/json

{
  "table": "departments",
  "records": [
    { "id": 16, "department_name": "Marketing" },
    { "id": 17, "department_name": "Ventas" }
  ]
}


{
  "table": "jobs",
  "records": [
    { "id": 1000001, "job_name": "Analista" },
    { "id": 1000002, "job_name": "Desarrollador" }
  ]
}

