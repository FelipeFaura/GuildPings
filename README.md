# GuildPing

Addon para WoW Forever (API moderna) que configura sonidos y parpadeo de las pestañas de chat. La interfaz aparece en español en clientes `esES` y `esMX`, y en inglés en los demás.

## Instalación

1. Copia la carpeta `GuildPing` completa a `Interface\AddOns\GuildPing` dentro de la instalación de WoW Forever.
2. Ejecuta `/dump (select(4, GetBuildInfo()))` en el juego y sustituye, si es necesario, el valor provisional `16001` de `## Interface` en `GuildPing.toc` por el resultado. Reinicia el cliente si modificas el TOC.
3. Activa GuildPing en la lista de addons y escribe `/reload`.

## Uso

Abre **Opciones > AddOns > GuildPing** o escribe `/guildping`. Elige por tipo de chat si quieres sonido y parpadeo, selecciona un sonido del juego y usa **Probar** para escucharlo. Los sonidos no disponibles en ese cliente se omiten; si el sonido guardado deja de existir, selecciona otro. La prueba no consume el intervalo antispam.

Por defecto, Hermandad y Oficiales tienen sonido y parpadeo; los demás tipos están desactivados. Se admiten Grupo y su líder, Banda y su líder, aviso de banda, chat de instancia y su líder, Decir, Gritar, emotes, Susurro y canales numerados del 1 al 20. Los canales numerados se asocian al nombre base que entrega `CHAT_MSG_CHANNEL`, por lo que la configuración de una comunidad sigue funcionando aunque el cliente la asigne a otro número. El intervalo mínimo es global (1 s por defecto, entre 0 y 60); se guarda al pulsar Intro o salir del campo. El canal de audio predeterminado es `Master`.

Las opciones se guardan en `GuildPingDB` cuando el cliente permite guardar SavedVariables. Si faltan o la beta no las conserva, se regeneran los valores predeterminados.

## Limitaciones importantes

- El código de interfaz de Forever consultado utiliza `ChatTypeInfo[tipo].flashTab`, pero solo ejecuta el parpadeo integrado para susurros. GuildPing ajusta ese campo y `flashTabOnGeneral`, y amplía mediante un hook el comportamiento a los demás tipos en ventanas de chat ocultas. Esto afecta globalmente a las ventanas y puede interactuar con otros addons; depende de las funciones internas de Blizzard y **debe comprobarse en el cliente real**. Una ventana visible no parpadea; debe recibir ese tipo de mensaje y estar en una pestaña no seleccionada. No se altera ni consulta el contenido del mensaje.
- **Ignorar mis mensajes solo se aplica al sonido**. Se compara el GUID del emisor de forma protegida; si está ausente o restringido, no se puede identificar al emisor y el sonido puede reproducirse también para mensajes propios. El parpadeo depende del tratamiento de Blizzard y no puede aplicar ese filtro.
- Blizzard puede reproducir sonidos propios (por ejemplo, para susurros) o aplicar otros efectos, independientemente de GuildPing. La configuración de audio del juego puede silenciar los sonidos.
- Los cambios de API, los valores secretos o el orden de carga de otros addons pueden afectar al funcionamiento. No se ha certificado el addon dentro del cliente.
- Las preferencias de una comunidad nueva se inicializan desactivadas. Activa sonido o parpadeo una vez desde Opciones > AddOns > GuildPing; a partir de entonces se conservarán aunque cambie su número local.

## Pruebas dentro del juego

1. Instala y ejecuta `/reload`; abre `/guildping` y comprueba los valores iniciales.
2. Usa **Probar** en varios sonidos y cambia el canal de audio. Activa sonido en un tipo desactivado; recibe mensajes de otro jugador y verifica el intervalo mínimo, también entre dos tipos distintos.
3. Con «Ignorar mis mensajes» activo y luego desactivado, envía mensajes propios y comprueba el sonido. Repite en combate o encuentro: si el GUID está restringido, se aplica la limitación indicada.
4. Crea una pestaña de chat no seleccionada que reciba Hermandad u Oficiales. Recibe mensajes y activa/desactiva **Parpadeo**; repite con un canal numerado y un susurro. Comprueba también que una pestaña visible no parpadea.
5. Cambia opciones, ejecuta `/reload` y comprueba la persistencia si el cliente la admite. En una beta sin persistencia deben reaparecer los valores por defecto.

## Empaquetado y publicación

Para un ZIP local sin herramientas adicionales, comprime la carpeta `GuildPing` desde su directorio padre, manteniendo `GuildPing\GuildPing.toc` dentro del archivo. Comprueba antes el valor de `Interface`.

Para publicar mediante GitHub Actions:

1. En GitHub, crea o abre el repositorio y sube la rama `main`:

   ```powershell
   git init
   git branch -M main
   git remote add origin https://github.com/FelipeFaura/GuildPings.git
   git add .
   git commit -m "Initial GuildPing release"
   git push -u origin main
   ```

2. Crea el proyecto de World of Warcraft en CurseForge, selecciona la versión `1.60.1`/Forever y añade al TOC el ID real del proyecto:

   ```toc
   ## X-Curse-Project-ID: ID_DEL_PROYECTO
   ```

3. En **Settings > Secrets and variables > Actions**, crea el secreto `CF_API_KEY`. El permiso `GITHUB_TOKEN` ya se concede en el workflow.
4. Comprueba el valor `Interface` del cliente Forever y crea una release con un tag `vX.Y.Z`:

   ```powershell
   git tag -a v1.0.0 -m "GuildPing 1.0.0"
   git push origin v1.0.0
   ```

El workflow usa `BigWigsMods/packager@v2`, crea la release de GitHub y publica el archivo en CurseForge. Los tags que no empiecen por `v` no disparan el workflow. La primera subida puede quedar pendiente de moderación en CurseForge.

El repositorio remoto actual está vacío; por eso el primer `git push` debe hacerse antes de probar una release automática.

El cliente Forever mantiene un único `GENERAL_CHAT_DOCK`. Al sacar una pestaña, `FCF_UnDockFrame` la convierte en una ventana flotante y el arrastre solo comprueba si vuelve a entrar en ese dock principal mediante `FCF_DockFrame`. No existe un dock secundario asociado a cada ventana flotante, por lo que soltar una pestaña sobre otra ventana flotante no crea un grupo nuevo. Hacerlo requeriría mantener docks propios, interceptar el arrastre, reanclar frames y guardar/restaurar esa estructura; queda fuera del alcance actual porque depende de funciones internas de Blizzard.

## Referencias de API

- [Cambios de API de Forever 1.60.1](https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes)
- [Código de ChatFrameUtil de Forever](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ChatFrameBase/Shared/ChatFrameUtil.lua) y [ChatFrameOverrides](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ChatFrameBase/Mainline/ChatFrameOverrides.lua)
- [Settings API](https://warcraft.wiki.gg/wiki/Settings_API), [menús modernos](https://warcraft.wiki.gg/wiki/Blizzard_Menu_implementation_guide) y [PlaySound](https://warcraft.wiki.gg/wiki/API_PlaySound)
- [Payload de eventos de chat](https://warcraft.wiki.gg/wiki/CHAT_MSG) y [BigWigs packager](https://github.com/BigWigsMods/packager)
