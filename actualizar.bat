@echo off
rem Baja la ultima version. Todo va en un bloque para que el pull pueda cambiar este mismo archivo.
setlocal
cd /d "%~dp0"
(
	curl -s --noproxy "*" -m 3 "http://127.0.0.1:4173/" | findstr /c:"DOMINO TOURNAMENT BOT" >nul && (
		echo El bot esta encendido. Apagalo antes de actualizar.
		pause
		exit /b 1
	)
	git -c safe.directory=* pull --ff-only || (
		echo.
		echo No se pudo actualizar. Revisa el mensaje de arriba.
		pause
		exit /b 1
	)
	fc /b package-lock.json ".browsers\instalado.json" >nul 2>&1 || call "%~dp0instalar.bat" auto || (
		pause
		exit /b 1
	)
	echo.
	echo Bot actualizado.
	pause
	exit /b 0
)
