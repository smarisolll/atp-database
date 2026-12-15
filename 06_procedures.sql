USE ATP;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GetVehicles
    @VehicleID INT = NULL,
    @Search NVARCHAR(50) = NULL,
    @VehicleTypeID INT = NULL,
    @VehicleStatusID INT = NULL,
    @PageSize INT = 5,
    @PageNumber INT = 1,
    @SortColumn VARCHAR(128) = 'vehicle_id',
    @SortDirection BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @VehicleID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM vehicle WHERE vehicle_id = @VehicleID)
    BEGIN
        PRINT N'Incorrect value of @VehicleID: такої машини немає';
        RETURN;
    END

    IF @VehicleTypeID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM vehicle_type WHERE vehicle_type_id = @VehicleTypeID)
    BEGIN
        PRINT N'Incorrect value of @VehicleTypeID: такого типу немає';
        RETURN;
    END

    IF @VehicleStatusID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM vehicle_status WHERE vehicle_status_id = @VehicleStatusID)
    BEGIN
        PRINT N'Incorrect value of @VehicleStatusID: такого статусу немає';
        RETURN;
    END

    IF @PageSize IS NULL OR @PageSize NOT BETWEEN 1 AND 100
    BEGIN
        PRINT N'Incorrect value of @PageSize: має бути від 1 до 100';
        RETURN;
    END

    IF @PageNumber IS NULL OR @PageNumber < 1
    BEGIN
        PRINT N'Incorrect value of @PageNumber: має бути не менше 1';
        RETURN;
    END

    IF @SortColumn IS NULL
    OR @SortColumn NOT IN ('vehicle_id', 'plate_number', 'vehicle', 'manufacture_year', 'mileage')
    BEGIN
        PRINT N'Incorrect value of @SortColumn: дозволено vehicle_id, plate_number, vehicle, manufacture_year, mileage';
        RETURN;
    END

    IF LTRIM(RTRIM(@Search)) = N''
        SET @Search = NULL;

    SELECT v.vehicle_id, v.plate_number, b.name + N' ' + md.name AS vehicle,
    vt.name AS vehicle_type, vs.name AS vehicle_status, v.manufacture_year, v.mileage,
    COUNT(*) OVER () AS total_rows
    FROM vehicle AS v
    JOIN model AS md ON md.model_id = v.model_id
    JOIN brand AS b ON b.brand_id = md.brand_id
    JOIN vehicle_type AS vt ON vt.vehicle_type_id = v.vehicle_type_id
    JOIN vehicle_status AS vs ON vs.vehicle_status_id = v.vehicle_status_id
    WHERE (v.vehicle_id = @VehicleID OR @VehicleID IS NULL)
    AND (v.plate_number LIKE N'%' + @Search + N'%'
      OR b.name LIKE N'%' + @Search + N'%'
      OR md.name LIKE N'%' + @Search + N'%'
      OR @Search IS NULL)
    AND (v.vehicle_type_id = @VehicleTypeID OR @VehicleTypeID IS NULL)
    AND (v.vehicle_status_id = @VehicleStatusID OR @VehicleStatusID IS NULL)
    ORDER BY
    CASE
    WHEN @SortDirection = 0 THEN
        CASE @SortColumn
            WHEN 'vehicle_id'       THEN RIGHT(REPLICATE(N'0', 10) + CAST(v.vehicle_id AS NVARCHAR(10)), 10)
            WHEN 'plate_number'     THEN v.plate_number
            WHEN 'vehicle'          THEN b.name + N' ' + md.name
            WHEN 'manufacture_year' THEN CAST(v.manufacture_year AS NVARCHAR(4))
            WHEN 'mileage'          THEN RIGHT(REPLICATE(N'0', 10) + CAST(v.mileage AS NVARCHAR(10)), 10)
        END
    END ASC,
    CASE
    WHEN @SortDirection = 1 THEN
        CASE @SortColumn
            WHEN 'vehicle_id'       THEN RIGHT(REPLICATE(N'0', 10) + CAST(v.vehicle_id AS NVARCHAR(10)), 10)
            WHEN 'plate_number'     THEN v.plate_number
            WHEN 'vehicle'          THEN b.name + N' ' + md.name
            WHEN 'manufacture_year' THEN CAST(v.manufacture_year AS NVARCHAR(4))
            WHEN 'mileage'          THEN RIGHT(REPLICATE(N'0', 10) + CAST(v.mileage AS NVARCHAR(10)), 10)
        END
    END DESC,
    v.vehicle_id
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_GetEmployees
    @EmployeeID INT = NULL,
    @Name NVARCHAR(50) = NULL,
    @JobPositionID INT = NULL,
    @EmployeeStatusID INT = NULL,
    @MinExperience INT = NULL,
    @PageSize INT = 5,
    @PageNumber INT = 1,
    @SortColumn VARCHAR(128) = 'employee_id',
    @SortDirection BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @EmployeeID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM employee WHERE employee_id = @EmployeeID)
    BEGIN
        PRINT N'Incorrect value of @EmployeeID: такого працівника немає';
        RETURN;
    END

    IF @JobPositionID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM job_position WHERE job_position_id = @JobPositionID)
    BEGIN
        PRINT N'Incorrect value of @JobPositionID: такої посади немає';
        RETURN;
    END

    IF @EmployeeStatusID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM employee_status WHERE employee_status_id = @EmployeeStatusID)
    BEGIN
        PRINT N'Incorrect value of @EmployeeStatusID: такого статусу немає';
        RETURN;
    END

    IF @MinExperience IS NOT NULL AND @MinExperience < 0
    BEGIN
        PRINT N'Incorrect value of @MinExperience: стаж не може бути від''ємним';
        RETURN;
    END

    IF @PageSize IS NULL OR @PageSize NOT BETWEEN 1 AND 100
    BEGIN
        PRINT N'Incorrect value of @PageSize: має бути від 1 до 100';
        RETURN;
    END

    IF @PageNumber IS NULL OR @PageNumber < 1
    BEGIN
        PRINT N'Incorrect value of @PageNumber: має бути не менше 1';
        RETURN;
    END

    IF @SortColumn IS NULL
    OR @SortColumn NOT IN ('employee_id', 'last_name', 'experience_years', 'hire_date')
    BEGIN
        PRINT N'Incorrect value of @SortColumn: дозволено employee_id, last_name, experience_years, hire_date';
        RETURN;
    END

    IF LTRIM(RTRIM(@Name)) = N''
        SET @Name = NULL;

    SELECT e.employee_id, e.last_name, e.first_name, e.patronymic,
    jp.name AS job_position, es.name AS employee_status,
    e.hire_date, e.experience_years, e.phone,
    COUNT(*) OVER () AS total_rows
    FROM employee AS e
    JOIN job_position AS jp ON jp.job_position_id = e.job_position_id
    JOIN employee_status AS es ON es.employee_status_id = e.employee_status_id
    WHERE (e.employee_id = @EmployeeID OR @EmployeeID IS NULL)
    AND (e.last_name LIKE @Name + N'%'
      OR e.first_name LIKE @Name + N'%'
      OR @Name IS NULL)
    AND (e.job_position_id = @JobPositionID OR @JobPositionID IS NULL)
    AND (e.employee_status_id = @EmployeeStatusID OR @EmployeeStatusID IS NULL)
    AND (e.experience_years >= @MinExperience OR @MinExperience IS NULL)
    ORDER BY
    CASE
    WHEN @SortDirection = 0 THEN
        CASE @SortColumn
            WHEN 'employee_id'      THEN RIGHT(REPLICATE(N'0', 10) + CAST(e.employee_id AS NVARCHAR(10)), 10)
            WHEN 'last_name'        THEN e.last_name + N' ' + e.first_name
            WHEN 'experience_years' THEN RIGHT(REPLICATE(N'0', 3) + CAST(ISNULL(e.experience_years, 0) AS NVARCHAR(3)), 3)
            WHEN 'hire_date'        THEN CONVERT(NVARCHAR(10), e.hire_date, 120)
        END
    END ASC,
    CASE
    WHEN @SortDirection = 1 THEN
        CASE @SortColumn
            WHEN 'employee_id'      THEN RIGHT(REPLICATE(N'0', 10) + CAST(e.employee_id AS NVARCHAR(10)), 10)
            WHEN 'last_name'        THEN e.last_name + N' ' + e.first_name
            WHEN 'experience_years' THEN RIGHT(REPLICATE(N'0', 3) + CAST(ISNULL(e.experience_years, 0) AS NVARCHAR(3)), 3)
            WHEN 'hire_date'        THEN CONVERT(NVARCHAR(10), e.hire_date, 120)
        END
    END DESC,
    e.employee_id
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_GetOrders
    @ClientID INT = NULL,
    @DriverID INT = NULL,
    @OrderStatusID INT = NULL,
    @DateFrom DATE = NULL,
    @DateTo DATE = NULL,
    @MinPrice DECIMAL(12,2) = NULL,
    @MaxPrice DECIMAL(12,2) = NULL,
    @PageSize INT = 5,
    @PageNumber INT = 1,
    @SortColumn VARCHAR(128) = 'planned_departure',
    @SortDirection BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @ClientID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM client WHERE client_id = @ClientID)
    BEGIN
        PRINT N'Incorrect value of @ClientID: такого клієнта немає';
        RETURN;
    END

    IF @DriverID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM employee WHERE employee_id = @DriverID AND job_position_id = 1)
    BEGIN
        PRINT N'Incorrect value of @DriverID: такого водія немає';
        RETURN;
    END

    IF @OrderStatusID IS NOT NULL
    AND NOT EXISTS (SELECT * FROM order_status WHERE order_status_id = @OrderStatusID)
    BEGIN
        PRINT N'Incorrect value of @OrderStatusID: такого статусу немає';
        RETURN;
    END

    IF @DateFrom IS NOT NULL AND @DateTo IS NOT NULL AND @DateFrom > @DateTo
    BEGIN
        PRINT N'Incorrect value of @DateFrom / @DateTo: початкова дата пізніша за кінцеву';
        RETURN;
    END

    IF (@MinPrice IS NOT NULL AND @MinPrice < 0) OR (@MaxPrice IS NOT NULL AND @MaxPrice < 0)
    BEGIN
        PRINT N'Incorrect value of @MinPrice / @MaxPrice: ціна не може бути від''ємною';
        RETURN;
    END

    IF @MinPrice IS NOT NULL AND @MaxPrice IS NOT NULL AND @MinPrice > @MaxPrice
    BEGIN
        PRINT N'Incorrect value of @MinPrice / @MaxPrice: мінімальна ціна більша за максимальну';
        RETURN;
    END

    IF @PageSize IS NULL OR @PageSize NOT BETWEEN 1 AND 100
    BEGIN
        PRINT N'Incorrect value of @PageSize: має бути від 1 до 100';
        RETURN;
    END

    IF @PageNumber IS NULL OR @PageNumber < 1
    BEGIN
        PRINT N'Incorrect value of @PageNumber: має бути не менше 1';
        RETURN;
    END

    IF @SortColumn IS NULL
    OR @SortColumn NOT IN ('order_id', 'planned_departure', 'price', 'distance_km', 'client')
    BEGIN
        PRINT N'Incorrect value of @SortColumn: дозволено order_id, planned_departure, price, distance_km, client';
        RETURN;
    END

    SELECT o.order_id, ISNULL(c.company_name, c.last_name + N' ' + c.first_name) AS client,
    o.departure_point + N' → ' + o.destination_point AS route,
    e.last_name + N' ' + e.first_name AS driver,
    o.planned_departure, o.distance_km, o.price, os.name AS order_status,
    COUNT(*) OVER () AS total_rows
    FROM trip_order AS o
    JOIN client AS c ON c.client_id = o.client_id
    JOIN employee AS e ON e.employee_id = o.driver_id
    JOIN order_status AS os ON os.order_status_id = o.order_status_id
    WHERE (o.client_id = @ClientID OR @ClientID IS NULL)
    AND (o.driver_id = @DriverID OR @DriverID IS NULL)
    AND (o.order_status_id = @OrderStatusID OR @OrderStatusID IS NULL)
    AND (o.planned_departure >= @DateFrom OR @DateFrom IS NULL)
    AND (o.planned_departure < DATEADD(DAY, 1, @DateTo) OR @DateTo IS NULL)
    AND (o.price >= @MinPrice OR @MinPrice IS NULL)
    AND (o.price <= @MaxPrice OR @MaxPrice IS NULL)
    ORDER BY
    CASE
    WHEN @SortDirection = 0 THEN
        CASE @SortColumn
            WHEN 'order_id'          THEN RIGHT(REPLICATE(N'0', 10) + CAST(o.order_id AS NVARCHAR(10)), 10)
            WHEN 'planned_departure' THEN CONVERT(NVARCHAR(19), o.planned_departure, 120)
            WHEN 'price'             THEN RIGHT(REPLICATE(N'0', 15) + CAST(o.price AS NVARCHAR(15)), 15)
            WHEN 'distance_km'       THEN RIGHT(REPLICATE(N'0', 10) + CAST(o.distance_km AS NVARCHAR(10)), 10)
            WHEN 'client'            THEN ISNULL(c.company_name, c.last_name + N' ' + c.first_name)
        END
    END ASC,
    CASE
    WHEN @SortDirection = 1 THEN
        CASE @SortColumn
            WHEN 'order_id'          THEN RIGHT(REPLICATE(N'0', 10) + CAST(o.order_id AS NVARCHAR(10)), 10)
            WHEN 'planned_departure' THEN CONVERT(NVARCHAR(19), o.planned_departure, 120)
            WHEN 'price'             THEN RIGHT(REPLICATE(N'0', 15) + CAST(o.price AS NVARCHAR(15)), 15)
            WHEN 'distance_km'       THEN RIGHT(REPLICATE(N'0', 10) + CAST(o.distance_km AS NVARCHAR(10)), 10)
            WHEN 'client'            THEN ISNULL(c.company_name, c.last_name + N' ' + c.first_name)
        END
    END DESC,
    o.order_id
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

EXEC dbo.sp_GetVehicles;

EXEC dbo.sp_GetVehicles @PageNumber = 2;

EXEC dbo.sp_GetVehicles @VehicleTypeID = 2, @SortColumn = 'mileage', @SortDirection = 1;

EXEC dbo.sp_GetVehicles @Search = N'MAN';

EXEC dbo.sp_GetVehicles @VehicleStatusID = 1, @SortColumn = 'manufacture_year', @PageSize = 10;

EXEC dbo.sp_GetVehicles @VehicleID = 99;

EXEC dbo.sp_GetVehicles @SortColumn = 'color';

EXEC dbo.sp_GetEmployees @JobPositionID = 1, @SortColumn = 'experience_years', @SortDirection = 1, @PageSize = 10;

EXEC dbo.sp_GetEmployees @Name = N'Іва';

EXEC dbo.sp_GetEmployees @MinExperience = 10, @SortColumn = 'last_name';

EXEC dbo.sp_GetEmployees @PageSize = 3, @PageNumber = 2, @SortColumn = 'hire_date';

EXEC dbo.sp_GetEmployees @EmployeeStatusID = 9;

EXEC dbo.sp_GetEmployees @PageSize = 0;

EXEC dbo.sp_GetOrders @OrderStatusID = 3, @SortColumn = 'price', @SortDirection = 1, @PageSize = 10;

EXEC dbo.sp_GetOrders @DateFrom = '2026-10-01', @DateTo = '2026-10-31', @PageSize = 3, @PageNumber = 1;

EXEC dbo.sp_GetOrders @DateFrom = '2026-10-01', @DateTo = '2026-10-31', @PageSize = 3, @PageNumber = 2;

EXEC dbo.sp_GetOrders @MinPrice = 5000, @SortColumn = 'client';

EXEC dbo.sp_GetOrders @DriverID = 5;

EXEC dbo.sp_GetOrders @DateFrom = '2026-10-31', @DateTo = '2026-10-01';

EXEC dbo.sp_GetOrders @ClientID = 50;

EXEC dbo.sp_GetOrders @MinPrice = -10;

EXEC dbo.sp_GetOrders @DriverID = 8;
GO

USE ATP;
GO

CREATE OR ALTER PROCEDURE dbo.sp_SetClient
    @id INT = NULL OUTPUT,
    @client_type_id INT = NULL,
    @company_name NVARCHAR(150) = NULL,
    @last_name NVARCHAR(50) = NULL,
    @first_name NVARCHAR(50) = NULL,
    @patronymic NVARCHAR(50) = NULL,
    @tax_code VARCHAR(10) = NULL,
    @phone CHAR(13) = NULL,
    @email NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @client_type_id IS NOT NULL
        AND NOT EXISTS (SELECT * FROM client_type WHERE client_type_id = @client_type_id)
            THROW 50001, N'Incorrect value of @client_type_id: такого типу клієнта немає', 1;

        IF @id IS NULL
        BEGIN
            IF @client_type_id IS NULL OR @last_name IS NULL OR @first_name IS NULL
            OR @tax_code IS NULL OR @phone IS NULL
                THROW 50002, N'Для нового клієнта обов''язкові: @client_type_id, @last_name, @first_name, @tax_code, @phone', 1;

            IF EXISTS (SELECT * FROM client WHERE tax_code = @tax_code)
                THROW 50003, N'Клієнт з таким ІПН / ЄДРПОУ вже існує', 1;

            INSERT INTO client (client_type_id, company_name, last_name, first_name, patronymic, tax_code, phone, email)
            VALUES (@client_type_id, @company_name, @last_name, @first_name, @patronymic, @tax_code, @phone, @email);

            SET @id = SCOPE_IDENTITY();
            PRINT N'Додано клієнта з id = ' + CAST(@id AS NVARCHAR(10));
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT * FROM client WHERE client_id = @id)
                THROW 50004, N'Incorrect value of @id: такого клієнта немає', 1;

            IF @tax_code IS NOT NULL
            AND EXISTS (SELECT * FROM client WHERE tax_code = @tax_code AND client_id <> @id)
                THROW 50003, N'Клієнт з таким ІПН / ЄДРПОУ вже існує', 1;

            UPDATE client
            SET client_type_id = ISNULL(@client_type_id, client_type_id),
                company_name   = ISNULL(@company_name,   company_name),
                last_name      = ISNULL(@last_name,      last_name),
                first_name     = ISNULL(@first_name,     first_name),
                patronymic     = ISNULL(@patronymic,     patronymic),
                tax_code       = ISNULL(@tax_code,       tax_code),
                phone          = ISNULL(@phone,          phone),
                email          = ISNULL(@email,          email)
            WHERE client_id = @id;

            PRINT N'Оновлено клієнта з id = ' + CAST(@id AS NVARCHAR(10));
        END
    END TRY
    BEGIN CATCH
        PRINT N'Помилка: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_CreateOrder
    @order_id INT = NULL OUTPUT,
    @client_id INT,
    @vehicle_id INT,
    @driver_id INT,
    @departure_point NVARCHAR(200),
    @destination_point NVARCHAR(200),
    @distance_km DECIMAL(8,1),
    @fuel_norm DECIMAL(8,2),
    @planned_departure DATETIME,
    @planned_arrival DATETIME,
    @price DECIMAL(12,2),
    @cargo_type NVARCHAR(100) = NULL,
    @passenger_count INT = NULL,
    @estimated_time NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @vehicle_type_id INT, @vehicle_status_id INT, @payload DECIMAL(6,2), @seats INT;
        DECLARE @job_position_id INT, @employee_status_id INT;

        IF NOT EXISTS (SELECT * FROM client WHERE client_id = @client_id)
            THROW 50011, N'Incorrect value of @client_id: такого клієнта немає', 1;

        IF @planned_arrival <= @planned_departure
            THROW 50010, N'Планове прибуття має бути пізніше за плановий виїзд', 1;

        IF @distance_km <= 0 OR @price < 0
            THROW 50020, N'Відстань має бути більша за 0, а ціна не від''ємна', 1;

        SELECT @vehicle_type_id = vehicle_type_id, @vehicle_status_id = vehicle_status_id,
               @payload = payload_capacity, @seats = passenger_seats
        FROM vehicle WHERE vehicle_id = @vehicle_id;

        IF @vehicle_type_id IS NULL
            THROW 50012, N'Incorrect value of @vehicle_id: такої машини немає', 1;

        IF @vehicle_status_id IN (3, 4)
            THROW 50013, N'Машина в ремонті або списана, її не можна призначити на рейс', 1;

        SELECT @job_position_id = job_position_id, @employee_status_id = employee_status_id
        FROM employee WHERE employee_id = @driver_id;

        IF @job_position_id IS NULL OR @job_position_id <> 1
            THROW 50014, N'Incorrect value of @driver_id: такого водія немає', 1;

        IF @employee_status_id IN (3, 4)
            THROW 50015, N'Водій у відпустці або на лікарняному', 1;

        IF @vehicle_type_id = 1 AND @payload > 3.5
        AND NOT EXISTS (SELECT * FROM employee_license_category AS elc
                        JOIN license_category AS lc ON lc.license_category_id = elc.license_category_id
                        WHERE elc.employee_id = @driver_id AND lc.name IN (N'C1', N'C', N'C1E', N'CE'))
            THROW 50016, N'У водія немає категорії C для вантажної машини', 1;

        IF @vehicle_type_id = 2 AND @seats > 8
        AND NOT EXISTS (SELECT * FROM employee_license_category AS elc
                        JOIN license_category AS lc ON lc.license_category_id = elc.license_category_id
                        WHERE elc.employee_id = @driver_id AND lc.name IN (N'D1', N'D', N'D1E', N'DE'))
            THROW 50017, N'У водія немає категорії D для пасажирської машини', 1;

        IF @vehicle_type_id = 2 AND (@passenger_count IS NULL OR @passenger_count > @seats)
            THROW 50018, N'Кількість пасажирів не вказана або більша за кількість місць', 1;

        IF @vehicle_type_id = 1 AND @cargo_type IS NULL
            THROW 50019, N'Для вантажного рейсу треба вказати @cargo_type', 1;

        INSERT INTO trip_order (client_id, vehicle_id, driver_id, departure_point, destination_point,
            distance_km, fuel_norm, estimated_time, planned_departure, planned_arrival,
            cargo_type, passenger_count, price, order_status_id)
        VALUES (@client_id, @vehicle_id, @driver_id, @departure_point, @destination_point,
            @distance_km, @fuel_norm, @estimated_time, @planned_departure, @planned_arrival,
            @cargo_type, @passenger_count, @price, 1);

        SET @order_id = SCOPE_IDENTITY();
        PRINT N'Створено замовлення № ' + CAST(@order_id AS NVARCHAR(10));
    END TRY
    BEGIN CATCH
        PRINT N'Помилка: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_StartTrip
    @order_id INT,
    @odometer_departure INT,
    @medical_check BIT,
    @technical_check BIT,
    @fuel_planned DECIMAL(8,2) = NULL,
    @actual_departure DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @status INT, @vehicle_id INT, @driver_id INT, @mileage INT;

        SELECT @status = order_status_id, @vehicle_id = vehicle_id, @driver_id = driver_id
        FROM trip_order WHERE order_id = @order_id;

        IF @status IS NULL
            THROW 50021, N'Incorrect value of @order_id: такого замовлення немає', 1;

        IF @status <> 1
            THROW 50022, N'Рейс можна почати тільки для замовлення зі статусом «створено»', 1;

        IF @medical_check = 0
            THROW 50023, N'Водій не пройшов медогляд, виїзд заборонено', 1;

        IF @technical_check = 0
            THROW 50024, N'Машина не пройшла техогляд, виїзд заборонено', 1;

        IF EXISTS (SELECT * FROM vehicle WHERE vehicle_id = @vehicle_id AND vehicle_status_id <> 1)
            THROW 50025, N'Машина зараз не на базі', 1;

        IF EXISTS (SELECT * FROM employee WHERE employee_id = @driver_id AND employee_status_id <> 1)
            THROW 50026, N'Водій зараз не на зміні', 1;

        SELECT @mileage = mileage FROM vehicle WHERE vehicle_id = @vehicle_id;

        IF @odometer_departure < @mileage
            THROW 50027, N'Показник одометра менший за пробіг машини', 1;

        BEGIN TRANSACTION;

        UPDATE trip_order
        SET order_status_id = 2,
            actual_departure = ISNULL(@actual_departure, planned_departure)
        WHERE order_id = @order_id;

        INSERT INTO waybill (order_id, odometer_departure, fuel_planned, medical_check, technical_check)
        SELECT @order_id, @odometer_departure, ISNULL(@fuel_planned, fuel_norm), @medical_check, @technical_check
        FROM trip_order WHERE order_id = @order_id;

        UPDATE vehicle SET vehicle_status_id = 2 WHERE vehicle_id = @vehicle_id;

        UPDATE employee SET employee_status_id = 2 WHERE employee_id = @driver_id;

        COMMIT TRANSACTION;
        PRINT N'Рейс за замовленням № ' + CAST(@order_id AS NVARCHAR(10)) + N' розпочато';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        PRINT N'Помилка: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_FinishTrip
    @order_id INT,
    @odometer_return INT,
    @fuel_actual DECIMAL(8,2),
    @actual_arrival DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @status INT, @vehicle_id INT, @driver_id INT, @odometer_departure INT;

        SELECT @status = order_status_id, @vehicle_id = vehicle_id, @driver_id = driver_id
        FROM trip_order WHERE order_id = @order_id;

        IF @status IS NULL
            THROW 50031, N'Incorrect value of @order_id: такого замовлення немає', 1;

        IF @status <> 2
            THROW 50032, N'Завершити можна тільки замовлення зі статусом «в дорозі»', 1;

        SELECT @odometer_departure = odometer_departure FROM waybill WHERE order_id = @order_id;

        IF @odometer_departure IS NULL
            THROW 50033, N'Для цього замовлення немає подорожнього листа', 1;

        IF @odometer_return IS NULL OR @odometer_return < @odometer_departure
            THROW 50034, N'Одометр при поверненні менший, ніж при виїзді', 1;

        IF @fuel_actual IS NULL OR @fuel_actual < 0
            THROW 50035, N'Фактичне пальне не вказане або від''ємне', 1;

        BEGIN TRANSACTION;

        UPDATE trip_order
        SET order_status_id = 3,
            actual_arrival = ISNULL(@actual_arrival, planned_arrival)
        WHERE order_id = @order_id;

        UPDATE waybill
        SET odometer_return = @odometer_return,
            fuel_actual = @fuel_actual
        WHERE order_id = @order_id;

        UPDATE vehicle
        SET vehicle_status_id = 1,
            mileage = @odometer_return
        WHERE vehicle_id = @vehicle_id;

        UPDATE employee SET employee_status_id = 1 WHERE employee_id = @driver_id;

        COMMIT TRANSACTION;
        PRINT N'Рейс за замовленням № ' + CAST(@order_id AS NVARCHAR(10)) + N' завершено';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        PRINT N'Помилка: ' + ERROR_MESSAGE();
    END CATCH
END
GO

DELETE w FROM waybill AS w
JOIN trip_order AS o ON o.order_id = w.order_id
JOIN client AS c ON c.client_id = o.client_id
WHERE c.tax_code = '45678912';

DELETE o FROM trip_order AS o
JOIN client AS c ON c.client_id = o.client_id
WHERE c.tax_code = '45678912';

DELETE FROM client WHERE tax_code IN ('45678912', '3333333333');

DECLARE @new_client INT;

EXEC dbo.sp_SetClient @id = @new_client OUTPUT,
    @client_type_id = 3, @company_name = N'ТОВ "Тест-Транс"',
    @last_name = N'Ткачук', @first_name = N'Ольга', @patronymic = N'Іванівна',
    @tax_code = '45678912', @phone = '+380501110000', @email = N'office@testtrans.ua';

SELECT * FROM client WHERE client_id = @new_client;

EXEC dbo.sp_SetClient @id = @new_client, @email = N'info@testtrans.ua', @phone = '+380501110001';

SELECT * FROM client WHERE client_id = @new_client;

EXEC dbo.sp_SetClient @id = 999, @email = N'x@x.ua';

EXEC dbo.sp_SetClient @client_type_id = 1, @last_name = N'Петренко';

EXEC dbo.sp_SetClient @client_type_id = 1, @last_name = N'Петренко', @first_name = N'Іван',
    @tax_code = '45678912', @phone = '+380501110002';

EXEC dbo.sp_SetClient @client_type_id = 1, @last_name = N'Петренко', @first_name = N'Іван',
    @tax_code = '3333333333', @phone = '+380501110002', @email = N'petrenko.gmail.com';

EXEC dbo.sp_SetClient @client_type_id = 7, @last_name = N'Петренко', @first_name = N'Іван',
    @tax_code = '3333333333', @phone = '+380501110002';

DECLARE @new_order INT;

EXEC dbo.sp_CreateOrder @order_id = @new_order OUTPUT,
    @client_id = @new_client, @vehicle_id = 1, @driver_id = 1,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Тисмениця',
    @distance_km = 15, @fuel_norm = 5.00,
    @planned_departure = '2026-12-01T08:00:00', @planned_arrival = '2026-12-01T09:00:00',
    @price = 2500.00, @cargo_type = N'Будматеріали, 10 т', @estimated_time = N'00:30';

SELECT * FROM trip_order WHERE order_id = @new_order;

EXEC dbo.sp_CreateOrder @client_id = @new_client, @vehicle_id = 8, @driver_id = 1,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Галич',
    @distance_km = 30, @fuel_norm = 4.00,
    @planned_departure = '2026-12-02T08:00:00', @planned_arrival = '2026-12-02T09:00:00',
    @price = 1500.00, @cargo_type = N'Посилки';

EXEC dbo.sp_CreateOrder @client_id = @new_client, @vehicle_id = 1, @driver_id = 8,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Галич',
    @distance_km = 30, @fuel_norm = 9.00,
    @planned_departure = '2026-12-02T08:00:00', @planned_arrival = '2026-12-02T09:00:00',
    @price = 3000.00, @cargo_type = N'Зерно';

EXEC dbo.sp_CreateOrder @client_id = @new_client, @vehicle_id = 1, @driver_id = 6,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Галич',
    @distance_km = 30, @fuel_norm = 9.00,
    @planned_departure = '2026-12-02T08:00:00', @planned_arrival = '2026-12-02T09:00:00',
    @price = 3000.00, @cargo_type = N'Зерно';

EXEC dbo.sp_CreateOrder @client_id = @new_client, @vehicle_id = 1, @driver_id = 5,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Галич',
    @distance_km = 30, @fuel_norm = 9.00,
    @planned_departure = '2026-12-02T08:00:00', @planned_arrival = '2026-12-02T09:00:00',
    @price = 3000.00, @cargo_type = N'Зерно';

EXEC dbo.sp_CreateOrder @client_id = @new_client, @vehicle_id = 3, @driver_id = 5,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Яремче',
    @distance_km = 60, @fuel_norm = 12.00,
    @planned_departure = '2026-12-03T08:00:00', @planned_arrival = '2026-12-03T09:30:00',
    @price = 4000.00, @passenger_count = 50;

EXEC dbo.sp_CreateOrder @client_id = @new_client, @vehicle_id = 1, @driver_id = 1,
    @departure_point = N'м. Івано-Франківськ', @destination_point = N'м. Галич',
    @distance_km = 30, @fuel_norm = 9.00,
    @planned_departure = '2026-12-02T10:00:00', @planned_arrival = '2026-12-02T08:00:00',
    @price = 3000.00, @cargo_type = N'Зерно';

DECLARE @odo INT = (SELECT mileage FROM vehicle WHERE vehicle_id = 1);

EXEC dbo.sp_StartTrip @order_id = @new_order, @odometer_departure = @odo,
    @medical_check = 1, @technical_check = 0;

EXEC dbo.sp_StartTrip @order_id = @new_order, @odometer_departure = @odo,
    @medical_check = 1, @technical_check = 1;

SELECT o.order_id, os.name AS order_status, o.actual_departure,
w.odometer_departure, w.fuel_planned, vs.name AS vehicle_status, es.name AS driver_status
FROM trip_order AS o
JOIN order_status AS os ON os.order_status_id = o.order_status_id
JOIN waybill AS w ON w.order_id = o.order_id
JOIN vehicle AS v ON v.vehicle_id = o.vehicle_id
JOIN vehicle_status AS vs ON vs.vehicle_status_id = v.vehicle_status_id
JOIN employee AS e ON e.employee_id = o.driver_id
JOIN employee_status AS es ON es.employee_status_id = e.employee_status_id
WHERE o.order_id = @new_order;

EXEC dbo.sp_StartTrip @order_id = @new_order, @odometer_departure = @odo,
    @medical_check = 1, @technical_check = 1;

EXEC dbo.sp_StartTrip @order_id = 999, @odometer_departure = 1000,
    @medical_check = 1, @technical_check = 1;

EXEC dbo.sp_FinishTrip @order_id = @new_order, @odometer_return = 100, @fuel_actual = 5.20;

SET @odo = @odo + 16;

EXEC dbo.sp_FinishTrip @order_id = @new_order, @odometer_return = @odo, @fuel_actual = 5.20;

SELECT o.order_id, os.name AS order_status, o.actual_departure, o.actual_arrival,
w.odometer_departure, w.odometer_return, w.fuel_planned, w.fuel_actual,
v.mileage, vs.name AS vehicle_status, es.name AS driver_status
FROM trip_order AS o
JOIN order_status AS os ON os.order_status_id = o.order_status_id
JOIN waybill AS w ON w.order_id = o.order_id
JOIN vehicle AS v ON v.vehicle_id = o.vehicle_id
JOIN vehicle_status AS vs ON vs.vehicle_status_id = v.vehicle_status_id
JOIN employee AS e ON e.employee_id = o.driver_id
JOIN employee_status AS es ON es.employee_status_id = e.employee_status_id
WHERE o.order_id = @new_order;

EXEC dbo.sp_FinishTrip @order_id = 13, @odometer_return = 400000, @fuel_actual = 10.00;

EXEC dbo.sp_FinishTrip @order_id = 12, @odometer_return = 200000, @fuel_actual = 30.00;
GO
