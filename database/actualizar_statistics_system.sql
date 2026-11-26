-- ACTUALIZACION SEGURA - STATISTICS SYSTEM
-- Ejecutar una sola vez en phpMyAdmin sobre statistics_system.
-- No elimina ni modifica registros históricos de uso.
USE statistics_system;

ALTER TABLE registro_laboratorio
  ADD COLUMN IF NOT EXISTS cantidad_estudiantes INT NOT NULL DEFAULT 0 AFTER elementos;

ALTER TABLE areas
  ADD COLUMN IF NOT EXISTS capacidad_maxima INT NOT NULL DEFAULT 0 AFTER descripcion;

-- Actualiza primero las áreas existentes por nombre normalizado.
UPDATE areas SET capacidad_maxima = 18, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) IN ('CONSULTORIO NO.1','CONSULTORIO NO. 1');
UPDATE areas SET capacidad_maxima = 18, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) IN ('CONSULTORIO NO. 2','CONSULTORIO NO.2');
UPDATE areas SET capacidad_maxima = 12, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'DEBRIEFING 1';
UPDATE areas SET capacidad_maxima = 12, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'DEBRIEFING 2';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'TRANSPORTE MEDICALIZADO';
UPDATE areas SET capacidad_maxima = 18, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'CENTRAL DE ESTERILIZACIÓN';
UPDATE areas SET capacidad_maxima = 40, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'PROCEDIMIENTOS';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'URGENCIAS';
UPDATE areas SET capacidad_maxima = 15, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'RECUPERACIÓN';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'ÁREA QUIRÚRGICA';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'PEDIATRÍA';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'GINECO-OBSTETRICIA';
UPDATE areas SET capacidad_maxima = 15, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'HOSPITALIZACIÓN';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'CUIDADOS INTENSIVOS';
UPDATE areas SET capacidad_maxima = 25, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'MORFOFISIOLOGÍA 1';
UPDATE areas SET capacidad_maxima = 25, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'MORFOFISIOLOGÍA 2';
UPDATE areas SET capacidad_maxima = 25, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'MORFOFISIOLOGÍA 3';
UPDATE areas SET capacidad_maxima = 25, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'MORFOFISIOLOGÍA NO.4';
UPDATE areas SET capacidad_maxima = 20, estado='ACTIVO' WHERE UPPER(TRIM(nombre)) = 'MORFOFISIOLOGÍA NO.5';

-- Inserta únicamente las áreas que aún no existen; evita duplicados al repetir la importación.
INSERT INTO areas (nombre, descripcion, capacidad_maxima, estado)
SELECT v.nombre, 'Capacidad máxima simultánea', v.capacidad, 'ACTIVO'
FROM (
 SELECT 'CONSULTORIO No.1' nombre,18 capacidad UNION ALL SELECT 'CONSULTORIO No. 2',18
 UNION ALL SELECT 'DEBRIEFING 1',12 UNION ALL SELECT 'DEBRIEFING 2',12
 UNION ALL SELECT 'TRANSPORTE MEDICALIZADO',20 UNION ALL SELECT 'CENTRAL DE ESTERILIZACIÓN',18
 UNION ALL SELECT 'PROCEDIMIENTOS',40 UNION ALL SELECT 'URGENCIAS',20 UNION ALL SELECT 'RECUPERACIÓN',15
 UNION ALL SELECT 'ÁREA QUIRÚRGICA',20 UNION ALL SELECT 'PEDIATRÍA',20 UNION ALL SELECT 'GINECO-OBSTETRICIA',20
 UNION ALL SELECT 'HOSPITALIZACIÓN',15 UNION ALL SELECT 'CUIDADOS INTENSIVOS',20
 UNION ALL SELECT 'MORFOFISIOLOGÍA 1',25 UNION ALL SELECT 'MORFOFISIOLOGÍA 2',25
 UNION ALL SELECT 'MORFOFISIOLOGÍA 3',25 UNION ALL SELECT 'MORFOFISIOLOGÍA No.4',25
 UNION ALL SELECT 'MORFOFISIOLOGÍA No.5',20
) v
WHERE NOT EXISTS (SELECT 1 FROM areas a WHERE UPPER(TRIM(a.nombre))=UPPER(TRIM(v.nombre)));

CREATE TABLE IF NOT EXISTS configuracion_horario (
 id INT AUTO_INCREMENT PRIMARY KEY,
 dia_semana TINYINT NOT NULL UNIQUE COMMENT '1 lunes ... 7 domingo',
 hora_inicio TIME NULL, hora_fin TIME NULL,
 activo TINYINT(1) NOT NULL DEFAULT 1,
 minutos_disponibles INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO configuracion_horario (dia_semana,hora_inicio,hora_fin,activo,minutos_disponibles) VALUES
(1,'06:30:00','18:30:00',1,720),(2,'06:30:00','18:30:00',1,720),
(3,'06:30:00','18:30:00',1,720),(4,'06:30:00','18:30:00',1,720),
(5,'06:30:00','18:30:00',1,720),(6,'07:00:00','12:00:00',1,300),(7,NULL,NULL,0,0)
ON DUPLICATE KEY UPDATE hora_inicio=VALUES(hora_inicio),hora_fin=VALUES(hora_fin),
 activo=VALUES(activo),minutos_disponibles=VALUES(minutos_disponibles);

-- Se almacenan minutos reloj: lunes-viernes 720 min/día, sábado 300 min,
-- domingo 0. Una hora cátedra equivale a 45 min; los 30 min del sábado
-- se conservan como disponibilidad y no se redondean.
