# 🧪 Guia de Testes - Fluxo de Notificações

## ⚡ Teste Rápido (5 minutos)

### 1. Preparação
```bash
# Terminal 1 - Backend
cd backend
npm install
# Criar .env baseado em .env.example
npm run dev

# Terminal 2 - Frontend
cd frontend
npm install
npm start
```

### 2. Teste Básico de Fluxo

#### Cenário 1: Login e Conexão WebSocket
1. Acesse `http://localhost:3000/login`
2. Faça login com usuário existente
3. ✅ **Esperado**: Console mostra "✓ Conectado ao WebSocket"
4. ✅ **Esperado**: Redirecionado para `/dashboard`
5. ✅ **Esperado**: Sino de notificações visível no header

#### Cenário 2: Enviar Notificação (Admin)
1. Login como admin
2. Acesse `/admin`
3. Preencha:
   - Título: "Teste de Notificação"
   - Mensagem: "Esta é uma mensagem de teste"
   - Selecione um usuário específico
4. Clique em "Enviar Notificação"
5. ✅ **Esperado**: Mensagem de sucesso
6. ✅ **Esperado**: Histórico atualizado

#### Cenário 3: Receber Notificação em Tempo Real
1. Abra 2 abas/navegadores lado a lado
2. Aba 1: Login como **usuário normal** (user@example.com)
3. Aba 2: Login como **admin** (admin@example.com)
4. Na Aba 2 (admin): Envie notificação para o usuário da Aba 1
5. ✅ **Esperado na Aba 1**:
   - Badge do sino incrementa **instantaneamente**
   - Notificação do navegador aparece (se permitido)
   - Console mostra "Nova notificação recebida: ..."

#### Cenário 4: Marcar como Lida
1. Na Aba 1 (usuário): Clique no sino
2. Veja a notificação no dropdown
3. Clique na notificação OU no botão "✓"
4. ✅ **Esperado**:
   - Item perde destaque visual
   - Badge diminui em 1
   - Contador de não lidas atualiza

#### Cenário 5: Marcar Todas como Lidas
1. Envie 3 notificações para um usuário
2. No dropdown, clique no ícone "✓✓" (duplo check)
3. ✅ **Esperado**:
   - Todas perdem destaque
   - Badge some (count = 0)
   - Mensagem de confirmação

#### Cenário 6: Broadcast para Todos
1. Como admin, marque "Enviar para todos os usuários"
2. Envie notificação
3. ✅ **Esperado**:
   - TODOS usuários conectados recebem
   - Contador de notificações enviadas correto

## 🔍 Testes Detalhados

### Teste A: Sincronização Multi-Abas

**Objetivo**: Verificar se notificações aparecem em múltiplas abas do mesmo usuário

**Passos**:
1. Abra 3 abas com o mesmo usuário logado
2. De outra aba (admin), envie notificação para esse usuário
3. **Verificar**:
   - Todas as 3 abas recebem a notificação?
   - Badge atualiza em todas?
   - Console de todas mostra log?

**✅ Critérios de sucesso**:
- [ ] Notificação aparece em todas as abas simultaneamente
- [ ] Badge sincronizado em todas as abas
- [ ] Ao marcar como lida em uma aba, outras também atualizam (após reload)

### Teste B: Reconexão Automática

**Objetivo**: Verificar se o sistema reconecta após perda de conexão

**Passos**:
1. Usuário conectado normalmente
2. **Pare o servidor backend** (Ctrl+C)
3. Console deve mostrar: "✗ Desconectado do WebSocket"
4. Aguarde 2 segundos
5. **Reinicie o servidor backend**
6. **Verificar**:
   - Console mostra "✓ Conectado ao WebSocket"?
   - fetchNotifications() foi chamado automaticamente?
   - Notificações estão sincronizadas?

**✅ Critérios de sucesso**:
- [ ] Reconexão automática em até 5 segundos
- [ ] Estado sincronizado após reconexão
- [ ] Nenhum erro no console

### Teste C: Autenticação e Segurança

**Objetivo**: Garantir que apenas usuários autenticados recebem notificações

**Passos**:
1. Tente conectar WebSocket SEM token válido
2. Tente acessar `/api/notifications/me` sem Authorization header
3. Tente marcar notificação de outro usuário como lida
4. Tente acessar `/admin` como usuário normal

**✅ Critérios de sucesso**:
- [ ] WebSocket rejeita conexão sem token
- [ ] API retorna 401 sem autenticação
- [ ] Usuário só pode modificar próprias notificações
- [ ] Rotas admin bloqueadas para não-admins

### Teste D: Performance e Escalabilidade

**Objetivo**: Verificar comportamento com múltiplas notificações

**Passos**:
1. Como admin, envie 50 notificações rapidamente para um usuário
2. Observe:
   - Interface continua responsiva?
   - Badge atualiza corretamente?
   - Scroll funciona normalmente?
3. Clique em "Marcar todas como lidas"
4. Verifique tempo de resposta

**✅ Critérios de sucesso**:
- [ ] UI permanece responsiva
- [ ] Notificações carregam em < 2 segundos
- [ ] Marcar todas como lidas < 1 segundo
- [ ] Sem erros de memória no console

### Teste E: Notificações do Navegador

**Objetivo**: Verificar notificações nativas do navegador

**Passos**:
1. Login no sistema
2. Quando solicitado, **permitir** notificações do navegador
3. Minimize ou mude de aba
4. Peça para admin enviar notificação
5. **Verificar**:
   - Notificação nativa aparece?
   - Título e mensagem corretos?
   - Ícone/logo exibido?

**✅ Critérios de sucesso**:
- [ ] Notificação nativa aparece fora da aba
- [ ] Conteúdo correto (título + mensagem)
- [ ] Clicar na notificação abre a aba

## 🐛 Checklist de Problemas Comuns

### Backend não inicia
- [ ] PostgreSQL está rodando?
- [ ] Variáveis de ambiente configuradas (.env)?
- [ ] Banco de dados criado e migrado?
- [ ] Porta 5000 está livre?

### Frontend não conecta WebSocket
- [ ] Token está no localStorage?
- [ ] Backend está rodando?
- [ ] CORS configurado corretamente?
- [ ] URL do socket correta (.env)?

### Notificações não aparecem em tempo real
- [ ] WebSocket conectado? (verificar console)
- [ ] Usuário está na sala correta? (verificar logs do backend)
- [ ] Token válido e não expirado?
- [ ] Event listener registrado corretamente?

### Badge não atualiza
- [ ] unreadCount sendo atualizado no estado?
- [ ] React renderizando componente corretamente?
- [ ] Verificar React DevTools

## 📊 Logs Esperados

### Backend (Console)
```
✓ Usuário conectado: <userId>
Nova notificação recebida: <notificationId>
Notificação <notificationId> lida por <userId>
✗ Usuário desconectado: <userId>
```

### Frontend (Console)
```
✓ Conectado ao WebSocket
Nova notificação recebida: { id: '...', title: '...', ... }
Erro ao buscar notificações: <se houver erro>
✗ Desconectado do WebSocket
```

## 🎯 Métricas de Sucesso

| Métrica | Target | Como Medir |
|---------|--------|------------|
| Tempo de entrega | < 500ms | Timestamp criação → timestamp recebimento |
| Taxa de entrega | > 99% | Notificações enviadas vs recebidas |
| Reconexão | < 5s | Tempo entre disconnect e reconnect |
| Carregamento inicial | < 2s | fetchNotifications() response time |
| UI Responsiva | 60fps | Chrome DevTools Performance |

## 🚀 Testes Avançados (Opcional)

### Teste de Carga
```bash
# Usar ferramenta como Artillery ou k6
# Simular 100 usuários simultâneos
# Cada um recebendo 10 notificações/min
```

### Teste de Stress
```bash
# 1000 notificações broadcast simultâneas
# Verificar se sistema não trava
```

### Teste de Integração E2E
```bash
# Usar Cypress ou Playwright
# Automatizar cenários de teste completos
```

## ✅ Checklist Final

Antes de considerar o fluxo completo e funcional:

- [ ] Login estabelece conexão WebSocket
- [ ] Notificações são recebidas em tempo real
- [ ] Badge atualiza corretamente
- [ ] Marcar como lida funciona
- [ ] Marcar todas como lidas funciona
- [ ] Deletar notificação funciona
- [ ] Ver histórico completo funciona
- [ ] Broadcast para todos funciona
- [ ] Reconexão automática funciona
- [ ] Notificações do navegador funcionam
- [ ] Segurança e autenticação OK
- [ ] Performance aceitável
- [ ] Logs corretos no backend e frontend
- [ ] Sem erros no console
- [ ] UI responsiva e sem bugs visuais

---

**Status**: ✅ Implementação completa do fluxo de notificações em tempo real

**Última atualização**: 11 de março de 2026
