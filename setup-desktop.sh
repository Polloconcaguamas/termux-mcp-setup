#!/bin/bash
# ============================================
# 🖥️ DESKTOP SSH MCP SETUP
# ============================================
# Este script configura el desktop para
# conectarse al Termux via SSH MCP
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
    echo -e "${MAGENTA}  🖥️ DESKTOP SSH MCP SETUP${NC}"
    echo -e "${MAGENTA}============================================${NC}"
    echo ""
}

print_status() { echo -e "${GREEN}✓${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${CYAN}ℹ${NC} $1"; }

print_header

# ============================================
# FASE 1: VERIFICAR DEPENDENCIAS
# ============================================
echo -e "${CYAN}📦 FASE 1: Verificando dependencias...${NC}"

# Verificar Node.js
if command -v node &> /dev/null; then
    print_status "Node.js instalado: $(node --version)"
else
    print_error "Node.js no encontrado"
    print_info "Instalar: sudo pacman -S nodejs npm"
    exit 1
fi

# Verificar npm
if command -v npm &> /dev/null; then
    print_status "npm instalado: $(npm --version)"
else
    print_error "npm no encontrado"
    exit 1
fi

# Verificar git
if command -v git &> /dev/null; then
    print_status "git instalado: $(git --version)"
else
    print_error "git no encontrado"
    exit 1
fi

# ============================================
# FASE 2: GENERAR KEY SSH
# ============================================
echo ""
echo -e "${CYAN}🔐 FASE 2: Configurando SSH...${NC}"

if [ ! -f ~/.ssh/id_ed25519 ]; then
    print_info "Generando key SSH..."
    ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
    print_status "Key SSH generada"
else
    print_status "Key SSH ya existe"
fi

# ============================================
# FASE 3: SOLICITAR INFORMACIÓN
# ============================================
echo ""
echo -e "${CYAN}📝 FASE 3: Configuración de conexión...${NC}"
echo ""
echo -e "${YELLOW}Necesito la información de tu Termux:${NC}"
echo "(Ejecuta 'bash setup-termux.sh' en Termux para obtenerla)"
echo ""

read -p "IP del teléfono: " PHONE_IP
read -p "Usuario de Termux (ej: u0_a123): " TERMUX_USER
read -p "Puerto SSH [8022]: " SSH_PORT
SSH_PORT=${SSH_PORT:-8022}

if [ -z "$PHONE_IP" ] || [ -z "$TERMUX_USER" ]; then
    print_error "IP y usuario son requeridos"
    exit 1
fi

print_info "Configurando conexión a $TERMUX_USER@$PHONE_IP:$SSH_PORT"

# ============================================
# FASE 4: PROBAR CONEXIÓN
# ============================================
echo ""
echo -e "${CYAN}🔍 FASE 4: Probando conexión...${NC}"

print_info "Intentando conectar..."
if ssh -p "$SSH_PORT" -o ConnectTimeout=5 -o BatchMode=yes "$TERMUX_USER@$PHONE_IP" "echo 'Conexión exitosa'" 2>/dev/null; then
    print_status "Conexión SSH verificada"
else
    print_warning "No se pudo conectar automáticamente"
    print_info "Asegúrate de que:"
    print_info "  1. sshd está corriendo en Termux"
    print_info "  2. Ambos dispositivos están en la misma red"
    print_info "  3. La IP es correcta"
    echo ""
    read -p "¿Continuar de todas formas? (s/n): " CONTINUE
    if [ "$CONTINUE" != "s" ]; then
        exit 1
    fi
fi

# ============================================
# FASE 5: CONFIGURAR OPENCODE
# ============================================
echo ""
echo -e "${CYAN}⚙️ FASE 5: Configurando OpenCode...${NC}"

CONFIG_DIR="$HOME/.config/opencode"
CONFIG_FILE="$CONFIG_DIR/opencode.json"

# Crear directorio si no existe
mkdir -p "$CONFIG_DIR"

if [ -f "$CONFIG_FILE" ]; then
    print_info "Archivo de configuración existente"
    print_info "Creando backup..."
    cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    print_status "Backup creado"
fi

# Leer configuración actual o crear nueva
if [ -f "$CONFIG_FILE" ]; then
    # Actualizar configuración existente usando python
    python3 << EOF
import json

with open('$CONFIG_FILE', 'r') as f:
    config = json.load(f)

if 'mcp' not in config:
    config['mcp'] = {}

config['mcp']['android-ssh'] = {
    "type": "local",
    "command": ["npx", "-y", "@idletoaster/ssh-mcp-server@latest"],
    "environment": {
        "SSH_HOST": "$PHONE_IP",
        "SSH_PORT": "$SSH_PORT",
        "SSH_USERNAME": "$TERMUX_USER",
        "SSH_PRIVATE_KEY": "~/.ssh/id_ed25519"
    },
    "enabled": True
}

with open('$CONFIG_FILE', 'w') as f:
    json.dump(config, f, indent=2)

print("Configuración actualizada")
EOF
else
    # Crear nueva configuración
    cat > "$CONFIG_FILE" << EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "mcp": {
    "context7": {
      "type": "remote",
      "url": "https://mcp.context7.com/mcp",
      "enabled": true
    },
    "github": {
      "type": "local",
      "command": ["npx", "-y", "@modelcontextprotocol/server-github"],
      "environment": {
        "GITHUB_TOKEN": "YOUR_GITHUB_TOKEN_HERE"
      },
      "enabled": true
    },
    "android-ssh": {
      "type": "local",
      "command": ["npx", "-y", "@idletoaster/ssh-mcp-server@latest"],
      "environment": {
        "SSH_HOST": "$PHONE_IP",
        "SSH_PORT": "$SSH_PORT",
        "SSH_USERNAME": "$TERMUX_USER",
        "SSH_PRIVATE_KEY": "~/.ssh/id_ed25519"
      },
      "enabled": true
    }
  }
}
EOF
fi

print_status "OpenCode configurado"

# ============================================
# FASE 6: RESUMEN
# ============================================
echo ""
echo -e "${MAGENTA}============================================${NC}"
echo -e "${MAGENTA}  ✅ ¡CONFIGURACIÓN COMPLETADA!${NC}"
echo -e "${MAGENTA}============================================${NC}"
echo ""
echo -e "${GREEN}📋 RESUMEN:${NC}"
echo "   ────────────────────────────────────"
echo -e "   Teléfono:   ${CYAN}$TERMUX_USER@$PHONE_IP:$SSH_PORT${NC}"
echo -e "   Config:     ${CYAN}$CONFIG_FILE${NC}"
echo "   ────────────────────────────────────"
echo ""
echo -e "${GREEN}🚀 PRÓXIMOS PASOS:${NC}"
echo ""
echo "   1. Asegúrate de que sshd está corriendo en Termux:"
echo ""
echo -e "      ${YELLOW}sshd${NC}"
echo ""
echo "   2. Reinicia OpenCode:"
echo ""
echo -e "      ${YELLOW}opencode${NC}"
echo ""
echo "   3. Prueba preguntando:"
echo ""
echo -e "      ${YELLOW}\"¿Qué archivos tengo en mi teléfono?\"${NC}"
echo ""
echo -e "${GREEN}🔧 COMANDOS ÚTILES:${NC}"
echo ""
echo "   Ver IP del teléfono:  ip addr show wlan0"
echo "   Iniciar sshd:        sshd"
echo "   Detener sshd:        pkill sshd"
echo "   Verificar sshd:      pgrep -l sshd"
echo ""
