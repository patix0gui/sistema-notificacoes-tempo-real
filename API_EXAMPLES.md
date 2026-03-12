# 📚 Exemplos de Uso da API

## Autenticação

### Login
```javascript
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "user123"
}

// Resposta
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "uuid",
    "name": "Usuário Teste",
    "email": "user@example.com",
    "role": "user"
  }
}
```

### Registro
```javascript
POST /api/auth/register
Content-Type: application/json

{
  "name": "Nome do Usuário",
  "email": "novousuario@example.com",
  "password": "senha123"
}

// Resposta: Mesma do login
```

---

## Notificações (Usuário)

### Listar Notificações
```javascript
GET /api/notifications
Authorization: Bearer TOKEN

// Resposta
[
  {
    "id": "uuid",
    "title": "Atualização do Sistema",
    "message": "O sistema será atualizado hoje à noite",
    "user_id": "uuid",
    "read": false,
    "created_at": "2026-03-10T10:30:00.000Z"
  }
]
```

### Contador de Não Lidas
```javascript
GET /api/notifications/unread-count
Authorization: Bearer TOKEN

// Resposta
{
  "count": 5
}
```

### Marcar como Lida
```javascript
PUT /api/notifications/:id/read
Authorization: Bearer TOKEN

// Resposta
{
  "id": "uuid",
  "title": "...",
  "read": true,
  // ...
}
```

### Marcar Todas como Lidas
```javascript
PUT /api/notifications/read-all
Authorization: Bearer TOKEN

// Resposta
{
  "message": "Todas as notificações foram marcadas como lidas"
}
```

### Deletar Notificação
```javascript
DELETE /api/notifications/:id
Authorization: Bearer TOKEN

// Resposta
{
  "message": "Notificação deletada com sucesso"
}
```

---

## Admin - Envio de Notificações

### Enviar para Usuário Específico
```javascript
POST /api/notifications/send
Authorization: Bearer TOKEN (admin required)
Content-Type: application/json

{
  "title": "Título da Notificação",
  "message": "Mensagem detalhada aqui",
  "userId": "uuid-do-usuario"
}

// Resposta
{
  "message": "Notificação(ões) enviada(s) com sucesso",
  "count": 1,
  "notifications": [...]
}
```

### Enviar Broadcast (Todos os Usuários)
```javascript
POST /api/notifications/send
Authorization: Bearer TOKEN (admin required)
Content-Type: application/json

{
  "title": "Manutenção Programada",
  "message": "Haverá manutenção no sistema amanhã às 2h",
  "broadcast": true
}

// Resposta
{
  "message": "Notificação(ões) enviada(s) com sucesso",
  "count": 50,  // número de usuários
  "notifications": [...]
}
```

### Listar Todas as Notificações
```javascript
GET /api/notifications/admin/all
Authorization: Bearer TOKEN (admin required)

// Resposta
[
  {
    "id": "uuid",
    "title": "...",
    "message": "...",
    "user_id": "uuid",
    "user_name": "Nome do Usuário",
    "user_email": "email@example.com",
    "read": true,
    "created_at": "..."
  }
]
```

### Listar Usuários
```javascript
GET /api/notifications/admin/users
Authorization: Bearer TOKEN (admin required)

// Resposta
[
  {
    "id": "uuid",
    "name": "Admin",
    "email": "admin@example.com",
    "role": "admin",
    "created_at": "..."
  }
]
```

---

## WebSocket (Socket.IO)

### Conectar
```javascript
import { io } from 'socket.io-client';

const socket = io('http://localhost:5000', {
  auth: {
    token: 'seu_jwt_token_aqui'
  }
});

socket.on('connect', () => {
  console.log('Conectado ao WebSocket');
});
```

### Receber Notificação em Tempo Real
```javascript
socket.on('new-notification', (notification) => {
  console.log('Nova notificação:', notification);
  // {
  //   id: "uuid",
  //   title: "...",
  //   message: "...",
  //   user_id: "...",
  //   read: false,
  //   created_at: "..."
  // }
});
```

### Confirmar Leitura
```javascript
socket.emit('notification-read', notificationId);
```

### Desconectar
```javascript
socket.disconnect();
```

---

## Exemplos com Axios (Frontend)

### Configurar Axios com Interceptors
```javascript
import axios from 'axios';

const api = axios.create({
  baseURL: 'http://localhost:5000/api'
});

// Adicionar token automaticamente
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Tratar erros de autenticação
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Redirecionar para login
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);
```

### Usar a API
```javascript
// Login
const login = async (email, password) => {
  const response = await api.post('/auth/login', { email, password });
  localStorage.setItem('token', response.data.token);
  return response.data;
};

// Buscar notificações
const getNotifications = async () => {
  const response = await api.get('/notifications');
  return response.data;
};

// Enviar notificação (admin)
const sendNotification = async (data) => {
  const response = await api.post('/notifications/send', data);
  return response.data;
};
```

---

## Exemplos com Fetch API

### Login
```javascript
const login = async (email, password) => {
  const response = await fetch('http://localhost:5000/api/auth/login', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({ email, password })
  });
  
  const data = await response.json();
  localStorage.setItem('token', data.token);
  return data;
};
```

### Buscar Notificações
```javascript
const getNotifications = async () => {
  const token = localStorage.getItem('token');
  
  const response = await fetch('http://localhost:5000/api/notifications', {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  return await response.json();
};
```

---

## Códigos de Status HTTP

| Código | Significado |
|--------|-------------|
| 200 | Sucesso |
| 201 | Criado com sucesso |
| 400 | Dados inválidos |
| 401 | Não autenticado |
| 403 | Sem permissão (não é admin) |
| 404 | Não encontrado |
| 409 | Conflito (email já existe) |
| 500 | Erro interno do servidor |

---

## Tratamento de Erros

### Exemplo Completo
```javascript
try {
  const response = await api.post('/notifications/send', data);
  console.log('Sucesso:', response.data);
} catch (error) {
  if (error.response) {
    // Erro de resposta do servidor
    console.error('Erro:', error.response.data.error);
    console.error('Status:', error.response.status);
  } else if (error.request) {
    // Requisição feita mas sem resposta
    console.error('Sem resposta do servidor');
  } else {
    // Outro erro
    console.error('Erro:', error.message);
  }
}
```

---

## Testando com cURL

### Login
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}'
```

### Buscar Notificações
```bash
curl http://localhost:5000/api/notifications \
  -H "Authorization: Bearer SEU_TOKEN_AQUI"
```

### Enviar Notificação (Admin)
```bash
curl -X POST http://localhost:5000/api/notifications/send \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer SEU_TOKEN_AQUI" \
  -d '{"title":"Teste","message":"Mensagem de teste","broadcast":true}'
```
