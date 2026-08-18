-- =====================================================================
-- Task 8: Production planning - create a production order
-- =====================================================================

-- ---------------------------------------------------------------------
-- Step 1: show all items that can currently be manufactured
-- ---------------------------------------------------------------------
SELECT ItemID, Description, Price
FROM Item
WHERE IsManufacturable = 1
ORDER BY Description;

-- ---------------------------------------------------------------------
-- Step 2: create a new production order
-- Example: 20x "Cordless screwdriver, 18V" for customer 1, released
-- for production. Adjust the literal IDs/quantities as needed.
-- BOM: 1 motor + 1 battery + 1 screw set per unit.
-- ---------------------------------------------------------------------
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order: ' || Description,
    2,                              -- StatusID 2 = 'released'
    1,                              -- CustomerID
    ItemID,                         -- TargetItemID
    20,                             -- TargetQuantity ("Soll-Menge")
    0                               -- ActualQuantity ("Ist-Menge") starts at 0
FROM Item
WHERE Description = 'Cordless screwdriver, 18V';

-- the new order's ID, for reuse in the statements below
-- (SQLite: last_insert_rowid())

-- required consumed materials for this order (Quantity = planned total
-- for the whole order = per-unit BOM amount * TargetQuantity)
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT last_insert_rowid(), ItemID, 1 * 20   -- 1 motor per unit * 20 units
FROM Item WHERE Description = 'Electric motor 18V';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 1 * 20  -- 1 battery per unit
FROM Item WHERE Description = 'Battery 18V';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 1 * 20  -- 1 screw set per unit
FROM Item WHERE Description = 'Screw set, assorted';

-- the produced (target) item for this order
INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 20
FROM Item WHERE Description = 'Cordless screwdriver, 18V';

-- ---------------------------------------------------------------------
-- Step 3: final overview for the newly created order, with the
-- produced item shown separately from the consumed materials
-- ---------------------------------------------------------------------
SELECT
    'PRODUCED' AS Role,
    po.OrderID,
    i.Description,
    ppm.Quantity
FROM ProductionOrderProducedMaterial AS ppm
JOIN ProductionOrder AS po ON po.OrderID = ppm.OrderID
JOIN Item AS i ON i.ItemID = ppm.ItemID
WHERE po.OrderID = (SELECT MAX(OrderID) FROM ProductionOrder)

UNION ALL

SELECT
    'CONSUMED' AS Role,
    po.OrderID,
    i.Description,
    pcm.Quantity
FROM ProductionOrderConsumedMaterial AS pcm
JOIN ProductionOrder AS po ON po.OrderID = pcm.OrderID
JOIN Item AS i ON i.ItemID = pcm.ItemID
WHERE po.OrderID = (SELECT MAX(OrderID) FROM ProductionOrder)

ORDER BY 1, 3;   -- order by Role, then Description - 'CONSUMED' and
                  -- 'PRODUCED' rows are grouped/separated by Role
