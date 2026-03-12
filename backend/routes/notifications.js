const express = require('express');
const router = express.Router();
const Notification = require('../models/Notification');
const User = require('../models/User');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

// ============================================
// ORDEM DAS ROTAS (IMPORTANTE!):
// 1. POST/PATCH/PUT/DELETE (métodos diferentes de GET)
// 2. GET sem parâmetros (/, /unread-count)
// 3. GET com paths específicos (/admin/*, /send)
// 4. GET com parâmetro + path (/:userId/unread-count)
// 5. GET com parâmetro genérico (/:userId, /:id) por último
// ============================================

// ============================================
// ROTAS CONFORME ESPECIFICAÇÃO 05-api.md
// Base URL: /api/notifications
// ============================================

// POST /api/notifications - Criar notificação (conforme 05-api.md)
// Body: { title: string, message: string, userId: string }
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { title, message, userId } = req.body;

    if (!title || !message || !userId) {
      return res.status(400).json({ error: 'title, message e userId são obrigatórios' });
    }

    const notification = await Notification.create(title, message, userId);

    // Emitir via WebSocket (conforme 06-realtime.md)
    const io = req.app.get('io');
    io.to(userId).emit('new_notification', notification);

    res.status(201).json(notification);
  } catch (error) {
    console.error('Erro ao criar notificação:', error);
    res.status(500).json({ error: 'Erro ao criar notificação' });
  }
});

// PATCH /api/notifications/:id/read - Marcar como lida (conforme 05-api.md)
router.patch('/:id/read', authMiddleware, async (req, res) => {
  try {
    const notification = await Notification.markAsRead(req.params.id, req.user.id);
    if (!notification) {
      return res.status(404).json({ error: 'Notificação não encontrada' });
    }
    res.json(notification);
  } catch (error) {
    console.error('Erro ao marcar notificação:', error);
    res.status(500).json({ error: 'Erro ao marcar notificação como lida' });
  }
});

// GET /api/notifications/:userId/unread-count - Contador (conforme 05-api.md)
router.get('/:userId/unread-count', authMiddleware, async (req, res) => {
  try {
    const count = await Notification.getUnreadCount(req.params.userId);
    res.json({ count });
  } catch (error) {
    console.error('Erro ao contar notificações:', error);
    res.status(500).json({ error: 'Erro ao contar notificações' });
  }
});

// GET /api/notifications/:userId - Obter notificações (conforme 05-api.md)
router.get('/:userId', authMiddleware, async (req, res) => {
  try {
    const notifications = await Notification.getByUserId(req.params.userId);
    res.json(notifications);
  } catch (error) {
    console.error('Erro ao buscar notificações:', error);
    res.status(500).json({ error: 'Erro ao buscar notificações' });
  }
});

// ============================================
// ROTAS ADICIONAIS (EXTRAS - MELHORIAS)
// ============================================

// GET /api/notifications/me - Obter notificações do usuário logado
router.get('/me', authMiddleware, async (req, res) => {
  try {
    const notifications = await Notification.getByUserId(req.user.id);
    res.json(notifications);
  } catch (error) {
    console.error('Erro ao buscar notificações:', error);
    res.status(500).json({ error: 'Erro ao buscar notificações' });
  }
});

// GET /api/notifications/me/unread-count - Contador do usuário logado
router.get('/me/unread-count', authMiddleware, async (req, res) => {
  try {
    const count = await Notification.getUnreadCount(req.user.id);
    res.json({ count });
  } catch (error) {
    console.error('Erro ao contar notificações:', error);
    res.status(500).json({ error: 'Erro ao contar notificações' });
  }
});

// PATCH /api/notifications/me/read-all - Marcar todas como lidas (usuário logado)
router.patch('/me/read-all', authMiddleware, async (req, res) => {
  try {
    await Notification.markAllAsRead(req.user.id);
    res.json({ message: 'Todas as notificações foram marcadas como lidas' });
  } catch (error) {
    console.error('Erro ao marcar todas notificações:', error);
    res.status(500).json({ error: 'Erro ao marcar todas notificações como lidas' });
  }
});

// POST /api/notifications/send - Admin: Enviar com broadcast
router.post('/send', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { title, message, userId, broadcast } = req.body;

    if (!title || !message) {
      return res.status(400).json({ error: 'Título e mensagem são obrigatórios' });
    }

    let notifications = [];

    if (broadcast) {
      const users = await User.getAll();
      for (const user of users) {
        const notification = await Notification.create(title, message, user.id);
        notifications.push(notification);
      }
    } else if (userId) {
      const notification = await Notification.create(title, message, userId);
      notifications.push(notification);
    } else {
      return res.status(400).json({ error: 'Especifique userId ou use broadcast: true' });
    }

    const io = req.app.get('io');
    notifications.forEach(notification => {
      io.to(notification.user_id).emit('new_notification', notification);
    });

    res.status(201).json({
      message: 'Notificação(ões) enviada(s) com sucesso',
      count: notifications.length,
      notifications
    });
  } catch (error) {
    console.error('Erro ao enviar notificação:', error);
    res.status(500).json({ error: 'Erro ao enviar notificação' });
  }
});

// PUT /api/notifications/read-all - Marcar todas como lidas
router.put('/read-all', authMiddleware, async (req, res) => {
  try {
    await Notification.markAllAsRead(req.user.id);
    res.json({ message: 'Todas as notificações foram marcadas como lidas' });
  } catch (error) {
    console.error('Erro ao marcar todas notificações:', error);
    res.status(500).json({ error: 'Erro ao marcar todas notificações como lidas' });
  }
});

// PUT /api/notifications/:id/read - Marcar como lida (alternativa PUT)
router.put('/:id/read', authMiddleware, async (req, res) => {
  try {
    const notification = await Notification.markAsRead(req.params.id, req.user.id);
    if (!notification) {
      return res.status(404).json({ error: 'Notificação não encontrada' });
    }
    res.json(notification);
  } catch (error) {
    console.error('Erro ao marcar notificação:', error);
    res.status(500).json({ error: 'Erro ao marcar notificação como lida' });
  }
});

// DELETE /api/notifications/:id - Deletar notificação
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const notification = await Notification.delete(req.params.id, req.user.id);
    if (!notification) {
      return res.status(404).json({ error: 'Notificação não encontrada' });
    }
    res.json({ message: 'Notificação deletada com sucesso' });
  } catch (error) {
    console.error('Erro ao deletar notificação:', error);
    res.status(500).json({ error: 'Erro ao deletar notificação' });
  }
});

// GET /api/notifications/admin/all - Admin: Todas as notificações
router.get('/admin/all', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const notifications = await Notification.getAll();
    res.json(notifications);
  } catch (error) {
    console.error('Erro ao buscar todas notificações:', error);
    res.status(500).json({ error: 'Erro ao buscar notificações' });
  }
});

// GET /api/notifications/admin/users - Admin: Todos os usuários
router.get('/admin/users', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const users = await User.getAll();
    res.json(users);
  } catch (error) {
    console.error('Erro ao buscar usuários:', error);
    res.status(500).json({ error: 'Erro ao buscar usuários' });
  }
});

// GET /api/notifications/unread-count - Contador (usa JWT do usuário logado)
router.get('/unread-count', authMiddleware, async (req, res) => {
  try {
    const count = await Notification.getUnreadCount(req.user.id);
    res.json({ count });
  } catch (error) {
    console.error('Erro ao contar notificações:', error);
    res.status(500).json({ error: 'Erro ao contar notificações' });
  }
});

// GET /api/notifications - Obter notificações do usuário logado (usa JWT)
router.get('/', authMiddleware, async (req, res) => {
  try {
    const notifications = await Notification.getByUserId(req.user.id);
    res.json(notifications);
  } catch (error) {
    console.error('Erro ao buscar notificações:', error);
    res.status(500).json({ error: 'Erro ao buscar notificações' });
  }
});

module.exports = router;
