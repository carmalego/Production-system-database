BEGIN TRANSACTION;

-- 1) Rescale the planned/remaining consumed-material quantities,
--    using the OLD TargetQuantity (must run before ProductionOrder is
--    updated).
UPDATE ProductionOrderConsumedMaterial
SET Quantity = Quantity
    * ( 42 - (SELECT ActualQuantity FROM ProductionOrder WHERE OrderID = 1) )
    * 1.0
    / ( (SELECT TargetQuantity FROM ProductionOrder WHERE OrderID = 1)
        - (SELECT ActualQuantity FROM ProductionOrder WHERE OrderID = 1) )
WHERE OrderID = 1
  AND (SELECT TargetQuantity FROM ProductionOrder WHERE OrderID = 1)
      > (SELECT ActualQuantity FROM ProductionOrder WHERE OrderID = 1);
      -- guard: skip if the order is already fully completed (would
      -- divide by zero) - such an order shouldn't be rescaled anyway

-- 2) Apply the new target quantity itself
UPDATE ProductionOrder
SET TargetQuantity = 42
WHERE OrderID = 1
  AND TargetQuantity > ActualQuantity;

COMMIT;

-- trigger-based, handles booking, 	Reads it, but only SET TargetQuantity
-- handles one OR MORE finished units in a single UPDATE (not just +1).

