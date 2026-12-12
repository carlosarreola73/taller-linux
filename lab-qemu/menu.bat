@echo off
REM ========================================================
REM MENU INTERACTIVO PARA WINDOWS (DESDE MEMORIA USB)
REM UNISITE - Ingenieria en Sistemas Computacionales
REM ING. Juan Carlos Arreola Lopez
REM ========================================================

setlocal enabledelayedexpansion
title UNISITE - Panel de Control Laboratorio QEMU (USB)

:MENU
cls
color 0B
echo ========================================================================
echo        UNIVERSIDAD UNISITE - INGENIERIA EN SISTEMAS COMPUTACIONALES
echo           LABORATORIO PORTABLE QEMU USB - TALLER DE SERVICIOS LINUX
echo                      ING. Juan Carlos Arreola Lopez
echo ========================================================================
echo.
echo   [1] Iniciar Servidor Arch Linux (Arranque Normal de Disco)
echo   [2] Iniciar Servidor Arch Linux (Modo Instalacion desde ISO)
echo   [3] Iniciar Cliente Windows 10  (Arranque Normal de Disco)
echo   [4] Iniciar Cliente Windows 10  (Modo Instalacion desde ISO)
echo   [5] Ver Puertos y Como Conectarte desde tu Windows
echo   [6] Instrucciones para descargar QEMU Portable Windows
echo   [0] Salir
echo.
echo ========================================================================
set /p op="  Selecciona una opcion [0-6]: "

if "%op%"=="1" (
    call "%~dp0start_arch.bat"
    goto MENU
)
if "%op%"=="2" (
    call "%~dp0start_arch.bat" --install
    goto MENU
)
if "%op%"=="3" (
    call "%~dp0start_win10.bat"
    goto MENU
)
if "%op%"=="4" (
    call "%~dp0start_win10.bat" --install
    goto MENU
)
if "%op%"=="5" (
    cls
    echo ========================================================================
    echo   COMO CONECTARTE DESDE TU WINDOWS ANFITRION
    echo ========================================================================
    echo.
    echo   Al iniciar las VMs en QEMU, los puertos se redirigen a tu PC:
    echo.
    echo   SERVIDOR ARCH LINUX:
    echo   1. Servicio Web (Apache):
    echo      http://localhost:8080   o   https://localhost:8443
    echo.
    echo   2. Servicio FTP Seguro:
    echo      Servidor: localhost  ^|  Puerto: 2121  ^|  Usuario: ftpuser1
    echo.
    echo   3. Servicio Samba (Carpetas Compartidas):
    echo      Presiona Windows + R y escribe:
    echo      \\localhost:4445
    echo.
    echo   4. Administracion SSH:
    echo      ssh adminlab@localhost -p 2222
    echo.
    echo   CLIENTE WINDOWS 10:
    echo   5. Escritorio Remoto (RDP, cuando este habilitado en la VM):
    echo      mstsc /v:localhost:33890
    echo.
    echo ========================================================================
    pause
    goto MENU
)
if "%op%"=="6" (
    cls
    echo ========================================================================
    echo   COMO INCLUIR QEMU PORTABLE EN ESTA MEMORIA USB
    echo ========================================================================
    echo.
    echo   Para que la USB no necesite instalar nada en las PCs del laboratorio:
    echo   1. Descarga QEMU para Windows desde:
    echo      https://qemu.weilnetz.de/w64/
    echo   2. Instala/extrae los archivos dentro de la carpeta:
    echo      lab-qemu\qemu-win\
    echo   3. Listo! El menu.bat detectara automaticamente los ejecutables.
    echo.
    echo   Archivos esperados:
    echo      lab-qemu\qemu-win\qemu-system-x86_64.exe
    echo      lab-qemu\qemu-win\qemu-img.exe
    echo.
    echo ========================================================================
    pause
    goto MENU
)
if "%op%"=="0" exit /b

goto MENU
