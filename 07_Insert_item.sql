 ---------------------------------------------------------------------
-- Script A: 
-- ---------------------------------------------------------------------
ALTER TABLE Item ADD COLUMN IsManufacturable INTEGER NOT NULL DEFAULT 0
    CHECK (IsManufacturable IN (0, 1));

 ---------------------------------------------------------------------
-- Script B: 
-- ---------------------------------------------------------------------

-- ---- Raw materials / purchased components (IsManufacturable = 0) ----
INSERT INTO Item (Description, Price, IsManufacturable) VALUES
    ('Sheet metal 3mm, punchable',      6.90,  0),
    ('Electric motor 220V',            34.50,  0),
    ('Electric motor 18V',             18.90,  0),
    ('Battery 18V',                     8.00,  0),
    ('Wooden handle 30cm, oak',         5.40,  0),
    ('Screw set, assorted',             2.20,  0),
    ('Power cable 220V, 2m',            3.60,  0),
    ('Hammer head, steel',              7.80,  0),
    ('Drill chuck',                     9.30,  0);

 ---------------------------------------------------------------------
-- Script C: 
-- ---------------------------------------------------------------------

-- ---- Manufactured / finished goods (IsManufacturable = 1) -----------
INSERT INTO Item (Description, Price, IsManufacturable) VALUES
    ('Cordless screwdriver, 18V',      49.90,  1),
    ('Hammer',                         14.90,  1),
    ('Drill, 220V corded',             79.90,  1);