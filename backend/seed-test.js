require('dotenv').config();
const mysql = require('mysql2/promise');

async function poblarDatos() {
  const conexion = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
  });

  try {
    await conexion.beginTransaction();

    // 1. Bodega
    await conexion.query(
      `INSERT INTO bodegas (nombre, ubicacion, activo)
       VALUES (?, ?, ?)`,
      ['Bodega Central Insumos', 'Finca Principal - Sector Norte', true]
    );
    const [[bodega]] = await conexion.query('SELECT LAST_INSERT_ID() AS id');

    // 2. Proveedor
    await conexion.query(
      `INSERT INTO proveedores (nit_o_doc, razon_social, telefono, correo, activo)
       VALUES (?, ?, ?, ?, ?)`,
      ['900123456-7', 'AgroInsumos del Valle S.A.S.', '3105550199', 'ventas@agroinsumosvalle.co', true]
    );
    const [[proveedor]] = await conexion.query('SELECT LAST_INSERT_ID() AS id');

    // 3. Insumo (fertilizante con control de vencimiento)
    await conexion.query(
      `INSERT INTO insumos (
         codigo, nombre, tipo_insumo, categoria, unidad_medida,
         referencia_tecnica, stock_actual, stock_minimo, controla_vencimiento, activo
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        'FER-001',
        'NPK 15-15-15 Granulado',
        'FERTILIZANTE',
        'Edafico',
        'KG',
        'Saco x 50 kg - Formula balanceada',
        250.00,
        50.00,
        true,
        true
      ]
    );
    const [[insumo]] = await conexion.query('SELECT LAST_INSERT_ID() AS id');

    // 4. Lote del insumo en la bodega
    await conexion.query(
      `INSERT INTO lotes_insumo (
         id_insumo, id_bodega, codigo_lote, fecha_fabricacion,
         fecha_vencimiento, cantidad_disponible, estado
       ) VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        insumo.id,
        bodega.id,
        'LOTE-2026-A01',
        '2026-08-15',
        '2027-08-15',
        250.00,
        'DISPONIBLE'
      ]
    );
    const [[lote]] = await conexion.query('SELECT LAST_INSERT_ID() AS id');

    // 5. Movimiento inicial de entrada
    await conexion.query(
      `INSERT INTO movimientos_inventario (
         id_insumo, id_bodega, id_lote, id_proveedor, tipo_movimiento,
         cantidad, documento_soporte, destino_o_area, responsable, observacion
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        insumo.id,
        bodega.id,
        lote.id,
        proveedor.id,
        'ENTRADA',
        250.00,
        'REM-1042',
        'Bodega Central Insumos',
        'Jhony Soto',
        'Ingreso inicial de prueba en entorno SENA'
      ]
    );

    await conexion.commit();
    console.log('Datos de prueba insertados correctamente.');
  } catch (error) {
    await conexion.rollback();
    console.error('Error al insertar datos de prueba:', error.message);
  } finally {
    await conexion.end();
  }
}

poblarDatos();
