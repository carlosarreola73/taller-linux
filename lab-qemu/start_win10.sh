#!/usr/bin/env bash
# ========================================================
# LANZADOR DE CLIENTE WINDOWS 10 EN QEMU/KVM
# UNISITE - Ingeniería en Sistemas Computacionales
# ING. Juan Carlos Arreola López
# ========================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.env"

echo "========================================================"
echo "  INICIANDO CLIENTE WINDOWS 10 (${WIN_VM_NAME})"
echo "========================================================"

# 1. Crear disco virtual QCOW2 si no existe
if [ ! -f "${WIN_DISK}" ]; then
    echo "[+] Creando disco virtual QCOW2 de ${WIN_DISK_SIZE} en: ${WIN_DISK}"
    qemu-img create -f qcow2 "${WIN_DISK}" "${WIN_DISK_SIZE}"
fi

# 2. Configuración de Firmware UEFI (OVMF)
UEFI_ARGS=()
if [ -n "${OVMF_CODE}" ]; then
    if [ ! -f "${WIN_NVRAM}" ] && [ -n "${OVMF_VARS_TEMPLATE}" ]; then
        echo "[+] Inicializando variables NVRAM UEFI para Windows en: ${WIN_NVRAM}"
        cp "${OVMF_VARS_TEMPLATE}" "${WIN_NVRAM}"
    fi

    if [ -f "${WIN_NVRAM}" ]; then
        UEFI_ARGS=(
            -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}"
            -drive "if=pflash,format=raw,file=${WIN_NVRAM}"
        )
    else
        UEFI_ARGS=(-bios "${OVMF_CODE}")
    fi
fi

# 3. Verificación de Imagen ISO de Windows y Drivers VirtIO
CDROM_ARGS=()
BOOT_ORDER="c"

if [ "$1" == "--install" ] || [ ! -s "${WIN_DISK}" ]; then
    if [ -f "${WIN_ISO}" ]; then
        echo "[+] Modo Instalación: Adjuntando ISO ${WIN_ISO}"
        CDROM_ARGS+=(-drive "file=${WIN_ISO},media=cdrom,index=2,file.locking=off")
        BOOT_ORDER="d"
    else
        echo "[!] ADVERTENCIA: No se encontró la imagen ISO en ${WIN_ISO}."
        echo "    Para instalar Windows 10, descargue la ISO oficial y colóquela en:"
        echo "    ${WIN_ISO}"
        echo "    Consulte: ${LAB_DIR}/iso/README_ISOS.md"
        read -p "¿Desea continuar e intentar arranque de disco de todos modos? (s/N): " resp
        if [[ ! "$resp" =~ ^[sS]$ ]]; then
            exit 1
        fi
    fi
elif [ -f "${WIN_ISO}" ]; then
    CDROM_ARGS+=(-drive "file=${WIN_ISO},media=cdrom,readonly=on,index=2,file.locking=off")
fi

# Adjuntar ISO de drivers VirtIO si está disponible
if [ -f "${WIN_VIRTIO_ISO}" ]; then
    echo "[+] Drivers VirtIO detectados: Adjuntando ${WIN_VIRTIO_ISO}"
    CDROM_ARGS+=(-drive "file=${WIN_VIRTIO_ISO},media=cdrom,readonly=on,index=3,file.locking=off")
fi

# 4. Configuración de Red
# NIC 1: Conexión NAT / Internet con redirección RDP al Host (33890 -> 3389)
# NIC 2: Red Privada Virtual Socket (conexión con Arch Linux)
NET_ARGS=(
    -netdev "user,id=win_wan,hostfwd=tcp::${WIN_RDP_PORT}-:3389"
    -device "e1000e,netdev=win_wan"
    -netdev "socket,id=win_lan,connect=${VNET_SOCKET_HOST}:${VNET_SOCKET_PORT}"
    -device "e1000e,netdev=win_lan,mac=${WIN_MAC_LAN}"
)

# 5. Configuración de Pantalla Gráfica
DISPLAY_ARGS=()
if [ -n "${DISPLAY}" ] || [ -n "${WAYLAND_DISPLAY}" ]; then
    DISPLAY_ARGS=(-display gtk -vnc 127.0.0.1:2 -vga qxl)
else
    echo "[+] Entorno sin display gráfico local detectado. Habilitando VNC en :2 (puerto 5902)"
    DISPLAY_ARGS=(-display none -vnc 127.0.0.1:2 -vga qxl)
fi

echo "[+] Redirección RDP al Host: localhost:${WIN_RDP_PORT}"
echo "[+] VNC al Host: localhost:5902"
echo "[+] Red Privada LAN con Servidor Arch: Socket ${VNET_SOCKET_HOST}:${VNET_SOCKET_PORT}"
echo "[+] IP recomendada para Windows en LAN privada: 192.168.100.20/24"
echo "========================================================"

exec qemu-system-x86_64 \
    -name "${WIN_VM_NAME}" \
    -machine type=q35,accel=kvm \
    -m "${WIN_RAM}" \
    -smp "${WIN_CPUS}" \
    ${KVM_OPT} \
    "${UEFI_ARGS[@]}" \
    -drive "file=${WIN_DISK},format=qcow2,if=ide,file.locking=off" \
    "${CDROM_ARGS[@]}" \
    -boot "order=${BOOT_ORDER},menu=on" \
    "${NET_ARGS[@]}" \
    "${DISPLAY_ARGS[@]}" \
    -device ich9-intel-hda -device hda-duplex \
    -usb -device usb-tablet
