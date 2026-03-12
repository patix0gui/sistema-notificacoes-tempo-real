# Guia de Uso do Sistema

## 📖 Índice

1. [Login e Registro](#login-e-registro)
2. [Dashboard do Usuário](#dashboard-do-usuário)
3. [Painel Administrativo](#painel-administrativo)
4. [Notificações em Tempo Real](#notificações-em-tempo-real)

---

## Login e Registro

### Fazer Login

1. Acesse http://localhost:3000
2. Você será redirecionado para a tela de login
3. Digite seu email e senha
4. Clique em "Entrar"

**Credenciais de teste disponíveis:**
- Admin: admin@example.com / admin123
- Usuário: user@example.com / user123

### Registrar Nova Conta

1. Na tela de login, clique em "Registre-se"
2. Preencha:
   - Nome completo
   - Email
   - Senha (mínimo 6 caracteres)
   - Confirmar senha
3. Clique em "Registrar"
4. Você será automaticamente autenticado e redirecionado

---

## Dashboard do Usuário

### Visualizar Notificações

No dashboard você verá:
- **Contador de não lidas**: Número de notificações não lidas no topo
- **Lista de notificações**: Todas as suas notificações ordenadas por data

**Notificações não lidas:**
- Aparecem com fundo levemente colorido
- Têm uma barra azul à esquerda
- Mostram um ponto vermelho pulsante

**Notificações lidas:**
- Aparecem com opacidade reduzida
- Não têm destaque visual

### Marcar como Lida

**Opção 1 - Individual:**
1. Clique no botão ✓ (check) à direita da notificação
2. A notificação será marcada como lida instantaneamente

**Opção 2 - Clicar na notificação:**
1. Clique em qualquer lugar do conteúdo da notificação
2. Ela será marcada como lida automaticamente

**Opção 3 - Marcar todas:**
1. Clique no botão "Marcar todas como lidas" no topo
2. Todas as notificações não lidas serão marcadas

### Deletar Notificações

1. Clique no botão 🗑️ (lixeira) à direita da notificação
2. A notificação será removida com animação
3. O contador será atualizado automaticamente

### Informações da Notificação

Cada notificação mostra:
- **Título**: Assunto da notificação
- **Mensagem**: Conteúdo detalhado
- **Tempo**: "X minutos atrás", "X horas atrás", etc.
- **Status**: Lida ou não lida

---

## Painel Administrativo

### Acessar o Painel Admin

1. Faça login com uma conta de administrador
2. Clique em "Painel Admin" no canto superior direito
3. Você verá três abas: Enviar, Usuários e Histórico

### Aba 1: Enviar Notificação

**Enviar para um usuário específico:**

1. Preencha:
   - **Título**: Assunto da notificação
   - **Mensagem**: Conteúdo que o usuário verá
   - **Selecionar Usuário**: Escolha o destinatário
2. Clique em "Enviar Notificação"
3. A notificação será enviada instantaneamente via WebSocket

**Enviar Broadcast (para todos):**

1. Preencha título e mensagem
2. Marque a opção "Enviar para todos os usuários (Broadcast)"
3. Clique em "Enviar Notificação"
4. Todos os usuários receberão a notificação simultaneamente

### Aba 2: Usuários

Visualize todos os usuários cadastrados:
- Nome completo
- Email
- Role (user ou admin)
- Data de cadastro

### Aba 3: Histórico

Veja todas as notificações enviadas pelo sistema:
- Título e mensagem
- Destinatário (nome e email)
- Data e hora de envio
- Status (lida ou não lida)

---

## Notificações em Tempo Real

### Como Funciona

O sistema usa WebSocket (Socket.IO) para entregar notificações instantaneamente:

1. Quando você faz login, uma conexão WebSocket é estabelecida
2. Ao enviar uma notificação, o servidor a transmite via WebSocket
3. O usuário vê a notificação aparecer imediatamente
4. Não é necessário recarregar a página

### Notificações do Navegador

Na primeira vez que você acessar o sistema, o navegador pedirá permissão para enviar notificações. Se você permitir:

- Receberá notificações mesmo com a aba inativa
- As notificações aparecerão como notificações nativas do Windows/Mac/Linux
- Você ouvirá um som de notificação (se configurado no sistema)

**Para habilitar:**
1. Clique em "Permitir" quando solicitado
2. Ou vá em Configurações do navegador → Notificações
3. Ative para http://localhost:3000

### Indicadores Visuais

**Contador no topo:**
- Mostra o número de notificações não lidas
- Atualiza em tempo real
- Aparece com fundo colorido

**Animações:**
- Novas notificações aparecem com animação suave
- Ponto vermelho pulsante em notificações não lidas
- Transições ao marcar como lida ou deletar

### Status da Conexão

No console do desenvolvedor (F12), você verá:
- ✓ Conectado ao WebSocket (quando conectado)
- ✗ Desconectado do WebSocket (quando desconectado)
- Mensagens de erro (se houver problemas)

---

## Dicas de Uso

### Para Usuários Comuns
- Mantenha suas notificações organizadas deletando as antigas
- Use "Marcar todas como lidas" periodicamente
- Permita notificações do navegador para não perder atualizações

### Para Administradores
- Use broadcast com moderação (não faça spam)
- Escreva títulos claros e objetivos
- Mensagens devem ser concisas mas informativas
- Verifique o histórico para evitar duplicatas

### Melhores Práticas
- Não compartilhe suas credenciais
- Faça logout ao sair (especialmente em computadores públicos)
- Verifique notificações regularmente
- Reporte problemas ao administrador

---

## Atalhos e Recursos

- **Escape**: Fechar modais (quando implementado)
- **Scroll infinito**: Navegue por todas as notificações
- **Hover**: Passe o mouse sobre elementos para ver descrições
- **Mobile**: Interface totalmente responsiva

---

## Solução de Problemas

**Notificações não aparecem em tempo real:**
- Verifique se o backend está rodando
- Olhe o console do navegador (F12)
- Tente fazer logout e login novamente

**Contador desatualizado:**
- Recarregue a página (F5)
- Verifique sua conexão com a internet

**Não consigo enviar notificações (Admin):**
- Verifique se você tem role de admin
- Preencha todos os campos obrigatórios
- Verifique o console para erros

**Notificações do navegador não funcionam:**
- Verifique permissões no navegador
- Alguns navegadores bloqueiam em localhost
- Tente em modo de janela anônima/privada
