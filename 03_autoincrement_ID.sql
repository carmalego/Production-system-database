CREATE TABLE Item (
    item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    description TEXT NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);