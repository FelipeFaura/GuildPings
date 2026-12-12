# GuildPing

Addon para **WoW Forever** que permite configurar sonidos y alertas visuales para los mensajes de chat. La interfaz está disponible en español e inglés.

## Instalación

1. Copia la carpeta `GuildPing` a `Interface\AddOns\GuildPing` dentro de la instalación de WoW Forever. El archivo `GuildPing.toc` debe quedar directamente dentro de esa carpeta.
2. Activa el addon en la pantalla de selección de personajes y entra en el juego.
3. Abre sus ajustes con `/guildping` o desde **Opciones > AddOns > GuildPing**.

El valor `Interface` del TOC es provisional. Si el cliente marca el addon como desactualizado, comprueba la versión con `/dump (select(4, GetBuildInfo()))` y actualiza el TOC si es necesario.

## Configuración

Para cada tipo de chat puedes activar **Sonido** y **Parpadeo** por separado, elegir un sonido y escucharlo con **Probar**. También puedes seleccionar el canal de audio, ignorar tus propios mensajes para el sonido y establecer un intervalo mínimo entre sonidos de 0 a 60 segundos.

Por defecto, Hermandad y Oficiales tienen sonido y parpadeo activados; los demás tipos están desactivados. Se admiten Grupo, Banda, chat de instancia, Decir, Gritar, emotes, Susurro y los canales numerados del 1 al 20.

Los ajustes de los canales numerados se asocian al nombre del canal cuando está disponible, en vez de depender únicamente de su número. Cada jugador debe configurar sus propias alertas. Al actualizar desde una versión anterior, se copian inicialmente los ajustes del número correspondiente.

Las preferencias se guardan en `GuildPingDB`.

## Limitaciones

- El parpadeo requiere que el mensaje llegue a una pestaña no seleccionada; una ventana de chat visible no parpadea.
- **Ignorar mis mensajes** solo afecta al sonido. Si el juego restringe o no proporciona la identidad del emisor, el sonido puede reproducirse también para mensajes propios.
- Los efectos de Blizzard y de otros addons, así como la configuración de audio del juego, pueden afectar a las alertas.
- La integración con el chat depende de funciones internas de Blizzard y debe verificarse en el cliente de Forever.

## Empaquetado y publicación

Para crear un ZIP manual, comprime la carpeta `GuildPing` desde su directorio padre y comprueba que el archivo contiene `GuildPing\GuildPing.toc`.

El workflow de GitHub Actions utiliza `BigWigsMods/packager@v2` al publicar un tag que comienza por `v`. Para subir también a CurseForge, añade el ID del proyecto como `## X-Curse-Project-ID: ...` en el TOC y configura `CF_API_KEY` como secreto del repositorio.

```powershell
git tag -a v1.0.1 -m "GuildPing 1.0.1"
git push origin v1.0.1
```

Consulta la ejecución en la pestaña **Actions** y comprueba la release en GitHub y el archivo en CurseForge.
