require('dotenv').config();
const mysql = require('mysql2/promise');

async function registrarSalidaPrueba() {
  const conexion = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
  });

  const cantidadSalida = 40.00;
  const codigoLote = 'LOTE-2026-A01';

  try {
    await conexion.beginTransaction();

    const [[lote]] = await conexion.query(
      `SELECT id_lote, id_insumo, id_bodega, cantidad_disponible, estado
       FROM lotes_insumo
       WHERE codigo_lote = ?
       FOR UPDATE`,
      [codigoLote]
    );

    if (!lote) {
      throw new Error(`No se encontró el lote ${codigoLote}`);
    }

    if (lote.estado !== 'DISPONIBLE' || Number(lote.cantidad_disponible) < cantidadSalida) {
      throw new Error('Stock insuficiente o lote no disponible para salida');
    }

    await conexion.query(
      `UPDATE lotes_insumo
       SET cantidad_disponible = cantidad_disponible - ?
       WHERE id_lote = ?`,
      [cantidadSalida, lote.id_lote]
    );

    await conexion.query(
      `UPDATE insumos
       SET stock_actual = stock_actual - ?
       WHERE id_insumo = ?`,
      [cantidadSalida, lote.id_insumo]
    );

    await conexion.query(
      `INSERT INTO movimientos_inventario (
         id_insumo, id_bodega, id_lote, id_proveedor, tipo_movimiento,
         cantidad, documento_soporte, destino_o_area, responsable, observacion
       ) VALUES (?, ?, ?, NULL, 'SALIDA', ?, ?, ?, ?, ?)`,
      [
        lote.id_insumo,
        lote.id_bodega,
        lote.id_lote,
        cantidadSalida,
        'VAL-2026-001',
        'Lote de cultivo - Aplicacion edafica',
        'Jhony Soto',
        'Salida de prueba de fertilizante desde lote inicial'
      ]
    );

    await conexion.commit();
    console.log(`Salida de ${cantidadSalida} KG registrada en ${codigoLote}.`);
  } catch (error) {
    await conexion.rollback();
    console.error('Error al registrar salida (se revirtieron cambios):', error.message);
  } finally {
    await conexion.end();
  }
}

registrarSalidaPrueba();
