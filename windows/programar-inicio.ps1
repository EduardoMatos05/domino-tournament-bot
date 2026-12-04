#Requires -RunAsAdministrator
# Programador de tareas: enciende el bot al arrancar la PC, sin que nadie inicie sesion.
#   .\programar-inicio.ps1 -Usuario DOMINIO\usuario
#   .\programar-inicio.ps1 -Quitar
param(
	[string]$Usuario = "$env:USERDOMAIN\$env:USERNAME",
	[switch]$Quitar
)
$ErrorActionPreference = 'Stop'
$nombre = 'Bot de domino'

if ($Quitar) {
	Unregister-ScheduledTask -TaskName $nombre -Confirm:$false
	Write-Host "Tarea '$nombre' eliminada."
	exit
}

$carpeta = Split-Path $PSScriptRoot
$accion = New-ScheduledTaskAction -Execute (Join-Path $carpeta 'iniciar-bot.bat') -Argument 'tarea' -WorkingDirectory $carpeta
$disparador = New-ScheduledTaskTrigger -AtStartup
$disparador.Delay = 'PT1M'  # espera a que haya red
# S4U: corre sin sesion abierta y sin guardar la contrasena. Limited: sin permisos de administrador.
$cuenta = New-ScheduledTaskPrincipal -UserId $Usuario -LogonType S4U -RunLevel Limited
$opciones = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -AllowStartIfOnBatteries `
	-DontStopIfGoingOnBatteries -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName $nombre -Action $accion -Trigger $disparador -Principal $cuenta -Settings $opciones -Force | Out-Null
Write-Host "Tarea '$nombre' creada para $Usuario."
