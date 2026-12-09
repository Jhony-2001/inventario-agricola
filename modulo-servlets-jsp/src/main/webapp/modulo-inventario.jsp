<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.agro.modelo.Insumo" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Inventario Agrícola — Módulo Servlets y JSP</title>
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
      background:
        radial-gradient(circle at top right, rgba(59, 130, 89, 0.10), transparent 36%),
        var(--bg);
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

    .brand {
      display: flex;
      align-items: center;
      gap: 0.9rem;
    }

    .brand-mark {
      width: 46px;
      height: 46px;
      border-radius: 11px;
      background: #f4fbf7;
      color: var(--primary-dark);
      border: 2px solid rgba(255, 255, 255, 0.85);
      display: grid;
      place-items: center;
      font-weight: 850;
      font-size: 0.92rem;
      letter-spacing: 0.04em;
      flex-shrink: 0;
      box-shadow: 0 3px 10px rgba(0, 0, 0, 0.16);
    }

    header h1 {
      font-size: 1.3rem;
      font-weight: 750;
      letter-spacing: -0.01em;
    }

    header .subtitle {
      display: block;
      font-size: 0.86rem;
      color: rgba(255, 255, 255, 0.88);
      margin-top: 0.1rem;
    }

    .env-pill {
      display: inline-flex;
      align-items: center;
      gap: 0.45rem;
      background: rgba(255, 255, 255, 0.14);
      border: 1px solid rgba(255, 255, 255, 0.24);
      color: #fff;
      padding: 0.42rem 0.85rem;
      border-radius: 999px;
      font-size: 0.82rem;
      font-weight: 600;
    }

    .env-dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #7ef0a8;
      box-shadow: 0 0 8px rgba(126, 240, 168, 0.9);
    }

    .subbar {
      background: var(--surface);
      border-bottom: 1px solid var(--border);
      padding: 0.7rem 1.75rem;
      box-shadow: var(--shadow-sm);
    }

    .subbar-inner {
      max-width: 1220px;
      margin: 0 auto;
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: center;
      gap: 0.75rem;
      font-size: 0.86rem;
      color: var(--muted);
    }

    .subbar-tag {
      display: inline-block;
      padding: 0.25rem 0.65rem;
      border-radius: 999px;
      background: var(--accent-soft);
      color: var(--primary);
      font-weight: 700;
      font-size: 0.78rem;
    }

    #alerta {
      max-width: 1220px;
      margin: 1rem auto 0;
      padding: 0 1.25rem;
    }

    .msg {
      padding: 0.8rem 1.05rem;
      border-radius: 10px;
      font-size: 0.9rem;
      font-weight: 550;
      box-shadow: var(--shadow-sm);
    }

    .msg.ok {
      background: var(--ok-bg);
      color: var(--ok-text);
      border: 1px solid #b5e0c5;
    }

    .msg.err {
      background: var(--err-bg);
      color: var(--err-text);
      border: 1px solid #f2bec3;
    }

    main {
      max-width: 1220px;
      margin: 1.35rem auto 2.5rem;
      padding: 0 1.25rem;
    }

    .kpi-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
      gap: 1rem;
      margin-bottom: 1.25rem;
    }

    .kpi-card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      padding: 1rem 1.15rem;
      box-shadow: var(--shadow-sm);
      border-left: 4px solid var(--primary);
    }

    .kpi-label {
      font-size: 0.78rem;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.04em;
      color: var(--muted);
    }

    .kpi-value {
      font-size: 1.45rem;
      font-weight: 800;
      color: var(--text);
      margin-top: 0.2rem;
    }

    .kpi-sub {
      font-size: 0.8rem;
      color: var(--muted);
      margin-top: 0.15rem;
    }

    .card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      padding: 1.35rem;
      margin-bottom: 1.25rem;
      box-shadow: var(--shadow-sm);
    }

    .card h2 {
      font-size: 1.08rem;
      font-weight: 750;
      margin-bottom: 0.35rem;
      color: var(--primary);
    }

    .card-desc {
      font-size: 0.84rem;
      color: var(--muted);
      margin-bottom: 0.95rem;
    }

    .grid-2 {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(340px, 1fr));
      gap: 1.25rem;
    }

    .form-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
      gap: 0.9rem;
    }

    label {
      display: block;
      font-size: 0.82rem;
      font-weight: 650;
      margin-bottom: 0.3rem;
      color: var(--muted);
    }

    input, select {
      width: 100%;
      padding: 0.58rem 0.72rem;
      border: 1px solid var(--border);
      border-radius: 8px;
      font-size: 0.9rem;
      background: var(--surface-soft);
      color: var(--text);
      transition: border-color 0.16s ease, box-shadow 0.16s ease, background-color 0.16s ease;
    }

    input:focus, select:focus {
      outline: none;
      background: #fff;
      border-color: var(--accent);
      box-shadow: 0 0 0 3px rgba(59, 130, 89, 0.16);
    }

    .full {
      grid-column: 1 / -1;
    }

    .acciones {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      gap: 0.65rem;
      margin-top: 0.85rem;
    }

    button.btn, a.btn {
      display: inline-block;
      background: var(--primary);
      color: #fff;
      border: none;
      border-radius: 8px;
      padding: 0.62rem 1.05rem;
      font-size: 0.88rem;
      font-weight: 650;
      cursor: pointer;
      text-decoration: none;
      transition: background-color 0.16s ease, transform 0.12s ease, box-shadow 0.16s ease;
      box-shadow: 0 2px 6px rgba(25, 83, 52, 0.18);
      white-space: nowrap;
    }

    button.btn:hover, a.btn:hover {
      background: var(--primary-hover);
      transform: translateY(-1px);
    }

    a.btn-sec {
      background: var(--surface-soft);
      color: var(--text);
      border: 1px solid var(--border);
      box-shadow: none;
    }

    a.btn-sec:hover {
      background: var(--accent-soft);
      border-color: #b7d3c2;
      color: var(--primary);
    }

    .table-wrap {
      overflow-x: auto;
      border: 1px solid var(--border);
      border-radius: 10px;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      font-size: 0.89rem;
      background: #fff;
    }

    th, td {
      padding: 0.72rem 0.82rem;
      border-bottom: 1px solid #e6ede8;
      text-align: left;
      vertical-align: middle;
    }

    th {
      background: #f2f7f4;
      font-weight: 750;
      color: var(--primary-dark);
      font-size: 0.8rem;
      text-transform: uppercase;
      letter-spacing: 0.03em;
    }

    tbody tr:nth-child(even) td {
      background: #fbfdfb;
    }

    tbody tr:hover td {
      background: #eef6f1;
    }

    tbody tr:last-child td {
      border-bottom: none;
    }

    .badge {
      display: inline-block;
      padding: 0.22rem 0.6rem;
      border-radius: 999px;
      font-size: 0.74rem;
      font-weight: 750;
      letter-spacing: 0.02em;
    }

    .b-ok {
      background: var(--ok-bg);
      color: var(--ok-text);
      border: 1px solid #bce2ca;
    }

    .b-warn {
      background: var(--warn-bg);
      color: var(--warn-text);
      border: 1px solid #f4d58d;
    }

    @media (max-width: 640px) {
      header, .subbar {
        padding: 1rem 1.1rem;
      }
      main, #alerta {
        padding: 0 0.85rem;
      }
      .card {
        padding: 1rem;
      }
    }
  </style>
</head>
<body>
  <header>
    <div class="brand">
      <div class="brand-mark" aria-hidden="true">AGRO</div>
      <div>
        <h1>Sistema de Inventario Agrícola</h1>
        <span class="subtitle">Control de insumos, cantidades y bodegas · Servlets (GET / POST) y JSP</span>
      </div>
    </div>
    <span class="env-pill"><span class="env-dot"></span>Apache Tomcat · Puerto 8080</span>
  </header>

  <div class="subbar">
    <div class="subbar-inner">
      <span>Módulo web Java: <strong>InventarioServlet</strong> (<code>/inventario</code>) + <strong>modulo-inventario.jsp</strong></span>
      <span class="subbar-tag">GA7-220501096-AA2-EV02</span>
    </div>
  </div>

  <%
    String mensaje = (String) request.getAttribute("mensaje");
    String error = (String) request.getAttribute("error");
    String filtroActual = (String) request.getAttribute("filtroAplicado");
    if (filtroActual == null) {
      filtroActual = "";
    }
    List<Insumo> lista = (List<Insumo>) request.getAttribute("listaInsumos");
    int totalItems = (lista != null) ? lista.size() : 0;
    int totalUnidades = 0;
    if (lista != null) {
      for (Insumo item : lista) {
        totalUnidades += item.getCantidad();
      }
    }
  %>

  <% if (mensaje != null || error != null) { %>
    <div id="alerta">
      <% if (mensaje != null) { %>
        <div class="msg ok"><%= mensaje %></div>
      <% } %>
      <% if (error != null) { %>
        <div class="msg err"><%= error %></div>
      <% } %>
    </div>
  <% } %>

  <main>
    <div class="kpi-grid" aria-label="Resumen de inventario">
      <div class="kpi-card">
        <div class="kpi-label">Insumos en Vista</div>
        <div class="kpi-value"><%= totalItems %></div>
        <div class="kpi-sub">Registros mostrados actualmente</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">Unidades Acumuladas</div>
        <div class="kpi-value"><%= totalUnidades %></div>
        <div class="kpi-sub">Suma de existencias en la tabla</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">Filtro Activo</div>
        <div class="kpi-value" style="font-size: 1.05rem;"><%= filtroActual.isEmpty() ? "Todos" : filtroActual %></div>
        <div class="kpi-sub">Consulta vía método GET</div>
      </div>
    </div>

    <div class="grid-2">
      <section class="card">
        <h2>Registrar Insumo en Bodega</h2>
        <p class="card-desc">Envía el formulario por método <strong>POST</strong> hacia <code>/inventario</code>.</p>

        <form action="inventario" method="post" class="form-grid">
          <div>
            <label for="codigo">Código del Insumo *</label>
            <input type="text" id="codigo" name="codigo" placeholder="Ej: INS-003" required />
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
            <input type="text" id="nombre" name="nombre" placeholder="Ej: Urea agrícola" required />
          </div>
          <div>
            <label for="cantidad">Cantidad *</label>
            <input type="number" id="cantidad" name="cantidad" min="0" step="1" required />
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
          <div class="full">
            <label for="bodega">Bodega / Finca *</label>
            <input type="text" id="bodega" name="bodega" placeholder="Ej: Bodega Norte" required />
          </div>
          <div class="full acciones">
            <button type="submit" class="btn">Guardar Insumo</button>
          </div>
        </form>
      </section>

      <section class="card">
        <h2>Consultar y Filtrar Inventario</h2>
        <p class="card-desc">Filtra registros por código, nombre o bodega mediante método <strong>GET</strong>.</p>

        <form action="inventario" method="get" class="form-grid">
          <div class="full">
            <label for="filtro">Criterio de Búsqueda</label>
            <input type="text" id="filtro" name="filtro" value="<%= filtroActual %>" placeholder="Ej: Fertilizante, INS-001 o Bodega Principal" />
          </div>
          <div class="full acciones">
            <button type="submit" class="btn">Buscar</button>
            <a href="inventario" class="btn btn-sec">Mostrar todo</a>
          </div>
        </form>
      </section>
    </div>

    <section class="card">
      <h2>Listado de Insumos Registrados</h2>
      <p class="card-desc">Renderizado por <code>modulo-inventario.jsp</code> a partir de los atributos enviados por <code>InventarioServlet</code>.</p>

      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Código</th>
              <th>Nombre</th>
              <th>Categoría</th>
              <th>Cantidad</th>
              <th>Unidad</th>
              <th>Bodega / Finca</th>
              <th>Estado</th>
            </tr>
          </thead>
          <tbody>
          <%
            if (lista != null && !lista.isEmpty()) {
              for (Insumo item : lista) {
                String claseBadge = item.getCantidad() > 0 ? "b-ok" : "b-warn";
                String textoEstado = item.getCantidad() > 0 ? "DISPONIBLE" : "SIN_STOCK";
          %>
            <tr>
              <td><strong><%= item.getCodigo() %></strong></td>
              <td><%= item.getNombre() %></td>
              <td><%= item.getCategoria() %></td>
              <td><%= item.getCantidad() %></td>
              <td><%= item.getUnidad() %></td>
              <td><%= item.getBodega() %></td>
              <td><span class="badge <%= claseBadge %>"><%= textoEstado %></span></td>
            </tr>
          <%
              }
            } else {
          %>
            <tr>
              <td colspan="7">No se encontraron insumos con el criterio indicado.</td>
            </tr>
          <%
            }
          %>
          </tbody>
        </table>
      </div>
    </section>
  </main>
</body>
</html>
