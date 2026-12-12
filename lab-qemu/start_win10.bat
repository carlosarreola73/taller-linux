@echo off
REM ========================================================
REM LANZADOR WINDOWS (PORTABLE) - CLIENTE WINDOWS 10
REM UNISITE - Ingenieria en Sistemas Computacionales
REM ING. Juan Carlos Arreola Lopez
REM ========================================================

setlocal enabledelayedexpansion
title UNISITE - Cliente Windows 10 (QEMU Windows)

set "LAB_DIR=%~dp0"
set "DISKS_DIR=%LAB_DIR%disks\"
set "ISO_DIR=%LAB_DIR%iso\"
set "NVRAM_DIR=%LAB_DIR%nvram\"
set "WIN_DISK=%DISKS_DIR%client-win10.qcow2"
set "WIN_ISO=%ISO_DIR%windows10.iso"
set "WIN_ISO_ALT=%ISO_DIR%win10.iso"
set "VIRTIO_ISO=%ISO_DIR%virtio-win.iso"
set "WIN_NVRAM=%NVRAM_DIR%win10_VARS.fd"

REM Detectar binario de QEMU (en carpeta local o instalado en Windows)
if exist "%LAB_DIR%qemu-win\qemu-system-x86_64.exe" (
    set "QEMU_BIN=%LAB_DIR%qemu-win\qemu-system-x86_64.exe"
    set "QEMU_IMG=%LAB_DIR%qemu-win\qemu-img.exe"
    set "OVMF_CODE=%LAB_DIR%qemu-win\share\edk2-x86_64-code.fd"
) else (
    set "QEMU_BIN=qemu-system-x86_64.exe"
    set "QEMU_IMG=qemu-img.exe"
    set "OVMF_CODE="
)

REM Resolver nombre de ISO (windows10.iso o win10.iso)
if not exist "%WIN_ISO%" (
    if exist "%WIN_ISO_ALT%" set "WIN_ISO=%WIN_ISO_ALT%"
)

echo ========================================================
echo   INICIANDO CLIENTE WINDOWS 10 EN WINDOWS (QEMU)
echo ========================================================

REM 1. Crear disco virtual QCOW2 si no existe (60G)
if not exist "%WIN_DISK%" (
    echo [+] Creando disco virtual QCOW2 de 60G en %WIN_DISK%...
    "%QEMU_IMG%" create -f qcow2 "%WIN_DISK%" 60G
)

REM 2. Firmware: arranque BIOS/SeaBIOS por defecto (compatible con el instalador de Win10).
REM    (El paquete QEMU portable no incluye plantilla NVRAM x86_64 separada para UEFI.)
set "UEFI_ARGS="

REM 3. ISO de instalacion y drivers VirtIO
set "CDROM_ARGS="
set "BOOT_ARGS=-boot order=c,menu=on"
if "%1"=="--install" (
    if exist "%WIN_ISO%" (
        echo [+] Modo Instalacion: Adjuntando ISO %WIN_ISO%
        set "CDROM_ARGS=-drive file=%WIN_ISO%,media=cdrom,index=2 -drive file=%VIRTIO_ISO%,media=cdrom,index=3"
        set "BOOT_ARGS=-boot order=d,menu=on"
    ) else (
        echo [!] ALERTA: No se encontro la ISO de Windows en %ISO_DIR%
        echo     Nombres esperados: windows10.iso o win10.iso
        pause
        exit /b 1
    )
) else (
    if exist "%WIN_ISO%" (
        set "CDROM_ARGS=-drive file=%WIN_ISO%,media=cdrom,readonly=on,index=2"
    )
    if exist "%VIRTIO_ISO%" (
        set "CDROM_ARGS=%CDROM_ARGS% -drive file=%VIRTIO_ISO%,media=cdrom,readonly=on,index=3"
    )
)

REM 4. Aceleracion (WHPX si disponible, si no TCG). Sin hypervisor sera LENTO.
set "ACCEL_OPT=-accel whpx -accel tcg"

echo [+] RAM: 4096 MB  ^|  CPUs: 2
echo [+] RDP (cuando Windows lo habilite): localhost:33890
echo [+] Red: NAT (user) con forward RDP 33890 -^> 3389
echo [+] NOTA: Sin WHPX/Hyper-V activo el rendimiento sera lento (TCG).
echo ========================================================

"%QEMU_BIN%" -name "client-win10-unisite" -machine type=q35 %ACCEL_OPT% ^
  -m 4096 -smp 2 ^
  %UEFI_ARGS% ^
  -drive file="%WIN_DISK%",format=qcow2,if=ide ^
  %CDROM_ARGS% %BOOT_ARGS% ^
  -netdev user,id=net0,hostfwd=tcp::33890-:3389 ^
  -device e1000e,netdev=net0 ^
  -display default -vga std ^
  -usb -device usb-tablet

pause
