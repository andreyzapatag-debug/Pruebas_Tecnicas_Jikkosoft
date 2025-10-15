from django.db import models

class Department(models.Model):
    id = models.BigIntegerField(primary_key=True)
    department_name = models.CharField(max_length=80)

    class Meta:
        db_table = 'departments'   # solo el nombre de la tabla
        managed = False            # Django no gestionará esta tabla

class Job(models.Model):
    id = models.BigIntegerField(primary_key=True)
    job_name = models.CharField(max_length=80)

    class Meta:
        db_table = 'jobs'
        managed = False

class HiredEmployee(models.Model):
    id = models.BigIntegerField(primary_key=True)
    employee_name = models.CharField(max_length=200)
    hired_date = models.DateTimeField()
    department_id = models.BigIntegerField()
    job_id = models.BigIntegerField()

    class Meta:
        db_table = 'hired_employees'
        managed = False
