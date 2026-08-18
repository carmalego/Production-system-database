#!/usr/bin/env python3
"""
Task 14: generator for a bulk INSERT script.

Produces an SQL script (item_bulk_insert_14.sql) that:
  - inserts 10,000 new rows into the existing Item table
  - creates 3 new production orders
  - adds at least 50 ProductionOrderConsumedMaterial rows to each of
    those 3 orders (drawn at random from the full Item catalog,
    including the newly inserted bulk items)

Usage:
    python3 generate_bulk_insert_14.py
Produces:
    item_bulk_insert_14.sql
"""

import random

OUTPUT_FILE = "item_bulk_insert_14.sql"
TOTAL_ITEMS = 10_000
BATCH_SIZE = 500          # rows per multi-row INSERT statement
NUM_ORDERS = 3
MIN_CONSUMED_ROWS_PER_ORDER = 50

random.seed(42)  # reproducible output

CATEGORIES = [
    "Sheet metal", "Bolt", "Screw", "Washer", "Bracket", "Cable",
    "Connector", "Housing", "Gasket", "Bearing", "Spring", "Sensor",
    "Circuit board", "Switch", "Motor part", "Handle", "Casing",
]
VARIANTS = ["A", "B", "C", "Type 1", "Type 2", "10mm", "20mm", "M4", "M6", "Std"]


def sql_escape(text: str) -> str:
    return text.replace("'", "''")


def generate_item_inserts(lines: list[str]) -> None:
    lines.append("-- ---------------------------------------------------------------------")
    lines.append(f"-- {TOTAL_ITEMS:,} bulk catalog items (autoincrement IDs, no explicit ID")
    lines.append("-- needed - they continue right after whatever is already in Item)")
    lines.append("-- ---------------------------------------------------------------------")
    for batch_start in range(0, TOTAL_ITEMS, BATCH_SIZE):
        batch_end = min(batch_start + BATCH_SIZE, TOTAL_ITEMS)
        rows = []
        for i in range(batch_start, batch_end):
            category = random.choice(CATEGORIES)
            variant = random.choice(VARIANTS)
            description = sql_escape(f"{category} {variant} #{i + 1:05d}")
            price = round(random.uniform(0.50, 120.00), 2)
            rows.append(f"('{description}', {price}, 0)")
        lines.append("INSERT INTO Item (Description, Price, IsManufacturable) VALUES")
        lines.append(",\n".join(rows) + ";")
        lines.append("")


def generate_bulk_orders(lines: list[str]) -> None:
    lines.append("-- ---------------------------------------------------------------------")
    lines.append(f"-- {NUM_ORDERS} production orders, each with at least")
    lines.append(f"-- {MIN_CONSUMED_ROWS_PER_ORDER} rows in ProductionOrderConsumedMaterial,")
    lines.append("-- drawn at random from the full Item catalog (existing + bulk items).")
    lines.append("-- ---------------------------------------------------------------------")
    for order_num in range(1, NUM_ORDERS + 1):
        target_qty = random.randint(20, 100)
        lines.append(f"-- Order {order_num}/{NUM_ORDERS}")
        lines.append("INSERT INTO ProductionOrder")
        lines.append("    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)")
        lines.append("SELECT")
        lines.append(f"    'Bulk test order {order_num}',")
        lines.append("    1,")  # planned
        lines.append("    (SELECT CustomerID FROM Customer ORDER BY RANDOM() LIMIT 1),")
        lines.append("    (SELECT ItemID FROM Item WHERE IsManufacturable = 1 ORDER BY RANDOM() LIMIT 1),")
        lines.append(f"    {target_qty},")
        lines.append("    0;")
        lines.append("")
        lines.append("INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)")
        lines.append("SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID,")
        lines.append("       ABS(RANDOM() % 10) + 1")
        lines.append("FROM Item")
        lines.append("ORDER BY RANDOM()")
        lines.append(f"LIMIT {MIN_CONSUMED_ROWS_PER_ORDER};")
        lines.append("")


def main() -> None:
    lines: list[str] = [
        "-- =====================================================================",
        "-- Task 14: bulk INSERT script (AI-generated via generate_bulk_insert_14.py)",
        f"-- {TOTAL_ITEMS:,} new Item rows + {NUM_ORDERS} production orders with",
        f"-- >= {MIN_CONSUMED_ROWS_PER_ORDER} ProductionOrderConsumedMaterial rows each.",
        "-- =====================================================================",
        "",
        "PRAGMA foreign_keys = ON;",
        "",
    ]
    generate_item_inserts(lines)
    generate_bulk_orders(lines)

    with open(OUTPUT_FILE, "w") as f:
        f.write("\n".join(lines))

    print(f"Wrote {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
