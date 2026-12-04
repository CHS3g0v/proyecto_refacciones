from faker import Faker
import pyodbc
import mysql.connector

fake = Faker("es_MX")
print(fake.name())
print(fake.email())
print(fake.company())
print("Drivers ODBC:", pyodbc.drivers())