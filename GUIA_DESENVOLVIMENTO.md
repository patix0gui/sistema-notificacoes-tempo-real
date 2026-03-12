# 📋 Guia de Desenvolvimento - Sistema de Notificações em Tempo Real

## 🎯 Visão Geral

Este documento apresenta um resumo completo dos passos seguidos para desenvolver um sistema de notificações em tempo real com React, Node.js, Express, Socket.IO e PostgreSQL.

---

## 🚀 Etapas de Desenvolvimento

### 1. Planejamento e Arquitetura (Fase Inicial)

#### 1.1 Definição de Requisitos
- ✅ Levantamento de requisitos funcionais:
  - Autenticação de usuários (login/registro)
  - Notificações em tempo real via WebSocket
  - Dashboard de usuário e painel administrativo
  - Marcação de lidas, exclusão e histórico

- ✅ Requisitos não-funcionais:
  - Performance: resposta < 200ms
  - Escalabilidade: suporte a múltiplos usuários simultâneos
  - Segurança: autenticação JWT, criptografia de senhas

#### 1.2 Definição da Stack Tecnológica
- **Backend**: Node.js + Express + Socket.IO
- **Frontend**: React 18 + React Router + Context API
- **Banco de Dados**: PostgreSQL
- **Autenticação**: JWT + bcryptjs
- **Comunicação Real-time**: WebSocket (Socket.IO)

#### 1.3 Modelagem do Banco de Dados
```sql
-- Tabelas principais:
users (id, name, email, password_hash, role, created_at)
notifications (id, user_id, title, message, read, created_at)
```

---

### 2. Configuração do Ambiente (Fase Inicial)

#### 2.1 Estrutura de Pastas
```
SistemaDeNotificacao/
├── backend/
│   ├── config/          # Configurações (database)
│   ├── database/        # Scripts SQL
│   ├── middleware/      # Auth middleware
│   ├── models/          # User, Notification
│   ├── routes/          # API routes
│   ├── .env             # Variáveis de ambiente
│   ├── package.json
│   └── server.js        # Entry point
├── frontend/
│   ├── src/
│   │   ├── components/  # Componentes reutilizáveis
│   │   ├── context/     # Context API
│   │   ├── pages/       # Páginas (Login, Dashboard, Admin)
│   │   ├── services/    # API, Socket
│   │   └── App.js
│   └── package.json
└── docs/                # Documentação completa
```

#### 2.2 Inicialização dos Projetos
```bash
# Backend
cd backend
npm init -y
npm install express socket.io pg dotenv cors bcryptjs jsonwebtoken uuid

# Frontend
npx create-react-app frontend
cd frontend
npm install react-router-dom axios socket.io-client react-icons
```

---

### 3. Desenvolvimento do Backend

#### 3.1 Configuração do Banco de Dados
**Arquivo**: `backend/config/database.js`
- Configuração do pool de conexões PostgreSQL
- Tratamento de erros de conexão
- Variáveis de ambiente para credenciais

**Arquivo**: `backend/database/schema.sql`
- Criação das tabelas `users` e `notifications`
- Constraints, índices e chaves estrangeiras
- Dados iniciais (usuários de teste)

#### 3.2 Models
**User Model** (`backend/models/User.js`):
- `create()`: Registrar novo usuário
- `findByEmail()`: Buscar por email
- `findById()`: Buscar por ID
- `findAll()`: Listar todos (admin)
- Hash de senhas com bcryptjs

**Notification Model** (`backend/models/Notification.js`):
- `create()`: Criar notificação
- `findByUserId()`: Listar por usuário
- `markAsRead()`: Marcar como lida
- `markAllAsRead()`: Marcar todas como lidas
- `delete()`: Deletar notificação
- `getUnreadCount()`: Contar não lidas

#### 3.3 Middleware de Autenticação
**Arquivo**: `backend/middleware/auth.js`
- `authMiddleware`: Valida token JWT em requisições HTTP
- `adminMiddleware`: Valida se usuário é admin
- `socketAuthMiddleware`: Valida token JWT no WebSocket

#### 3.4 Rotas da API

**Auth Routes** (`backend/routes/auth.js`):
```
POST /api/auth/register     # Registrar novo usuário
POST /api/auth/login        # Login (retorna JWT)
GET  /api/auth/users        # Listar usuários (admin)
```

**Notification Routes** (`backend/routes/notifications.js`):
```
GET    /api/notifications/me              # Minhas notificações
GET    /api/notifications/me/unread-count # Contador não lidas
PATCH  /api/notifications/:id/read        # Marcar como lida
PATCH  /api/notifications/me/read-all     # Marcar todas como lidas
DELETE /api/notifications/:id             # Deletar notificação
POST   /api/notifications/send            # Enviar notificação (admin)
```

#### 3.5 Configuração do Socket.IO
**Arquivo**: `backend/server.js`
- Configuração do servidor Express + Socket.IO
- Middleware JWT para WebSocket
- Gerenciamento de salas (rooms) por userId
- Eventos:
  - `connection`: Registra usuário na sala
  - `disconnect`: Remove da sala
  - `new_notification`: Emite notificação em tempo real

---

### 4. Desenvolvimento do Frontend

#### 4.1 Configuração de Rotas
**Arquivo**: `frontend/src/App.js`
- React Router DOM configurado
- Rotas protegidas com verificação de autenticação
- Redirecionamento automático

```
/login          # Página de login
/register       # Página de registro
/dashboard      # Dashboard do usuário
/admin          # Painel administrativo (apenas admin)
```

#### 4.2 Context API (Gerenciamento de Estado)

**AuthContext** (`frontend/src/context/AuthContext.js`):
- Estado global de autenticação
- `login()`: Autentica usuário, armazena token
- `logout()`: Remove token, desconecta socket
- `isAuthenticated`: Verifica se está logado

**NotificationContext** (`frontend/src/context/NotificationContext.js`):
- Estado global de notificações
- `fetchNotifications()`: Busca notificações da API
- `markAsRead()`: Marca como lida
- `markAllAsRead()`: Marca todas
- `deleteNotification()`: Remove notificação
- Listener de Socket.IO para notificações em tempo real

#### 4.3 Serviços

**API Service** (`frontend/src/services/api.js`):
- Axios configurado com baseURL
- Interceptor para adicionar token JWT automaticamente
- Funções para todas as requisições HTTP

**Socket Service** (`frontend/src/services/socket.js`):
- Singleton para gerenciar conexão WebSocket
- `connect()`: Conecta com autenticação JWT
- `disconnect()`: Desconecta
- `on()`: Registra listeners de eventos
- `isConnected()`: Verifica status

#### 4.4 Componentes

**Componentes de Notificação**:
- `NotificationBell`: Sino com badge de contador
- `NotificationDropdown`: Dropdown com últimas 5 notificações
- `NotificationItem`: Item individual com ações (ler/deletar)
- `NotificationList`: Lista completa no dashboard
- `Header`: Cabeçalho com sino e botões de navegação

**Páginas**:
- `Login`: Formulário de login
- `Register`: Formulário de registro
- `Dashboard`: Dashboard do usuário com histórico completo
- `AdminPanel`: Painel para enviar notificações

#### 4.5 Estilização
- CSS Modules para componentes isolados
- Design responsivo e moderno
- Animações suaves (transições CSS)
- Feedback visual para ações

---

### 5. Integração e Fluxo de Notificações

#### 5.1 Fluxo de Autenticação
```
1. Usuário faz login → Backend valida → Retorna JWT
2. Frontend armazena token no localStorage
3. Socket.IO conecta com token JWT
4. Backend registra usuário em sala específica (userId)
```

#### 5.2 Fluxo de Envio de Notificação
```
1. Admin cria notificação no painel
2. POST /api/notifications/send → Backend valida admin
3. Backend salva no PostgreSQL
4. Backend emite via Socket.IO: io.to(userId).emit('new_notification')
5. Frontend recebe evento → Atualiza estado → Mostra notificação
6. Notificação nativa do navegador (se permitido)
```

#### 5.3 Fluxo de Marcação Como Lida
```
1. Usuário clica em notificação
2. PATCH /api/notifications/:id/read
3. Backend atualiza no banco
4. Frontend atualiza estado local
5. UI reflete mudança instantaneamente
```

---

### 6. Testes e Validação

#### 6.1 Scripts de Teste
- `test-api.bat/sh`: Testa todos os endpoints da API
- `validate-*.bat`: Scripts de validação específicos:
  - validate-database.bat
  - validate-api.bat
  - validate-frontend.bat
  - validate-realtime.bat
  - validate-admin-panel.bat

#### 6.2 Validações Implementadas
- ✅ Autenticação JWT funcional
- ✅ Persistência no banco de dados
- ✅ Emissão WebSocket em tempo real
- ✅ UI responsiva e funcional
- ✅ Segurança: apenas dono pode modificar notificações
- ✅ Reconexão automática do Socket

---

### 7. Documentação

#### 7.1 Documentação Técnica Criada
```
docs/
├── 01-system-overview.md        # Visão geral do sistema
├── 02-requirements.md           # Requisitos detalhados
├── 03-architecture.md           # Arquitetura técnica
├── 04-database.md               # Esquema do banco
├── 05-api.md                    # Documentação da API
├── 06-realtime.md               # WebSocket e Socket.IO
├── 07-frontend.md               # Componentes React
├── 08-admin-panel.md            # Painel administrativo
├── 09-notification-flow.md      # Fluxo de notificações
└── 10-future-improvements.md    # Melhorias futuras
```

#### 7.2 Guias de Usuário
- `README.md`: Visão geral e instalação
- `QUICK_START.md`: Início rápido em 3 passos
- `INSTALLATION.md`: Guia detalhado de instalação
- `TESTING_GUIDE.md`: Guia de testes
- `USER_GUIDE.md`: Manual do usuário final

---

### 8. Deployment e Configuração

#### 8.1 Variáveis de Ambiente
**Backend** (`.env`):
```env
PORT=5000
DATABASE_URL=postgresql://user:pass@localhost:5432/notifications_db
JWT_SECRET=seu_secret_super_seguro
NODE_ENV=production
```

**Frontend** (`.env`):
```env
REACT_APP_API_URL=http://localhost:5000
```

#### 8.2 Scripts de Configuração
- `setup-database.bat`: Cria banco e tabelas
- `reset-users.js`: Reset de usuários de teste

---

## 📊 Stack Tecnológica Final

### Backend
| Tecnologia | Versão | Propósito |
|-----------|---------|-----------|
| Node.js | v14+ | Runtime JavaScript |
| Express.js | ^4.18.2 | Framework HTTP |
| Socket.IO | ^4.6.1 | WebSocket |
| PostgreSQL | v12+ | Banco de dados |
| JWT | ^9.0.0 | Autenticação |
| bcryptjs | ^2.4.3 | Hash de senhas |

### Frontend
| Tecnologia | Versão | Propósito |
|-----------|---------|-----------|
| React | ^18.2.0 | UI Framework |
| React Router | ^6.10.0 | Navegação |
| Axios | ^1.3.5 | HTTP Client |
| Socket.IO Client | ^4.6.1 | WebSocket |
| React Icons | ^4.8.0 | Ícones |

---

## ✅ Funcionalidades Entregues

1. ✅ Sistema completo de autenticação
2. ✅ Notificações em tempo real via WebSocket
3. ✅ Dashboard de usuário
4. ✅ Painel administrativo
5. ✅ Contador de não lidas
6. ✅ Marcar como lida (individual e todas)
7. ✅ Deletar notificações
8. ✅ Histórico completo
9. ✅ Notificações nativas do navegador
10. ✅ Interface responsiva
11. ✅ Documentação completa

---

## 🔧 Comandos Úteis

### Instalação
```bash
# Backend
cd backend
npm install
cp .env.example .env

# Frontend
cd frontend
npm install
```

### Execução
```bash
# Backend
cd backend
npm start        # Produção
npm run dev      # Desenvolvimento (nodemon)

# Frontend
cd frontend
npm start        # http://localhost:3000
```

### Testes
```bash
# Windows
test-api.bat
validate-architecture.bat

# Linux/Mac
./test-api.sh
```

---

## 📚 Próximos Passos (Melhorias Futuras)

- [ ] Notificações por email
- [ ] Filtros e busca de notificações
- [ ] Paginação infinita
- [ ] Upload de imagens em notificações
- [ ] Notificações agendadas
- [ ] Dashboard de estatísticas
- [ ] Testes automatizados (Jest, React Testing Library)
- [ ] Docker Compose para deploy
- [ ] CI/CD Pipeline

---

## 📞 Suporte

Para dúvidas ou problemas, consulte:
- [INSTALLATION.md](INSTALLATION.md) - Troubleshooting
- [TESTING_GUIDE.md](TESTING_GUIDE.md) - Como testar
- [USER_GUIDE.md](USER_GUIDE.md) - Manual do usuário

---

**Desenvolvido com ❤️ usando React + Node.js + Socket.IO + PostgreSQL**
