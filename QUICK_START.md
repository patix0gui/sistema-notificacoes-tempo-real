# 🚀 Início Rápido - 3 Passos

## 1️⃣ Configurar Banco de Dados (2 minutos)

```bash
# Abrir PostgreSQL
psql -U postgres

# Criar banco
CREATE DATABASE notifications_db;
\q

# Executar script
cd backend
psql -U postgres -d notifications_db -f database/schema.sql
```

## 2️⃣ Instalar Dependências (3 minutos)

```bash
# Backend
cd backend
npm install
copy .env.example .env
# Edite .env com suas credenciais PostgreSQL

# Frontend
cd ../frontend
npm install
```

## 3️⃣ Executar (1 minuto)

**Terminal 1:**
```bash
cd backend
npm start
```

**Terminal 2:**
```bash
cd frontend
npm start
```

## ✅ Pronto!

Acesse: **http://localhost:3000**

**Login de teste:**
- Admin: `admin@example.com` / `admin123`
- User: `user@example.com` / `user123`

---

## ⚙️ Configuração do .env

Edite `backend/.env`:

```env
PORT=5000
DATABASE_URL=postgresql://postgres:SUA_SENHA@localhost:5432/notifications_db
JWT_SECRET=qualquer_texto_secreto_aqui
NODE_ENV=development
```

---

## 🎯 O que fazer depois?

1. **Fazer login** com usuário admin
2. **Ir ao Painel Admin** (botão no canto superior direito)
3. **Enviar uma notificação** para testar
4. **Abrir em outra aba** e fazer login como user para ver a notificação chegar em tempo real

---

## 🆘 Problemas?

Veja [INSTALLATION.md](INSTALLATION.md) para troubleshooting completo.
