#!/usr/bin/env bash
# ========================================================
# LANZADOR SIMULTÁNEO DEL LABORATORIO COMPLETO
# UNISITE - Ingeniería en Sistemas Computacionales
# ING. Juan Carlos Arreola López
# ========================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.env"

echo "========================================================"
echo "  LANZANDO LABORATORIO QEMU (ARCH SERVER + WIN10 CLIENT)"
echo "========================================================"

# Verificar si se dispone de emulador de terminal gráfico
LAUNCHER=""
if command -v gnome-terminal >/dev/null 2>&1; then
    LAUNCHER="gnome-terminal"
elif command -v xfce4-terminal >/dev/null 2>&1; then
    LAUNCHER="xfce4-terminal"
elif command -v konsole >/dev/null 2>&1; then
    LAUNCHER="konsole"
elif command -v alacritty >/dev/null 2>&1; then
    LAUNCHER="alacritty"
elif command -v xterm >/dev/null 2>&1; then
    LAUNCHER="xterm"
fi

if [ -n "$LAUNCHER" ] && [ -n "${DISPLAY}" ]; then
    echo "[+] Detectado emulador de terminal gráfico: ${LAUNCHER}"
    echo "[+] Iniciando Servidor Arch Linux en ventana independiente..."
    case "$LAUNCHER" in
        gnome-terminal)
            gnome-terminal --title="UNISITE - Servidor Arch Linux" -- bash -c "${SCRIPT_DIR}/start_arch.sh; exec bash"
            sleep 2
            echo "[+] Iniciando Cliente Windows 10 en ventana independiente..."
            gnome-terminal --title="UNISITE - Cliente Windows 10" -- bash -c "${SCRIPT_DIR}/start_win10.sh; exec bash"
            ;;
        xfce4-terminal)
            xfce4-terminal --title="UNISITE - Servidor Arch Linux" -e "bash -c '${SCRIPT_DIR}/start_arch.sh; exec bash'"
            sleep 2
            echo "[+] Iniciando Cliente Windows 10 en ventana independiente..."
            xfce4-terminal --title="UNISITE - Cliente Windows 10" -e "bash -c '${SCRIPT_DIR}/start_win10.sh; exec bash'"
            ;;
        xterm)
            xterm -title "UNISITE - Servidor Arch Linux" -e "${SCRIPT_DIR}/start_arch.sh" &
            sleep 2
            echo "[+] Iniciando Cliente Windows 10 en ventana independiente..."
            xterm -title "UNISITE - Cliente Windows 10" -e "${SCRIPT_DIR}/start_win10.sh" &
            ;;
        *)
            "${SCRIPT_DIR}/start_arch.sh" > "${SCRIPT_DIR}/logs/arch.log" 2>&1 &
            sleep 2
            "${SCRIPT_DIR}/start_win10.sh" > "${SCRIPT_DIR}/logs/win10.log" 2>&1 &
            ;;
    esac
else
    echo "[+] Ejecutando máquinas virtuales en segundo plano con logs en ${SCRIPT_DIR}/logs/ ..."
    nohup "${SCRIPT_DIR}/start_arch.sh" > "${SCRIPT_DIR}/logs/arch.log" 2>&1 &
    ARCH_PID=$!
    echo "[+] Servidor Arch Linux iniciado con PID: ${ARCH_PID}"
    sleep 3
    nohup "${SCRIPT_DIR}/start_win10.sh" > "${SCRIPT_DIR}/logs/win10.log" 2>&1 &
    WIN_PID=$!
    echo "[+] Cliente Windows 10 iniciado con PID: ${WIN_PID}"
fi

echo ""
echo "========================================================"
echo "  ESTADO Y CONEXIÓN A LAS MÁQUINAS VIRTUALES"
echo "========================================================"
echo "  1. Servidor Arch Linux:"
echo "     - Consola VNC (si aplica): vnc://localhost:5901"
echo "     - SSH Remoto: ssh adminlab@localhost -p ${ARCH_SSH_PORT}"
echo "     - Web HTTP:   http://localhost:${ARCH_HTTP_PORT}"
echo ""
echo "  2. Cliente Windows 10:"
echo "     - Consola VNC (si aplica): vnc://localhost:5902"
echo "     - RDP Remoto: localhost:${WIN_RDP_PORT}"
echo ""
echo "  3. Red Interna entre ambas VMs: Multicast ${VNET_MULTICAST}"
echo "========================================================"
