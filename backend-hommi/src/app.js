import express from "express"; // El framework para crear el servidor
import cors from "cors";        // Permite que aplicaciones externas (Frontend) se conecten
import arrendamientoRoutes from "./routes/arrendamientoRoutes.js"; // Importa tus rutas modularizadas

const app = express(); // Inicializa la aplicación de Express

//Cambia la configuración de CORS por esta más específica
app.use(cors({
    origin: '*', // Permite que cualquier frontend se conecte
    allowedHeaders: ['Content-Type', 'Bypass-Tunnel-Reminder'] 
}));
app.use(express.json()); // El "Traductor": Convierte el cuerpo de las peticiones (JSON) en objetos JS



// Ruta Raíz: Sirve para verificar visualmente que el servidor responde
app.get("/", (req, res) => {
    res.send(`
        <h1>Bienvenido a la API de Hommi</h1>
        <p>El servidor está funcionando correctamente.</p>
        <p>Prueba el endpoint de <a href="/arrendamientos">Arrendamientos</a></p>
    `);
});

// Health Ping
app.get("/health", (req, res) => res.json({ status: "UP" }));

// Conectamos las rutas de Hommi
app.use("/arrendamientos", arrendamientoRoutes);

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => console.log(`Servidor en puerto ${PORT}`));