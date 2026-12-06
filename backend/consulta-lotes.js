require('dotenv').config();
const mysql = require('mysql2/promise');

async function consultarLotes() {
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
    `);

    console.table(filas);
  } catch (error) {
    console.error('Error en consulta:', error.message);
  } finally {
    await conexion.end();
  }
}

consultarLotes();
