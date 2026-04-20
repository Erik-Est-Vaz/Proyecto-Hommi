//Este archivo define los puntos finales (endpoints) específicos para el recurso de arrendamientos en Hommi.

import { Router } from "express";
import * as controller from "../controllers/arrendamientoController.js";

const router = Router();

router.get("/", controller.getArrendamientos);
router.get("/:id", controller.getArrendamientoById);

router.post("/", controller.createArrendamiento);     // Crear
router.put("/:id", controller.updateArrendamiento);   // Actualizar
router.delete("/:id", controller.deleteArrendamiento);// Borrar

export default router;