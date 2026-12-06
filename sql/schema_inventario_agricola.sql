USE inventario_agricola;

CREATE TABLE IF NOT EXISTS bodegas (
    id_bodega INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(150),
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nit_o_doc VARCHAR(30) NOT NULL UNIQUE,
    razon_social VARCHAR(140) NOT NULL,
    telefono VARCHAR(30),
    correo VARCHAR(100),
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS insumos (
    id_insumo INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(40) NOT NULL UNIQUE,
    nombre VARCHAR(120) NOT NULL,
    tipo_insumo ENUM('FERTILIZANTE', 'AGROQUIMICO', 'BIOINSUMO', 'EPP', 'HERRAMIENTA', 'OTRO') NOT NULL,
    categoria VARCHAR(60) NOT NULL,
    unidad_medida VARCHAR(20) NOT NULL,
    referencia_tecnica VARCHAR(120),
    stock_actual DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    stock_minimo DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    controla_vencimiento BOOLEAN NOT NULL DEFAULT FALSE,
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS lotes_insumo (
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_insumo INT NOT NULL,
    id_bodega INT NOT NULL,
    codigo_lote VARCHAR(60) NOT NULL,
    fecha_fabricacion DATE NULL,
    fecha_vencimiento DATE NULL,
    cantidad_disponible DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    estado ENUM('DISPONIBLE', 'CUARENTENA', 'VENCIDO', 'AGOTADO') NOT NULL DEFAULT 'DISPONIBLE',
    CONSTRAINT fk_lote_insumo FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo),
    CONSTRAINT fk_lote_bodega FOREIGN KEY (id_bodega) REFERENCES bodegas(id_bodega),
    CONSTRAINT uq_lote_insumo_bodega UNIQUE (id_insumo, id_bodega, codigo_lote)
);

CREATE TABLE IF NOT EXISTS movimientos_inventario (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_insumo INT NOT NULL,
    id_bodega INT NOT NULL,
    id_lote INT NULL,
    id_proveedor INT NULL,
    tipo_movimiento ENUM('ENTRADA', 'SALIDA', 'AJUSTE', 'DEVOLUCION') NOT NULL,
    cantidad DECIMAL(12,2) NOT NULL,
    documento_soporte VARCHAR(80),
    destino_o_area VARCHAR(120),
    responsable VARCHAR(100),
    fecha_movimiento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    observacion VARCHAR(255),
    CONSTRAINT fk_mov_insumo FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo),
    CONSTRAINT fk_mov_bodega FOREIGN KEY (id_bodega) REFERENCES bodegas(id_bodega),
    CONSTRAINT fk_mov_lote FOREIGN KEY (id_lote) REFERENCES lotes_insumo(id_lote),
    CONSTRAINT fk_mov_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor)
);
