DROP DATABASE IF EXISTS licencias_guatemala;
CREATE DATABASE licencias_guatemala;
USE licencias_guatemala;

-- ---------------------------------------------------------------------
-- Tabla: persona
-- Almacena los datos del titular de la licencia
-- ---------------------------------------------------------------------
CREATE TABLE persona (
	id_persona			INT AUTO_INCREMENT PRIMARY KEY,
    primer_nombre		VARCHAR(50) NOT NULL,
    segundo_nombre		VARCHAR(50),
    primer_apellido		VARCHAR(50) NOT NULL,
    segundo_apellido	VARCHAR(50),
    dpi					VARCHAR(13) NOT NULL UNIQUE,
    fecha_nac			DATE NOT NULL,
    direccion			VARCHAR(150),
    telefono			VARCHAR(15)
);

-- ---------------------------------------------------------------------
-- Tabla: tipo_licencia
-- Catálogo de tipos de licencia: A, B, C, M (moto)
-- ---------------------------------------------------------------------
CREATE TABLE tipo_licencia (
	id_TipoLic			INT AUTO_INCREMENT PRIMARY KEY,
    codigo				CHAR(1) NOT NULL UNIQUE,
    descripcion			VARCHAR(100) NOT NULL
);

-- ---------------------------------------------------------------------
-- Tabla: tipo_examen
-- Catálogo de tipos de examen: teórico, práctica, visual
-- ---------------------------------------------------------------------
CREATE TABLE tipo_examen (
	id_TipoEx			INT AUTO_INCREMENT PRIMARY KEY,
    nombre				VARCHAR(50) NOT NULL UNIQUE
);

-- ---------------------------------------------------------------------
-- Tabla: licencia
-- Una persona puede tener varias licencias (una por tipo)
-- El vencimiento se aplica el dia de cumpleaños de la persona titular.
-- ---------------------------------------------------------------------
CREATE TABLE licencia (
	id_licencia			INT AUTO_INCREMENT primary key,
    num_licencia		varchar(20) NOT NULL unique,
    id_persona			INT NOT NULL,
    id_TipoLic			INT NOT NULL,
    fecha_emision		DATE NOT NULL,
    fecha_venci			DATE NOT NULL,
    foreign key (id_persona) references persona(id_persona),
    foreign key (id_TipoLic) references tipo_licencia(id_TipoLic),
    unique (id_persona, id_TipoLic)
);

-- ---------------------------------------------------------------------
-- Tabla: examen
-- Se pide examen teórico, práctico y de la vista para la
-- primera licencia. Se guarda como historial ligado a la licencia.
-- ---------------------------------------------------------------------
CREATE TABLE examen (
	id_examen			INT auto_increment primary KEY,
    id_licencia			INT NOT NULL,
    id_TipoEx			INT NOT NULL,
    fecha_examen		DATE NOT NULL,
    resultado			ENUM('Aprobado','Reprobado') NOT NULL,
    foreign key (id_licencia) references licencia(id_licencia),
    foreign key (id_TipoEx) references tipo_examen(id_TipoEx)
);

-- ---------------------------------------------------------------------
-- Tabla: carta_menor
-- Se pide carta de padre cuando el titular es menor de edad.
-- Relación 1:1 opcional con licencia (solo existe si aplica).
-- ---------------------------------------------------------------------
CREATE TABLE carta_menor (
	id_carta			INT auto_increment primary KEY,
    id_licencia			INT NOT NULL UNIQUE,
    nombre_padre		varchar(100) NOT NULL,
    dpi_padre			varchar(13) NOT NULL,
    fecha_autoriza		DATE NOT NULL,
    foreign key (id_licencia) references licencia(id_licencia)
);

-- ---------------------------------------------------------------------
-- Tabla: renovacion
-- Se pide que la licencia se renueva por años (máximo 5) y se hace
-- un pago según la cantidad de años renovados.
-- ---------------------------------------------------------------------
CREATE TABLE renovacion (
	id_renovacion		INT auto_increment PRIMARY KEY,
    id_licencia			INT NOT NULL,
    fecha_renova		DATE NOT NULL,
    anios_renovados		INT NOT NULL,
    fecha_venci_new		DATE NOT NULL,
    foreign key (id_licencia) references licencia(id_licencia),
    CHECK (anios_renovados between 1 AND 5)
);

-- ---------------------------------------------------------------------
-- Tabla: pago
-- Pago asociado a cada renovación, según la cantidad de años.
-- ---------------------------------------------------------------------
CREATE TABLE pago (
	id_pago				INT auto_increment primary KEY,
    id_renovacion		INT NOT NULL UNIQUE,
    monto				decimal(8,2) NOT NULL,
    fecha_pago			DATE NOT NULL,
    foreign key (id_renovacion) references renovacion(id_renovacion)
);

-- =====================================================================
-- DATOS DE PRUEBA
-- =====================================================================
INSERT INTO tipo_licencia (codigo, descripcion) VALUES
('A', 'Vehículos de carga pesada'),
('B', 'Vehículos de transporte'),
('C', 'Automóviles'),
('M', 'Motocicletas');

INSERT INTO tipo_examen (nombre) VALUES
('Teórico'),
('Práctico'),
('Visual');

INSERT INTO persona (primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, dpi, fecha_nac) VALUES
('Ana', 'Lucía', 'Pérez', 'García', '1234567890101', '2000-07-21'),
('Carlos', NULL, 'Ramírez', 'López', '2345678901012', '2008-03-15');

INSERT INTO licencia (num_licencia, id_persona, id_TipoLic, fecha_emision, fecha_venci) VALUES
('LIC-0003', 1, 1, '2025-08-01', DATE_ADD(CURDATE(), INTERVAL 15 DAY)),
('LIC-0001', 1, 2, '2024-07-21', '2025-07-21'),
('LIC-0002', 2, 1, '2024-03-15', '2025-03-15');

INSERT INTO examen (id_licencia, id_TipoEx, fecha_examen, resultado) VALUES
(1, 1, '2024-07-10', 'Aprobado'),
(1, 2, '2024-07-12', 'Aprobado'),
(1, 3, '2024-07-13', 'Aprobado'),
(2, 1, '2024-03-01', 'Aprobado'),
(2, 2, '2024-03-05', 'Aprobado'),
(2, 3, '2024-03-06', 'Aprobado');

-- Carlos es menor de edad, requiere carta de responsabilidad
INSERT INTO carta_menor (id_licencia, nombre_padre, dpi_padre, fecha_autoriza) VALUES
(2, 'María López', '3456789012345', '2024-03-01');

INSERT INTO renovacion (id_licencia, fecha_renova, anios_renovados, fecha_venci_new) VALUES
(1, '2025-07-15', 3, '2028-07-21');

INSERT INTO pago (id_renovacion, monto, fecha_pago) VALUES
(1, 270.00, '2025-07-15');

-- =====================================================================
-- CONSULTAS DE EJEMPLO
-- =====================================================================
-- 1. Lista de personas con su tipo de licencia y vencimiento
SELECT p.primer_nombre, p.primer_apellido, t.descripcion AS tipo_licencia, l.fecha_venci
FROM persona p
JOIN licencia l ON p.id_persona = l.id_persona
JOIN tipo_licencia t ON l.id_TipoLic = t.id_TipoLic;

-- 2. Historial de exámenes de una licencia específica
SELECT l.num_licencia, te.nombre AS tipo_examen, e.fecha_examen, e.resultado
FROM examen e
JOIN licencia l ON e.id_licencia = l.id_licencia
JOIN tipo_examen te ON e.id_TipoEx = te.id_TipoEx
WHERE l.num_licencia = 'LIC-0001';

-- 3. Licencias que pertenecen a menores de edad (tienen carta de menor de edad)
SELECT p.primer_nombre, p.primer_apellido, l.num_licencia, cm.nombre_padre
FROM carta_menor cm
JOIN licencia l ON cm.id_licencia = l.id_licencia
JOIN persona p ON l.id_persona = p.id_persona;

-- 4. Total pagado en renovaciones por persona
SELECT p.primer_nombre, p.primer_apellido, SUM(pg.monto) AS total_pagado
FROM pago pg
JOIN renovacion r ON pg.id_renovacion = r.id_renovacion
JOIN licencia l ON r.id_licencia = l.id_licencia
JOIN persona p ON l.id_persona = p.id_persona
GROUP BY p.id_persona;

-- 5. Licencias próxima a vencer (dentro de los próximos 30 días)
SELECT p.primer_nombre, p.primer_apellido, l.num_licencia, l.fecha_venci
FROM licencia l
JOIN persona p ON l.id_persona = p.id_persona
WHERE l.fecha_venci BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);