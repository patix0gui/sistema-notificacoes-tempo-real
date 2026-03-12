# Guia de Instalação Rápida

## Windows

### 1. Instalar PostgreSQL

1. Baixe o PostgreSQL em: https://www.postgresql.org/download/windows/
2. Execute o instalador
3. Durante a instalação:
   - Defina uma senha para o usuário postgres
   - Porta padrão: 5432
   - Marque a opção "Stack Builder" (opcional)

4. Após instalação, abra o SQL Shell (psql):
```bash
# Conectar como postgres
psql -U postgres

# Criar banco de dados
CREATE DATABASE notifications_db;

# Sair
\q
```

5. Executar o script SQL:
```bash
cd backend
psql -U postgres -d notifications_db -f database\schema.sql
```

### 2. Instalar Node.js

1. Baixe em: https://nodejs.org/
2. Execute o instalador
3. Verifique a instalação:
```bash
node --version
npm --version
```

### 3. Configurar o Projeto

**Backend:**
```bash
cd backend
npm install
copy .env.example .env
# Edite o arquivo .env com suas credenciais do PostgreSQL
```

**Frontend:**
```bash
cd frontend
npm install
```

### 4. Executar

**Terminal 1 (Backend):**
```bash
cd backend
npm start
```

**Terminal 2 (Frontend):**
```bash
cd frontend
npm start
```

### 5. Acessar

Abra o navegador em: http://localhost:3000

## Credenciais de Teste

**Admin:**
- Email: admin@example.com
- Senha: admin123

**Usuário:**
- Email: user@example.com
- Senha: user123

## Troubleshooting

### PostgreSQL não conecta
- Verifique se o serviço PostgreSQL está rodando
- Verifique as credenciais no arquivo .env
- Teste a conexão: `psql -U postgres -d notifications_db`

### Porta já em uso
- Backend (5000): mude no arquivo backend/.env
- Frontend (3000): aceite rodar em outra porta quando perguntado

### Erro ao instalar dependências
- Delete a pasta node_modules
- Delete package-lock.json
- Execute `npm install` novamente

### WebSocket não conecta
- Verifique se o backend está rodando
- Verifique o console do navegador
- Certifique-se que as URLs no frontend/.env estão corretas
