-- MIGRACIÓN DE CATÁLOGOS PARA STATISTICS SYSTEM
-- Ejecutar UNA SOLA VEZ desde phpMyAdmin, seleccionando la BD statistics_system.
-- No elimina ni modifica registros históricos. INSERT IGNORE evita duplicados.

USE statistics_system;

-- Recuperar programas que ya aparecen en registros históricos.
INSERT IGNORE INTO programas (nombre, estado)
SELECT DISTINCT TRIM(programa), 'ACTIVO'
FROM registro_laboratorio
WHERE programa IS NOT NULL AND TRIM(programa) <> '';

-- Recuperar asignaturas y asociarlas con su programa.
INSERT IGNORE INTO asignaturas (programa_id, nombre, estado)
SELECT DISTINCT p.id, TRIM(r.asignatura), 'ACTIVO'
FROM registro_laboratorio r
INNER JOIN programas p
    ON LOWER(TRIM(p.nombre)) = LOWER(TRIM(r.programa))
WHERE r.programa IS NOT NULL AND TRIM(r.programa) <> ''
  AND r.asignatura IS NOT NULL AND TRIM(r.asignatura) <> '';

-- Recuperar docentes históricos.
INSERT INTO docentes (nombre, estado)
SELECT DISTINCT TRIM(r.docente), 'ACTIVO'
FROM registro_laboratorio r
WHERE r.docente IS NOT NULL AND TRIM(r.docente) <> ''
  AND NOT EXISTS (
      SELECT 1 FROM docentes d
      WHERE LOWER(TRIM(d.nombre)) = LOWER(TRIM(r.docente))
  );

-- Recuperar áreas históricas.
INSERT IGNORE INTO areas (nombre, estado)
SELECT DISTINCT TRIM(r.area), 'ACTIVO'
FROM registro_laboratorio r
WHERE r.area IS NOT NULL AND TRIM(r.area) <> '';

-- Recuperar horarios que tengan el formato hora-inicio - hora-fin.
-- Se aceptan separadores de hora ':' o '.', por ejemplo 7:15 - 8:00
-- y 7.15 - 9:30. Los horarios no interpretables se dejan para captura manual.
INSERT IGNORE INTO horarios (nombre, hora_inicio, hora_fin, estado)
SELECT DISTINCT
    TRIM(r.horario),
    STR_TO_DATE(TRIM(REPLACE(SUBSTRING_INDEX(TRIM(r.horario), '-', 1), '.', ':')), '%H:%i'),
    STR_TO_DATE(TRIM(REPLACE(SUBSTRING_INDEX(TRIM(r.horario), '-', -1), '.', ':')), '%H:%i'),
    'ACTIVO'
FROM registro_laboratorio r
WHERE r.horario IS NOT NULL
  AND TRIM(r.horario) REGEXP '^[0-9]{1,2}[:.][0-9]{2}[[:space:]]*-[[:space:]]*[0-9]{1,2}[:.][0-9]{2}$';
