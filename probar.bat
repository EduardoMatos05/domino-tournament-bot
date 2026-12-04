@echo off
rem Comprueba que el bot funciona con el usuario que tiene la sesion abierta (unos 4 minutos).
setlocal
cd /d "%~dp0"
set "PLAYWRIGHT_BROWSERS_PATH=%~dp0.browsers"
echo Usuario:
whoami
echo Node:
node -v
if errorlevel 1 goto fallo
git --version

echo prueba>"logs\permiso.tmp"
if not exist "logs\permiso.tmp" goto sin_permiso
del "logs\permiso.tmp"
echo Escritura en la carpeta: OK

echo.
echo Limites de sesion de la facultad (en milisegundos; si no sale ninguno o es 0x0, no hay limite):
for %%K in (HKLM HKCU) do for %%V in (MaxDisconnectionTime MaxIdleTime MaxConnectionTime) do reg query "%%K\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v %%V 2>nul | findstr /c:"%%V"

echo.
echo Jugando contra un torneo simulado...
call npm test
if errorlevel 1 goto fallo
echo.
echo TODO BIEN: el bot funciona con este usuario.
pause
exit /b 0

:sin_permiso
echo Este usuario no puede escribir en la carpeta: ejecuta instalar.bat como administrador.
pause
exit /b 1

:fallo
echo.
echo ALGO FALLO: revisa los mensajes de arriba.
pause
exit /b 1
