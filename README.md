# 🚀 Termux MCP Setup

Script de configuración para controlar tu Android (Termux) desde el desktop usando OpenCode + SSH MCP.

## 📋 ¿Qué hace este script?

1. **Instala dependencias** necesarias en Termux
2. **Configura servidor SSH** con keys seguras
3. **Obtiene información** del sistema (IP, usuario)
4. **Inicia el servidor SSH** automáticamente
5. **Muestra instrucciones** para conectar desde el desktop

## 🚀 Instalación Rápida

### En Termux (Android):

```bash
# Opción 1: Ejecutar directamente
pkg install -y curl && bash <(curl -s https://raw.githubusercontent.com/TU_USUARIO/termux-mcp-setup/main/setup-termux.sh)

# Opción 2: Clonar y ejecutar
git clone https://github.com/TU_USUARIO/termux-mcp-setup.git
cd termux-mcp-setup
bash setup-termux.sh
```

### En el Desktop (CachyOS/Ubuntu/Arch):

```bash
# 1. Ejecutar el script en Termux primero
# 2. Copiar la IP y usuario mostrados
# 3. Ejecutar:
ssh-copy-id -p 8022 -i ~/.ssh/id_ed25519.pub USUARIO@IP_TELEFONO

# 4. Configurar OpenCode
# Editar ~/.config/opencode/opencode.json
```

## 📦 Paquetes Instalados

| Paquete | Propósito |
|---------|-----------|
| `openssh` | Servidor SSH |
| `iproute2` | Comando `ip addr` (reemplaza ifconfig) |
| `curl` | Cliente HTTP |
| `wget` | Descargas |
| `git` | Control de versiones |
| `python` | Python runtime |
| `termux-api` | Acceso a funcionalidades de Android |

## ⚠️ Limitaciones de Termux

### `ifconfig` no funciona
Termux tiene restricciones de permisos que impiden usar `ifconfig`. Usa en su lugar:

```bash
# Ver IP local
ip addr show wlan0

# Ver todas las interfaces
ip addr

# Ver ruta de red
ip route
```

### Puerto SSH
Termux no puede usar el puerto 22 (requiere root). Usa el puerto **8022** por defecto.

### Usuario
El usuario de Termux no es `root`. Usa `whoami` para ver tu usuario (generalmente `u0_aXXX`).

## 🔧 Configuración Manual

### 1. Iniciar servidor SSH
```bash
sshd
```

### 2. Verificar que está corriendo
```bash
pgrep -l sshd
```

### 3. Detener servidor SSH
```bash
pkill sshd
```

### 4. Ver IP del teléfono
```bash
ip addr show wlan0 | grep "inet " | awk '{print $2}' | cut -d/ -f1
```

### 5. Ver usuario
```bash
whoami
```

## 🔐 Seguridad

- **Keys SSH**: Se generan automáticamente (ed25519)
- **Sin passwords**: La autenticación por password está deshabilitada por defecto
- **Puerto 8022**: No es el puerto estándar, reduce escaneos automáticos

## 🐛 Solución de Problemas

### "Permission denied" al usar ifconfig
```bash
# Usar ip addr en su lugar
ip addr show wlan0
```

### "Connection refused" al conectar
```bash
# Verificar que sshd está corriendo
pgrep -l sshd

# Si no está corriendo, iniciarlo
sshd
```

### "No route to host"
```bash
# Verificar que ambos dispositivos están en la misma red
# Verificar la IP del teléfono
ip addr show wlan0
```

### SSH no inicia automáticamente
```bash
# Instalar Termux:Boot
# Crear script en ~/.termux/boot/start-ssh.sh:
echo '#!/bin/bash' > ~/.termux/boot/start-ssh.sh
echo 'sshd' >> ~/.termux/boot/start-ssh.sh
chmod +x ~/.termux/boot/start-ssh.sh
```

## 📱 Comandos Útiles de Termux

| Comando | Descripción |
|---------|-------------|
| `pkg update` | Actualizar paquetes |
| `pkg install <paquete>` | Instalar paquete |
| `sshd` | Iniciar servidor SSH |
| `pkill sshd` | Detener servidor SSH |
| `whoami` | Ver usuario actual |
| `ip addr show wlan0` | Ver IP WiFi |
| `termux-battery-status` | Ver estado de batería |
| `termux-notification` | Enviar notificación |
| `termux-clipboard-get` | Obtener contenido del clipboard |
| `termux-clipboard-set` | Establecer contenido del clipboard |

## 📄 Licencia

MIT License - Ver [LICENSE](LICENSE) para más detalles.

## 🤝 Contribuir

1. Fork el proyecto
2. Crea una branch (`git checkout -b feature/nueva-funcionalidad`)
3. Commit los cambios (`git commit -m 'Add nueva funcionalidad'`)
4. Push a la branch (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request

## 📞 Soporte

Si tienes problemas, abre un issue en GitHub con:
- Versión de Android
- Versión de Termux
- Output de `termux-info`
- Mensaje de error completo
