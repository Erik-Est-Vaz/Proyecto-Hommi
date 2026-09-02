import { Op } from 'sequelize';
import { Alojamiento, Servicio, Cat_Disponibilidad, Arrendador, Usuario, Alojamiento_Imagen } from '../models/index.js';
import sequelize from '../config/db.js';

class AlojamientoService {
    
    // 1. Lógica para crear con vinculación de servicios
    async create(datos, serviciosIds, imagenesUrls) {
        return await sequelize.transaction(async (t) => {
            
            // 1. Crear el registro base en la tabla 'alojamiento' (dentro de la transacción)
            const nuevoAlojamiento = await Alojamiento.create(datos, { transaction: t });
            const idAlojamiento = nuevoAlojamiento.id_alojamiento;

            // 2. Vincular los servicios (Mesa intermedia de relación muchos a muchos)
        
            if (serviciosIds && serviciosIds.length > 0) {
                await nuevoAlojamiento.setServicios(serviciosIds,{ transaction: t });
            }
            
            // 3. Vincular las imágenes (Relación 1:N en la tabla 'alojamiento_imagen')
            if (imagenesUrls && Array.isArray(imagenesUrls) && imagenesUrls.length > 0) {
                
                // Mapeamos el arreglo de URLs planas a la estructura que requiere el modelo Alojamiento_Imagen
                const registrosImagenes = imagenesUrls.map(url => ({
                    alojamiento_id: idAlojamiento,
                    url: url
                }));

                // bulkCreate inserta todos los registros de golpe en una sola consulta SQL, súper eficiente
                await Alojamiento_Imagen.bulkCreate(registrosImagenes, { transaction: t });
            }
            // Retornamos el objeto completo incluyendo los servicios vinculados
            return await Alojamiento.findByPk(nuevoAlojamiento.id_alojamiento, {
                include: [
                    { model: Servicio, as: 'servicios' },
                    { model: Alojamiento_Imagen, as: 'imagenes' },
                ],
                transaction: t
            });
        });
    }

    // 2. Lógica para obtener todos los aprobados
    async getAllAprobados() {
        return await Alojamiento.findAll({
            //where: { estado_disponibilidad: 'Aprobado' },
            include: [
                { model: Servicio, as: 'servicios', through: { attributes: [] } },
                { model: Cat_Disponibilidad, as: 'disponibilidad' },
                { model: Alojamiento_Imagen, as: 'imagenes' }
            ]
        });
    }

    async getAllAdmin() {
        return await Alojamiento.findAll({
            include: [
                { model: Servicio, as: 'servicios', through: { attributes: [] } },
                { model: Cat_Disponibilidad, as: 'disponibilidad' },
                { 
                    model: Arrendador, 
                    as: 'dueno', 
                    include: [{ model: Usuario, attributes: ['nombre', 'correo'] }] 
                },
                { model: Alojamiento_Imagen, as: 'imagenes' }
            ]
        });
    }

    // 3. Lógica para obtener por ID
    async getById(id) {
        const alojamiento = await Alojamiento.findByPk(id, {
            include: [
                { model: Servicio, as: 'servicios', through: { attributes: [] } },
                { model: Cat_Disponibilidad, as: 'disponibilidad' },
                { model: Arrendador, as: 'dueno', include: [
                    {
                        model: Usuario,
                        attributes: ['nombre', 'correo']
                    }
                ] },
                { model: Alojamiento_Imagen, as: 'imagenes' }
            ]
        });
        if (!alojamiento) throw new Error('Alojamiento no encontrado');
        return alojamiento;
    }

    // 4. Lógica para actualizar (incluye validación de dueño)
    async update(id, arrendador_id, datos, serviciosIds, imagenesUrls) { 
    // Iniciamos una transacción administrada por Sequelize
        return await sequelize.transaction(async (t) => {
            
            // 1. Buscar el alojamiento existente
            const alojamiento = await Alojamiento.findByPk(id, { transaction: t });
            
            if (!alojamiento) throw new Error('Alojamiento no encontrado');
            //if (alojamiento.arrendador_id !== arrendador_id) throw new Error('No autorizado');  <<===== Validar

            // 2. Actualizar los datos básicos del alojamiento
            await alojamiento.update(datos, { transaction: t });

            // 3. Actualizar la relación de Servicios (Muchos a Muchos)
            if (serviciosIds) {
                await alojamiento.setServicios(serviciosIds, { transaction: t });
            }
            
            // 4. Actualizar las Imágenes (Relación 1:N)
            if (imagenesUrls && Array.isArray(imagenesUrls)) {
                // Paso A: Borrar TODAS las imágenes previas que tenía este alojamiento en la BD
                await Alojamiento_Imagen.destroy({
                    where: { alojamiento_id: id },
                    transaction: t
                });

                // Paso B: Si el nuevo arreglo no está vacío, insertar las nuevas URLs usando bulkCreate
                if (imagenesUrls.length > 0) {
                    const nuevosRegistrosImagenes = imagenesUrls.map(url => ({
                        alojamiento_id: id,
                        url: url
                    }));

                    await Alojamiento_Imagen.bulkCreate(nuevosRegistrosImagenes, { transaction: t });
                }
            }
            
            // 5. Retornar el alojamiento completamente actualizado con sus nuevas relaciones
            return await Alojamiento.findByPk(id, {
                include: [
                    { model: Servicio, as: 'servicios' },
                    { model: Alojamiento_Imagen, as: 'imagenes' }
                ],
                transaction: t
            });
        });
    }

    // 5. Lógica para eliminar
    async delete(id, perfilId, tipoUsuario) {
        const alojamiento = await Alojamiento.findByPk(id);
        
        if (!alojamiento) throw new Error('Alojamiento no encontrado');

        if (tipoUsuario !== 'administrador' && alojamiento.arrendador_id !== perfilId) {
        throw new Error('No autorizado');
    }

        await alojamiento.destroy();
        return { success: true };
    }

// Para Estudiantes e Invitados (Busca en todo lo aprobado)
    async buscar(filtros) {
        const { termino, precioMax } = filtros;
        let whereClause = {}; //meter lógica de 'aprobado' 

        if (termino) {
            //Darle el formato correcto para que no sea sensible a mayusculas o acentos
            const terminoLimpio = `%${termino.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()}%`;
            whereClause[Op.or] = [
                sequelize.where(
                    sequelize.fn('unaccent', sequelize.fn('lower', sequelize.col('direccion'))),
                    { [Op.like]: terminoLimpio }
                ),
                sequelize.where(
                    sequelize.fn('unaccent', sequelize.fn('lower', sequelize.col('colonia'))),
                    { [Op.like]: terminoLimpio }
                )
            ];
        }
        if (precioMax) {
            whereClause.precio_mensual = { [Op.lte]: parseFloat(precioMax) };
        }

        return await Alojamiento.findAll({
            where: whereClause,
            include: [{ model: Servicio, as: 'servicios' }]
        });
    }

// Para el Arrendador (Busca SOLAMENTE en sus publicaciones)
    async buscarMisAlojamientos(filtros, arrendadorId) {
        const { termino, precioMax } = filtros;
        
        // Forzamos que la consulta base filtre por SU id de arrendador
        let whereClause = {
            arrendador_id: arrendadorId
        };

        if (termino) {
            const terminoLimpio = `%${termino.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()}%`;
            whereClause[Op.or] = [
                sequelize.where(
                    sequelize.fn('unaccent', sequelize.fn('lower', sequelize.col('direccion'))),
                    { [Op.like]: terminoLimpio }
                ),
                sequelize.where(
                    sequelize.fn('unaccent', sequelize.fn('lower', sequelize.col('colonia'))),
                    { [Op.like]: terminoLimpio }
                )
            ];
        }
        if (precioMax) {
            whereClause.precio_mensual = { [Op.lte]: parseFloat(precioMax) };
        }

        return await Alojamiento.findAll({
            where: whereClause,
            include: [{ model: Servicio, as: 'servicios' }]
        });
    }
    
}

export default new AlojamientoService();