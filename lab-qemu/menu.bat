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
echo   [3] Ver Puertos y Como Conectarte desde tu Windows
echo   [4] Instrucciones para descargar QEMU Portable Windows
echo   [0] Salir
echo.
echo ========================================================================
set /p op="  Selecciona una opcion [0-4]: "

if "%op%"=="1" (
    call "%~dp0start_arch.bat"
    goto MENU
)
if "%op%"=="2" (
    call "%~dp0start_arch.bat" --install
    goto MENU
)
if "%op%"=="3" (
    cls
    echo ========================================================================
    echo   COMO CONECTARTE AL SERVIDOR ARCH LINUX DESDE TU WINDOWS ANFITRION
    echo ========================================================================
    echo.
    echo   Al iniciar el servidor en QEMU, los puertos se redirigen a tu PC:
    echo.
    echo   1. Servicio Web (Apache):
    echo      Abre Google Chrome o Edge y entra a:
    echo      http://localhost:8080   o   https://localhost:8443
    echo.
    echo   2. Servicio FTP Seguro:
    echo      Abre FileZilla o el Explorador de Windows:
    echo      Servidor: localhost  ^|  Puerto: 2121  ^|  Usuario: ftpuser1
    echo.
    echo   3. Servicio Samba (Carpetas Compartidas):
    echo      Presiona Windows + R y escribe:
    echo      \\localhost:4445
    echo.
    echo   4. Administracion SSH:
    echo      Desde PowerShell o CMD escribe:
    echo      ssh adminlab@localhost -p 2222
    echo.
    echo ========================================================================
    pause
    goto MENU
)
if "%op%"=="4" (
    cls
    echo ========================================================================
    echo   COMO INCLUIR QEMU PORTABLE EN ESTA MEMORIA USB
    echo ========================================================================
    echo.
    echo   Para que la USB no necesite instalar nada en las PCs del laboratorio:
    echo   1. Descarga el paquete ZIP portable de QEMU para Windows desde:
    echo      https://qemu.weilnetz.de/w64/
    echo   2. Descomprime los archivos dentro de la carpeta:
    echo      lab-qemu\qemu-win\
    echo   3. Listo! El archivo menu.bat detectara automaticamente los ejecutables.
    echo.
    echo ========================================================================
    pause
    goto MENU
)
if "%op%"=="0" exit /b

goto MENU
