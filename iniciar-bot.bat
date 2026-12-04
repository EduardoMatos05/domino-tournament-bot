@echo off
rem Arranca el bot y abre su pantalla en el navegador.
rem   iniciar-bot.bat            jugadores sin ventana (sigue aunque se cierre el escritorio remoto)
rem   iniciar-bot.bat ventanas   un Chromium visible por jugador
rem   iniciar-bot.bat tarea      para el Programador de tareas: no abre nada ni hace pausas
setlocal
title Bot de domino - NO CERRAR MIENTRAS JUEGA
cd /d "%~dp0"
set "PLAYWRIGHT_BROWSERS_PATH=%~dp0.browsers"
set "BOT_HEADLESS=1"
if /i "%~1"=="ventanas" set "BOT_HEADLESS=0"
if /i "%~1"=="tarea" set "BOT_NO_OPEN=1"

set "PUERTO=4173"
if exist .env for /f "tokens=2 delims==" %%P in ('findstr /b /c:"BOT_UI_PORT=" .env') do set "PUERTO=%%P"

curl -s --noproxy "*" -m 3 "http://127.0.0.1:%PUERTO%/" | findstr /c:"DOMINO TOURNAMENT BOT" >nul
if not errorlevel 1 goto ya_abierto

if not exist "node_modules\playwright\package.json" goto instalar
fc /b package-lock.json ".browsers\instalado.json" >nul 2>&1
if errorlevel 1 goto instalar
goto arrancar

:instalar
echo Preparando el bot (solo la primera vez o despues de una actualizacion)...
call "%~dp0instalar.bat" auto
if errorlevel 1 goto fallo

:arrancar
echo.
echo  BOT ENCENDIDO   http://127.0.0.1:%PUERTO%
echo.
echo  - Puedes cerrar el escritorio remoto con la X: el bot sigue jugando.
echo  - NO cierres esta ventana y NO uses "Cerrar sesion" mientras juega.
echo  - Para apagarlo: STOP en la pantalla del bot y luego cierra esta ventana.
echo.
rem La salida no va a la consola: un clic en la ventana negra la congelaria junto con el bot.
rem El detalle de cada torneo queda en logs\ y en la pantalla del bot.
if not exist logs mkdir logs
node src\main.js >nul 2>"logs\consola.log"
if errorlevel 1 goto error_bot
exit /b 0

:error_bot
type "logs\consola.log"

:fallo
echo.
echo El bot no pudo arrancar o se cerro con un error.
if /i not "%~1"=="tarea" pause
exit /b 1

:ya_abierto
if /i "%~1"=="tarea" exit /b 0
echo El bot ya esta encendido en esta PC: se abre su pantalla.
start "" "http://127.0.0.1:%PUERTO%/"
exit /b 0
