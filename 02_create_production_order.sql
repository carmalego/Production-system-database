CREATE TABLE Status ( ... );          -- normalized status

CREATE TABLE ProductionOrder (
    production_order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    designation TEXT NOT NULL,
    status_id INTEGER NOT NULL,                    -- normalized status
    customer_id INTEGER NOT NULL,                  -- FK to Customer
    item_id INTEGER NOT NULL,                      -- main article
    item_number VARCHAR(50) NOT NULL,              -- item number
    target_quantity DECIMAL(10,2) NOT NULL ...,
    actual_quantity DECIMAL(10,2) NOT NULL ...,
    FOREIGN KEY (status_id) REFERENCES Status(...),
    FOREIGN KEY (customer_id) REFERENCES Customer(...),
    FOREIGN KEY (item_id) REFERENCES Item(...)
);