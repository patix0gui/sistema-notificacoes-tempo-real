# 🏗️ Arquitetura do Sistema

## 📊 Diagrama de Componentes

```
┌─────────────────────────────────────────────────────────────────┐
│                         FRONTEND (React)                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Login/     │  │  Dashboard   │  │    Admin     │          │
│  │   Register   │  │   (User)    │  │    Panel     │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
│  ┌──────────────────────────────────────────────────┐           │
│  │          React Context (State Management)         │           │
│  │  • AuthContext      • NotificationContext        │           │
│  └──────────────────────────────────────────────────┘           │
│                                                                   │
│  ┌──────────────────────────────────────────────────┐           │
│  │              Services & Connections               │           │
│  │  • API Service (Axios)   • Socket Service        │           │
│  └──────────────────────────────────────────────────┘           │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              ▼ ▲
                    HTTP REST API & WebSocket
                              ▼ ▲
┌─────────────────────────────────────────────────────────────────┐
│                   BACKEND (Node.js + Express)                    │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────┐              ┌──────────────┐                 │
│  │   Socket.IO  │◄────────────►│   Express     │                │
│  │  (WebSocket) │              │   (HTTP API)  │                │
│  └──────────────┘              └──────────────┘                 │
│         │                              │                         │
│         └──────────────┬───────────────┘                         │
│                        ▼                                         │
│  ┌─────────────────────────────────────────────┐                │
│  │              Middleware Layer                │                │
│  │  • Authentication   • Authorization          │                │
│  └─────────────────────────────────────────────┘                │
│                        ▼                                         │
│  ┌─────────────────────────────────────────────┐                │
│  │              Routes & Controllers            │                │
│  │  • /api/auth/*   • /api/notifications/*     │                │
│  └─────────────────────────────────────────────┘                │
│                        ▼                                         │
│  ┌─────────────────────────────────────────────┐                │
│  │                 Models Layer                 │                │
│  │  • User Model    • Notification Model       │                │
│  └─────────────────────────────────────────────┘                │
│                        ▼                                         │
└─────────────────────────────────────────────────────────────────┘
                        ▼
┌─────────────────────────────────────────────────────────────────┐
│                     DATABASE (PostgreSQL)                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────────┐         ┌──────────────────┐             │
│  │  users           │         │  notifications   │             │
│  ├──────────────────┤         ├──────────────────┤             │
│  │ • id (PK)        │         │ • id (PK)        │             │
│  │ • name           │◄────────│ • user_id (FK)   │             │
│  │ • email          │         │ • title          │             │
│  │ • password       │         │ • message        │             │
│  │ • role           │         │ • read           │             │
│  │ • created_at     │         │ • created_at     │             │
│  └──────────────────┘         └──────────────────┘             │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Fluxo de Dados

### 1. Autenticação
```
┌─────────┐     Login      ┌─────────┐     Verify     ┌──────────┐
│ User    │───Credentials──►│ Backend │───Password────►│ Database │
│ (React) │                 │ Express │                │ Postgres │
└─────────┘                 └─────────┘                └──────────┘
     ▲                            │
     │         JWT Token          │
     └────────────────────────────┘
```

### 2. Listar Notificações
```
┌─────────┐   GET /notifications   ┌─────────┐      Query      ┌──────────┐
│ User    │────JWT Token──────────►│ Backend │────────────────►│ Database │
│ (React) │                         │ Express │                 │ Postgres │
└─────────┘                         └─────────┘                 └──────────┘
     ▲                                   │
     │        JSON Array                 │
     └───────────────────────────────────┘
```

### 3. Notificação em Tempo Real
```
┌─────────┐ POST /send  ┌─────────┐   Insert   ┌──────────┐
│ Admin   │────────────►│ Backend │───────────►│ Database │
│ (React) │             │ Express │            │ Postgres │
└─────────┘             └─────────┘            └──────────┘
                              │
                              │ Broadcast via WebSocket
                              ▼
                    ┌───────────────────┐
                    │   Socket.IO       │
                    │   (Real-time)     │
                    └───────────────────┘
                              │
                ┌─────────────┴─────────────┐
                ▼                           ▼
         ┌──────────┐               ┌──────────┐
         │ User 1   │               │ User 2   │
         │ (React)  │               │ (React)  │
         └──────────┘               └──────────┘
      (Notification appears instantly)
```

---

## 🗂️ Estrutura de Diretórios

```
SistemaDeNotificacao/
│
├── 📁 backend/
│   ├── 📁 config/
│   │   └── database.js           # Conexão PostgreSQL
│   ├── 📁 database/
│   │   └── schema.sql             # Script de criação de tabelas
│   ├── 📁 middleware/
│   │   └── auth.js                # JWT validation & authorization
│   ├── 📁 models/
│   │   ├── User.js                # User data access
│   │   └── Notification.js        # Notification data access
│   ├── 📁 routes/
│   │   ├── auth.js                # Login/Register endpoints
│   │   └── notifications.js       # Notification CRUD endpoints
│   ├── server.js                  # Entry point + Socket.IO setup
│   ├── package.json               # Dependencies
│   ├── .env.example               # Environment template
│   └── .gitignore
│
├── 📁 frontend/
│   ├── 📁 public/
│   │   └── index.html             # HTML template
│   ├── 📁 src/
│   │   ├── 📁 components/
│   │   │   ├── NotificationItem.js    # Single notification card
│   │   │   └── NotificationList.js    # List container
│   │   ├── 📁 context/
│   │   │   ├── AuthContext.js         # Authentication state
│   │   │   └── NotificationContext.js # Notifications state
│   │   ├── 📁 pages/
│   │   │   ├── Login.js               # Login page
│   │   │   ├── Register.js            # Register page
│   │   │   ├── Dashboard.js           # User dashboard
│   │   │   └── AdminPanel.js          # Admin panel
│   │   ├── 📁 services/
│   │   │   ├── api.js                 # Axios HTTP client
│   │   │   └── socket.js              # Socket.IO client
│   │   ├── App.js                     # Main app + routing
│   │   ├── index.js                   # Entry point
│   │   └── *.css                      # Styles
│   ├── package.json
│   ├── .env
│   └── .gitignore
│
├── 📁 docs/                       # Documentation markdown files
│
├── 📄 README.md                   # Main documentation
├── 📄 QUICK_START.md              # Quick setup guide
├── 📄 INSTALLATION.md             # Detailed installation
├── 📄 USER_GUIDE.md               # Usage instructions
├── 📄 API_EXAMPLES.md             # API examples
├── 📄 CHECKLIST.md                # Verification checklist
└── 📄 ARCHITECTURE.md             # This file
```

---

## 🔐 Camadas de Segurança

```
┌──────────────────────────────────────────────┐
│         Security Layer Overview               │
├──────────────────────────────────────────────┤
│                                               │
│  1. Frontend                                  │
│     • Private Route Guards                    │
│     • Role-based UI rendering                 │
│     • Input validation                        │
│                                               │
│  2. HTTP/WebSocket                            │
│     • CORS configuration                      │
│     • JWT token in headers                    │
│     • Token in WebSocket auth                 │
│                                               │
│  3. Backend Middleware                        │
│     • JWT verification                        │
│     • Role authorization (admin check)        │
│     • Request validation                      │
│                                               │
│  4. Data Layer                                │
│     • Prepared statements (SQL injection)     │
│     • Password hashing (bcrypt)               │
│     • Input sanitization                      │
│                                               │
│  5. Database                                  │
│     • Foreign key constraints                 │
│     • User isolation (row-level)              │
│     • Authentication required                 │
│                                               │
└──────────────────────────────────────────────┘
```

---

## 📡 Comunicação API

### REST API Endpoints

```
Authentication:
├── POST   /api/auth/login       → Login & get JWT
└── POST   /api/auth/register    → Create account

User Notifications:
├── GET    /api/notifications              → List all (user's)
├── GET    /api/notifications/unread-count → Get count
├── PUT    /api/notifications/:id/read     → Mark one as read
├── PUT    /api/notifications/read-all     → Mark all as read
└── DELETE /api/notifications/:id          → Delete one

Admin Only:
├── POST   /api/notifications/send        → Send notification
├── GET    /api/notifications/admin/all   → All notifications
└── GET    /api/notifications/admin/users → List users
```

### WebSocket Events

```
Client → Server:
├── connection (with JWT token)
├── disconnect
└── notification-read (notificationId)

Server → Client:
└── new-notification (notification object)
```

---

## 🎨 Frontend Architecture

### React Component Tree

```
App (Router)
│
├── AuthProvider (Context)
│   └── NotificationProvider (Context)
│       │
│       ├── Login
│       │   └── Form
│       │
│       ├── Register
│       │   └── Form
│       │
│       ├── Dashboard
│       │   ├── Header
│       │   └── NotificationList
│       │       └── NotificationItem (multiple)
│       │
│       └── AdminPanel
│           ├── Header
│           └── Tabs
│               ├── SendNotification (Form)
│               ├── UsersList
│               └── NotificationHistory
```

### State Management

```
┌────────────────────────────────────┐
│         Global State               │
├────────────────────────────────────┤
│                                    │
│  AuthContext:                      │
│  • user (object)                   │
│  • loading (boolean)               │
│  • login(email, password)          │
│  • register(name, email, pass)     │
│  • logout()                        │
│  • isAuthenticated (computed)      │
│  • isAdmin() (computed)            │
│                                    │
│  NotificationContext:              │
│  • notifications (array)           │
│  • unreadCount (number)            │
│  • loading (boolean)               │
│  • fetchNotifications()            │
│  • markAsRead(id)                  │
│  • markAllAsRead()                 │
│  • deleteNotification(id)          │
│                                    │
└────────────────────────────────────┘
```

---

## 🔄 Real-Time Flow (WebSocket)

```
1. User logs in
   ↓
2. JWT token received
   ↓
3. Socket connects with token
   ↓
4. Socket joins user's room (userId)
   ↓
5. Admin sends notification
   ↓
6. Backend saves to database
   ↓
7. Backend emits to user's room
   ↓
8. Frontend receives via socket
   ↓
9. State updates (notifications array)
   ↓
10. UI re-renders with new notification
    ↓
11. Browser notification shows (if permitted)
```

---

## 💾 Database Schema

```sql
-- Users Table
users {
  id UUID PRIMARY KEY,
  name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  password VARCHAR(255),      -- Hashed with bcrypt
  role VARCHAR(50),           -- 'user' or 'admin'
  created_at TIMESTAMP
}

-- Notifications Table
notifications {
  id UUID PRIMARY KEY,
  title VARCHAR(255),
  message TEXT,
  user_id UUID FOREIGN KEY → users(id),
  read BOOLEAN DEFAULT false,
  created_at TIMESTAMP
}

-- Indexes for performance
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);
```

---

## 🚀 Deployment Considerations

### Production Architecture

```
┌─────────────┐
│   CDN       │ Static files (React build)
└─────────────┘
      ↓
┌─────────────┐
│   Nginx     │ Reverse proxy + SSL
└─────────────┘
      ↓
┌─────────────┐
│   Node.js   │ Backend + WebSocket
│   (PM2)     │
└─────────────┘
      ↓
┌─────────────┐
│  PostgreSQL │ Database
│  (AWS RDS)  │
└─────────────┘
```

### Scalability Options

1. **Horizontal Scaling:**
   - Multiple Node.js instances
   - Load balancer (Nginx/HAProxy)
   - Redis for Socket.IO adapter (sticky sessions)

2. **Vertical Scaling:**
   - Increase server resources
   - Optimize database queries
   - Add read replicas

3. **Caching:**
   - Redis for frequent queries
   - CDN for static assets
   - Browser caching headers

---

## 📈 Performance Optimizations

### Frontend
- Code splitting (React.lazy)
- Memoization (React.memo, useMemo)
- Virtual scrolling for large lists
- Image optimization
- Bundle size optimization

### Backend
- Connection pooling (PostgreSQL)
- Query optimization (indexes)
- Compression (gzip)
- Rate limiting
- Caching layer

### Database
- Proper indexing
- Query optimization
- Connection pooling
- Regular VACUUM
- Partitioning (if needed)

---

## 🎯 Design Patterns Used

- **MVC Pattern**: Separation of concerns (Models, Routes, Controllers)
- **Repository Pattern**: Data access abstraction (Models)
- **Middleware Pattern**: Request processing pipeline
- **Observer Pattern**: WebSocket event system
- **Context Pattern**: React state management
- **Singleton Pattern**: Database connection, Socket service

---

## 📚 Technology Stack Summary

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Frontend** | React 18 | UI Framework |
| | React Router | Client-side routing |
| | React Context | State management |
| | Axios | HTTP client |
| | Socket.IO Client | WebSocket client |
| | React Icons | Icon library |
| **Backend** | Node.js | Runtime |
| | Express.js | Web framework |
| | Socket.IO | WebSocket server |
| | JWT | Authentication |
| | bcryptjs | Password hashing |
| **Database** | PostgreSQL | Relational database |
| **DevOps** | npm | Package management |
| | Git | Version control |
| | dotenv | Environment config |

---

**Última atualização:** 10/03/2026
**Versão do Sistema:** 1.0.0
