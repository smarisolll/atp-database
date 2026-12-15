USE ATP;
GO
SET NOCOUNT ON;
GO

DROP INDEX IF EXISTS IX_trip_order_vehicle_date ON dbo.trip_order;
DROP INDEX IF EXISTS IX_trip_order_date         ON dbo.trip_order;
DROP INDEX IF EXISTS IX_trip_order_driver_date  ON dbo.trip_order;
DROP INDEX IF EXISTS IX_trip_order_client_date  ON dbo.trip_order;
GO

IF OBJECT_ID('dbo.index_benchmark_meta') IS NOT NULL DROP TABLE dbo.index_benchmark_meta;
CREATE TABLE dbo.index_benchmark_meta (first_test_order_id INT NOT NULL);
INSERT INTO dbo.index_benchmark_meta (first_test_order_id)
SELECT ISNULL(MAX(order_id), 0) + 1 FROM dbo.trip_order;
GO

IF OBJECT_ID('tempdb..#gen') IS NOT NULL DROP TABLE #gen;

WITH n AS (
    SELECT TOP (100000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
)
SELECT i,
       1 + ABS(CHECKSUM(NEWID())) % 10 AS client_id,
       1 + ABS(CHECKSUM(NEWID())) % 10 AS vehicle_id,
       1 + ABS(CHECKSUM(NEWID())) % 7  AS driver_id,
       ABS(CHECKSUM(NEWID())) % 12     AS from_idx,
       1 + ABS(CHECKSUM(NEWID())) % 11 AS shift_idx,
       10 + ABS(CHECKSUM(NEWID())) % 390 AS distance_km,
       DATEADD(MINUTE, ABS(CHECKSUM(NEWID())) % 1578240,
               CAST('2024-01-01' AS DATETIME)) AS planned_departure,
       ABS(CHECKSUM(NEWID())) % 100    AS r_status,
       ABS(CHECKSUM(NEWID())) % 21     AS r_delay,
       ABS(CHECKSUM(NEWID())) % 41     AS r_price,
       ABS(CHECKSUM(NEWID())) % 15     AS r_fuel
INTO #gen
FROM n;

DECLARE @city TABLE (idx INT PRIMARY KEY, name NVARCHAR(200));
INSERT INTO @city (idx, name) VALUES
(0, N'м. Івано-Франківськ'), (1, N'м. Калуш'), (2, N'м. Коломия'), (3, N'м. Долина'),
(4, N'м. Надвірна'), (5, N'м. Галич'), (6, N'м. Бурштин'), (7, N'м. Яремче'),
(8, N'м. Косів'), (9, N'м. Рогатин'), (10, N'м. Тисмениця'), (11, N'смт Верховина');

INSERT INTO dbo.trip_order
    (client_id, vehicle_id, driver_id, departure_point, destination_point,
     distance_km, fuel_norm, estimated_time,
     planned_departure, actual_departure, planned_arrival, actual_arrival,
     cargo_type, passenger_count, price, order_status_id)
SELECT g.client_id, g.vehicle_id, g.driver_id, cf.name, ct.name,
       g.distance_km,
       CAST(g.distance_km * 0.30 AS DECIMAL(8,2)),
       NULL,
       g.planned_departure,
       CASE WHEN g.planned_departure < '2026-12-15' AND g.r_status >= 4
            THEN DATEADD(MINUTE, g.r_delay, g.planned_departure) END,
       DATEADD(MINUTE, g.distance_km * 1.2 + 15, g.planned_departure),
       CASE WHEN g.planned_departure < '2026-12-15' AND g.r_status >= 4
            THEN DATEADD(MINUTE, g.distance_km * 1.2 + 15 + g.r_delay * 2, g.planned_departure) END,
       CASE WHEN v.vehicle_type_id = 1 THEN N'Тестовий вантаж' END,
       CASE WHEN v.vehicle_type_id = 2 THEN 1 + g.i % v.passenger_seats END,
       CAST(g.distance_km * (40 + g.r_price) AS DECIMAL(12,2)),
       CASE WHEN g.planned_departure >= '2026-12-15' THEN 1
            WHEN g.r_status < 4 THEN 4
            ELSE 3 END
FROM #gen AS g
JOIN dbo.vehicle AS v ON v.vehicle_id = g.vehicle_id
JOIN @city AS cf ON cf.idx = g.from_idx
JOIN @city AS ct ON ct.idx = (g.from_idx + g.shift_idx) % 12;

INSERT INTO dbo.waybill
    (order_id, odometer_departure, odometer_return, fuel_planned, fuel_actual,
     medical_check, technical_check)
SELECT o.order_id,
       100000 + o.order_id,
       100000 + o.order_id + CAST(o.distance_km AS INT),
       o.fuel_norm,
       CAST(o.fuel_norm * (0.93 + (o.order_id % 15) / 100.0) AS DECIMAL(8,2)),
       1, 1
FROM dbo.trip_order AS o
WHERE o.order_id >= (SELECT first_test_order_id FROM dbo.index_benchmark_meta)
  AND o.order_status_id = 3;

UPDATE STATISTICS dbo.trip_order WITH FULLSCAN;
UPDATE STATISTICS dbo.waybill WITH FULLSCAN;

SELECT (SELECT COUNT(*) FROM dbo.trip_order) AS trip_order_rows,
       (SELECT COUNT(*) FROM dbo.waybill)    AS waybill_rows;
GO

IF OBJECT_ID('dbo.index_benchmark') IS NOT NULL DROP TABLE dbo.index_benchmark;
CREATE TABLE dbo.index_benchmark (
    query_no   INT           NOT NULL,
    query_name NVARCHAR(100) NOT NULL,
    phase      NVARCHAR(10)  NOT NULL,
    runs       INT           NOT NULL,
    avg_ms     DECIMAL(12,3) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE dbo.sp_IndexBenchmark
    @phase NVARCHAR(10),
    @runs  INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @i INT, @t0 DATETIME2(7), @ms DECIMAL(12,3);

    CREATE TABLE #q1 (order_id INT, planned_departure DATETIME, destination_point NVARCHAR(200), fuel_actual DECIMAL(8,2));
    CREATE TABLE #q2 (company_name NVARCHAR(150), trips INT, total DECIMAL(14,2));
    CREATE TABLE #q3 (order_id INT, planned_departure DATETIME, distance_km DECIMAL(8,1), order_status_id INT);
    CREATE TABLE #q4 (order_id INT, planned_departure DATETIME, price DECIMAL(12,2), status NVARCHAR(30));

    SET @i = -1;
    WHILE @i < @runs
    BEGIN
        IF @i = 0 SET @t0 = SYSDATETIME();
        TRUNCATE TABLE #q1;
        INSERT INTO #q1
        SELECT o.order_id, o.planned_departure, o.destination_point, w.fuel_actual
        FROM dbo.trip_order AS o
        LEFT JOIN dbo.waybill AS w ON w.order_id = o.order_id
        WHERE o.vehicle_id = 1
          AND o.planned_departure >= '2026-09-01'
          AND o.planned_departure <  '2026-11-01'
        ORDER BY o.planned_departure;
        SET @i += 1;
    END
    SET @ms = DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0 / @runs;
    INSERT INTO dbo.index_benchmark VALUES (1, N'Рейси автомобіля за два місяці', @phase, @runs, @ms);

    SET @i = -1;
    WHILE @i < @runs
    BEGIN
        IF @i = 0 SET @t0 = SYSDATETIME();
        TRUNCATE TABLE #q2;
        INSERT INTO #q2
        SELECT c.company_name, COUNT(o.order_id) AS trips, SUM(o.price) AS total
        FROM dbo.trip_order AS o
        JOIN dbo.client AS c ON c.client_id = o.client_id
        JOIN dbo.order_status AS os ON os.order_status_id = o.order_status_id
        WHERE o.planned_departure >= '2026-09-01'
          AND o.planned_departure <  '2026-10-01'
          AND os.name = N'виконано'
        GROUP BY c.company_name
        ORDER BY total DESC;
        SET @i += 1;
    END
    SET @ms = DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0 / @runs;
    INSERT INTO dbo.index_benchmark VALUES (2, N'Місячний звіт про виручку за клієнтами', @phase, @runs, @ms);

    SET @i = -1;
    WHILE @i < @runs
    BEGIN
        IF @i = 0 SET @t0 = SYSDATETIME();
        TRUNCATE TABLE #q3;
        INSERT INTO #q3
        SELECT o.order_id, o.planned_departure, o.distance_km, o.order_status_id
        FROM dbo.trip_order AS o
        WHERE o.driver_id = 3
          AND o.planned_departure >= '2026-07-01'
          AND o.planned_departure <  '2026-10-01'
        ORDER BY o.planned_departure;
        SET @i += 1;
    END
    SET @ms = DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0 / @runs;
    INSERT INTO dbo.index_benchmark VALUES (3, N'Навантаження водія за квартал', @phase, @runs, @ms);

    SET @i = -1;
    WHILE @i < @runs
    BEGIN
        IF @i = 0 SET @t0 = SYSDATETIME();
        TRUNCATE TABLE #q4;
        INSERT INTO #q4
        SELECT TOP (50) o.order_id, o.planned_departure, o.price, os.name
        FROM dbo.trip_order AS o
        JOIN dbo.order_status AS os ON os.order_status_id = o.order_status_id
        WHERE o.client_id = 5
        ORDER BY o.planned_departure DESC;
        SET @i += 1;
    END
    SET @ms = DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0 / @runs;
    INSERT INTO dbo.index_benchmark VALUES (4, N'Останні 50 замовлень клієнта', @phase, @runs, @ms);
END
GO

DBCC FREEPROCCACHE WITH NO_INFOMSGS;
EXEC dbo.sp_IndexBenchmark @phase = N'before', @runs = 20;
GO

CREATE NONCLUSTERED INDEX IX_trip_order_vehicle_date
    ON dbo.trip_order (vehicle_id, planned_departure)
    INCLUDE (destination_point);

CREATE NONCLUSTERED INDEX IX_trip_order_date
    ON dbo.trip_order (planned_departure)
    INCLUDE (client_id, order_status_id, price);

CREATE NONCLUSTERED INDEX IX_trip_order_driver_date
    ON dbo.trip_order (driver_id, planned_departure)
    INCLUDE (distance_km, order_status_id);

CREATE NONCLUSTERED INDEX IX_trip_order_client_date
    ON dbo.trip_order (client_id, planned_departure)
    INCLUDE (price, order_status_id);

UPDATE STATISTICS dbo.trip_order WITH FULLSCAN;
GO

DBCC FREEPROCCACHE WITH NO_INFOMSGS;
EXEC dbo.sp_IndexBenchmark @phase = N'after', @runs = 20;
GO

SELECT b.query_no                                  AS [№],
       b.query_name                                AS [Тестовий запит],
       CAST(b.avg_ms AS DECIMAL(10,2))             AS [До індексації, мс],
       CAST(a.avg_ms AS DECIMAL(10,2))             AS [Після індексації, мс],
       CAST(b.avg_ms / NULLIF(a.avg_ms, 0) AS DECIMAL(10,1)) AS [Прискорення, разів]
FROM dbo.index_benchmark AS b
JOIN dbo.index_benchmark AS a ON a.query_no = b.query_no AND a.phase = N'after'
WHERE b.phase = N'before'
ORDER BY b.query_no;
GO

SET STATISTICS IO, TIME ON;

SELECT o.order_id, o.planned_departure, o.destination_point, w.fuel_actual
FROM dbo.trip_order AS o
LEFT JOIN dbo.waybill AS w ON w.order_id = o.order_id
WHERE o.vehicle_id = 1
  AND o.planned_departure >= '2026-09-01'
  AND o.planned_departure <  '2026-11-01'
ORDER BY o.planned_departure;

SELECT c.company_name, COUNT(o.order_id) AS trips, SUM(o.price) AS total
FROM dbo.trip_order AS o
JOIN dbo.client AS c ON c.client_id = o.client_id
JOIN dbo.order_status AS os ON os.order_status_id = o.order_status_id
WHERE o.planned_departure >= '2026-09-01'
  AND o.planned_departure <  '2026-10-01'
  AND os.name = N'виконано'
GROUP BY c.company_name
ORDER BY total DESC;

SET STATISTICS IO, TIME OFF;
GO
