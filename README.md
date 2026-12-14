<div align="center">
  <h1>Adventurer’s Guide · Guía del Aventurero</h1>
  <p>Your adventure companion in Azeroth.<br>Tu compañero de aventuras en Azeroth.</p>
  <p>
    <a href="#english">English</a> · <a href="#español">Español</a> · <a href="#roadmap">Roadmap</a> · <a href="#hoja-de-ruta">Hoja de ruta</a>
  </p>
  <p>
    <a href="https://www.curseforge.com/wow/addons/guia-del-aventurero/files/10136111"><img src="https://img.shields.io/badge/version-10.0.0-3159a0" alt="Version 10.0.0"></a>
    <a href="https://www.curseforge.com/wow/addons/guia-del-aventurero"><img src="https://img.shields.io/curseforge/dt/1861114?label=CurseForge%20downloads&amp;logo=curseforge&amp;logoColor=white" alt="CurseForge downloads / Descargas en CurseForge"></a>
    <a href="GuiaAventurero/LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-347748" alt="GPL-3.0"></a>
    <img src="https://img.shields.io/badge/languages-EN%20%2F%20ES-77529b" alt="English and Spanish">
    <img src="https://img.shields.io/badge/WoW%20Forever-1.60.1%20%2F%2016001-9b5b28" alt="WoW Forever 1.60.1, interface 16001">
  </p>
  <p>
    <a href="https://github.com/JKRiveroF/Wow"><img src="https://img.shields.io/badge/GitHub-Repository-24292F?style=for-the-badge&amp;logo=github" alt="GitHub repository / Repositorio GitHub"></a>
    <a href="https://www.curseforge.com/wow/addons/guia-del-aventurero/files/10136111"><img src="https://img.shields.io/badge/CurseForge-Download-F16436?style=for-the-badge&amp;logo=curseforge&amp;logoColor=white" alt="Download on CurseForge / Descargar en CurseForge"></a>
    <a href="https://www.paypal.me/JKRiveroF"><img src="https://img.shields.io/badge/donate-PayPal-174482?style=for-the-badge" alt="Donate / Donar via PayPal"></a>
  </p>
</div>

## English

[Español](#español) · [Installation](#installation-and-upgrades) · [Support](https://github.com/JKRiveroF/Wow/issues/new/choose)

Adventurer’s Guide is a free, open-source addon by **JKRiveroF** for **World of Warcraft Forever 1.60.1** (interface **16001**). It brings together leveling, character planning and game reference tools in one window. The guide is available in English and Spanish throughout levels 1–60.

Version 10.0.0 is published on [CurseForge](https://www.curseforge.com/wow/addons/guia-del-aventurero), project ID **1861114**. [Official 10.0.0 file](https://www.curseforge.com/wow/addons/guia-del-aventurero/files/10136111). Source code and issue reporting are on [GitHub](https://github.com/JKRiveroF/Wow).

The public GitHub `main` branch currently retains version 9.7.9. For the stable 10.0.0 package, use the CurseForge link above.

### Features

| Area | What the guide provides |
| --- | --- |
| Leveling and navigation | 47 routes for 56 class, race and faction combinations across Alliance and Horde. Quest tracking, a directional arrow, map markers, travel suggestions and the ability to resume a pending step. |
| Character assistant | Talent and specialization guidance, spells and ranks, trainer recommendations, gear comparisons and relevant class quests. Automatic replacement of action-bar spell ranks is available when enabled. |
| Dungeons and raids | Boss and loot references, gear comparisons and illustrated maps where available. |
| Professions and reputation | Guides for 12 professions from skill 1 to 300, material and shopping lists, plus reputation standings with numeric progress. |
| Everyday use | Integrated search, per-character saved progress and settings, account tools, Questie coexistence and cumulative performance, memory and stability improvements. |

### Installation and upgrades

1. Close WoW Forever. When upgrading, back up the old addon folder and the account and character `GuiaAventurero*.lua` and `.bak` files under `WTF/**/SavedVariables`.
2. Download the 10.0.0 ZIP and extract it under `Interface/AddOns`. Check that `Interface/AddOns/GuiaAventurero/GuiaAventurero.toc` exists. When upgrading, replace the whole addon folder and keep the SavedVariables files.
3. Enable Adventurer’s Guide on the character selection screen. In game, type `/ga`. To roll back, close the game and restore the old addon folder and its SavedVariables backup together.

### FAQ and limitations

- **Can I use Questie?** Yes. With Questie loaded, enable coexistence with `/ga questie on`. The guide can yield its own markers and quest automation to reduce duplication. `/ga questie off` disables the mode. Questie’s settings are left as configured.
- **How do I change languages?** Use `/ga idioma en`, `/ga idioma es` or `/ga idioma auto`, then `/reload`.
- **Can I level to 60 entirely through quests?** The route estimate depends on available quests and experience. Some Forever-specific requirements, positions, loot and recipes have partial evidence. The 47 routes have automated coverage, with only partial in-game evidence.
- **Where do I report a bug?** Choose a category in [GitHub Issues](https://github.com/JKRiveroF/Wow/issues/new/choose). Include the addon version, client build and steps. Remove names and chat before sharing a `/ga informe` report.

### Credits, license and donations

Created by **JKRiveroF**. Thanks to players who tested the guide, reported issues and shared observations. QuestieDB, Wowhead and other documented Forever references inform the data checks. This is an independent community addon. World of Warcraft and related game assets belong to their respective owners. [Sources and scope](https://github.com/JKRiveroF/Wow/blob/archivo-fase-13/auditor_fase13/FUENTES.md)

The addon is free and open source under [GPL-3.0](GuiaAventurero/LICENSE). All features are available free of charge. Voluntary PayPal donations support maintenance and future development. [Donate via PayPal](https://www.paypal.me/JKRiveroF)

### Roadmap

10.0.0 is the stable CurseForge release. Maintenance work for 10.0.1 and feature development for 10.1.0 are tracked separately.

## Español

[English](#english) · [Instalación](#instalación-y-actualización) · [Soporte](https://github.com/JKRiveroF/Wow/issues/new/choose)

Guía del Aventurero es un addon gratuito y de código abierto de **JKRiveroF** para **World of Warcraft Forever 1.60.1** (interfaz **16001**). Reúne en una sola ventana las rutas de leveo, la planificación del personaje y las fichas de consulta. La guía está disponible en español e inglés del nivel 1 al 60.

La versión 10.0.0 está publicada en [CurseForge](https://www.curseforge.com/wow/addons/guia-del-aventurero), proyecto **1861114**. [Archivo oficial 10.0.0](https://www.curseforge.com/wow/addons/guia-del-aventurero/files/10136111). El código y el seguimiento de incidencias están en [GitHub](https://github.com/JKRiveroF/Wow).

La rama pública `main` de GitHub conserva actualmente la 9.7.9. Para instalar la 10.0.0 estable, usa el enlace de CurseForge.

### Características

| Área | Qué incluye |
| --- | --- |
| Leveo y navegación | 47 rutas para 56 combinaciones de clase, raza y facción de Alianza y Horda. Seguimiento de misiones, flecha, marcas en el mapa, sugerencias de viaje y opción de retomar el paso pendiente. |
| Asistente del personaje | Talentos y especializaciones, hechizos y rangos, recomendaciones del instructor, comparación de equipo y misiones de clase. Actualización automática de rangos en las barras cuando se habilita. |
| Mazmorras y bandas | Fichas de jefes y botín, comparaciones de equipo y mapas ilustrados donde están disponibles. |
| Profesiones y reputación | Guías para 12 profesiones del 1 al 300, listas de compra y materiales, y reputaciones con valores numéricos. |
| Uso habitual | Buscador integrado, progreso y ajustes por personaje, herramientas de cuenta, convivencia con Questie y mejoras acumuladas de rendimiento, memoria y estabilidad. |

### Instalación y actualización

1. Cierra WoW Forever. Si actualizas, guarda la carpeta antigua y los archivos `GuiaAventurero*.lua` y `.bak` de `WTF/**/SavedVariables`, tanto de cuenta como de personaje.
2. Descarga el ZIP 10.0.0 y extráelo en `Interface/AddOns`. Comprueba que queda `Interface/AddOns/GuiaAventurero/GuiaAventurero.toc`. Para actualizar, sustituye la carpeta del addon completa y conserva los SavedVariables.
3. Activa Guía del Aventurero en la pantalla de personajes y escribe `/ga` en el juego. Para volver a la versión anterior, cierra el juego y restaura la carpeta antigua y su copia de SavedVariables.

### Preguntas frecuentes y limitaciones

- **¿Puedo usar Questie?** Sí. Con Questie cargado, activa la convivencia con `/ga questie on`. La guía puede ceder sus propias marcas y automatismos de misión para evitar duplicados. `/ga questie off` desactiva ese modo. Se conservan los ajustes de Questie.
- **¿Cómo cambio el idioma?** Usa `/ga idioma es`, `/ga idioma en` o `/ga idioma auto` y después `/reload`.
- **¿Puedo llegar al 60 solo con misiones?** Es una estimación que depende de las misiones y la experiencia disponibles. Algunos requisitos, posiciones, botines y recetas de Forever tienen evidencia parcial. Las 47 rutas tienen cobertura automatizada y la evidencia en juego es parcial.
- **¿Dónde comunico un fallo?** Elige la categoría en [GitHub Issues](https://github.com/JKRiveroF/Wow/issues/new/choose). Incluye la versión, la compilación del cliente y los pasos. Oculta nombres y chat antes de compartir el resultado de `/ga informe`.

### Créditos, licencia y donaciones

Creado por **JKRiveroF**. Gracias a quienes han probado la guía, comunicado fallos y compartido observaciones. QuestieDB, Wowhead y otras referencias documentadas de Forever ayudan a contrastar los datos. Es un addon independiente de la comunidad. World of Warcraft y los recursos del juego pertenecen a sus titulares. [Fuentes y alcance](https://github.com/JKRiveroF/Wow/blob/archivo-fase-13/auditor_fase13/FUENTES.md)

El addon es gratuito y de código abierto bajo [GPL-3.0](GuiaAventurero/LICENSE). Todas sus funciones están disponibles gratuitamente. Las donaciones por PayPal son voluntarias y ayudan al mantenimiento y al desarrollo futuro. [Donar por PayPal](https://www.paypal.me/JKRiveroF)

### Hoja de ruta

La 10.0.0 es la versión estable publicada en CurseForge. El mantenimiento de la 10.0.1 y el desarrollo de la 10.1.0 se mantienen separados.
