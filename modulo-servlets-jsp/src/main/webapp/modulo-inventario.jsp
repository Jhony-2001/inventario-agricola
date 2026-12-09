<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.agro.modelo.Insumo" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>AGRO - Módulo de Inventario (Servlets y JSP)</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 24px; background-color: #f7f9f7; color: #1f2933; }
        .contenedor { max-width: 920px; margin: auto; background: #fff; padding: 20px; border-radius: 8px; border: 1px solid #d9e2ec; }
        .campo { margin-bottom: 12px; }
        label { display: block; font-weight: bold; margin-bottom: 4px; }
        input, select { padding: 8px; border: 1px solid #cbd2d9; border-radius: 4px; width: 100%; max-width: 360px; box-sizing: border-box; }
        button { padding: 8px 16px; background-color: #2f855a; color: #fff; border: none; border-radius: 4px; cursor: pointer; }
        button:hover { background-color: #276749; }
        .alerta-ok { background: #def7ec; color: #03543f; padding: 10px; border-radius: 4px; margin-bottom: 14px; }
        .alerta-error { background: #fde8e8; color: #9b1c1c; padding: 10px; border-radius: 4px; margin-bottom: 14px; }
        table { width: 100%; border-collapse: collapse; margin-top: 16px; }
        th, td { border: 1px solid #cbd2d9; padding: 8px; text-align: left; }
        th { background-color: #edf2f7; }
    </style>
</head>
<body>
<div class="contenedor">
    <h1>AGRO — Módulo de Inventario Agrícola</h1>
    <p><strong>Evidencia GA7-220501096-AA2-EV02:</strong> Formulario HTML, Servlet (<code>GET</code> / <code>POST</code>) y JSP.</p>

    <%
        String mensaje = (String) request.getAttribute("mensaje");
        String error = (String) request.getAttribute("error");
        String filtroActual = (String) request.getAttribute("filtroAplicado");
        if (filtroActual == null) {
            filtroActual = "";
        }
    %>

    <% if (mensaje != null) { %>
        <div class="alerta-ok"><%= mensaje %></div>
    <% } %>

    <% if (error != null) { %>
        <div class="alerta-error"><%= error %></div>
    <% } %>

    <h2>Registrar insumo en bodega (Método POST)</h2>
    <form action="inventario" method="post">
        <div class="campo">
            <label for="codigo">Código del insumo:</label>
            <input type="text" id="codigo" name="codigo" placeholder="Ej. INS-003" required>
        </div>

        <div class="campo">
            <label for="nombre">Nombre del insumo:</label>
            <input type="text" id="nombre" name="nombre" placeholder="Ej. Urea agrícola" required>
        </div>

        <div class="campo">
            <label for="categoria">Categoría:</label>
            <select id="categoria" name="categoria">
                <option value="Fertilizante">Fertilizante</option>
                <option value="Bioinsumo">Bioinsumo</option>
                <option value="Herramienta">Herramienta</option>
                <option value="Empaque">Empaque</option>
            </select>
        </div>

        <div class="campo">
            <label for="cantidad">Cantidad:</label>
            <input type="number" id="cantidad" name="cantidad" min="1" required>
        </div>

        <div class="campo">
            <label for="unidad">Unidad de medida:</label>
            <select id="unidad" name="unidad">
                <option value="Bultos">Bultos</option>
                <option value="Litros">Litros</option>
                <option value="Kilogramos">Kilogramos</option>
                <option value="Unidades">Unidades</option>
            </select>
        </div>

        <div class="campo">
            <label for="bodega">Bodega / Finca:</label>
            <input type="text" id="bodega" name="bodega" placeholder="Ej. Bodega Norte" required>
        </div>

        <button type="submit">Guardar insumo</button>
    </form>

    <hr style="margin: 24px 0;">

    <h2>Consultar o filtrar inventario (Método GET)</h2>
    <form action="inventario" method="get">
        <div class="campo">
            <label for="filtro">Buscar por código, nombre o bodega:</label>
            <input type="text" id="filtro" name="filtro" value="<%= filtroActual %>" placeholder="Ej. Fertilizante o Bodega Principal">
        </div>
        <button type="submit">Buscar</button>
        <a href="inventario" style="margin-left: 10px;">Mostrar todo</a>
    </form>

    <table>
        <thead>
        <tr>
            <th>Código</th>
            <th>Nombre</th>
            <th>Categoría</th>
            <th>Cantidad</th>
            <th>Unidad</th>
            <th>Bodega / Finca</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<Insumo> lista = (List<Insumo>) request.getAttribute("listaInsumos");
            if (lista != null && !lista.isEmpty()) {
                for (Insumo item : lista) {
        %>
            <tr>
                <td><%= item.getCodigo() %></td>
                <td><%= item.getNombre() %></td>
                <td><%= item.getCategoria() %></td>
                <td><%= item.getCantidad() %></td>
                <td><%= item.getUnidad() %></td>
                <td><%= item.getBodega() %></td>
            </tr>
        <%
                }
            } else {
        %>
            <tr>
                <td colspan="6">No se encontraron insumos con el criterio indicado.</td>
            </tr>
        <%
            }
        %>
        </tbody>
    </table>
</div>
</body>
</html>
