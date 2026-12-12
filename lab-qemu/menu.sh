#!/usr/bin/env bash
# ========================================================
# PANEL DE CONTROL DEL LABORATORIO PORTABLE QEMU
# UNISITE - Ingeniería en Sistemas Computacionales
# ING. Juan Carlos Arreola López
# ========================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.env"

# Colores de la Terminal (Inspirados en la paleta de Sistemas UNISITE)
BLUE="\033[1;34m"
CYAN="\033[1;36m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
RED="\033[1;31m"
RESET="\033[0m"
BOLD="\033[1m"

check_status() {
    ARCH_PIDS=$(pgrep -f "${ARCH_VM_NAME}" || true)
    WIN_PIDS=$(pgrep -f "${WIN_VM_NAME}" || true)

    if [ -n "$ARCH_PIDS" ]; then
        ARCH_STATUS="${GREEN}EN EJECUCIÓN (PID: ${ARCH_PIDS})${RESET}"
    else
        ARCH_STATUS="${RED}DETENIDO${RESET}"
    fi

    if [ -n "$WIN_PIDS" ]; then
        WIN_STATUS="${GREEN}EN EJECUCIÓN (PID: ${WIN_PIDS})${RESET}"
    else
        WIN_STATUS="${RED}DETENIDO${RESET}"
    fi
}

check_isos() {
    [ -f "${ARCH_ISO}" ] && ISO_ARCH_STATUS="${GREEN}PRESENTE${RESET}" || ISO_ARCH_STATUS="${YELLOW}PENDIENTE DE DESCARGA${RESET}"
    [ -f "${WIN_ISO}" ] && ISO_WIN_STATUS="${GREEN}PRESENTE${RESET}" || ISO_WIN_STATUS="${YELLOW}PENDIENTE DE DESCARGA${RESET}"
    [ -f "${WIN_VIRTIO_ISO}" ] && ISO_VIRTIO_STATUS="${GREEN}PRESENTE${RESET}" || ISO_VIRTIO_STATUS="${YELLOW}OPCIONAL${RESET}"
}

while true; do
    clear
    check_status
    check_isos
    echo -e "${CYAN}========================================================================${RESET}"
    echo -e "${BOLD}       UNIVERSIDAD UNISITE - INGENIERÍA EN SISTEMAS COMPUTACIONALES     ${RESET}"
    echo -e "${BLUE}          LABORATORIO PORTABLE QEMU / KVM - TALLER DE SERVICIOS LINUX    ${RESET}"
    echo -e "${BOLD}                     ING. Juan Carlos Arreola López                     ${RESET}"
    echo -e "${CYAN}========================================================================${RESET}"
    echo -e "  ESTADO ACTUAL DE MÁQUINAS VIRTUALES:"
    echo -e "    [*] Servidor Arch Linux (${ARCH_VM_NAME}):   ${ARCH_STATUS}"
    echo -e "    [*] Cliente Windows 10  (${WIN_VM_NAME}):  ${WIN_STATUS}"
    echo -e "------------------------------------------------------------------------"
    echo -e "  ESTADO DE IMÁGENES ISO (en ${LAB_DIR}/iso/):"
    echo -e "    [1] Arch Linux ISO (archlinux.iso):  ${ISO_ARCH_STATUS}"
    echo -e "    [2] Windows 10 ISO (win10.iso):      ${ISO_WIN_STATUS}"
    echo -e "    [3] VirtIO Drivers (virtio-win.iso): ${ISO_VIRTIO_STATUS}"
    echo -e "${CYAN}========================================================================${RESET}"
    echo -e "  ${BOLD}OPCIONES DE ARRANQUE Y ADMINISTRACIÓN:${RESET}"
    echo -e "    ${GREEN}[1]${RESET} Iniciar Servidor Arch Linux (Arranque de Disco)"
    echo -e "    ${GREEN}[2]${RESET} Iniciar Servidor Arch Linux (${YELLOW}Modo Instalación desde ISO${RESET})"
    echo -e "    ${GREEN}[3]${RESET} Iniciar Cliente Windows 10  (Arranque de Disco)"
    echo -e "    ${GREEN}[4]${RESET} Iniciar Cliente Windows 10  (${YELLOW}Modo Instalación desde ISO${RESET})"
    echo -e "    ${GREEN}[5]${RESET} Iniciar Ambas Máquinas Simultáneamente (Laboratorio Completo)"
    echo -e "    ${GREEN}[6]${RESET} Detener Todas las Máquinas Virtuales"
    echo -e "    ${GREEN}[7]${RESET} Ver Información de Red y Puertos Redirigidos"
    echo -e "    ${GREEN}[8]${RESET} Consultar Enlaces e Instrucciones de Descarga de ISOs"
    echo -e "    ${RED}[0]${RESET} Salir"
    echo -e "${CYAN}========================================================================${RESET}"
    read -p "  Seleccione una opción [0-8]: " opcion

    case $opcion in
        1)
            echo -e "\n${BLUE}[+] Iniciando Servidor Arch Linux...${RESET}"
            "${SCRIPT_DIR}/start_arch.sh"
            read -p "Presione [Enter] para continuar..."
            ;;
        2)
            echo -e "\n${YELLOW}[+] Iniciando Servidor Arch Linux en MODO INSTALACIÓN...${RESET}"
            "${SCRIPT_DIR}/start_arch.sh" --install
            read -p "Presione [Enter] para continuar..."
            ;;
        3)
            echo -e "\n${BLUE}[+] Iniciando Cliente Windows 10...${RESET}"
            "${SCRIPT_DIR}/start_win10.sh"
            read -p "Presione [Enter] para continuar..."
            ;;
        4)
            echo -e "\n${YELLOW}[+] Iniciando Cliente Windows 10 en MODO INSTALACIÓN...${RESET}"
            "${SCRIPT_DIR}/start_win10.sh" --install
            read -p "Presione [Enter] para continuar..."
            ;;
        5)
            echo -e "\n${BLUE}[+] Lanzando ambas máquinas virtuales...${RESET}"
            "${SCRIPT_DIR}/start_all.sh"
            read -p "Presione [Enter] para continuar..."
            ;;
        6)
            echo -e "\n${RED}[+] Deteniendo máquinas virtuales...${RESET}"
            "${SCRIPT_DIR}/stop_all.sh"
            read -p "Presione [Enter] para continuar..."
            ;;
        7)
            clear
            echo -e "${CYAN}========================================================================${RESET}"
            echo -e "${BOLD}       MAPA DE RED Y PUERTOS DEL LABORATORIO (PORTABLE QEMU)            ${RESET}"
            echo -e "${CYAN}========================================================================${RESET}"
            echo -e "  ${BOLD}1. RED PRIVADA VIRTUAL (Comunicación directa entre VMs):${RESET}"
            echo -e "     - Tecnología: Socket Multicast (${VNET_MULTICAST}) - 100% sin root"
            echo -e "     - Rango de Red sugerido: 192.168.100.0/24"
            echo -e "     - IP Servidor Arch Linux: 192.168.100.10/24"
            echo -e "     - IP Cliente Windows 10:  192.168.100.20/24"
            echo -e "     - En Windows 10, abra el navegador en: http://192.168.100.10"
            echo -e "     - En Windows 10, abra el Explorador en: \\\\192.168.100.10\\Publico_Unisite"
            echo ""
            echo -e "  ${BOLD}2. PUERTOS REDIRECCIONADOS AL EQUIPO HOST (Tu máquina física):${RESET}"
            echo -e "     - SSH Remoto:     ssh adminlab@localhost -p ${ARCH_SSH_PORT}"
            echo -e "     - Portal Web:     http://localhost:${ARCH_HTTP_PORT}"
            echo -e "     - Web Segura:     https://localhost:${ARCH_HTTPS_PORT}"
            echo -e "     - Servidor FTP:   ftp://localhost:${ARCH_FTP_PORT}"
            echo -e "     - Samba SMB:      smb://localhost:${ARCH_SMB_PORT}"
            echo -e "     - Windows RDP:    localhost:${WIN_RDP_PORT}"
            echo -e "${CYAN}========================================================================${RESET}"
            read -p "Presione [Enter] para volver al menú principal..."
            ;;
        8)
            clear
            cat "${LAB_DIR}/iso/README_ISOS.md"
            echo ""
            read -p "Presione [Enter] para volver al menú principal..."
            ;;
        0)
            echo -e "\n${GREEN}Saliendo del panel de control del laboratorio. ¡Éxito en la práctica!${RESET}\n"
            exit 0
            ;;
        *)
            echo -e "\n${RED}[!] Opción inválida.${RESET}"
            sleep 1
            ;;
    esac
done
