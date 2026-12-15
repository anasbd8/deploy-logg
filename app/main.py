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


def search_users(cursor, search_term, page, page_size=3):
    # LIKE search with pagination (LIMIT/OFFSET)
    offset = (page - 1) * page_size
    cursor.execute(
        "SELECT id, full_name, email FROM users "
        "WHERE full_name LIKE %s "
        "ORDER BY full_name "
        "LIMIT %s OFFSET %s",
        (f"%{search_term}%", page_size, offset)
    )
    for row in cursor.fetchall():
        print(row)


def deployment_report(cursor):
    # Report: JOIN across tables + GROUP BY per project
    cursor.execute(
        "SELECT p.name, "
        "COUNT(d.id) AS total, "
        "SUM(d.status = 'failed') AS failed "
        "FROM projects p "
        "JOIN releases r ON r.project_id = p.id "
        "JOIN deployments d ON d.release_id = r.id "
        "GROUP BY p.id, p.name "
        "ORDER BY total DESC"
    )
    for name, total, failed in cursor.fetchall():
        print(f"{name}: {total} deployments, {failed} failed")



conn = mysql.connector.connect(
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    database=os.getenv("DB_NAME"),
)

cursor = conn.cursor()

while True:
    print("\n1. Show deployments by status")
    print("2. Add user")
    print("3. Update user email")
    print("4. Delete user")
    print("5. Search users")
    print("6. Deployment report")
    print("0. Quit")
    choice = input("Choose: ")

    # Catch errors so the app shows a message instead of crashing
    try:
        if choice == "1":
            print("Available statuses: pending, success, failed")
            status = input("Status: ")
            show_deployments_by_status(cursor, status)
        elif choice == "2":
            full_name = input("Full name: ")
            email = input("Email: ")
            add_user(conn, cursor, full_name, email)
        elif choice == "3":
            user_id = int(input("User id: "))
            new_email = input("New email: ")
            update_user_email(conn, cursor, user_id, new_email)
        elif choice == "4":
            user_id = int(input("User id: "))
            delete_user(conn, cursor, user_id)
        elif choice == "5":
            search_term = input("Search: ")
            page = int(input("Page: "))
            search_users(cursor, search_term, page)
        elif choice == "6":
            deployment_report(cursor)
        elif choice == "0":
            break
        else:
            print("Invalid choice")

    except ValueError:
        # e.g. letters typed where a number (id, page) was expected
        print("Please enter a number.")
    except mysql.connector.IntegrityError as err:
        # e.g. duplicate email (UNIQUE) or user with deployments (ON DELETE RESTRICT)
        conn.rollback()
        print("Not allowed by the database rules:", err.msg)
    except mysql.connector.Error as err:
        conn.rollback()
        print("Database error:", err.msg)

cursor.close()
conn.close()