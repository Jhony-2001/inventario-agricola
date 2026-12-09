package com.agro.modelo;

import java.io.Serializable;

public class MovimientoLote implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String fechaHora;
    private String tipo; // ENTRADA o SALIDA
    private String codigoLote;
    private String insumo;
    private double cantidad;
    private String unidad;
    private String bodega;
    private String destinoOProveedor;
    private String responsable;
    private String observacion;

    public MovimientoLote() {}

    public MovimientoLote(int id, String fechaHora, String tipo, String codigoLote, String insumo,
                          double cantidad, String unidad, String bodega, String destinoOProveedor,
                          String responsable, String observacion) {
        this.id = id;
        this.fechaHora = fechaHora;
        this.tipo = tipo;
        this.codigoLote = codigoLote;
        this.insumo = insumo;
        this.cantidad = cantidad;
        this.unidad = unidad;
        this.bodega = bodega;
        this.destinoOProveedor = destinoOProveedor;
        this.responsable = responsable;
        this.observacion = observacion;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getFechaHora() { return fechaHora; }
    public void setFechaHora(String fechaHora) { this.fechaHora = fechaHora; }

    public String getTipo() { return tipo; }
    public void setTipo(String tipo) { this.tipo = tipo; }

    public String getCodigoLote() { return codigoLote; }
    public void setCodigoLote(String codigoLote) { this.codigoLote = codigoLote; }

    public String getInsumo() { return insumo; }
    public void setInsumo(String insumo) { this.insumo = insumo; }

    public double getCantidad() { return cantidad; }
    public void setCantidad(double cantidad) { this.cantidad = cantidad; }

    public String getUnidad() { return unidad; }
    public void setUnidad(String unidad) { this.unidad = unidad; }

    public String getBodega() { return bodega; }
    public void setBodega(String bodega) { this.bodega = bodega; }

    public String getDestinoOProveedor() { return destinoOProveedor; }
    public void setDestinoOProveedor(String destinoOProveedor) { this.destinoOProveedor = destinoOProveedor; }

    public String getResponsable() { return responsable; }
    public void setResponsable(String responsable) { this.responsable = responsable; }

    public String getObservacion() { return observacion; }
    public void setObservacion(String observacion) { this.observacion = observacion; }
}
