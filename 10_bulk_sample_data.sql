-- =====================================================================
-- Task 10: bulk 'realistic' sample data for the BI team's dashboard
-- 10 production orders across all 5 customers (>= 3 distinct customers),
-- each with >= 3 rows in ProductionOrderConsumedMaterial.
-- =====================================================================

-- ---- Order 1: 25x 'Cordless screwdriver, 18V' for 'Mueller Werkzeugbau GmbH' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 1: 25x ' || i.Description,
    4,
    c.CustomerID,
    i.ItemID,
    25,
    25
FROM Item AS i, Customer AS c
WHERE i.Description = 'Cordless screwdriver, 18V'
  AND c.CustomerName = 'Mueller Werkzeugbau GmbH';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Electric motor 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Battery 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 25
FROM Item WHERE Description = 'Cordless screwdriver, 18V';

-- ---- Order 2: 40x 'Hammer' for 'Nordmann Baumarkt AG' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 2: 40x ' || i.Description,
    4,
    c.CustomerID,
    i.ItemID,
    40,
    40
FROM Item AS i, Customer AS c
WHERE i.Description = 'Hammer'
  AND c.CustomerName = 'Nordmann Baumarkt AG';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Wooden handle 30cm, oak';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Hammer head, steel';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 40
FROM Item WHERE Description = 'Hammer';

-- ---- Order 3: 15x 'Drill, 220V corded' for 'Handwerk Schmidt e.K.' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 3: 15x ' || i.Description,
    3,
    c.CustomerID,
    i.ItemID,
    15,
    6
FROM Item AS i, Customer AS c
WHERE i.Description = 'Drill, 220V corded'
  AND c.CustomerName = 'Handwerk Schmidt e.K.';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 9
FROM Item WHERE Description = 'Electric motor 220V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 9
FROM Item WHERE Description = 'Power cable 220V, 2m';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 9
FROM Item WHERE Description = 'Drill chuck';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 9
FROM Item WHERE Description = 'Sheet metal 3mm, punchable';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 15
FROM Item WHERE Description = 'Drill, 220V corded';

-- ---- Order 4: 30x 'Cordless screwdriver, 18V' for 'Elektro Fischer OHG' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 4: 30x ' || i.Description,
    3,
    c.CustomerID,
    i.ItemID,
    30,
    12
FROM Item AS i, Customer AS c
WHERE i.Description = 'Cordless screwdriver, 18V'
  AND c.CustomerName = 'Elektro Fischer OHG';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 18
FROM Item WHERE Description = 'Electric motor 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 18
FROM Item WHERE Description = 'Battery 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 18
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 30
FROM Item WHERE Description = 'Cordless screwdriver, 18V';

-- ---- Order 5: 20x 'Hammer' for 'Tischlerei Weber GmbH & Co. KG' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 5: 20x ' || i.Description,
    1,
    c.CustomerID,
    i.ItemID,
    20,
    0
FROM Item AS i, Customer AS c
WHERE i.Description = 'Hammer'
  AND c.CustomerName = 'Tischlerei Weber GmbH & Co. KG';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 20
FROM Item WHERE Description = 'Wooden handle 30cm, oak';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 20
FROM Item WHERE Description = 'Hammer head, steel';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 20
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 20
FROM Item WHERE Description = 'Hammer';

-- ---- Order 6: 10x 'Drill, 220V corded' for 'Mueller Werkzeugbau GmbH' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 6: 10x ' || i.Description,
    4,
    c.CustomerID,
    i.ItemID,
    10,
    10
FROM Item AS i, Customer AS c
WHERE i.Description = 'Drill, 220V corded'
  AND c.CustomerName = 'Mueller Werkzeugbau GmbH';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Electric motor 220V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Power cable 220V, 2m';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Drill chuck';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Sheet metal 3mm, punchable';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 10
FROM Item WHERE Description = 'Drill, 220V corded';

-- ---- Order 7: 50x 'Cordless screwdriver, 18V' for 'Nordmann Baumarkt AG' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 7: 50x ' || i.Description,
    3,
    c.CustomerID,
    i.ItemID,
    50,
    18
FROM Item AS i, Customer AS c
WHERE i.Description = 'Cordless screwdriver, 18V'
  AND c.CustomerName = 'Nordmann Baumarkt AG';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 32
FROM Item WHERE Description = 'Electric motor 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 32
FROM Item WHERE Description = 'Battery 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 32
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 50
FROM Item WHERE Description = 'Cordless screwdriver, 18V';

-- ---- Order 8: 35x 'Hammer' for 'Handwerk Schmidt e.K.' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 8: 35x ' || i.Description,
    4,
    c.CustomerID,
    i.ItemID,
    35,
    35
FROM Item AS i, Customer AS c
WHERE i.Description = 'Hammer'
  AND c.CustomerName = 'Handwerk Schmidt e.K.';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Wooden handle 30cm, oak';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Hammer head, steel';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 0
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 35
FROM Item WHERE Description = 'Hammer';

-- ---- Order 9: 12x 'Drill, 220V corded' for 'Elektro Fischer OHG' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 9: 12x ' || i.Description,
    2,
    c.CustomerID,
    i.ItemID,
    12,
    0
FROM Item AS i, Customer AS c
WHERE i.Description = 'Drill, 220V corded'
  AND c.CustomerName = 'Elektro Fischer OHG';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 12
FROM Item WHERE Description = 'Electric motor 220V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 12
FROM Item WHERE Description = 'Power cable 220V, 2m';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 12
FROM Item WHERE Description = 'Drill chuck';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 12
FROM Item WHERE Description = 'Sheet metal 3mm, punchable';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 12
FROM Item WHERE Description = 'Drill, 220V corded';

-- ---- Order 10: 22x 'Cordless screwdriver, 18V' for 'Tischlerei Weber GmbH & Co. KG' ----
INSERT INTO ProductionOrder
    (Description, StatusID, CustomerID, TargetItemID, TargetQuantity, ActualQuantity)
SELECT
    'Order 10: 22x ' || i.Description,
    3,
    c.CustomerID,
    i.ItemID,
    22,
    9
FROM Item AS i, Customer AS c
WHERE i.Description = 'Cordless screwdriver, 18V'
  AND c.CustomerName = 'Tischlerei Weber GmbH & Co. KG';

INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 13
FROM Item WHERE Description = 'Electric motor 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 13
FROM Item WHERE Description = 'Battery 18V';
INSERT INTO ProductionOrderConsumedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 13
FROM Item WHERE Description = 'Screw set, assorted';

INSERT INTO ProductionOrderProducedMaterial (OrderID, ItemID, Quantity)
SELECT (SELECT MAX(OrderID) FROM ProductionOrder), ItemID, 22
FROM Item WHERE Description = 'Cordless screwdriver, 18V';
