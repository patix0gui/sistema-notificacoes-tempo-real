# Sistema de Notificações em Tempo Real

Sistema completo de notificações em tempo real com React, Node.js, Express, Socket.IO e PostgreSQL.

## 📋 Funcionalidades

- ✅ Autenticação de usuários (Login/Registro)
- ✅ Notificações em tempo real via WebSocket
- ✅ Contador de notificações não lidas
- ✅ Marcar notificações como lidas
- ✅ Deletar notificações
- ✅ Histórico completo de notificações
- ✅ Painel administrativo
- ✅ Envio de notificações individuais ou broadcast
- ✅ Notificações do navegador (Web Notifications API)
- ✅ Interface responsiva e moderna

## 🛠️ Tecnologias

### Backend
- Node.js
- Express.js
- Socket.IO (WebSockets)
- PostgreSQL
- JWT (Autenticação)
- bcryptjs (Criptografia de senhas)

### Frontend
- React 18
- React Router DOM
- Socket.IO Client
- Axios
- React Icons

## 📁 Estrutura do Projeto

```
SistemaDeNotificacao/
├── backend/
│   ├── config/
│   │   └── database.js
│   ├── database/
│   │   └── schema.sql
│   ├── middleware/
│   │   └── auth.js
│   ├── models/
│   │   ├── User.js
│   │   └── Notification.js
│   ├── routes/
│   │   ├── auth.js
│   │   └── notifications.js
│   ├── .env.example
│   ├── package.json
│   └── server.js
├── frontend/
│   ├── public/
│   │   └── index.html
│   ├── src/
│   │   ├── components/
│   │   │   ├── NotificationItem.js
│   │   │   ├── NotificationItem.css
│   │   │   ├── NotificationList.js
│   │   │   └── NotificationList.css
│   │   ├── context/
│   │   │   ├── AuthContext.js
│   │   │   └── NotificationContext.js
│   │   ├── pages/
│   │   │   ├── AdminPanel.js
│   │   │   ├── AdminPanel.css
│   │   │   ├── Auth.css
│   │   │   ├── Dashboard.js
│   │   │   ├── Dashboard.css
│   │   │   ├── Login.js
│   │   │   └── Register.js
│   │   ├── services/
│   │   │   ├── api.js
│   │   │   └── socket.js
│   │   ├── App.css
│   │   ├── App.js
│   │   ├── index.css
│   │   └── index.js
│   ├── .env
│   └── package.json
└── docs/
    └── [documentação markdown]
```

## 🚀 Instalação e Configuração

### Pré-requisitos

- Node.js (v14 ou superior)
- PostgreSQL (v12 ou superior)
- npm ou yarn

### 1. Configurar o Banco de Dados

1. Instale o PostgreSQL se ainda não tiver
2. Crie o banco de dados:

```bash
psql -U postgres
CREATE DATABASE notifications_db;
\q
```

3. Execute o script SQL para criar as tabelas:

```bash
cd backend
psql -U postgres -d notifications_db -f database/schema.sql
```

### 2. Configurar o Backend

```bash
cd backend

# Instalar dependências
npm install

# Configurar variáveis de ambiente
cp .env.example .env

# Editar o arquivo .env com suas credenciais
# PORT=5000
# DATABASE_URL=postgresql://seu_usuario:sua_senha@localhost:5432/notifications_db
# JWT_SECRET=sua_chave_secreta_aqui
# NODE_ENV=development
```

### 3. Configurar o Frontend

```bash
cd frontend

# Instalar dependências
npm install

# O arquivo .env já está configurado para desenvolvimento
# REACT_APP_API_URL=http://localhost:5000/api
# REACT_APP_SOCKET_URL=http://localhost:5000
```

### 4. Executar o Sistema

**Terminal 1 - Backend:**
```bash
cd backend
npm run dev
# ou
npm start
```

**Terminal 2 - Frontend:**
```bash
cd frontend
npm start
```

O sistema estará disponível em:
- Frontend: http://localhost:3000
- Backend API: http://localhost:5000
- WebSocket: ws://localhost:5000

## 👤 Credenciais de Teste

### Usuário Admin
- Email: admin@example.com
- Senha: admin123

### Usuário Padrão
- Email: user@example.com
- Senha: user123

## 📡 API Endpoints

### Autenticação
- `POST /api/auth/login` - Login
- `POST /api/auth/register` - Registro

### Notificações (Requer autenticação)
- `GET /api/notifications` - Listar notificações do usuário
- `GET /api/notifications/unread-count` - Contador de não lidas
- `PUT /api/notifications/:id/read` - Marcar como lida
- `PUT /api/notifications/read-all` - Marcar todas como lidas
- `DELETE /api/notifications/:id` - Deletar notificação

### Admin (Requer role admin)
- `POST /api/notifications/send` - Enviar notificação
- `GET /api/notifications/admin/all` - Todas as notificações
- `GET /api/notifications/admin/users` - Listar usuários

## 🔌 WebSocket Events

### Cliente → Servidor
- `connection` - Conectar ao servidor
- `disconnect` - Desconectar
- `notification-read` - Confirmar leitura

### Servidor → Cliente
- `new-notification` - Nova notificação recebida

## 🎨 Funcionalidades da Interface

### Dashboard do Usuário
- Lista de notificações em tempo real
- Contador de notificações não lidas
- Marcar individual ou todas como lidas
- Deletar notificações
- Animações suaves
- Design responsivo

### Painel Administrativo
- Enviar notificações para usuário específico
- Enviar broadcast para todos os usuários
- Visualizar lista de usuários
- Histórico completo de notificações
- Filtros e busca

## 🔐 Segurança

- Senhas criptografadas com bcrypt
- Autenticação JWT
- Proteção de rotas no backend e frontend
- Validação de dados
- Proteção contra SQL injection (usando prepared statements)
- WebSocket com autenticação

## 📱 Notificações do Navegador

O sistema solicita permissão para enviar notificações do navegador. Quando uma nova notificação chega, ela aparece como notificação nativa do sistema operacional.

## 🎯 Próximas Melhorias

- [ ] Filtros e busca de notificações
- [ ] Paginação
- [ ] Categorias de notificações
- [ ] Preferências de notificação por usuário
- [ ] Notificações por email
- [ ] Dashboard de analytics
- [ ] Temas claro/escuro
- [ ] Suporte a múltiplos idiomas

## 📄 Licença

MIT

## 👨‍💻 Autor

Desenvolvido como sistema de notificações em tempo real para aplicações web.
