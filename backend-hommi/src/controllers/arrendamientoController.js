//Importamos todas las funciones del archivo de servicios. 
//Esto permite que el controlador delegue la búsqueda de datos a la ruta en la lógica del negocio.
import * as arrendamientoService from "../services/arrendamientoService.js";

export const getArrendamientos = (req, res) => {
    const datos = arrendamientoService.getAll(); // Pide los datos al servicio
    res.json(datos);  // Responde al cliente con un formato JSON
};

export const getArrendamientoById = (req, res) => {
    const id = parseInt(req.params.id);
    const resultado = arrendamientoService.getById(id);
    
    if (!resultado) {
        return res.status(404).json({ error: "No encontrado" });
    }
    res.json(resultado);
};


export const createArrendamiento = (req, res) => {
    const nuevo = arrendamientoService.create(req.body);
    res.status(201).json(nuevo); // 201 significa "Creado con éxito"
};

export const updateArrendamiento = (req, res) => {
    const id = parseInt(req.params.id);
    const actualizado = arrendamientoService.update(id, req.body);
    
    if (!actualizado) {
        return res.status(404).json({ error: "Arrendamiento no encontrado" });
    }
    res.json(actualizado);
};

export const deleteArrendamiento = (req, res) => {
    const id = parseInt(req.params.id);
    const eliminado = arrendamientoService.remove(id);
    
    if (!eliminado) {
        return res.status(404).json({ error: "Arrendamiento no encontrado" });
    }
    res.status(204).send(); // 204 significa "Éxito, pero no hay contenido que devolver"
};