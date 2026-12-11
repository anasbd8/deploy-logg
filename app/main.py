import os
import mysql.connector
from dotenv import load_dotenv

# Load database credentials from .env
load_dotenv()

def show_deployments_by_status(cursor, status):
    # Parameterized query: user input is never part of the SQL string
    cursor.execute(
        "SELECT * FROM deployment_log WHERE status = %s", (status,)
    )
    for row in cursor.fetchall():
        print(row)


def add_user(conn, cursor, full_name, email):
    #parametrize INSERT, values are sent separately
    cursor.execute(
        "INSERT INTO users (full_name, email) VALUES (%s, %s)",
        (full_name, email)
    )
    conn.commit()
    print("New user id:", cursor.lastrowid)


def update_user_email(conn, cursor, user_id, new_email):
    #parameterized UPDATE
    cursor.execute(
        "UPDATE users SET email = %s WHERE id = %s",
        (new_email, user_id)
    )
    conn.commit()
    print("Rows updated:", cursor.rowcount)


def delete_user(conn, cursor, user_id):
    #parametrized DELETE
    cursor.execute(
        "DELETE FROM users WHERE id = %s",
        (user_id,)
    )
    conn.commit()
    print("Rows deleted:", cursor.rowcount)




conn = mysql.connector.connect(
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    database=os.getenv("DB_NAME"),
)

cursor = conn.cursor()

show_deployments_by_status(cursor, "failed")
update_user_email(conn, cursor, 7, "new@example.com")
delete_user(conn, cursor, 7)


cursor.close()
conn.close()