@echo off
REM ========================================================
REM LANZADOR WINDOWS (PORTABLE) - SERVIDOR ARCH LINUX
REM UNISITE - Ingenieria en Sistemas Computacionales
REM ING. Juan Carlos Arreola Lopez
REM ========================================================

setlocal enabledelayedexpansion
title UNISITE - Servidor Arch Linux (QEMU Windows)

set "LAB_DIR=%~dp0"
set "DISKS_DIR=%LAB_DIR%disks\"
set "ISO_DIR=%LAB_DIR%iso\"
set "ARCH_DISK=%DISKS_DIR%srv-arch.qcow2"
set "ARCH_ISO=%ISO_DIR%archlinux.iso"

REM Detectar binario de QEMU (en carpeta local o instalado en Windows)
if exist "%LAB_DIR%qemu-win\qemu-system-x86_64.exe" (
    set "QEMU_BIN=%LAB_DIR%qemu-win\qemu-system-x86_64.exe"
    set "QEMU_IMG=%LAB_DIR%qemu-win\qemu-img.exe"
) else (
    set "QEMU_BIN=qemu-system-x86_64.exe"
    set "QEMU_IMG=qemu-img.exe"
)

echo ========================================================
echo   INICIANDO SERVIDOR ARCH LINUX EN WINDOWS (QEMU)
echo ========================================================

REM 1. Crear disco si no existe
if not exist "%ARCH_DISK%" (
    echo [+] Creando disco virtual QCOW2 de 40GB en %ARCH_DISK%...
    "%QEMU_IMG%" create -f qcow2 "%ARCH_DISK%" 40G
)

REM 2. Comprobar aceleracion de Windows (WHPX o HAXM)
set "ACCEL_OPT=-accel whpx -accel tcg"

REM 3. Parametros de arranque e ISO
set "BOOT_ARGS=-boot order=c,menu=on"
if "%1"=="--install" (
    if exist "%ARCH_ISO%" (
        echo [+] Modo Instalacion: Adjuntando ISO %ARCH_ISO%
        set "CDROM_ARGS=-cdrom "%ARCH_ISO%""
        set "BOOT_ARGS=-boot order=d,menu=on"
    ) else (
        echo [!] ALERTA: No se encontro %ARCH_ISO%
        pause
    )
) else (
    if exist "%ARCH_ISO%" (
        set "CDROM_ARGS=-drive file="%ARCH_ISO%",media=cdrom,readonly=on"
    )
)

echo [+] Mapeo de Puertos hacia tu Windows:
echo     - SSH:   localhost:2222
echo     - Web:   http://localhost:8080 y https://localhost:8443
echo     - FTP:   ftp://localhost:2121
echo     - Samba: \\localhost:4445
echo ========================================================

"%QEMU_BIN%" -name "srv-arch-unisite" -m 2048 -smp 2 %ACCEL_OPT% ^
  -drive file="%ARCH_DISK%",format=qcow2,if=virtio ^
  %CDROM_ARGS% %BOOT_ARGS% ^
  -netdev user,id=net0,hostfwd=tcp::2222-:22,hostfwd=tcp::8080-:80,hostfwd=tcp::8443-:443,hostfwd=tcp::2121-:21,hostfwd=tcp::4445-:445 ^
  -device virtio-net-pci,netdev=net0 ^
  -display default -vga virtio -usb -device usb-tablet

pause
