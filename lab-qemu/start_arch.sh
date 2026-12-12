#!/usr/bin/env bash
# ========================================================
# LANZADOR DE SERVIDOR ARCH LINUX EN QEMU/KVM
# UNISITE - Ingeniería en Sistemas Computacionales
# ING. Juan Carlos Arreola López
# ========================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.env"

echo "========================================================"
echo "  INICIANDO SERVIDOR ARCH LINUX (${ARCH_VM_NAME})"
echo "========================================================"

# 1. Crear disco virtual QCOW2 si no existe
if [ ! -f "${ARCH_DISK}" ]; then
    echo "[+] Creando disco virtual QCOW2 de ${ARCH_DISK_SIZE} en: ${ARCH_DISK}"
    qemu-img create -f qcow2 "${ARCH_DISK}" "${ARCH_DISK_SIZE}"
fi

# 2. Configuración de Firmware UEFI (OVMF)
UEFI_ARGS=()
if [ -n "${OVMF_CODE}" ]; then
    if [ ! -f "${ARCH_NVRAM}" ] && [ -n "${OVMF_VARS_TEMPLATE}" ]; then
        echo "[+] Inicializando variables NVRAM UEFI en: ${ARCH_NVRAM}"
        cp "${OVMF_VARS_TEMPLATE}" "${ARCH_NVRAM}"
    fi

    if [ -f "${ARCH_NVRAM}" ]; then
        UEFI_ARGS=(
            -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}"
            -drive "if=pflash,format=raw,file=${ARCH_NVRAM}"
        )
    else
        UEFI_ARGS=(-bios "${OVMF_CODE}")
    fi
fi

# 3. Verificación de Imagen ISO
CDROM_ARGS=()
BOOT_ORDER="c"
if [ "$1" == "--install" ] || [ ! -s "${ARCH_DISK}" ]; then
    if [ -f "${ARCH_ISO}" ]; then
        echo "[+] Modo Instalación: Adjuntando ISO ${ARCH_ISO}"
        CDROM_ARGS=(-cdrom "${ARCH_ISO}")
        BOOT_ORDER="d"
    else
        echo "[!] ADVERTENCIA: No se encontró la imagen ISO en ${ARCH_ISO}."
        echo "    Para instalar Arch Linux por primera vez, descargue la ISO y colóquela en:"
        echo "    ${ARCH_ISO}"
        echo "    Consulte: ${LAB_DIR}/iso/README_ISOS.md"
        read -p "¿Desea continuar e intentar arranque de disco de todos modos? (s/N): " resp
        if [[ ! "$resp" =~ ^[sS]$ ]]; then
            exit 1
        fi
    fi
elif [ -f "${ARCH_ISO}" ]; then
    # ISO presente disponible en menú de arranque
    CDROM_ARGS=(-drive "file=${ARCH_ISO},media=cdrom,readonly=on,file.locking=off")
fi

# 4. Configuración de Red
# NIC 1: Conexión NAT / Internet con redirección de puertos al Host
#   - SSH:   localhost:2222 -> VM:22
#   - HTTP:  localhost:8080 -> VM:80
#   - HTTPS: localhost:8443 -> VM:443
#   - FTP:   localhost:2121 -> VM:21
#   - SMB:   localhost:4445 -> VM:445
# NIC 2: Red Privada Virtual Socket (comunicación directa con Windows 10)
NET_ARGS=(
    -netdev "user,id=net_wan,hostfwd=tcp::${ARCH_SSH_PORT}-:22,hostfwd=tcp::${ARCH_HTTP_PORT}-:80,hostfwd=tcp::${ARCH_HTTPS_PORT}-:443,hostfwd=tcp::${ARCH_FTP_PORT}-:21,hostfwd=tcp::${ARCH_SMB_PORT}-:445"
    -device "virtio-net-pci,netdev=net_wan"
    -netdev "socket,id=net_lan,listen=${VNET_SOCKET_HOST}:${VNET_SOCKET_PORT}"
    -device "virtio-net-pci,netdev=net_lan,mac=${ARCH_MAC_LAN}"
)

# 5. Configuración de Pantalla Gráfica
DISPLAY_ARGS=()
if [ -n "${DISPLAY}" ] || [ -n "${WAYLAND_DISPLAY}" ]; then
    DISPLAY_ARGS=(-display gtk -vnc 127.0.0.1:1 -vga virtio)
else
    echo "[+] Entorno sin display gráfico local detectado. Habilitando VNC en :1 (puerto 5901)"
    DISPLAY_ARGS=(-display none -vnc 127.0.0.1:1 -vga virtio)
fi

echo "[+] Puertos Redireccionados al Host:"
echo "    - SSH:   ssh adminlab@localhost -p ${ARCH_SSH_PORT}"
echo "    - HTTP:  http://localhost:${ARCH_HTTP_PORT}"
echo "    - HTTPS: https://localhost:${ARCH_HTTPS_PORT}"
echo "    - FTP:   ftp://localhost:${ARCH_FTP_PORT}"
echo "    - SMB:   smb://localhost:${ARCH_SMB_PORT}"
echo "    - VNC:   vnc://127.0.0.1:5901"
echo "[+] Red Privada LAN con Windows 10: Socket ${VNET_SOCKET_HOST}:${VNET_SOCKET_PORT}"
echo "[+] IP recomendada para Arch en LAN privada: 192.168.100.10/24"
echo "========================================================"

exec qemu-system-x86_64 \
    -name "${ARCH_VM_NAME}" \
    -m "${ARCH_RAM}" \
    -smp "${ARCH_CPUS}" \
    ${KVM_OPT} \
    "${UEFI_ARGS[@]}" \
    -drive "file=${ARCH_DISK},format=qcow2,if=virtio,file.locking=off" \
    "${CDROM_ARGS[@]}" \
    -boot "order=${BOOT_ORDER},menu=on" \
    "${NET_ARGS[@]}" \
    "${DISPLAY_ARGS[@]}" \
    -usb -device usb-tablet
