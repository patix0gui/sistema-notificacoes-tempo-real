# 🚀 Quick Start - Sistema de Notificações

Guia rápido para colocar o sistema em funcionamento em **menos de 5 minutos**.

## 📋 Pré-requisitos

- ✅ Node.js 16+ instalado
- ✅ PostgreSQL 12+ instalado e rodando
- ✅ Git (opcional)

## ⚡ Instalação Rápida

### 1️⃣ Configurar Banco de Dados

```bash
# Conectar ao PostgreSQL
psql -U postgres

# Criar banco de dados
CREATE DATABASE notifications_db;

# Conectar ao banco
\c notifications_db

# Executar schema
\i backend/database/schema.sql

# Sair
\q
```

### 2️⃣ Configurar Backend

```bash
# Entrar na pasta backend
cd backend

# Instalar dependências
npm install

# Copiar .env.example para .env
# Windows:
copy .env.example .env
# Linux/Mac:
cp .env.example .env

# Editar .env (use seu editor favorito)
# DATABASE_URL=postgresql://postgres:sua_senha@localhost:5432/notifications_db
# JWT_SECRET=sua_chave_secreta_aqui
# PORT=5000
# NODE_ENV=development
notepad .env   # Windows
nano .env      # Linux/Mac

# Iniciar servidor
npm run dev
```

✅ **Backend deve estar rodando em**: http://localhost:5000

### 3️⃣ Configurar Frontend

```bash
# Abrir NOVO terminal e entrar na pasta frontend
cd frontend

# Instalar dependências
npm install

# (Opcional) Criar arquivo .env se necessário
# REACT_APP_API_URL=http://localhost:5000/api
# REACT_APP_SOCKET_URL=http://localhost:5000

# Iniciar aplicação
npm start
```

✅ **Frontend deve abrir automaticamente em**: http://localhost:3000

## 👤 Criar Usuários Iniciais

### Via Interface (Recomendado)

1. Acesse http://localhost:3000/register
2. Crie um admin:
   - Nome: Admin User
   - Email: admin@example.com
   - Senha: admin123
3. Crie um usuário normal:
   - Nome: Test User
   - Email: user@example.com
   - Senha: user123

### Via SQL Direto

```sql
-- Conectar ao banco
psql -U postgres -d notifications_db

-- Inserir admin (senha: admin123)
INSERT INTO users (id, name, email, password, role) 
VALUES (
  gen_random_uuid(),
  'Admin User',
  'admin@example.com',
  '$2a$10$YourHashedPasswordHere',  -- Use bcrypt para gerar
  'admin'
);

-- Inserir usuário (senha: user123)
INSERT INTO users (id, name, email, password, role) 
VALUES (
  gen_random_uuid(),
  'Test User',
  'user@example.com',
  '$2a$10$YourHashedPasswordHere',  -- Use bcrypt para gerar
  'user'
);
```

## 🧪 Teste Rápido

### Teste Manual (2 minutos)

1. **Aba 1**: Login como `user@example.com`
2. **Aba 2**: Login como `admin@example.com`
3. **Aba 2**: Vá para `/admin`
4. **Aba 2**: Envie notificação para o usuário
5. **Aba 1**: ✅ Badge deve atualizar **instantaneamente**!

### Teste Automatizado

```bash
# Windows
test-api.bat

# Linux/Mac
chmod +x test-api.sh
./test-api.sh
```

## 🔧 Solução de Problemas

### Backend não inicia

**Erro**: `Port 5000 already in use`
```bash
# Encontrar processo na porta 5000
# Windows:
netstat -ano | findstr :5000
taskkill /PID <PID> /F

# Linux/Mac:
lsof -i :5000
kill -9 <PID>
```

**Erro**: `Database connection failed`
- ✅ PostgreSQL está rodando?
  ```bash
  # Windows (Services)
  services.msc
  
  # Linux
  sudo systemctl status postgresql
  
  # Mac
  brew services list
  ```
- ✅ Credenciais corretas no `.env`?
- ✅ Banco `notifications_db` existe?

### Frontend não conecta

**Erro**: `Network Error` ou `401 Unauthorized`
- ✅ Backend está rodando em http://localhost:5000?
- ✅ CORS configurado corretamente?
- ✅ Token válido no localStorage?

**Verificar**:
```javascript
// No console do navegador (F12)
localStorage.getItem('token')  // Deve retornar um token JWT
```

### WebSocket não conecta

**Erro**: `WebSocket connection failed`
- ✅ Backend rodando?
- ✅ Token válido?
- ✅ Porta correta?

**Verificar logs**:
```bash
# Backend deve mostrar:
# ✓ Usuário conectado: <userId>

# Frontend console deve mostrar:
# ✓ Conectado ao WebSocket
```

## 📚 Próximos Passos

### Explorar Sistema
- 📖 Leia [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) para visão completa
- 🧪 Execute [TESTING_GUIDE.md](TESTING_GUIDE.md) para testes detalhados
- 📋 Consulte [docs/09-notification-flow.md](docs/09-notification-flow.md) para entender o fluxo

### Desenvolver
- 🎨 Customize estilos em `frontend/src/**/*.css`
- 🔧 Adicione funcionalidades em `backend/routes/`
- 📱 Implemente notificações push (PWA)

### Deploy
- ☁️ Backend: Heroku, Railway, DigitalOcean
- 🌐 Frontend: Vercel, Netlify
- 🗄️ Database: Heroku Postgres, ElephantSQL, Supabase

## 📞 Suporte

- 📖 Documentação completa em `/docs`
- 🐛 Issues conhecidos: Veja [TESTING_GUIDE.md](TESTING_GUIDE.md)
- 💬 Logs: Backend console + Frontend DevTools (F12)

---

## ✅ Checklist de Verificação

Antes de considerar o sistema funcionando:

- [ ] Backend iniciado sem erros
- [ ] Frontend acessível em http://localhost:3000
- [ ] Login funciona (admin e usuário)
- [ ] Console mostra "✓ Conectado ao WebSocket"
- [ ] Admin consegue enviar notificação
- [ ] Usuário recebe notificação instantaneamente
- [ ] Badge atualiza corretamente
- [ ] Marcar como lida funciona
- [ ] Sem erros no console (F12)

---

**🎉 Se todos os itens acima estão ✅, seu sistema está funcionando perfeitamente!**

Explore as funcionalidades, teste diferentes cenários e divirta-se! 🚀

---

**Tempo estimado**: ⏱️ 5-10 minutos  
**Dificuldade**: 🟢 Fácil  
**Última atualização**: 11 de março de 2026
