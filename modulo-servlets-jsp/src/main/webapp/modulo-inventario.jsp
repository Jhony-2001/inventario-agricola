<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.agro.modelo.Insumo" %>
<%@ page import="com.agro.modelo.MovimientoLote" %>
<%@ page import="com.agro.modelo.HerramientaItem" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Inventario Agrícola — Módulos Servlets y JSP</title>
  <style>
    :root {
      --bg: #eef3ef;
      --surface: #ffffff;
      --surface-soft: #f7faf8;
      --primary: #195334;
      --primary-dark: #103a24;
      --primary-hover: #14442a;
      --accent: #3b8259;
      --accent-soft: #e4f2ea;
      --text: #18231d;
      --muted: #55665c;
      --border: #d4dfd8;
      --ok-bg: #e3f4ea;
      --ok-text: #12522c;
      --warn-bg: #fff3d6;
      --warn-text: #7a4900;
      --err-bg: #fde8ea;
      --err-text: #841d26;
      --shadow-sm: 0 2px 6px rgba(16, 58, 36, 0.05);
      --shadow-md: 0 8px 22px rgba(16, 58, 36, 0.08);
      --radius: 12px;
    }
    *, *::before, *::after {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
      font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
    }
    body {
      background: radial-gradient(circle at top right, rgba(59, 130, 89, 0.10), transparent 36%), var(--bg);
      color: var(--text);
      line-height: 1.5;
      min-height: 100vh;
    }
    header {
      background: linear-gradient(135deg, var(--primary-dark) 0%, var(--primary) 58%, #236b44 100%);
      color: #fff;
      padding: 1.2rem 1.75rem;
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: center;
      gap: 1rem;
      box-shadow: var(--shadow-md);
      border-bottom: 1px solid rgba(255, 255, 255, 0.12);
    }
    .brand { display: flex; align-items: center; gap: 0.9rem; }
    .brand-mark {
      width: 46px; height: 46px; border-radius: 11px;
      background: #f4fbf7; color: var(--primary-dark);
      border: 2px solid rgba(255, 255, 255, 0.85);
      display: grid; place-items: center; font-weight: 850; font-size: 0.92rem;
      letter-spacing: 0.04em; flex-shrink: 0; box-shadow: 0 3px 10px rgba(0, 0, 0, 0.16);
    }
    header h1 { font-size: 1.3rem; font-weight: 750; letter-spacing: -0.01em; }
    header .subtitle { display: block; font-size: 0.86rem; color: rgba(255, 255, 255, 0.88); margin-top: 0.1rem; }
    .env-pill {
      display: inline-flex; align-items: center; gap: 0.45rem;
      background: rgba(255, 255, 255, 0.14); border: 1px solid rgba(255, 255, 255, 0.24);
      color: #fff; padding: 0.42rem 0.85rem; border-radius: 999px; font-size: 0.82rem; font-weight: 600;
    }
    .env-dot {
      width: 8px; height: 8px; border-radius: 50%;
      background: #7ef0a8; box-shadow: 0 0 8px rgba(126, 240, 168, 0.9);
    }
    nav {
      background: var(--surface); border-bottom: 1px solid var(--border);
      padding: 0 1.5rem; display: flex; gap: 0.4rem; overflow-x: auto; box-shadow: var(--shadow-sm);
    }
    .tab-btn {
      background: none; border: none; border-bottom: 3px solid transparent;
      padding: 0.95rem 1.1rem; font-size: 0.92rem; font-weight: 650;
      color: var(--muted); cursor: pointer; white-space: nowrap;
      transition: color 0.18s ease, border-color 0.18s ease, background-color 0.18s ease;
      border-radius: 8px 8px 0 0;
    }
    .tab-btn:hover { color: var(--primary); background: var(--surface-soft); }
    .tab-btn.active { color: var(--primary); border-bottom-color: var(--primary); background: rgba(25, 83, 52, 0.04); }
    #alerta { max-width: 1220px; margin: 1rem auto 0; padding: 0 1.25rem; }
    .msg { padding: 0.8rem 1.05rem; border-radius: 10px; font-size: 0.9rem; font-weight: 550; box-shadow: var(--shadow-sm); }
    .msg.ok { background: var(--ok-bg); color: var(--ok-text); border: 1px solid #b5e0c5; }
    .msg.err { background: var(--err-bg); color: var(--err-text); border: 1px solid #f2bec3; }
    main { max-width: 1220px; margin: 1.35rem auto 2.5rem; padding: 0 1.25rem; }
    .panel { display: none; animation: fadePanel 0.2s ease; }
    .panel.active { display: block; }
    @keyframes fadePanel { from { opacity: 0.4; transform: translateY(3px); } to { opacity: 1; transform: translateY(0); } }
    .kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 1rem; margin-bottom: 1.25rem; }
    .kpi-card {
      background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius);
      padding: 1rem 1.15rem; box-shadow: var(--shadow-sm); border-left: 4px solid var(--primary);
    }
    .kpi-label { font-size: 0.78rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; color: var(--muted); }
    .kpi-value { font-size: 1.45rem; font-weight: 800; color: var(--text); margin-top: 0.2rem; }
    .kpi-sub { font-size: 0.8rem; color: var(--muted); margin-top: 0.15rem; }
    .card {
      background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius);
      padding: 1.35rem; margin-bottom: 1.25rem; box-shadow: var(--shadow-sm);
    }
    .card h2 { font-size: 1.08rem; font-weight: 750; margin-bottom: 0.95rem; color: var(--primary); }
    .grid-2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 1.25rem; }
    .form-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 0.9rem; }
    label { display: block; font-size: 0.82rem; font-weight: 650; margin-bottom: 0.3rem; color: var(--muted); }
    input, select {
      width: 100%; padding: 0.58rem 0.72rem; border: 1px solid var(--border); border-radius: 8px;
      font-size: 0.9rem; background: var(--surface-soft); color: var(--text);
    }
    input:focus, select:focus {
      outline: none; background: #fff; border-color: var(--accent); box-shadow: 0 0 0 3px rgba(59, 130, 89, 0.16);
    }
    .full { grid-column: 1 / -1; }
    button.btn, a.btn {
      display: inline-block; background: var(--primary); color: #fff; border: none; border-radius: 8px;
      padding: 0.65rem 1.1rem; font-size: 0.9rem; font-weight: 650; cursor: pointer; margin-top: 0.8rem;
      text-decoration: none; box-shadow: 0 2px 6px rgba(25, 83, 52, 0.18); white-space: nowrap;
    }
    button.btn:hover, a.btn:hover { background: var(--primary-hover); }
    button.btn-sec, a.btn-sec { background: var(--surface-soft); color: var(--text); border: 1px solid var(--border); box-shadow: none; }
    button.btn-sec:hover, a.btn-sec:hover { background: var(--accent-soft); border-color: #b7d3c2; color: var(--primary); }
    .table-wrap { overflow-x: auto; border: 1px solid var(--border); border-radius: 10px; }
    table { width: 100%; border-collapse: collapse; font-size: 0.89rem; background: #fff; }
    th, td { padding: 0.72rem 0.82rem; border-bottom: 1px solid #e6ede8; text-align: left; vertical-align: middle; }
    th { background: #f2f7f4; font-weight: 750; color: var(--primary-dark); font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.03em; }
    tbody tr:nth-child(even) td { background: #fbfdfb; }
    tbody tr:hover td { background: #eef6f1; }
    tbody tr:last-child td { border-bottom: none; }
    .badge { display: inline-block; padding: 0.22rem 0.6rem; border-radius: 999px; font-size: 0.74rem; font-weight: 750; letter-spacing: 0.02em; }
    .b-ok { background: var(--ok-bg); color: var(--ok-text); border: 1px solid #bce2ca; }
    .b-warn { background: var(--warn-bg); color: var(--warn-text); border: 1px solid #f4d58d; }
    .b-err { background: var(--err-bg); color: var(--err-text); border: 1px solid #f3bcc2; }
    .toolbar { display: flex; flex-wrap: wrap; gap: 0.75rem; align-items: center; justify-content: space-between; margin-bottom: 1rem; }
    .toolbar-filters { display: flex; flex-wrap: wrap; gap: 0.75rem; align-items: flex-end; width: 100%; margin-bottom: 1rem; }
    .toolbar .field, .toolbar-filters .field { min-width: 180px; flex: 1; }
    .toolbar button, .toolbar a, .toolbar-filters button, .toolbar-filters a { margin-top: 0; }
  </style>
</head>
<body>
  <%
    String tabActiva = (String) request.getAttribute("tabActiva");
    if (tabActiva == null) tabActiva = "lotes";
    String mensaje = (String) request.getAttribute("mensaje");
    String error = (String) request.getAttribute("error");
    String filtroActual = (String) request.getAttribute("filtroAplicado");
    if (filtroActual == null) filtroActual = "";
    String filtroTipo = (String) request.getAttribute("filtroTipo");
    if (filtroTipo == null) filtroTipo = "";
    String filtroCodigoLote = (String) request.getAttribute("filtroCodigoLote");
    if (filtroCodigoLote == null) filtroCodigoLote = "";

    List<Insumo> lotes = (List<Insumo>) request.getAttribute("listaInsumos");
    Integer totalLotesObj = (Integer) request.getAttribute("totalLotesRegistrados");
    int totalLotes = (totalLotesObj != null) ? totalLotesObj : ((lotes != null) ? lotes.size() : 0);
    int lotesDisponibles = 0;
    int saldoTotal = 0;
    if (lotes != null) {
      for (Insumo item : lotes) {
        if (item.getCantidad() > 0) lotesDisponibles++;
        saldoTotal += item.getCantidad();
      }
    }
    List<MovimientoLote> movimientos = (List<MovimientoLote>) request.getAttribute("listaMovimientos");
    List<HerramientaItem> herramientas = (List<HerramientaItem>) request.getAttribute("listaHerramientas");
  %>

  <header>
    <div class="brand">
      <div class="brand-mark" aria-hidden="true">AGRO</div>
      <div>
        <h1>Sistema de Inventario Agrícola</h1>
        <span class="subtitle">Control de lotes de insumos, movimientos y préstamo de herramientas · Servlets y JSP</span>
      </div>
    </div>
    <span class="env-pill"><span class="env-dot"></span>Apache Tomcat 9 · Puerto 8080</span>
  </header>

  <nav aria-label="Módulos del sistema">
    <button type="button" class="tab-btn <%= "lotes".equals(tabActiva) ? "active" : "" %>" data-tab="lotes">1. Inventario por Lote</button>
    <button type="button" class="tab-btn <%= "movimientos-form".equals(tabActiva) ? "active" : "" %>" data-tab="movimientos-form">2. Entrada y Salida de Insumos</button>
    <button type="button" class="tab-btn <%= "historial".equals(tabActiva) ? "active" : "" %>" data-tab="historial">3. Historial de Movimientos</button>
    <button type="button" class="tab-btn <%= "herramientas".equals(tabActiva) ? "active" : "" %>" data-tab="herramientas">4. Herramientas y Préstamos</button>
  </nav>

  <% if (mensaje != null || error != null) { %>
    <div id="alerta">
      <% if (mensaje != null) { %><div class="msg ok"><%= mensaje %></div><% } %>
      <% if (error != null) { %><div class="msg err"><%= error %></div><% } %>
    </div>
  <% } %>

  <main>
    <section id="tab-lotes" class="panel <%= "lotes".equals(tabActiva) ? "active" : "" %>">
      <div class="kpi-grid" aria-label="Resumen de inventario por lote">
        <div class="kpi-card">
          <div class="kpi-label">Lotes Registrados</div>
          <div class="kpi-value"><%= totalLotes %></div>
          <div class="kpi-sub">Existencias activas en sesión</div>
        </div>
        <div class="kpi-card">
          <div class="kpi-label">Lotes Disponibles</div>
          <div class="kpi-value"><%= lotesDisponibles %></div>
          <div class="kpi-sub">Con saldo mayor a cero</div>
        </div>
        <div class="kpi-card">
          <div class="kpi-label">Unidades Acumuladas</div>
          <div class="kpi-value"><%= saldoTotal %></div>
          <div class="kpi-sub">Suma de saldos en tabla</div>
        </div>
      </div>

      <div class="card">
        <div class="toolbar">
          <div class="field"><h2 style="margin:0;">Lotes de Insumos Registrados</h2></div>
          <a href="inventario?tab=lotes" class="btn btn-sec">Actualizar tabla</a>
        </div>
        <form action="inventario" method="get" class="toolbar-filters">
          <input type="hidden" name="tab" value="lotes" />
          <div class="field">
            <label for="filtro">Buscar por lote, insumo, categoría o bodega</label>
            <input id="filtro" name="filtro" type="text" value="<%= filtroActual %>" placeholder="Ej: LOT-2026, NPK, Bodega..." />
          </div>
          <button type="submit" class="btn">Buscar</button>
          <a href="inventario?tab=lotes" class="btn btn-sec">Mostrar todo</a>
        </form>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Código Lote</th>
                <th>Insumo</th>
                <th>Categoría</th>
                <th>Bodega</th>
                <th>Disponible</th>
                <th>Unidad</th>
                <th>Estado</th>
              </tr>
            </thead>
            <tbody>
            <%
              if (lotes != null && !lotes.isEmpty()) {
                for (Insumo f : lotes) {
                  String claseBadge = f.getCantidad() > 0 ? "b-ok" : "b-warn";
                  String estadoTxt = f.getCantidad() > 0 ? "DISPONIBLE" : "AGOTADO";
            %>
              <tr>
                <td><strong><%= f.getCodigo() %></strong></td>
                <td><%= f.getNombre() %></td>
                <td><%= f.getCategoria() %></td>
                <td><%= f.getBodega() %></td>
                <td><%= f.getCantidad() %></td>
                <td><%= f.getUnidad() %></td>
                <td><span class="badge <%= claseBadge %>"><%= estadoTxt %></span></td>
              </tr>
            <%
                }
              } else {
            %>
              <tr><td colspan="7">No hay lotes registrados para el criterio indicado.</td></tr>
            <% } %>
            </tbody>
          </table>
        </div>
      </div>
    </section>

    <section id="tab-movimientos-form" class="panel <%= "movimientos-form".equals(tabActiva) ? "active" : "" %>">
      <div class="grid-2">
        <div class="card">
          <h2>Registrar Entrada por Lote</h2>
          <form action="inventario" method="post" class="form-grid">
            <input type="hidden" name="accion" value="entrada" />
            <div>
              <label for="codigoLote">Código de Lote *</label>
              <input id="codigoLote" name="codigoLote" type="text" placeholder="Ej: LOT-2026-09" required />
            </div>
            <div>
              <label for="categoria">Categoría</label>
              <select id="categoria" name="categoria">
                <option value="Fertilizante">Fertilizante</option>
                <option value="Bioinsumo">Bioinsumo</option>
                <option value="Herramienta">Herramienta</option>
                <option value="Empaque">Empaque</option>
              </select>
            </div>
            <div class="full">
              <label for="nombre">Nombre del Insumo *</label>
              <input id="nombre" name="nombre" type="text" placeholder="Ej: Urea agrícola" required />
            </div>
            <div>
              <label for="cantidad">Cantidad *</label>
              <input id="cantidad" name="cantidad" type="number" step="1" min="0" required />
            </div>
            <div>
              <label for="unidad">Unidad de Medida</label>
              <select id="unidad" name="unidad">
                <option value="Bultos">Bultos</option>
                <option value="Litros">Litros</option>
                <option value="Kilogramos">Kilogramos</option>
                <option value="Unidades">Unidades</option>
              </select>
            </div>
            <div>
              <label for="bodega">Bodega / Finca *</label>
              <input id="bodega" name="bodega" type="text" placeholder="Ej: Bodega Norte" required />
            </div>
            <div>
              <label for="proveedor">Proveedor</label>
              <input id="proveedor" name="proveedor" type="text" placeholder="Ej: Agroinsumos del Valle" />
            </div>
            <div>
              <label for="responsable">Responsable</label>
              <input id="responsable" name="responsable" type="text" placeholder="Nombre del encargado" />
            </div>
            <div>
              <label for="observacion">Observación</label>
              <input id="observacion" name="observacion" type="text" placeholder="Detalles de recepción" />
            </div>
            <div class="full">
              <button class="btn" type="submit">Guardar Entrada</button>
            </div>
          </form>
        </div>

        <div class="card">
          <h2>Registrar Salida / Despacho por Lote</h2>
          <form action="inventario" method="post" class="form-grid">
            <input type="hidden" name="accion" value="salida" />
            <div>
              <label for="sal-lote">Código de Lote *</label>
              <input id="sal-lote" name="codigoLote" type="text" placeholder="Ej: LOT-2026-01" required />
            </div>
            <div>
              <label for="sal-cantidad">Cantidad a Despachar *</label>
              <input id="sal-cantidad" name="cantidad" type="number" step="1" min="0" required />
            </div>
            <div>
              <label for="sal-area">Destino / Área / Finca</label>
              <input id="sal-area" name="destino" type="text" placeholder="Ej: Lote 4 - Finca El Mirador" />
            </div>
            <div>
              <label for="sal-resp">Responsable</label>
              <input id="sal-resp" name="responsable" type="text" placeholder="Quien autoriza/entrega" />
            </div>
            <div class="full">
              <label for="sal-obs">Observación</label>
              <input id="sal-obs" name="observacion" type="text" placeholder="Motivo del despacho" />
            </div>
            <div class="full">
              <button class="btn" type="submit">Guardar Salida</button>
            </div>
          </form>
        </div>
      </div>
    </section>

    <section id="tab-historial" class="panel <%= "historial".equals(tabActiva) ? "active" : "" %>">
      <div class="card">
        <h2>Consulta de Movimientos de Insumos</h2>
        <form action="inventario" method="get" class="toolbar-filters">
          <input type="hidden" name="tab" value="historial" />
          <div class="field">
            <label for="filtroTipo">Tipo de Movimiento</label>
            <select id="filtroTipo" name="filtroTipo">
              <option value="" <%= filtroTipo.isEmpty() ? "selected" : "" %>>Todos</option>
              <option value="ENTRADA" <%= "ENTRADA".equalsIgnoreCase(filtroTipo) ? "selected" : "" %>>ENTRADA</option>
              <option value="SALIDA" <%= "SALIDA".equalsIgnoreCase(filtroTipo) ? "selected" : "" %>>SALIDA</option>
            </select>
          </div>
          <div class="field">
            <label for="filtroCodigoLote">Código de Lote o Insumo</label>
            <input id="filtroCodigoLote" name="filtroCodigoLote" type="text" value="<%= filtroCodigoLote %>" placeholder="Buscar lote..." />
          </div>
          <button type="submit" class="btn">Consultar</button>
          <a href="inventario?tab=historial" class="btn btn-sec">Limpiar</a>
        </form>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>ID</th>
                <th>Fecha</th>
                <th>Tipo</th>
                <th>Lote</th>
                <th>Insumo</th>
                <th>Cantidad</th>
                <th>Bodega</th>
                <th>Destino / Proveedor</th>
                <th>Responsable</th>
              </tr>
            </thead>
            <tbody>
            <%
              if (movimientos != null && !movimientos.isEmpty()) {
                for (MovimientoLote m : movimientos) {
                  String claseMov = "ENTRADA".equalsIgnoreCase(m.getTipo()) ? "b-ok" : "b-warn";
            %>
              <tr>
                <td><%= m.getId() %></td>
                <td><%= m.getFechaHora() %></td>
                <td><span class="badge <%= claseMov %>"><%= m.getTipo() %></span></td>
                <td><strong><%= m.getCodigoLote() %></strong></td>
                <td><%= m.getInsumo() %></td>
                <td><%= m.getCantidad() %> <%= m.getUnidad() %></td>
                <td><%= m.getBodega() %></td>
                <td><%= m.getDestinoOProveedor() %></td>
                <td><%= m.getResponsable() %></td>
              </tr>
            <%
                }
              } else {
            %>
              <tr><td colspan="9">Sin movimientos para el filtro seleccionado.</td></tr>
            <% } %>
            </tbody>
          </table>
        </div>
      </div>
    </section>

    <section id="tab-herramientas" class="panel <%= "herramientas".equals(tabActiva) ? "active" : "" %>">
      <div class="grid-2">
        <div class="card">
          <h2>Registrar Nueva Herramienta</h2>
          <form action="inventario" method="post" class="form-grid">
            <input type="hidden" name="accion" value="registrarHerramienta" />
            <div>
              <label for="codigoHer">Código *</label>
              <input id="codigoHer" name="codigoHer" type="text" placeholder="Ej: HER-004" required />
            </div>
            <div>
              <label for="nombreHer">Nombre *</label>
              <input id="nombreHer" name="nombreHer" type="text" placeholder="Ej: Azadón Forjado" required />
            </div>
            <div>
              <label for="categoriaHer">Categoría</label>
              <input id="categoriaHer" name="categoriaHer" type="text" placeholder="Ej: Labranza" />
            </div>
            <div>
              <label for="bodegaHer">Bodega *</label>
              <input id="bodegaHer" name="bodegaHer" type="text" placeholder="Ej: Bodega Principal" required />
            </div>
            <div>
              <label for="estadoHer">Estado Físico</label>
              <select id="estadoHer" name="estadoHer">
                <option value="BUENA">BUENA</option>
                <option value="EN_REPARACION">EN_REPARACION</option>
                <option value="DANADA">DANADA</option>
              </select>
            </div>
            <div>
              <label for="obsHer">Observación</label>
              <input id="obsHer" name="obsHer" type="text" placeholder="Estado inicial" />
            </div>
            <div class="full">
              <button class="btn" type="submit">Registrar Herramienta</button>
            </div>
          </form>
        </div>

        <div class="card">
          <h2>Prestar Herramienta</h2>
          <form action="inventario" method="post" class="form-grid">
            <input type="hidden" name="accion" value="prestarHerramienta" />
            <div>
              <label for="codigoPrestamo">Código Herramienta *</label>
              <input id="codigoPrestamo" name="codigoPrestamo" type="text" placeholder="Ej: HER-001" required />
            </div>
            <div>
              <label for="recibePrestamo">Recibe (Trabajador) *</label>
              <input id="recibePrestamo" name="recibePrestamo" type="text" placeholder="Ej: Jhony Soto" required />
            </div>
            <div class="full">
              <label for="areaPrestamo">Área / Lote / Finca *</label>
              <input id="areaPrestamo" name="areaPrestamo" type="text" placeholder="Ej: Lote 1 - Bodega Norte" required />
            </div>
            <div class="full">
              <button class="btn" type="submit">Registrar Préstamo</button>
            </div>
          </form>
        </div>
      </div>

      <div class="card">
        <h2>Devolver Herramienta</h2>
        <form action="inventario" method="post" class="form-grid">
          <input type="hidden" name="accion" value="devolverHerramienta" />
          <div>
            <label for="codigoDevolucion">Código Herramienta *</label>
            <input id="codigoDevolucion" name="codigoDevolucion" type="text" placeholder="Ej: HER-002" required />
          </div>
          <div>
            <label for="estadoDevolucion">Estado Físico al Devolver</label>
            <select id="estadoDevolucion" name="estadoDevolucion">
              <option value="BUENA">BUENA</option>
              <option value="EN_REPARACION">EN_REPARACION</option>
              <option value="DANADA">DANADA</option>
            </select>
          </div>
          <div>
            <label for="novedadDevolucion">Novedad / Observación</label>
            <input id="novedadDevolucion" name="novedadDevolucion" type="text" placeholder="Sin novedad o detalle" />
          </div>
          <div style="display:flex;align-items:end;">
            <button class="btn" style="width:100%;" type="submit">Registrar Devolución</button>
          </div>
        </form>
      </div>

      <div class="card">
        <h2>Inventario de Herramientas</h2>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Código</th>
                <th>Herramienta</th>
                <th>Categoría</th>
                <th>Bodega</th>
                <th>Estado Físico</th>
                <th>Disponibilidad</th>
                <th>Asignado A</th>
                <th>Observación</th>
              </tr>
            </thead>
            <tbody>
            <%
              if (herramientas != null && !herramientas.isEmpty()) {
                for (HerramientaItem h : herramientas) {
                  String claseFis = "BUENA".equalsIgnoreCase(h.getEstadoFisico()) ? "b-ok"
                      : ("EN_REPARACION".equalsIgnoreCase(h.getEstadoFisico()) ? "b-warn" : "b-err");
                  String claseDisp = "DISPONIBLE".equalsIgnoreCase(h.getDisponibilidad()) ? "b-ok" : "b-warn";
            %>
              <tr>
                <td><strong><%= h.getCodigo() %></strong></td>
                <td><%= h.getNombre() %></td>
                <td><%= h.getCategoria() %></td>
                <td><%= h.getBodega() %></td>
                <td><span class="badge <%= claseFis %>"><%= h.getEstadoFisico() %></span></td>
                <td><span class="badge <%= claseDisp %>"><%= h.getDisponibilidad() %></span></td>
                <td><%= h.getAsignadoA() %></td>
                <td><%= h.getObservacion() %></td>
              </tr>
            <%
                }
              } else {
            %>
              <tr><td colspan="8">No hay herramientas registradas.</td></tr>
            <% } %>
            </tbody>
          </table>
        </div>
      </div>
    </section>
  </main>

  <script>
    document.querySelectorAll('.tab-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const tabId = btn.dataset.tab;
        document.querySelectorAll('.tab-btn').forEach(b => b.classList.toggle('active', b === btn));
        document.querySelectorAll('.panel').forEach(p => p.classList.toggle('active', p.id === 'tab-' + tabId));
      });
    });
  </script>
</body>
</html>
