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


async function obtenerCatalogos() {
  const [insumos] = await pool.query(
    'SELECT id_insumo, codigo, nombre, unidad_medida FROM insumos WHERE activo = 1 ORDER BY nombre ASC'
  );
  const [bodegas] = await pool.query(
    'SELECT id_bodega, nombre, ubicacion FROM bodegas WHERE activo = 1 ORDER BY nombre ASC'
  );
  const [proveedores] = await pool.query(
    'SELECT id_proveedor, nit_o_doc, razon_social AS nombre FROM proveedores WHERE activo = 1 ORDER BY razon_social ASC'
  );
  return { insumos, bodegas, proveedores };
}


async function obtenerMovimientos({ tipo, codigoLote } = {}) {
  let sql = `
    SELECT
      m.id_movimiento,
      m.tipo_movimiento,
      m.cantidad,
      m.documento_soporte,
      m.destino_o_area,
      m.responsable,
      m.fecha_movimiento,
      m.observacion,
      i.codigo AS codigo_insumo,
      i.nombre AS insumo,
      i.unidad_medida,
      b.nombre AS bodega,
      l.codigo_lote,
      p.razon_social AS proveedor
    FROM movimientos_inventario m
    LEFT JOIN insumos i ON m.id_insumo = i.id_insumo
    LEFT JOIN bodegas b ON m.id_bodega = b.id_bodega
    LEFT JOIN lotes_insumo l ON m.id_lote = l.id_lote
    LEFT JOIN proveedores p ON m.id_proveedor = p.id_proveedor
    WHERE 1=1
  `;
  const params = [];
  if (tipo && String(tipo).trim() !== '') {
    sql += ' AND m.tipo_movimiento = ?';
    params.push(String(tipo).trim());
  }
  if (codigoLote && String(codigoLote).trim() !== '') {
    sql += ' AND l.codigo_lote LIKE ?';
    params.push('%' + String(codigoLote).trim() + '%');
  }
  sql += ' ORDER BY m.id_movimiento DESC';
  const [rows] = await pool.query(sql, params);
  return Array.isArray(rows) ? rows : [];
}

async function registrarEntradaLote(payload = {}) {
  const {
    idInsumo, id_insumo,
    idBodega, id_bodega,
    idProveedor, id_proveedor,
    codigoLote, codigo_lote,
    cantidad, cantidadEntrada,
    fechaVencimiento, fecha_vencimiento,
    documentoSoporte, documento_soporte,
    responsable,
    observacion
  } = payload;

  const insumoId = Number(idInsumo || id_insumo);
  const bodegaId = Number(idBodega || id_bodega);
  const proveedorId = (idProveedor || id_proveedor) ? Number(idProveedor || id_proveedor) : null;
  const loteCodigo = String(codigoLote || codigo_lote || '').trim();
  const cant = Number(cantidad || cantidadEntrada);
  const venc = (fechaVencimiento || fecha_vencimiento) || null;
  const docSop = (documentoSoporte || documento_soporte) || null;
  const resp = responsable || null;
  const obs = observacion || null;

  if (!insumoId || !bodegaId || !loteCodigo || !cant || cant <= 0) {
    throw new Error('Datos incompletos o cantidad inválida para registrar entrada por lote');
  }

  const conexion = await pool.getConnection();
  try {
    await conexion.beginTransaction();

    const [resLote] = await conexion.query(
      `INSERT INTO lotes_insumo (
         id_insumo, id_bodega, codigo_lote, fecha_fabricacion,
         fecha_vencimiento, cantidad_disponible, estado
       ) VALUES (?, ?, ?, NULL, ?, ?, 'DISPONIBLE')`,
      [insumoId, bodegaId, loteCodigo, venc, cant]
    );

    const idLoteInsertado = resLote.insertId;

    await conexion.query(
      `INSERT INTO movimientos_inventario (
         id_insumo, id_bodega, id_lote, id_proveedor, tipo_movimiento,
         cantidad, documento_soporte, destino_o_area, responsable,
         fecha_movimiento, observacion
       ) VALUES (?, ?, ?, ?, 'ENTRADA', ?, ?, NULL, ?, NOW(), ?)`,
      [insumoId, bodegaId, idLoteInsertado, proveedorId, cant, docSop, resp, obs]
    );

    await conexion.query(
      'UPDATE insumos SET stock_actual = COALESCE(stock_actual, 0) + ? WHERE id_insumo = ?',
      [cant, insumoId]
    );

    await conexion.commit();
    return { idLote: idLoteInsertado, codigoLote: loteCodigo, cantidad: cant, cantidadAgregada: cant, cantidadEntrada: cant };
  } catch (err) {
    await conexion.rollback();
    throw err;
  } finally {
    conexion.release();
  }
}

async function obtenerHerramientas() {
  const [rows] = await pool.query(`
    SELECT
      h.id_herramienta,
      h.codigo,
      h.nombre,
      h.categoria,
      h.id_bodega,
      b.nombre AS bodega,
      h.estado_fisico,
      h.disponibilidad,
      h.observacion,
      h.activo
    FROM herramientas h
    LEFT JOIN bodegas b ON h.id_bodega = b.id_bodega
    WHERE h.activo = 1 OR h.activo IS NULL
    ORDER BY h.id_herramienta DESC
  `);
  return Array.isArray(rows) ? rows : [];
}

async function obtenerPrestamosActivos() {
  const [rows] = await pool.query(`
    SELECT
      p.id_prestamo,
      p.id_herramienta,
      h.codigo AS codigo_herramienta,
      h.nombre AS herramienta,
      p.responsable_entrega,
      p.recibido_por,
      p.area_o_finca,
      p.fecha_prestamo,
      p.fecha_devolucion_estimada,
      p.fecha_devolucion_real,
      p.estado_prestamo,
      p.novedad
    FROM prestamos_herramientas p
    LEFT JOIN herramientas h ON p.id_herramienta = h.id_herramienta
    WHERE p.estado_prestamo = 'ACTIVO' OR p.fecha_devolucion_real IS NULL
    ORDER BY p.id_prestamo DESC
  `);
  return Array.isArray(rows) ? rows : [];
}

async function registrarHerramienta(payload = {}) {
  const {
    codigo,
    nombre,
    categoria,
    idBodega, id_bodega,
    estadoFisico, estado_fisico,
    observacion
  } = payload;

  const cod = String(codigo || '').trim();
  const nom = String(nombre || '').trim();
  const cat = String(categoria || 'General').trim();
  const bodId = Number(idBodega || id_bodega) || null;
  const estFis = String(estadoFisico || estado_fisico || 'BUENO').trim();
  const obs = observacion || null;

  if (!cod || !nom) {
    throw new Error('Código y nombre de herramienta son obligatorios');
  }

  const [res] = await pool.query(
    `INSERT INTO herramientas (
       codigo, nombre, categoria, id_bodega, estado_fisico,
       disponibilidad, observacion, activo
     ) VALUES (?, ?, ?, ?, ?, 'DISPONIBLE', ?, 1)`,
    [cod, nom, cat, bodId, estFis, obs]
  );

  return { idHerramienta: res.insertId, codigo: cod, nombre: nom, disponibilidad: 'DISPONIBLE' };
}

async function registrarPrestamoHerramienta(payload = {}) {
  const {
    idHerramienta, id_herramienta,
    responsableEntrega, responsable_entrega,
    recibidoPor, recibido_por,
    areaOFinca, area_o_finca,
    fechaDevolucionEstimada, fecha_devolucion_estimada,
    novedad
  } = payload;

  const herrId = Number(idHerramienta || id_herramienta);
  const respEnt = String(responsableEntrega || responsable_entrega || "").trim();
  const recPor = String(recibidoPor || recibido_por || "").trim();
  const area = (areaOFinca || area_o_finca) || null;
  const fechaEst = (fechaDevolucionEstimada || fecha_devolucion_estimada) || null;
  const nov = novedad || null;

  if (!herrId || !recPor) {
    throw new Error("Herramienta y persona que recibe son obligatorios para el préstamo");
  }

  const conexion = await pool.getConnection();
  try {
    await conexion.beginTransaction();

    const [hRows] = await conexion.query(
      "SELECT codigo, nombre FROM herramientas WHERE id_herramienta = ?",
      [herrId]
    );
    const herrInfo = hRows[0] || {};
    const etiquetaHerramienta = herrInfo.codigo
      ? (herrInfo.codigo + " - " + (herrInfo.nombre || ""))
      : (herrInfo.nombre || String(herrId));

    const [resPrestamo] = await conexion.query(
      `INSERT INTO prestamos_herramientas (
         id_herramienta, responsable_entrega, recibido_por, area_o_finca,
         fecha_prestamo, fecha_devolucion_estimada, fecha_devolucion_real,
         estado_prestamo, novedad
       ) VALUES (?, ?, ?, ?, NOW(), ?, NULL, 'ACTIVO', ?)`,
      [herrId, respEnt || "Bodega", recPor, area, fechaEst, nov]
    );

    await conexion.query(
      "UPDATE herramientas SET disponibilidad = 'PRESTADA' WHERE id_herramienta = ?",
      [herrId]
    );

    await conexion.commit();
    return {
      idPrestamo: resPrestamo.insertId,
      idHerramienta: herrId,
      codigo: herrInfo.codigo || "",
      nombre: herrInfo.nombre || "",
      herramienta: etiquetaHerramienta,
      recibidoPor: recPor,
      recibido_por: recPor,
      responsableEntrega: respEnt || "Bodega",
      estadoPrestamo: "ACTIVO"
    };
  } catch (err) {
    await conexion.rollback();
    throw err;
  } finally {
    conexion.release();
  }
}

async function registrarDevolucionHerramienta(payload = {}) {
  const {
    idPrestamo, id_prestamo,
    idHerramienta, id_herramienta,
    estadoFisico, estado_fisico,
    novedad
  } = payload;

  const prestamoId = Number(idPrestamo || id_prestamo);
  const herrIdInput = Number(idHerramienta || id_herramienta);
  const estFis = (estadoFisico || estado_fisico) || null;
  const nov = novedad || null;

  if (!prestamoId && !herrIdInput) {
    throw new Error('Debe indicar el préstamo o la herramienta a devolver');
  }

  const conexion = await pool.getConnection();
  try {
    await conexion.beginTransaction();

    let targetPrestamoId = prestamoId;
    let targetHerrId = herrIdInput;

    if (targetPrestamoId) {
      const [rows] = await conexion.query(
        'SELECT id_prestamo, id_herramienta FROM prestamos_herramientas WHERE id_prestamo = ?',
        [targetPrestamoId]
      );
      if (!rows.length) throw new Error('Préstamo no encontrado');
      targetHerrId = targetHerrId || rows[0].id_herramienta;
    } else {
      const [rows] = await conexion.query(
        "SELECT id_prestamo, id_herramienta FROM prestamos_herramientas WHERE id_herramienta = ? AND estado_prestamo = 'ACTIVO' ORDER BY id_prestamo DESC LIMIT 1",
        [targetHerrId]
      );
      if (!rows.length) throw new Error('No hay préstamo activo para esta herramienta');
      targetPrestamoId = rows[0].id_prestamo;
    }

    await conexion.query(
      `UPDATE prestamos_herramientas
       SET fecha_devolucion_real = NOW(),
           estado_prestamo = 'DEVUELTO',
           novedad = COALESCE(?, novedad)
       WHERE id_prestamo = ?`,
      [nov, targetPrestamoId]
    );

    if (targetHerrId) {
      if (estFis) {
        await conexion.query(
          "UPDATE herramientas SET disponibilidad = 'DISPONIBLE', estado_fisico = ? WHERE id_herramienta = ?",
          [estFis, targetHerrId]
        );
      } else {
        await conexion.query(
          "UPDATE herramientas SET disponibilidad = 'DISPONIBLE' WHERE id_herramienta = ?",
          [targetHerrId]
        );
      }
    }

    await conexion.commit();
    const [hAfter] = await conexion.query("SELECT estado_fisico, disponibilidad FROM herramientas WHERE id_herramienta = ?", [targetHerrId]);
    const infoAfter = hAfter[0] || {};
    const finalEstado = estFis || infoAfter.estado_fisico || "DISPONIBLE";
    return {
      idPrestamo: targetPrestamoId,
      idHerramienta: targetHerrId,
      estadoPrestamo: "DEVUELTO",
      estadoFinal: finalEstado,
      estado_final: finalEstado,
      estadoFisico: infoAfter.estado_fisico || finalEstado,
      disponibilidad: infoAfter.disponibilidad || "DISPONIBLE"
    };
  } catch (err) {
    await conexion.rollback();
    throw err;
  } finally {
    conexion.release();
  }
}

module.exports = {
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
};
