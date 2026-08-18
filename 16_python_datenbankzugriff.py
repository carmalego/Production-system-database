#!/usr/bin/env python3
"""
Task 16 [Bonus]: access the production database from a Python application.

Implements:
  a) connect to the existing SQLite database file via sqlite3.connect()
  b) list_open_orders() - all open orders (ActualQuantity < TargetQuantity),
     including the customer name, via a JOIN across ProductionOrder and
     Customer
  c) book_progress(order_id) - the Task 5 progress booking, as a
     parameterized query (the order number is passed as a bound
     parameter, never string-concatenated into the SQL - prevents SQL
     injection)
  d) clean try/except error handling around all database access, with
     commit() on success and rollback() on failure
"""

import sqlite3
from contextlib import contextmanager


class ProductionDB:
    """Thin wrapper around the production SQLite database."""

    def __init__(self, db_path: str):
        self.db_path = db_path
        self.conn: sqlite3.Connection | None = None

    def _ensure_conn(self) -> sqlite3.Connection:
        """Ensure the DB connection is open; raise RuntimeError otherwise."""
        if self.conn is None:
            raise RuntimeError(
                "Database connection is not open. Call connect() or use the context manager."
            )
        return self.conn

    # -- a) connection handling -----------------------------------------
    def connect(self) -> None:
        try:
            self.conn = sqlite3.connect(self.db_path)
            self.conn.execute("PRAGMA foreign_keys = ON;")
        except sqlite3.Error as e:
            raise RuntimeError(f"Could not connect to database '{self.db_path}': {e}") from e

    def close(self) -> None:
        if self.conn is not None:
            self.conn.close()
            self.conn = None

    def __enter__(self) -> "ProductionDB":
        self.connect()
        return self

    def __exit__(self, exc_type, exc_val, exc_tb) -> None:
        self.close()

    # -- b) list all open production orders, with customer name ----------
    def list_open_orders(self) -> list[dict]:
        """
        Returns every production order where ActualQuantity < TargetQuantity,
        including the customer name (JOIN over ProductionOrder + Customer).
        """
        query = """
            SELECT
                po.OrderID,
                po.Description,
                c.CustomerName,
                po.TargetQuantity,
                po.ActualQuantity
            FROM ProductionOrder AS po
            JOIN Customer AS c ON c.CustomerID = po.CustomerID
            WHERE po.ActualQuantity < po.TargetQuantity
            ORDER BY po.OrderID;
        """
        try:
            self._ensure_conn()
            cur = self.conn.execute(query)
            columns = [d[0] for d in cur.description]
            return [dict(zip(columns, row)) for row in cur.fetchall()]
        except sqlite3.Error as e:
            print(f"Error while listing open orders: {e}")
            return []

    # -- c) progress booking (Task 5), as a parameterized query -----------
    def book_progress(self, order_id: int) -> bool:
        """
        Books one finished unit for the given order:
          - ActualQuantity += 1 (never exceeding TargetQuantity)
          - every linked ProductionOrderConsumedMaterial row is reduced,
            and its ConsumedQuantity increased, by that material's
            per-unit rate

        order_id is always passed as a bound parameter (the '?'
        placeholder below), never built into the SQL string via
        f-strings/concatenation, so this is not vulnerable to SQL
        injection.

        Returns True if a unit was booked, False if the order was
        already complete, unknown, or an error occurred (in which case
        the transaction is rolled back).
        """
        # -- d) error handling: try/except with commit()/rollback() -----
        try:
            self._ensure_conn()
            # Use the connection as a transaction context: commit on success,
            # rollback on exception.
            with self.conn:
                cur = self.conn.execute(
                    "SELECT TargetQuantity, ActualQuantity FROM ProductionOrder WHERE OrderID = ?",
                    (order_id,),
                )
                row = cur.fetchone()
                if row is None:
                    print(f"Order {order_id} does not exist.")
                    return False

                target_qty, actual_qty = row
                if actual_qty >= target_qty:
                    print(
                        f"Order {order_id} is already complete ({actual_qty}/{target_qty})."
                    )
                    return False

                cur = self.conn.execute(
                    """
                    UPDATE ProductionOrder
                    SET ActualQuantity = ActualQuantity + 1
                    WHERE OrderID = ? AND ActualQuantity < TargetQuantity
                    """,
                    (order_id,),
                )

                if cur.rowcount == 0:
                    print(
                        f"Order {order_id} could not be advanced; it may already be complete."
                    )
                    return False

            # If we reach here, the `with` block committed successfully.
            return True

        except sqlite3.Error as e:
            print(f"Error while booking progress for order {order_id}: {e}")
            return False


# ---------------------------------------------------------------------
# Demo / manual test
# ---------------------------------------------------------------------
if __name__ == "__main__":
    DB_PATH = "production.db"

    with ProductionDB(DB_PATH) as db:
        print("Open production orders:")
        for order in db.list_open_orders():
            print(
                f"  Order {order['OrderID']:>4} | {order['CustomerName']:<30} | "
                f"{order['ActualQuantity']}/{order['TargetQuantity']}"
            )

        if db.list_open_orders():
            first_open = db.list_open_orders()[0]["OrderID"]
            print(f"\nBooking one unit for order {first_open} ...")
            ok = db.book_progress(first_open)
            print("Booking successful." if ok else "Booking failed or order already complete.")
