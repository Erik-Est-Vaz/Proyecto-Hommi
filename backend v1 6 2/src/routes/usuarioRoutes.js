import { Router } from "express";
import * as controller from  '../controllers/usuarioController.js';

const router = Router();

router.post('/login',controller.loginUsuario);
router.post('/registro-estudiante', controller.postEstudiante); //Registra estudiante
router.post('/registro-arrendador', controller.postArrendador); //Registra arrendador
router.get('/', controller.getUsuarios);             //Ver todos los usuarios
router.get('/:id', controller.getUsuarioById);       //Ver usuario por ID
router.put('/:id', controller.putUsuario);           //Editar usuario por ID 
router.delete('/:id', controller.deleteUsuario);     //Eliminar usuario por ID

export default router;