USE ATP;
GO

ALTER TABLE dbo.vehicle_type
ADD CONSTRAINT [UQ_vehicle_type_name]
UNIQUE (name);

ALTER TABLE dbo.vehicle_status
ADD CONSTRAINT [UQ_vehicle_status_name]
UNIQUE (name);

ALTER TABLE dbo.job_position
ADD CONSTRAINT [UQ_job_position_name]
UNIQUE (name);

ALTER TABLE dbo.employee_status
ADD CONSTRAINT [UQ_employee_status_name]
UNIQUE (name);

ALTER TABLE dbo.license_category
ADD CONSTRAINT [UQ_license_category_name]
UNIQUE (name);

ALTER TABLE dbo.client_type
ADD CONSTRAINT [UQ_client_type_name]
UNIQUE (name);

ALTER TABLE dbo.order_status
ADD CONSTRAINT [UQ_order_status_name]
UNIQUE (name);

ALTER TABLE dbo.fuel_card_status
ADD CONSTRAINT [UQ_fuel_card_status_name]
UNIQUE (name);
GO

ALTER TABLE dbo.vehicle
ADD CONSTRAINT [CK_vehicle_vin]
CHECK (LEN(vin) = 17 AND vin COLLATE Latin1_General_BIN NOT LIKE '%[^A-HJ-NPR-Z0-9]%');

ALTER TABLE dbo.vehicle
ADD CONSTRAINT [CK_vehicle_plate_number]
CHECK (plate_number LIKE N'[АВСЕНІКМОРТХ][АВСЕНІКМОРТХ][0-9][0-9][0-9][0-9][АВСЕНІКМОРТХ][АВСЕНІКМОРТХ]');

ALTER TABLE dbo.vehicle
ADD CONSTRAINT [CK_vehicle_mileage]
CHECK (mileage >= 0);

ALTER TABLE dbo.vehicle
ADD CONSTRAINT [CK_vehicle_payload_capacity]
CHECK (payload_capacity IS NULL OR payload_capacity > 0);

ALTER TABLE dbo.vehicle
ADD CONSTRAINT [CK_vehicle_passenger_seats]
CHECK (passenger_seats IS NULL OR passenger_seats BETWEEN 1 AND 100);

ALTER TABLE dbo.vehicle
ADD CONSTRAINT [CK_vehicle_type_capacity]
CHECK ((vehicle_type_id <> 1 OR payload_capacity IS NOT NULL)
   AND (vehicle_type_id <> 2 OR passenger_seats IS NOT NULL));
GO

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_last_name]
CHECK (REPLACE(last_name, N'-', N'') COLLATE Latin1_General_BIN2 NOT LIKE N'%[^АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя''’ʼ]%'
   AND last_name COLLATE Latin1_General_BIN2 NOT LIKE N'[-''’ʼ]%'
   AND last_name COLLATE Latin1_General_BIN2 NOT LIKE N'%[-''’ʼ]'
   AND last_name NOT LIKE N'%--%'
   AND LEN(last_name) >= 2);

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_first_name]
CHECK (REPLACE(first_name, N'-', N'') COLLATE Latin1_General_BIN2 NOT LIKE N'%[^АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя''’ʼ]%'
   AND first_name COLLATE Latin1_General_BIN2 NOT LIKE N'[-''’ʼ]%'
   AND first_name COLLATE Latin1_General_BIN2 NOT LIKE N'%[-''’ʼ]'
   AND first_name NOT LIKE N'%--%'
   AND LEN(first_name) >= 2);

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_patronymic]
CHECK (patronymic IS NULL OR (
       REPLACE(patronymic, N'-', N'') COLLATE Latin1_General_BIN2 NOT LIKE N'%[^АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя''’ʼ]%'
       AND patronymic COLLATE Latin1_General_BIN2 NOT LIKE N'[-''’ʼ]%'
       AND patronymic COLLATE Latin1_General_BIN2 NOT LIKE N'%[-''’ʼ]'
       AND patronymic NOT LIKE N'%--%'));

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_phone]
CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');

ALTER TABLE dbo.employee
ADD CONSTRAINT [UQ_employee_phone]
UNIQUE (phone ASC);

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_driver_license_number]
CHECK (driver_license_number IS NULL
    OR driver_license_number COLLATE Latin1_General_BIN LIKE N'[A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9][0-9][0-9]');

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_driver_has_license]
CHECK (job_position_id <> 1 OR driver_license_number IS NOT NULL);

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_hire_date]
CHECK (hire_date >= '1990-01-01' AND hire_date <= GETDATE());

ALTER TABLE dbo.employee
ADD CONSTRAINT [CK_employee_experience_years]
CHECK (experience_years IS NULL OR experience_years BETWEEN 0 AND 60);

ALTER TABLE dbo.employee
ADD CONSTRAINT [DF_employee_hire_date]
DEFAULT (CAST(GETDATE() AS DATE)) FOR [hire_date];
GO

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_last_name]
CHECK (REPLACE(last_name, N'-', N'') COLLATE Latin1_General_BIN2 NOT LIKE N'%[^АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя''’ʼ]%'
   AND last_name COLLATE Latin1_General_BIN2 NOT LIKE N'[-''’ʼ]%'
   AND last_name COLLATE Latin1_General_BIN2 NOT LIKE N'%[-''’ʼ]'
   AND last_name NOT LIKE N'%--%'
   AND LEN(last_name) >= 2);

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_first_name]
CHECK (REPLACE(first_name, N'-', N'') COLLATE Latin1_General_BIN2 NOT LIKE N'%[^АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя''’ʼ]%'
   AND first_name COLLATE Latin1_General_BIN2 NOT LIKE N'[-''’ʼ]%'
   AND first_name COLLATE Latin1_General_BIN2 NOT LIKE N'%[-''’ʼ]'
   AND first_name NOT LIKE N'%--%'
   AND LEN(first_name) >= 2);

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_patronymic]
CHECK (patronymic IS NULL OR (
       REPLACE(patronymic, N'-', N'') COLLATE Latin1_General_BIN2 NOT LIKE N'%[^АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя''’ʼ]%'
       AND patronymic COLLATE Latin1_General_BIN2 NOT LIKE N'[-''’ʼ]%'
       AND patronymic COLLATE Latin1_General_BIN2 NOT LIKE N'%[-''’ʼ]'
       AND patronymic NOT LIKE N'%--%'));

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_phone]
CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_email]
CHECK (email IS NULL OR (email LIKE '%_@_%._%' AND email NOT LIKE '%@%@%' AND email NOT LIKE '% %'));

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_tax_code]
CHECK (tax_code NOT LIKE '%[^0-9]%'
   AND ((client_type_id = 3 AND LEN(tax_code) = 8)
     OR (client_type_id IN (1, 2) AND LEN(tax_code) = 10)));

ALTER TABLE dbo.client
ADD CONSTRAINT [UQ_client_tax_code]
UNIQUE (tax_code ASC);

ALTER TABLE dbo.client
ADD CONSTRAINT [CK_client_company_name]
CHECK (client_type_id <> 3 OR company_name IS NOT NULL);
GO

ALTER TABLE dbo.trip_order
ADD CONSTRAINT [CK_trip_order_distance_km]
CHECK (distance_km > 0);

ALTER TABLE dbo.trip_order
ADD CONSTRAINT [CK_trip_order_fuel_norm]
CHECK (fuel_norm > 0);

ALTER TABLE dbo.trip_order
ADD CONSTRAINT [CK_trip_order_route]
CHECK (departure_point <> destination_point);

ALTER TABLE dbo.trip_order
ADD CONSTRAINT [CK_trip_order_planned_dates]
CHECK (planned_arrival > planned_departure);

ALTER TABLE dbo.trip_order
ADD CONSTRAINT [CK_trip_order_actual_dates]
CHECK (actual_arrival IS NULL OR (actual_departure IS NOT NULL AND actual_arrival > actual_departure));

ALTER TABLE dbo.trip_order
ADD CONSTRAINT [CK_trip_order_passenger_count]
CHECK (passenger_count IS NULL OR passenger_count > 0);
GO

ALTER TABLE dbo.waybill
ADD CONSTRAINT [UQ_waybill_order_id]
UNIQUE (order_id);

ALTER TABLE dbo.waybill
ADD CONSTRAINT [CK_waybill_odometer]
CHECK (odometer_departure >= 0 AND (odometer_return IS NULL OR odometer_return >= odometer_departure));

ALTER TABLE dbo.waybill
ADD CONSTRAINT [CK_waybill_fuel]
CHECK (fuel_planned > 0 AND (fuel_actual IS NULL OR fuel_actual >= 0));
GO

ALTER TABLE dbo.maintenance
ADD CONSTRAINT [CK_maintenance_dates]
CHECK (end_date IS NULL OR end_date >= start_date);

ALTER TABLE dbo.maintenance
ADD CONSTRAINT [CK_maintenance_description]
CHECK (LEN(description) >= 5);

ALTER TABLE dbo.maintenance
ADD CONSTRAINT [DF_maintenance_start_date]
DEFAULT (CAST(GETDATE() AS DATE)) FOR [start_date];
GO

ALTER TABLE dbo.fuel_card
ADD CONSTRAINT [CK_fuel_card_number]
CHECK (LEN(card_number) = 16 AND card_number NOT LIKE '%[^0-9]%');

ALTER TABLE dbo.fuel_card
ADD CONSTRAINT [CK_fuel_card_limit]
CHECK (fuel_limit > 0);

ALTER TABLE dbo.fuel_card
ADD CONSTRAINT [CK_fuel_card_issue_date]
CHECK (issue_date <= GETDATE());

ALTER TABLE dbo.fuel_card
ADD CONSTRAINT [DF_fuel_card_issue_date]
DEFAULT (CAST(GETDATE() AS DATE)) FOR [issue_date];
GO

INSERT INTO employee_license_category (employee_id, license_category_id)
VALUES (1, 2);

INSERT INTO vehicle (vin, plate_number, model_id, vehicle_type_id, payload_capacity, manufacture_year)
VALUES ('WMA06XZZ0KP999999', N'АТ0001АА', 999, 1, 10.00, 2020);

INSERT INTO vehicle_type (name)
VALUES (N'вантажний');

INSERT INTO vehicle (vin, plate_number, model_id, vehicle_type_id, payload_capacity, manufacture_year)
VALUES ('WMA06XZZ0KP12345O', N'АТ0002АА', 1, 1, 10.00, 2020);

INSERT INTO vehicle (vin, plate_number, model_id, vehicle_type_id, payload_capacity, manufacture_year)
VALUES ('WMA06XZZ0KP999998', N'АТ12345К', 1, 1, 10.00, 2020);

INSERT INTO vehicle (vin, plate_number, model_id, vehicle_type_id, payload_capacity, manufacture_year)
VALUES ('WMA06XZZ0KP999997', N'АТ0003АА', 1, 1, NULL, 2020);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко1', N'Іван', N'Петрович', '2024-01-15', 2, NULL, '+380671112233', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко', N'Іван', N'Петрович', '2024-01-15', 2, NULL, '+38067ABC2233', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко', N'Іван@', N'Петрович', '2024-01-15', 2, NULL, '+380671112233', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'-Петренко', N'Іван', N'Петрович', '2024-01-15', 2, NULL, '+380671112233', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко', N'Іван', N'Петрович', '2024-01-15', 2, NULL, '+380671234501', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко', N'Іван', N'Петрович', '2024-01-15', 1, NULL, '+380671112233', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко', N'Іван', N'Петрович', '2024-01-15', 1, N'12345ABCD', '+380671112233', 3);

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Петренко', N'Іван', N'Петрович', '2030-01-15', 2, NULL, '+380671112233', 3);

INSERT INTO client (client_type_id, company_name, last_name, first_name, patronymic, tax_code, phone, email)
VALUES (1, NULL, N'Коваль', N'Олена2', N'Петрівна', '1234567890', '+380501112233', N'koval@gmail.com');

INSERT INTO client (client_type_id, company_name, last_name, first_name, patronymic, tax_code, phone, email)
VALUES (1, NULL, N'Коваль', N'Олена', N'Петрівна', '1234567890', '+380501112233', N'koval.gmail.com');

INSERT INTO client (client_type_id, company_name, last_name, first_name, patronymic, tax_code, phone, email)
VALUES (1, NULL, N'Коваль', N'Олена', N'Петрівна', '12345ABCDE', '+380501112233', N'koval@gmail.com');

INSERT INTO client (client_type_id, company_name, last_name, first_name, patronymic, tax_code, phone, email)
VALUES (3, NULL, N'Коваль', N'Олена', N'Петрівна', '12345678', '+380501112233', N'koval@gmail.com');

INSERT INTO trip_order (client_id, vehicle_id, driver_id, departure_point, destination_point, distance_km, fuel_norm,
planned_departure, planned_arrival, cargo_type, price)
VALUES (1, 1, 1, N'м. Івано-Франківськ', N'м. Калуш', 30.0, 9.00,
'2026-12-01T10:00:00', '2026-12-01T08:00:00', N'Зерно', 3000.00);

INSERT INTO trip_order (client_id, vehicle_id, driver_id, departure_point, destination_point, distance_km, fuel_norm,
planned_departure, planned_arrival, cargo_type, price)
VALUES (1, 1, 1, N'м. Калуш', N'м. Калуш', 30.0, 9.00,
'2026-12-01T08:00:00', '2026-12-01T09:00:00', N'Зерно', 3000.00);

INSERT INTO trip_order (client_id, vehicle_id, driver_id, departure_point, destination_point, distance_km, fuel_norm,
planned_departure, planned_arrival, cargo_type, price)
VALUES (1, 1, 1, N'м. Івано-Франківськ', N'м. Калуш', 0, 9.00,
'2026-12-01T08:00:00', '2026-12-01T09:00:00', N'Зерно', 3000.00);

INSERT INTO waybill (order_id, odometer_departure, fuel_planned)
VALUES (1, 356100, 18.00);

INSERT INTO waybill (order_id, odometer_departure, odometer_return, fuel_planned, fuel_actual)
VALUES (9, 268900, 268800, 15.00, 14.00);

INSERT INTO maintenance (vehicle_id, start_date, end_date, description, cost)
VALUES (1, '2026-11-10', '2026-11-01', N'Заміна оливи', 1000.00);

INSERT INTO fuel_card (vehicle_id, card_number, fuel_operator, fuel_limit, issue_date)
VALUES (7, '1234ABCD5678EFGH', N'WOG', 100.00, '2026-01-01');

INSERT INTO fuel_card (vehicle_id, card_number, fuel_operator, fuel_limit, issue_date)
VALUES (7, '1234567812345678', N'WOG', -50.00, '2026-01-01');
GO

BEGIN TRANSACTION;

INSERT INTO employee (last_name, first_name, patronymic, hire_date, job_position_id, driver_license_number, phone, experience_years)
VALUES (N'Сидоренко-Коваль', N'Мар''яна', N'Валер’янівна', '2024-01-15', 2, NULL, '+380671112299', 3);

SELECT last_name, first_name, patronymic FROM employee WHERE employee_id = SCOPE_IDENTITY();

INSERT INTO maintenance (vehicle_id, description, cost)
VALUES (1, N'Перевірка значення за замовчуванням', 500.00);

SELECT * FROM maintenance WHERE maintenance_id = SCOPE_IDENTITY();

ROLLBACK TRANSACTION;
GO

SELECT OBJECT_NAME(parent_object_id) AS table_name, name AS constraint_name, type_desc
FROM sys.objects
WHERE type IN ('PK', 'F', 'UQ', 'C', 'D')
ORDER BY table_name, type_desc, constraint_name;
GO
