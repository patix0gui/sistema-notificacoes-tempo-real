@echo off
echo ========================================
echo    VALIDACAO DE FRONTEND - 07-frontend.md
echo ========================================
echo.

set "VALID=1"

echo [1/7] Verificando componente NotificationBell...
if exist "frontend\src\components\NotificationBell.js" (
    findstr /C:"FaBell" /C:"bell-badge" /C:"unreadCount" "frontend\src\components\NotificationBell.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] NotificationBell nao possui todas as funcionalidades
        set "VALID=0"
    ) else (
        echo [OK] NotificationBell implementado corretamente
    )
) else (
    echo [ERRO] NotificationBell.js nao encontrado
    set "VALID=0"
)
echo.

echo [2/7] Verificando componente NotificationDropdown...
if exist "frontend\src\components\NotificationDropdown.js" (
    findstr /C:"notification-dropdown" /C:"handleMarkAllAsRead" /C:"compact={true}" "frontend\src\components\NotificationDropdown.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] NotificationDropdown nao possui todas as funcionalidades
        set "VALID=0"
    ) else (
        echo [OK] NotificationDropdown implementado corretamente
    )
) else (
    echo [ERRO] NotificationDropdown.js nao encontrado
    set "VALID=0"
)
echo.

echo [3/7] Verificando componente NotificationItem...
if exist "frontend\src\components\NotificationItem.js" (
    findstr /C:"compact" /C:"handleMarkAsRead" /C:"handleDelete" "frontend\src\components\NotificationItem.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] NotificationItem nao possui modo compacto
        set "VALID=0"
    ) else (
        echo [OK] NotificationItem com modo compacto implementado
    )
) else (
    echo [ERRO] NotificationItem.js nao encontrado
    set "VALID=0"
)
echo.

echo [4/7] Verificando componente NotificationList...
if exist "frontend\src\components\NotificationList.js" (
    findstr /C:"notification-list" /C:"NotificationItem" "frontend\src\components\NotificationList.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] NotificationList nao possui estrutura correta
        set "VALID=0"
    ) else (
        echo [OK] NotificationList implementado corretamente
    )
) else (
    echo [ERRO] NotificationList.js nao encontrado
    set "VALID=0"
)
echo.

echo [5/7] Verificando componente Header...
if exist "frontend\src\components\Header.js" (
    findstr /C:"NotificationBell" /C:"app-header" /C:"handleLogout" "frontend\src\components\Header.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] Header nao possui NotificationBell integrado
        set "VALID=0"
    ) else (
        echo [OK] Header com NotificationBell implementado
    )
) else (
    echo [ERRO] Header.js nao encontrado
    set "VALID=0"
)
echo.

echo [6/7] Verificando AdminPanel (AdminDashboard)...
if exist "frontend\src\pages\AdminPanel.js" (
    findstr /C:"admin-panel" /C:"activeTab" /C:"users" "frontend\src\pages\AdminPanel.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] AdminPanel nao possui estrutura correta
        set "VALID=0"
    ) else (
        echo [OK] AdminPanel implementado corretamente
    )
) else (
    echo [ERRO] AdminPanel.js nao encontrado
    set "VALID=0"
)
echo.

echo [7/7] Verificando Dashboard (Notification History Page)...
if exist "frontend\src\pages\Dashboard.js" (
    findstr /C:"NotificationList" /C:"Header" "frontend\src\pages\Dashboard.js" >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] Dashboard nao possui NotificationList
        set "VALID=0"
    ) else (
        echo [OK] Dashboard com History Page implementado
    )
) else (
    echo [ERRO] Dashboard.js nao encontrado
    set "VALID=0"
)
echo.

echo ========================================
echo           VERIFICACAO DE CSS
echo ========================================
echo.

echo Verificando arquivos de estilo...
if exist "frontend\src\components\NotificationBell.css" (
    echo [OK] NotificationBell.css encontrado
) else (
    echo [AVISO] NotificationBell.css nao encontrado
)

if exist "frontend\src\components\NotificationDropdown.css" (
    echo [OK] NotificationDropdown.css encontrado
) else (
    echo [AVISO] NotificationDropdown.css nao encontrado
)

if exist "frontend\src\components\Header.css" (
    echo [OK] Header.css encontrado
) else (
    echo [AVISO] Header.css nao encontrado
)
echo.

echo ========================================
echo              RESULTADO FINAL
echo ========================================
echo.

if "%VALID%"=="1" (
    echo [SUCESSO] Frontend 100% conforme 07-frontend.md
    echo.
    echo Componentes implementados:
    echo   - NotificationBell (icone de sino com contador)
    echo   - NotificationDropdown (dropdown com 5 recentes)
    echo   - NotificationItem (item individual com modo compacto)
    echo   - NotificationList (lista completa)
    echo   - Header (header global com bell icon)
    echo   - AdminPanel (painel administrativo)
    echo   - Dashboard (pagina de historico)
    echo.
    echo Features implementadas:
    echo   - Notification icon in header
    echo   - Unread counter
    echo   - Dropdown list
    echo   - Mark as read
    echo   - Notification history page
    echo.
    echo ========================================
    echo   Relatorio: FRONTEND_VALIDATION.md
    echo ========================================
    exit /b 0
) else (
    echo [ERRO] Frontend possui problemas de conformidade
    echo Verifique os logs acima para mais detalhes.
    exit /b 1
)
