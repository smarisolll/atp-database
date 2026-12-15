CREATE DATABASE ATP;
GO

USE ATP;
GO

CREATE TABLE vehicle_type (
    vehicle_type_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO vehicle_type (name) VALUES
(N'вантажний'),
(N'пасажирський'),
(N'спецтехніка');

CREATE TABLE vehicle_status (
    vehicle_status_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO vehicle_status (name) VALUES
(N'на базі'),
(N'в рейсі'),
(N'у ремонті'),
(N'списаний');

CREATE TABLE job_position (
    job_position_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO job_position (name) VALUES
(N'водій'),
(N'механік');

CREATE TABLE employee_status (
    employee_status_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO employee_status (name) VALUES
(N'на зміні'),
(N'у рейсі'),
(N'у відпустці'),
(N'на лікарняному');

CREATE TABLE license_category (
    license_category_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(3) NOT NULL
);

INSERT INTO license_category (name) VALUES
(N'A'), (N'B'), (N'C1'), (N'C'), (N'D1'), (N'D'),
(N'BE'), (N'C1E'), (N'CE'), (N'D1E'), (N'DE');

CREATE TABLE client_type (
    client_type_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO client_type (name) VALUES
(N'фізична особа'),
(N'ФОП'),
(N'юридична особа');

CREATE TABLE order_status (
    order_status_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO order_status (name) VALUES
(N'створено'),
(N'в дорозі'),
(N'виконано'),
(N'скасовано');

CREATE TABLE fuel_card_status (
    fuel_card_status_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(30) NOT NULL
);

INSERT INTO fuel_card_status (name) VALUES
(N'активна'),
(N'заблокована');

CREATE TABLE brand (
    brand_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE model (
    model_id INT IDENTITY(1,1) PRIMARY KEY,
    brand_id INT NOT NULL,
    name NVARCHAR(50) NOT NULL,
    production_start_year INT NOT NULL CHECK (production_start_year BETWEEN 1950 AND YEAR(GETDATE())),
    FOREIGN KEY (brand_id) REFERENCES brand(brand_id),
    UNIQUE (brand_id, name)
);

INSERT INTO brand (name) VALUES
(N'MAN'),
(N'Mercedes-Benz'),
(N'Volvo'),
(N'DAF'),
(N'Renault'),
(N'Ford'),
(N'Богдан'),
(N'Еталон'),
(N'КрАЗ'),
(N'JCB'),
(N'Iveco'),
(N'Neoplan'),
(N'Ataman');

INSERT INTO model (brand_id, name, production_start_year) VALUES
(1, N'TGX', 2007),
(1, N'TGS', 2007),
(1, N'TGL', 2005),
(2, N'Actros', 1996),
(2, N'Atego', 1998),
(2, N'Sprinter', 1995),
(3, N'FH', 1993),
(3, N'FM', 1998),
(4, N'XF', 1997),
(4, N'CF', 2001),
(5, N'Master', 1980),
(6, N'Transit', 1965),
(7, N'А092', 2003),
(7, N'А144', 2003),
(8, N'А081', 2005),
(9, N'65055', 1996),
(9, N'6510', 1985),
(10, N'3CX', 1980),
(11, N'Daily', 1978),
(12, N'Tourliner', 2004),
(13, N'A093', 2014);

CREATE TABLE vehicle (
    vehicle_id INT IDENTITY(1,1) PRIMARY KEY,
    vin CHAR(17) NOT NULL UNIQUE,
    plate_number NCHAR(8) NOT NULL UNIQUE,
    model_id INT NOT NULL,
    modification NVARCHAR(50) NULL,
    vehicle_type_id INT NOT NULL,
    payload_capacity DECIMAL(6,2) NULL,
    passenger_seats INT NULL,
    manufacture_year INT NOT NULL CHECK (manufacture_year BETWEEN 1950 AND YEAR(GETDATE())),
    mileage INT NOT NULL DEFAULT 0,
    vehicle_status_id INT NOT NULL DEFAULT 1,
    FOREIGN KEY (model_id) REFERENCES model(model_id),
    FOREIGN KEY (vehicle_type_id) REFERENCES vehicle_type(vehicle_type_id),
    FOREIGN KEY (vehicle_status_id) REFERENCES vehicle_status(vehicle_status_id)
);

CREATE TABLE employee (
    employee_id INT IDENTITY(1,1) PRIMARY KEY,
    last_name NVARCHAR(50) NOT NULL,
    first_name NVARCHAR(50) NOT NULL,
    patronymic NVARCHAR(50) NULL,
    hire_date DATE NOT NULL,
    job_position_id INT NOT NULL,
    driver_license_number NCHAR(9) NULL,
    phone CHAR(13) NOT NULL,
    experience_years INT NULL,
    employee_status_id INT NOT NULL DEFAULT 1,
    FOREIGN KEY (job_position_id) REFERENCES job_position(job_position_id),
    FOREIGN KEY (employee_status_id) REFERENCES employee_status(employee_status_id)
);

CREATE TABLE employee_license_category (
    employee_id INT NOT NULL,
    license_category_id INT NOT NULL,
    PRIMARY KEY (employee_id, license_category_id),
    FOREIGN KEY (employee_id) REFERENCES employee(employee_id),
    FOREIGN KEY (license_category_id) REFERENCES license_category(license_category_id)
);

CREATE TABLE client (
    client_id INT IDENTITY(1,1) PRIMARY KEY,
    client_type_id INT NOT NULL,
    company_name NVARCHAR(150) NULL,
    last_name NVARCHAR(50) NOT NULL,
    first_name NVARCHAR(50) NOT NULL,
    patronymic NVARCHAR(50) NULL,
    tax_code VARCHAR(10) NOT NULL,
    phone CHAR(13) NOT NULL,
    email NVARCHAR(100) NULL,
    FOREIGN KEY (client_type_id) REFERENCES client_type(client_type_id)
);

CREATE TABLE trip_order (
    order_id INT IDENTITY(1,1) PRIMARY KEY,
    client_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    driver_id INT NOT NULL,
    departure_point NVARCHAR(200) NOT NULL,
    destination_point NVARCHAR(200) NOT NULL,
    distance_km DECIMAL(8,1) NOT NULL,
    fuel_norm DECIMAL(8,2) NOT NULL,
    estimated_time NVARCHAR(30) NULL,
    planned_departure DATETIME NOT NULL,
    actual_departure DATETIME NULL,
    planned_arrival DATETIME NOT NULL,
    actual_arrival DATETIME NULL,
    cargo_type NVARCHAR(100) NULL,
    passenger_count INT NULL,
    price DECIMAL(12,2) NOT NULL CHECK (price >= 0),
    order_status_id INT NOT NULL DEFAULT 1,
    FOREIGN KEY (client_id) REFERENCES client(client_id),
    FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id),
    FOREIGN KEY (driver_id) REFERENCES employee(employee_id),
    FOREIGN KEY (order_status_id) REFERENCES order_status(order_status_id)
);

CREATE TABLE waybill (
    waybill_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    odometer_departure INT NOT NULL,
    odometer_return INT NULL,
    fuel_planned DECIMAL(8,2) NOT NULL,
    fuel_actual DECIMAL(8,2) NULL,
    medical_check BIT NOT NULL DEFAULT 0,
    technical_check BIT NOT NULL DEFAULT 0,
    FOREIGN KEY (order_id) REFERENCES trip_order(order_id)
);

CREATE TABLE maintenance (
    maintenance_id INT IDENTITY(1,1) PRIMARY KEY,
    vehicle_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    description NVARCHAR(1000) NOT NULL,
    replaced_parts NVARCHAR(500) NULL,
    cost DECIMAL(12,2) NOT NULL CHECK (cost >= 0),
    FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id)
);

CREATE TABLE fuel_card (
    fuel_card_id INT IDENTITY(1,1) PRIMARY KEY,
    vehicle_id INT NOT NULL,
    card_number CHAR(16) NOT NULL UNIQUE,
    fuel_operator NVARCHAR(50) NOT NULL,
    fuel_limit DECIMAL(8,2) NOT NULL,
    issue_date DATE NOT NULL,
    fuel_card_status_id INT NOT NULL DEFAULT 1,
    refuel_confirmed BIT NOT NULL DEFAULT 0,
    FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id),
    FOREIGN KEY (fuel_card_status_id) REFERENCES fuel_card_status(fuel_card_status_id)
);
GO
