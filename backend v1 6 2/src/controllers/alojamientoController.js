import alojamientoService from '../services/alojamientoService.js';
import s3Service from '../services/s3Service.js'

// --- 1. ALTA DE ALOJAMIENTO (Arrendador) ---
export const createAlojamiento = async (req, res) => {
    try {
        // 1. Extraemos los arreglos directamente del body
        const serviciosIds = req.body.serviciosIds;
        const imagenesUrls = req.body.imagenesUrls;

        // 2. Pasamos req.body completo para los datos, y los arreglos individualmente
        // Esto garantiza que Sequelize encuentre 'direccion', 'colonia', etc., intactos
        const resultado = await alojamientoService.create(req.body, serviciosIds, imagenesUrls);

        // 3. Responder con el éxito
        return res.status(201).json(resultado);

    } catch (error) {
        console.error("Error en el controlador:", error);
        return res.status(500).json({ 
            success: false,
            msg: "Error interno al crear el alojamiento",
            error: error.message 
        });
    }
};

// --- 2. CONSULTAR TODOS (Estudiante) ---
export const getAlojamientos = async (req, res) => {
    try {
        // USAMOS EL SERVICE en lugar de Alojamiento.findAll
        const alojamientos = await alojamientoService.getAllAprobados();
        res.json(alojamientos);
    } catch (error) {
        res.status(500).json({ 
            msg: 'Error al obtener alojamientos',
            error: error.message 
        });
         console.error(error);
    }
};

// --- OBTENER DETALLE DE UN ALOJAMIENTO POR ID ---
export const getAlojamientoById = async (req, res) => {
    const { id } = req.params;

    try {
        // Llamamos al método getById del Service
        const alojamiento = await alojamientoService.getById(id);
        
        // Si el Service no lanza error y encuentra el objeto, lo enviamos
        res.json(alojamiento);
    } catch (error) {
        // Si el Service lanza el error 'Alojamiento no encontrado'
        if (error.message === 'Alojamiento no encontrado') {
            return res.status(404).json({ msg: error.message });
        }

        // Para cualquier otro error (problemas de base de datos, etc.)
        console.error("Error en getAlojamientoById:", error);
        res.status(500).json({ 
            msg: 'Error al obtener los detalles del alojamiento.',
            error: error.message 
        });
    }
};


// --- 3. EDITAR ALOJAMIENTO (Arrendador) ---
export const updateAlojamiento = async (req, res) => {
    const { id } = req.params;
    const { arrendador_id, servicios, imagenesUrls, ...datosActualizados } = req.body;

    try {
        // Delegamos todo al service
        const resultado = await alojamientoService.update(id, arrendador_id, datosActualizados, servicios,imagenesUrls);
        res.json({ msg: 'Actualizado correctamente', alojamiento: resultado });
    } catch (error) {
        // Manejamos los errores que lanza el service
        if (error.message === 'No autorizado') return res.status(403).json({ msg: error.message });
        if (error.message === 'Alojamiento no encontrado') return res.status(404).json({ msg: error.message });
        res.status(500).json({ msg: 'Error al actualizar', error: error.message });
    }
};

// --- 4. BORRAR ALOJAMIENTO (Arrendador) ---
export const deleteAlojamiento = async (req, res) => {
    const { id } = req.params;

    try {
        // Delegamos todo al service
        const { perfilId, tipo } = req.user;
        await alojamientoService.delete(id, perfilId, tipo);
        res.json({ msg: 'Alojamiento eliminado' });
    } catch (error) {
        if (error.message === 'No autorizado') return res.status(403).json({ msg: error.message });
        if (error.message === 'Alojamiento no encontrado') return res.status(404).json({ msg: error.message });
        
        console.error(error);
        res.status(500).json({ msg: 'Error al eliminar', error: error.message });
    }
};

// Pedir permiso para subir MÚLTIPLES fotos (hasta 5) a S3 en AWS
export const getPresignedUrls = async (req, res) => {
    // Esperamos un arreglo en el body: { "archivos": [ { "fileName": "f1.jpg", "fileType": "image/jpeg" }, ... ] }
    const { archivos } = req.body; 

    try {
        // 1. Validar que venga el arreglo y no esté vacío
        if (!archivos || !Array.isArray(archivos) || archivos.length === 0) {
            return res.status(400).json({ 
                success: false, 
                msg: "Debe proporcionar una lista de archivos válida." 
            });
        }

        // 2. Validar el límite estricto de hasta 5 fotos solicitado por la rúbrica
        if (archivos.length > 5) {
            return res.status(400).json({ 
                success: false, 
                msg: "Operación rechazada. No se permite generar más de 5 URLs firmadas por alojamiento." 
            });
        }

        // 3. Iterar y disparar la generación de URLs firmadas usando tu S3Service
        const promesasUrls = archivos.map(async (archivo) => {
            const { fileName, fileType } = archivo;

            if (!fileName || !fileType) {
                throw new Error("Datos incompletos en uno de los archivos");
            }

            // Llamamos a tu método de la clase S3Service
            const dataS3 = await s3Service.generateUploadUrl(fileName, fileType);
            
            // Retornamos la estructura mapeada con lo que tu servicio devuelve
            return {
                fileName,
                uploadUrl: dataS3.uploadUrl, // URL temporal para que el Frontend suba la foto a AWS
                key: dataS3.key,             // El nombre único generado con Date.now()
                imageUrl: dataS3.imageUrl    // La URL pública/final que se guardará en la tabla alojamiento_imagen
            };
        });

        // Resolvemos todas las promesas al mismo tiempo (súper rápido)
        const resultados = await Promise.all(promesasUrls);

        // 4. Responder al Frontend con el lote de accesos autorizados
        res.json({
            success: true,
            msg: "URLs firmadas generadas con éxito para " + resultados.length + " archivos.",
            archivos: resultados
        });

    } catch (error) {
        console.error("Error en getPresignedUrls:", error);
        res.status(500).json({ 
            success: false, 
            msg: error.message === "Datos incompletos en uno de los archivos" 
                ? "Faltan datos de nombre o tipo en la lista de archivos" 
                : "Error al generar las URLs firmadas de AWS S3" 
        });
    }
};

//BUSCADOR PÚBLICO (Estudiantes e Invitados)
export const buscarAlojamientos = async (req, res) => {
    let { query, precioMax } = req.query;
    try {
        
        if (precioMax) {
            precioMax = precioMax.replace(/[^0-9.]/g, ''); 
        }

        const resultados = await alojamientoService.buscar({ termino: query, precioMax });
        if (resultados.length === 0) {
            return res.status(404).json({ 
                success: false,
                msg: 'No se encontraron alojamientos que coincidan con los criterios de búsqueda.',
                resultados: [] 
            });
        }

        

        // Si sí hay resultados, los mandamos normalmente
        res.json(resultados);
    } catch (error) {
        res.status(500).json({ msg: 'Error en la búsqueda pública', error: error.message });
    }
};

//USCADOR PRIVADO (Arrendador - Mis Alojamiento)
export const buscarMisAlojamientos = async (req, res) => {
    let { query, precioMax } = req.query;
    try {
        // Obtenemos de forma segura el perfilId de quien inició sesión
        const { perfilId } = req.user; 

        if (precioMax) {
            precioMax = precioMax.replace(/[^0-9.]/g, ''); 
        }

        const resultados = await alojamientoService.buscarMisAlojamientos(
            { termino: query, precioMax },
            perfilId
        );

        if (resultados.length === 0) {
            return res.status(404).json({ 
                success: false,
                msg: 'No encontramos ninguna de tus propiedades con esos criterios.',
                resultados: [] 
            });
        }
        // Si sí hay resultados, los mandamos normalmente   
        res.json(resultados);
    } catch (error) {
        res.status(500).json({ msg: 'Error en la búsqueda privada', error: error.message });
    }
};