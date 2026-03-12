# Notification Flow

## 📋 Visão Geral

Este documento descreve o fluxo completo de notificações em tempo real, desde a criação até a visualização pelo usuário.

## 🔄 Fluxo de Autenticação e Conexão

### 1. Login do Usuário

```
Usuário acessa /login
  ↓
Insere credenciais (email, password)
  ↓
Frontend: POST /api/auth/login
  ↓
Backend: Valida credenciais + Gera JWT token
  ↓
Frontend: Armazena token + user em localStorage
  ↓
AuthContext: Atualiza estado e conecta WebSocket
  ↓
socketService.connect(token)
  ↓
WebSocket: Autenticação via JWT (socket.handshake.auth.token)
  ↓
Backend: Valida token e extrai userId
  ↓
Socket entra na sala do próprio userId: socket.join(userId)
  ↓
✅ Conexão estabelecida e usuário registrado
```

### 2. Carregamento Inicial de Notificações

```
NotificationContext montado (useEffect)
  ↓
isAuthenticated === true
  ↓
fetchNotifications() executada automaticamente
  ↓
GET /api/notifications/me (busca notificações do usuário)
GET /api/notifications/me/unread-count (busca contador)
  ↓
Estado atualizado: notifications e unreadCount
  ↓
UI renderiza NotificationBell com badge
```

## 📨 Fluxo de Criação e Envio de Notificação

### Via Painel Administrativo

```
Admin acessa /admin
  ↓
Preenche formulário:
  - Título
  - Mensagem
  - Usuário específico OU Broadcast para todos
  ↓
Frontend: POST /api/notifications/send
  Headers: { Authorization: Bearer <token> }
  Body: { title, message, userId?, broadcast? }
  ↓
Backend: authMiddleware + adminMiddleware
  ↓
Cria notificação(ões) no banco de dados
  ↓
Para cada usuário destinatário:
  - Notification.create(title, message, userId)
  - Database: INSERT INTO notifications
  - io.to(userId).emit('new_notification', notification)
  ↓
Socket.IO envia evento para sala(s) específica(s)
  ↓
✅ Resposta 201: Notificação(ões) criada(s)
```

### Via API Direta

```
Sistema/Serviço externo chama API
  ↓
POST /api/notifications
  Headers: { Authorization: Bearer <token> }
  Body: { title, message, userId }
  ↓
Backend: authMiddleware valida token
  ↓
Notification.create() → INSERT no banco
  ↓
io.to(userId).emit('new_notification', notification)
  ↓
✅ Resposta 201 com dados da notificação
```

## 📱 Fluxo de Recebimento em Tempo Real

### No Frontend (Cliente conectado)

```
socketService escutando evento 'new_notification'
  ↓
NotificationContext.useEffect registrou listener
  ↓
Evento recebido: { id, title, message, user_id, read, created_at }
  ↓
handleNewNotification(notification) executada
  ↓
Ações simultâneas:
  1. setNotifications([notification, ...prev])
     → Adiciona no topo da lista
  
  2. setUnreadCount(prev => prev + 1)
     → Incrementa contador
  
  3. if (Notification.permission === 'granted')
       → new Notification(title, { body: message })
     → Mostra notificação do navegador
  ↓
React re-renderiza componentes:
  - NotificationBell: Badge atualizado com novo count
  - NotificationDropdown: Nova notificação aparece no topo
  - Dashboard: Lista de notificações atualizada
  ↓
✅ Notificação visível instantaneamente
```

## 👤 Ações do Usuário

### 1. Marcar Notificação como Lida

```
Usuário clica na notificação ou no botão "✓"
  ↓
NotificationItem.handleMarkAsRead()
  ↓
Frontend: PATCH /api/notifications/:id/read
  ↓
Backend: Notification.markAsRead(id, userId)
  ↓
Database: UPDATE notifications SET read = true
           WHERE id = :id AND user_id = :userId
  ↓
Backend retorna notificação atualizada
  ↓
Frontend atualiza estado local:
  - setNotifications(n => n.id === id ? {...n, read: true} : n)
  - setUnreadCount(prev => Math.max(0, prev - 1))
  ↓
UI atualizada:
  - Item perde destaque visual (classe 'unread')
  - Badge do NotificationBell diminui
  ↓
✅ Notificação marcada como lida
```

### 2. Marcar Todas como Lidas

```
Usuário clica no botão "Marcar todas como lidas"
  ↓
NotificationDropdown.handleMarkAllAsRead()
  ↓
Frontend: PATCH /api/notifications/me/read-all
  ↓
Backend: Notification.markAllAsRead(userId)
  ↓
Database: UPDATE notifications SET read = true
           WHERE user_id = :userId AND read = false
  ↓
Frontend atualiza estado:
  - setNotifications(n => n.map(item => ({...item, read: true})))
  - setUnreadCount(0)
  ↓
UI: Todas notificações perdem destaque
      Badge desaparece (count = 0)
  ↓
✅ Todas notificações marcadas como lidas
```

### 3. Ver Histórico Completo

```
Usuário clica em "Ver todas"
  ↓
Navigate para /dashboard
  ↓
Dashboard.js renderiza NotificationList
  ↓
Mostra todas as notificações (não apenas as 5 recentes)
  ↓
Ordenadas por data (mais recentes primeiro)
  ↓
✅ Histórico completo visível
```

### 4. Deletar Notificação

```
Usuário clica no botão "🗑️" (trash)
  ↓
NotificationItem.handleDelete()
  ↓
Frontend: DELETE /api/notifications/:id
  ↓
Backend: Notification.delete(id, userId)
  ↓
Database: DELETE FROM notifications
           WHERE id = :id AND user_id = :userId
  ↓
Frontend atualiza estado:
  - Remove da lista: setNotifications(prev.filter(n => n.id !== id))
  - if (!notification.read) setUnreadCount(prev - 1)
  ↓
UI: Notificação removida com animação
  ↓
✅ Notificação deletada
```

## 🔌 Desconexão e Reconexão

### Desconexão

```
Usuário faz logout OU fecha navegador/aba
  ↓
AuthContext.logout() chamado
  ↓
socketService.disconnect()
  ↓
socket.disconnect() no cliente
  ↓
Backend: evento 'disconnect' no servidor
  ↓
Socket sai automaticamente da sala userId
  ↓
✅ Conexão encerrada graciosamente
```

### Reconexão Automática

```
Perda de conexão (internet instável)
  ↓
Socket.IO detecta desconexão
  ↓
Cliente tenta reconectar automaticamente:
  - reconnectionDelay: 1000ms
  - reconnectionAttempts: 5
  ↓
Quando conexão restaurada:
  - socket.on('connect') disparado
  - Backend re-autentica via token
  - Usuário re-entra na sala userId
  ↓
Frontend: fetchNotifications() para sincronizar
  ↓
✅ Estado sincronizado
```

## 🎯 Endpoints Utilizados

### Autenticação
- `POST /api/auth/login` - Login e obtenção de token
- `POST /api/auth/register` - Registro de novo usuário

### Notificações (Usuário)
- `GET /api/notifications/me` - Buscar notificações do usuário logado
- `GET /api/notifications/me/unread-count` - Contador de não lidas
- `PATCH /api/notifications/:id/read` - Marcar uma como lida
- `PATCH /api/notifications/me/read-all` - Marcar todas como lidas
- `DELETE /api/notifications/:id` - Deletar notificação

### Notificações (Admin)
- `POST /api/notifications/send` - Enviar notificação (individual ou broadcast)
- `GET /api/notifications/admin/all` - Todas as notificações (histórico completo)
- `GET /api/notifications/admin/users` - Lista de todos os usuários

### Notificações (Legacy/Compatibilidade)
- `GET /api/notifications/:userId` - Buscar por userId específico
- `GET /api/notifications/:userId/unread-count` - Contador por userId
- `POST /api/notifications` - Criar notificação diretamente

## 🔐 Segurança

### WebSocket
- Autenticação obrigatória via JWT no handshake
- Usuários só recebem notificações da própria sala (userId)
- Token validado antes de aceitar conexão

### REST API
- Todas as rotas protegidas com authMiddleware
- Rotas admin com adminMiddleware adicional
- Validação de propriedade (userId) antes de modificar dados

## 📊 Diagrama de Sequência Completo

```
Usuário          Frontend         Backend         Database        Socket.IO
  |                 |                |                |                |
  |-- Login ------->|                |                |                |
  |                 |-- POST /login->|                |                |
  |                 |                |-- Query ------>|                |
  |                 |                |<-- User -------|                |
  |                 |<-- Token ------|                |                |
  |<-- Success -----|                |                |                |
  |                 |                |                |                |
  |                 |-- connect(token) ------------->|                |
  |                 |                |<-- auth -------|                |
  |                 |                |<- join(userId)-|                |
  |<- Connected ----|                |                |                |
  |                 |                |                |                |
  |                 |-- GET /me ---->|                |                |
  |                 |                |-- Query ------>|                |
  |                 |<- Notifications|<-- Results ----|                |
  |                 |                |                |                |
[Admin envia]       |                |                |                |
  |                 |                |                |                |
  Admin            |-- POST /send ->|                |                |
  |                 |                |-- INSERT ----->|                |
  |                 |                |<-- Created ----|                |
  |                 |                |--- emit ------>|                |
  |                 |<---------------|<- new_notification -------------|
  |<- Nova notif ---|                |                |                |
  |                 |                |                |                |
  |-- Clica ------->|                |                |                |
  |                 |-- PATCH /read->|                |                |
  |                 |                |-- UPDATE ----->|                |
  |                 |<-- Updated ----|<-- OK ---------|                |
  |<-- Marcada -----|                |                |                |
```

## ✅ Indicadores de Sucesso

1. **Conexão estabelecida**: Console mostra "✓ Conectado ao WebSocket"
2. **Notificação enviada**: Admin vê mensagem de sucesso
3. **Recebimento**: Badge incrementa instantaneamente
4. **Leitura**: Badge decrementa e item muda visualmente
5. **Sincronização**: Mesmo estado em múltiplas abas/dispositivos

## 🚀 Melhorias Futuras

- [ ] Notificações push (PWA)
- [ ] Categorias de notificações
- [ ] Filtros e busca no histórico
- [ ] Agendamento de notificações
- [ ] Templates de notificações
- [ ] Analytics de engajamento
- [ ] Notificações por email (fallback)
- [ ] Preferências do usuário (quais notificações receber)