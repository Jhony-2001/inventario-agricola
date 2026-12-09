package com.agro.modelo;

import java.io.Serializable;

public class HerramientaItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private String codigo;
    private String nombre;
    private String categoria;
    private String bodega;
    private String estadoFisico; // BUENA, EN_REPARACION, DANADA
    private String disponibilidad; // DISPONIBLE, PRESTADA
    private String asignadoA;
    private String observacion;

    public HerramientaItem() {}

    public HerramientaItem(String codigo, String nombre, String categoria, String bodega,
                           String estadoFisico, String disponibilidad, String asignadoA, String observacion) {
        this.codigo = codigo;
        this.nombre = nombre;
        this.categoria = categoria;
        this.bodega = bodega;
        this.estadoFisico = estadoFisico;
        this.disponibilidad = disponibilidad;
        this.asignadoA = asignadoA;
        this.observacion = observacion;
    }

    public String getCodigo() { return codigo; }
    public void setCodigo(String codigo) { this.codigo = codigo; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getCategoria() { return categoria; }
    public void setCategoria(String categoria) { this.categoria = categoria; }

    public String getBodega() { return bodega; }
    public void setBodega(String bodega) { this.bodega = bodega; }

    public String getEstadoFisico() { return estadoFisico; }
    public void setEstadoFisico(String estadoFisico) { this.estadoFisico = estadoFisico; }

    public String getDisponibilidad() { return disponibilidad; }
    public void setDisponibilidad(String disponibilidad) { this.disponibilidad = disponibilidad; }

    public String getAsignadoA() { return asignadoA; }
    public void setAsignadoA(String asignadoA) { this.asignadoA = asignadoA; }

    public String getObservacion() { return observacion; }
    public void setObservacion(String observacion) { this.observacion = observacion; }
}
