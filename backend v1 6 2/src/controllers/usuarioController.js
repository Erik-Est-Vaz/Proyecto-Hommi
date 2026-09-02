import usuarioService from '../services/usuarioService.js';


export const getUsuarios = async (req, res) => {
    try {
        const data = await usuarioService.listarTodos();
        res.status(200).json(data);
    } catch (error) {
        res.status(500).json({ error: error.message });
         console.error(error);
    }
};

export const getUsuarioById = async (req, res) => {
    try {
        const data = await usuarioService.obtenerPorId(req.params.id);
        res.status(200).json(data);
    } catch (error) {
        res.status(404).json({ error: error.message });
    }
};

export const postEstudiante = async (req, res) => {
    try {
        // En HTTPS, los datos viajan cifrados en el body
        const resultado = await usuarioService.crearEstudiante(req.body);
        res.status(201).json({
            success: true,
            message: "Estudiante registrado",
            data: resultado
        });
    } catch (error) {
        res.status(400).json({ success: false, error: error.message });
    }
};

export const postArrendador = async (req, res) => {
    try {
        const resultado = await usuarioService.crearArrendador(req.body);
        res.status(201).json({
            success: true,
            message: "Arrendador registrado",
            data: resultado
        });
    } catch (error) {
        res.status(400).json({ success: false, error: error.message });
    }
};

export const putUsuario = async (req, res) => {
    try {
        const data = await usuarioService.actualizar(req.params.id, req.body);
        res.status(200).json({ mensaje: "Actualizado correctamente", data });
    } catch (error) {
        res.status(400).json({ error: error.message });
    }
};


export const deleteUsuario = async (req, res) => {
    try {
        await usuarioService.eliminar(req.params.id);
        res.status(200).json({ mensaje: "Usuario eliminado" });
    } catch (error) {
        res.status(404).json({ error: error.message });
    }
};


export const loginUsuario = async (req, res) => {
    try {
        const { correo, contrasena } = req.body;
        
        // El servicio ahora retorna: { id, perfilId, correo, tipo, token }
        const resultado = await usuarioService.login(correo, contrasena);
        
        res.status(200).json({
            success: true,
            message: "Login exitoso",
            data: {
                user_id: resultado.id,        // ID de la cuenta general
                perfil_id: resultado.perfilId, // Este es el 'arrendador_id' que piden
                tipo: resultado.tipo,
                token: resultado.token         // El pase de acceso
            }
        });
    } catch (error) {
        res.status(401).json({ 
            success: false, 
            message: error.message 
        });
    }
};