-- =====================================================================
-- Task 13: log changes to goods ("Ware" = Item) via TRIGGER
-- =====================================================================

-- ---------------------------------------------------------------------
-- Logging table: one row per INSERT or UPDATE event on Item, storing
-- old and new values so it's visible what changed / was added.
-- ---------------------------------------------------------------------
CREATE TABLE ItemAuditLog (
    LogID                INTEGER PRIMARY KEY AUTOINCREMENT,
    ItemID                INTEGER NOT NULL,
    ChangeType             TEXT NOT NULL CHECK (ChangeType IN ('INSERT', 'UPDATE')),
    OldDescription          TEXT,
    NewDescription          TEXT,
    OldPrice                REAL,
    NewPrice                REAL,
    OldIsManufacturable      INTEGER,
    NewIsManufacturable      INTEGER,
    ChangedAt                TEXT NOT NULL DEFAULT (datetime('now'))
);

-- ---------------------------------------------------------------------
-- Index: on ItemID.
-- ---------------------------------------------------------------------
CREATE INDEX idx_itemauditlog_itemid ON ItemAuditLog (ItemID);

-- ---------------------------------------------------------------------
-- Trigger: log every new item ("was hinzugefügt")
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_item_audit_insert
AFTER INSERT ON Item
BEGIN
    INSERT INTO ItemAuditLog (ItemID, ChangeType, NewDescription, NewPrice, NewIsManufacturable)
    VALUES (NEW.ItemID, 'INSERT', NEW.Description, NEW.Price, NEW.IsManufacturable);
END;

-- ---------------------------------------------------------------------
-- Trigger: log every change to an existing item ("was verändert")
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_item_audit_update
AFTER UPDATE ON Item
BEGIN
    INSERT INTO ItemAuditLog (
        ItemID, ChangeType,
        OldDescription, NewDescription,
        OldPrice, NewPrice,
        OldIsManufacturable, NewIsManufacturable
    )
    VALUES (
        NEW.ItemID, 'UPDATE',
        OLD.Description, NEW.Description,
        OLD.Price, NEW.Price,
        OLD.IsManufacturable, NEW.IsManufacturable
    );
END;
