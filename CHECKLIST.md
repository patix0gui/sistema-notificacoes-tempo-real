# ✅ Checklist de Verificação do Sistema

Use este checklist para garantir que tudo está funcionando corretamente.

## 📋 Pré-instalação

- [ ] Node.js instalado (versão 14+)
- [ ] PostgreSQL instalado (versão 12+)
- [ ] npm ou yarn disponível
- [ ] Git instalado (opcional, para versionamento)

---

## 🗄️ Banco de Dados

- [ ] PostgreSQL está rodando
- [ ] Banco `notifications_db` foi criado
- [ ] Tabelas `users` e `notifications` existem
- [ ] Usuários de teste foram inseridos
- [ ] É possível conectar: `psql -U postgres -d notifications_db`

**Verificar tabelas:**
```sql
\dt
-- Deve mostrar: users, notifications
```

---

## 🔧 Backend

### Arquivos
- [ ] `backend/package.json` existe
- [ ] `backend/.env` existe e está configurado
- [ ] `backend/server.js` existe
- [ ] Pastas: config, database, middleware, models, routes

### Configuração
- [ ] `PORT` definido no .env
- [ ] `DATABASE_URL` correto no .env
- [ ] `JWT_SECRET` definido no .env
- [ ] Dependências instaladas: `node_modules` existe

### Execução
- [ ] Backend inicia sem erros: `npm start`
- [ ] Mensagem de conexão ao banco aparece
- [ ] Servidor escuta na porta configurada (padrão: 5000)
- [ ] Health check funciona: http://localhost:5000/api/health

**Teste rápido:**
```bash
curl http://localhost:5000/api/health
# Deve retornar: {"status":"ok","message":"API funcionando"}
```

---

## 💻 Frontend

### Arquivos
- [ ] `frontend/package.json` existe
- [ ] `frontend/.env` existe
- [ ] `frontend/src/App.js` existe
- [ ] Pastas: components, context, pages, services

### Configuração
- [ ] `REACT_APP_API_URL` definido
- [ ] `REACT_APP_SOCKET_URL` definido
- [ ] Dependências instaladas: `node_modules` existe

### Execução
- [ ] Frontend inicia sem erros: `npm start`
- [ ] Navegador abre automaticamente
- [ ] Aplicação carrega em http://localhost:3000
- [ ] Não há erros no console do navegador (F12)

---

## 🔐 Autenticação

### Login
- [ ] Página de login carrega
- [ ] Login com `admin@example.com` / `admin123` funciona
- [ ] Login com `user@example.com` / `user123` funciona
- [ ] Token é salvo no localStorage
- [ ] Redirecionamento para dashboard após login

### Registro
- [ ] Página de registro acessível
- [ ] Pode criar novo usuário
- [ ] Email duplicado mostra erro
- [ ] Senha curta mostra erro
- [ ] Senhas diferentes mostram erro

### Proteção de Rotas
- [ ] `/dashboard` redireciona para login se não autenticado
- [ ] `/admin` redireciona para login se não autenticado
- [ ] `/admin` redireciona usuários não-admin para dashboard
- [ ] Logout funciona corretamente

---

## 🔔 Notificações (Usuário)

### Visualização
- [ ] Lista de notificações carrega
- [ ] Notificações ordenadas por data (mais recentes primeiro)
- [ ] Contador de não lidas aparece
- [ ] Notificações não lidas têm destaque visual
- [ ] Tempo relativo ("X minutos atrás") funciona

### Interações
- [ ] Pode marcar individual como lida (botão ✓)
- [ ] Pode marcar clicando na notificação
- [ ] Pode marcar todas como lidas
- [ ] Pode deletar notificação (botão 🗑️)
- [ ] Contador atualiza ao marcar como lida
- [ ] Animações funcionam suavemente

### Estado Vazio
- [ ] Mensagem "Nenhuma notificação" aparece quando vazio
- [ ] Ícone e texto informativos são exibidos

---

## 👨‍💼 Painel Admin

### Acesso
- [ ] Botão "Painel Admin" aparece para admins
- [ ] Botão não aparece para usuários normais
- [ ] Página `/admin` carrega corretamente

### Aba: Enviar Notificação
- [ ] Formulário carrega
- [ ] Campos título e mensagem são obrigatórios
- [ ] Lista de usuários carrega no select
- [ ] Checkbox de broadcast funciona
- [ ] Select desabilita quando broadcast ativo
- [ ] Envio para usuário específico funciona
- [ ] Envio broadcast funciona
- [ ] Mensagens de sucesso/erro aparecem

### Aba: Usuários
- [ ] Lista de usuários carrega
- [ ] Mostra nome, email, role
- [ ] Badges de role aparecem (admin/user)
- [ ] Data de criação formatada corretamente

### Aba: Histórico
- [ ] Lista de todas as notificações carrega
- [ ] Mostra destinatário e status
- [ ] Data e hora formatadas
- [ ] Indicador de lida/não lida visível

---

## ⚡ WebSocket (Tempo Real)

### Conexão
- [ ] WebSocket conecta ao fazer login
- [ ] Mensagem de conexão no console do navegador
- [ ] Desconecta ao fazer logout
- [ ] Reconecta automaticamente se cair

### Notificações em Tempo Real
**Teste com 2 navegadores/abas:**
1. Aba 1: Login como admin
2. Aba 2: Login como user
3. Aba 1: Enviar notificação para user
4. Aba 2: Verificar se notificação aparece instantaneamente

- [ ] Notificação aparece sem recarregar página
- [ ] Contador atualiza automaticamente
- [ ] Animação de entrada funciona
- [ ] Som de notificação (se ativado)

### Broadcast
**Teste com múltiplas abas:**
1. Abrir 3+ abas com usuários diferentes
2. Admin envia broadcast
3. Todos recebem simultaneamente

- [ ] Todos os usuários recebem
- [ ] Notificações aparecem ao mesmo tempo

---

## 🌐 Notificações do Navegador

- [ ] Permissão é solicitada na primeira vez
- [ ] Notificação nativa aparece ao receber nova notificação
- [ ] Título e mensagem corretos na notificação nativa
- [ ] Funciona com aba inativa
- [ ] Funciona com navegador minimizado

**Testar:**
1. Permitir notificações
2. Minimizar navegador
3. Enviar notificação como admin
4. Verificar notificação nativa do SO

---

## 🎨 Interface e UX

### Design
- [ ] Cores e gradientes aplicados
- [ ] Ícones aparecem corretamente (React Icons)
- [ ] Layout responsivo em mobile
- [ ] Scrollbars personalizadas
- [ ] Sombras e efeitos visuais

### Animações
- [ ] Slide-in ao carregar páginas
- [ ] Fade-in em transições
- [ ] Hover effects nos botões
- [ ] Pulse no ponto de não lida
- [ ] Smooth scroll

### Responsividade
**Teste em diferentes tamanhos:**
- [ ] Desktop (1920x1080)
- [ ] Tablet (768x1024)
- [ ] Mobile (375x667)
- [ ] Menu adapta em mobile
- [ ] Cards redimensionam
- [ ] Botões ficam empilhados quando necessário

---

## 🔒 Segurança

- [ ] Senhas não aparecem no banco (estão hasheadas)
- [ ] Token JWT expira corretamente
- [ ] Rotas protegidas bloqueiam acesso não autorizado
- [ ] SQL injection protegido (prepared statements)
- [ ] CORS configurado corretamente
- [ ] Headers de segurança presentes

**Teste manualmente:**
```bash
# Tentar acessar rota admin sem token
curl http://localhost:5000/api/notifications/admin/all
# Deve retornar 401

# Tentar acessar com token inválido
curl http://localhost:5000/api/notifications \
  -H "Authorization: Bearer token_invalido"
# Deve retornar 401
```

---

## ⚠️ Tratamento de Erros

- [ ] Erro de login mostra mensagem amigável
- [ ] Erro de rede mostra mensagem
- [ ] Campos obrigatórios mostram validação
- [ ] Erro 404 tratado
- [ ] Erro 500 tratado
- [ ] Erro de WebSocket tratado

---

## 📊 Performance

- [ ] Página carrega em < 3 segundos
- [ ] Notificações aparecem em < 1 segundo (tempo real)
- [ ] Sem lags ao rolar lista de notificações
- [ ] Transições suaves (60fps)
- [ ] Sem memory leaks (verificar no DevTools)

---

## 🧪 Testes Funcionais

### Fluxo Completo - Usuário
1. [ ] Registrar nova conta
2. [ ] Fazer login
3. [ ] Ver lista vazia
4. [ ] Receber notificação (enviada por admin)
5. [ ] Marcar como lida
6. [ ] Deletar notificação
7. [ ] Fazer logout

### Fluxo Completo - Admin
1. [ ] Login como admin
2. [ ] Ir ao painel admin
3. [ ] Ver lista de usuários
4. [ ] Enviar notificação para usuário específico
5. [ ] Enviar broadcast
6. [ ] Ver histórico
7. [ ] Voltar ao dashboard
8. [ ] Ver próprias notificações

### Cenários de Borda
- [ ] Título muito longo
- [ ] Mensagem muito longa
- [ ] 100+ notificações
- [ ] Conexão lenta simulada
- [ ] Backend offline (mostra erro)
- [ ] Perda de conexão WebSocket (reconecta)

---

## 📝 Documentação

- [ ] README.md completo e claro
- [ ] INSTALLATION.md com instruções
- [ ] QUICK_START.md fácil de seguir
- [ ] USER_GUIDE.md detalhado
- [ ] API_EXAMPLES.md com exemplos
- [ ] Comentários no código importantes

---

## 🚀 Pronto para Produção?

Antes de deploy em produção:

- [ ] Variáveis de ambiente em produção configuradas
- [ ] Banco de dados em produção criado
- [ ] SSL/HTTPS configurado
- [ ] CORS ajustado para domínio correto
- [ ] Logs configurados
- [ ] Monitoramento configurado
- [ ] Backup automático do banco
- [ ] Testes de carga realizados
- [ ] Documentação atualizada

---

## ✨ Resultado Final

Se todos os itens estão marcados:

✅ **Sistema 100% funcional e pronto para uso!**

Se algo falhou, consulte:
- [INSTALLATION.md](INSTALLATION.md) - Guia de instalação
- [USER_GUIDE.md](USER_GUIDE.md) - Guia de uso
- Console do navegador (F12) - Erros do frontend
- Terminal do backend - Erros do servidor
- Logs do PostgreSQL - Erros do banco

---

**Data do teste:** ___/___/______

**Testado por:** ________________

**Versão:** 1.0.0
