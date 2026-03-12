# 🚀 Guia de Publicação no GitHub

## Passo a Passo para Criar o Repositório

### 1. Criar Repositório no GitHub

1. **Acesse o GitHub**: https://github.com
2. **Faça login** na sua conta
3. **Clique no botão "+" no canto superior direito**
4. **Selecione "New repository"**

### 2. Configurar o Repositório

Preencha as informações:

- **Repository name**: `sistema-notificacoes-tempo-real`
- **Description**: `Sistema completo de notificações em tempo real com React, Node.js, Express, Socket.IO e PostgreSQL`
- **Visibility**: 
  - ✅ Public (se quiser compartilhar publicamente)
  - ⬜ Private (se quiser manter privado)
- **Initialize this repository with**:
  - ⬜ NÃO marque nenhuma opção (README, .gitignore, license)
  - Já temos esses arquivos localmente!

**IMPORTANTE**: NÃO adicione README, .gitignore ou license, pois já existem localmente.

### 3. Conectar Repositório Local ao GitHub

Após criar o repositório no GitHub, execute os seguintes comandos no terminal:

```bash
# Configurar remote (substitua SEU_USUARIO pelo seu username do GitHub)
git remote add origin https://github.com/SEU_USUARIO/sistema-notificacoes-tempo-real.git

# Verificar se foi adicionado corretamente
git remote -v

# Fazer push do commit inicial
git branch -M main
git push -u origin main
```

**Exemplo com usuário "guilherme"**:
```bash
git remote add origin https://github.com/guilherme/sistema-notificacoes-tempo-real.git
git branch -M main
git push -u origin main
```

### 4. Verificar Upload

1. Acesse: `https://github.com/SEU_USUARIO/sistema-notificacoes-tempo-real`
2. Você deverá ver todos os arquivos do projeto
3. O README.md será exibido automaticamente na página principal

---

## 📋 Comandos Git para o Dia a Dia

### Ver Status
```bash
git status
```

### Adicionar Alterações
```bash
git add .                    # Adiciona todos os arquivos modificados
git add arquivo.js           # Adiciona arquivo específico
```

### Fazer Commit
```bash
git commit -m "Descrição das alterações"
```

### Enviar para GitHub
```bash
git push                     # Push para branch atual
git push origin main         # Push explícito para main
```

### Puxar Alterações do GitHub
```bash
git pull                     # Pull da branch atual
git pull origin main         # Pull explícito da main
```

### Ver Histórico
```bash
git log                      # Histórico completo
git log --oneline            # Histórico resumido
```

### Criar Nova Branch
```bash
git checkout -b feature/nova-funcionalidade
git push -u origin feature/nova-funcionalidade
```

---

## 📝 Melhorando o Repositório

### Adicionar Badges ao README

Edite o [README.md](README.md) e adicione no topo:

```markdown
# Sistema de Notificações em Tempo Real

![Node.js](https://img.shields.io/badge/Node.js-v14+-green)
![React](https://img.shields.io/badge/React-18.2-blue)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-12+-blue)
![Socket.IO](https://img.shields.io/badge/Socket.IO-4.6-black)
![License](https://img.shields.io/badge/license-MIT-green)
```

### Adicionar License

Crie o arquivo `LICENSE` na raiz do projeto:

```bash
# Exemplo de licença MIT
MIT License

Copyright (c) 2026 Seu Nome

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

[...]
```

### Criar GitHub Actions (CI/CD)

Crie `.github/workflows/test.yml`:

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Use Node.js
        uses: actions/setup-node@v2
        with:
          node-version: '14'
      - run: cd backend && npm install
      - run: cd frontend && npm install
```

---

## 🌐 URL do Repositório

Após a criação, seu repositório estará disponível em:

```
https://github.com/SEU_USUARIO/sistema-notificacoes-tempo-real
```

Você pode clonar em qualquer máquina com:

```bash
git clone https://github.com/SEU_USUARIO/sistema-notificacoes-tempo-real.git
cd sistema-notificacoes-tempo-real
```

---

## 🔐 Configurar Autenticação

### Opção 1: HTTPS com Token (Recomendado)

1. Acesse: https://github.com/settings/tokens
2. Clique em "Generate new token (classic)"
3. Marque: `repo` (acesso completo ao repositório)
4. Copie o token gerado
5. Use o token como senha ao fazer push

### Opção 2: SSH

```bash
# Gerar chave SSH
ssh-keygen -t ed25519 -C "seu_email@example.com"

# Copiar chave pública
cat ~/.ssh/id_ed25519.pub

# Adicionar em: https://github.com/settings/keys
```

Depois use URL SSH:
```bash
git remote set-url origin git@github.com:SEU_USUARIO/sistema-notificacoes-tempo-real.git
```

---

## ✅ Checklist Final

- [ ] Repositório criado no GitHub
- [ ] Remote origin configurado
- [ ] Push inicial realizado com sucesso
- [ ] README.md visível na página do repositório
- [ ] .gitignore protegendo arquivos sensíveis (.env)
- [ ] Documentação completa commitada
- [ ] Autenticação configurada (Token ou SSH)

---

## 🆘 Problemas Comuns

### "Permission denied"
**Solução**: Configure autenticação via token ou SSH

### "Remote origin already exists"
```bash
git remote remove origin
git remote add origin https://github.com/SEU_USUARIO/repo.git
```

### "Failed to push"
```bash
# Puxar alterações primeiro
git pull origin main --rebase
git push origin main
```

### "Large files detected"
Use `.gitignore` para ignorar arquivos grandes (node_modules, .env, etc.)

---

**Pronto! Seu projeto está versionado e disponível no GitHub! 🎉**
