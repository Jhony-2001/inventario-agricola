const pool = require('./db');

async function obtenerLotesDisponibles() {
  const [filas] = await pool.query(`
    SELECT
      l.id_lote,
      l.codigo_lote,
      i.codigo AS codigo_insumo,
      i.nombre AS insumo,
      b.nombre AS bodega,
      l.cantidad_disponible,
      i.unidad_medida,
      l.fecha_vencimiento,
      l.estado
    FROM lotes_insumo l
    INNER JOIN insumos i ON l.id_insumo = i.id_insumo
    INNER JOIN bodegas b ON l.id_bodega = b.id_bodega
    ORDER BY l.id_lote ASC
  `);

  return filas;
}

async function registrarSalidaLote({
  codigoLote,
  cantidad,
  documentoSoporte,
  destinoOArea,
  responsable,
  observacion
}) {
  const cantidadSalida = Number(cantidad);
  if (!codigoLote || Number.isNaN(cantidadSalida) || cantidadSalida <= 0) {
    throw new Error('Código de lote y cantidad positiva son obligatorios');
  }

  const conexion = await pool.getConnection();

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

    const [resultadoMov] = await conexion.query(
      `INSERT INTO movimientos_inventario (
         id_insumo, id_bodega, id_lote, id_proveedor, tipo_movimiento,
         cantidad, documento_soporte, destino_o_area, responsable, observacion
       ) VALUES (?, ?, ?, NULL, 'SALIDA', ?, ?, ?, ?, ?)`,
      [
        lote.id_insumo,
        lote.id_bodega,
        lote.id_lote,
        cantidadSalida,
        documentoSoporte || null,
        destinoOArea || null,
        responsable || null,
        observacion || null
      ]
    );

    await conexion.commit();

    return {
      idMovimiento: resultadoMov.insertId,
      codigoLote,
      cantidadSalida,
      saldoRestanteLote: Number(lote.cantidad_disponible) - cantidadSalida
    };
  } catch (error) {
    await conexion.rollback();
    throw error;
  } finally {
    conexion.release();
  }
}

module.exports = {
  obtenerLotesDisponibles,
  registrarSalidaLote
};
