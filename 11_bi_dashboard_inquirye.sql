-- =====================================================================
-- Schema extension required for Task 11 (run once, after schema_01_04.sql
-- and before re-running the revised progress_booking_05.sql or
-- dashboard_query_11.sql)
--
-- Adds a running total of actually-consumed quantity per material/order,
-- separate from the existing "remaining to consume" Quantity field.
-- =====================================================================
ALTER TABLE ProductionOrderConsumedMaterial
    ADD COLUMN ConsumedQuantity REAL NOT NULL DEFAULT 0;
-- =====================================================================
-- Task 11: BI dashboard query
--
-- Prerequisite schema note: to report how much of each material was
-- ACTUALLY consumed (not just "how much is still left to consume"),
-- ProductionOrderConsumedMaterial needs a running total of what has
-- really been booked so far. That didn't exist yet (Task 4/5 only
-- tracked the remaining amount), so we add it here, run once:
--
--     ALTER TABLE ProductionOrderConsumedMaterial
--         ADD COLUMN ConsumedQuantity REAL NOT NULL DEFAULT 0;
--
-- (see schema_extension_11.sql - it must be applied once
-- =====================================================================

-- ---------------------------------------------------------------------
-- 11a) How many tools were manufactured per customer
--      (evaluated via ProductionOrderProducedMaterial; "Werkzeuge" =
--      the manufacturable end products; the actually completed count
--      per order is ProductionOrder.ActualQuantity - "Ist-Menge")
-- ---------------------------------------------------------------------
SELECT
    c.CustomerName,
    i.Description                AS Tool,
    SUM(po.ActualQuantity)       AS UnitsProduced
FROM ProductionOrderProducedMaterial AS ppm
JOIN ProductionOrder AS po ON po.OrderID = ppm.OrderID
JOIN Customer AS c        ON c.CustomerID = po.CustomerID
JOIN Item AS i             ON i.ItemID = ppm.ItemID
WHERE i.IsManufacturable = 1
GROUP BY c.CustomerName, i.Description
ORDER BY c.CustomerName, i.Description;

-- ---------------------------------------------------------------------
-- 11b) How much of which materials was consumed in total
--      (evaluated via ProductionOrderConsumedMaterial.ConsumedQuantity)
-- ---------------------------------------------------------------------
SELECT
    i.Description                AS Material,
    SUM(pcm.ConsumedQuantity)    AS TotalConsumed
FROM ProductionOrderConsumedMaterial AS pcm
JOIN Item AS i ON i.ItemID = pcm.ItemID
GROUP BY i.Description
ORDER BY i.Description;

-- ---------------------------------------------------------------------
-- 11c) Total price of consumed materials and total price of produced
--      (manufactured) items
-- ---------------------------------------------------------------------
SELECT
    ( SELECT SUM(pcm.ConsumedQuantity * i.Price)
      FROM ProductionOrderConsumedMaterial AS pcm
      JOIN Item AS i ON i.ItemID = pcm.ItemID )      AS TotalConsumedValue,

    ( SELECT SUM(po.ActualQuantity * i.Price)
      FROM ProductionOrderProducedMaterial AS ppm
      JOIN ProductionOrder AS po ON po.OrderID = ppm.OrderID
      JOIN Item AS i ON i.ItemID = ppm.ItemID
      WHERE i.IsManufacturable = 1 )                 AS TotalProducedValue;
