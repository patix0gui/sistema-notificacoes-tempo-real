@echo off
echo ================================================
echo    CONFIGURADOR DO BANCO DE DADOS
echo ================================================
echo.
echo Este script vai ajudar voce a configurar o banco de dados.
echo.
echo Por favor, informe a SENHA do PostgreSQL que voce configurou
echo durante a instalacao (ou deixe em branco se nao souber):
echo.
set /p PGPASSWORD="Digite a senha do postgres: "
echo.

if "%PGPASSWORD%"=="" (
    echo Senha vazia. Tentando senha padrao "postgres"...
    set PGPASSWORD=postgres
)

echo.
echo Testando conexao com PostgreSQL...
echo.

REM Define variavel de ambiente para senha
set PGPASSWORD=%PGPASSWORD%

REM Tenta conectar
echo SELECT 1; | psql -U postgres -h localhost -p 5432 2>nul

if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] Conexao bem-sucedida!
    echo.
    echo Criando banco de dados notifications_db...
    echo CREATE DATABASE notifications_db; | psql -U postgres -h localhost
    
    echo.
    echo Criando tabelas...
    psql -U postgres -h localhost -d notifications_db -f database\schema.sql
    
    echo.
    echo Atualizando arquivo .env...
    echo PORT=5000 > .env
    echo DATABASE_URL=postgresql://postgres:%PGPASSWORD%@localhost:5432/notifications_db >> .env
    echo JWT_SECRET=super_secret_jwt_key_2026_notificacoes >> .env
    echo NODE_ENV=development >> .env
    echo FRONTEND_URL=http://localhost:3000 >> .env
    
    echo.
    echo ================================================
    echo [SUCESSO] Banco de dados configurado!
    echo ================================================
    echo.
    echo Agora reinicie o servidor backend (Ctrl+C e npm run dev)
    echo.
) else (
    echo.
    echo [ERRO] Nao foi possivel conectar ao PostgreSQL.
    echo.
    echo POSSIBILIDADES:
    echo 1. PostgreSQL nao esta instalado
    echo 2. PostgreSQL nao esta rodando
    echo 3. Senha incorreta
    echo 4. psql nao esta no PATH
    echo.
    echo SOLUCOES:
    echo.
    echo A) Instalar PostgreSQL:
    echo    - https://www.postgresql.org/download/windows/
    echo    - OU use: winget install PostgreSQL.PostgreSQL
    echo.
    echo B) Verificar se PostgreSQL esta rodando:
    echo    - Abra Services (services.msc^)
    echo    - Procure por "postgresql"
    echo    - Clique em "Start" se estiver parado
    echo.
    echo C) Adicionar psql ao PATH:
    echo    - Adicione: C:\Program Files\PostgreSQL\XX\bin ao PATH
    echo.
    echo D) Redefinir senha do PostgreSQL:
    echo    - Veja: https://stackoverflow.com/questions/12720967/how-to-change-postgresql-user-password
    echo.
)

pause
