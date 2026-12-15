USE ATP;
GO

ALTER TABLE dbo.vehicle ADD
ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN
    CONSTRAINT DF_vehicle_ValidFrom DEFAULT SYSUTCDATETIME(),
ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN
    CONSTRAINT DF_vehicle_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
PERIOD FOR SYSTEM_TIME(ValidFrom, ValidTo);
GO

ALTER TABLE dbo.vehicle
    SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.vehicle_History));
GO

ALTER TABLE dbo.employee ADD
ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN
    CONSTRAINT DF_employee_ValidFrom DEFAULT SYSUTCDATETIME(),
ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN
    CONSTRAINT DF_employee_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
PERIOD FOR SYSTEM_TIME(ValidFrom, ValidTo);
GO

ALTER TABLE dbo.employee
    SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.employee_History));
GO

ALTER TABLE dbo.trip_order ADD
ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN
    CONSTRAINT DF_trip_order_ValidFrom DEFAULT SYSUTCDATETIME(),
ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN
    CONSTRAINT DF_trip_order_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
PERIOD FOR SYSTEM_TIME(ValidFrom, ValidTo);
GO

ALTER TABLE dbo.trip_order
    SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.trip_order_History));
GO

ALTER TABLE dbo.fuel_card ADD
ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN
    CONSTRAINT DF_fuel_card_ValidFrom DEFAULT SYSUTCDATETIME(),
ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN
    CONSTRAINT DF_fuel_card_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
PERIOD FOR SYSTEM_TIME(ValidFrom, ValidTo);
GO

ALTER TABLE dbo.fuel_card
    SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.fuel_card_History));
GO

DECLARE @t0 DATETIME2 = SYSUTCDATETIME();
WAITFOR DELAY '00:00:01';

UPDATE trip_order
SET actual_arrival = '2026-10-16T09:20:00', order_status_id = 3
WHERE order_id = 10;

UPDATE vehicle
SET vehicle_status_id = 1, mileage = mileage + 55
WHERE vehicle_id = 1;

UPDATE employee
SET employee_status_id = 1
WHERE employee_id = 1;

UPDATE fuel_card
SET fuel_limit = 420.00
WHERE fuel_card_id = 1;

WAITFOR DELAY '00:00:01';
DECLARE @t1 DATETIME2 = SYSUTCDATETIME();
WAITFOR DELAY '00:00:01';

UPDATE trip_order
SET actual_departure = '2026-10-20T06:10:00', order_status_id = 2
WHERE order_id = 12;

UPDATE vehicle
SET vehicle_status_id = 2
WHERE vehicle_id = 6;

UPDATE employee
SET employee_status_id = 2
WHERE employee_id = 4;

UPDATE vehicle
SET vehicle_status_id = 1
WHERE vehicle_id = 4;

UPDATE employee
SET employee_status_id = 1
WHERE employee_id = 5;

UPDATE fuel_card
SET fuel_limit = 450.00
WHERE fuel_card_id = 1;

DELETE FROM fuel_card
WHERE fuel_card_id = 7;

WAITFOR DELAY '00:00:01';
DECLARE @t2 DATETIME2 = SYSUTCDATETIME();

SELECT @t0 AS before_changes, @t1 AS after_step_1, @t2 AS after_step_2;

SELECT * FROM dbo.vehicle_History;

SELECT v.vehicle_id, v.plate_number, vs.name AS vehicle_status, v.mileage, v.ValidFrom, v.ValidTo
FROM vehicle FOR SYSTEM_TIME ALL AS v
JOIN vehicle_status AS vs ON vs.vehicle_status_id = v.vehicle_status_id
WHERE v.vehicle_id IN (1, 4, 6)
ORDER BY v.vehicle_id, v.ValidFrom;

SELECT e.employee_id, e.last_name, e.first_name, es.name AS status_before
FROM employee FOR SYSTEM_TIME AS OF @t0 AS e
JOIN employee_status AS es ON es.employee_status_id = e.employee_status_id
WHERE e.job_position_id = 1
ORDER BY e.employee_id;

SELECT e.employee_id, e.last_name, e.first_name, es.name AS status_now
FROM employee AS e
JOIN employee_status AS es ON es.employee_status_id = e.employee_status_id
WHERE e.job_position_id = 1
ORDER BY e.employee_id;

SELECT o.order_id, o.departure_point + N' → ' + o.destination_point AS route, os.name AS order_status
FROM trip_order FOR SYSTEM_TIME AS OF @t1 AS o
JOIN order_status AS os ON os.order_status_id = o.order_status_id
WHERE o.order_id IN (10, 11, 12, 13)
ORDER BY o.order_id;

SELECT o.order_id, os.name AS order_status, o.actual_departure, o.actual_arrival, o.ValidFrom, o.ValidTo
FROM trip_order FOR SYSTEM_TIME BETWEEN @t0 AND @t2 AS o
JOIN order_status AS os ON os.order_status_id = o.order_status_id
WHERE o.order_id IN (10, 12)
ORDER BY o.order_id, o.ValidFrom;

SELECT fc.fuel_card_id, fc.card_number, fc.fuel_limit, fc.ValidFrom, fc.ValidTo
FROM fuel_card FOR SYSTEM_TIME CONTAINED IN (@t0, @t2) AS fc
ORDER BY fc.fuel_card_id;

SELECT fc.fuel_card_id, fc.card_number, fc.fuel_operator, fc.ValidTo AS deleted_at
FROM fuel_card FOR SYSTEM_TIME ALL AS fc
WHERE fc.fuel_card_id NOT IN (SELECT fuel_card_id FROM fuel_card);

SELECT o.order_id, v.plate_number, vs.name AS vehicle_status,
e.last_name + N' ' + e.first_name AS driver, es.name AS driver_status
FROM trip_order FOR SYSTEM_TIME AS OF @t0 AS o
JOIN vehicle FOR SYSTEM_TIME AS OF @t0 AS v ON v.vehicle_id = o.vehicle_id
JOIN vehicle_status AS vs ON vs.vehicle_status_id = v.vehicle_status_id
JOIN employee FOR SYSTEM_TIME AS OF @t0 AS e ON e.employee_id = o.driver_id
JOIN employee_status AS es ON es.employee_status_id = e.employee_status_id
WHERE o.order_status_id IN (1, 2)
ORDER BY o.order_id;
GO
