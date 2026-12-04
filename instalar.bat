@echo off
rem Prepara el bot en esta carpeta para cualquier usuario de Windows.
rem Ejecutar una vez como administrador. Con "auto" no hace pausas (lo usan los otros .bat).
setlocal
cd /d "%~dp0"
set "PLAYWRIGHT_BROWSERS_PATH=%~dp0.browsers"

where node >nul 2>&1
if errorlevel 1 goto sin_node
node -e "const [a,b]=process.versions.node.split('.').map(Number);process.exit(a>20||(a===20&&b>=12)?0:1)"
if errorlevel 1 goto sin_node

fltmc >nul 2>&1
if errorlevel 1 goto sin_admin

echo [1/3] Permisos de la carpeta para todos los usuarios...
icacls "%CD%" /grant "*S-1-5-32-545:(OI)(CI)M" /C /Q >nul
if errorlevel 1 echo       Aviso: no se pudieron cambiar todos los permisos.
set "RUTA=%CD:\=/%"
git config --system --get-all safe.directory 2>nul | findstr /i /x /c:"%RUTA%" >nul
if errorlevel 1 git config --system --add safe.directory "%RUTA%"
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut($env:PUBLIC+'\Desktop\Bot de domino.lnk');$s.TargetPath='%~dp0iniciar-bot.bat';$s.WorkingDirectory='%CD%';$s.Save()"
goto dependencias

:sin_admin
echo [1/3] Sin permisos de administrador: se omiten permisos, git y acceso directo.

:dependencias
echo [2/3] Instalando dependencias y Chromium dentro de esta carpeta...
call npm ci --no-audit --no-fund
if errorlevel 1 goto fallo

echo [3/3] Comprobando que Chromium abre...
node -e "import('playwright').then(async p=>{const b=await p.chromium.launch();await b.close()}).catch(e=>{console.error(e.message);process.exit(1)})"
if errorlevel 1 goto fallo

rem Marca de lo instalado: si un git pull cambia las dependencias, iniciar-bot.bat reinstala solo.
copy /y package-lock.json ".browsers\instalado.json" >nul
if errorlevel 1 goto fallo
echo.
echo Listo. Para usarlo: doble clic en iniciar-bot.bat
if /i not "%~1"=="auto" pause
exit /b 0

:sin_node
echo.
echo Falta Node.js 20.12 o superior, instalado para todos los usuarios.
echo Si lo acabas de instalar, cierra esta ventana y abre otra.
if /i not "%~1"=="auto" pause
exit /b 1

:fallo
echo.
echo La instalacion no termino. Revisa el mensaje de arriba.
if /i not "%~1"=="auto" pause
exit /b 1
