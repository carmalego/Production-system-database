-- =====================================================================
-- Task 5 - ALTERNATIVE implementation: trigger-based, handles booking
-- one OR MORE finished units in a single UPDATE (not just +1).
-- =====================================================================
CREATE TRIGGER trg_progress_booking_multi
AFTER UPDATE OF ActualQuantity ON ProductionOrder
WHEN NEW.ActualQuantity > OLD.ActualQuantity        -- only real, positive progress...
 AND OLD.ActualQuantity < OLD.TargetQuantity         -- ...on an order not already finished
 AND NEW.ActualQuantity <= NEW.TargetQuantity        -- (redundant with the table's CHECK
                                                       --  constraint, kept here for clarity)
BEGIN
    UPDATE ProductionOrderConsumedMaterial
    SET Quantity = Quantity
        - ( Quantity * 1.0 * (NEW.ActualQuantity - OLD.ActualQuantity)
            / (OLD.TargetQuantity - OLD.ActualQuantity) ),
        ConsumedQuantity = ConsumedQuantity
        + ( Quantity * 1.0 * (NEW.ActualQuantity - OLD.ActualQuantity)
            / (OLD.TargetQuantity - OLD.ActualQuantity) )
    WHERE OrderID = NEW.OrderID;
END;
