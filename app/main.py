import os
import mysql.connector
from dotenv import load_dotenv

# Load database credentials from .env
load_dotenv()

conn = mysql.connector.connect(
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    database=os.getenv("DB_NAME"),
)

cursor = conn.cursor()
cursor.execute("SELECT COUNT(*) FROM users")
print("Users in database:", cursor.fetchone()[0])

cursor.close()
conn.close()