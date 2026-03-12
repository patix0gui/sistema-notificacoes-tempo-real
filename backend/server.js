const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const cors = require('cors');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: process.env.FRONTEND_URL || 'http://localhost:3000',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    credentials: true
  }
});

// Middlewares
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Tornar io acessível nas rotas
app.set('io', io);

// Importar rotas
const authRoutes = require('./routes/auth');
const notificationRoutes = require('./routes/notifications');

// Rotas
app.use('/api/auth', authRoutes);
app.use('/api/notifications', notificationRoutes);

// Rota de teste
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'API funcionando' });
});

// WebSocket Authentication e Eventos
io.use((socket, next) => {
  const token = socket.handshake.auth.token;
  
  if (!token) {
    return next(new Error('Authentication error'));
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    socket.userId = decoded.id;
    socket.userRole = decoded.role;
    next();
  } catch (error) {
    next(new Error('Authentication error'));
  }
});

io.on('connection', (socket) => {
  console.log(`✓ Usuário conectado: ${socket.userId}`);

  // Entrar na sala do próprio usuário para receber notificações
  socket.join(socket.userId);

  // Evento de desconexão
  socket.on('disconnect', () => {
    console.log(`✗ Usuário desconectado: ${socket.userId}`);
  });

  // Evento para confirmar leitura de notificação
  socket.on('notification-read', (notificationId) => {
    console.log(`Notificação ${notificationId} lida por ${socket.userId}`);
  });
});

// Iniciar servidor
const PORT = process.env.PORT || 5000;

server.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════════════════╗
║   🔔 Sistema de Notificações em Tempo Real        ║
║                                                    ║
║   Servidor rodando na porta ${PORT}                   ║
║   WebSocket habilitado                             ║
║   Ambiente: ${process.env.NODE_ENV || 'development'}                      ║
╚════════════════════════════════════════════════════╝
  `);
});

module.exports = { app, server, io };
