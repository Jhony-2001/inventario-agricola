const pool = require('./db');

async function probarPool() {
  try {
    const [filas] = await pool.query(
      'SELECT COUNT(*) AS total_movimientos FROM movimientos_inventario'
    );
    console.log('Pool listo. Total movimientos registrados:', filas[0].total_movimientos);
  } catch (error) {
    console.error('Error al usar el pool:', error.message);
  } finally {
    await pool.end();
  }
}

probarPool();
