USE inventario_agricola;

CREATE TABLE IF NOT EXISTS herramientas (
  id_herramienta INT AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(30) NOT NULL UNIQUE,
  nombre VARCHAR(120) NOT NULL,
  categoria VARCHAR(60) NULL,
  id_bodega INT NOT NULL,
  estado_fisico ENUM('BUENA', 'EN_REPARACION', 'DANADA') NOT NULL DEFAULT 'BUENA',
  disponibilidad ENUM('DISPONIBLE', 'PRESTADA') NOT NULL DEFAULT 'DISPONIBLE',
  observacion TEXT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_herramientas_bodega
    FOREIGN KEY (id_bodega) REFERENCES bodegas(id_bodega)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS prestamos_herramientas (
  id_prestamo INT AUTO_INCREMENT PRIMARY KEY,
  id_herramienta INT NOT NULL,
  responsable_entrega VARCHAR(100) NOT NULL,
  recibido_por VARCHAR(100) NOT NULL,
  area_o_finca VARCHAR(120) NOT NULL,
  fecha_prestamo TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_devolucion_estimada DATE NULL,
  fecha_devolucion_real TIMESTAMP NULL,
  estado_prestamo ENUM('ACTIVO', 'DEVUELTO') NOT NULL DEFAULT 'ACTIVO',
  novedad TEXT NULL,
  CONSTRAINT fk_prestamos_herramienta
    FOREIGN KEY (id_herramienta) REFERENCES herramientas(id_herramienta)
) ENGINE=InnoDB;

-- Datos iniciales de prueba para herramientas
INSERT IGNORE INTO herramientas (codigo, nombre, categoria, id_bodega, estado_fisico, disponibilidad, observacion)
VALUES
  ('HER-001', 'Bomba de Espalda Manual 20L', 'Fumigación', 1, 'BUENA', 'DISPONIBLE', 'Boquilla regulable revisada'),
  ('HER-002', 'Tijera Podadora de Mano', 'Poda', 1, 'BUENA', 'DISPONIBLE', 'Hoja afilada'),
  ('HER-003', 'Machete Rula 22 Pulgadas', 'Limpieza y Roza', 1, 'BUENA', 'DISPONIBLE', 'Con funda protectora');
