#!/usr/bin/env bash
# ========================================================
# DETENCIÓN DE MÁQUINAS VIRTUALES QEMU DEL LABORATORIO
# UNISITE - Ingeniería en Sistemas Computacionales
# ING. Juan Carlos Arreola López
# ========================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.env"

echo "========================================================"
echo "  DETENIENDO MÁQUINAS VIRTUALES DEL LABORATORIO"
echo "========================================================"

# Buscar procesos QEMU asociados a los nombres de las VMs
ARCH_PIDS=$(pgrep -f "${ARCH_VM_NAME}" || true)
WIN_PIDS=$(pgrep -f "${WIN_VM_NAME}" || true)

if [ -n "$ARCH_PIDS" ]; then
    echo "[+] Enviando señal de apagado al Servidor Arch Linux (PID: ${ARCH_PIDS})..."
    kill -15 ${ARCH_PIDS} 2>/dev/null || true
else
    echo "[-] Servidor Arch Linux no se encuentra en ejecución."
fi

if [ -n "$WIN_PIDS" ]; then
    echo "[+] Enviando señal de apagado al Cliente Windows 10 (PID: ${WIN_PIDS})..."
    kill -15 ${WIN_PIDS} 2>/dev/null || true
else
    echo "[-] Cliente Windows 10 no se encuentra en ejecución."
fi

# Esperar 4 segundos y verificar si siguen activos
sleep 3
ARCH_STILL=$(pgrep -f "${ARCH_VM_NAME}" || true)
WIN_STILL=$(pgrep -f "${WIN_VM_NAME}" || true)

if [ -n "$ARCH_STILL" ] || [ -n "$WIN_STILL" ]; then
    echo "[!] Algunos procesos no terminaron inmediatamente. ¿Forzar detención? (s/N): "
    read -t 5 resp || resp="n"
    if [[ "$resp" =~ ^[sS]$ ]]; then
        [ -n "$ARCH_STILL" ] && kill -9 ${ARCH_STILL} 2>/dev/null || true
        [ -n "$WIN_STILL" ] && kill -9 ${WIN_STILL} 2>/dev/null || true
        echo "[+] Procesos forzados a terminar."
    fi
fi

echo "========================================================"
echo "  DETENCIÓN FINALIZADA"
echo "========================================================"
