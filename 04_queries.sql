USE ATP;
GO

SELECT vehicle_id, plate_number, model_id, modification, vehicle_type_id, mileage
FROM vehicle
WHERE vehicle_status_id = 1
ORDER BY vehicle_type_id, mileage;

SELECT employee_id, last_name, first_name, patronymic, experience_years, phone
FROM employee
WHERE job_position_id = 1 AND employee_status_id = 1
ORDER BY experience_years DESC;

SELECT order_id, departure_point, destination_point, planned_departure, price, order_status_id
FROM trip_order
WHERE order_status_id IN (1, 2)
ORDER BY planned_departure;

SELECT o.order_id, ISNULL(c.company_name, c.last_name + N' ' + c.first_name) AS client,
o.departure_point + N' → ' + o.destination_point AS route,
v.plate_number, e.last_name + N' ' + e.first_name AS driver,
o.planned_departure, o.price, os.name AS status
FROM trip_order AS o
JOIN client AS c ON c.client_id = o.client_id
JOIN vehicle AS v ON v.vehicle_id = o.vehicle_id
JOIN employee AS e ON e.employee_id = o.driver_id
JOIN order_status AS os ON os.order_status_id = o.order_status_id
ORDER BY o.planned_departure;

SELECT v.vehicle_id, v.plate_number, b.name + N' ' + md.name + ISNULL(N' ' + v.modification, N'') AS vehicle,
vt.name AS vehicle_type, v.payload_capacity, v.passenger_seats
FROM vehicle AS v
JOIN model AS md ON md.model_id = v.model_id
JOIN brand AS b ON b.brand_id = md.brand_id
JOIN vehicle_type AS vt ON vt.vehicle_type_id = v.vehicle_type_id
LEFT JOIN trip_order AS o
ON o.vehicle_id = v.vehicle_id AND o.order_status_id IN (1, 2)
WHERE v.vehicle_status_id = 1 AND o.order_id IS NULL
ORDER BY vt.name;

SELECT e.employee_id, e.last_name, e.first_name, e.patronymic, e.experience_years
FROM employee AS e
LEFT JOIN trip_order AS o
ON o.driver_id = e.employee_id AND o.order_status_id IN (1, 2)
WHERE e.job_position_id = 1 AND e.employee_status_id = 1 AND o.order_id IS NULL;

SELECT e.last_name, e.first_name, e.driver_license_number, lc.name AS category
FROM employee AS e
JOIN employee_license_category AS elc ON elc.employee_id = e.employee_id
JOIN license_category AS lc ON lc.license_category_id = elc.license_category_id
ORDER BY e.last_name, lc.name;

SELECT w.waybill_id, o.order_id, v.plate_number, e.last_name + N' ' + e.first_name AS driver,
w.fuel_planned, w.fuel_actual,
w.fuel_actual - w.fuel_planned AS overuse
FROM waybill AS w
JOIN trip_order AS o ON o.order_id = w.order_id
JOIN vehicle AS v ON v.vehicle_id = o.vehicle_id
JOIN employee AS e ON e.employee_id = o.driver_id
WHERE w.fuel_actual > w.fuel_planned
ORDER BY overuse DESC;

SELECT o.order_id, ISNULL(c.company_name, c.last_name + N' ' + c.first_name) AS client,
e.last_name + N' ' + e.first_name AS driver,
o.planned_arrival, o.actual_arrival,
DATEDIFF(MINUTE, o.planned_arrival, o.actual_arrival) AS delay_min
FROM trip_order AS o
JOIN client AS c ON c.client_id = o.client_id
JOIN employee AS e ON e.employee_id = o.driver_id
WHERE o.actual_arrival > o.planned_arrival
ORDER BY delay_min DESC;

SELECT fc.card_number, fc.fuel_operator, v.plate_number, b.name + N' ' + md.name + ISNULL(N' ' + v.modification, N'') AS vehicle,
fc.fuel_limit, fcs.name AS card_status, fc.refuel_confirmed
FROM fuel_card AS fc
JOIN vehicle AS v ON v.vehicle_id = fc.vehicle_id
JOIN model AS md ON md.model_id = v.model_id
JOIN brand AS b ON b.brand_id = md.brand_id
JOIN fuel_card_status AS fcs ON fcs.fuel_card_status_id = fc.fuel_card_status_id
ORDER BY fc.fuel_operator;

SELECT v.plate_number, b.name + N' ' + md.name + ISNULL(N' ' + v.modification, N'') AS vehicle,
COUNT(m.maintenance_id) AS repairs_count,
ISNULL(SUM(m.cost), 0) AS total_cost
FROM vehicle AS v
JOIN model AS md ON md.model_id = v.model_id
JOIN brand AS b ON b.brand_id = md.brand_id
LEFT JOIN maintenance AS m ON m.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.plate_number, b.name, md.name, v.modification
ORDER BY total_cost DESC;

SELECT ISNULL(c.company_name, c.last_name + N' ' + c.first_name) AS client,
COUNT(o.order_id) AS completed_orders,
ISNULL(SUM(o.price), 0) AS revenue
FROM client AS c
LEFT JOIN trip_order AS o
ON o.client_id = c.client_id AND o.order_status_id = 3
GROUP BY c.client_id, c.company_name, c.last_name, c.first_name
ORDER BY revenue DESC;

SELECT v.plate_number, b.name + N' ' + md.name + ISNULL(N' ' + v.modification, N'') AS vehicle, vs.name AS vehicle_status,
m.start_date, m.description, m.cost
FROM maintenance AS m
JOIN vehicle AS v ON v.vehicle_id = m.vehicle_id
JOIN model AS md ON md.model_id = v.model_id
JOIN brand AS b ON b.brand_id = md.brand_id
JOIN vehicle_status AS vs ON vs.vehicle_status_id = v.vehicle_status_id
WHERE m.end_date IS NULL;

SELECT b.name AS brand, md.name AS model, md.production_start_year,
v.plate_number, v.manufacture_year
FROM vehicle AS v
JOIN model AS md ON md.model_id = v.model_id
JOIN brand AS b ON b.brand_id = md.brand_id
ORDER BY b.name, md.name;
GO
