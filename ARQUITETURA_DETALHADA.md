# 🏗️ Arquitetura Detalhada do Sistema

## 📋 Índice

1. [Visão Geral](#visao-geral)
2. [Arquitetura em Camadas](#arquitetura-em-camadas)
3. [Diagrama de Componentes](#diagrama-de-componentes)
4. [Fluxo de Dados](#fluxo-de-dados)
5. [Comunicação Backend-Frontend](#comunicacao-backend-frontend)
6. [Segurança](#seguranca)
7. [Escalabilidade](#escalabilidade)

---

## 🎯 Visão Geral

O sistema utiliza uma **arquitetura cliente-servidor** com comunicação **HTTP REST** e **WebSocket**, seguindo o padrão **MVC (Model-View-Controller)** no backend e **Component-Based Architecture** no frontend.

### Princípios Arquiteturais

- **Separação de Responsabilidades**: Backend e Frontend independentes
- **Comunicação Assíncrona**: WebSocket para tempo real, HTTP REST para operações CRUD
- **Stateless Authentication**: JWT sem sessões no servidor
- **Single Page Application (SPA)**: React com navegação client-side
- **RESTful API**: Endpoints seguindo convenções REST

---

## 🏛️ Arquitetura em Camadas

### Backend (3 Camadas)

```
┌─────────────────────────────────────────────────────────┐
│           CAMADA DE APRESENTAÇÃO (Routes)               │
│  • Recebe requisições HTTP/WebSocket                    │
│  • Valida inputs                                        │
│  • Retorna respostas padronizadas                       │
└─────────────────────────────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│        CAMADA DE LÓGICA DE NEGÓCIO (Models)            │
│  • Regras de negócio                                    │
│  • Validações complexas                                 │
│  • Operações de dados                                   │
└─────────────────────────────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│          CAMADA DE DADOS (PostgreSQL)                   │
│  • Persistência                                         │
│  • Integridade referencial                              │
│  • Transações ACID                                      │
└─────────────────────────────────────────────────────────┘
```

### Frontend (4 Camadas)

```
┌─────────────────────────────────────────────────────────┐
│              CAMADA DE APRESENTAÇÃO (Pages)             │
│  • Login, Dashboard, AdminPanel                         │
│  • Layouts e composição de componentes                  │
└─────────────────────────────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│           CAMADA DE COMPONENTES (Components)            │
│  • NotificationBell, NotificationDropdown               │
│  • Componentes reutilizáveis e isolados                │
└─────────────────────────────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│          CAMADA DE ESTADO (Context API)                 │
│  • AuthContext, NotificationContext                     │
│  • Gerenciamento de estado global                       │
└─────────────────────────────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│            CAMADA DE SERVIÇOS (Services)                │
│  • API Service (Axios)                                  │
│  • Socket Service (Socket.IO Client)                    │
└─────────────────────────────────────────────────────────┘
```

---

## 📐 Diagrama de Componentes

### Visão Completa do Sistema

```
┌───────────────────────────────────────────────────────────────────────┐
│                        NAVEGADOR (Browser)                             │
│  ┌─────────────────────────────────────────────────────────────────┐  │
│  │                    FRONTEND (React SPA)                          │  │
│  │                                                                   │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │  │
│  │  │   Login     │  │  Dashboard  │  │    Admin    │            │  │
│  │  │   Page      │  │    Page     │  │    Panel    │            │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘            │  │
│  │         │                 │                │                     │  │
│  │         └─────────────────┴────────────────┘                     │  │
│  │                           ▼                                      │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │            CONTEXT API (Estado Global)                    │   │  │
│  │  │  ┌──────────────────┐  ┌──────────────────┐             │   │  │
│  │  │  │  AuthContext     │  │NotificationContext│             │   │  │
│  │  │  │  • user          │  │ • notifications   │             │   │  │
│  │  │  │  • token         │  │ • unreadCount     │             │   │  │
│  │  │  │  • login()       │  │ • markAsRead()    │             │   │  │
│  │  │  │  • logout()      │  │ • deleteNotif()   │             │   │  │
│  │  │  └──────────────────┘  └──────────────────┘             │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  │                           ▼                                      │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │                   SERVICES LAYER                          │   │  │
│  │  │  ┌──────────────────┐  ┌──────────────────┐             │   │  │
│  │  │  │  API Service     │  │  Socket Service  │             │   │  │
│  │  │  │  (Axios)         │  │  (Socket.IO)     │             │   │  │
│  │  │  │  • HTTP REST     │  │  • WebSocket     │             │   │  │
│  │  │  │  • JWT Header    │  │  • Auth Token    │             │   │  │
│  │  │  └──────────────────┘  └──────────────────┘             │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  └─────────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────────┘
                           │                     │
                    HTTP REST API         WebSocket (Socket.IO)
                           │                     │
                           ▼                     ▼
┌───────────────────────────────────────────────────────────────────────┐
│                   SERVIDOR NODE.JS (Backend)                           │
│  ┌─────────────────────────────────────────────────────────────────┐  │
│  │                       EXPRESS + SOCKET.IO                        │  │
│  │  ┌──────────────────┐              ┌──────────────────┐         │  │
│  │  │  Express Router  │              │   Socket.IO      │         │  │
│  │  │  (HTTP REST)     │              │   (WebSocket)    │         │  │
│  │  └──────────────────┘              └──────────────────┘         │  │
│  │         │                                    │                   │  │
│  │         └────────────────┬───────────────────┘                   │  │
│  │                          ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │              MIDDLEWARE LAYER                             │   │  │
│  │  │  • authMiddleware: Valida JWT                            │   │  │
│  │  │  • adminMiddleware: Valida role admin                    │   │  │
│  │  │  • socketAuthMiddleware: JWT no WebSocket                │   │  │
│  │  │  • errorHandler: Tratamento de erros                     │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  │                          ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │                 ROUTES LAYER                              │   │  │
│  │  │  ┌──────────────────┐  ┌──────────────────┐             │   │  │
│  │  │  │  /api/auth/*     │  │ /api/notifica-   │             │   │  │
│  │  │  │  • /register     │  │  tions/*         │             │   │  │
│  │  │  │  • /login        │  │  • /me           │             │   │  │
│  │  │  │  • /users        │  │  • /:id/read     │             │   │  │
│  │  │  └──────────────────┘  │  • /send         │             │   │  │
│  │  │                        └──────────────────┘             │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  │                          ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │                  MODELS LAYER                             │   │  │
│  │  │  ┌──────────────────┐  ┌──────────────────┐             │   │  │
│  │  │  │    User Model    │  │ Notification     │             │   │  │
│  │  │  │  • create()      │  │    Model         │             │   │  │
│  │  │  │  • findByEmail() │  │  • create()      │             │   │  │
│  │  │  │  • findById()    │  │  • findByUserId()│             │   │  │
│  │  │  │  • findAll()     │  │  • markAsRead()  │             │   │  │
│  │  │  │                  │  │  • delete()      │             │   │  │
│  │  │  └──────────────────┘  └──────────────────┘             │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  │                          ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────┐   │  │
│  │  │              DATABASE CONFIG                              │   │  │
│  │  │  • Pool de conexões PostgreSQL                           │   │  │
│  │  │  • Query helpers                                          │   │  │
│  │  └──────────────────────────────────────────────────────────┘   │  │
│  └─────────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────────┘
                                  ▼
┌───────────────────────────────────────────────────────────────────────┐
│                   POSTGRESQL DATABASE                                  │
│  ┌──────────────────────┐         ┌──────────────────────┐           │
│  │   users              │         │   notifications      │           │
│  ├──────────────────────┤         ├──────────────────────┤           │
│  │ • id (PK)            │         │ • id (PK)            │           │
│  │ • name               │◄────────│ • user_id (FK)       │           │
│  │ • email (UNIQUE)     │         │ • title              │           │
│  │ • password_hash      │         │ • message            │           │
│  │ • role               │         │ • read (BOOLEAN)     │           │
│  │ • created_at         │         │ • created_at         │           │
│  └──────────────────────┘         └──────────────────────┘           │
│                                                                        │
│  Índices:                                                             │
│  • idx_users_email (email)                                            │
│  • idx_notifications_user_id (user_id)                                │
│  • idx_notifications_read (read)                                      │
└───────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Fluxo de Dados

### 1. Autenticação (Login)

```
┌─────────┐                          ┌─────────┐                    ┌──────────┐
│ User    │                          │ Backend │                    │ Database │
│ (React) │                          │ Express │                    │ Postgres │
└─────────┘                          └─────────┘                    └──────────┘
     │                                    │                              │
     │  1. POST /api/auth/login          │                              │
     │    { email, password }             │                              │
     ├───────────────────────────────────►│                              │
     │                                    │                              │
     │                                    │  2. SELECT * FROM users      │
     │                                    │     WHERE email = ?          │
     │                                    ├─────────────────────────────►│
     │                                    │                              │
     │                                    │  3. Retorna user data        │
     │                                    │◄─────────────────────────────┤
     │                                    │                              │
     │                                    │  4. bcrypt.compare()         │
     │                                    │     (valida senha)           │
     │                                    │                              │
     │                                    │  5. jwt.sign()               │
     │                                    │     (gera token)             │
     │                                    │                              │
     │  6. { token, user: {...} }        │                              │
     │◄───────────────────────────────────┤                              │
     │                                    │                              │
     │  7. localStorage.setItem('token')  │                              │
     │     + estado AuthContext           │                              │
     │                                    │                              │
     │  8. socket.connect({ auth: token })│                              │
     ├───────────────────────────────────►│                              │
     │                                    │                              │
     │                                    │  9. Registra em sala userId  │
     │                                    │     socket.join(`user_${id}`)│
     │                                    │                              │
     │  10. Conectado!                    │                              │
     │◄───────────────────────────────────┤                              │
     │                                    │                              │
```

### 2. Envio de Notificação em Tempo Real

```
┌─────────┐                          ┌─────────┐                    ┌──────────┐
│ Admin   │                          │ Backend │                    │ Database │
│ (React) │                          │ Express │                    │ Postgres │
└─────────┘                          └─────────┘                    └──────────┘
     │                                    │                              │
     │  1. POST /api/notifications/send  │                              │
     │    { userId, title, message }     │                              │
     │    Header: Authorization: Bearer  │                              │
     ├───────────────────────────────────►│                              │
     │                                    │                              │
     │                                    │  2. authMiddleware           │
     │                                    │     validaJWT()              │
     │                                    │                              │
     │                                    │  3. adminMiddleware          │
     │                                    │     check role=admin         │
     │                                    │                              │
     │                                    │  4. INSERT INTO notifications│
     │                                    ├─────────────────────────────►│
     │                                    │                              │
     │                                    │  5. Retorna notification     │
     │                                    │◄─────────────────────────────┤
     │                                    │                              │
     │                                    │  6. io.to(`user_${userId}`)  │
     │                                    │       .emit('new_notification')│
     │                                    │                              │
     │  7. { success: true }              │                              │
     │◄───────────────────────────────────┤                              │
     │                                    │                              │
                                          │         WebSocket            │
                                          │                              │
                                          ▼                              │
                                    ┌─────────┐                          │
                                    │ User    │                          │
                                    │ (React) │                          │
                                    └─────────┘                          │
                                          │                              │
                                          │  8. Event: 'new_notification'│
                                          │     { id, title, message }   │
                                          │◄─────────────────────────────┘
                                          │                              
                                          │  9. setNotifications()       
                                          │     setUnreadCount()         
                                          │                              
                                          │  10. UI atualiza             
                                          │      • Badge contador        
                                          │      • Lista de notificações 
                                          │      • Browser notification  
                                          │                              
```

### 3. Marcar Notificação como Lida

```
┌─────────┐                          ┌─────────┐                    ┌──────────┐
│ User    │                          │ Backend │                    │ Database │
│ (React) │                          │ Express │                    │ Postgres │
└─────────┘                          └─────────┘                    └──────────┘
     │                                    │                              │
     │  1. Click em notificação           │                              │
     │                                    │                              │
     │  2. PATCH /api/notifications/:id/read                            │
     │    Header: Authorization: Bearer   │                              │
     ├───────────────────────────────────►│                              │
     │                                    │                              │
     │                                    │  3. authMiddleware           │
     │                                    │     validaJWT() → userId     │
     │                                    │                              │
     │                                    │  4. UPDATE notifications     │
     │                                    │     SET read = true          │
     │                                    │     WHERE id = ? AND         │
     │                                    │     user_id = ?              │
     │                                    ├─────────────────────────────►│
     │                                    │                              │
     │                                    │  5. Retorna sucesso          │
     │                                    │◄─────────────────────────────┤
     │                                    │                              │
     │  6. { notification: {...} }        │                              │
     │◄───────────────────────────────────┤                              │
     │                                    │                              │
     │  7. Atualiza estado local:         │                              │
     │     • notification.read = true     │                              │
     │     • unreadCount -= 1             │                              │
     │                                    │                              │
     │  8. UI reflete mudança visualmente │                              │
     │     (opacidade, cor, etc)          │                              │
     │                                    │                              │
```

### 4. Listagem de Notificações

```
┌─────────┐                          ┌─────────┐                    ┌──────────┐
│ User    │                          │ Backend │                    │ Database │
│ (React) │                          │ Express │                    │ Postgres │
└─────────┘                          └─────────┘                    └──────────┘
     │                                    │                              │
     │  1. GET /api/notifications/me      │                              │
     │    Header: Authorization: Bearer   │                              │
     ├───────────────────────────────────►│                              │
     │                                    │                              │
     │                                    │  2. authMiddleware           │
     │                                    │     jwt.verify() → userId    │
     │                                    │                              │
     │                                    │  3. SELECT * FROM            │
     │                                    │     notifications            │
     │                                    │     WHERE user_id = ?        │
     │                                    │     ORDER BY created_at DESC │
     │                                    ├─────────────────────────────►│
     │                                    │                              │
     │                                    │  4. Retorna array            │
     │                                    │◄─────────────────────────────┤
     │                                    │                              │
     │  5. { notifications: [...] }       │                              │
     │◄───────────────────────────────────┤                              │
     │                                    │                              │
     │  6. setNotifications(data)         │                              │
     │                                    │                              │
     │  7. GET /api/notifications/        │                              │
     │     me/unread-count                │                              │
     ├───────────────────────────────────►│                              │
     │                                    │                              │
     │                                    │  8. SELECT COUNT(*)          │
     │                                    │     WHERE user_id = ? AND    │
     │                                    │     read = false             │
     │                                    ├─────────────────────────────►│
     │                                    │                              │
     │                                    │  9. Retorna count            │
     │                                    │◄─────────────────────────────┤
     │                                    │                              │
     │  10. { count: 5 }                  │                              │
     │◄───────────────────────────────────┤                              │
     │                                    │                              │
     │  11. setUnreadCount(count)         │                              │
     │                                    │                              │
```

---

## 🔐 Segurança

### Autenticação JWT

```javascript
// Estrutura do Token JWT
{
  header: {
    alg: "HS256",
    typ: "JWT"
  },
  payload: {
    userId: 123,
    email: "user@example.com",
    role: "user",
    iat: 1234567890,  // Issued at
    exp: 1234654290   // Expires (24h depois)
  },
  signature: "..."
}
```

### Fluxo de Segurança

```
┌──────────────────────────────────────────────────────────┐
│                    CLIENT                                 │
│  1. Armazena token: localStorage.setItem('token', jwt)    │
│  2. Envia em todas as requisições:                       │
│     • HTTP: Header Authorization: Bearer <token>         │
│     • WebSocket: { auth: { token: <token> } }           │
└──────────────────────────────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────────┐
│                   MIDDLEWARE                              │
│  3. authMiddleware:                                       │
│     • Extrai token do header                             │
│     • jwt.verify(token, JWT_SECRET)                      │
│     • Se válido: req.user = decodedPayload               │
│     • Se inválido: return 401 Unauthorized               │
│                                                           │
│  4. adminMiddleware (opcional):                           │
│     • Verifica req.user.role === 'admin'                 │
│     • Se não admin: return 403 Forbidden                 │
└──────────────────────────────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────────┐
│                   ROUTE HANDLER                           │
│  5. Acessa req.user com segurança                        │
│  6. Valida propriedade:                                   │
│     if (notification.user_id !== req.user.userId)        │
│       return 403 Forbidden                                │
└──────────────────────────────────────────────────────────┘
```

### Criptografia de Senhas

```javascript
// Registro
const passwordHash = await bcrypt.hash(plainPassword, 10); // 10 rounds
// Armazenado no banco: $2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy

// Login
const isValid = await bcrypt.compare(plainPassword, passwordHash);
// true ou false
```

### Proteção de Rotas no Frontend

```javascript
// ProtectedRoute Component
const ProtectedRoute = ({ children, adminOnly }) => {
  const { user, isAuthenticated } = useAuth();
  
  if (!isAuthenticated) {
    return <Navigate to="/login" />;
  }
  
  if (adminOnly && user.role !== 'admin') {
    return <Navigate to="/dashboard" />;
  }
  
  return children;
};
```

---

## 📊 Escalabilidade

### Pontos de Escalabilidade Horizontal

1. **Backend Stateless**
   - Múltiplas instâncias Node.js atrás de load balancer
   - Socket.IO com Redis adapter para sincronização entre instâncias

2. **Database Connection Pool**
   ```javascript
   const pool = new Pool({
     max: 20,  // Máximo de conexões simultâneas
     idleTimeoutMillis: 30000,
     connectionTimeoutMillis: 2000,
   });
   ```

3. **Socket.IO Rooms**
   - Usuários em salas isoladas (1 sala = 1 usuário)
   - Emissão direcionada reduz overhead:
     ```javascript
     io.to(`user_${userId}`).emit('new_notification', data);
     ```

4. **Índices no Banco de Dados**
   ```sql
   CREATE INDEX idx_notifications_user_id ON notifications(user_id);
   CREATE INDEX idx_notifications_read ON notifications(read);
   CREATE INDEX idx_users_email ON users(email);
   ```

### Melhorias Futuras para Escala

- **Cache com Redis**: Armazenar contador de não lidas
- **Message Queue (RabbitMQ/Kafka)**: Fila de notificações assíncronas
- **CDN**: Servir assets estáticos do React
- **Database Read Replicas**: Separar leituras de escritas
- **Kubernetes**: Orquestração de containers
- **Monitoramento**: Prometheus + Grafana

---

## 🛠️ Tecnologias e Justificativas

| Tecnologia | Propósito | Justificativa |
|-----------|-----------|---------------|
| **React** | Frontend Framework | Component-based, virtual DOM, ecossistema maduro |
| **Node.js** | Backend Runtime | JavaScript full-stack, non-blocking I/O |
| **Express.js** | HTTP Framework | Minimalista, rápido, grande comunidade |
| **Socket.IO** | WebSocket | Fallback automático, rooms/namespaces, reconexão |
| **PostgreSQL** | Banco Relacional | ACID, integridade referencial, performance |
| **JWT** | Autenticação | Stateless, escalável, padrão da indústria |
| **bcryptjs** | Hash de Senhas | Algoritmo seguro, salt automático |
| **Axios** | HTTP Client | Interceptors, promises, browser + node |
| **React Router** | Navegação SPA | Roteamento declarativo, proteção de rotas |
| **Context API** | Estado Global | Built-in React, sem dependências extras |

---

## 📈 Diagramas de Sequência

### Broadcast de Notificação (Admin para Todos)

```
Admin Panel          Backend              Database          Usuário1 Socket        Usuário2 Socket
     │                  │                    │                    │                      │
     │ POST /send       │                    │                    │                      │
     │ {broadcast:true} │                    │                    │                      │
     ├─────────────────►│                    │                    │                      │
     │                  │                    │                    │                      │
     │                  │ SELECT all users   │                    │                      │
     │                  ├───────────────────►│                    │                      │
     │                  │                    │                    │                      │
     │                  │ [user1, user2, ...] │                    │                      │
     │                  │◄───────────────────┤                    │                      │
     │                  │                    │                    │                      │
     │                  │ INSERT notification │                    │                      │
     │                  │ para cada user     │                    │                      │
     │                  ├───────────────────►│                    │                      │
     │                  ├───────────────────►│                    │                      │
     │                  │                    │                    │                      │
     │                  │ emit 'new_notification'                 │                      │
     │                  ├────────────────────────────────────────►│                      │
     │                  ├────────────────────────────────────────────────────────────────►│
     │                  │                    │                    │                      │
     │◄─────────────────┤ 200 OK             │                    │                      │
     │                  │                    │                    │                      │
     │                  │                    │                    │ UI Atualiza          │
     │                  │                    │                    │                      │
     │                  │                    │                    │                      │ UI Atualiza
     │                  │                    │                    │                      │
```

---

## 🎨 Arquitetura de Componentes React

### Hierarquia de Componentes

```
App
├── BrowserRouter
│   ├── AuthProvider
│   │   └── NotificationProvider
│   │       ├── Route: /login
│   │       │   └── Login
│   │       │       └── AuthForm
│   │       │
│   │       ├── Route: /register
│   │       │   └── Register
│   │       │       └── AuthForm
│   │       │
│   │       ├── ProtectedRoute: /dashboard
│   │       │   ├── Header
│   │       │   │   ├── NotificationBell
│   │       │   │   │   └── NotificationDropdown
│   │       │   │   │       └── NotificationItem (x5)
│   │       │   │   └── Navigation Buttons
│   │       │   │
│   │       │   └── Dashboard
│   │       │       └── NotificationList
│   │       │           └── NotificationItem (xN)
│   │       │
│   │       └── ProtectedRoute: /admin (adminOnly)
│   │           ├── Header
│   │           └── AdminPanel
│   │               ├── NotificationForm
│   │               └── UserSelect
│   │
│   └── Navigate (redirects)
```

### Fluxo de Props e Contexto

```
┌─────────────────────────────────────────────┐
│          AuthContext (Provider)             │
│  { user, token, login, logout, ... }        │
└─────────────────────────────────────────────┘
                    │
                    ├──────► Login (consume)
                    ├──────► Header (consume)
                    ├──────► Dashboard (consume)
                    └──────► AdminPanel (consume)

┌─────────────────────────────────────────────┐
│       NotificationContext (Provider)        │
│  { notifications, unreadCount,              │
│    markAsRead, deleteNotification, ... }    │
└─────────────────────────────────────────────┘
                    │
                    ├──────► NotificationBell (consume)
                    ├──────► NotificationDropdown (consume)
                    ├──────► NotificationList (consume)
                    └──────► Dashboard (consume)
```

---

## 🔍 Padrões de Projeto Utilizados

1. **Singleton**: `SocketService` - única instância de conexão WebSocket
2. **Observer**: Socket.IO event listeners (`on`, `emit`)
3. **Factory**: Models criam instâncias de objetos de DB
4. **Middleware Chain**: Express middlewares (auth, admin, error)
5. **Provider Pattern**: React Context API
6. **Repository Pattern**: Models abstraem acesso ao banco
7. **DTO (Data Transfer Object)**: Objetos de resposta da API padronizados

---

## 📝 Convenções de Código

### Backend
- **Nomenclatura**: camelCase para variáveis/funções
- **Arquivos**: kebab-case (user-model.js)
- **Rotas**: RESTful (GET /api/resource, POST /api/resource)
- **Async/Await**: Padrão para operações assíncronas
- **Error Handling**: try/catch com mensagens descritivas

### Frontend
- **Componentes**: PascalCase (NotificationBell.js)
- **Hooks**: use prefixo (useAuth, useNotifications)
- **Estilos**: CSS Modules isolados por componente
- **Estado**: Context API para global, useState para local
- **Formatação**: Prettier + ESLint (recomendado)

---

## 🚦 Status e Monitoramento

### Health Check Endpoint
```javascript
// GET /api/health
{
  status: "healthy",
  uptime: 3600,
  database: "connected",
  socketConnections: 42
}
```

### Logs Estruturados
```javascript
// Formato de log
[2026-03-12 10:30:45] INFO: User 123 connected via WebSocket
[2026-03-12 10:30:46] INFO: Notification sent to user 123
[2026-03-12 10:30:50] ERROR: Database connection timeout
```

---

**Arquitetura desenvolvida por: Sistema de Notificações em Tempo Real**  
**Versão**: 1.0.0  
**Última atualização**: Março 2026
