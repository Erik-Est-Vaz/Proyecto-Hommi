import jwt from 'jsonwebtoken';

export const authenticateToken = (req, res, next) => {
    // 1. Obtener el token del header (lo manda el frontend como 'Bearer TOKEN')
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    // 2. Si no hay token, es un "Invitado". 
    // Como intentó entrar a una ruta protegida (detalles), le decimos que no.
    if (!token) {
        return res.status(401).json({ 
            msg: 'Debes iniciar sesión para ver los detalles del alojamiento.' 
        });
    }

    try {
        // 3. Verificar el token usando la misma clave 'secret' que esta en usarioService
        const decoded = jwt.verify(token, 'secret');
        
        // 4. Guardamos los datos decodificados en el objeto 'req' para que el controlador los use
        // Aquí req.user tendrá: { usuarioId, perfilId, tipo }
        req.user = decoded; 
        
        next(); // ¡Todo bien! Pasa al siguiente paso (el controlador)
    } catch (error) {
        return res.status(403).json({ msg: 'Sesión expirada o token inválido.' });
    }
};