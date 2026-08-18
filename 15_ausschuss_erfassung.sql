-- =====================================================================
-- Task 15: track scrap / rejects for a production order
--
-- New table: ProductionOrderScrap
--   Records both material removed from the order because it was
--   rejected ("ausgeschleust") and material that was reworked/returned
--   back into good stock later ("wieder eingeschleust"), as separate
--   scripts against the same row/table over time.
--
-- Business rule implemented below: every unit removed as scrap can no
-- longer count toward the order, so TargetQuantity ("Soll-Menge") is
-- increased by the removed amount (extra units must be produced to
-- make up for the loss). If reworked units are later returned as good,
-- TargetQuantity is reduced again by the returned amount, since that
-- makeup production is no longer needed.
-- =====================================================================

CREATE TABLE ProductionOrderScrap (
    ScrapID           INTEGER PRIMARY KEY AUTOINCREMENT,
    OrderID           INTEGER NOT NULL
                          REFERENCES ProductionOrder (OrderID)
                          ON DELETE CASCADE,
    ItemID            INTEGER NOT NULL
                          REFERENCES Item (ItemID),
    RemovedQuantity   REAL NOT NULL DEFAULT 0 CHECK (RemovedQuantity >= 0),
    ReturnedQuantity  REAL NOT NULL DEFAULT 0 CHECK (ReturnedQuantity >= 0
                                                      AND ReturnedQuantity <= RemovedQuantity),
    Reason            TEXT,
    RecordedAt        TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_scrap_order ON ProductionOrderScrap (OrderID);

-- ---------------------------------------------------------------------
-- Script A: record newly rejected/scrapped units ("ausgeschleust")
-- for a given order and item, and compensate by increasing the order's
-- TargetQuantity by the same amount. Both updates run in one transaction.
--
-- Replace OrderID = 1, the ItemID subquery, the quantity (3), and the
-- reason text with the actual values before running.
-- ---------------------------------------------------------------------
BEGIN TRANSACTION;

INSERT INTO ProductionOrderScrap (OrderID, ItemID, RemovedQuantity, Reason)
SELECT 1, TargetItemID, 3, 'Rejected during QA inspection'
FROM ProductionOrder
WHERE OrderID = 1;

UPDATE ProductionOrder
SET TargetQuantity = TargetQuantity + 3
WHERE OrderID = 1;

COMMIT;

-- ---------------------------------------------------------------------
-- Script B: record reworked units that were successfully returned
-- ("wieder eingeschleust") for a given scrap entry, and reduce the
-- order's TargetQuantity back down by the same amount, since that
-- makeup production is no longer needed. Both updates run in one
-- transaction.
--
-- Replace ScrapID = 1, OrderID = 1, and the quantity (2) with the
-- actual values before running. The CHECK constraint on
-- ProductionOrderScrap already guards against returning more than was
-- removed; the WHERE clause below re-affirms that guard explicitly.
-- ---------------------------------------------------------------------
BEGIN TRANSACTION;

UPDATE ProductionOrderScrap
SET ReturnedQuantity = ReturnedQuantity + 2
WHERE ScrapID = 1
  AND ReturnedQuantity + 2 <= RemovedQuantity;

UPDATE ProductionOrder
SET TargetQuantity = TargetQuantity - 2
WHERE OrderID = 1
  AND EXISTS (
        SELECT 1 FROM ProductionOrderScrap
        WHERE ScrapID = 1 AND ReturnedQuantity <= RemovedQuantity
      )
  AND TargetQuantity - 2 >= ActualQuantity;

COMMIT;
