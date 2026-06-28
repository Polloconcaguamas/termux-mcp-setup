#!/bin/bash
# ============================================
# 🚀 TERMUX SSH + MCP SETUP SCRIPT
# ============================================
# Este script configura SSH en Termux para
# permitir control remoto desde el desktop
# ============================================

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Funciones de output
print_header() {
    echo ""
    echo -e "${MAGENTA}============================================${NC}"
    echo -e "${MAGENTA}  🚀 TERMUX SSH + MCP SETUP${NC}"
    echo -e "${MAGENTA}============================================${NC}"
    echo ""
}

print_status() { echo -e "${GREEN}✓${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${CYAN}ℹ${NC} $1"; }

print_header

# ============================================
# FASE 1: ACTUALIZAR SISTEMA
# ============================================
echo -e "${CYAN}📦 FASE 1: Actualizando sistema...${NC}"
print_info "Esto puede tardar unos minutos..."
pkg update -y && pkg upgrade -y
print_status "Sistema actualizado"

# ============================================
# FASE 2: INSTALAR DEPENDENCIAS
# ============================================
echo ""
echo -e "${CYAN}📦 FASE 2: Instalando dependencias...${NC}"

# Lista de paquetes necesarios
PACKAGES=(
    "openssh"
    "iproute2"      # Para 'ip addr' (reemplaza ifconfig)
    "curl"
    "wget"
    "git"
    "python"
    "termux-api"    # Para acceder a funcionalidades de Android
)

for pkg in "${PACKAGES[@]}"; do
    if pkg list-installed 2>/dev/null | grep -q "^$pkg/"; then
        print_status "$pkg ya instalado"
    else
        print_info "Instalando $pkg..."
        pkg install -y "$pkg" 2>/dev/null || print_warning "No se pudo instalar $pkg"
    fi
done

print_status "Dependencias instaladas"

# ============================================
# FASE 3: CONFIGURAR SSH
# ============================================
echo ""
echo -e "${CYAN}🔐 FASE 3: Configurando SSH...${NC}"

# Generar keys SSH si no existen
if [ ! -f ~/.ssh/id_ed25519 ]; then
    print_info "Generando key SSH..."
    ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
    print_status "Key SSH generada"
else
    print_status "Key SSH ya existe"
fi

# Configurar permisos
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub
print_status "Permisos SSH configurados"

# ============================================
# FASE 4: OBTENER INFORMACIÓN DEL SISTEMA
# ============================================
echo ""
echo -e "${CYAN}📱 FASE 4: Obteniendo información del sistema...${NC}"

# Obtener usuario
USERNAME=$(whoami)
print_status "Usuario: $USERNAME"

# Obtener IP (usando ip addr en lugar de ifconfig)
print_info "Obteniendo dirección IP..."
IP=$(ip addr show wlan0 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d/ -f1)

if [ -z "$IP" ]; then
    # Intentar con otros métodos
    IP=$(ip route get 1 2>/dev/null | awk '{print $7; exit}')
fi

if [ -z "$IP" ]; then
    # Último recurso: usar curl
    print_warning "No se pudo obtener IP local, intentando método alternativo..."
    IP=$(curl -s ifconfig.me 2>/dev/null)
    print_warning "IP pública obtenida: $IP"
    print_warning "NOTA: Para SSH necesitas la IP local de tu WiFi"
else
    print_status "IP local: $IP"
fi

# Puerto SSH
PORT=8022
print_status "Puerto SSH: $PORT"

# ============================================
# FASE 5: INICIAR SERVIDOR SSH
# ============================================
echo ""
echo -e "${CYAN}🚀 FASE 5: Iniciando servidor SSH...${NC}"

# Matar instancias previas
pkill sshd 2>/dev/null || true

# Iniciar sshd
sshd
sleep 1

# Verificar que está corriendo
if pgrep -l sshd > /dev/null 2>&1; then
    print_status "Servidor SSH corriendo correctamente"
else
    print_error "Error al iniciar servidor SSH"
    print_info "Intenta manualmente: sshd"
fi

# ============================================
# FASE 6: MOSTRAR INFORMACIÓN
# ============================================
echo ""
echo -e "${MAGENTA}============================================${NC}"
echo -e "${MAGENTA}  ✅ ¡CONFIGURACIÓN COMPLETADA!${NC}"
echo -e "${MAGENTA}============================================${NC}"
echo ""
echo -e "${GREEN}📋 INFORMACIÓN DE CONEXIÓN:${NC}"
echo "   ────────────────────────────────────"
echo -e "   Usuario:    ${CYAN}$USERNAME${NC}"
echo -e "   IP:         ${CYAN}$IP${NC}"
echo -e "   Puerto:     ${CYAN}$PORT${NC}"
echo "   ────────────────────────────────────"
echo ""
echo -e "${GREEN}🔑 TU KEY PÚBLICA SSH:${NC}"
echo "   ────────────────────────────────────"
cat ~/.ssh/id_ed25519.pub
echo "   ────────────────────────────────────"
echo ""
echo -e "${GREEN}📝 PASOS SIGUIENTES EN TU DESKTOP:${NC}"
echo ""
echo "   1. Copia esta línea y ejecútala en tu desktop:"
echo ""
echo -e "      ${YELLOW}ssh-copy-id -p $PORT -i ~/.ssh/id_ed25519.pub $USERNAME@$IP${NC}"
echo ""
echo "   2. Actualiza la configuración de OpenCode:"
echo ""
echo -e "      ${YELLOW}Editar ~/.config/opencode/opencode.json${NC}"
echo "      Cambiar estos valores:"
echo "        \"SSH_HOST\": \"$IP\""
echo "        \"SSH_USERNAME\": \"$USERNAME\""
echo ""
echo "   3. Reinicia OpenCode:"
echo ""
echo -e "      ${YELLOW}opencode${NC}"
echo ""
echo "   4. Prueba:"
echo ""
echo -e "      ${YELLOW}\"¿Qué archivos tengo en mi teléfono?\"${NC}"
echo ""
echo -e "${GREEN}🔧 COMANDOS ÚTILES:${NC}"
echo ""
echo "   Iniciar SSH:    sshd"
echo "   Detener SSH:    pkill sshd"
echo "   Ver estado:     pgrep -l sshd"
echo "   Ver IP:         ip addr show wlan0"
echo "   Ver usuario:    whoami"
echo "   Ver key:        cat ~/.ssh/id_ed25519.pub"
echo ""
echo -e "${GREEN}📁 ARCHIVOS IMPORTANTES:${NC}"
echo ""
echo "   Config SSH:     \$PREFIX/etc/ssh/sshd_config"
echo "   Key privada:    ~/.ssh/id_ed25519"
echo "   Key pública:    ~/.ssh/id_ed25519.pub"
echo ""
