# Instalar el bot en una PC Windows compartida

Queda en `C:\domino-bot` y funciona con cualquier usuario de Windows de esa PC.

## Una sola vez (con una cuenta administradora)

1. Abre **Terminal como administrador** e instala Git y Node para todos los usuarios:

   ```bat
   winget install --id Git.Git -e --scope machine
   winget install --id OpenJS.NodeJS.LTS -e --scope machine
   ```

   Si `winget` está bloqueado, usa los instaladores de git-scm.com y nodejs.org (el `.msi`, que instala para todos).

2. **Cierra la terminal y abre otra**, también como administrador:

   ```bat
   git clone https://github.com/EduardoMatos05/domino-tournament-bot.git C:\domino-bot
   C:\domino-bot\instalar.bat
   ```

   `instalar.bat` da permisos a los usuarios de la PC, autoriza la carpeta en Git, deja un acceso directo en el
   escritorio de todos e instala las dependencias y Chromium **dentro de `C:\domino-bot`** (unos 600 MB).

3. Evita que la PC se suspenda mientras está conectada a la corriente:

   ```bat
   powercfg /change standby-timeout-ac 0
   powercfg /change hibernate-timeout-ac 0
   ```

4. Escritorio remoto: debe estar activado y la cuenta que se va a conectar debe pertenecer al grupo local
   "Usuarios de escritorio remoto". En una PC en dominio puede que esto lo tenga que hacer TI.

No hay `.env` que copiar: es opcional y no lleva credenciales.

## Archivos

| Archivo | Para qué |
|---|---|
| `iniciar-bot.bat` | Uso normal: jugadores sin ventana. Si ya está encendido, solo abre su pantalla |
| `iniciar-con-ventanas.bat` | Para mirar las partidas (no cerrar ni minimizar el escritorio remoto) |
| `actualizar.bat` | `git pull` y, si hace falta, reinstala dependencias |
| `probar.bat` | Comprueba que funciona con el usuario actual |
| `instalar.bat` | Instalación; se puede repetir sin problema |

Un `git pull` a mano también sirve: `iniciar-bot.bat` reinstala solo si cambiaron las dependencias.
No ejecutes `npm install` a mano: pondría Chromium en el perfil de tu usuario.

## Opcional: encender al arrancar la PC

En PowerShell como administrador, con la cuenta que usará el bot (debe haber iniciado sesión al menos una vez):

```powershell
powershell -ExecutionPolicy Bypass -File C:\domino-bot\windows\programar-inicio.ps1 -Usuario DOMINIO\usuario
```

- Corre aunque nadie inicie sesión, y cerrar sesión no lo apaga.
- **Solo enciende el bot; no retoma el torneo.** Tras un reinicio hay que abrir su pantalla y pulsar START TOURNAMENT.
- Para apagarlo del todo: `schtasks /End /TN "Bot de domino"`. Para quitarlo: el mismo script con `-Quitar`.
- Si se crea pero no arranca, la cuenta necesita el derecho "Iniciar sesión como proceso por lotes" (TI).

## Prueba final (con la cuenta del profesor)

1. Cierra tu sesión en la PC. El profesor entra por VPN y escritorio remoto con su cuenta.
2. Doble clic en `C:\domino-bot\probar.bat`: debe terminar en **TODO BIEN**. Anota los límites de sesión que muestre.
3. Doble clic en **Bot de domino**: se abre la pantalla del bot.
4. Torneo corto de prueba con 4 cuentas: los 4 jugadores entran y hacen jugadas.
5. Con el torneo en curso, cierra el escritorio remoto con la X, espera 15 minutos y vuelve a entrar: el log de la
   pantalla debe tener jugadas hechas durante esos 15 minutos.
6. Pulsa STOP y cierra la ventana negra. Doble clic en `actualizar.bat`: no debe dar error de permisos.

## Si falla

| Síntoma | Causa probable |
|---|---|
| "Esta aplicación está bloqueada por el administrador" | La facultad no deja ejecutar programas desde `C:\domino-bot`: pedir excepción a TI |
| La instalación no descarga | La red bloquea `registry.npmjs.org` o `cdn.playwright.dev` |
| `Login failed` o los jugadores no pasan del portal | La red bloquea el dominio del torneo o los WebSockets (puerto 443) |
| La carpeta desaparece al reiniciar | La PC se restaura sola (Deep Freeze o similar): pedir a TI que excluya la carpeta |
| El bot se apagó solo | Límite de sesión desconectada, suspensión o reinicio por Windows Update |

## Seguridad

Cualquiera que inicie sesión en la PC puede modificar la carpeta: no ejecutes `iniciar-bot.bat` como administrador.
"Recordar cuentas" guarda las contraseñas en texto plano en `config\settings.local.json`; ahí, solo cuentas de prueba.
La pantalla del bot solo responde dentro de la PC (`127.0.0.1:4173`), pero otro usuario con sesión abierta en ella
también puede abrirla.
