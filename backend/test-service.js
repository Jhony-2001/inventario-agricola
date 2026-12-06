const pool = require('./db');
const { obtenerLotesDisponibles } = require('./inventarioService');

async function probarServicio() {
  try {
    const lotes = await obtenerLotesDisponibles();
    console.table(lotes);
  } catch (error) {
    console.error('Error al probar servicio:', error.message);
  } finally {
    await pool.end();
  }
}

probarServicio();
