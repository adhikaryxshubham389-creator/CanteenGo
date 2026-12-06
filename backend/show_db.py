"""Show the real CanteenGo SQLite database contents for a presentation.

Usage (from this `backend` folder):
    python show_db.py

Uses only the Python standard library. Opens the same db.sqlite3 file
Django uses (settings: SQLite, DB_NAME=db.sqlite3).
"""
import sqlite3
from pathlib import Path

DB = Path(__file__).resolve().parent / "db.sqlite3"
print(f"Database file: {DB}  ({DB.stat().st_size} bytes)")
con = sqlite3.connect(str(DB))
cur = con.cursor()

cur.execute("PRAGMA integrity_check")
print("Integrity:", cur.fetchone()[0])

TABLES = [
    ("menu_foodcategory", "id, name, description, image"),
    ("menu_fooditem", "id, name, price, image, category_id, is_available"),
    ("accounts_user", "id, email, username, full_name, role, is_staff, is_superuser"),
    ("orders_order", "id, order_number, customer_id, total_amount, status, fulfilment_type, delivery_location, payment_method, payment_status"),
    ("orders_orderitem", "id, order_id, food_id, quantity, price, subtotal"),
]
for table, cols in TABLES:
    cur.execute(f"SELECT COUNT(*) FROM {table}")
    print(f"\n=== {table} ({cur.fetchone()[0]} rows) ===")
    cur.execute(f"SELECT {cols} FROM {table}")
    for row in cur.fetchall():
        print(row)
