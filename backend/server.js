const path = require('path');
const express = require('express');
require('dotenv').config();

const {
  obtenerLotesDisponibles,
  obtenerCatalogos,
  obtenerMovimientos,
  registrarEntradaLote,
  registrarSalidaLote,
  obtenerHerramientas,
  obtenerPrestamosActivos,
  registrarHerramienta,
  registrarPrestamoHerramienta,
  registrarDevolucionHerramienta
} = require('./inventarioService');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// Catálogos para formularios
app.get('/api/catalogos', async (req, res) => {
  try {
    const data = await obtenerCatalogos();
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Lotes de insumos
app.get('/api/lotes', async (req, res) => {
  try {
    const filas = await obtenerLotesDisponibles();
    res.json(filas);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Movimientos de insumos
app.get('/api/movimientos', async (req, res) => {
  try {
    const { tipo, codigoLote } = req.query;
    const filas = await obtenerMovimientos({ tipo, codigoLote });
    res.json(filas);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Registrar entrada de lote
app.post('/api/entradas', async (req, res) => {
  try {
    const resultado = await registrarEntradaLote(req.body);
    res.status(201).json({ mensaje: 'Entrada registrada correctamente', data: resultado });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Registrar salida de lote
app.post('/api/salidas', async (req, res) => {
  try {
    const resultado = await registrarSalidaLote(req.body);
    res.status(201).json({ mensaje: 'Salida registrada correctamente', data: resultado });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Herramientas y préstamos
app.get('/api/herramientas', async (req, res) => {
  try {
    const [herramientas, prestamosActivos] = await Promise.all([
      obtenerHerramientas(),
      obtenerPrestamosActivos()
    ]);
    res.json({ herramientas, prestamosActivos });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/herramientas', async (req, res) => {
  try {
    const resultado = await registrarHerramienta(req.body);
    res.status(201).json({ mensaje: 'Herramienta registrada correctamente', data: resultado });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

app.post('/api/herramientas/prestamos', async (req, res) => {
  try {
    const resultado = await registrarPrestamoHerramienta(req.body);
    res.status(201).json({ mensaje: 'Préstamo de herramienta registrado', data: resultado });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

app.post('/api/herramientas/devoluciones', async (req, res) => {
  try {
    const resultado = await registrarDevolucionHerramienta(req.body);
    res.status(201).json({ mensaje: 'Devolución de herramienta registrada', data: resultado });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

app.listen(PORT, () => {
  console.log(`Servidor de Inventario Agrícola corriendo en http://localhost:${PORT}`);
});
