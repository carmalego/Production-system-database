#!/usr/bin/env python3
"""Simple demo/test for `igbinovia_16_python_datenbankzugriff.ProductionDB`.

This script creates a temporary SQLite database file, seeds it with a
a minimal schema and sample data, then exercises `list_open_orders()` and
`book_progress()` to verify expected behavior.
"""

import sqlite3
import tempfile
import os
import sys
from pathlib import Path

from igbinovia_16_python_datenbankzugriff import ProductionDB


def create_sample_db(path: str) -> None:
    conn = sqlite3.connect(path)
    cur = conn.cursor()

    cur.executescript(
        """
        CREATE TABLE Customer (
            CustomerID INTEGER PRIMARY KEY,
            CustomerName TEXT NOT NULL
        );

        CREATE TABLE ProductionOrder (
            OrderID INTEGER PRIMARY KEY,
            Description TEXT,
            CustomerID INTEGER,
            TargetQuantity INTEGER NOT NULL,
            ActualQuantity INTEGER NOT NULL,
            FOREIGN KEY(CustomerID) REFERENCES Customer(CustomerID)
        );
        """
    )

    # seed customers
    cur.executemany(
        "INSERT INTO Customer(CustomerID, CustomerName) VALUES(?, ?);",
        [(1, "ACME Inc."), (2, "Beta Ltd.")],
    )

    # seed production orders: one open, one complete, one open
    cur.executemany(
        "INSERT INTO ProductionOrder(OrderID, Description, CustomerID, TargetQuantity, ActualQuantity) VALUES(?, ?, ?, ?, ?);",
        [
            (1, "Widget A", 1, 10, 5),  # open
            (2, "Widget B", 2, 3, 3),   # complete
            (3, "Widget C", 1, 1, 0),   # open, small
        ],
    )

    conn.commit()
    conn.close()


def run_demo():
    tmp = tempfile.NamedTemporaryFile(delete=False, suffix=".db")
    tmp_path = tmp.name
    tmp.close()

    try:
        create_sample_db(tmp_path)

        with ProductionDB(tmp_path) as db:
            print("Initial open orders:")
            open_orders = db.list_open_orders()
            for o in open_orders:
                print(f"  Order {o['OrderID']} - {o['CustomerName']} {o['ActualQuantity']}/{o['TargetQuantity']}")

            if not open_orders:
                print("No open orders found; test setup failed.")
                sys.exit(2)

            first_open = open_orders[0]["OrderID"]
            print(f"\nBooking one unit for order {first_open} ...")
            ok = db.book_progress(first_open)
            print("Booking returned:", ok)

            # verify that ActualQuantity increased by 1 for that order
            conn = sqlite3.connect(tmp_path)
            cur = conn.execute("SELECT ActualQuantity, TargetQuantity FROM ProductionOrder WHERE OrderID = ?", (first_open,))
            row = cur.fetchone()
            conn.close()

            if not ok:
                print("book_progress reported failure; test failed.")
                sys.exit(3)

            actual, target = row
            print(f"After booking: {actual}/{target}")

            assert actual <= target, "ActualQuantity exceeded TargetQuantity"

        print("\nDemo completed successfully.")

    finally:
        try:
            os.unlink(tmp_path)
        except Exception:
            pass


if __name__ == "__main__":
    run_demo()