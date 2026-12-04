# Guía rápida del bot de dominó

## Encender

1. En su laptop, conéctese a la **VPN** de la facultad (Sophos Connect) con su cuenta.
2. Abra **Conexión a Escritorio remoto** y entre a la PC de la facultad con su misma cuenta.
3. Doble clic en **Bot de domino**, en el escritorio. Aparecen una ventana negra y la pantalla del bot en el navegador.
4. Pegue la dirección del torneo, escriba cuántos jugadores, pulse **ACEPTAR** y después **START TOURNAMENT**.
   Los jugadores ya deben estar inscritos en el torneo.

Los jugadores no abren ventanas. Su avance se ve en la pantalla del bot.

## Mientras juega

| Si usted... | El bot... |
|---|---|
| Cierra el escritorio remoto con la **X**, o se corta el internet o la VPN | **sigue jugando** |
| Apaga su laptop | **sigue jugando** |
| Cierra la pestaña del navegador | **sigue jugando** |
| Elige **Cerrar sesión** en Windows | **se apaga** |
| Cierra la ventana negra | **se apaga** |
| Reinicia o apaga la PC de la facultad | **se apaga** |

Para volver a verlo: entre otra vez al escritorio remoto y abra **Bot de domino**. Si sigue encendido, solo se abre su
pantalla; no se inicia otro.

## Apagar

1. Pulse **STOP** en la pantalla del bot (o **CLOSE BROWSERS** si el torneo ya terminó).
2. Cierre la ventana negra.
3. Ahora sí puede usar **Cerrar sesión**.

## Actualizar

Con el bot apagado, doble clic en `actualizar.bat`, dentro de `C:\domino-bot`.

## Si algo sale mal

- **Un jugador dice Error:** el motivo aparece junto a su nombre. Los demás siguen jugando.
- **La PC se reinició:** encienda el bot otra vez y pulse **START TOURNAMENT**.
- **Windows avisa que hay otro usuario conectado:** alguien está usando la PC. Espere a que termine antes de continuar.
- **No arranca:** mande una foto de la ventana negra y los archivos de `C:\domino-bot\logs`.
