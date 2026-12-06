require('dotenv').config();
const mysql = require('mysql2/promise');

async function consultarMovimientos() {
  const conexion = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
  });

  try {
    const [filas] = await conexion.query(`
      SELECT
        m.id_movimiento,
        m.tipo_movimiento,
        m.cantidad,
        i.unidad_medida,
        l.codigo_lote,
        i.nombre AS insumo,
        b.nombre AS bodega,
        m.documento_soporte,
        m.destino_o_area,
        m.responsable,
        m.fecha_movimiento
      FROM movimientos_inventario m
      INNER JOIN insumos i ON m.id_insumo = i.id_insumo
      INNER JOIN bodegas b ON m.id_bodega = b.id_bodega
      LEFT JOIN lotes_insumo l ON m.id_lote = l.id_lote
      ORDER BY m.id_movimiento ASC
    `);

    console.table(filas);
  } catch (error) {
    console.error('Error al consultar movimientos:', error.message);
  } finally {
    await conexion.end();
  }
}

consultarMovimientos();
