@echo off
echo ================================================
echo    SOLUCAO ALTERNATIVA - SQLite
echo ================================================
echo.
echo PostgreSQL esta dando problema? Use SQLite!
echo SQLite nao precisa de instalacao ou configuracao.
echo.
echo PASSOS:
echo.
echo 1. Instale o adapter SQLite:
echo    npm install sqlite3
echo.
echo 2. Crie config/database-sqlite.js:
echo.
echo    const sqlite3 = require('sqlite3').verbose();
echo    const db = new sqlite3.Database('./notifications.db');
echo    module.exports = db;
echo.
echo 3. Atualize models para usar SQLite em vez de PostgreSQL
echo.
echo 4. Execute o schema SQLite (database/schema-sqlite.sql)
echo.
echo ================================================
echo.
echo OU USE A OPCAO MAIS SIMPLES: JSON (sem banco)
echo ================================================
echo.
echo Para desenvolvimento rapido, use armazenamento em arquivo JSON.
echo.
echo Deseja que eu crie uma versao simplificada sem banco? (S/N)
set /p RESPOSTA="> "

if /i "%RESPOSTA%"=="S" (
    echo.
    echo Criando versao sem banco...
    echo.
    echo [INFO] Esta funcionalidade criara:
    echo   - config/data-store.js - Armazenamento em JSON
    echo   - data/users.json - Usuarios
    echo   - data/notifications.json - Notificacoes
    echo.
    echo Execute manualmente ou me avise para criar os arquivos.
) else (
    echo.
    echo OK. Tente resolver o PostgreSQL primeiro.
)

pause
