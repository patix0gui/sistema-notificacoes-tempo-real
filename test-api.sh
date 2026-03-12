#!/bin/bash

# Script de Teste Rápido - Sistema de Notificações
# Valida endpoints e fluxo básico da API

echo "========================================"
echo "🧪 TESTE DO SISTEMA DE NOTIFICAÇÕES"
echo "========================================"
echo ""

# Configurações
API_URL="http://localhost:5000/api"
ADMIN_EMAIL="admin@example.com"
ADMIN_PASSWORD="admin123"
USER_EMAIL="user@example.com"
USER_PASSWORD="user123"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para testar endpoint
test_endpoint() {
    local name=$1
    local method=$2
    local endpoint=$3
    local data=$4
    local token=$5
    local expected_status=$6
    
    echo -n "Testando: $name... "
    
    if [ -n "$token" ]; then
        if [ -n "$data" ]; then
            response=$(curl -s -w "\n%{http_code}" -X $method \
                -H "Content-Type: application/json" \
                -H "Authorization: Bearer $token" \
                -d "$data" \
                "$API_URL$endpoint")
        else
            response=$(curl -s -w "\n%{http_code}" -X $method \
                -H "Authorization: Bearer $token" \
                "$API_URL$endpoint")
        fi
    else
        if [ -n "$data" ]; then
            response=$(curl -s -w "\n%{http_code}" -X $method \
                -H "Content-Type: application/json" \
                -d "$data" \
                "$API_URL$endpoint")
        else
            response=$(curl -s -w "\n%{http_code}" -X $method \
                "$API_URL$endpoint")
        fi
    fi
    
    status=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')
    
    if [ "$status" -eq "$expected_status" ]; then
        echo -e "${GREEN}✓ PASS${NC} (Status: $status)"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC} (Esperado: $expected_status, Recebido: $status)"
        echo "  Response: $body"
        return 1
    fi
}

# Contador de testes
TOTAL=0
PASSED=0
FAILED=0

# 1. Teste de Health Check
echo "1️⃣  TESTE DE SAÚDE DA API"
echo "----------------------------------------"
test_endpoint "Health Check" "GET" "/health" "" "" 200
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))
echo ""

# 2. Teste de Registro
echo "2️⃣  TESTE DE AUTENTICAÇÃO"
echo "----------------------------------------"

# Tentar registrar usuário (pode falhar se já existir)
test_endpoint "Registro de usuário" "POST" "/auth/register" \
    "{\"name\":\"Test User\",\"email\":\"$USER_EMAIL\",\"password\":\"$USER_PASSWORD\"}" "" 201
# Não conta no total pois pode já existir
echo ""

# 3. Login Admin
echo "3️⃣  LOGIN ADMIN"
echo "----------------------------------------"
response=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" \
    "$API_URL/auth/login")

ADMIN_TOKEN=$(echo $response | grep -o '"token":"[^"]*' | sed 's/"token":"//')
ADMIN_USER_ID=$(echo $response | grep -o '"id":"[^"]*' | head -1 | sed 's/"id":"//')

if [ -n "$ADMIN_TOKEN" ]; then
    echo -e "${GREEN}✓ Login admin sucesso${NC}"
    echo "  Token: ${ADMIN_TOKEN:0:20}..."
    echo "  UserID: $ADMIN_USER_ID"
    ((PASSED++))
else
    echo -e "${RED}✗ Falha no login admin${NC}"
    echo "  Response: $response"
    ((FAILED++))
fi
((TOTAL++))
echo ""

# 4. Login User
echo "4️⃣  LOGIN USUÁRIO"
echo "----------------------------------------"
response=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$USER_EMAIL\",\"password\":\"$USER_PASSWORD\"}" \
    "$API_URL/auth/login")

USER_TOKEN=$(echo $response | grep -o '"token":"[^"]*' | sed 's/"token":"//')
USER_USER_ID=$(echo $response | grep -o '"id":"[^"]*' | head -1 | sed 's/"id":"//')

if [ -n "$USER_TOKEN" ]; then
    echo -e "${GREEN}✓ Login usuário sucesso${NC}"
    echo "  Token: ${USER_TOKEN:0:20}..."
    echo "  UserID: $USER_USER_ID"
    ((PASSED++))
else
    echo -e "${RED}✗ Falha no login usuário${NC}"
    ((FAILED++))
fi
((TOTAL++))
echo ""

# 5. Teste de Notificações (Usuário)
echo "5️⃣  TESTE DE NOTIFICAÇÕES (USUÁRIO)"
echo "----------------------------------------"

# Buscar notificações próprias
test_endpoint "GET /notifications/me" "GET" "/notifications/me" "" "$USER_TOKEN" 200
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))

# Buscar contador de não lidas
test_endpoint "GET /notifications/me/unread-count" "GET" "/notifications/me/unread-count" "" "$USER_TOKEN" 200
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))
echo ""

# 6. Teste de Notificações (Admin)
echo "6️⃣  TESTE DE NOTIFICAÇÕES (ADMIN)"
echo "----------------------------------------"

# Criar notificação para usuário
test_endpoint "POST /notifications/send" "POST" "/notifications/send" \
    "{\"title\":\"Teste Automatizado\",\"message\":\"Esta é uma notificação de teste\",\"userId\":\"$USER_USER_ID\"}" \
    "$ADMIN_TOKEN" 201
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))

# Buscar todos os usuários (admin)
test_endpoint "GET /notifications/admin/users" "GET" "/notifications/admin/users" "" "$ADMIN_TOKEN" 200
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))

# Buscar todas as notificações (admin)
test_endpoint "GET /notifications/admin/all" "GET" "/notifications/admin/all" "" "$ADMIN_TOKEN" 200
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))
echo ""

# 7. Teste de Segurança
echo "7️⃣  TESTE DE SEGURANÇA"
echo "----------------------------------------"

# Tentar acessar rota protegida sem token
test_endpoint "Acesso sem token (deve falhar)" "GET" "/notifications/me" "" "" 401
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))

# Tentar acessar rota admin como usuário comum
test_endpoint "Acesso admin por user (deve falhar)" "GET" "/notifications/admin/all" "" "$USER_TOKEN" 403
if [ $? -eq 0 ]; then ((PASSED++)); else ((FAILED++)); fi
((TOTAL++))
echo ""

# 8. Resultados Finais
echo "========================================"
echo "📊 RESULTADOS DOS TESTES"
echo "========================================"
echo ""
echo "Total de testes: $TOTAL"
echo -e "${GREEN}✓ Passaram: $PASSED${NC}"
echo -e "${RED}✗ Falharam: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 TODOS OS TESTES PASSARAM!${NC}"
    echo ""
    echo "✅ Sistema de notificações funcionando corretamente"
    exit 0
else
    echo -e "${RED}⚠️  ALGUNS TESTES FALHARAM${NC}"
    echo ""
    echo "Verifique:"
    echo "  1. Backend está rodando? (npm run dev)"
    echo "  2. Banco de dados configurado?"
    echo "  3. Variáveis de ambiente corretas?"
    echo "  4. Credenciais de admin/user criadas?"
    exit 1
fi
