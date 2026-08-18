

CREATE TABLE ProductionOrderConsumedMaterial (
    production_order_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    quantity DECIMAL(10,2) NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (production_order_id, item_id),
    FOREIGN KEY (production_order_id) REFERENCES ProductionOrder(production_order_id),
    FOREIGN KEY (item_id) REFERENCES Item(item_id)
);

CREATE TABLE ProductionOrderProducedMaterial (
    production_order_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    quantity DECIMAL(10,2) NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (production_order_id, item_id),
    FOREIGN KEY (production_order_id) REFERENCES ProductionOrder(production_order_id),
    FOREIGN KEY (item_id) REFERENCES Item(item_id)
);
