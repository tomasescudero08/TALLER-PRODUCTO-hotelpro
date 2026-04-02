USE HOTELPRO;

-- 1. Utiliza INNER JOIN con WHERE para encontrar todas las reservas de un tipo específico de habitación para el próximo mes.

SELECT r.ID_reserva, r.fecha_llegada, t.descripcion
FROM reserva r
INNER JOIN tipo_habitacion t ON r.ID_tipo = t.ID_tipo
WHERE t.descripcion = 'Tipo2'
AND r.fecha_llegada BETWEEN '2026-02-01' AND '2026-02-28';

-- 2. Aplica LEFT JOIN con ORDER BY para listar todos los clientes y sus reservas históricas (si las tienen) ordenadas por fecha de llegada.

SELECT c.ID_cliente, c.nombre, c.apellido,
       r.ID_reserva, r.fecha_llegada, r.fecha_salida
FROM cliente c
LEFT JOIN reserva r ON c.ID_cliente = r.ID_cliente
ORDER BY r.fecha_llegada;

-- 3. Usa RIGHT JOIN con GROUP BY y HAVING para encontrar servicios adicionales contratados más de 20 veces en el último trimestre y calcular el ingreso total.

SELECT s.ID_servicio, s.nombre,
       COUNT(cs.ID_consumo_servicio) AS total_usos,
       SUM(cs.precio * cs.cantidad) AS ingreso_total
FROM consumo_servicio cs
RIGHT JOIN servicio s 
ON cs.ID_servicio = s.ID_servicio
AND cs.fecha BETWEEN '2026-02-01' AND '2026-02-28'
GROUP BY s.ID_servicio, s.nombre
HAVING COUNT(cs.ID_consumo_servicio) >= 1;

-- 4. Implementa INNER JOIN múltiple con BETWEEN para listar check-ins realizados en un rango de fechas específico junto con los datos del cliente, habitación y tarifa aplicada.

SELECT cc.ID_registro,
       cc.fecha_llegada_real,
       c.nombre, c.apellido,
       h.numero_habitacion,
       t.descripcion AS tipo_habitacion,
       r.tarifa_aplicada
FROM checkin_checkout cc
INNER JOIN reserva r ON cc.ID_reserva = r.ID_reserva
INNER JOIN cliente c ON r.ID_cliente = c.ID_cliente
INNER JOIN habitacion h ON cc.ID_habitacion = h.ID_habitacion
INNER JOIN tipo_habitacion t ON h.ID_tipo = t.ID_tipo
WHERE cc.fecha_llegada_real BETWEEN '2026-02-01' AND '2026-02-28';

-- 5. Combina LEFT JOIN con IS NULL para identificar habitaciones que no han tenido reservas en los últimos 30 días.

SELECT h.ID_habitacion, h.numero_habitacion
FROM habitacion h
LEFT JOIN reserva r 
ON h.ID_tipo = r.ID_tipo
AND r.fecha_llegada >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
WHERE r.ID_reserva IS NULL;

-- 6. Utiliza INNER JOIN con IN para encontrar reservas realizadas por clientes de ciertos países específicos.

SELECT r.ID_reserva, r.fecha_llegada, r.fecha_salida,
       c.nombre, c.apellido, c.nacionalidad
FROM reserva r
INNER JOIN cliente c ON r.ID_cliente = c.ID_cliente
WHERE c.nacionalidad IN ('Española', 'Mexicana', 'Argentina');

-- 7. Aplica JOIN con función de agregación SUM y GROUP BY para calcular los ingresos totales por tipo de habitación y temporada.

SELECT t.descripcion AS tipo_habitacion,
       temp.nombre AS temporada,
       SUM(r.tarifa_aplicada) AS ingresos_totales
FROM reserva r
INNER JOIN tipo_habitacion t ON r.ID_tipo = t.ID_tipo
INNER JOIN tarifa ta ON t.ID_tipo = ta.ID_tipo
INNER JOIN temporada temp ON ta.ID_temporada = temp.ID_temporada
GROUP BY t.descripcion, temp.nombre
ORDER BY ingresos_totales DESC;

-- 8. Usa INNER JOIN con LIKE para encontrar clientes con ciertas palabras en sus preferencias, junto con sus próximas reservas.

SELECT c.ID_cliente, c.nombre, c.apellido,
       cp.preferencia,
       r.ID_reserva, r.fecha_llegada
FROM cliente c
INNER JOIN cliente_preferencia cp 
    ON c.ID_cliente = cp.ID_cliente
INNER JOIN reserva r 
    ON c.ID_cliente = r.ID_cliente
WHERE cp.preferencia LIKE '%Vista%'
AND r.fecha_llegada > CURDATE();

-- 9. Implementa JOIN múltiple con subconsulta para identificar las habitaciones con tasa de ocupación superior al promedio de su categoría.

SELECT h.ID_habitacion, h.numero_habitacion,
       t.descripcion AS tipo_habitacion,
       COUNT(cc.ID_registro) AS ocupaciones
FROM habitacion h
INNER JOIN tipo_habitacion t ON h.ID_tipo = t.ID_tipo
LEFT JOIN checkin_checkout cc 
    ON h.ID_habitacion = cc.ID_habitacion
GROUP BY h.ID_habitacion, h.numero_habitacion, t.descripcion
HAVING COUNT(cc.ID_registro) >= (
    SELECT AVG(ocupaciones)
    FROM (
        SELECT COUNT(cc2.ID_registro) AS ocupaciones
        FROM habitacion h2
        LEFT JOIN checkin_checkout cc2 
            ON h2.ID_habitacion = cc2.ID_habitacion
        GROUP BY h2.ID_habitacion
    ) AS sub
);

-- 10. Combina LEFT JOIN con función de fecha para listar eventos programados para los próximos 3 meses junto con el cliente organizador, incluso si no hay eventos próximos.

SELECT c.ID_cliente, c.nombre, c.apellido,
       e.ID_evento, e.tipo, e.fecha_inicio
FROM cliente c
LEFT JOIN evento e 
ON c.ID_cliente = e.ID_cliente
AND e.fecha_inicio BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 3 MONTH)
ORDER BY e.fecha_inicio;