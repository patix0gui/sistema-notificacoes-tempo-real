@echo off
REM Script de Teste Rápido - Sistema de Notificações (Windows)
REM Valida endpoints e fluxo básico da API

setlocal enabledelayedexpansion

echo ========================================
echo 🧪 TESTE DO SISTEMA DE NOTIFICAÇÕES
echo ========================================
echo.

REM Configurações
set API_URL=http://localhost:5000/api
set ADMIN_EMAIL=admin@example.com
set ADMIN_PASSWORD=admin123
set USER_EMAIL=user@example.com
set USER_PASSWORD=user123

REM Contadores
set TOTAL=0
set PASSED=0
set FAILED=0

REM Verificar se curl está disponível
where curl >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ ERRO: curl não encontrado
    echo Por favor, instale curl ou use Windows 10+ que já inclui curl
    pause
    exit /b 1
)

REM 1. Teste de Health Check
echo 1️⃣  TESTE DE SAÚDE DA API
echo ----------------------------------------
curl -s -o response.json -w "%%{http_code}" "%API_URL%/health" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="200" (
    echo ✓ Health Check... PASS ^(Status: !STATUS!^)
    set /a PASSED+=1
) else (
    echo ✗ Health Check... FAIL ^(Esperado: 200, Recebido: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1
echo.

REM 2. Login Admin
echo 2️⃣  LOGIN ADMIN
echo ----------------------------------------
curl -s -X POST -H "Content-Type: application/json" -d "{\"email\":\"%ADMIN_EMAIL%\",\"password\":\"%ADMIN_PASSWORD%\"}" "%API_URL%/auth/login" > admin_login.json

REM Extrair token (simplificado para Windows)
for /f "tokens=2 delims=:," %%a in ('findstr /C:"\"token\"" admin_login.json') do (
    set ADMIN_TOKEN=%%a
    set ADMIN_TOKEN=!ADMIN_TOKEN:"=!
    set ADMIN_TOKEN=!ADMIN_TOKEN: =!
)

if defined ADMIN_TOKEN (
    echo ✓ Login admin sucesso
    echo   Token: !ADMIN_TOKEN:~0,20!...
    set /a PASSED+=1
) else (
    echo ✗ Falha no login admin
    type admin_login.json
    set /a FAILED+=1
)
set /a TOTAL+=1
echo.

REM 3. Login User
echo 3️⃣  LOGIN USUÁRIO
echo ----------------------------------------
curl -s -X POST -H "Content-Type: application/json" -d "{\"email\":\"%USER_EMAIL%\",\"password\":\"%USER_PASSWORD%\"}" "%API_URL%/auth/login" > user_login.json

for /f "tokens=2 delims=:," %%a in ('findstr /C:"\"token\"" user_login.json') do (
    set USER_TOKEN=%%a
    set USER_TOKEN=!USER_TOKEN:"=!
    set USER_TOKEN=!USER_TOKEN: =!
)

REM Extrair userId
for /f "tokens=2 delims=:," %%a in ('findstr /C:"\"id\"" user_login.json') do (
    set USER_ID=%%a
    set USER_ID=!USER_ID:"=!
    set USER_ID=!USER_ID: =!
    goto :user_id_done
)
:user_id_done

if defined USER_TOKEN (
    echo ✓ Login usuário sucesso
    echo   Token: !USER_TOKEN:~0,20!...
    echo   UserID: !USER_ID!
    set /a PASSED+=1
) else (
    echo ✗ Falha no login usuário
    type user_login.json
    set /a FAILED+=1
)
set /a TOTAL+=1
echo.

REM 4. Teste de Notificações (Usuário)
echo 4️⃣  TESTE DE NOTIFICAÇÕES ^(USUÁRIO^)
echo ----------------------------------------

REM GET /notifications/me
curl -s -o response.json -w "%%{http_code}" -H "Authorization: Bearer !USER_TOKEN!" "%API_URL%/notifications/me" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="200" (
    echo ✓ GET /notifications/me... PASS
    set /a PASSED+=1
) else (
    echo ✗ GET /notifications/me... FAIL ^(Status: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1

REM GET /notifications/me/unread-count
curl -s -o response.json -w "%%{http_code}" -H "Authorization: Bearer !USER_TOKEN!" "%API_URL%/notifications/me/unread-count" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="200" (
    echo ✓ GET /notifications/me/unread-count... PASS
    set /a PASSED+=1
) else (
    echo ✗ GET /notifications/me/unread-count... FAIL ^(Status: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1
echo.

REM 5. Teste de Notificações (Admin)
echo 5️⃣  TESTE DE NOTIFICAÇÕES ^(ADMIN^)
echo ----------------------------------------

REM POST /notifications/send
curl -s -o response.json -w "%%{http_code}" -X POST -H "Content-Type: application/json" -H "Authorization: Bearer !ADMIN_TOKEN!" -d "{\"title\":\"Teste Automatizado\",\"message\":\"Esta é uma notificação de teste\",\"userId\":\"!USER_ID!\"}" "%API_URL%/notifications/send" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="201" (
    echo ✓ POST /notifications/send... PASS
    set /a PASSED+=1
) else (
    echo ✗ POST /notifications/send... FAIL ^(Status: !STATUS!^)
    type response.json
    set /a FAILED+=1
)
set /a TOTAL+=1

REM GET /notifications/admin/users
curl -s -o response.json -w "%%{http_code}" -H "Authorization: Bearer !ADMIN_TOKEN!" "%API_URL%/notifications/admin/users" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="200" (
    echo ✓ GET /notifications/admin/users... PASS
    set /a PASSED+=1
) else (
    echo ✗ GET /notifications/admin/users... FAIL ^(Status: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1

REM GET /notifications/admin/all
curl -s -o response.json -w "%%{http_code}" -H "Authorization: Bearer !ADMIN_TOKEN!" "%API_URL%/notifications/admin/all" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="200" (
    echo ✓ GET /notifications/admin/all... PASS
    set /a PASSED+=1
) else (
    echo ✗ GET /notifications/admin/all... FAIL ^(Status: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1
echo.

REM 6. Teste de Segurança
echo 6️⃣  TESTE DE SEGURANÇA
echo ----------------------------------------

REM Acesso sem token (deve retornar 401)
curl -s -o response.json -w "%%{http_code}" "%API_URL%/notifications/me" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="401" (
    echo ✓ Acesso sem token ^(deve falhar^)... PASS
    set /a PASSED+=1
) else (
    echo ✗ Acesso sem token ^(deve falhar^)... FAIL ^(Esperado: 401, Recebido: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1

REM Acesso admin por usuário comum (deve retornar 403)
curl -s -o response.json -w "%%{http_code}" -H "Authorization: Bearer !USER_TOKEN!" "%API_URL%/notifications/admin/all" > status.txt
set /p STATUS=<status.txt
if "!STATUS!"=="403" (
    echo ✓ Acesso admin por user ^(deve falhar^)... PASS
    set /a PASSED+=1
) else (
    echo ✗ Acesso admin por user ^(deve falhar^)... FAIL ^(Esperado: 403, Recebido: !STATUS!^)
    set /a FAILED+=1
)
set /a TOTAL+=1
echo.

REM Limpar arquivos temporários
del status.txt response.json admin_login.json user_login.json 2>nul

REM 7. Resultados Finais
echo ========================================
echo 📊 RESULTADOS DOS TESTES
echo ========================================
echo.
echo Total de testes: !TOTAL!
echo ✓ Passaram: !PASSED!
echo ✗ Falharam: !FAILED!
echo.

if !FAILED! EQU 0 (
    echo 🎉 TODOS OS TESTES PASSARAM!
    echo.
    echo ✅ Sistema de notificações funcionando corretamente
    exit /b 0
) else (
    echo ⚠️  ALGUNS TESTES FALHARAM
    echo.
    echo Verifique:
    echo   1. Backend está rodando? ^(npm run dev^)
    echo   2. Banco de dados configurado?
    echo   3. Variáveis de ambiente corretas?
    echo   4. Credenciais de admin/user criadas?
    exit /b 1
)
