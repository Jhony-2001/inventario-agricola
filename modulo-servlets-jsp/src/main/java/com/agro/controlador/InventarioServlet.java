package com.agro.controlador;

import com.agro.modelo.HerramientaItem;
import com.agro.modelo.Insumo;
import com.agro.modelo.MovimientoLote;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "InventarioServlet", urlPatterns = {"/inventario"})
public class InventarioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @SuppressWarnings("unchecked")
    private List<Insumo> obtenerLotes(HttpSession session) {
        List<Insumo> lotes = (List<Insumo>) session.getAttribute("lotesInventario");
        if (lotes == null) {
            lotes = new ArrayList<>();
            lotes.add(new Insumo("LOT-2026-01", "Fertilizante NPK 15-15-15", "Fertilizante", 45, "Bultos", "Bodega Principal"));
            lotes.add(new Insumo("LOT-2026-02", "Bioinsumo Trichoderma", "Bioinsumo", 18, "Litros", "Bodega Insumos"));
            session.setAttribute("lotesInventario", lotes);
        }
        return lotes;
    }

    @SuppressWarnings("unchecked")
    private List<MovimientoLote> obtenerMovimientos(HttpSession session) {
        List<MovimientoLote> movs = (List<MovimientoLote>) session.getAttribute("movimientosLote");
        if (movs == null) {
            movs = new ArrayList<>();
            movs.add(new MovimientoLote(1, "2026-12-09 08:15", "ENTRADA", "LOT-2026-01",
                    "Fertilizante NPK 15-15-15", 45, "Bultos", "Bodega Principal",
                    "Agroinsumos del Valle", "Bodega Central", "Recepción inicial de lote"));
            movs.add(new MovimientoLote(2, "2026-12-09 09:40", "ENTRADA", "LOT-2026-02",
                    "Bioinsumo Trichoderma", 18, "Litros", "Bodega Insumos",
                    "BioControl Agrícola", "Bodega Central", "Ingreso control biológico"));
            session.setAttribute("movimientosLote", movs);
        }
        return movs;
    }

    @SuppressWarnings("unchecked")
    private List<HerramientaItem> obtenerHerramientas(HttpSession session) {
        List<HerramientaItem> herramientas = (List<HerramientaItem>) session.getAttribute("herramientasInventario");
        if (herramientas == null) {
            herramientas = new ArrayList<>();
            herramientas.add(new HerramientaItem("HER-001", "Machete Calima 24\"", "Corte", "Bodega Principal",
                    "BUENA", "DISPONIBLE", "-", "En buen estado"));
            herramientas.add(new HerramientaItem("HER-002", "Bomba de Espalda 20L", "Fumigación", "Bodega Insumos",
                    "BUENA", "PRESTADA", "Carlos Soto · Lote 2", "Prestada para aplicación"));
            session.setAttribute("herramientasInventario", herramientas);
        }
        return herramientas;
    }

    private String normalizarTab(String tab) {
        if ("movimientos-form".equals(tab) || "historial".equals(tab) || "herramientas".equals(tab) || "lotes".equals(tab)) {
            return tab;
        }
        return "lotes";
    }

    private String ahoraTexto() {
        return LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        List<Insumo> todosLotes = obtenerLotes(session);
        List<MovimientoLote> todosMovs = obtenerMovimientos(session);
        List<HerramientaItem> herramientas = obtenerHerramientas(session);

        String tabActiva = normalizarTab(request.getParameter("tab"));
        String filtroLote = request.getParameter("filtro");
        if (filtroLote == null) {
            filtroLote = "";
        }
        String filtroLoteTrim = filtroLote.trim().toLowerCase();

        List<Insumo> lotesFiltrados = new ArrayList<>();
        for (Insumo item : todosLotes) {
            boolean coincide = filtroLoteTrim.isEmpty()
                    || item.getCodigo().toLowerCase().contains(filtroLoteTrim)
                    || item.getNombre().toLowerCase().contains(filtroLoteTrim)
                    || item.getCategoria().toLowerCase().contains(filtroLoteTrim)
                    || item.getBodega().toLowerCase().contains(filtroLoteTrim);
            if (coincide) {
                lotesFiltrados.add(item);
            }
        }

        String filtroTipoMov = request.getParameter("filtroTipo");
        if (filtroTipoMov == null) {
            filtroTipoMov = "";
        }
        String filtroCodigoMov = request.getParameter("filtroCodigoLote");
        if (filtroCodigoMov == null) {
            filtroCodigoMov = "";
        }
        String filtroCodigoMovTrim = filtroCodigoMov.trim().toLowerCase();

        List<MovimientoLote> movsFiltrados = new ArrayList<>();
        for (MovimientoLote m : todosMovs) {
            boolean coincideTipo = filtroTipoMov.isEmpty() || filtroTipoMov.equalsIgnoreCase(m.getTipo());
            boolean coincideLote = filtroCodigoMovTrim.isEmpty()
                    || m.getCodigoLote().toLowerCase().contains(filtroCodigoMovTrim)
                    || m.getInsumo().toLowerCase().contains(filtroCodigoMovTrim);
            if (coincideTipo && coincideLote) {
                movsFiltrados.add(m);
            }
        }

        request.setAttribute("tabActiva", tabActiva);
        request.setAttribute("listaInsumos", lotesFiltrados);
        request.setAttribute("totalLotesRegistrados", todosLotes.size());
        request.setAttribute("filtroAplicado", filtroLote);

        request.setAttribute("listaMovimientos", movsFiltrados);
        request.setAttribute("filtroTipo", filtroTipoMov);
        request.setAttribute("filtroCodigoLote", filtroCodigoMov);

        request.setAttribute("listaHerramientas", herramientas);

        request.getRequestDispatcher("/modulo-inventario.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        List<Insumo> todosLotes = obtenerLotes(session);
        List<MovimientoLote> todosMovs = obtenerMovimientos(session);
        List<HerramientaItem> herramientas = obtenerHerramientas(session);

        String accion = request.getParameter("accion");
        if (accion == null || accion.trim().isEmpty()) {
            accion = "entrada";
        }

        String tabActiva = "lotes";
        String mensaje = null;
        String error = null;

        if ("entrada".equals(accion)) {
            tabActiva = "movimientos-form";
            String codigoLote = request.getParameter("codigoLote");
            String nombre = request.getParameter("nombre");
            String categoria = request.getParameter("categoria");
            String cantidadStr = request.getParameter("cantidad");
            String unidad = request.getParameter("unidad");
            String bodega = request.getParameter("bodega");
            String proveedor = request.getParameter("proveedor");
            String responsable = request.getParameter("responsable");
            String observacion = request.getParameter("observacion");

            if (codigoLote == null || codigoLote.trim().isEmpty()
                    || nombre == null || nombre.trim().isEmpty()
                    || bodega == null || bodega.trim().isEmpty()
                    || cantidadStr == null || cantidadStr.trim().isEmpty()) {
                error = "Código de lote, nombre del insumo, bodega y cantidad son obligatorios.";
            } else {
                try {
                    double cantDouble = Double.parseDouble(cantidadStr.trim());
                    if (cantDouble <= 0) {
                        error = "La cantidad de entrada debe ser mayor que cero.";
                    } else {
                        int cantidadEntera = (int) Math.round(cantDouble);
                        String loteTrim = codigoLote.trim();
                        String nombreTrim = nombre.trim();
                        String catTrim = (categoria == null || categoria.trim().isEmpty()) ? "Fertilizante" : categoria.trim();
                        String uniTrim = (unidad == null || unidad.trim().isEmpty()) ? "Bultos" : unidad.trim();
                        String bodTrim = bodega.trim();
                        String provTrim = (proveedor == null || proveedor.trim().isEmpty()) ? "Proveedor general" : proveedor.trim();
                        String respTrim = (responsable == null || responsable.trim().isEmpty()) ? "Encargado bodega" : responsable.trim();
                        String obsTrim = (observacion == null || observacion.trim().isEmpty()) ? "Entrada por lote" : observacion.trim();

                        Insumo existente = null;
                        for (Insumo item : todosLotes) {
                            if (item.getCodigo().equalsIgnoreCase(loteTrim)) {
                                existente = item;
                                break;
                            }
                        }

                        if (existente != null) {
                            existente.setCantidad(existente.getCantidad() + cantidadEntera);
                            existente.setBodega(bodTrim);
                        } else {
                            todosLotes.add(new Insumo(loteTrim, nombreTrim, catTrim, cantidadEntera, uniTrim, bodTrim));
                        }

                        int nuevoId = todosMovs.size() + 1;
                        todosMovs.add(0, new MovimientoLote(nuevoId, ahoraTexto(), "ENTRADA", loteTrim,
                                nombreTrim, cantDouble, uniTrim, bodTrim, provTrim, respTrim, obsTrim));

                        mensaje = "Entrada registrada correctamente para el lote " + loteTrim + ".";
                        tabActiva = "lotes";
                    }
                } catch (NumberFormatException ex) {
                    error = "La cantidad ingresada debe ser un valor numérico válido.";
                }
            }
        } else if ("salida".equals(accion)) {
            tabActiva = "movimientos-form";
            String codigoLote = request.getParameter("codigoLote");
            String cantidadStr = request.getParameter("cantidad");
            String destino = request.getParameter("destino");
            String responsable = request.getParameter("responsable");
            String observacion = request.getParameter("observacion");

            if (codigoLote == null || codigoLote.trim().isEmpty()
                    || cantidadStr == null || cantidadStr.trim().isEmpty()) {
                error = "Debe indicar el código de lote y la cantidad a despachar.";
            } else {
                try {
                    double cantDouble = Double.parseDouble(cantidadStr.trim());
                    if (cantDouble <= 0) {
                        error = "La cantidad de salida debe ser mayor que cero.";
                    } else {
                        int cantidadEntera = (int) Math.round(cantDouble);
                        String loteTrim = codigoLote.trim();
                        Insumo loteEncontrado = null;
                        for (Insumo item : todosLotes) {
                            if (item.getCodigo().equalsIgnoreCase(loteTrim)) {
                                loteEncontrado = item;
                                break;
                            }
                        }

                        if (loteEncontrado == null) {
                            error = "No existe un lote registrado con el código " + loteTrim + ".";
                        } else if (cantidadEntera > loteEncontrado.getCantidad()) {
                            error = "Saldo insuficiente en el lote " + loteTrim + " (disponible: " + loteEncontrado.getCantidad() + ").";
                        } else {
                            loteEncontrado.setCantidad(loteEncontrado.getCantidad() - cantidadEntera);
                            String destTrim = (destino == null || destino.trim().isEmpty()) ? "Campo / Finca" : destino.trim();
                            String respTrim = (responsable == null || responsable.trim().isEmpty()) ? "Encargado bodega" : responsable.trim();
                            String obsTrim = (observacion == null || observacion.trim().isEmpty()) ? "Salida de insumo" : observacion.trim();

                            int nuevoId = todosMovs.size() + 1;
                            todosMovs.add(0, new MovimientoLote(nuevoId, ahoraTexto(), "SALIDA", loteEncontrado.getCodigo(),
                                    loteEncontrado.getNombre(), cantDouble, loteEncontrado.getUnidad(),
                                    loteEncontrado.getBodega(), destTrim, respTrim, obsTrim));

                            mensaje = "Salida registrada en lote " + loteEncontrado.getCodigo()
                                    + ". Saldo restante: " + loteEncontrado.getCantidad() + " " + loteEncontrado.getUnidad() + ".";
                            tabActiva = "lotes";
                        }
                    }
                } catch (NumberFormatException ex) {
                    error = "La cantidad de salida debe ser un número válido.";
                }
            }
        } else if ("registrarHerramienta".equals(accion)) {
            tabActiva = "herramientas";
            String codigo = request.getParameter("codigoHer");
            String nombre = request.getParameter("nombreHer");
            String categoria = request.getParameter("categoriaHer");
            String bodega = request.getParameter("bodegaHer");
            String estadoFisico = request.getParameter("estadoHer");
            String observacion = request.getParameter("obsHer");

            if (codigo == null || codigo.trim().isEmpty()
                    || nombre == null || nombre.trim().isEmpty()
                    || bodega == null || bodega.trim().isEmpty()) {
                error = "Código, nombre y bodega de la herramienta son obligatorios.";
            } else {
                String codTrim = codigo.trim();
                boolean duplicado = false;
                for (HerramientaItem h : herramientas) {
                    if (h.getCodigo().equalsIgnoreCase(codTrim)) {
                        duplicado = true;
                        break;
                    }
                }
                if (duplicado) {
                    error = "Ya existe una herramienta con el código " + codTrim + ".";
                } else {
                    herramientas.add(new HerramientaItem(
                            codTrim,
                            nombre.trim(),
                            (categoria == null || categoria.trim().isEmpty()) ? "Labranza" : categoria.trim(),
                            bodega.trim(),
                            (estadoFisico == null || estadoFisico.trim().isEmpty()) ? "BUENA" : estadoFisico.trim(),
                            "DISPONIBLE",
                            "-",
                            (observacion == null || observacion.trim().isEmpty()) ? "Registrada en inventario" : observacion.trim()
                    ));
                    mensaje = "Herramienta " + codTrim + " registrada correctamente.";
                }
            }
        } else if ("prestarHerramienta".equals(accion)) {
            tabActiva = "herramientas";
            String codigo = request.getParameter("codigoPrestamo");
            String recibe = request.getParameter("recibePrestamo");
            String area = request.getParameter("areaPrestamo");

            if (codigo == null || codigo.trim().isEmpty()
                    || recibe == null || recibe.trim().isEmpty()
                    || area == null || area.trim().isEmpty()) {
                error = "Debe seleccionar o indicar la herramienta, quién recibe y el área/finca.";
            } else {
                HerramientaItem encontrada = null;
                for (HerramientaItem h : herramientas) {
                    if (h.getCodigo().equalsIgnoreCase(codigo.trim())) {
                        encontrada = h;
                        break;
                    }
                }
                if (encontrada == null) {
                    error = "No se encontró la herramienta con código " + codigo.trim() + ".";
                } else if (!"DISPONIBLE".equalsIgnoreCase(encontrada.getDisponibilidad())) {
                    error = "La herramienta " + encontrada.getCodigo() + " ya se encuentra prestada.";
                } else if ("DANADA".equalsIgnoreCase(encontrada.getEstadoFisico())) {
                    error = "No se puede prestar una herramienta en estado DANADA.";
                } else {
                    encontrada.setDisponibilidad("PRESTADA");
                    encontrada.setAsignadoA(recibe.trim() + " · " + area.trim());
                    encontrada.setObservacion("Prestada el " + ahoraTexto());
                    mensaje = "Préstamo registrado para " + encontrada.getCodigo() + " (" + encontrada.getNombre() + ").";
                }
            }
        } else if ("devolverHerramienta".equals(accion)) {
            tabActiva = "herramientas";
            String codigo = request.getParameter("codigoDevolucion");
            String estadoDev = request.getParameter("estadoDevolucion");
            String novedad = request.getParameter("novedadDevolucion");

            if (codigo == null || codigo.trim().isEmpty()) {
                error = "Debe indicar el código de la herramienta a devolver.";
            } else {
                HerramientaItem encontrada = null;
                for (HerramientaItem h : herramientas) {
                    if (h.getCodigo().equalsIgnoreCase(codigo.trim())) {
                        encontrada = h;
                        break;
                    }
                }
                if (encontrada == null) {
                    error = "No se encontró la herramienta con código " + codigo.trim() + ".";
                } else {
                    encontrada.setDisponibilidad("DISPONIBLE");
                    encontrada.setAsignadoA("-");
                    if (estadoDev != null && !estadoDev.trim().isEmpty()) {
                        encontrada.setEstadoFisico(estadoDev.trim());
                    }
                    encontrada.setObservacion((novedad == null || novedad.trim().isEmpty())
                            ? "Devuelta el " + ahoraTexto()
                            : novedad.trim());
                    mensaje = "Devolución registrada para la herramienta " + encontrada.getCodigo() + ".";
                }
            }
        }

        String filtroActual = request.getParameter("filtro");
        if (filtroActual == null) {
            filtroActual = "";
        }
        String filtroTrim = filtroActual.trim().toLowerCase();

        List<Insumo> lotesFiltrados = new ArrayList<>();
        for (Insumo item : todosLotes) {
            boolean coincide = filtroTrim.isEmpty()
                    || item.getCodigo().toLowerCase().contains(filtroTrim)
                    || item.getNombre().toLowerCase().contains(filtroTrim)
                    || item.getCategoria().toLowerCase().contains(filtroTrim)
                    || item.getBodega().toLowerCase().contains(filtroTrim);
            if (coincide) {
                lotesFiltrados.add(item);
            }
        }

        request.setAttribute("tabActiva", tabActiva);
        request.setAttribute("listaInsumos", lotesFiltrados);
        request.setAttribute("totalLotesRegistrados", todosLotes.size());
        request.setAttribute("filtroAplicado", filtroActual);
        request.setAttribute("listaMovimientos", todosMovs);
        request.setAttribute("filtroTipo", "");
        request.setAttribute("filtroCodigoLote", "");
        request.setAttribute("listaHerramientas", herramientas);
        request.setAttribute("mensaje", mensaje);
        request.setAttribute("error", error);

        request.getRequestDispatcher("/modulo-inventario.jsp").forward(request, response);
    }
}
