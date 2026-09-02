import { Usuario, Estudiante, Arrendador, Administrador, sequelize } from '../models/index.js';
import jwt from 'jsonwebtoken';

class UsuarioService {

    // GET: Obtener todos los usuarios con sus perfiles
    async listarTodos() {
        return await Usuario.findAll({
            include: [
                { model: Estudiante, as: 'perfilEstudiante' },
                { model: Arrendador, as: 'perfilArrendador' }
            ]
        });
    }

    // GET :id - Obtener un usuario específico por ID
    async obtenerPorId(id) {
        const usuario = await Usuario.findByPk(id, {
            include: [
                { model: Estudiante, as: 'perfilEstudiante' },
                { model: Arrendador, as: 'perfilArrendador' }
            ]
        });
        if (!usuario) throw new Error('Usuario no encontrado');
        return usuario;
    }

    // Registro de Estudiante con Transacción 
    async crearEstudiante(datos) {
        const t = await sequelize.transaction();
        try {
            const usuario = await Usuario.create({
                nombre: datos.nombre,
                correo: datos.correo,
                contrasena: datos.contrasena
            }, { transaction: t });

            const estudiante = await Estudiante.create({
                id_usuario: usuario.id_usuario,
                universidad: datos.universidad,
                id_catsexo: datos.id_catsexo
            }, { transaction: t });

            await t.commit();
            return { usuario, estudiante };
        } catch (error) {
            await t.rollback();
            throw error;
        }
    }


    // Registro de Arrendador
    async crearArrendador(datos) {
        const t = await sequelize.transaction();
        try {
            const usuario = await Usuario.create({
                nombre: datos.nombre,
                correo: datos.correo,
                contrasena: datos.contrasena
            }, { transaction: t });

            const arrendador = await Arrendador.create({
                id_usuario: usuario.id_usuario,
                telefono: datos.telefono
            }, { transaction: t });

            await t.commit();
            return { usuario, arrendador };
        } catch (error) {
            await t.rollback();
            throw error;
        }
    }

    // PUT - Actualizar datos del usuario
    async actualizar(id, datos) {
        const usuario = await Usuario.findByPk(id);
        if (!usuario) throw new Error('Usuario no encontrado');
        
        // El método .update() de Sequelize genera el SQL automáticamente
        return await usuario.update(datos);
    }

    // DELETE - Eliminar usuario
    async eliminar(id) {
        const usuario = await Usuario.findByPk(id);
        if (!usuario) throw new Error('Usuario no encontrado');
        
        // Gracias al ON DELETE CASCADE de tu SQL, esto borrará también en Estudiante/Arrendador
        return await usuario.destroy();
    }
    
    // 1. Buscar al usuario por correo
    async login(correo, contrasena) {
    const usuario = await Usuario.findOne({ 
        where: { correo: correo },
        include: [
            { model: Estudiante, as: 'perfilEstudiante' },
            { model: Arrendador, as: 'perfilArrendador' },
            { model: Administrador, as: 'perfilAdministrador' },
        ]
    });

    if (!usuario) throw new Error('El correo no está registrado');
    if (usuario.contrasena !== contrasena) throw new Error('Contraseña incorrecta');

    let tipo = null;
    let perfilId = null;

    // 1. Usamos el nombre real de tu columna PK
    const userIdReal = usuario.id_usuario; 

    // 2. Identificamos el tipo y el ID del perfil
    if (usuario.perfilEstudiante) {
        tipo = 'estudiante';
        // En tu tabla estudiante la PK también es id_usuario
        perfilId = usuario.perfilEstudiante.id_usuario; 
    } else if (usuario.perfilArrendador) {
        tipo = 'arrendador';
        // En tu tabla arrendador la PK también es id_usuario
        perfilId = usuario.perfilArrendador.id_usuario; 
    }else if (usuario.perfilAdministrador) {
        tipo = 'administrador';
        // En tu tabla administrador la PK también es id_usuario
        perfilId = usuario.perfilAdministrador.id_usuario; 
    } 

    // 3. Generamos el Token con los datos correctos
    const token = jwt.sign(
        { 
            usuarioId: userIdReal, 
            perfilId: perfilId, 
            tipo: tipo 
        },
        'secret', 
        { expiresIn: '1h' }
    );

    return {
        id: userIdReal,
        perfilId: perfilId,
        tipo: tipo,
        token: token
    };
}

}

export default new UsuarioService();