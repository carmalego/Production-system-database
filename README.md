# Production-system-database
Modelling a Production System Database in SQLite
Overview
This final project involves designing and implementing a complete relational database in SQLite for a manufacturing/production system. The database manages customers, items (materials and finished products), and production orders, including material consumption and output. The project covers the full lifecycle of database development: schema design, data insertion, business logic via SQL scripts and triggers, performance optimisation, logging, and finally a Python interface.
Core Database Schema (Tasks 1–4)
Three main entities were created:

Customer – Stores customer information (auto-increment ID + name).
Item – Represents both raw materials and finished products (ID, description, price).
ProductionOrder – Central table containing:
Autoincrement primary key
Designation (text)
Status (preferably normalised in a separate Status table)
Foreign key to Customer
Target quantity and actual quantity of the main item to be produced


Because a production order can consume multiple materials and produce multiple outputs (n:m relationship), two association tables were created:

ProductionOrderConsumedMaterial (order + item + quantity)
ProductionOrderProducedMaterial (order + item + quantity)

Business Logic & Scripts (Tasks 5–11)

Progress booking (Task 5): An SQL script (or trigger) that, for each completed unit, increases actual_quantity by 1 and simultaneously reduces the consumed material quantities according to the bill of materials. This is typically implemented as a sequence of UPDATE statements inside a transaction.
Sample data scripts for customers, items, and production orders.
Scripts to create production orders together with their required materials and produced items.
Update scripts that adjust target quantities and scale the related material quantities proportionally.
Realistic test data generation (at least 10 production orders with multiple materials).
Analytical queries for a BI dashboard showing:
Tools manufactured per customer
Material consumption
Total prices of consumed and produced items


Performance, Logging & Advanced Features (Tasks 12–15)

Creation of a VIEW for the BI dashboard query and an INDEX on the largest table to improve performance.
A TRIGGER for change logging (recording what was changed or inserted). The logging table also receives an index on a suitable column (e.g. timestamp or production order ID).
Generation of large volumes of test data (10,000 items and complex production orders) using SQL or a generator script.
Handling of rejects/scrap via a new table, with transactional updates that also adjust the target quantity of the production order.

Python Application Interface (Task 16 – Bonus)
A Python script using the built-in sqlite3 module that:

Establishes a connection with sqlite3.connect()
Retrieves all open production orders (actual_quantity < target_quantity) including customer name via JOIN
Executes the progress booking from Task 5 as a parameterised query (protecting against SQL injection)
Implements clean error handling with try/except and explicit commit()

Important SQLite-Specific Considerations
Auto-commit behaviour
By default, SQLite operates in auto-commit mode. Every individual statement is automatically committed unless it is wrapped inside an explicit transaction (BEGIN … COMMIT). This is critical for the progress-booking and reject-handling scripts: multiple related UPDATE statements must run inside a single transaction so that either all changes succeed or none do. Failing to use a transaction can leave the database in an inconsistent state (e.g. actual quantity increased but material quantities not reduced).
Triggers vs. Application-level Updates
Using a TRIGGER for the progress booking (Task 5) has advantages and disadvantages:

Advantage: The business rule is enforced directly in the database. Every application (Python, another tool, manual SQL) automatically follows the same logic.
Disadvantage: Triggers can be harder to debug, less transparent, and more difficult to maintain. They also run in the same transaction context, so careful design is required.

An alternative is to keep the logic in an explicit SQL script or in the Python application (parameterised updates inside a transaction). This gives more control and better testability, at the cost of relying on every client to call the correct procedure.
Conclusion
The project demonstrates solid understanding of relational modelling (including n:m relationships), transactional integrity, performance tuning (indexes + views), audit logging via triggers, and safe database access from Python. Special attention was paid to SQLite’s auto-commit behaviour and the trade-offs between implementing business rules with triggers versus application-level updates.