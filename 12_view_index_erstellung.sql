-- =====================================================================
-- Task 12: turn the Task 11 dashboard query into views, and add an
-- index on the largest table to speed it up.
-- =====================================================================

-- ---------------------------------------------------------------------
-- View for 11a: tools produced per customer
-- ---------------------------------------------------------------------
CREATE VIEW vw_ToolsProducedPerCustomer AS
SELECT
    c.CustomerName,
    i.Description                AS Tool,
    SUM(po.ActualQuantity)       AS UnitsProduced
FROM ProductionOrderProducedMaterial AS ppm
JOIN ProductionOrder AS po ON po.OrderID = ppm.OrderID
JOIN Customer AS c        ON c.CustomerID = po.CustomerID
JOIN Item AS i             ON i.ItemID = ppm.ItemID
WHERE i.IsManufacturable = 1
GROUP BY c.CustomerName, i.Description;

-- ---------------------------------------------------------------------
-- View for 11b + 11c: materials consumed, with total value
-- ---------------------------------------------------------------------
CREATE VIEW vw_MaterialConsumption AS
SELECT
    i.Description                          AS Material,
    SUM(pcm.ConsumedQuantity)              AS TotalConsumed,
    SUM(pcm.ConsumedQuantity * i.Price)    AS TotalConsumedValue
FROM ProductionOrderConsumedMaterial AS pcm
JOIN Item AS i ON i.ItemID = pcm.ItemID
GROUP BY i.Description;

-- Usage:
--   SELECT * FROM vw_ToolsProducedPerCustomer ORDER BY CustomerName;
--   SELECT * FROM vw_MaterialConsumption ORDER BY Material;

-- ---------------------------------------------------------------------
-- Index on the largest table.
--

-- ---------------------------------------------------------------------
CREATE INDEX idx_pocm_item_consumedqty
    ON ProductionOrderConsumedMaterial (ItemID, ConsumedQuantity);
