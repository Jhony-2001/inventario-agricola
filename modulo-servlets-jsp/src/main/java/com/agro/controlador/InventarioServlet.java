package com.agro.controlador;

import com.agro.modelo.Insumo;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/inventario")
public class InventarioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @SuppressWarnings("unchecked")
    private List<Insumo> obtenerInventario(HttpSession session) {
        List<Insumo> inventario = (List<Insumo>) session.getAttribute("inventarioAgro");
        if (inventario == null) {
            inventario = new ArrayList<>();
            inventario.add(new Insumo("INS-001", "Fertilizante NPK 15-15-15", "Fertilizante", 25, "Bultos", "Bodega Principal"));
            inventario.add(new Insumo("INS-002", "Bioinsumo Trichoderma", "Bioinsumo", 12, "Litros", "Bodega Insumos"));
            session.setAttribute("inventarioAgro", inventario);
        }
        return inventario;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        HttpSession session = request.getSession();
        List<Insumo> inventario = obtenerInventario(session);

        String filtro = request.getParameter("filtro");
        List<Insumo> resultados = new ArrayList<>();

        if (filtro != null && !filtro.trim().isEmpty()) {
            String criterio = filtro.trim().toLowerCase();
            for (Insumo item : inventario) {
                if (item.getNombre().toLowerCase().contains(criterio)
                        || item.getBodega().toLowerCase().contains(criterio)
                        || item.getCodigo().toLowerCase().contains(criterio)) {
                    resultados.add(item);
                }
            }
        } else {
            resultados.addAll(inventario);
        }

        request.setAttribute("listaInsumos", resultados);
        request.setAttribute("filtroAplicado", filtro != null ? filtro : "");

        RequestDispatcher dispatcher = request.getRequestDispatcher("/modulo-inventario.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        HttpSession session = request.getSession();
        List<Insumo> inventario = obtenerInventario(session);

        String codigo = request.getParameter("codigo");
        String nombre = request.getParameter("nombre");
        String categoria = request.getParameter("categoria");
        String cantidadStr = request.getParameter("cantidad");
        String unidad = request.getParameter("unidad");
        String bodega = request.getParameter("bodega");

        try {
            if (codigo == null || codigo.trim().isEmpty()
                    || nombre == null || nombre.trim().isEmpty()
                    || bodega == null || bodega.trim().isEmpty()) {
                request.setAttribute("error", "Completa los campos obligatorios de código, nombre y bodega.");
            } else {
                int cantidad = Integer.parseInt(cantidadStr.trim());
                if (cantidad <= 0) {
                    request.setAttribute("error", "La cantidad debe ser mayor que cero.");
                } else {
                    Insumo nuevo = new Insumo(
                            codigo.trim().toUpperCase(),
                            nombre.trim(),
                            categoria,
                            cantidad,
                            unidad,
                            bodega.trim()
                    );
                    inventario.add(nuevo);
                    request.setAttribute("mensaje", "Insumo '" + nuevo.getNombre() + "' registrado correctamente.");
                }
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Ingresa una cantidad numérica válida.");
        }

        request.setAttribute("listaInsumos", inventario);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/modulo-inventario.jsp");
        dispatcher.forward(request, response);
    }
}
