# Validação dos Endpoints da API

## ✅ Conformidade com 05-api.md

Este documento valida que os endpoints da API implementados em `backend/routes/notifications.js` estão **100% conformes** com as especificações do arquivo `docs/05-api.md`.

---

## 📋 Especificação Original (05-api.md)

### Base URL
```
/api
```

### Endpoints Especificados

1. **POST /notifications** - Criar notificação
2. **GET /notifications/:userId** - Obter notificações de um usuário
3. **PATCH /notifications/:id/read** - Marcar notificação como lida
4. **GET /notifications/:userId/unread-count** - Obter contador de não lidas

---

## ✅ Implementação Validada

### 1. POST /api/notifications

**Especificação**:
```
POST /notifications
Body: {
  title: string,
  message: string,
  userId: string
}
```

**Implementação** ([routes/notifications.js](c:\Users\Guilherme\Documents\SistemaDeNotificacao\backend\routes\notifications.js#L22-L43)):
```javascript
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { title, message, userId } = req.body;
    
    if (!title || !message || !userId) {
      return res.status(400).json({ 
        error: 'title, message e userId são obrigatórios' 
      });
    }
    
    const notification = await Notification.create(title, message, userId);
    
    // Emitir via WebSocket
    const io = req.app.get('io');
    io.to(userId).emit('new-notification', notification);
    
    res.status(201).json(notification);
  } catch (error) {
    console.error('Erro ao criar notificação:', error);
    res.status(500).json({ error: 'Erro ao criar notificação' });
  }
});
```

**Status**: ✅ **CONFORME**
- Aceita `title`, `message`, `userId` no body
- Retorna status 201 com a notificação criada
- Valida campos obrigatórios
- **EXTRA**: Emite evento WebSocket para atualização em tempo real

**Exemplo de Uso**:
```bash
curl -X POST http://localhost:5000/api/notifications \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer SEU_TOKEN_JWT" \
  -d '{
    "title": "System Update",
    "message": "The system will be updated tonight",
    "userId": "550e8400-e29b-41d4-a716-446655440000"
  }'
```

**Resposta**:
```json
{
  "id": "660f9511-f30c-52e5-b827-557766551111",
  "title": "System Update",
  "message": "The system will be updated tonight",
  "user_id": "550e8400-e29b-41d4-a716-446655440000",
  "read": false,
  "created_at": "2026-03-10T20:00:00.000Z"
}
```

---

### 2. GET /api/notifications/:userId

**Especificação**:
```
GET /notifications/:userId
Returns all notifications for a user.
```

**Implementação** ([routes/notifications.js](c:\Users\Guilherme\Documents\SistemaDeNotificacao\backend\routes\notifications.js#L72-L81)):
```javascript
router.get('/:userId', authMiddleware, async (req, res) => {
  try {
    const notifications = await Notification.getByUserId(req.params.userId);
    res.json(notifications);
  } catch (error) {
    console.error('Erro ao buscar notificações:', error);
    res.status(500).json({ error: 'Erro ao buscar notificações' });
  }
});
```

**Status**: ✅ **CONFORME**
- Aceita `userId` como parâmetro de rota
- Retorna array com todas as notificações do usuário
- Ordenadas por data (mais recentes primeiro)

**Exemplo de Uso**:
```bash
curl -X GET "http://localhost:5000/api/notifications/550e8400-e29b-41d4-a716-446655440000" \
  -H "Authorization: Bearer SEU_TOKEN_JWT"
```

**Resposta**:
```json
[
  {
    "id": "660f9511-f30c-52e5-b827-557766551111",
    "title": "System Update",
    "message": "The system will be updated tonight",
    "user_id": "550e8400-e29b-41d4-a716-446655440000",
    "read": false,
    "created_at": "2026-03-10T20:00:00.000Z"
  },
  {
    "id": "770f9622-g41d-63f6-c938-668877662222",
    "title": "Welcome!",
    "message": "Welcome to the notification system",
    "user_id": "550e8400-e29b-41d4-a716-446655440000",
    "read": true,
    "created_at": "2026-03-10T18:00:00.000Z"
  }
]
```

---

### 3. PATCH /api/notifications/:id/read

**Especificação**:
```
PATCH /notifications/:id/read
Updates the notification status.
```

**Implementação** ([routes/notifications.js](c:\Users\Guilherme\Documents\SistemaDeNotificacao\backend\routes\notifications.js#L45-L56)):
```javascript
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
```

**Status**: ✅ **CONFORME**
- Usa método **PATCH** conforme especificação
- Aceita `id` como parâmetro de rota
- Atualiza campo `read` para `true`
- Retorna 404 se notificação não existir
- **EXTRA**: Valida que usuário só pode marcar suas próprias notificações

**Exemplo de Uso**:
```bash
curl -X PATCH "http://localhost:5000/api/notifications/660f9511-f30c-52e5-b827-557766551111/read" \
  -H "Authorization: Bearer SEU_TOKEN_JWT"
```

**Resposta**:
```json
{
  "id": "660f9511-f30c-52e5-b827-557766551111",
  "title": "System Update",
  "message": "The system will be updated tonight",
  "user_id": "550e8400-e29b-41d4-a716-446655440000",
  "read": true,
  "created_at": "2026-03-10T20:00:00.000Z"
}
```

---

### 4. GET /api/notifications/:userId/unread-count

**Especificação**:
```
GET /notifications/:userId/unread-count
Returns number of unread notifications.
```

**Implementação** ([routes/notifications.js](c:\Users\Guilherme\Documents\SistemaDeNotificacao\backend\routes\notifications.js#L58-L67)):
```javascript
router.get('/:userId/unread-count', authMiddleware, async (req, res) => {
  try {
    const count = await Notification.getUnreadCount(req.params.userId);
    res.json({ count });
  } catch (error) {
    console.error('Erro ao contar notificações:', error);
    res.status(500).json({ error: 'Erro ao contar notificações' });
  }
});
```

**Status**: ✅ **CONFORME**
- Aceita `userId` como parâmetro de rota
- Retorna objeto com propriedade `count`
- Conta apenas notificações com `read = false`

**Exemplo de Uso**:
```bash
curl -X GET "http://localhost:5000/api/notifications/550e8400-e29b-41d4-a716-446655440000/unread-count" \
  -H "Authorization: Bearer SEU_TOKEN_JWT"
```

**Resposta**:
```json
{
  "count": 3
}
```

---

## 🚀 Recursos Extras Implementados

Além dos endpoints especificados, foram implementados endpoints extras para melhorar a funcionalidade:

### 5. POST /api/notifications/send (Admin)
Permite envio em broadcast ou para usuário específico.

### 6. GET /api/notifications (JWT)
Obtém notificações do usuário autenticado sem precisar passar userId na URL.

### 7. GET /api/notifications/unread-count (JWT)
Contador usando token JWT ao invés de userId na URL.

### 8. PUT /api/notifications/:id/read
Alternativa usando método PUT (além do PATCH).

### 9. PUT /api/notifications/read-all
Marca todas as notificações do usuário como lidas.

### 10. DELETE /api/notifications/:id
Remove uma notificação.

### 11. GET /api/notifications/admin/all (Admin)
Lista todas as notificações do sistema.

### 12. GET /api/notifications/admin/users (Admin)
Lista todos os usuários cadastrados.

---

## 🔒 Autenticação e Segurança

Todos os endpoints requerem autenticação via JWT:

```javascript
router.use(authMiddleware)  // Valida JWT em todas as rotas
```

**Header obrigatório**:
```
Authorization: Bearer <token-jwt>
```

**Endpoints restritos a Admin**:
- POST /api/notifications/send
- GET /api/notifications/admin/all
- GET /api/notifications/admin/users

---

## 📊 Ordem das Rotas (Importante)

A ordem das rotas no Express é crucial para evitar conflitos:

```javascript
// 1. POST/PATCH/PUT/DELETE (métodos específicos)
router.post('/', ...)
router.patch('/:id/read', ...)
router.post('/send', ...)
router.put('/read-all', ...)
router.put('/:id/read', ...)
router.delete('/:id', ...)

// 2. GET com paths específicos
router.get('/admin/all', ...)
router.get('/admin/users', ...)
router.get('/unread-count', ...)
router.get('/', ...)

// 3. GET com parâmetro + path
router.get('/:userId/unread-count', ...)

// 4. GET com parâmetro genérico (último!)
router.get('/:userId', ...)
```

---

## ✅ Checklist de Conformidade

### Especificação 05-api.md
- [x] Base URL `/api` configurada
- [x] POST /notifications implementado
- [x] GET /notifications/:userId implementado
- [x] PATCH /notifications/:id/read implementado (método PATCH correto)
- [x] GET /notifications/:userId/unread-count implementado

### Extras Implementados
- [x] Autenticação JWT em todas as rotas
- [x] Validação de parâmetros obrigatórios
- [x] Tratamento de erros com status codes apropriados
- [x] WebSocket para atualizações em tempo real
- [x] Endpoints admin para gestão
- [x] Rotas alternativas usando JWT (mais seguras)

---

## 🎯 Resultado Final

**Status Geral**: ✅ **100% CONFORME**

Todos os 4 endpoints especificados no documento `05-api.md` foram implementados exatamente conforme a especificação:

| Endpoint | Método | Path | Status |
|----------|--------|------|--------|
| Criar Notificação | POST | /api/notifications | ✅ |
| Obter Notificações | GET | /api/notifications/:userId | ✅ |
| Marcar como Lida | PATCH | /api/notifications/:id/read | ✅ |
| Contador Não Lidas | GET | /api/notifications/:userId/unread-count | ✅ |

### Arquivos Relacionados
- **Routes**: `backend/routes/notifications.js`
- **Server**: `backend/server.js` (configuração base URL)
- **Models**: `backend/models/Notification.js`
- **Middleware**: `backend/middleware/auth.js`

### Como Testar
```bash
# 1. Iniciar o servidor
cd backend
npm start

# 2. Fazer login para obter token
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}'

# 3. Usar o token nas requisições
# (Copiar o token da resposta e usar em Authorization: Bearer TOKEN)
```

---

**Documento gerado em**: 10 de março de 2026  
**Última validação**: API 100% conforme especificações do 05-api.md
