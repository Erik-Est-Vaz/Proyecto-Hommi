import express from "express"; // El framework para crear el servidor
import cors from "cors";        // Permite que aplicaciones externas (Frontend) se conecten
import helmet from 'helmet';
import path from "path"; // <--- Importante para manejar rutas de carpetas
import { fileURLToPath } from 'url';
// Importa tus rutas modularizadas
import alojamientoRoutes from "./routes/alojamientoRoutes.js"; 
import usuarioRoutes from './routes/usuarioRoutes.js';

// Configuraciones para ES Modules (necesarias para leer carpetas)
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express(); // Inicializa la aplicación de Express

app.use(cors({
    origin: '*', 
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type','Authorization','bypass-tunnel-reminder'],
}));

app.options('/*any', cors()); 

app.use(express.json()); // El "Traductor": Convierte el cuerpo de las peticiones (JSON) en objetos JS


// --- 1. SERVIR ARCHIVOS ESTÁTICOS ---
// Aquí le dices a Express que busque los archivos del Web_Dev en la carpeta "public" o "dist"
app.use(express.static(path.join(__dirname, '../public')));

// Conectamos las rutas de Hommi
app.use("/api/alojamientos", alojamientoRoutes);
app.use("/api/usuarios", usuarioRoutes);

// Health Ping
app.get("/api/health", (req, res) => res.json({ status: "UP" }));


// --- 3. EL "COMODÍN" PARA EL FRONTEND ---
// Borra el app.get("/") que tenías antes y pon este:
app.get("/*any", (req, res) => {
    res.sendFile(path.join(__dirname, '../public', 'index.html'));
});



// Ruta Raíz: Sirve para verificar visualmente que el servidor responde
/*app.get("/", (req, res) => {
    res.send(`
        <h1>Bienvenido a la API de Hommi</h1>
        <p>El servidor está funcionando correctamente.</p>
        <p>Prueba el endpoint de <a href="/alojamiento">Alojamiento</a></p>
    `);
});*/

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => console.log(`Servidor en puerto ${PORT}`));