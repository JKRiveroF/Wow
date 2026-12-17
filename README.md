<div align="center">
  <h1>Guía del Aventurero · Adventurer’s Guide</h1>
  <p>Del primer paso al equipo de nivel 60<br>From your first quest to level 60 gear</p>
  <p>
    <a href="#español">Español</a> · <a href="#english">English</a> ·
    <a href="CHANGELOG.md">Novedades / Changelog</a> ·
    <a href="https://github.com/JKRiveroF/Wow/issues/new/choose">Incidencias / Issues</a>
  </p>
  <p>
    <a href="https://github.com/JKRiveroF/Wow/tree/v10.1.0"><img src="https://img.shields.io/badge/version-10.1.0-3159a0" alt="10.1.0"></a>
    <img src="https://img.shields.io/badge/WoW%20Forever-1.60.1%20%2F%2016001-9b5b28" alt="WoW Forever 1.60.1 · Interface 16001">
    <img src="https://img.shields.io/badge/languages-ES%20%2F%20EN-77529b" alt="Español / English">
    <a href="GuiaAventurero/LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-347748" alt="GPL-3.0"></a>
    <a href="https://www.curseforge.com/wow/addons/guia-del-aventurero"><img src="https://img.shields.io/curseforge/dt/1861114?label=CurseForge%20downloads&amp;logo=curseforge&amp;logoColor=white" alt="Descargas totales del proyecto / Total project downloads"></a>
  </p>
  <p>
    <a href="https://raw.githubusercontent.com/JKRiveroF/Wow/v10.1.0/GuiaAventurero-ultima.zip"><strong>Descargar / Download 10.1.0 (.zip)</strong></a> ·
    <a href="https://github.com/JKRiveroF/Wow">GitHub</a> ·
    <a href="https://www.curseforge.com/wow/addons/guia-del-aventurero">CurseForge</a> ·
    <a href="https://www.paypal.me/JKRiveroF">PayPal</a>
  </p>
</div>

## Español

[Instalación](#instalación-y-actualización) · [Compatibilidad](#compatibilidad-y-límites) · [Soporte](#comunicar-un-fallo) · [Hoja de ruta](#hoja-de-ruta)

**Guía del Aventurero 10.1.0** es un addon gratuito de **JKRiveroF** para **WoW Forever 1.60.1** (interfaz **16001**). Te indica qué misiones puedes hacer ahora, te ayuda a preparar el personaje y te permite planificar el equipo que buscarás al llegar al 60. Escribe `/ga` para abrir la guía o `/ga ayuda` para ver los comandos.

| En la guía | Qué puedes hacer |
| --- | --- |
| Leveo del 1 al 60 | Sigue una ruta para la Alianza y otra para la Horda. Empiezas en tu zona y ves las misiones disponibles según tu nivel, la flecha, el mapa, los pasos opcionales y los avisos del diario. Usa «Mi nivel» para retomar la ruta. |
| Asistente de personaje | Consulta talentos, especializaciones, hechizos, rangos, instructores y misiones de clase. Compara tus piezas con las recomendaciones de leveo. |
| Nivel 60 | Elige entre continuar la ruta y organizar visitas, accesos a bandas, reputaciones, profesiones, oro y colecciones. Consulta mapas, jefes y botín de mazmorras y bandas. |
| Profesiones | Prepara materiales y compras con las guías de 12 profesiones del 1 al 300. Distingue lo que tienes, lo que falta y lo que la guía aún no puede confirmar. |
| Oro | Crea y ordena metas de ahorro. Consulta el oro total, reservado y disponible, cuánto falta y el tiempo estimado para cada meta. |
| Cuenta | Compara el oro neto entre sesiones y consulta la experiencia restante, el tiempo estimado para subir y cuándo se revisaron las bolsas y el banco de cada personaje. |
| Interfaz y rendimiento | Usa la búsqueda, los filtros que recuerda la guía y los bloques plegables. La 10.1.0 agiliza el inicio y las búsquedas y limita las consultas de objetos por fotograma. |

### Planificar equipo desde cualquier nivel

En **Personaje → Equipo**, elige una especialización de tu clase y una modalidad de nivel 60, **Pre-banda (Pre-BiS), Banda o JcJ**. Puedes explorar otra especialización sin cambiar la que usas. Filtra por ranura o por «Solo pendientes» para distinguir piezas equipadas, en bolsas, en el banco o por conseguir.

Los **328 objetivos provisionales** y los candidatos adicionales de **Plan60** sirven para decidir qué buscar. Ninguna selección está certificada como BiS (mejor objeto por ranura). Puede haber ranuras sin objetivo. Mantén Mayús para comparar con lo equipado y usa Mayús + clic para enlazar el objeto en el chat.

### Instalación y actualización

1. Cierra el juego. Si actualizas, guarda la carpeta anterior fuera de `AddOns` y copia los archivos `GuiaAventurero*.lua` y sus `.bak` de `WTF/**/SavedVariables`, tanto de cuenta como de personaje.
2. [Descarga el ZIP 10.1.0 de GitHub](https://raw.githubusercontent.com/JKRiveroF/Wow/v10.1.0/GuiaAventurero-ultima.zip). Extrae la carpeta completa en `Interface/AddOns` sin mezclar versiones. Comprueba que existe `Interface/AddOns/GuiaAventurero/GuiaAventurero.toc`.
3. Activa el addon en la selección de personajes y abre `/ga`. Conserva los archivos de `SavedVariables` para que la guía migre el progreso y las estadísticas. Usa `/ga restaurar` para acceder al respaldo de la migración. Para volver a la versión anterior, cierra el juego y recupera juntos la carpeta y los guardados anteriores.

### Compatibilidad y límites

- **Idioma.** Elige `/ga idioma es`, `/ga idioma en` o `/ga idioma auto` y ejecuta `/reload`.
- **Questie.** Con Questie cargado, `/ga questie on` reduce marcas y automatismos duplicados sin cambiar sus ajustes. Usa `/ga questie off` para salir de ese modo.
- **Forever.** Algunas misiones pueden requerir experiencia adicional. Las posiciones, requisitos, recetas y botines pueden variar según la compilación. Los datos del banco reflejan la última visita.
- **Interfaz.** Hay [cuatro detalles pendientes](PENDIENTES_10.1.1.md) en Cuenta y Equipo. La comparación con Mayús y el desplegable tienen cobertura limitada en distintas resoluciones.

### Comunicar un fallo

Abre `/ga incidencia` o elige «Reportar incidencia» en `/ga informe`. Indica la versión, la compilación del cliente, los pasos, el resultado esperado y lo que ocurrió. Revisa el texto y oculta nombres, chat y datos personales, también en las capturas. Copia con Ctrl+C y pega el informe en el [formulario de GitHub](https://github.com/JKRiveroF/Wow/issues/new/choose) que corresponda. El envío es manual.

### Hoja de ruta

La [10.1.0 en GitHub](https://github.com/JKRiveroF/Wow/tree/v10.1.0) incluye [42 mejoras de calidad de vida](CHANGELOG.md#español). Consulta el [proyecto de CurseForge](https://www.curseforge.com/wow/addons/guia-del-aventurero) para ver los archivos disponibles allí. La 10.1.1 se reserva para los detalles visuales de Cuenta y Equipo. La investigación de equipo para la 10.1.5 se lleva por separado.

## English

[Installation](#installation-and-updates) · [Compatibility](#compatibility-and-limits) · [Support](#report-a-problem) · [Roadmap](#roadmap)

**Adventurer’s Guide 10.1.0** is a free addon by **JKRiveroF** for **WoW Forever 1.60.1** (interface **16001**). Find quests you can do now, decide what to train next and plan which gear to pursue at level 60. Open the guide with `/ga` or type `/ga ayuda` for the command list.

| In the guide | What you can do |
| --- | --- |
| Leveling from 1 to 60 | Follow one route for the Alliance and one for the Horde. Start in your own zone, see quests available at your level and follow the arrow and map markers. Check optional steps and quest log warnings. Use “My level” to resume. |
| Character assistant | Review talents, specializations, spells, ranks, trainers and class quests. Compare your gear against leveling recommendations. |
| Level 60 | Continue the route or plan visits, raid access, reputations, professions, gold and collections. Look up dungeon and raid maps, bosses and loot. |
| Professions | Plan materials and purchases with guides for 12 professions from skill 1 to 300. Check which materials you have, which are missing and which the guide cannot verify yet. |
| Gold | Set and reorder savings goals. Track total, reserved and available gold, the amount still needed and estimated time to each goal. |
| Account | Compare net gold between sessions. Check remaining XP, estimated time to level and when each character’s bags and bank were last seen. |
| Interface and performance | Use search, saved filters and collapsible sections. Version 10.1.0 speeds up startup and search and limits item lookups per frame. |

### Plan gear at any level

Open **Character → Gear**, pick any specialization for your class and choose **Pre-Raid (Pre-BiS), Raid or PvP**. You can explore another specialization without switching your active one. Filter by slot or select “Missing only” to see which pieces you wear, own in your bags or bank, or still need.

The **328 provisional targets** and additional **Plan60** candidates are starting points for your search. None are certified best-in-slot (BiS) sets. Some slots may have no target. Hold Shift to compare with equipped gear or Shift-click to link an item in chat.

### Installation and updates

1. Close the game. If updating, move the old folder outside `AddOns` and back up the account and character `GuiaAventurero*.lua` files and their `.bak` copies under `WTF/**/SavedVariables`.
2. [Download the 10.1.0 ZIP from GitHub](https://raw.githubusercontent.com/JKRiveroF/Wow/v10.1.0/GuiaAventurero-ultima.zip). Extract the complete folder into `Interface/AddOns` without mixing versions. Check for `Interface/AddOns/GuiaAventurero/GuiaAventurero.toc`.
3. Enable the addon at character selection and open `/ga`. Keep your `SavedVariables` files so the guide can migrate progress and statistics. Use `/ga restaurar` to access the migration backup. To roll back, close the game and restore the old folder and its matching saved data together.

### Compatibility and limits

- **Language.** Choose `/ga idioma en`, `/ga idioma es` or `/ga idioma auto`, then run `/reload`.
- **Questie.** With Questie loaded, `/ga questie on` reduces duplicate markers and quest actions while keeping your Questie settings. Use `/ga questie off` to disable this mode.
- **Forever.** You may need extra XP between quests. Locations, requirements, recipes and loot can vary by build. Bank information reflects your last visit.
- **Interface.** [Four issues remain](PENDIENTES_10.1.1.md#english) in Account and Gear. Shift comparisons and dropdown placement have limited coverage across resolutions.

### Report a problem

Type `/ga incidencia` or select “Report an issue” in `/ga informe`. Include your addon version, client build, steps, expected result and what happened. Review the text and remove names, chat and personal details, including those in screenshots. Copy with Ctrl+C and paste it into the appropriate [GitHub issue form](https://github.com/JKRiveroF/Wow/issues/new/choose). You decide when to send the report.

### Roadmap

[Version 10.1.0 on GitHub](https://github.com/JKRiveroF/Wow/tree/v10.1.0) includes [42 quality-of-life improvements](CHANGELOG.md#english). Check the [CurseForge project](https://www.curseforge.com/wow/addons/guia-del-aventurero) for files available there. Version 10.1.1 covers visual issues in Account and Gear. Gear research for 10.1.5 is tracked separately.

## Integridad · Integrity

**GuiaAventurero-ultima.zip · v10.1.0 · SHA-256**

```text
6995ac41924942a74928ed0f6e2e0593266a03578976da7bca11739e4286fddf
```

[Manifiesto de 233 archivos / 233-file manifest](MANIFIESTO_10.1.0_SHA256.txt) · [TOC](GuiaAventurero/GuiaAventurero.toc) · [Historial / History](GuiaAventurero/NOVEDADES.txt)

El TOC y las novedades identifican la versión pública 10.1.0. El ZIP original conserva dos frases de pruebas en `LEEME.txt` y un identificador anterior en `Nivel60/Estado.lua`. Se mantienen para conservar la huella exacta del paquete.

The TOC and changelog identify public version 10.1.0. The original ZIP retains two test phrases in `LEEME.txt` and an earlier identifier in `Nivel60/Estado.lua` to preserve the exact package checksum.

## Créditos y licencia · Credits and license

**JKRiveroF** · [GPL-3.0](GuiaAventurero/LICENSE) · [Donar por PayPal / Donate via PayPal](https://www.paypal.me/JKRiveroF)

Gracias a quienes probaron la guía y aportaron observaciones. Las donaciones son voluntarias y todas las funciones son gratuitas. El código se distribuye bajo GPL-3.0. World of Warcraft y los recursos de terceros pertenecen a sus titulares y mantienen sus propias condiciones.

Thanks to the players who tested the guide and shared observations. Donations are voluntary and all features are free. The code is distributed under GPL-3.0. World of Warcraft and third-party assets belong to their respective owners and remain subject to their own terms.

- [Efficient Games · EG Link](https://github.com/JIVESCORP/eg-link-output-wowf/blob/f25e0efde0c8490e4e6f356a68f7a81a703fa21c/DATASETS.md) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). La revisión histórica seleccionó observaciones por identificador y compilación y las contrastó con el catálogo. The historical review selected observations by ID and build and cross-checked them against the catalog.
- Questie, QuestieDB, Wowhead · [Fuentes y alcance de la revisión histórica / Historical sources and scope](https://github.com/JKRiveroF/Wow/blob/archivo-fase-13/auditor_fase13/FUENTES.md).
