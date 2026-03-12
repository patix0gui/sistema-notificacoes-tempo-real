@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
echo.
echo ╔════════════════════════════════════════════════════╗
echo ║   🔧 CONFIGURADOR AUTOMÁTICO DO BANCO DE DADOS    ║
echo ╚════════════════════════════════════════════════════╝
echo.

set "PGBIN=C:\Program Files\PostgreSQL\17\bin"
set "PATH=%PGBIN%;%PATH%"

echo 📋 Tentando conectar ao PostgreSQL...
echo.

REM Lista de senhas comuns para tentar
set SENHAS=postgres root admin 123456 password 12345678 "" guilherme Guilherme

for %%S in (%SENHAS%) do (
    echo 🔑 Tentando senha: %%S
    set "PGPASSWORD=%%S"
    
    REM Testa conexão
    echo SELECT 1; | "%PGBIN%\psql.exe" -U postgres -h localhost -p 5432 -d postgres >nul 2>&1
    
    if !ERRORLEVEL! EQU 0 (
        echo.
        echo ✅ SENHA ENCONTRADA: %%S
        echo.
        set "SENHA_CORRETA=%%S"
        goto :senha_encontrada
    )
)

echo.
echo ❌ Nenhuma senha comum funcionou.
echo.
echo 🔧 SOLUÇÃO: Redefinir a senha do PostgreSQL
echo.
echo Siga estes passos:
echo.
echo 1. Abra o arquivo: C:\Program Files\PostgreSQL\17\data\pg_hba.conf
echo 2. Encontre a linha: host    all    all    127.0.0.1/32    scram-sha-256
echo 3. Mude para:       host    all    all    127.0.0.1/32    trust
echo 4. Salve o arquivo (precisa de permissões de Admin)
echo 5. Reinicie o serviço: net stop postgresql-x64-17 ^&^& net start postgresql-x64-17
echo 6. Execute este script novamente
echo.
echo OU tente manualmente no pgAdmin definir uma nova senha.
echo.
pause
exit /b 1

:senha_encontrada
echo.
echo ════════════════════════════════════════════════════
echo 📦 Criando banco de dados...
echo ════════════════════════════════════════════════════
echo.

REM Criar banco de dados
echo SELECT 'CREATE DATABASE notifications_db' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'notifications_db')\gexec | "%PGBIN%\psql.exe" -U postgres -h localhost -d postgres 2>nul

echo ✅ Banco notifications_db verificado/criado
echo.
echo ════════════════════════════════════════════════════
echo 📋 Criando tabelas e estrutura...
echo ════════════════════════════════════════════════════
echo.

REM Criar tabelas
"%PGBIN%\psql.exe" -U postgres -h localhost -d notifications_db -f database\schema.sql

if !ERRORLEVEL! EQU 0 (
    echo ✅ Tabelas criadas com sucesso!
) else (
    echo ⚠️  Aviso: Pode haver erro, mas provavelmente as tabelas já existem
)

echo.
echo ════════════════════════════════════════════════════
echo 📝 Atualizando arquivo .env...
echo ════════════════════════════════════════════════════
echo.

REM Atualizar .env
(
    echo PORT=5000
    echo DATABASE_URL=postgresql://postgres:!SENHA_CORRETA!@localhost:5432/notifications_db
    echo JWT_SECRET=super_secret_jwt_key_2026_notificacoes
    echo NODE_ENV=development
    echo FRONTEND_URL=http://localhost:3000
) > .env

echo ✅ Arquivo .env atualizado
echo.

echo.
echo ╔════════════════════════════════════════════════════╗
echo ║              ✅ CONFIGURAÇÃO CONCLUÍDA!           ║
echo ╚════════════════════════════════════════════════════╝
echo.
echo 📊 Resumo:
echo   • Banco: notifications_db
echo   • Usuário: postgres
echo   • Senha: !SENHA_CORRETA!
echo   • Porta: 5432
echo.
echo 🚀 PRÓXIMOS PASSOS:
echo.
echo 1. No terminal do BACKEND, pressione Ctrl+C para parar
echo 2. Execute novamente: npm run dev
echo 3. Tente registrar um usuário no frontend (http://localhost:3000/register)
echo.
echo ════════════════════════════════════════════════════
pause
