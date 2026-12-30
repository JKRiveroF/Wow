-- 9.6: pestaña Guía más clara (Coger, Hacer, Entregar) elegir en el tutorial entre Automático y Lo hago yo, y Hechizos, Talentos, Automatismos, Exploración y Mazmorras más claras. 9.5: marcador en pantalla como en retail, en metros, modo pesca y mapas de mazmorras nuevos. 8.9.1: temas Hielo, Fuego, Sombra y Naturaleza, recompensas en el paso, +XP, aviso de objetivo, brillos, fundido, separadores y compacto. 8.9: retrato, XP y mapa en la cabecera, avisos en pestañas, ayudas con estilo, hitos, flecha que crece, aviso de cueva y confeti. 8.8: mejoras gráficas (tema Clase, barra por pasos, objetivos con barra, flecha con anillo y estilos, ruta en el mapa, marco clásico, tarjeta de sección, fuente). 7.6.1: nada sobresale del marco. 7.6: datos de Wowhead, mapa de mazmorra, opcionales, estilo de ruta, profesiones 1-300, ÉLITE/GRUPO y mejor a tu nivel. 7.5.16: preparado para los datos de Wowhead (jefes y botín, raros, vendedores, bolsas, entrenadores de armas y Colección). 7.5.15: reparar solo, bolsas llenas y objetos de misión sobrantes. 7.5.14: arreglo del Sacrificio demoníaco. 7.5.10-7.5.13: buffs y mascota en pantalla, progreso por zonas y copiar el progreso entre ordenadores. 7.5.1-7.5.9: ahorro, buscador y banco en Cuenta, copiar ajustes, profesiones, sesión, tiempo por sección, piedra de hogar y compartir. 7.4: avisos debajo, descansada, reactivos, notas y botón Cuenta. 7.3: tutorial para todos. 7.2: ayudas y sonidos. 7.1: tema Pergamino y flecha de colores. 7.0: retrato, celebraciones y minimapa. 6.9: mejoras de juego. 6.8: biblioteca de datos del mundo. 6.7: guía de mazmorras. 6.6: guía de reputación. 6.4: equipo y dinero. 6.3: preparación antes de dejar una zona. 6.2: navegación flexible y recuperación de ruta. 6.1: panel de aventura en la pestaña Guía. 6.0.3: guardados por personaje con migración y diagnóstico de la ruta. 6.0.2: automatismos separados. 6.0.1: pestañas Guía, Personaje, Profesiones y Exploración. 5.9.7: Mordedura primigenia del druida. 5.9.6: hechizos de raza del sacerdote elfo. 5.9.5: arreglos en las rutas y /ga atascado. 5.9.4: arreglos en las rutas de elfo. 5.9.3: ruta del sacerdote elfo de la noche. 5.9.2: ruta del pícaro elfo de la noche. 5.9.1: ruta del guerrero elfo de la noche. 5.9: ruta del druida elfo de la noche (tanque).
-- Novedades.lua: lo nuevo de cada versión, para verlo en el juego (/ga novedades). Creado por JKRiveroF.
-- Lo genera novedades.py a la vez que NOVEDADES.txt, para que los dos digan lo mismo.

local nombreAddon, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local C = GL.colores
local L = GL.L
-- 9.3.5: con la guía en inglés, cada versión usa su parte «en» si la tiene
local function Ver(n) return (GL.ingles and n.en) or n end

-- De la más nueva a la más antigua. Cada grupo: t = título (si tiene) y las cosas nuevas.
local NOVEDADES = {
  { v = "11.0.0", resumen = "La leyenda deja sitio al mapa y a la lista de jefes.",
    destacados = {
      { "INV_Misc_Map_01", "Mapas", "La leyenda se ajusta al ancho disponible. Los rótulos se adaptan al cambiar de planta. El recuento de mejoras se actualiza al recibir los datos pendientes. Los avisos de salida comprueban tu ubicación." },
      { "INV_Misc_GroupLooking", "Idioma y grupo", "Las plantas, los jefes y la ayuda del recorrido usan el idioma de la guía. Las ayudas de equipo siguen el idioma de la guía. Se conservan las tildes al compartir la zona." },
      { "INV_Misc_Book_09", "Talentos", "Talentoso adelanta los niveles del plan y permite usar el primer punto antes del nivel 10. El límite sigue siendo de 51 puntos." },
    }, grupos = {}, en = { resumen = "The map legend stays clear of the map and boss list.",
    destacados = {
      { "INV_Misc_Map_01", "Maps", "The legend fits the available width. Room names adjust as you switch floors. Upgrade counts refresh when missing item data arrives. Departure alerts check your current location." },
      { "INV_Misc_GroupLooking", "Language and groups", "Floor labels, boss names and route tips follow the guide language. Gear tips follow the guide language. Group updates preserve accented zone names." },
      { "INV_Misc_Book_09", "Talents", "Talented shifts the plan to earlier levels and lets you use your first point before level 10. The cap remains 51 points." },
    }, grupos = {} } },
  { v = "10.2.4-beta1.2", resumen = "Las mecánicas de cada jefe van plegadas y el botín se ve antes.",
    destacados = {
      { "INV_Misc_Book_09", "Mecánicas", "Debajo del botín, pulsa «Mecánicas» para verlas u ocultarlas. Se pliegan al cerrar el botín o cambiar de jefe." },
      { "INV_Misc_Map_01", "Mapas", "«Recorrido» aparece junto a las plantas o en una fila propia para dejar libre la leyenda." },
    }, grupos = {}, en = { resumen = "Boss mechanics are now collapsed so the loot comes first.",
    destacados = {
      { "INV_Misc_Book_09", "Mechanics", "Below the loot, click \"Mechanics\" to show or hide them. Closing the loot or choosing another boss collapses them." },
      { "INV_Misc_Map_01", "Maps", "The Route button sits next to the floors or on a separate row to keep the legend clear." },
    }, grupos = {} } },
  { v = "10.2.4-beta1.1", resumen = "Tu posición en los campos de batalla y una estrella azul para los jefes raros.",
    destacados = {
      { "INV_Misc_Map_01", "Campos de batalla", "Al abrir el mapa en partida, busca la flecha y los aros. Si el cliente no admite los aros, la flecha funciona por separado." },
      { "INV_Misc_Bone_ElfSkull_01", "Jefes raros", "Los raros solo cuentan al derrotarlos o marcarlos. No aparecen como siguiente jefe." },
      { "INV_Misc_Gear_01", "Beta 1", "Se mantienen la protección de guardados, los informes sin copias de progreso y la reparación con permiso." },
    }, grupos = {}, en = { resumen = "Your location in battlegrounds and a blue star for rare bosses.",
    destacados = {
      { "INV_Misc_Map_01", "Battlegrounds", "Look for the arrow and rings when you open the map in a match. The arrow works independently if rings are unavailable." },
      { "INV_Misc_Bone_ElfSkull_01", "Rare bosses", "Rares count once defeated or marked. They never appear as the next boss." },
      { "INV_Misc_Gear_01", "Beta 1", "Saved data protection, reports without progress backups and opt-in repairs are included." },
    }, grupos = {} } },
  { v = "10.2.4-beta1", resumen = "Beta 1. Los informes omiten las copias de progreso y la reparación con oro requiere tu permiso.",
    destacados = {
      { "INV_Misc_Map_01", "Tus datos", "Consulta la copia con /ga restaurar aunque falle la carga de la ruta. Si tus datos requieren una versión más reciente, la guía se detiene." },
      { "INV_Misc_GroupLooking", "Grupo y Uldaman", "El grupo compara pasos de rutas compatibles. La baja de Baelog ya no completa por sí sola el encuentro de los enanos." },
      { "Trade_BlackSmithing", "Automatismos y ayuda", "Revisa la reparación con tu oro en Automatismos. Vuelven /ga opciones, /ga novedades y /ga version." },
    }, grupos = {}, en = { resumen = "Beta 1. Reports omit progress backups and spending gold on repairs requires your permission.",
    destacados = {
      { "INV_Misc_Map_01", "Your data", "Use /ga restaurar to check your backup even if the route fails to load. The guide stops if your saved data requires a newer version." },
      { "INV_Misc_GroupLooking", "Group and Uldaman", "The group compares steps on compatible routes. Defeating Baelog alone no longer completes the Lost Dwarves encounter." },
      { "Trade_BlackSmithing", "Automation and help", "Review repairs with your gold under Automation. You can use /ga opciones, /ga novedades and /ga version again." },
    }, grupos = {} } },
  { v = "10.2.4-visual-prueba19", resumen = "Tu flecha en el mapa de los campos de batalla. Provisional: probado en simulación, no en Forever.",
    destacados = { { "INV_Misc_Map_01", "Tu posición", "Se ve dónde estás y hacia dónde miras en los cuatro campos de batalla. Al abrir el mapa, unos aros te señalan." }, { "INV_Misc_QuestionMark", "En las mazmorras", "El juego no da tu posición ahí dentro a ningún addon, así que su mapa sigue sin flecha." } },
    grupos = {},
    en = { resumen = "Your arrow on the battleground maps. Provisional: tested in a simulation, not in Forever.", destacados = { { "INV_Misc_Map_01", "Your position", "See where you are and which way you face in all four battlegrounds. Rings point you out when the map opens." }, { "INV_Misc_QuestionMark", "In dungeons", "The game gives no addon your position in there, so their map still has no arrow." } }, grupos = {} } },
  { v = "10.2.4-visual-prueba18", resumen = "Los jefes raros llevan su etiqueta junto al nombre. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Bone_ElfSkull_01", "Jefes raros", "Una estrella azul y «Raro» en el modo mazmorra, en la ficha, en el mapa y en el buscador." },
      { "INV_Misc_Map_01", "No cuentan si no están", "Un raro solo suma en el contador si lo matas, y nunca sale como siguiente jefe." },
    }, grupos = {}, en = { resumen = "Rare bosses have their tag next to the name. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Bone_ElfSkull_01", "Rare bosses", "A blue star and “Rare” in dungeon mode, on the card, on the map and in search." },
      { "INV_Misc_Map_01", "They don't count if absent", "A rare only counts if you kill it, and is never shown as the next boss." },
    }, grupos = {} } },
  { v = "10.2.4-visual-prueba17", resumen = "Los jefes muertos se apuntan aunque el juego los llame de otra forma. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Bone_ElfSkull_01", "Jefes muertos", "Tendris Alabeo y los demás se marcan al caer. Los raros, al ver su cadáver o recoger su botín. Clic derecho en uno lo marca a mano." },
      { "INV_Misc_Map_01", "Siguiente jefe", "En las mazmorras con alas, el siguiente es del ala en la que estás." },
    }, grupos = {}, en = { resumen = "Killed bosses are recorded even when the game calls them something else. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Bone_ElfSkull_01", "Bosses killed", "Tendris Warpwood and the rest are marked as they fall. Rares, when you see the body or loot it. Right-click one to mark it by hand." },
      { "INV_Misc_Map_01", "Next boss", "In dungeons with wings, the next one is from the wing you are in." },
    }, grupos = {} } },
  { v = "10.2.4-visual-prueba16", resumen = "Campos de batalla con cada bando en su lado. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_BannerPVP_02", "Campos de batalla", "Lo vuestro a la izquierda y lo suyo a la derecha. Lo que está en disputa o destruido, en el lado de quien lo tenía." },
    }, grupos = {}, en = { resumen = "Battlegrounds with each side in its own column. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_BannerPVP_02", "Battlegrounds", "Yours on the left and theirs on the right. Contested and destroyed ones stay on the side of whoever held them." },
    }, grupos = {} } },
  { v = "10.2.4-visual-prueba15", resumen = "Los encantamientos que tienes que llevar, en Equipo JcE y en Equipo JcJ. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "Trade_Engraving", "Encantamientos", "En Equipo actual, el que toca en cada pieza: en verde si ya lo llevas, en rojo si te falta. Cambian según tu especialización y según sea JcE o JcJ." },
      { "INV_Misc_Bag_10", "Sus materiales", "Pulsa uno para ver quién lo pone, qué materiales pide y cuáles tienes." },
      { "INV_Chest_Plate03", "Nivel 60", "Debajo de cada pieza, su encantamiento." },
    }, grupos = {}, en = { resumen = "The enchants you should wear, in PvE Gear and PvP Gear. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "Trade_Engraving", "Enchants", "In Current gear, the one for each item: green if you have it, red if it is missing. They change with your specialization and between PvE and PvP." },
      { "INV_Misc_Bag_10", "Their materials", "Click one to see who applies it, what materials it needs and which ones you have." },
      { "INV_Chest_Plate03", "Level 60", "Under each item, its enchant." },
    }, grupos = {} } },
  { v = "10.2.4-visual-prueba14", resumen = "Buscador fijo en Recetas y la X que faltaba en algunas ventanas. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Spyglass_03", "Recetas", "El buscador y los filtros se quedan arriba, con tus profesiones, al bajar por la lista." },
      { "INV_Misc_Map_01", "Ver una sección", "Ya tiene su X para cerrarla, y los pasos se leen enteros. También el editor de rutas." },
    }, grupos = {}, en = { resumen = "Search stays in place in Recipes, and the missing X is back on some windows. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Spyglass_03", "Recipes", "The search box and filters stay at the top, with your professions, as you scroll." },
      { "INV_Misc_Map_01", "Look at a section", "It now has its X to close it, and steps read in full. The route editor too." },
    }, grupos = {} } },
  { v = "10.2.4-visual-prueba13", resumen = "Todo más visual, con iconos para reconocer cada cosa. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Key_03", "Más visual", "Cada mazmorra, banda, jefe, misión y apartado lleva su icono. También Ajustes, Oro, Cuenta, Mascotas, la compacta, la franja y las ventanas sueltas." },
      { "INV_Misc_Bag_10", "Qué da cada reputación", "Los objetos de cada facción por rango, con su precio y quién los vende. «Para ti» deja solo lo que sirve a tu clase." },
      { "INV_Misc_PocketWatch_01", "Recetas con espera", "La tela lunar y las transmutaciones dicen cuánto falta y qué día vuelven. Abre la profesión una vez para que lo lea." },
      { "INV_BannerPVP_02", "Campos de batalla", "Los objetivos salen en casillas, con sus contadores. En Alterac, también las torres y los búnkeres destruidos." },
    }, grupos = {
      { t = "Ventanas", "Los modos mazmorra y campo de batalla se agrandan desde la esquina.", "El tutorial es más corto y abre cada sección." },
      { t = "Profesiones", "Tus profesiones se quedan arriba al bajar y hay un botón para volver al principio." },
  }, en = { resumen = "Everything is more visual, with icons to recognise each thing. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Key_03", "More visual", "Every dungeon, raid, boss, quest and section has its icon. So do Settings, Gold, Account, Pets, the compact view, the strip and the separate windows." },
      { "INV_Misc_Bag_10", "Reputation rewards", "Each faction's items by rank, with price and vendor. For you keeps only what suits your class." },
      { "INV_Misc_PocketWatch_01", "Recipes with a cooldown", "Mooncloth and transmutes show the time left and the day they are ready. Open the profession once so it can be read." },
      { "INV_BannerPVP_02", "Battlegrounds", "Objectives show as tiles with their timers. In Alterac, destroyed towers and bunkers too." },
    }, grupos = {
      { t = "Windows", "Dungeon and battleground modes can be resized from the corner.", "The tutorial is shorter and opens each section." },
      { t = "Professions", "Your professions stay at the top when you scroll, with a button to go back up." },
  } } },
  { v = "10.2.4-visual-prueba12", resumen = "Profesiones te dice dónde aprender lo que te toca. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Book_11", "Receta sin aprender", "En «Ahora» sale quién la enseña, con su flecha, en lugar de «Crear». También en las siguientes." },
      { "INV_Misc_Note_01", "Límite de la profesión", "Te avisa de cuándo puedes ampliarlo, a quién ir y el nivel que pide." },
    }, grupos = {
      { t = "Recetas", "De menos a más habilidad. Los vendedores e instructores neutrales salen para los dos bandos." },
  }, en = { resumen = "Professions tells you where to learn what comes next. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Book_11", "Unlearned recipe", "Now shows who teaches it, with its arrow, instead of the Craft button. The next ones too." },
      { "INV_Misc_Note_01", "Profession cap", "It tells you when you can raise it, who to visit and the level required." },
    }, grupos = {
      { t = "Recipes", "From lowest to highest skill. Neutral vendors and trainers show for both factions." },
  } } },
  { v = "10.2.4-visual-prueba11", resumen = "Los textos que no cabían ya no salen cortados. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Note_01", "Textos completos", "Las filas y las fichas crecen cuando el texto no cabe en una línea." },
      { "Ability_Hunter_BeastTaming", "Mascotas", "Las cuatro pestañas caben con la ventana estrecha y, antes del nivel 10, te dice cuándo tendrás la primera." },
    }, grupos = {
      { t = "Botones", "Los filtros reparten el ancho según su texto: «Supervivencia» se lee entero." },
  }, en = { resumen = "Texts that did not fit are no longer cut off. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Note_01", "Full texts", "Rows and cards grow when the text does not fit on one line." },
      { "Ability_Hunter_BeastTaming", "Pets", "All four tabs fit in a narrow window and, before level 10, it tells you when you will get your first one." },
    }, grupos = {
      { t = "Buttons", "Filters share the width according to their text, so Survival is shown in full." },
  } } },
  { v = "10.2.4-visual-prueba10", resumen = "Todas las recetas de tus profesiones, como en la ventana del juego. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Book_11", "Recetas", "Pestaña nueva en Profesiones: las tuyas, las que puedes crear ya, las que suben, las que puedes aprender o todas. Con buscador y por grupos." },
      { "Trade_Tailoring", "Ficha", "Pulsa una receta: probabilidad de subir, niveles en que pasa a amarillo, verde y gris, materiales, crear y quién la enseña." },
      { "INV_Misc_Note_01", "Materiales", "En «Ahora», lo que tienes, lo que pide una y lo que pide todo el tramo." },
    }, grupos = {
      { t = "Ventana", "Vuelven la versión y el autor a la parte inferior." },
  }, en = { resumen = "Every recipe of your professions, as in the game's window. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Book_11", "Recipes", "New tab in Professions: yours, the ones you can craft now, the ones that raise your skill, the ones you can learn, or all. With search and groups." },
      { "Trade_Tailoring", "Recipe card", "Click a recipe: chance to skill up, where it turns yellow, green and gray, materials, crafting and who teaches it." },
      { "INV_Misc_Note_01", "Materials", "In \"Now\": what you have, what one craft needs and what the whole stretch needs." },
    }, grupos = {
      { t = "Window", "The version and the author are back at the bottom." },
  } } },
  { v = "10.2.4-visual-prueba09", resumen = "Fabrica desde Profesiones sin abrir la ventana del juego. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "Trade_Tailoring", "Crear", "«Crear todo», elegir cuántas o «Crear», en la receta del tramo y en cada material que puedas hacer, como las madejas." },
      { "INV_Misc_Bag_10", "Dónde se consigue", "Cada material que te falta dice quién lo vende, con flecha para ir, o si sale de botín, de una profesión o de la subasta." },
      { "INV_Misc_Note_01", "Corregido", "El botón decía «Te faltan materiales» aunque tuvieras los paños." },
    }, grupos = {
      { t = "Clics", "El juego pide un clic cada vez que fabricas. Si aún no ha cargado las recetas, el botón pide otro." },
  }, en = { resumen = "Craft from Professions without opening the game's window. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "Trade_Tailoring", "Craft", "\"Craft all\", pick how many, or \"Craft\", for this stretch's recipe and for every material you can make, such as bolts." },
      { "INV_Misc_Bag_10", "Where to get it", "Each missing material says who sells it, with an arrow to go there, or whether it comes from loot, a profession or the auction house." },
      { "INV_Misc_Note_01", "Fixed", "The button said \"Missing materials\" even when you had the cloth." },
    }, grupos = {
      { t = "Clicks", "The game needs a click each time you craft. If it has not loaded the recipes yet, the button asks for another one." },
  } } },
  { v = "10.2.4-visual-prueba08", resumen = "Fabrica desde Profesiones. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "Trade_Tailoring", "Botón «Crear»", "En Profesiones › Ahora. Primero crea los materiales que te faltan, como las madejas, y después la receta del tramo." },
      { "INV_Misc_Note_01", "Cuántos", "Los que necesitas para acabar el tramo o los que te den los materiales de las bolsas." },
    }, grupos = {
      { t = "Clics", "El juego pide un clic cada vez. El primero abre la profesión y el siguiente fabrica. En Encantamiento solo abre la receta." },
  }, en = { resumen = "Craft from Professions. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "Trade_Tailoring", "Craft button", "In Professions › Now. It first crafts the materials you are missing, such as bolts, and then the recipe for this stretch." },
      { "INV_Misc_Note_01", "How many", "What you need to finish the stretch, or as many as the materials in your bags allow." },
    }, grupos = {
      { t = "Clicks", "The game needs a click each time. The first one opens the profession and the next one crafts. For Enchanting it only opens the recipe." },
  } } },
  { v = "10.2.4-visual-prueba07", resumen = "Cada pestaña de equipo, lo suyo, y ayudas de objetos más cortas. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "Ability_DualWield", "Equipo JcJ", "Solo piezas que se compran con honor, rango o reputación de campos de batalla. Las de banda y pre-banda ya no salen." },
      { "INV_Chest_Plate03", "Equipo JcE", "Solo Pre-banda y Banda: las piezas de JcJ que había se quitan y entra la siguiente opción." },
      { "INV_Misc_Note_01", "Ayudas de objetos", "Si es mejor, qué cambia, lo que cuesta o de dónde sale, y si ya la tienes. Lo demás ya lo dice el juego." },
    }, grupos = {
      { t = "Equipo JcJ", "Las varitas y las reliquias no tienen pieza de JcJ: esa ranura no sale en Nivel 60." },
  }, en = { resumen = "Each gear tab keeps to its own, and shorter item tooltips. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "Ability_DualWield", "PvP Gear", "Only pieces bought with honor, rank or battleground reputation. Raid and pre-raid pieces no longer show." },
      { "INV_Chest_Plate03", "PvE Gear", "Only Pre-Raid and Raid: the PvP pieces it had are gone and the next option takes their place." },
      { "INV_Misc_Note_01", "Item tooltips", "Whether it is better, what changes, what it costs or where it comes from, and if you already own it. The game says the rest." },
    }, grupos = {
      { t = "PvP Gear", "Wands and relics have no PvP piece: that slot does not show in Level 60." },
  } } },
  { v = "10.2.4-visual-prueba06", resumen = "Mejoras de JcJ con piezas de JcJ y su precio, y el modo campo de batalla siempre a la vista. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "Ability_DualWield", "Mejoras de JcJ", "Ahora propone lo que se compra con honor, con rango y con la reputación de los campos de batalla. Lo de misiones y mazmorras queda plegado al final." },
      { "INV_Misc_Coin_02", "Lo que cuesta cada pieza", "Honor, marcas, rango, oro y reputación, en Mejoras y en Nivel 60. «Llévame» va a su intendente." },
      { "INV_BannerPVP_01", "Modo campo de batalla", "El panel quedaba tapado por la ventana de la guía. Ahora se pone delante o a su lado." },
    }, grupos = {
      { t = "Equipo JcJ", "Una pieza épica suma el precio de la azul y el de su sello. Si ya tienes la azul, solo cuenta el sello.", "Si te falta rango o reputación, la pieza sale pero no cuenta como mejora a tu alcance." },
  }, en = { resumen = "PvP upgrades with PvP gear and its price, and battleground mode always in view. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "Ability_DualWield", "PvP upgrades", "It now suggests what honor, rank and battleground reputation can buy. Quests and dungeons stay collapsed at the bottom." },
      { "INV_Misc_Coin_02", "What each piece costs", "Honor, marks, rank, gold and reputation, in Upgrades and in Level 60. “Take me” goes to its quartermaster." },
      { "INV_BannerPVP_01", "Battleground mode", "The panel was hidden behind the guide window. It now shows in front of it or beside it." },
    }, grupos = {
      { t = "PvP Gear", "An epic piece adds the price of the blue one and its seal. If you already own the blue one, only the seal counts.", "If you lack rank or reputation, the piece shows but does not count as an upgrade within reach." },
  } } },
  { v = "10.2.4-visual-prueba05", resumen = "Equipo JcE y Equipo JcJ, cada uno en su icono, y el modo campo de batalla. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Chest_Plate03", "Equipo JcE y Equipo JcJ", "Dos iconos en la barra lateral, después de Personaje. Cada uno guarda su especialización, sus filtros y por dónde ibas, y uno no cambia al otro." },
      { "INV_BannerPVP_01", "Modo campo de batalla", "Al entrar en un campo salen su mapa, sus objetivos y quién tiene cada uno. Al salir vuelve la guía." },
      { "Spell_Holy_MagicalSentry", "Buffs en los campos de batalla", "Durante la partida el juego no deja leerlos, así que la guía ya no te dice que te faltan los que llevas puestos." },
    }, grupos = {
      { t = "Equipo", "Los dos tienen Equipo actual, Mejoras y Nivel 60, desde el nivel 1.", "Pre-banda y Banda están solo en Equipo JcE.", "En Mejoras y en Nivel 60 eliges la especialización con un clic, sin tocar la de tu ruta.", "Tus filtros de antes se conservan en los dos." },
      { t = "Personaje", "Se queda con Talentos, Hechizos y Clase." },
      { t = "Campos de batalla", "Lo que está en disputa sale primero, con el tiempo que lleva así, y una flecha te lleva a cada objetivo.", "Para mirarlos antes de entrar: el botón de Equipo JcJ, el buscador o /ga campo.", "Se apaga en Ajustes." },
  }, en = { resumen = "PvE Gear and PvP Gear, each with its own icon, and battleground mode. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Chest_Plate03", "PvE Gear and PvP Gear", "Two icons in the sidebar, right after Character. Each one keeps its own specialization, filters and place, and one never changes the other." },
      { "INV_BannerPVP_01", "Battleground mode", "When you enter a battleground you see its map, its objectives and who holds each one. The guide returns when you leave." },
      { "Spell_Holy_MagicalSentry", "Buffs in battlegrounds", "During the match the game does not let addons read them, so the guide no longer says you are missing buffs you have." },
    }, grupos = {
      { t = "Gear", "Both have Current gear, Upgrades and Level 60, from level 1.", "Pre-Raid and Raid are only in PvE Gear.", "In Upgrades and Level 60 you pick the specialization with one click, without touching the one in your route.", "Your previous filters are kept in both." },
      { t = "Character", "It keeps Talents, Spells and Class." },
      { t = "Battlegrounds", "What is contested shows first, with how long it has been that way, and an arrow takes you to each objective.", "To look at them before entering: the button in PvP Gear, the search or /ga campo.", "Turn it off in Settings." },
  } } },
  { v = "10.2.4-visual-prueba04", resumen = "Equipo de nivel 60 con el diseño nuevo, resumen al salir de una mazmorra y sugerencias de qué te conviene hacer. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Map_01", "¿Qué me conviene ahora?", "Guía › Ahora te da hasta tres sugerencias, cada una con su motivo: una mejora que ya llevas, una mazmorra, algo que entregar o reparar." },
      { "INV_Misc_Bag_08", "Resumen al salir de una mazmorra", "Jefes que han caído, misiones por entregar con su flecha y el botín que te llevas. Si mueres y sales como fantasma, espera a que termines." },
      { "INV_Chest_Plate06", "Equipo de nivel 60", "La planificación usa ya las mismas fichas, filas y filtros que el resto del addon." },
    }, grupos = {
      { t = "Mazmorras y bandas", "Cuatro grupos que se pliegan: recomendadas para ti, de tu nivel, anteriores y superiores. Cada una dice qué ganas.", "En Acceso, lo que conviene mirar antes de entrar: misiones, llave, bolsas y durabilidad.", "Lo que conviene llevar sale con iconos, y los consejos, el recorrido y los enemigos se abren con un clic.", "Si mueres y vuelves a por tu cuerpo, el modo mazmorra recuerda los jefes que ya habían caído." },
      { t = "Equipo", "En Mejoras, cada sitio se pliega con un clic en su nombre, y «Recoger todo» deja solo los nombres.", "El comparador dice «mejor» cuando una pieza mejora de verdad la tuya, y solo duda si perderías un efecto que no se puede medir." },
      { t = "Reputación", "Las facciones salen en los mismos grupos que en el juego y se pliegan con un clic." },
      { t = "Oro", "Qué vender enseña cada profesión con su icono y se pliega con un clic." },
      { t = "Talentos", "Comparar a 60 enseña con iconos lo que te falta y lo que te sobra." },
      { t = "Favoritos", "Una estrella en objetos, recetas y mazmorras. Los tienes juntos en Guía › Ahora." },
      { t = "Moverte por la ventana", "Una flecha junto al nombre de la sección vuelve a la anterior, donde la dejaste. Al reconectar, la sección vuelve con su pestaña.", "Un jefe se ve en el mapa y un objeto abre la mazmorra, la profesión o la reputación de donde sale." },
  }, en = { resumen = "Level 60 gear with the new design, a summary when you leave a dungeon and suggestions on what to do next. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Map_01", "What should I do now?", "Guide › Now gives you up to three suggestions, each with its reason: an upgrade you already carry, a dungeon, something to turn in or repair." },
      { "INV_Misc_Bag_08", "Summary when you leave a dungeon", "Bosses killed, quests to turn in with their arrow and the loot you brought out. If you die and leave as a ghost, it waits until you finish." },
      { "INV_Chest_Plate06", "Level 60 gear", "Planning now uses the same cards, rows and filters as the rest of the addon." },
    }, grupos = {
      { t = "Dungeons and raids", "Four groups that fold: recommended for you, your level, below and above. Each dungeon says what you gain.", "Under Access, what to check before you go in: quests, key, bags and durability.", "What to bring shows as icons, and tips, route and enemies open with a click.", "If you die and run back to your body, dungeon mode remembers the bosses already down." },
      { t = "Gear", "Under Upgrades, each place folds with a click on its name, and «Collapse all» leaves only the names.", "The comparison says «better» when an item really beats yours, and only hesitates if you would lose an effect it cannot measure." },
      { t = "Reputation", "Factions come in the same groups as in the game and fold with a click." },
      { t = "Gold", "What to sell shows each profession with its icon and folds with a click." },
      { t = "Talents", "Compare at 60 shows with icons what you are missing and what is extra." },
      { t = "Favorites", "A star on items, recipes and dungeons. They are all together in Guide › Now." },
      { t = "Moving around", "An arrow next to the section name takes you back to the previous one, where you left it. After relogging, the section comes back on the same tab.", "A boss opens on the map, and an item opens the dungeon, profession or reputation it comes from." },
  } } },
  { v = "10.2.4-visual-prueba03", resumen = "Las vistas del addon con el diseño nuevo de Mazmorras y bandas. Provisional: probado en simulación, no en Forever.",
    destacados = {
      { "INV_Misc_Key_10", "Mazmorras y bandas de un vistazo", "Icono, tu avance y cuántas misiones llevas hechas en cada una, sin abrir nada. Salen siempre todas, seas de la facción que seas." },
      { "INV_Chest_Plate06", "Todo con la misma ficha", "Equipo, Talentos, Hechizos, Profesiones, Reputación, Oro y Cuenta: arriba lo importante, debajo la lista, y un botón que te lleva." },
      { "INV_Misc_Map_01", "Modo mazmorra con vuelta atrás", "Si pulsas Salir, en la ficha de la mazmorra y en la guía sale un botón para volver, sin reconectar." },
    }, grupos = {
      { t = "Guía", "La tarjeta del paso enseña el retrato, la distancia y un botón para ir. Los pasos siguientes salen con su icono." },
      { t = "Mazmorras y bandas", "Lista por niveles con icono, avance y misiones hechas. Dentro, el camino de cada jefe, las misiones y el botín.", "Aparecen todas las mazmorras, también Sima Ígnea para la Alianza y Las Mazmorras para la Horda.", "El modo mazmorra, la ventana compacta y la franja tienen el diseño nuevo." },
      { t = "Personaje", "Equipo enseña el muñeco con cada ranura y separa lo que puedes mejorar ya. Talentos y Hechizos dicen lo siguiente que toca.", "Clase ordena las misiones por lo que puedes hacer a tu nivel." },
      { t = "Mundo", "Profesiones enseña lo que toca ahora y cuántos materiales te faltan. Exploración junta misiones, vuelos y zonas." },
      { t = "Cuenta", "Un personaje por fila, con sus bolsas en cuadrícula. La colección enseña en gris lo que te falta.", "En Grupo ves la cara de cada compañero y por qué paso va." },
      { t = "Ajustes", "Cada tema se ve en pequeño antes de elegirlo, y los automatismos son interruptores." },
  }, en = { resumen = "Every view of the addon with the new Dungeons and raids design. Provisional: tested in a simulation, not in Forever.",
    destacados = {
      { "INV_Misc_Key_10", "Dungeons and raids at a glance", "Icon, progress and how many quests you've done in each, without opening anything. All of them always show, whatever your faction." },
      { "INV_Chest_Plate06", "The same card everywhere", "Gear, Talents, Spells, Professions, Reputation, Gold and Account: what matters on top, the list below, and a button that takes you there." },
      { "INV_Misc_Map_01", "Dungeon mode with a way back", "If you press Leave, a button on the dungeon card and in the guide brings it back, with no relogging." },
    }, grupos = {
      { t = "Guide", "The step card shows the portrait, the distance and a button to go. The next steps have their icon." },
      { t = "Dungeons and raids", "List by level with icon, progress and quests done. Inside, the path to each boss, the quests and the loot.", "Every dungeon shows up, including Ragefire Chasm for the Alliance and The Stockade for the Horde.", "Dungeon mode, the compact window and the strip have the new design." },
      { t = "Character", "Gear shows the paper doll with each slot and sets apart what you can upgrade now. Talents and Spells say what comes next.", "Class sorts the quests by what you can do at your level." },
      { t = "World", "Professions shows what to do now and how many materials you're missing. Exploration brings together quests, flights and zones." },
      { t = "Account", "One character per row, with its bags in a grid. The collection shows what you're missing in grey.", "Group shows each companion's face and which step they're on." },
      { t = "Settings", "Each theme shows a small preview before you pick it, and automations are switches." },
  } } },
  { v = "10.2.3-alpha-integracion1", resumen = "Primera versión de integración de la 10.2.3: suma a la 10.2.2 las mejoras de profesiones y economía y las de calidad técnica. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.2-alpha-integracion1», que sigue más abajo. No cambia rutas, experiencia, coordenadas ni jefes." },
      { t = "Profesiones", "Recetas con el nombre inglés del juego en 12 casos, como Rough Sharpening Stone, Coarse Dynamite o Brilliant Smallfish.", "Pellejo curado ligero se aprende a 30, y Contacto de plata da 5 unidades.", "Con el banco cerrado, la compra estimada dice cuántas unidades de cada material viste en el banco de este personaje y cuándo. No las descuenta: abre el banco para contarlas.", "Las especializaciones de Ingeniería, Peletería y Herrería se reconocen también por su hechizo, aunque el nombre no coincida con el del juego.", "/ga compararplanes usa tu precio guardado y, si no hay, el precio de vendedor conocido de 87 materiales, y dice cuántos lo llevan. Nunca inventa un precio de subasta." },
      { t = "Novedades", "La pestaña enseña las versiones más recientes, y todas las que haya desde la última que usaste. Las anteriores se abren con la línea del final: ya no se crean unas 3.000 líneas de texto cada vez." },
      { t = "Idioma", "Con la guía en inglés, el botín del buscador dice la mazmorra en inglés, y buscar en inglés ya no encuentra palabras españolas de esa descripción." },
  }, en = { resumen = "First 10.2.3 integration build: adds the professions and economy and the technical quality improvements to 10.2.2. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.2-alpha-integracion1», listed below. No change to routes, experience, coordinates or bosses." },
      { t = "Professions", "Recipes show the game's English name in 12 cases, such as Rough Sharpening Stone, Coarse Dynamite or Brilliant Smallfish.", "Cured Light Hide is learnt at 30, and Silver Contact makes 5.", "With the bank closed, the estimated shopping list says how many of each material you saw in this character's bank, and when. They are not subtracted: open the bank to count them.", "Engineering, Leatherworking and Blacksmithing specialisations are also recognised by their spell, even when the name does not match the game's.", "/ga compararplanes uses your saved price and, if there is none, the known vendor price of 87 materials, and says how many have one. It never makes up an auction price." },
      { t = "News", "The tab shows the latest versions, plus every one since the last you used. Older ones open from the line at the bottom: about 3,000 text lines are no longer created each time." },
      { t = "Language", "With the guide in English, catalogue loot names the dungeon in English, and English searches no longer match Spanish words in that description." },
  } } },
  { v = "10.2.2-alpha-integracion1", resumen = "Primera versión de integración de la 10.2.2: une el leveo, el equipo y los talentos, y la Alpha 2 de mazmorras y bandas. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.1-alpha1», que sigue más abajo. No mueve ningún jefe de los mapas.", "Un guardado de la 10.0.1 ya no deja la guía sin ruta al entrar con un personaje de nivel alto." },
      { t = "Leveo", "Veintidós grupos de misiones cercanas se hacen juntos: en Normal, unos nueve viajes entre zonas y dos cruces de continente menos por personaje.", "Los pasos sueltos de vuelos, compras y viajes se dan por hechos solos.", "Una misión extra a medias, muy por debajo de tu nivel, ya no te manda a sus objetivos; si está lista, sigue diciéndote dónde entregarla.", "Treinta y cinco niveles mínimos de misión, según el cliente de Forever.", "Si el PNJ del paso no te ofrece la misión, la guía lo dice y puedes continuar con «Siguiente».", "Avisa de una misión de la zona cuya recompensa mejora tu equipo. En «Solo ruta» no sale.", "Un aviso y «Antes de salir» dicen qué misiones de mazmorra recoger antes de entrar y qué entregar al volver. Las mazmorras siguen siendo opcionales.", "La tarjeta de tu nivel dice si la entrada de una mazmorra pilla de camino en tu tramo o en cuál pasarás por allí.", "«Antes de salir» también cuenta tus vendas, la profesión que está cerca de su tope y, desde el nivel 48, los accesos a banda que puedes adelantar." },
      { t = "Talentos", "«Poner talentos» reconoce además los nombres que da el cliente de Forever en español.", "En Especialización puedes elegir, para tu rama, el plan de la guía o uno de leveo en solitario o en mazmorras. El de la guía sigue siendo el de siempre.", "Cada especialización dice para qué conviene, y la recomendada depende de tu estilo de ruta.", "Cada punto dice qué pide y cuántos llevas en cada rama.", "«Ahora» explica para qué sirve el siguiente talento y qué otros valen. Solo te aconseja reasignar si con tus puntos ya no llegas al talento final del plan.", "En la pestaña Talentos, una tarjeta plegada compara tus puntos con las configuraciones completas de nivel 60 para bandas, mazmorras y JcJ. No pone ningún talento." },
      { t = "Equipo", "«Mejor a tu nivel» conoce las recompensas de 739 misiones (antes 195), además de las de mazmorra, y más piezas fabricadas y de vendedor o reputación.", "Tener una especialización de fabricación, tener otra o no saberlo son tres respuestas distintas.", "«Equipo útil» ordena las mazmorras por puestos que mejoran, no por número de piezas.", "Pre-banda: 50 piezas nuevas y otro orden en 14 puestos, medido con los talentos nuevos. La ayuda de cada puesto enseña hasta tres alternativas y lo que cuesta conseguirlas.", "El anillo de Don Julio pide Exaltado con tu bando de Alterac." },
      { t = "Mazmorras y bandas", "Recorrido dibujado en 85 de las 87 plantas: 73 enteros y 12 a los que falta algún tramo. La Cumbre de Roca Negra Superior ya tiene los suyos.", "8 misiones de mazmorra nuevas y 45 que solo salían para una facción y ya salen para las dos. Cada una dice qué hay que hacer antes, a quién se entrega y si te toca por nivel, clase, profesión o reputación.", "Las misiones salen por el orden que aprovecha mejor la visita: primero las que ya puedes coger y al final las hechas.", "Los enemigos salen agrupados por lo que hay que hacer con ellos: cortar, disipar, controlar, huir de ellos o matarlos primero.", "Unos 300 consejos nuevos para tanque, sanador y daño, y el orden de las salas en todas las mazmorras y bandas abiertas.", "«Preparación» suma qué llevar: disipaciones, cortes, resistencias y llaves que de verdad se usan dentro.", "Botín de Cima Hyjal, Cavernas del Túmulo y Onyxia comparado con miles de muertes en Forever. Onyxia ya no enseña los nueve cascos de conjunto de Classic: en su lugar caen los tres yelmos corruptos.", "Rey Op ya tiene botín, con [?], y consejos. Siete objetos de Classic que nadie ha visto caer en Forever vuelven a llevar [?]." },
  }, en = { resumen = "First 10.2.2 integration build: brings together levelling, gear and talents, and the dungeons and raids Alpha 2. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.1-alpha1», listed below. No boss moves on the maps.", "A 10.0.1 save no longer leaves the guide without a route when you log in with a high-level character." },
      { t = "Levelling", "Twenty-two groups of nearby quests are done together: in Normal, about nine fewer zone trips and two fewer continent crossings per character.", "The loose flight, shopping and travel steps complete themselves.", "A half-done extra quest far below your level no longer sends you to its objectives; if it is ready, the guide still tells you where to turn it in.", "Thirty-five quest minimum levels, as the Forever client gives them.", "If the step's NPC does not offer the quest, the guide says so and you can continue with «Next».", "It points out a quest in the zone whose reward is an upgrade for you. Not shown in «Route only».", "A notice and «Before leaving» say which dungeon quests to pick up before going in and what to turn in afterwards. Dungeons remain optional.", "The card for your level says whether a dungeon entrance is on your way in this section, or in which one you will pass by.", "«Before leaving» also counts your bandages, the profession close to its cap and, from level 48, the raid access steps you can get ahead on." },
      { t = "Talents", "«Place talents» also recognizes the names the Forever client gives in Spanish.", "Under Specialization you can pick, for your spec, the guide plan or a solo or dungeon leveling plan. The guide plan is still the default.", "Each specialization says what it suits, and the recommended one depends on your route style.", "Each point says what it needs and how many you have in each tree.", "«Now» explains what the next talent does and which others also work. It only suggests a reset if your points can no longer reach the plan's final talent.", "In the Talents tab, a folded card compares your points with complete level 60 builds for raids, dungeons and PvP. It does not place any talent." },
      { t = "Gear", "«Best at your level» knows the rewards of 739 quests (195 before), plus the dungeon ones, and more crafted, vendor and reputation pieces.", "Having a crafting specialization, having another one or not knowing are three different answers.", "«Useful gear» orders dungeons by slots that improve, not by number of pieces.", "Pre-raid: 50 new pieces and a new order in 14 slots, measured with the new talents. Each slot's tooltip shows up to three alternatives and what they cost to get.", "Don Julio's ring asks for Exalted with your Alterac faction." },
      { t = "Dungeons and raids", "Route drawn on 85 of the 87 floors: 73 complete and 12 missing some stretch. Upper Blackrock Spire now has its own.", "8 new dungeon quests, and 45 that only showed for one faction now show for both. Each one says what comes first, who takes it and whether your level, class, profession or reputation allows it.", "Quests are listed in the order that makes the most of a visit: first the ones you can pick up now, last the ones already done.", "Enemies are grouped by what to do about them: interrupt, dispel, control, avoid or kill first.", "About 300 new tips for tank, healer and damage, and the room order in every open dungeon and raid.", "«Preparation» adds what to bring: dispels, interrupts, resistances and keys that are really used inside.", "Loot of Hyjal Summit, Barrow Deeps and Onyxia checked against thousands of Forever kills. Onyxia no longer lists the nine Classic set helms: the three corrupted helms drop instead.", "King Op now has loot, marked [?], and advice. Seven Classic items nobody has seen drop in Forever carry [?] again." },
  } } },
  { v = "10.2.1-alpha1", resumen = "Primera versión de pruebas de la 10.2.1: une las mejoras de leveo, el equipo de Pre-banda medido y la Alpha 3 de mazmorras y bandas. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-alpha-integracion3», con la entrada de Cima Hyjal y los arreglos críticos de leveo, que sigue más abajo. No mueve ningún jefe de los mapas." },
      { t = "Leveo", "Horda: el paso que solo se cumple dentro del Templo de Atal'Hakkar es opcional, para no frenar a quien juega en solitario.", "La posada recomendada está en la zona a la que vas, no en la de las misiones opcionales.", "El instructor solo se recomienda cuando hay algo que aprender.", "Con el juego en español, «Poner talentos» ya no se para a medias en Druida, Cazador, Sacerdote, Pícaro, Chamán y Brujo." },
      { t = "Equipo", "Pre-banda: 193 piezas nuevas de 113 objetos, con las mismas estadísticas en WoWSims Forever y en ForeverDB, y 50 puestos ordenados según lo medido.", "Cada pieza de Pre-banda dice si es fácil de conseguir, de dificultad media, difícil o si depende del azar.", "«Mejor a tu nivel» tiene en cuenta las recompensas de 167 misiones de mazmorra.", "Salen 13 candidatos que eran de otro papel, como Hand of Justice en los sanadores, y Blackhand's Breadth en Chamán restauración y Paladín sagrado." },
      { t = "Mazmorras y bandas", "Recorrido dibujado en 83 de las 87 plantas (antes 37): 61 enteros y 22 a los que falta algún tramo, que el mapa llama «recorrido parcial».", "La ayuda de cada recorrido dice hasta qué punto lo confirman las posiciones de Classic.", "En «Jefes y botín», una fila nueva despliega la preparación, el orden de las salas, los enemigos y patrullas y las recetas que sueltan.", "Consejos para tanque, sanador y daño en casi todos los jefes de las mazmorras y de las tres bandas abiertas, con los cambios que publicó Blizzard hasta el 18 de diciembre.", "600 objetos nuevos en las listas de botín, cada uno con su fuente, y 15 encuentros raros o invocados que faltaban. Salen 68 atribuciones que solo eran botín general del mundo o estaban en el jefe equivocado.", "Las habilidades de un jefe dicen si se han visto en Forever, si las cita una guía de Forever o si vienen de Classic.", "21 misiones más, el nivel desde el que se aceptan y cuáles se pueden compartir.", "Diecisiete jefes que no tenían marca ya salen en el mapa, entre ellos Lord Pythas, Skum, Meshlok y Pusillín.", "Entrada corregida: Ciudad de Dalaran." },
  }, en = { resumen = "First 10.2.1 test build: brings together the levelling improvements, the measured pre-raid gear and the dungeons and raids Alpha 3. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-alpha-integracion3», with the Hyjal Summit entrance and the critical levelling fixes, listed below. No boss moves on the maps." },
      { t = "Levelling", "Horde: the step that can only be done inside the Temple of Atal'Hakkar is optional, so solo players are not held back.", "The recommended inn is in the zone you are heading to, not the one with the optional quests.", "The trainer is only recommended when there is something to learn.", "With the game in Spanish, «Place talents» no longer stops halfway for Druid, Hunter, Priest, Rogue, Shaman and Warlock." },
      { t = "Gear", "Pre-raid: 193 new pieces from 113 items, with the same stats in WoWSims Forever and ForeverDB, and 50 slots ordered by measurement.", "Each pre-raid piece says whether it is easy to get, medium, hard or down to luck.", "«Best at your level» takes into account the rewards of 167 dungeon quests.", "13 candidates meant for another role are gone, such as Hand of Justice for healers, and Blackhand's Breadth for Restoration Shaman and Holy Paladin." },
      { t = "Dungeons and raids", "Route drawn on 83 of the 87 floors (37 before): 61 complete and 22 missing some stretch, which the map calls a «partial route».", "The tooltip of each route says how far Classic positions back it up.", "In «Bosses and loot», a new row opens the preparation, the room order, the enemies and patrols and the recipes they drop.", "Tank, healer and damage advice for nearly every boss in the dungeons and the three open raids, with the changes Blizzard published up to 18 December.", "600 new items in the loot lists, each with its source, and 15 rare or summoned encounters that were missing. 68 attributions that were just general world drops or sat on the wrong boss are gone.", "Boss abilities say whether they were seen in Forever, cited by a Forever guide or come from Classic.", "21 more quests, the level you can accept them from and which ones can be shared.", "Seventeen bosses that had no marker now show on the map, among them Lord Pythas, Skum, Meshlok and Pusillin.", "Corrected entrance: City of Dalaran." },
  } } },
  { v = "10.2.0-alpha-integracion3", resumen = "Tercera versión de integración de la 10.2.0: une en un solo addon las mejoras de leveo, los mapas Alpha 4, el equipo definitivo y las profesiones P-R58.3. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-alpha-integracion2» y de «10.2.0-mapas-alpha4», que siguen más abajo." },
      { t = "Leveo", "La guía reconoce una ruta de vuelo nueva aunque no llegues a abrir el mapa de vuelo; con eso la ruta de la Horda se completa entera.", "Si abandonas la misión de un paso, te lo saltas y entregas el resto, «Siguiente» ya no se queda atascado en ese paso.", "Los 84 destinos de clase de Ventormenta señalan el sitio correcto en el mapa de Forever.", "Once misiones guía ya no salen cuando ya tienes la misión a la que llevan.", "Nombres ingleses de PNJ y títulos de misión iguales que en la base de datos de Forever.", "Si haces algunas misiones por tu cuenta, la guía ya no se salta otras que tenías pendientes.", "Con el diario lleno, la guía ya no se queda parada en «faltan huecos».", "El código de progreso copiado durante una salida conjunta ya se puede importar." },
      { t = "Equipo", "Pícaro Asesinato: Distracting Dagger como primera opción de la mano izquierda antes de banda, con su fuente (WoWSims Forever).", "Las piezas de sello de banda avisan del canje y de lo demás que pide la misión, sin consultar al cliente al pasar el ratón.", "Tres procedencias de la lista de Pre-banda corregidas." },
      { t = "Mazmorras y bandas", "La entrada de Cima Hyjal pasa a (90, 33) en el Monte Hyjal, según Warcraft Tavern y QuestieDB." },
      { t = "Profesiones", "Alquimia: la Poción excelente de maná pide la mitad de Solea y Carolina, según los datos de Forever.", "Herrería: Piedra de pulir basta con su nombre correcto, y Botas de bronce férreas y Piedrafuerte pesada en su tramo.", "Cocina: el Omelet curiosamente sabroso pide el Huevo de raptor correcto.", "Si el juego confirma tus ventajas de profesión Legacy, la tarjeta del tramo dice cuántas tienes activas. Es opcional y no cambia el plan." },
  }, en = { resumen = "Third 10.2.0 integration build: one addon with the levelling improvements, Alpha 4 maps, final gear and P-R58.3 professions. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-alpha-integracion2» and «10.2.0-mapas-alpha4», listed below." },
      { t = "Levelling", "The guide spots a newly learned flight path even if you never open the flight map; this completes the whole Horde route.", "If you abandon a step's quest, skip that step and hand in the rest, «Next» no longer gets stuck on it.", "The 84 class destinations in Stormwind point to the right place on the Forever map.", "Eleven lead-in quests no longer show up once you already have the quest they lead to.", "English NPC names and quest titles match the Forever database.", "If you do some quests on your own, the guide no longer skips others you still had pending.", "With a full quest log, the guide no longer gets stuck on «not enough slots».", "A progress code copied during a group outing can now be imported." },
      { t = "Gear", "Assassination Rogue: Distracting Dagger as the first pre-raid off-hand choice, with its source (WoWSims Forever).", "Raid token pieces mention the exchange and whatever else the quest asks for, without querying the client on hover.", "Three pre-raid list sources corrected." },
      { t = "Dungeons and raids", "The Hyjal Summit entrance moves to (90, 33) on Mount Hyjal, per Warcraft Tavern and QuestieDB." },
      { t = "Professions", "Alchemy: Superior Mana Potion asks for half the Sungrass and Blindweed, per the Forever data.", "Blacksmithing: Rough Grinding Stone under its right name, plus Rough Bronze Boots and Heavy Weightstone in their stretch.", "Cooking: Curiously Tasty Omelet asks for the right Raptor Egg.", "If the game confirms your Legacy profession perks, the stretch card says how many are active. Optional; it does not change the plan." },
  } } },
  { v = "10.2.0-alpha-integracion2", resumen = "Segunda versión de integración de la 10.2.0: solo corrige incidencias de la primera. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-alpha-integracion1», que sigue más abajo." },
      { t = "Correcciones", "Las mejoras de equipo que salen de una misión nombran el tramo como la pestaña Guía («Nivel 12–18» en vez del título antiguo)." },
  }, en = { resumen = "Second 10.2.0 integration build: it only fixes issues found in the first one. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-alpha-integracion1», listed below." },
      { t = "Fixes", "Gear upgrades that come from a quest name the stretch like the Guide tab («Level 12–18» instead of the old title)." },
  } } },
  { v = "10.2.0-alpha-integracion1", resumen = "Primera versión de integración de la 10.2.0: une en un solo addon las correcciones de leveo, el equipo de nivel 60 y los mapas. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-alpha1» y de «10.2.0-mapas-alpha3» a «10.2.0-mapas-alpha1», que siguen más abajo, y las correcciones de leveo de la 10.1.5." },
      { t = "Leveo", "«Paso 3 de 9» cuenta solo lo que tu personaje puede hacer, igual en la ventana, la compacta y la franja.", "«Siguiente», «Atrás», el avance automático y las listas de próximos pasos siguen el mismo recorrido.", "Las opcionales se hacen agrupadas antes de salir de cada zona. Si vas corto de nivel, la guía busca otra zona con misiones de tu nivel.", "Si empiezas tarde o te saltas un paso, la guía recupera la misión que lo desbloquea.", "Rápida, Normal, Completa y Mazmorras dan recorridos distintos.", "Clarofluvial y Monte Hyjal entran como opcionales.", "Los títulos dicen «Nivel XX–XX» y debajo las zonas reales del tramo, con la actual marcada." },
  }, en = { resumen = "First integration build of 10.2.0: brings the levelling fixes, level 60 gear and the maps together in a single addon. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-alpha1» and in «10.2.0-mapas-alpha3» to «10.2.0-mapas-alpha1», listed below, plus the 10.1.5 levelling fixes." },
      { t = "Levelling", "«Step 3 of 9» only counts what your character can do, the same in the window, the compact view and the strip.", "«Next», «Back», auto-advance and the upcoming-steps lists follow the same path.", "Optional quests are grouped before you leave each zone. If you are short on level, the guide looks for another zone with quests for your level.", "If you start late or skip a step, the guide brings back the quest that unlocks it.", "Fast, Normal, Full and Dungeons now give different paths.", "Riverglades and Mount Hyjal are added as optional zones.", "Titles read «Level XX–XX», with the section's actual zones underneath and the current one highlighted." },
  } } },
  { v = "10.2.0-alpha1", resumen = "Equipo de nivel 60: la guía dice si puedes conseguir cada pieza y cómo. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.1.5-alpha1», que sigue más abajo." },
      { t = "Equipo", "Al pasar el ratón por un objetivo de nivel 60 ves qué te falta para conseguirlo: bando, reputación, profesión, misión previa o banda. Si se puede encargar o comprar, también lo dice.", "En Pre-banda, una pieza que exige banda o es del otro bando deja su sitio a otra que sí puedes conseguir, con el motivo. Black Dragonscale Boots e Idol of Health ya no salen: las dos dependen de una banda.", "Los objetivos salen con su nombre aunque el juego todavía no los haya cargado, y pasan solos al nombre de tu idioma.", "Las notas de cada objetivo dan el nivel y los efectos que las fuentes ya confirman, en vez de señalar la duda." },
  }, en = { resumen = "Level 60 gear: the guide tells you whether you can get each piece, and how. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.1.5-alpha1», listed below." },
      { t = "Gear", "Hover over a level 60 target to see what you still need to get it: faction, reputation, profession, previous quest or raid. It also says when another player can craft or sell it.", "In Pre-raid, a piece that needs a raid or belongs to the other faction gives way to one you can get, with the reason. Black Dragonscale Boots and Idol of Health are gone: both depend on a raid.", "Targets show their name even before the game has loaded them, and switch to the name in your language on their own.", "Each target's notes give the item level and effects the sources now confirm instead of pointing out the doubt." },
  } } },
  { v = "10.2.0-mapas-alpha4", resumen = "Cuarta versión de pruebas de los mapas de la 10.2.0: mazmorras y bandas repasadas una por una. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-mapas-alpha3», que sigue más abajo. No mueve ningún jefe de los mapas." },
      { t = "Mazmorras y bandas", "Más de 450 objetos nuevos en las listas de botín, vistos en Forever, y sin los 23 que estaban en un jefe equivocado, como los del General Drakkisath en Lord Valthalak.", "Ocho encuentros que faltaban: Ribbly, Plugger, Los Siete, la princesa Moira, Mor Pezuña Gris, Isalien, Lord Hel'nurath y el Forjador de martillos carmesí.", "70 misiones de mazmorra más, con quién las da, sus coordenadas y el nivel mínimo.", "Al pasar el ratón por un jefe se ven sus habilidades y qué hace cada papel: tanque, sanador, cuerpo a cuerpo y distancia. Pone cuáles se han visto en Forever.", "Cada mazmorra dice desde qué nivel se puede entrar y qué enemigos vigilar.", "Recorrido dibujado en 37 plantas. El botón «Recorrido» del mapa quita o pone la línea. Las otras 50 no lo llevan porque el camino no está acreditado.", "Niveles de nueve mazmorras y entradas de otras diez puestos al día.", "Nombres ingleses de siete jefes corregidos con los del juego." },
  }, en = { resumen = "Fourth test build of the 10.2.0 maps: every dungeon and raid reviewed. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-mapas-alpha3», listed below. No boss moves on the maps." },
      { t = "Dungeons and raids", "More than 450 new items in the loot lists, seen in Forever, and without the 23 listed on the wrong boss, such as General Drakkisath's on Lord Valthalak.", "Eight missing encounters: Ribbly, Plugger, The Seven, Princess Moira, Mor Grayhoof, Isalien, Lord Hel'nurath and the Crimson Hammersmith.", "70 more dungeon quests, with their giver, coordinates and minimum level.", "Hover a boss to see its abilities and what each role does: tank, healer, melee and ranged. It says which ones were seen in Forever.", "Each dungeon shows the level you can enter from and which enemies to watch.", "Route drawn on 37 floors. The «Route» button on the map hides or shows the line. The other 50 have none because the path is not backed by a source.", "Updated levels for nine dungeons and entrances for ten.", "English names of seven bosses corrected to match the game." },
  } } },
  { v = "10.2.0-mapas-alpha3", resumen = "Tercera versión de pruebas de los mapas de la 10.2.0. Las 87 plantas tienen ya dibujo propio. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-mapas-alpha2», que sigue más abajo. No cambia ninguna posición de jefe, entrada o escalera." },
      { t = "Mapas", "Las dos plantas de la Prisión de Alcaz y las seis del Bastión Faucenegra están dibujadas con el estilo de los demás mapas.", "Al elegir un jefe que comparte marca con otro, como Gyth, se abre la planta donde está esa marca.", "Si falta la imagen de un mapa, la guía lo avisa y deja las marcas a la vista.", "Con la guía en inglés, los títulos y rótulos de los mapas antiguos también salen en inglés." },
  }, en = { resumen = "Third test build of the 10.2.0 maps. All 87 floors now have their own drawing. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-mapas-alpha2», listed below. No boss, entrance or stairs position changes." },
      { t = "Maps", "Both floors of Alcaz Prison and all six of Blackmaw Hold are drawn in the style of the other maps.", "Picking a boss that shares its mark with another one, such as Gyth, opens the floor with that mark.", "If a map image is missing, the guide says so and keeps the marks visible.", "With the guide in English, titles and labels on the older maps are in English too." },
  } } },
  { v = "10.2.0-mapas-alpha2", resumen = "Segunda versión de pruebas de los mapas de la 10.2.0. Todos los mapas comparten ya el mismo estilo. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.2.0-mapas-alpha1», que sigue más abajo. No cambia ninguna posición de jefe, entrada o escalera." },
      { t = "Mapas", "Las bandas, Scholomance y la primera planta de Uldaman están dibujadas con el estilo de los mapas clásicos.", "La Excavación y las dos primeras plantas de la Cumbre superior ya tienen dibujo propio.", "Sima Ígnea y Bancal del Creador llevan el mismo fondo, cartela y marcas que los demás.", "Todas las calaveras son iguales.", "Alcaz y Faucenegra siguen mostrando el minimapa del juego, con el marco y las marcas de los demás mapas." },
  }, en = { resumen = "Second test build of the 10.2.0 maps. All maps now share the same style. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.2.0-mapas-alpha1», listed below. No boss, entrance or stairs position changes." },
      { t = "Maps", "The raids, Scholomance and the first floor of Uldaman are drawn in the style of the classic maps.", "The Excavation Site and the first two floors of Upper Blackrock Spire now have their own drawing.", "Ragefire Chasm and The Shaper's Terrace use the same background, title plate and marks as the rest.", "All boss skulls look the same.", "Alcaz and Blackmaw still show the game's minimap, with the frame and marks of the other maps." },
  } } },
  { v = "10.2.0-mapas-alpha1", resumen = "Primera versión de pruebas de los mapas de la 10.2.0. Añade los mapas de las bandas y corrige los de las mazmorras. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.1.5-alpha1», que sigue más abajo." },
      { t = "Bandas", "Las ocho bandas de la guía tienen mapa: Guarida de Onyxia, Núcleo de Magma, Guarida Alanegra, Zul'Gurub, las dos de Ahn'Qiraj, Cavernas del Túmulo y Cima Hyjal.", "Cavernas del Túmulo y Cima Hyjal recuperan sus botones Mapa y Entrada." },
      { t = "Mazmorras", "Prisión de Alcaz, Bastión Faucenegra, la parte superior de Cumbre de Roca Negra y la Excavación muestran el minimapa del propio juego con los jefes encima.", "Scholomance y la primera planta de Uldaman están dibujadas de nuevo.", "49 jefes estaban mal situados en los mapas, casi siempre con el nombre de otro. Se han corregido y 45 más tienen marca por primera vez.", "Krol'dok y la Ciudad Sumergida ya marcan a sus jefes. Las posiciones siguen siendo orientativas." },
  }, en = { resumen = "First test build of the 10.2.0 maps. Adds the raid maps and corrects the dungeon ones. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.1.5-alpha1», listed below." },
      { t = "Raids", "All eight raids in the guide have a map: Onyxia's Lair, Molten Core, Blackwing Lair, Zul'Gurub, both Ahn'Qiraj raids, Barrow Deeps and Hyjal Summit.", "Barrow Deeps and Hyjal Summit get their Map and Entrance buttons back." },
      { t = "Dungeons", "Alcaz Prison, Blackmaw Hold, Upper Blackrock Spire and the Excavation Site show the game's own minimap with the bosses on top.", "Scholomance and the first floor of Uldaman have been redrawn.", "49 bosses were misplaced on the maps, mostly under another boss's name. They are fixed, and 45 more are marked for the first time.", "Krol'dok and the Drowned City now mark their bosses. Positions are still approximate." },
  } } },
  { v = "10.1.5-alpha1", resumen = "Primera versión de pruebas de la 10.1.5: une las correcciones de la 10.1.1 (hasta su Alpha 11) con el desarrollo de equipo de nivel 60 de la 10.1.5. Provisional: sin pruebas en Forever.", grupos = {
      { t = "Contenido", "Incluye todo lo de «10.1.5-dev» y de «10.1.1-alpha11» a «10.1.1-alpha1», que siguen más abajo." },
      { t = "Equipo", "En «Planificar nivel 60», los objetivos que reutilizan la lectura del cliente conservan su icono." },
  }, en = { resumen = "First 10.1.5 test build: combines the 10.1.1 fixes (up to its Alpha 11) with the 10.1.5 level 60 gear development. Provisional: not tested in Forever.", grupos = {
      { t = "Contents", "Includes everything in «10.1.5-dev» and in «10.1.1-alpha11» to «10.1.1-alpha1», listed below." },
      { t = "Gear", "In “Plan level 60”, targets that reuse the client's reading keep their icon." },
  } } },
  { v = "10.1.5-dev", resumen = "Desarrollo de equipo de nivel 60. Los objetivos siguen siendo provisionales.", grupos = {
      { t = "Auditoría", "En Ajustes > Avanzado > Datos puedes activar la auditoría de 678 objetos. Se pausa en combate y guarda las lecturas aparte. Puedes reanudarla o borrar solo sus datos." },
      { t = "Equipo", "La comparación conserva los atributos legibles si falla parte de la consulta. Verás los DPS calculados sin puntuar, posibles cambios de bonificación de conjunto y avisos sobre atributos en disputa y materiales de banda.", "Los avisos de equipo consumen menos memoria. Al pasar el ratón por un objetivo, verás si las fuentes discrepan sobre su nivel, si algún efecto depende del enemigo o si la pieza de Hyjal puede requerir un canje.", "Verás la especialización usada al comparar equipo. La guía reconoce más requisitos de nivel en español, comprueba las bonificaciones mixtas de daño y sanación y avisa si el cambio de pieza afecta a un encantamiento sin valorar.", "El comparador revisa las dos columnas del tooltip y reconoce más bonificaciones fijas sin sumarlas dos veces. Si una pieza tarda en cargar, la guía vuelve a comprobar la recompensa mientras el diálogo siga abierto.", "El tooltip, el botín y las recompensas comparan las mismas piezas. Verás cuándo faltan datos y cuándo solo se puede calcular una parte de la puntuación. Una moneda distingue la recompensa sugerida para vender.", "El comparador comprueba objetivos completos de nivel 60 y distingue las piezas equipadas de las que están en las bolsas cuando dispone de lecturas verificadas. El cálculo interno de costes JcJ separa honor, marcas y sellos y descuenta las copias disponibles de cada arma. Una oferta sin verificar deja el coste pendiente. El motor distingue las bonificaciones compartidas al cambiar de conjunto y deja pendientes las reglas de acumulación desconocidas.", "La guía reutiliza el nombre, el enlace y la calidad leídos del cliente al mostrar los objetivos. Al planificar desde el nivel 1, verás cuándo un arma de dos manos deja sin uso la mano secundaria.", "El motor comprueba las combinaciones de armas, los efectos de conjunto y el contexto de los límites antes de comparar. Las configuraciones con datos incompletos quedan pendientes." },
    }, en = { resumen = "Level 60 gear in development. Targets remain provisional.", grupos = {
      { t = "Audit", "In Settings > Advanced > Data you can start an optional audit of 678 items. It pauses in combat and stores readings separately. You can resume it or delete only its data." },
      { t = "Gear", "Gear comparisons keep readable stats when a query is incomplete. You can see calculated DPS without scoring it, possible changes in set bonuses, and notes on disputed stats and raid materials.", "Gear notices use less memory. Hover over a gear target to see conflicting item levels, effects that depend on the enemy type, and possible token exchanges in Hyjal.", "Gear comparisons show the specialization used, recognize more level requirements in Spanish, check mixed healing and damage bonuses, and flag unscored enchantment changes.", "Gear comparisons check both tooltip columns and recognize more permanent bonuses without double counting. If an item takes time to load, the guide checks the reward again while the dialogue is open.", "Tooltips, loot and quest rewards compare the same items. You can see when data is missing or only part of the score can be calculated. A coin marks the reward suggested for sale.", "The comparison engine checks full level 60 sets and distinguishes equipped pieces from those in bags when verified readings are available. The internal PvP cost calculation tracks honor, marks and seals separately and accounts for each weapon copy you already own. Unverified offers leave the cost pending. The engine tracks shared bonuses when switching sets and leaves unknown stacking rules pending.", "The guide reuses the name, link and quality read from the client when displaying targets. When planning from level 1, you can see when a two-handed weapon leaves no room for an off-hand item.", "The engine checks weapon combinations, set effects and the context of stat caps before comparing gear. Incomplete configurations remain pending." },
    } } },
  { v = "10.1.1-alpha11", resumen = "Undécima versión de pruebas de la 10.1.1: correcciones pequeñas encontradas al ampliar las pruebas a todas las clases y razas.", grupos = {
      { t = "Avisos", "«¡Objetivo listo!» dice a quién entregar la misión, y ya no nombra a veces una entregada.", "A los brujos les dice que consigan fragmentos de alma con Drenar alma, no que los compren.", "Los avisos de comida, reactivos, munición y piedra de hogar salen también si el juego solo trae sus funciones nuevas de objetos.", "Si el juego rechaza los talentos y deja cambios sin aplicar, la guía dice qué hacer.", "Con talentos tuyos que la guía no conoce, el plan ya no se queda a medias. «Poner talentos» lo dice cuando no puede leer tu árbol." },
      { t = "Pantalla", "Los títulos en mayúsculas ponen también las tildes y la ñ.", "En Exploración, pulsar una zona de «Tu viaje» vuelve a enseñar sus misiones.", "«Restablecer esta pestaña» deja como al principio todos sus ajustes.", "Los druidas Skyborne ven Forma acuática y Curar veneno en los filtros de Hechizos, y los brujos, Invocar íncubo.", "Los kilómetros llevan coma decimal en español." },
      { t = "Guardado", "Si el guardado tiene campos dañados, los paneles de sección y de resumen ya no dan error." },
  }, en = { resumen = "Eleventh 10.1.1 test build: small fixes found while extending the tests to every class and race.", grupos = {
      { t = "Notices", "«Objective ready!» says who to turn the quest in to, and no longer names one you already turned in.", "Warlocks are told to get soul shards with Drain Soul instead of buying them.", "The food, reagent, ammo and hearthstone notices also work if the game only has its new item functions.", "If the game rejects your talents and leaves changes unapplied, the guide says what to do.", "With talents of yours that the guide doesn't know, the plan no longer stops halfway. The button that places your talents says so when it can't read your tree." },
      { t = "Display", "In English, words that were still in Spanish are now translated, five new dungeons use their official names and your pet's happiness is no longer swapped.", "In Exploration, clicking a zone in «Your journey» shows its quests again.", "«Reset this tab» restores all of its settings.", "Skyborne druids see Aquatic Form and Cure Poison in the Spells filters, and warlocks see Summon Incubus." },
      { t = "Saved data", "If the saved data has damaged fields, the section and summary panels no longer show an error." },
  } } },
  { v = "10.1.1-alpha10", resumen = "Décima versión de pruebas de la 10.1.1: los textos largos ya no se cortan en Equipo, la Guía y Grupo, y dos mapas de mazmorra ocupan la mitad.", grupos = {
      { t = "Textos", "Si no caben en su sitio, el nombre de un objeto recomendado o de una misión, los títulos de Equipo y el paso de tus compañeros siguen en otra línea en vez de cortarse; el título de la sección baja un poco la letra. Los resúmenes recortados ya no acaban a veces en un cuadro raro. La nota de «Me falta XP» ya no se sale de la ventana estrecha." },
      { t = "Mapas", "Los dibujos de la Sima Ígnea y del Bancal del Creador se guardan comprimidos, como los demás: mismo tamaño y mismas posiciones, y la descarga instalada ocupa 1 MB menos." },
      { t = "Rutas propias", "Volver de una ruta propia a la guía ya no pierde el paso en que la dejaste ni tus notas, aunque sigas con la ventana abierta antes de recargar." },
  }, en = { resumen = "Tenth 10.1.1 test build: long texts are no longer cut off in Gear, the Guide and Group, and two dungeon maps take half the space.", grupos = {
      { t = "Texts", "When they do not fit, the name of a recommended item or a quest, the Gear titles and your companions' step continue on another line instead of being cut off; the section title uses slightly smaller letters. Shortened summaries no longer end in an odd box sometimes. The «I need XP» note no longer runs out of a narrow window." },
      { t = "Maps", "The Ragefire Chasm and Maker's Terrace drawings are now stored compressed, like the others: same size and same positions, and the installed addon takes 1 MB less." },
      { t = "Custom routes", "Going back from a custom route to the guide no longer loses the step where you left it or your notes, even if you keep the window open before reloading." },
  } } },
  { v = "10.1.1-alpha9", resumen = "Novena versión de pruebas de la 10.1.1: lista de compra de materiales por vendedor y misiones de tu ruta que suben cada reputación.", grupos = {
      { t = "Materiales", "En «Materiales para futuras misiones», si te falta algo que se vende, una línea dice a qué vendedor ir y qué comprarle, agrupado para hacer las menos paradas posibles. Datos de QuestieDB para Forever, sin comprobar en el juego; las existencias pueden ser limitadas." },
      { t = "Reputación", "La ficha de cada facción dice cuántas misiones de tu ruta la suben, cuántas te quedan y cuánta reputación dan, y nombra las cinco siguientes desde tu paso. Datos de QuestieDB para Forever (sobre todo de partidas reales), sin comprobar en el juego; valores base, sin bonificaciones." },
  }, en = { resumen = "Ninth 10.1.1 test build: a shopping list of materials by vendor and the route quests that raise each reputation.", grupos = {
      { t = "Materials", "In «Materials for future quests», if you are missing something that is sold, a line says which vendor to visit and what to buy, grouped to make as few stops as possible. Data from QuestieDB for Forever, not verified in game; stock may be limited." },
      { t = "Reputation", "Each faction's card says how many of your route quests raise it, how many are left and how much reputation they give, and names the next five from your step. Data from QuestieDB for Forever (mostly from real play), not verified in game; base values, without bonuses." },
  } } },
  { v = "10.1.1-alpha8", resumen = "Octava versión de pruebas de la 10.1.1: la búsqueda lleva a la pestaña de cada resultado, el aviso del diario nombra las misiones grises, Cuenta › Hoy dice qué secciones te llevan más tiempo y puedes compartir los materiales de un tramo de profesión.", grupos = {
      { t = "Búsqueda", "En el buscador, un resultado de botín abre su mazmorra en el jefe que lo suelta y un material abre su profesión, si la tienes aprendida. Si no hay a dónde ir, se abre el objeto como antes. Los resultados no cambian." },
      { t = "Diario de misiones", "Cuando el diario está lleno o casi lleno, el aviso nombra hasta tres misiones grises (de nivel bajo) que no hacen falta para tu ruta, sus cadenas, las opcionales, las mazmorras ni sus recompensas. Solo informa: nunca te pide que abandones nada." },
      { t = "Cuenta › Hoy", "Nuevo bloque con las cinco secciones de la ruta en las que llevas más tiempo activo, con el tiempo inactivo aparte (ausente o cinco minutos sin hacer nada). Solo mientras subes de nivel." },
      { t = "Profesiones", "La tarjeta del tramo actual tiene un botón «Compartir en el chat» que envía sus materiales al grupo o a la hermandad, en tres mensajes como mucho. Solo se envía al pulsarlo." },
  }, en = { resumen = "Eighth 10.1.1 test build: search takes you to each result's tab, the quest log notice names grey quests, Account › Today shows which sections take you longest, and you can share a profession range's materials.", grupos = {
      { t = "Search", "In the search, a loot result opens its dungeon at the boss that drops it and a material opens its profession, if you have learned it. If there is nowhere to go, the item opens as before. The results do not change." },
      { t = "Quest log", "When your quest log is full or almost full, the notice names up to three grey (low level) quests that are not needed for your route, its chains, optional quests, dungeons or their rewards. It only informs: it never asks you to abandon anything." },
      { t = "Account › Today", "New block with the five route sections where you have spent the most active time, with idle time apart (away, or five minutes doing nothing). Only while you level up." },
      { t = "Professions", "The current range card has a «Share in chat» button that sends its materials to your party or guild, in three messages at most. It is only sent when you click it." },
  } } },
  { v = "10.1.1-alpha7", resumen = "Séptima versión de pruebas de la 10.1.1: botones que se leen enteros, más ayudas al pasar el ratón y un resumen «Antes de salir» más completo en ciudades y posadas.", grupos = {
      { t = "Interfaz", "Los botones de profesiones y «Llevarme al intendente» se ensanchan si su nombre no cabe. El botón para plegar el gráfico de Cuenta › Hoy es más fácil de pulsar y se ve igual.", "Ayuda al pasar el ratón en Poner (talentos), Llevarme y Ver ficha (mazmorras), Ver (tarjetas de nivel 60), Acceso, Metas personales, Editar y Llevarme al intendente." },
      { t = "Antes de salir", "En una ciudad o posada, el aviso «Antes de salir» cuenta también si tienes que reparar y si hay hechizos por aprender." },
      { t = "Correcciones", "Al pulsar el aviso «Antes de salir» se abre la lista de la zona, como debía (antes abría la preparación de mazmorras)." },
      { t = "Mantenimiento", "Cinco partes grandes del código (Oro › Ahorro, Hoy, Hechizos, el aviso de pantalla y los materiales de ruta) se han reorganizado en piezas más pequeñas. Lo que ves es exactamente lo mismo." },
  }, en = { resumen = "Seventh 10.1.1 test build: buttons that show their full text, more mouseover help and a fuller «Before leaving» summary in cities and inns.", grupos = {
      { t = "Interface", "Profession buttons and «Take me to the quartermaster» widen when their name does not fit. The button that folds the chart in Account › Today is easier to click and looks the same.", "Mouseover help on Place (talents), Take me and Details (dungeons), View (level 60 cards), Attunement, Personal goals, Edit and Take me to the quartermaster." },
      { t = "Before leaving", "In a city or inn, the «Before leaving» notice also counts repairs and spells to learn." },
      { t = "Fixes", "Clicking the «Before leaving» notice opens the zone list, as intended (it used to open the dungeon preparation)." },
      { t = "Maintenance", "Five large parts of the code (Gold › Savings, Today, Spells, the screen notice and route materials) were reorganized into smaller pieces. What you see is exactly the same." },
  } } },
  { v = "10.1.1-alpha6", resumen = "Sexta versión de pruebas de la 10.1.1: más pruebas automáticas y una parte de la búsqueda reorganizada por dentro; lo que ves no cambia.", grupos = {
      { t = "Mantenimiento", "La parte del catálogo de la búsqueda se ha reorganizado en piezas más pequeñas para que sea más fácil de revisar y probar. Los resultados son exactamente los mismos." },
  }, en = { resumen = "Sixth 10.1.1 test build: more automated tests and part of the search reorganized internally; nothing you see changes.", grupos = {
      { t = "Maintenance", "The catalog part of the search was reorganized into smaller pieces so it is easier to review and test. The results are exactly the same." },
  } } },
  { v = "10.1.1-alpha5", resumen = "Quinta versión de pruebas de la 10.1.1: búsquedas más rápidas y una posición dañada de la guía se repara sola.", grupos = {
      { t = "Rendimiento", "La búsqueda (el botón Buscar y /ga buscar) tarda mucho menos: los nombres ya comparados se recuerdan y los objetos que el juego aún no conoce no se vuelven a pedir en cada tecla. A nivel 60 la guía consulta menos veces el diario al repintarse.",
        "Se han quitado traducciones repetidas; los textos que ves no cambian." },
      { t = "Correcciones", "Si otro addon o un /run deja la guía en una sección o un paso que no existen, se repara al momento como al entrar en el juego, en lugar de quedarse sin paso hasta recargar. Queda anotado en las incidencias." },
  }, en = { resumen = "Fifth 10.1.1 test build: faster searches, and a damaged guide position repairs itself.", grupos = {
      { t = "Performance", "Search (the Search button and /ga buscar) is much faster: names already compared are remembered, and items the game does not know yet are not requested again on every keystroke. At level 60 the guide reads the quest log fewer times when it redraws.",
        "Duplicate translations were removed; the texts you see do not change." },
      { t = "Fixes", "If another addon or a /run leaves the guide on a section or step that does not exist, it is repaired at once, as when entering the game, instead of staying without a step until reload. It is recorded in the incidents." },
  } } },
  { v = "10.1.1-alpha4", resumen = "Cuarta versión de pruebas de la 10.1.1: la flecha, el minimapa y las zonas trabajan menos en cada fotograma.", grupos = {
      { t = "Rendimiento", "La flecha, el minimapa, las zonas y el botón del objeto de misión ya no repiten el cálculo del paso actual varias veces en el mismo fotograma: comparten el primero. Se recalcula en cuanto cambia algo (diario, bolsas, nivel, zona, paso o destino)." },
  }, en = { resumen = "Fourth 10.1.1 test build: the arrow, minimap and zones do less work each frame.", grupos = {
      { t = "Performance", "The arrow, minimap, zones and quest item button no longer repeat the current step calculation several times in the same frame: they share the first one. It is recalculated as soon as something changes (quest log, bags, level, zone, step or destination)." },
  } } },
  { v = "10.1.1-alpha3", resumen = "Tercera versión de pruebas de la 10.1.1: menos trabajo en segundo plano con la ventana cerrada.", grupos = {
      { t = "Rendimiento", "Con la ventana cerrada, el brillo de la barra de ruta y las distancias del panel Guía dejan de calcularse; vuelven en cuanto abres la ventana." },
  }, en = { resumen = "Third 10.1.1 test build: less background work while the window is closed.", grupos = {
      { t = "Performance", "While the window is closed, the route bar shine and the Guide panel distances are no longer updated; they come back as soon as you open the window." },
  } } },
  { v = "10.1.1-alpha2", resumen = "Segunda versión de pruebas de la 10.1.1: guardados más robustos, un texto en inglés que no cabía y mantenimiento interno.", grupos = {
      { t = "Guardados", "Si el dato de la ruta del archivo de guardado está dañado, la guía conserva tu sección y tu paso en lugar de volver al principio de la sección de tu nivel o de no cargarse." },
      { t = "Interfaz", "En inglés, la nota de la flecha verde de Equipo es más corta y ya cabe con la ventana mínima." },
      { t = "Interno", "Más margen técnico en el archivo principal y código sin uso quitado. No cambia nada de lo que ves." },
  }, en = { resumen = "Second 10.1.1 test build: sturdier saved data, an English text that did not fit and internal maintenance.", grupos = {
      { t = "Saved data", "If the route entry in your saved data is damaged, the guide keeps your section and step instead of going back to the start of your level's section or not loading." },
      { t = "Interface", "In English, the green-arrow note in Gear is shorter and now fits in the smallest window." },
      { t = "Internal", "More technical headroom in the main file and unused code removed. Nothing you see changes." },
  } } },
  { v = "10.1.1-alpha1", resumen = "Primera versión de pruebas de la 10.1.1: correcciones de las pruebas reales de RC3 en Equipo y Cuenta.", grupos = {
      { t = "Equipo", "En «Planificar nivel 60», cada objetivo lleva el icono del objeto (un signo de interrogación hasta que el cliente lo carga). Cuando llegan los nombres de varios objetos, la lista se actualiza una sola vez en lugar de una vez por objeto. La advertencia de objetivos provisionales y las notas de la planificación ya no salen cortadas en ventanas estrechas: cada frase va en su línea." },
      { t = "Cuenta", "La línea horizontal del pie ya no cruza la vista Hoy al cambiar el tamaño de la ventana." },
  }, en = { resumen = "First 10.1.1 test build: fixes from the RC3 real-client tests in Gear and Account.", grupos = {
      { t = "Gear", "In “Plan level 60”, each target shows its item icon (a question mark until the client loads it). When several item names arrive, the list updates once instead of once per item. The provisional-targets notice and the planning notes are no longer cut off in narrow windows: each sentence gets its own line." },
      { t = "Account", "The footer line no longer crosses the Today view when you resize the window." },
  } } },
  { v = "10.1.0", resumen = "Versión pública: equipo y objetivos de nivel 60, planificación desde cualquier nivel, rutas revisadas y mejoras de calidad de vida en toda la guía.", grupos = {
      { t = "Nivel 60", "Nueva guía de nivel 60: equipo, visitas, accesos a bandas, reputaciones, profesiones, oro y colecciones. En Personaje › Equipo puedes planificar el equipo de nivel 60 desde cualquier nivel y para cualquier especialización de tu clase, en Pre-banda, Banda y JcJ, sin cambiar tu nivel ni tu especialización. Los objetivos (piezas de conjunto, botín directo de banda y candidatos de Pre-banda) son provisionales: nunca se presentan como BiS." },
      { t = "Equipo", "La planificación se muestra sola, a toda altura, con filas legibles y un aviso general de que son objetivos provisionales. Selector desplegable de ranura, «Solo pendientes» y ranuras sin objetivo; la guía recuerda la modalidad y los filtros. Cada objetivo dice si ya lo llevas, si está en bolsas o banco o si te falta; Mayús + clic lo enlaza en el chat. Tooltips más cortos que solo comparan con lo equipado si pulsas Mayús. En el leveo, anillos y abalorios sin repetir objetos únicos." },
      { t = "Leveo y guía", "Una ruta por facción con inicio por zona y nivel real de misión. «< Atrás» justo después de «Siguiente >» deshace el avance. Progreso de la sección en la barra, etiqueta «Paso opcional», aviso de diario lleno o casi lleno y materiales separados en lo que tienes, lo que falta y lo que no se puede confirmar." },
      { t = "Oro y ahorro", "Metas de ahorro propias: añadir, editar, quitar con confirmación, ordenar y ocultar las completadas, con porcentaje, oro que falta y tiempo estimado. Oro total, reservado y disponible. El precio de serie de la doble especialización pasa a 50 oros (se conserva el tuyo si lo cambiaste)." },
      { t = "Cuenta", "XP que falta y tiempo estimado para subir. Oro neto por sesión frente a la anterior, en tres filas. Hoy por personaje y personajes ordenables por nivel, oro o tiempo jugado, con la antigüedad de bolsas y banco." },
      { t = "Ajustes e interfaz", "«Restablecer esta pestaña» y «Restablecer posición y tamaño de la ventana», con confirmación. Más ayudas en botones, filtros recordados y bloques plegables." },
      { t = "Guardados y rendimiento", "Se conserva tu progreso: copias de seguridad y migración automática de rutas y estadísticas. Inicio y búsquedas más rápidos y consultas de objetos limitadas por fotograma." },
  }, en = { resumen = "Public release: level 60 gear and goals, planning from any level, revised routes and quality-of-life improvements across the guide.", grupos = {
      { t = "Level 60", "New level 60 guide: gear, visits, raid access, reputations, professions, gold and collections. In Character › Gear you can plan your level 60 gear from any level and for any specialization of your class, for Pre-Raid, Raid and PvP, without changing your level or specialization. Targets (set pieces, direct raid drops and pre-raid candidates) are provisional: they are never presented as BiS." },
      { t = "Gear", "The plan is shown on its own, using the full height, with readable rows and a general notice that targets are provisional. Slot dropdown, “Missing only” and slots without a target; the guide remembers the mode and filters. Each target says whether you wear it, have it in your bags or bank, or still need it; Shift-click links it in chat. Shorter tooltips that only compare with your equipped item when you hold Shift. While leveling, rings and trinkets do not repeat unique items." },
      { t = "Leveling and guide", "One route per faction with regional starts and actual quest levels. “< Back” right after “Next >” undoes the advance. Section progress on the bar, “Optional step” tag, quest log full or almost full notice, and materials split into what you have, what is missing and what cannot be confirmed." },
      { t = "Gold and savings", "Custom savings goals: add, edit, remove with confirmation, reorder and hide completed ones, with percentage, gold left and estimated time. Total, reserved and available gold. The default dual spec price is now 50 gold (yours is kept if you changed it)." },
      { t = "Account", "XP left and estimated time to level. Net gold per session against the previous one, in three rows. Today by character, and characters sortable by level, gold or time played, with how old their bag and bank data is." },
      { t = "Settings and interface", "“Reset this tab” and “Reset window position and size”, with confirmation. More button tooltips, remembered filters and collapsible blocks." },
      { t = "Saved data and performance", "Your progress is kept: backups and automatic migration of routes and statistics. Faster startup and searches, and item lookups capped per frame." },
  } } },
  { v = "10.1.0-rc3", resumen = "Tercera candidata para pruebas en Forever: correcciones de las pruebas reales de RC2 en Equipo y Cuenta.", grupos = {
      { t = "Equipo", "Con «Planificar nivel 60» la pestaña solo muestra la planificación: sin el muñeco, lo que llevas ni las mejoras de tu nivel, y la lista aprovecha todo el alto. Filas más legibles (nombre con su calidad, tipo de objetivo Tier, Banda, Pre-banda o JcJ y una segunda línea si no cabe) y una sola advertencia general de que son objetivos provisionales. El tooltip de cada objetivo es más corto y ordenado, se abre hacia el lado con más sitio y solo compara con lo equipado si pulsas Mayús. El filtro de ranura es ahora un desplegable para elegir la ranura directamente." },
      { t = "Cuenta", "La comparación de oro neto entre sesiones sale en tres filas (sesión actual, anterior y diferencia) que se ajustan al ancho de la ventana." },
  }, en = { resumen = "Third release candidate for testing in Forever: fixes from the real RC2 tests in Gear and Account.", grupos = {
      { t = "Gear", "With “Plan level 60” the tab only shows the plan: no character model, worn gear or upgrades for your level, and the list uses the full height. More readable rows (name in its quality color, target type Tier, Raid, Pre-Raid or PvP and a second line when needed) and a single general warning that targets are provisional. Each target's tooltip is shorter and ordered, opens towards the side with more room and only compares with your equipped item when you hold Shift. The slot filter is now a dropdown to pick a slot directly." },
      { t = "Account", "The net gold comparison between sessions now shows in three rows (current session, previous session and difference) that fit the window width." },
  } } },
  { v = "10.1.0-rc2", resumen = "Segunda candidata para pruebas en Forever: planificar el nivel 60 y mejoras de calidad de vida en Equipo, Oro, Guía, Cuenta y Ajustes.", grupos = {
      { t = "Nivel 60", "En Personaje › Equipo puedes planificar el equipo de nivel 60 desde cualquier nivel y para cualquier especialización de tu clase, sin cambiar tu nivel ni tu especialización. Se ven todos los objetivos a la vez. Los candidatos de Pre-banda siguen siendo provisionales, nunca BiS." },
      { t = "Equipo", "Mayús + clic enlaza el objeto en el chat. Cada objetivo dice si ya lo llevas puesto, si está en tus bolsas o en el banco (según la última vez que lo abriste), si te falta o si no se sabe. Puedes filtrar por ranura y ver solo lo que falta; la guía recuerda la modalidad y los filtros. El nivel requerido se marca en rojo y la ayuda distingue mejoras inmediatas de objetivos futuros. En el leveo, los anillos y abalorios no repiten un objeto único." },
      { t = "Oro", "En Ahorro: restablecer las metas de serie, confirmar antes de quitar una meta, ocultar las completadas, subir y bajar tus metas, porcentaje y oro que falta, tiempo estimado con el ritmo de la sesión (N/D si no hay datos) y oro total, reservado y disponible." },
      { t = "Guía", "«< Atrás» justo después de «Siguiente >» te devuelve exactamente al paso donde estabas, sin tocar misiones ni marcas. La barra muestra también el progreso de la sección. Los avisos y el bloque de materiales recuerdan si los dejaste abiertos o cerrados (los urgentes vuelven a salir abiertos). Etiqueta «Paso opcional» en los pasos que la ruta marca como opcionales. Aviso visible cuando el diario está lleno o casi lleno (límite 40). Los materiales separan lo que tienes, lo que falta y lo que no se puede confirmar." },
      { t = "Cuenta", "XP que falta y tiempo estimado para subir con el ritmo de la sesión (N/D si hay pocos datos). Comparativa de oro con la sesión anterior. Hoy puede verse por personaje. Personajes ordenables por nivel, oro o tiempo jugado, con la antigüedad de sus bolsas y banco." },
      { t = "Ajustes", "Cada pestaña de Ajustes tiene «Restablecer esta pestaña», con confirmación, que no toca el idioma, tus guardados ni otras pestañas. En General, «Restablecer posición y tamaño de la ventana». Más ayudas en botones poco claros, Exploración recuerda su vista, el gráfico de Hoy se puede plegar y los mensajes de confirmación no se repiten." },
  }, en = { resumen = "Second release candidate for testing in Forever: level 60 planning and quality-of-life improvements in Gear, Gold, Guide, Account and Settings.", grupos = {
      { t = "Level 60", "In Character › Gear you can plan your level 60 gear from any level and for any specialization of your class, without changing your level or specialization. All targets are shown at once. Pre-raid candidates stay provisional, never BiS." },
      { t = "Gear", "Shift-click links the item in chat. Each target says whether you are wearing it, have it in your bags or in your bank (as of the last time you opened it), still need it, or whether that is unknown. You can filter by slot and show only what is missing; the guide remembers the mode and the filters. Required level is shown in red and the tooltip tells immediate upgrades from future targets. While levelling, rings and trinkets never repeat a unique item." },
      { t = "Gold", "In Savings: restore default goals, confirm before removing a goal, hide completed goals, move your goals up and down, percentage and gold left, estimated time at the session rate (N/A without data) and total, reserved and available gold." },
      { t = "Guide", "“< Back” right after “Next >” takes you back to exactly the step you were on, without touching quests or marks. The bar also shows section progress. Notices and the materials block remember whether you left them open or closed (urgent ones open again). “Optional step” tag on steps the route marks as optional. Visible notice when the quest log is full or almost full (40 limit). Materials separate what you have, what is missing and what cannot be confirmed." },
      { t = "Account", "XP left and estimated time to level at the session rate (N/A with too little data). Gold comparison with the previous session. Today can be filtered by character. Characters can be sorted by level, gold or time played, with how old their bag and bank data is." },
      { t = "Settings", "Each Settings tab has “Reset this tab”, with confirmation, which leaves the language, your saved data and other tabs alone. In General, “Reset window position and size”. More tooltips on unclear buttons, Exploration remembers its view, the Today chart can be collapsed and confirmation messages do not repeat." },
  } } },
  { v = "10.1.0-rc1", resumen = "Candidata para pruebas en Forever: precio de la doble especialización y objetivos de botín de banda en Equipo.", grupos = {
      { t = "Oro", "El precio de serie de la doble especialización pasa de 10 a 50 oros. Si lo habías cambiado en Ajustes › Datos, se conserva tu precio." },
      { t = "Nivel 60", "Equipo añade objetivos provisionales de botín directo de banda, también armas, joyas, capas y escudos, junto a las piezas de conjunto. Se marcan como «Provisional · banda» y no son BiS ni mejoras confirmadas." },
  }, en = { resumen = "Release candidate for testing in Forever: dual spec price and raid drop targets in Gear.", grupos = {
      { t = "Gold", "The default dual spec price goes from 10 to 50 gold. If you changed it in Settings › Data, your price is kept." },
      { t = "Level 60", "Gear adds provisional direct raid drop targets, including weapons, jewellery, cloaks and shields, alongside set pieces. They are marked “Provisional · raid” and are not BiS or confirmed upgrades." },
  } } },
  { v = "10.1.0-beta2", resumen = "Segunda beta para pruebas en Forever: guía, Cuenta, ahorro y datos de equipo.", grupos = {
      { t = "Guía", "Los materiales y paradas de la ruta aparecen después de la misión actual, en un bloque plegable, y se leen con más separación." },
      { t = "Cuenta", "Hoy y Semana ya no desbordan los importes de oro ni los textos de sesiones." },
      { t = "Oro", "En Ahorro puedes quitar tus metas y editar el nombre y el importe de cualquier meta, también las de serie." },
      { t = "Nivel 60", "Equipo amplía los objetivos provisionales. Siguen sin presentarse como BiS." },
  }, en = { resumen = "Second beta for testing in Forever: guide, Account, savings and gear data.", grupos = {
      { t = "Guide", "Route materials and town stops now appear after the current quest, in a collapsible block, with more spacing." },
      { t = "Account", "Today and Week no longer overflow gold amounts or session text." },
      { t = "Gold", "In Savings you can remove your goals and edit the name and amount of any goal, including the default ones." },
      { t = "Level 60", "Gear has more provisional targets. They are still not presented as BiS." },
  } } },
  { v = "10.1.0-beta1", resumen = "Primera beta para pruebas en Forever.", grupos = {
      { t = "Guardados", "Las estadísticas compartidas se separan por revisión de ruta. Se conservan los registros anteriores sin asignarlos a otras misiones. También se actualizan las posiciones de las rutas generales de 10.0.1." },
  }, en = { resumen = "First beta for testing in Forever.", grupos = {
      { t = "Saved progress", "Shared statistics are kept separately for each route revision. Older records are retained without assigning them to different quests. Saved positions on the 10.0.1 faction routes are also updated." },
  } } },
  { v = "10.1.0-alpha20.1", resumen = "Versión candidata de prueba: ruta de Alianza y guardados.", grupos = {
      { t = "Leveo", "Ruta de la Alianza: [Yuka Llavenrosca] se recoge en Tanaris y se entrega antes de [Ribbly Llavenrosca], que ya no queda bloqueada. Ambas son opcionales." },
      { t = "Progreso", "Si la ruta solo añade pasos, la guía traslada tu posición, notas y tiempos a la nueva estructura tras hacer una copia. Si encuentra otro cambio, no carga la guía y te indica cómo avisar." },
  }, en = { resumen = "Test candidate: Alliance route and saved progress.", grupos = {
      { t = "Leveling", "Alliance route: [Yuka Screwspigot] is picked up in Tanaris and turned in before [Ribbly Screwspigot], which is no longer blocked. Both are optional." },
      { t = "Progress", "If the route only adds steps, the guide moves your position, notes and times to the new layout after making a backup. If it finds any other change, it does not load the guide and tells you how to report it." },
  } } },
  { v = "10.1.0-alpha20", resumen = "Versión candidata de prueba: equipo de nivel 60, informes de incidencias y arranque.", grupos = {
      { t = "Nivel 60", "En Equipo, «Ver los restantes» despliega todos los objetivos. Los objetivos de banda y JcJ son provisionales y no se presentan como BiS. Si faltan datos, la guía muestra la recomendación general e indica el motivo. Las restricciones de facción, reputación y clase aparecen como sin comprobar." },
      { t = "Incidencias", "El informe oculta nombres, reinos, direcciones IP y datos de la cuenta. Puedes desactivar el filtro y borrar el borrador con /ga incidencia borrar. La copia de seguridad ya no guarda borradores." },
      { t = "Rendimiento", "La comprobación de la ruta guardada al iniciar sesión y la búsqueda de misiones opcionales cercanas tardan menos." },
  }, en = { resumen = "Test candidate: level 60 gear, issue reports and startup.", grupos = {
      { t = "Level 60", "In Gear, “Show the remaining” expands every target. Raid and PvP targets are provisional and are not presented as BiS. If data is missing, the guide shows the general recommendation and explains why. Faction, reputation and class restrictions are shown as unchecked." },
      { t = "Issue reports", "Reports hide names, realms, IP addresses and account details. You can turn the filter off and delete the draft with /ga incidencia borrar. Backups no longer store drafts." },
      { t = "Performance", "Checking the saved route at login and finding nearby optional quests take less time." },
  } } },
  { v = "10.1.0-alpha18", resumen = "Rutas y metas de ahorro.", grupos = {
      { t = "Leveo", "La guía filtra las misiones de cada paso y da prioridad a las entregas con tiempo limitado. Si una misión falla, comprueba dónde retomarla. En las rutas de nivel 1 a 59 tú aceptas y entregas las misiones. La guía comprueba los huecos del diario y avisa de recogidas cercanas y materiales para más adelante." },
      { t = "Oro", "Crea metas de ahorro para este personaje. La guía detecta nombres repetidos aunque cambies las tildes. Las metas propias no afectan a la reserva automática." },
      { t = "Ventana", "La separación entre los botones de la barra lateral se ajusta al alto disponible." },
  }, en = { resumen = "Routes and savings goals.", grupos = {
      { t = "Leveling", "The guide filters quests in each step and prioritizes timed deliveries. If a quest fails, check where to pick it up again. On level 1–59 routes you accept and turn in quests yourself. The guide checks quest log space and highlights nearby pickups and materials to save for later." },
      { t = "Gold", "Create savings goals for this character. The guide detects duplicate names even if you change the accents. Custom goals do not affect automatic reserves." },
      { t = "Window", "The spacing between sidebar buttons adjusts to the available height." },
  } } },
  { v = "10.1.0-alpha16", resumen = "Guía de nivel 60 y navegación revisada.", grupos = {
      { t = "Leveo", "Una ruta por facción con inicio por zona y nivel mínimo real de misión. Puedes usar Solo paso y volver al cadáver con la flecha.", "Tras tres muertes en el mismo paso, la guía pide confirmación antes de recalcular." },
      { t = "Personaje", "Avisos de beneficios para las nueve clases. Al nivel 60 puedes elegir objetivos o continuar la ruta. Se conserva tu progreso." },
      { t = "Nivel 60", "Consulta equipo, visitas, accesos a bandas, reputaciones, profesiones, oro y colecciones. Consulta las libranzas del diario y la patrulla de Rexxar. La guía protege los materiales del broche en tus bolsas. Versión de prueba para Forever." },
  }, en = { resumen = "Level 60 guide and updated navigation.", grupos = {
      { t = "Leveling", "One route per faction with regional starts and actual quest requirements. Use Step Only or follow the arrow back to your corpse.", "After three deaths on the same step, the guide asks before recalculating." },
      { t = "Character", "Buff reminders for all nine classes. At level 60 you can choose goals or continue your route. Your progress is saved." },
      { t = "Level 60", "Review gear, visits, raid access, reputations, professions, gold and collections. Check active writs and Rexxar’s patrol. The guide protects brooch materials in your bags. Test build for Forever." },
  } } },
  { v = "10.0.1", resumen = "Dos rutas de facción, tres vistas renovadas y mejoras de progreso y personaje.", grupos = {
      { t = "Leveo", "La Alianza y la Horda tienen una ruta cada una, con viajes desde cada zona inicial, incluida Isla Zephras.", "La guía y la aceptación automática comprueban el nivel mínimo exigido. Si te falta nivel, primero verás las misiones disponibles del paso y luego dónde ganar experiencia." },
      { t = "Progreso", "La guía guarda una copia antes de migrar, conserva tus notas y comprueba la zona inicial al importar un código." },
      { t = "Interfaz", "La ventana principal mide 400×490, la compacta tiene 300 de ancho y la franja mide 300×38. Las tres vistas admiten texto ajustable.", "La guía aprovecha los títulos del juego y de Questie, mejora las listas y evita cálculos repetidos al navegar." },
      { t = "Personaje", "Los instructores vuelven a mostrar rangos y disponibilidad. La guía comprueba talentos, recetas y reserva de oro.", "Equipo busca mejoras en segundo plano. Las recompensas con requisitos sin confirmar se indican como provisionales." },
  }, en = { resumen = "Two faction routes, three updated views and improvements to progress and character tools.", grupos = {
      { t = "Leveling", "One Alliance route and one Horde route, with travel directions from each starting area, including Zephras Isle.", "The guide and automatic pickup check the minimum level required to accept each quest. If you need XP, the guide shows available quests in the step first, then points you to a place to earn XP." },
      { t = "Progress", "The guide backs up your progress before migration, keeps your notes and checks the starting area when importing a code." },
      { t = "Interface", "The main window measures 400×490, the compact view is 300 wide and the strip measures 300×38. All three support adjustable text.", "The guide uses quest titles from the game and Questie, improves lists and avoids repeated calculations as you navigate." },
      { t = "Character", "Trainers show ranks and availability again. The guide checks talents, recipes and gold reserves.", "Gear upgrades are checked in the background. Rewards with unconfirmed requirements are marked as tentative." },
  } } },
  { v = "10.0.0", resumen = "Guía del Aventurero 10.0.0: reúne las 13 fases y las revisiones R01–R15 sobre la 9.8.6 definitiva.", grupos = {
      { t = "Rutas y viajes", "47 rutas del 1 al 60, con correcciones de facción, flecha, mapas, vuelos y «Mi nivel» para retomar el paso pendiente." },
      { t = "Personaje y mundo", "Talentos, especializaciones, hechizos y rangos, instructor, equipo, asistente del personaje, 12 profesiones, reputaciones, mazmorras, bandas y botín." },
      { t = "Interfaz y estabilidad", "Buscador, convivencia con Questie, traducciones ES/EN y ajustes acumulados de rendimiento y memoria. Se conservan tus guardados. Consulta «Limitaciones conocidas» en LEEME.txt." },
  }, en = { resumen = "Adventurer's Guide 10.0.0 brings together all 13 phases and revisions R01–R15, based on the final 9.8.6 build.", grupos = {
      { t = "Routes and travel", "47 routes from levels 1 to 60, with faction fixes, arrow guidance, maps, flight paths and «My level» to resume the pending step." },
      { t = "Character and world", "Talents, specializations, spells and ranks, trainer recommendations, gear, character assistant, 12 professions, reputations, dungeons, raids and loot." },
      { t = "Interface and stability", "Search, Questie compatibility, English and Spanish translations, and cumulative performance and memory improvements. Saved progress carries over. See the known limitations in LEEME.txt." },
  } } },
  { v = "9.8.6", resumen = "Versión de publicación: reúne todas las mejoras y arreglos hasta la 9.8.6. Se quita el botón de pesca.", grupos = {
      { t = "Publicación", "47 rutas de leveo del 1 al 60, en español y en inglés, con flecha, talentos, hechizos, equipo, profesiones, mazmorras, bandas y Cuenta, con todo lo hecho hasta la 9.8.6.", "Lo que aún no está confirmado en WoW Forever lo dice la propia guía (contenido exclusivo, parte del botín, mapas de mazmorra y algunas misiones). La lista está en LEEME.txt, «Limitaciones conocidas»." },
      { t = "Pesca", "Se quita el botón de pesca, su brillo con los bancos de peces (daba un error al pasar el ratón por el minimapa) y la opción «Modo pesca» de Ajustes.", "Si el botón te dejó la caña puesta o la música, el ambiente y los diálogos bajados, al entrar vuelve todo como estaba. Lo que cambiaste tú no se toca." },
  }, en = { resumen = "Release version: brings together every improvement and fix up to 9.8.6. The fishing button is removed.", grupos = {
      { t = "Release", "47 leveling routes from 1 to 60, in English and Spanish, with arrow, talents, spells, gear, professions, dungeons, raids and Account, with everything done up to 9.8.6.", "Whatever is not yet confirmed in WoW Forever is flagged by the guide itself (exclusive content, part of the loot, dungeon maps and some quests). The list is in LEEME.txt, «Limitaciones conocidas» (known limitations)." },
      { t = "Fishing", "The fishing button, its glow on fishing pools (it caused an error when hovering the minimap) and the «Fishing mode» option in Settings are gone.", "If the button left your fishing pole equipped or the music, ambience and dialogue turned down, everything goes back to how it was when you log in. What you changed yourself is left alone." },
  } } },
  { v = "9.8.5", resumen = "Pesca a la primera, el clic recoge el pez y tus armas vuelven; botín de mazmorras sin cortar.", grupos = {
      { t = "Pesca (botón retirado en la 9.8.6)", "Al pasar el ratón por el botón te pone la caña, así el clic ya lanza (antes el primer clic solo la ponía).", "El clic cuando pica recoge el pez: mientras pescas, el alcance para interactuar llega al corcho (30 m alrededor) y luego vuelve como estaba. Si no, clic derecho en el corcho.", "Tus armas vuelven siempre: 5 s después de guardar el pez o a los 20 s si no llegas a lanzar." },
      { t = "Mazmorras", "El botín de cada jefe va en dos líneas: el nombre entero arriba y, debajo, si mejora y en qué (+20 Intelecto, -2 Aguante…), el tipo y de dónde sale. Al pasar el ratón, todo el detalle." },
  }, en = { resumen = "Fishing on the first click, the click reels in the fish and your weapons come back; dungeon loot no longer cut.", grupos = {
      { t = "Fishing (button removed in 9.8.6)", "Hovering the button equips your pole, so the click casts straight away (the first click used to only equip it).", "Clicking when it bites reels in the fish: while you fish, the interact range reaches the bobber (30 m around you) and is restored afterwards. Otherwise, right-click the bobber.", "Your weapons always come back: 5 s after the fish is in your bags, or after 20 s if you do not cast." },
      { t = "Dungeons", "Each boss's loot uses two lines: the full name on top and, below, whether it is an upgrade and in what (+20 Intellect, -2 Stamina…), the type and where it comes from. Hover for all the details." },
  } } },
  { v = "9.8.4", resumen = "El botón de pesca vuelve a lanzar al pulsarlo.", grupos = {
      { t = "Pesca (botón retirado en la 9.8.6)", "Al pulsar el botón no lanzaba (solo cambiaba el sonido): el juego actúa al bajar el clic y el botón solo escuchaba al soltarlo. Ahora escucha los dos y guarda tus armas una sola vez por clic.", "/ga informe › PESCA dice cuántos clics llegan y la última orden del botón." },
  }, en = { resumen = "The fishing button casts again when you click it.", grupos = {
      { t = "Fishing (button removed in 9.8.6)", "Clicking the button did not cast (it only changed the sound): the game acts on mouse down and the button only listened on release. It now listens to both and saves your weapons only once per click.", "/ga informe › PESCA shows how many clicks arrive and the button's last command." },
  } } },
  { v = "9.8.3", resumen = "Talentos a tu manera (la guía adapta el plan a lo que pones), lista de Clase desplegable y sin volver arriba, Hoy cuenta la sesión, juguetes que no tienes y botón de pesca.", grupos = {
      { t = "Talentos", "Si pones talentos fuera del plan, la guía te lo dice («Tu árbol se aparta del plan»), los cuenta para abrir las filas y no los toca.", "Ajusta el plan a tus 51 puntos: si tus puntos en una rama sustituyen a un talento del plan que no has tocado (por ejemplo, Recuperación arcana y Especialización en varitas en vez de Canalización mejorada), ese sale del plan; lo que aún no quepa se quita de lo último del plan.", "«Poner talentos» nunca quita ni cambia lo que pusiste." },
      { t = "Clase", "La lista es desplegable: solo las misiones principales con su estado; abiertas las que llevas en curso. Pulsa una para ver u ocultar sus pasos.", "Ya no vuelve al principio sola mientras bajas con la rueda (pasaba en todas las listas de este tipo)." },
      { t = "Hechizos", "«Más adelante» y «Aprendidos» van por separado, cada uno en su desplegable." },
      { t = "Equipo", "«Mejor a tu nivel» dice en una segunda línea lo que ganas respecto a lo que llevas (por ejemplo +20 Intelecto, +15 daño con hechizos, -2 Aguante) y de dónde sale. Al pasar el ratón, el objeto y todo el detalle." },
      { t = "Bandas", "Desplegables como las misiones de Clase: abiertas las que llevas empezadas (y la que buscas con Llevarme). Pulsa una para ver u ocultar sus misiones.", "El título ya no se corta: solo el nombre; jugadores, nivel y pasos en la segunda línea, y la nota de acceso entera al pasar el ratón." },
      { t = "Hoy", "Las cajas (XP, oro, misiones, pasos) y «Por personaje, hoy» vuelven a contar: Forever no da el nombre del reino y la guía no guardaba el día." },
      { t = "Colección", "Los juguetes que no tienes ni llevas encima salen como no aprendidos, no como «sin confirmar»." },
      { t = "Pesca (botón retirado en la 9.8.6)", "El botón reconoce la caña también con el cliente 1.60.1 (sale cuando llevas una caña en las bolsas o puesta). /ga informe dice por qué no sale." },
  }, en = { resumen = "Talents your way (the guide adapts the plan to what you put), collapsible Class list that no longer jumps to the top, Today counts the session, toys you don't have and the fishing button.", grupos = {
      { t = "Talents", "If you put talents outside the plan, the guide says so («Your tree differs from the plan»), counts them towards unlocking rows and leaves them alone.", "It adjusts the plan to your 51 points: if your points in a branch replace a plan talent you have not touched (for example Arcane Recovery and Wand Specialization instead of Improved Channeling), that one leaves the plan; whatever still does not fit comes off the end of the plan.", "«Set talents» never removes or changes what you put." },
      { t = "Class", "The list is collapsible: only the main quests with their status; the ones in progress are open. Click one to show or hide its steps.", "It no longer jumps back to the top while you scroll with the wheel (it happened in every list of this kind)." },
      { t = "Spells", "«Later» and «Learned» are now separate, each in its own collapsible list." },
      { t = "Gear", "«Best for your level» shows on a second line what you gain over what you wear (for example +20 Intellect, +15 spell damage, -2 Stamina) and where it comes from. Hover for the item and all the details." },
      { t = "Raids", "Collapsible like the Class quests: the ones you have started are open (and the one you look for with Take me). Click one to show or hide its quests.", "The title is no longer cut: just the name; players, level and steps on the second line, and the full access note on hover." },
      { t = "Today", "The boxes (XP, gold, quests, steps) and «Per character, today» count again: Forever does not give the realm name and the guide was not saving the day." },
      { t = "Collection", "Toys you do not have or carry show as not learned, not as «unconfirmed»." },
      { t = "Fishing (button removed in 9.8.6)", "The button recognises the fishing pole on the 1.60.1 client too (it shows when you carry a pole in your bags or equipped). /ga informe says why it does not show." },
  } } },
  { v = "9.8.2", resumen = "Talentos reales otra vez, Mi nivel al paso pendiente, el instructor vuelve a recomendar qué aprender, Profesiones más cortas (ruta de recolección) y sin el aviso de TRADE_SKILL_UPDATE en el cliente 1.60.1.", grupos = {
      { t = "Profesiones", "El cliente 1.60.1 ya no tiene TRADE_SKILL_UPDATE: la guía usa TRADE_SKILL_LIST_UPDATE si existe y, si no, sigue con los otros avisos de oficios sin apuntarlo como fallo." },
      { t = "Talentos", "Vuelven a leerse tus talentos de verdad (salía «? / 33» y «Talentos reales sin verificar» en todas las clases): Forever no contesta si hay cambios sin aplicar y la guía lo tomaba como que sí. «Poner talentos» tampoco se paraba ya por eso.", "Las ramas de arriba (por ejemplo Escarcha, Arcano y Fuego) vuelven a enseñar tus puntos: salían «? / 33» en cazador, pícaro, sacerdote, chamán, mago, brujo y druida por un fallo interno de la guía. Un nodo de Forever sin rango tampoco las deja ya en «?», y /ga informe dice el motivo si vuelve a pasar." },
      { t = "Mi nivel", "Te lleva al siguiente paso pendiente de la sección de tu nivel, no a su primer paso; si ya estás en un paso pendiente de esa sección, no te mueve." },
      { t = "Instructor", "Si alguna fila del instructor no se deja leer (cliente 1.60.1), la guía ya no se queda en «No se pudo leer la lista»: enseña lo que conviene aprender, en orden, y solo deja de comprar sola esa vez.", "Si el juego no da el texto del rango de un hechizo que aún no tienes («Rango 2»), la guía lo reconoce por el número del rango y lo vuelve a marcar como Compra.", "Los rangos se cuentan desde el rango 1 aunque no se compre en el instructor (talento, hechizo de inicio o de misión): Lanza de hielo rangos 2 a 6 vuelve a salir como Compra prioritaria de Escarcha si tienes el talento, y nunca sin él. Revisado en las 47 rutas." },
      { t = "Ruta de recolección", "Versión corta, como el resto de Profesiones: el tramo, la zona, el nivel de criatura (Desuello) o el consejo de tu nivel (Herboristería), lo que te falta para tus planes y el instructor solo cuando ya puedes aprender el rango siguiente.", "Lo demás (paradas orientativas, bonificaciones, campamentos, rangos, planos) sale al pasar el ratón por la tarjeta.", "El aviso de especialización de la profesión solo se ve desde 200; antes, en la ayuda del icono." },
  }, en = { resumen = "Actual talents read again, My level goes to the pending step, the trainer recommends what to learn again, shorter Professions (gathering route) and no TRADE_SKILL_UPDATE notice on the 1.60.1 client.", grupos = {
      { t = "Professions", "The 1.60.1 client no longer has TRADE_SKILL_UPDATE: the guide uses TRADE_SKILL_LIST_UPDATE if it exists and, if not, keeps using the other profession events without logging it as a failure." },
      { t = "Talents", "Your actual talents are read again (it showed «? / 33» and «Actual talents not verified» for every class): Forever does not answer whether there are unapplied changes and the guide took that as a yes. «Set talents» no longer stops for that either.", "The branch totals at the top (for example Frost, Arcane and Fire) show your points again: hunters, rogues, priests, shamans, mages, warlocks and druids saw «? / 33» because of an internal guide error. A Forever node with no rank no longer turns them into «?» either, and /ga informe says why if it happens again." },
      { t = "My level", "Takes you to the next pending step of your level's section, not its first step; if you are already on a pending step of that section, it does not move you." },
      { t = "Trainer", "If a trainer row cannot be read (1.60.1 client), the guide no longer stops at «Could not read the trainer list»: it shows what to learn, in order, and only skips buying on its own that time.", "If the game does not give the rank text of a spell you don't have yet («Rank 2»), the guide recognizes it by the rank number and marks it as Buy again.", "Ranks are counted from rank 1 even when it is not bought at the trainer (talent, starting or quest spell): Ice Lance ranks 2 to 6 are again a Frost priority Buy if you have the talent, and never without it. Checked on all 47 routes." },
      { t = "Gathering route", "Short version, like the rest of Professions: the stretch, the zone, the creature level (Skinning) or the tip for your level (Herbalism), what your plans still need and the trainer only when you can already learn the next rank.", "Everything else (approximate stops, bonuses, campsites, ranks, plans) shows when you hover over the card.", "The profession specialization notice only shows from 200; before that, in the profession icon's help." },
  } } },
  { v = "9.8.1", resumen = "Las misiones extra ya no te mandan a las capitales de la otra facción.", grupos = {
      { t = "Rutas de leveo", "Las misiones extra que llevaban a una capital de la otra facción usan ahora el PNJ de tu facción (por ejemplo, Pura magia, Fuegos artificiales lunares o los regalos del Festival de Invierno).", "Las variantes que solo son de la otra facción (Alterac, ¡La Alianza te necesita!…) ya no te desvían: el paso se pasa solo." },
  }, en = { resumen = "Extra quests no longer send you to the other faction's capitals.", grupos = {
      { t = "Leveling routes", "Extra quests that led to a capital of the other faction now use your faction's NPC (for example Magecraft, Lunar Fireworks or the Winter Veil presents).", "Variants that belong only to the other faction (Alterac, The Alliance Needs You!…) no longer send you off course: the step passes on its own." },
  } } },
  { v = "9.8.0", resumen = "Auditoría de las 47 rutas y mejoras de estabilidad e interfaz.", grupos = {
      { t = "Rutas de leveo", "Revisadas cadenas, requisitos, coordenadas e instrucciones en español e inglés. Los canjes opcionales sin experiencia se distinguen del itinerario principal." },
      { t = "Viajes y perfiles", "Corregidos destinos de vuelo y el reconocimiento de nodos guardados en otro idioma. Actualizados arranques y desbloqueos de clase." },
  }, en = { resumen = "Audit of the 47 routes and interface and stability improvements.", grupos = {
      { t = "Leveling routes", "Reviewed quest chains, requirements, coordinates and instructions in Spanish and English. Optional turn-ins with no experience are identified separately from the main route." },
      { t = "Travel and profiles", "Corrected flight destinations and recognition of flight paths saved in another language. Updated starting quests and class unlocks." },
  } } },
  { v = "9.7.9.9", resumen = "Revisión de estabilidad R11–R15 sobre lo de la 9.7.9.8.", grupos = {
      { t = "Idioma", "Más textos de la interfaz, del tutorial, del buscador y de la primera ayuda en inglés; se traducen al enseñarlos, así que valen aunque el idioma se elija después de cargar.", "Las zonas de los destinos salen en el idioma de la guía y, si un nombre viene del cliente en otro idioma, lo dice." },
      { t = "Estabilidad", "Combate, muerte y valores secretos del cliente revisados antes de equipar, vender, comprar o poner talentos; si algo no se puede leer, la guía espera y lo reintenta en vez de adivinar.", "Datos guardados, cuenta, mazmorras, equipo, profesiones, mascotas y mapa más robustos frente a otros addons." },
      { t = "Pesca (botón retirado en la 9.8.6)", "Al acabar, los volúmenes solo vuelven si nadie los ha cambiado; al morir o resucitar, las armas y el sonido vuelven cuando se puede." },
  }, en = { resumen = "R11–R15 stability review on top of 9.7.9.8.", grupos = {
      { t = "Language", "More interface, tutorial, search and first-help texts in English; they are translated when shown, so they work even if the language is chosen after loading.", "Destination zones are shown in the guide's language and, if a name comes from the client in another language, it says so." },
      { t = "Stability", "Combat, death and client secret values are checked before equipping, selling, buying or setting talents; if something can't be read, the guide waits and retries instead of guessing.", "Saved data, account, dungeons, gear, professions, pets and map are sturdier against other addons." },
      { t = "Fishing (button removed in 9.8.6)", "When you finish, volumes only go back if nobody changed them; on death or resurrection, weapons and sound go back when possible." },
  } } },
  { v = "9.7.9.8", resumen = "El tutorial te enseña dónde está cada botón y la compacta lleva los iconos de la barra.", grupos = {
      { t = "Tutorial", "Cada pantalla marca en amarillo, con su nombre, el botón del que habla: la pestaña Guía, Atrás, Mi nivel, Siguiente y ?, la flecha, toda la barra de la izquierda, Ajustes y Tamaño.", "La ventana del tutorial se pone al lado de la guía en vez de encima, para que se vea lo marcado.", "Donde decía «Saltar paso» ahora dice «Siguiente»." },
      { t = "Ventana compacta", "Debajo lleva una fila con los iconos de la barra lateral: cada uno abre la ventana grande en esa pestaña.", "«‹ Volver a compacta», encima de la ventana grande, te devuelve a la compacta tal como estaba; también al cerrar la grande o al pulsar Guía." },
      { t = "Subir de nivel", "El panel de «¡Nivel N!» es de un solo color (antes la parte de arriba tenía una franja dorada)." },
  }, en = { resumen = "The tutorial shows you where each button is and the compact window has the sidebar icons.", grupos = {
      { t = "Tutorial", "Each screen highlights in yellow, with its name, the button it talks about: the Guide tab, Back, My level, Next and ?, the arrow, the whole left bar, Settings and Size.", "The tutorial window sits next to the guide instead of on top of it, so you can see what is highlighted.", "Where it said «Skip step» it now says «Next»." },
      { t = "Compact window", "Below it there is a row with the sidebar icons: each one opens the big window on that tab.", "«‹ Back to compact», above the big window, takes you back to the compact window as it was; so does closing the big window or clicking Guide." },
      { t = "Level up", "The «Level N!» panel is a single colour (the top used to have a gold band)." },
  } } },
  { v = "9.7.9.7", resumen = "Botones arriba y misiones plegadas en la pestaña Guía.", grupos = {
      { t = "Botones", "Atrás, Mi nivel y Siguiente (antes «Saltar paso») van arriba, justo debajo de la barra de la ruta, siempre a la vista. «¿Atascado? Comprobar paso» es el botón «?» de la misma fila." },
      { t = "Pasos con varias misiones", "Todas salen plegadas, una línea por misión con lo que toca: Coger (a quién y dónde), Hacer (el contador de cada objetivo), Entregar («lista para entregar») o Entregada (en verde).", "Llévame lleva la flecha a esa misión para hacerla antes. Al pulsar la línea se abre la misión entera (Coger, Hacer, Entregar); al pulsarla otra vez se pliega.", "La línea de la misión a la que apunta la flecha lleva una raya amarilla." },
      { t = "Coger, Hacer, Entregar", "Sin números: lo hecho lleva la marca y lo que toca, un cuadro morado." },
  }, en = { resumen = "Buttons on top and folded quests in the Guide tab.", grupos = {
      { t = "Buttons", "Back, My level and Next (formerly «Skip step») are at the top, right under the route bar, always in view. «Stuck? Check step» is the «?» button on the same row." },
      { t = "Steps with several quests", "They all show folded, one line per quest with what is left: Accept (who and where), Do (each objective's counter), Turn in («ready to turn in») or Turned in (green).", "Take me points the arrow at that quest so you can do it first. Clicking the line opens the whole quest (Accept, Do, Turn in); clicking again folds it.", "The quest the arrow points at has a yellow bar." },
      { t = "Accept, Do, Turn in", "No numbers: done rows have the check mark and the current one a purple box." },
  } } },
  { v = "9.7.9.6", resumen = "Revisión de estabilidad de toda la guía.", grupos = {
      { t = "Más estable", "Los paneles se crean una vez y, si uno falla, la guía lo dice en vez de quedarse en blanco.", "Abrir la guía desde un botón o comando cambia el tamaño de la ventana en lugar de abrir otra encima.", "Los datos guardados se reparan al cargar si alguno está dañado; las copias incompletas o de otro personaje no se usan." },
      { t = "Cuenta y personajes", "Cada personaje se reconoce por su identificador del juego (GUID); si se repite con otro nombre o reino, el viejo se archiva en vez de borrarse.", "Sin reino (como en Forever) se siguen guardando los personajes." },
      { t = "Mazmorras, profesiones y equipo", "Mazmorras y bandas: plantas, jefes y salas de cada instancia sin mezclar las que se llaman igual.", "Profesiones: la selección se mantiene al aprender u olvidar otra; materiales del tramo agrupados por objeto.", "Equipo: no compara con objetos de misión ni con botín sin confirmar." },
      { t = "Automatismos", "Vender lo gris ya no se activa solo: hay que encenderlo en Ajustes. Solo vende chatarra gris confirmada.", "Compras al instructor y de recetas: se comprueba cada fila antes de comprar.", "Modo pesca: no pierde el arma de la mano izquierda al volver a cambiar." },
  }, en = { resumen = "Stability review of the whole guide.", grupos = {
      { t = "More stable", "Panels are built once and, if one fails, the guide says so instead of staying blank.", "Opening the guide from a button or command resizes the window instead of opening another one on top.", "Saved data is repaired on load if damaged; incomplete backups or those of another character are not used." },
      { t = "Account and characters", "Each character is identified by its game ID (GUID); if repeated under another name or realm, the old entry is archived instead of deleted.", "Characters are still saved with no realm name (as in Forever)." },
      { t = "Dungeons, professions and gear", "Dungeons and raids: floors, bosses and rooms per instance, without mixing up instances with the same name.", "Professions: your selection stays when you learn or drop another one; materials grouped by item.", "Gear: no comparison with quest items or unconfirmed loot." },
      { t = "Automation", "Selling grey items no longer turns on by itself: switch it on in Settings. Only confirmed grey junk is sold.", "Trainer and recipe purchases: each row is checked before buying.", "Fishing mode: no longer loses your off-hand when swapping back." },
  } } },
  { v = "9.7.9.5", resumen = "La ruta ya no cambia de paso sola a cada rato.", grupos = {
      { t = "Recalcular la ruta", "La guía te pasaba de paso sola aunque estuvieras haciendo el de ahora: contaba como hechos los pasos siguientes en cuanto tenías sus misiones cogidas, y también las misiones extra.", "Ahora un paso de después solo cuenta si sus misiones están entregadas, las misiones extra no cuentan y, si ya has empezado el paso de ahora, hacen falta 5 pasos entregados por delante (no 3)." },
  }, en = { resumen = "The route no longer keeps changing step on its own.", grupos = {
      { t = "Route recalculation", "The guide moved you to another step even while you were doing the current one: it counted later steps as done as soon as you had their quests, and extra quests too.", "Now a later step only counts if its quests are turned in, extra quests do not count and, if you have already started the current step, 5 turned-in steps ahead are needed (not 3)." },
  } } },
  { v = "9.7.9.4", resumen = "Planes de talentos nuevos por rol y rangos de las barras más seguros.", grupos = {
      { t = "Talentos", "Planes nuevos de 51 puntos para las nueve clases, por rol (tanque, sanación o daño), con los árboles actuales de Forever. El druida tiene Feral (gato) y Feral (oso) por separado.", "Cada talento del plan enseña el nombre y la descripción que tiene en tu árbol (si el juego está en el mismo idioma que la guía) y un resumen corto de la guía.", "Más nombres de Forever reconocidos (por ejemplo Control de furia, Embestir mejorado, Cólera desbocada, Manía sangrienta) y /ga informe › TALENTOS da también los identificadores de cada nodo." },
      { t = "Hechizos, instructor y misiones de clase", "Hechizos enseña las habilidades que salen de talentos, con el nivel de la fila.", "El instructor da consejos según tu especialización (qué comprar y qué es opcional).", "Misiones de clase revisadas (guerrero, paladín, cazador y más) con los destinos de tu ruta.", "Mascotas: habilidades de los demonios del brujo; rangos de las bestias del cazador revisados, sin llevarte a bestias con coordenadas sin comprobar." },
      { t = "Rangos en las barras", "Solo cambia un botón por el rango exacto de tu libro de hechizos (ya no por el nombre a secas), no toca macros ni objetos y no hace nada en combate o con barras de vehículo.", "Si no puede, dice en el chat cuántos quedan pendientes y por qué, y lo vuelve a intentar." },
  }, en = { resumen = "New talent plans by role and safer bar ranks.", grupos = {
      { t = "Talents", "New 51-point plans for all nine classes, by role (tank, healer or damage), based on Forever's current trees. Druids get Feral (cat) and Feral (bear) separately.", "Each plan talent shows the name and description from your tree (when the game and the guide use the same language) plus a short guide summary.", "More Forever names recognised, and /ga informe › TALENTS also gives the IDs of each node." },
      { t = "Spells, trainer and class quests", "Spells lists the abilities that come from talents, with the row level.", "The trainer gives advice for your specialization (what to buy and what is optional).", "Class quests reviewed (warrior, paladin, hunter and more) using your route's destinations.", "Pets: warlock demon abilities; hunter beast ranks reviewed, without sending you to beasts with unchecked coordinates." },
      { t = "Ranks on action bars", "A button is only swapped for the exact rank in your spellbook (no longer by name alone); macros and items are never touched, and nothing happens in combat or with vehicle bars.", "If it cannot, chat says how many are pending and why, and it tries again." },
  } } },
  { v = "9.7.9.3", resumen = "Rangos en las barras y nombres de talentos de Forever.", grupos = {
      { t = "Rangos en las barras", "Al cambiar el rango de un hechizo en la barra (botón Sustituir, Siempre solo o automático), la guía comprueba que el botón ha cambiado de verdad. Si el juego no la deja, lo dice en el chat con el motivo y queda en /ga informe.", "Usa también la forma nueva del juego para coger el hechizo (C_Spell.PickupSpell), por si Forever no tiene la antigua." },
      { t = "Talentos", "Último recurso del plan se reconoce como Última posición, su nombre en Forever.", "/ga informe › TALENTOS lista también los talentos de tu árbol sin puntos, para ajustar los nombres de los planes a los de Forever." },
  }, en = { resumen = "Ranks on action bars and Forever talent names.", grupos = {
      { t = "Ranks on action bars", "When the guide swaps a spell rank on your bars (Replace button, Always on its own or automatic), it checks the button really changed. If the game does not allow it, it says why in chat and it shows in /ga informe.", "It also uses the game's newer way to pick up the spell (C_Spell.PickupSpell), in case Forever lacks the old one." },
      { t = "Talents", "The plan's Last Stand is recognised under its Forever Spanish name, Última posición.", "/ga informe › TALENTS also lists the talents in your tree with no points, to match the plans to Forever's names." },
  } } },
  { v = "9.7.9.2", resumen = "Talentos según tu árbol y el número de Profesiones.", grupos = {
      { t = "Talentos según tu árbol", "Cada talento del plan lleva el icono que tiene en tu árbol (antes, en los planes de especialización, todos el de la rama).", "Si un talento del plan no está en tu árbol con ese nombre, lo avisa y lo salta: ya no se queda pidiéndolo como siguiente. /ga informe dice cuáles son y qué tienes puesto." },
      { t = "Profesiones", "El número del botón Profesiones se quita al abrirla y solo vuelve si cambia." },
  }, en = { resumen = "Talents from your tree and the Professions number.", grupos = {
      { t = "Talents from your tree", "Each plan talent shows its icon from your tree (before, specialization plans showed the branch icon for all).", "If a plan talent is not in your tree under that name, the guide says so and skips it instead of asking for it as the next one. /ga informe lists them and what you have spent." },
      { t = "Professions", "The number on the Professions button goes away once you open it and only comes back if it changes." },
  } } },
  { v = "9.7.9.1", resumen = "Profesiones con menos texto y /ga memoria más clara.", grupos = {
      { t = "Profesiones", "Arriba ya no sale la explicación larga: solo el aviso de aprender el rango siguiente cuando ya puedes. La explicación completa sale al pasar el ratón por el icono de la profesión.", "En los tramos, solo qué fabricar y con qué. En el tramo en el que estás, además, de dónde sale la receta y, si aún no tienes el rango que pide, el instructor de tu facción." },
      { t = "Talentos y botones", "Las ramas de arriba de Talentos usan todo el ancho cuando no está el botón Poner talentos; si el nombre no cabe, salen solo los puntos y el nombre va en la ayuda.", "Las profesiones secundarias vuelven a tener su icono." },
      { t = "Memoria", "/ga memoria dice dos cifras: la que da el juego y la que la guía usa de verdad después de limpiar la basura de Lua. Así no hace falta escribir un /run, que el juego avisa como script personalizado." },
      { t = "Inglés", "/ga memoria y /ga informe dicen los datos cargados como Eastern Kingdoms y Other, no «Reinos, Otras»." },
  }, en = { resumen = "Professions with less text and clearer /ga memoria.", grupos = {
      { t = "Professions", "The long explanation at the top is gone: only the notice to learn the next rank once you can. The full explanation shows when you hover over the profession icon.", "Steps show only what to craft and with what. The step you are on also shows where the recipe comes from and, if you still lack the rank it needs, your faction's trainer." },
      { t = "Talents and buttons", "The branches at the top of Talents use the full width when the Apply talents button is hidden; if the name does not fit, only the points show and the name goes in the tooltip.", "Secondary professions have their icon again." },
      { t = "Memory", "/ga memoria gives two figures: the one the game reports and the one the guide actually uses after Lua garbage is collected. No /run needed, which the game flags as a custom script." },
      { t = "English", "/ga memoria and /ga informe show loaded data as Eastern Kingdoms and Other, not «Reinos, Otras»." },
  } } },
  { v = "9.7.9", resumen = "Fase 12: auditoría de todo lo de la 9.7.7 y arreglos. Revisión local cerrada.", grupos = {
      { t = "Mazmorras y equipo", "Reconocimiento de instancias y jefes, requisitos de bandas, consultas de botín y comparación de equipo reforzados." },
      { t = "Profesiones y viajes", "Inventario desconocido diferenciado de existencias cero; reservas y compras revisadas. Navegación, minimapa y consultas de transporte más robustos." },
      { t = "Interfaz y estabilidad", "Buscador, perfiles, talentos, traducciones, convivencia con Questie y actualizaciones selectivas revisados." },
  }, en = { resumen = "Phase 12: audit and fixes of everything in 9.7.7. Local review closed.", grupos = {
      { t = "Dungeons and gear", "Improved instance and boss recognition, raid requirements, loot queries and gear comparisons." },
      { t = "Professions and travel", "Unknown inventory distinguished from zero stock; reserves and shopping reviewed. More robust navigation, minimap and transport queries." },
      { t = "Interface and stability", "Search, profiles, talents, translations, Questie coexistence and selective updates reviewed." },
  } } },
  { v = "9.7.7.6", resumen = "Asistente del personaje, buscador, convivencia con Questie, rendimiento, traducciones y estabilidad.", grupos = {
      { t = "Estabilidad (fase 11)", "Migración, arranque, diagnósticos y consultas entre módulos reforzados; compras diferidas y talentos protegidos frente a cambios de sesión.", "Las recompensas con nivel requerido superior se marcan como futuras. Regresión local completada; pendiente la validación dentro de Forever." },
      { t = "Traducciones (fase 10)", "Formatos numéricos, textos de interfaz, atributos y avisos revisados en español e inglés.", "Se conservan las referencias de jefes y los alias de recetas al cambiar de idioma. Pendiente validar los textos dinámicos y los nombres exclusivos de Forever en el juego." },
      { t = "Rendimiento (fase 9)", "Menos refrescos y tablas temporales en mapas, exploración y cachés; buscador y Grupo con carga diferida de controles.", "Índice de búsqueda optimizado y brillo decorativo suspendido durante el combate. Pendiente medir CPU, memoria y FPS en Forever." },
      { t = "Questie (fase 8)", "Detección del estado efectivo, protección de marcadores externos y suspensión del seguimiento y automatismos de misión durante la convivencia.", "Restauración de funciones propias y sincronización al cargar Questie. Pendiente validar en Forever." },
      { t = "Buscador (fase 7)", "Búsqueda sin tildes, resultados ordenados por relevancia y filtros del catálogo por tipo.", "Acceso directo a bandas y jefes de mazmorra; filas, paginación y controles adaptados al tamaño del buscador. Pendiente validar visualmente en Forever." },
      { t = "Asistente del personaje (fase 6)", "Hechizos y talentos: requisitos y puntos invertidos más fiables; equipo: distingue mejoras inmediatas y futuras.", "Inventario: espacio general, mejoras de bolsas y protección de objetos de misión; oro: reserva y previsión de entrenamiento.", "Antes de salir: pociones utilizables y recomendaciones de mazmorras según nivel y misiones. Pendiente validar en Forever." },
  }, en = { resumen = "Character assistant, search, Questie coexistence, performance, translations and stability.", grupos = {
      { t = "Stability (phase 11)", "Hardened migration, startup, diagnostics and cross-module queries; deferred purchases and talents protected against session changes.", "Rewards requiring a higher level are marked as future upgrades. Local regression completed; in-game validation pending." },
      { t = "Translations (phase 10)", "Reviewed number formats, interface text, attributes and notices in Spanish and English.", "Boss location references and recipe aliases are preserved across languages. Dynamic text and Forever-exclusive names still require in-game validation." },
      { t = "Performance (phase 9)", "Fewer refreshes and temporary tables in maps, exploration and caches; search and Group controls created on demand.", "Optimized search index and decorative glow paused in combat. CPU, memory and FPS measurements in Forever pending." },
      { t = "Questie (phase 8)", "Effective status detection, protection of external waypoints and suspension of quest tracking and quest automation during coexistence.", "Restoration of own features and synchronization when Questie loads. In-game validation pending." },
      { t = "Search (phase 7)", "Accent-insensitive search, relevance ranking and catalog filters by type.", "Direct access to raids and dungeon bosses; rows, pagination and controls adapt to the search window size. Visual validation in Forever pending." },
      { t = "Character assistant (phase 6)", "Spells and talents: more reliable requirements and spent points; equipment: separates immediate and future upgrades.", "Inventory: general storage, bag upgrades and quest item protection; gold: savings reserve and training estimates.", "Before leaving: usable potions and dungeon suggestions based on level and quests. In-game validation pending." },
  } } },
  { v = "9.7.7.5", resumen = "Viajes: vuelos, posada, piedra de hogar, transportes y Cerca de ti más fiables.", grupos = {
      { t = "Viajes", "Un punto de vuelo solo cuenta como descubierto cuando el juego lo da como conocido, y si dos maestros de vuelo coinciden en el mismo sitio no se marca ninguno.", "La posada recomendada respeta la tuya si ya estás vinculado en una de la zona; si no, propone la más cercana a los pasos que vienen.", "La piedra de hogar dice si no la llevas o si no se sabe su estado.", "Al ir a otro continente o a otra zona con transporte directo, el aviso dice qué barco, zepelín, tranvía o nave celeste coger, de dónde sale y adónde llega, según tu facción." },
      { t = "Cerca de ti", "Solo vendedores, raros y bolsas de tu facción; las bolsas de misiones ya hechas no salen.", "Añade el instructor de clase si tienes hechizos recomendados sin aprender, y los objetivos de misión que tienes en el diario en esta zona.", "Si hay varias cosas en el mismo sitio, delante sale el número entre corchetes." },
  }, en = { resumen = "Travel: more reliable flights, inn, hearthstone, transport and Nearby.", grupos = {
      { t = "Travel", "A flight point only counts as discovered when the game reports it as known, and if two flight masters match the same spot neither is marked.", "The suggested inn keeps yours if you are already bound to one in the zone; otherwise it suggests the one closest to the coming steps.", "The hearthstone says if you do not carry it or its status is unknown.", "When going to another continent, or to a zone with a direct transport, the notice says which boat, zeppelin, tram or skyship to take, where it leaves from and where it arrives, by faction." },
      { t = "Nearby", "Only vendors, rares and bags of your faction; bags of quests already done are left out.", "It adds the class trainer if you have recommended spells not learned yet, and the quest objectives in your log in this zone.", "If several things are at the same spot, the number in brackets comes first." },
  } } },
  { v = "9.7.7.4", resumen = "Mapas de mazmorras: dos mapas nuevos, más jefes marcados y dónde está cada uno.", grupos = {
      { t = "Mapas de mazmorras", "26 mazmorras con mapa y 61 plantas; Sima Ígnea y Bancal del Creador incorporados.", "196 de 264 encuentros con marcador individual o compartido; 67 tienen referencia de ubicación y King Op queda aplazado. Las posiciones sin confirmar se incorporarán en próximas versiones.", "Bastión Faucenegra y Prisión de Alcaz aplazadas. Pendiente probar mapas, Questie y rendimiento en Forever.", "Al pasar el ratón por un jefe, en la lista o en el mapa, sale dónde está (sala, sector o cómo se activa) cuando no tiene marca exacta." },
  }, en = { resumen = "Dungeon maps: two new maps, more bosses marked and where each one is.", grupos = {
      { t = "Dungeon maps", "26 mapped dungeons and 61 floors; Ragefire Chasm and The Maker's Terrace added.", "196 of 264 encounters have individual or shared markers; 67 have location references and King Op is deferred. Unverified locations will be added in future releases.", "Blackmaw Hold and Alcaz Prison deferred. In-game map, Questie and performance tests remain pending.", "Hovering a boss, in the list or on the map, shows where it is (room, area or how it is triggered) when it has no exact marker." },
  } } },
  { v = "9.7.7.3", resumen = "Arreglos de la ventana compacta y de los personajes de Cuenta.", grupos = {
      { t = "Ventana compacta", "Arreglado: la misión de la línea del objetivo salía también arriba, en la lista de misiones del paso. Ahora sale una sola vez, abajo, con su progreso." },
      { t = "Cuenta", "Arreglado: en Personajes no salía ningún personaje, ni el que tienes conectado, si el juego no da el nombre del reino. Ahora se guarda igual y, si el reino llega después, no sale repetido.", "Con la lista vacía ya no se monta la cabecera de columnas encima del aviso.", "/ga informe dice también el reino, la clave del personaje y cuántos hay guardados." },
  }, en = { resumen = "Compact window and Account characters fixes.", grupos = {
      { t = "Compact window", "Fixed: the quest on the objective line also showed at the top, in the step's quest list. It now shows only once, at the bottom, with its progress." },
      { t = "Account", "Fixed: Characters showed no characters at all, not even the one logged in, if the game does not give the realm name. They are now saved anyway and, if the realm arrives later, they do not show twice.", "With an empty list, the column header no longer overlaps the notice.", "/ga informe also shows the realm, the character key and how many are saved." },
  } } },
  { v = "9.7.7.2", resumen = "La guía reconoce la rama en la que tienes tus talentos y revisión de las profesiones.", grupos = {
      { t = "Talentos", "Las ramas de arriba de la pestaña Talentos enseñan los puntos que tienes de verdad en cada una, no los del plan.", "Si tienes casi todos tus puntos en otra rama que la del plan (por ejemplo Furia con el plan de Armas), la guía pasa sola a esa especialización, te pide el siguiente talento de esa rama y lo dice en el chat.", "Si después eliges otra a mano con el botón Especialización, la guía la respeta." },
      { t = "Profesiones", "Encantamiento, Herrería, Ingeniería, Peletería y Cocina: rangos de recetas, instructores, vendedores y planes alternativos revisados con fuentes de Forever. Las cantidades siguen siendo estimaciones.", "Herboristería y Desuello: tramos más cortos según tu habilidad, con qué recoger y dónde, e instructores por facción. Los circuitos siguen siendo orientativos.", "Pesca: cañas, comida, campamentos, el concurso de Tuercespina y los peces que te faltan para Cocina y Alquimia." },
  }, en = { resumen = "The guide recognises the branch your talents are in, and a profession review.", grupos = {
      { t = "Talents", "The branches at the top of the Talents tab show the points you actually have in each one, not the plan's.", "If almost all your points are in a different branch from the plan's (for example Fury with the Arms plan), the guide switches to that specialization by itself, asks for that branch's next talent and says so in chat.", "If you then pick another one by hand with the Specialization button, the guide keeps it." },
      { t = "Professions", "Enchanting, Blacksmithing, Engineering, Leatherworking and Cooking: recipe ranges, trainers, vendors and alternative plans checked against Forever sources. Quantities are still estimates.", "Herbalism and Skinning: shorter brackets for your skill, what to gather and where, and trainers by faction. Routes are still approximate.", "Fishing: poles, food, camps, the Stranglethorn contest and the fish you still need for Cooking and Alchemy." },
  } } },
  { v = "9.7.7.1", resumen = "Revisión de jefes y botín de las mazmorras, equipo según tu especialización y planes de Sastrería revisados.", grupos = {
      { t = "Mazmorras", "Sima Ígnea, Salón de los Feudales y Cavernas de los Lamentos: 17 PNJ con ID y consejos; botín contrastado con tasas observadas.", "Minas de la Muerte, Colmillo Oscuro y Ventormenta: 24 encuentros y 93 asociaciones contrastadas; fuentes diferenciadas para Sneed y Fenrus.", "Brazanegra, Excavación, Dalaran, Gnomeregan y Horado Rajacieno: 33 registros y 123 asociaciones contrastadas; añadidos Lorgus Jett y recompensas omitidas.", "Monasterio Escarlata: 11 jefes, 43 asociaciones contrastadas y accesos por ala.", "Fase 1 sin cerrar: faltan otros jefes, botines, accesos y pruebas reales. El contenido de nivel alto aún sin confirmar se añadirá en próximas versiones." },
      { t = "Equipo", "Las mejoras de equipo usan pesos según tu especialización (sanador, lanzador, tanque o físico), orientativos: no son simulaciones de Forever.", "Al comparar un arma a dos manos con lo que llevas cuenta las dos piezas que sustituye.", "Primero salen las mejoras que puedes ponerte ya; las de más nivel dicen el nivel requerido.", "Si el objeto puede tener requisitos especiales (facción, clase, reputación) que la guía no puede confirmar, lo avisa y no lo da como mejora." },
      { t = "Sastrería", "Tres planes nuevos con seda alternativa (Capucha de seda azur y Toga de zahorí inferior), si tienes esas recetas aprendidas.", "Rangos de las recetas, instructores por facción, vendedores de patrones (Darnall, Pexmit, Meilosh, Qia) y requisitos contrastados con fuentes de Forever. Las cantidades siguen siendo estimaciones." },
  }, en = { resumen = "Dungeon boss and loot review, gear by specialisation and reviewed Tailoring plans.", grupos = {
      { t = "Dungeons", "Ragefire Chasm, Hall of Thanes and Wailing Caverns: 17 NPC IDs and tactics; cross-checked loot with observed rates.", "Deadmines, Shadowfang Keep and Stockade: 24 encounters and 93 cross-checked associations; separate sources for Sneed and Fenrus.", "Blackfathom Deeps, Excavation Site, Dalaran, Gnomeregan and Razorfen Kraul: 33 records and 123 sourced associations; added Lorgus Jett and missing rewards.", "Scarlet Monastery: 11 bosses, 43 sourced associations and wing access.", "Phase 1 remains open: remaining bosses, loot, access requirements and live tests. Unconfirmed high-level content will be added in future versions." },
      { t = "Gear", "Gear upgrades use weights for your specialisation (healer, caster, tank or physical). They are a guide, not Forever simulations.", "Comparing a two-handed weapon with what you wear counts both pieces it replaces.", "Upgrades you can wear now come first; higher-level ones show the required level.", "If an item may have special requirements (faction, class, reputation) the guide cannot confirm, it warns you and does not list it as an upgrade." },
      { t = "Tailoring", "Three new plans with an alternative silk path (Azure Silk Hood and Lesser Wizard's Robe), if you have those recipes.", "Recipe ranges, trainers by faction, pattern vendors (Darnall, Pexmit, Meilosh, Qia) and requirements checked against Forever sources. Quantities are still estimates." },
  } } },
  { v = "9.7.6", resumen = "Mapa en el modo mazmorra, modo banda, un icono por misión en la ventana compacta y revisión de profesiones, botín, buscador y convivencia opcional con Questie.", grupos = {
      { t = "Ventana compacta", "Cada misión de la ventana compacta lleva su icono, como la línea del objetivo: estrella amarilla si te faltan objetivos e interrogante amarillo si ya puedes entregarla. Así todas las líneas siguen el mismo criterio." },
      { t = "Modo mazmorra", "Al entrar en una mazmorra, su mapa sale en el panel, debajo de las misiones, con los jefes. «Ampliar» lo pone más grande a la derecha del panel y «Reducir» lo devuelve; la X lo cierra y el botón Mapa lo vuelve a abrir.", "Mapa y lista de jefes van juntos: al pasar el ratón por un jefe en uno, se resalta en el otro; con clic sale su botín y queda marcado en los dos. Con el mapa pequeño y con el ampliado.", "También en las bandas: al entrar sale el panel con sus jefes y su botín, y el mapa si el juego lo da.", "Se puede apagar en Opciones › General › Mapa en el modo mazmorra.", "Arreglado: con la guía en inglés no salían los dibujos de las mazmorras." },
      { t = "Ventanas", "La guía no abre ventanas nuevas: /ga centro enseña sus herramientas, cada una con su comando, en la ventana de informes de siempre.", "La ventana del botín y la de exportar o importar ajustes se cierran con Esc; la de exportar o importar también se mueve." },
    { t = "Herramientas", "Fuera unos cuarenta comandos que ya tenían su botón o su casilla, o que repetían otro (por ejemplo /ga opciones, /ga compacto, /ga marca, /ga costeprofesion o /ga viajes). Si escribes uno, la guía te dice dónde está ahora; /ga ayuda enseña solo los que quedan.", "Nuevo /ga centro: lista de herramientas (búsqueda, personaje, viajes y costes orientativos) con su comando.", "Excavación: corregidas las fuentes de botín y añadidos consejos de combate.", "Questie: modo convivencia opcional; suspende las marcas propias del mapa y la aceptación y entrega automáticas de esta guía mientras Questie esté cargado.", "Las rutas no se han modificado ni recalculado. Pendiente validar en el juego los costes, mapas, accesos, botín restante y rendimiento.", "Compra conjunta, comparación de planes, recetas confirmadas, precios visibles de subasta cuando la API lo permite, contexto y visitas agrupadas. Questie: se evita colocar puntos de ruta propios; texto de distancia limitado a cinco consultas por segundo. Catálogo integrado en Buscar; nuevas recomendaciones de equipo, reparación y rango de profesión. Primeros auxilios: cantidades revisadas." },
      { t = "Buscador", "Resultados paginados, pestañas adaptables, búsqueda sin tildes y por ID, acceso a fichas correctas y actualización del catálogo al cargar continentes. Probado con API simulada; falta probar en Forever." },
      { t = "Datos", "Dalaran: acceso por facción, rango orientativo 28–35, ocho jefes con consejos y tasas de botín observadas. Ciudad Sumergida y Lordaeron: 16 fichas de jefes, incluidos dos raros nuevos, y botín contrastado." },
      { t = "Pendiente", "Mapas orientativos: geometría y plantas faltantes sin certificar. No se han cambiado las rutas ni recalculado PX. Profesiones y botín restante pendientes de validación completa. Sin pruebas dentro de Forever ni mediciones reales de CPU o memoria." },
      { t = "Mapas", "Arreglado: en diez mapas de mazmorra faltaba la parte de arriba del dibujo (Minas de la Muerte 2, Gnomeregan 1, La Masacre, Ciudad de Dalaran, Salón de los Feudales, Stratholme, Zul'Farrak y otros tres). Los jefes y la entrada siguen en su sitio.", "Botón Cliente/Dibujo en el mapa: enseña el mapa del propio juego cuando lo tiene y vuelve al dibujo de la guía. Magister Kalendris ya se puede pulsar sobre su calavera." },
  }, en = { resumen = "Map in dungeon mode, raid mode, one icon per quest in the compact window, and a profession, loot, search and optional Questie coexistence review.", grupos = {
      { t = "Compact window", "Each quest in the compact window has its icon, like the objective line: a yellow star while objectives are missing and a yellow question mark when you can turn it in. Every line now follows the same rule." },
      { t = "Dungeon mode", "When you enter a dungeon, its map shows in the panel, under the quests, with the bosses. «Enlarge» makes it bigger to the right of the panel and «Shrink» puts it back; the X closes it and the Map button opens it again.", "Map and boss list work together: hovering a boss in one highlights it in the other; clicking shows its loot and keeps it marked in both. With the small and the enlarged map.", "Also in raids: when you enter, the panel shows its bosses and loot, and the map if the game provides it.", "It can be turned off in Options › General › Map in dungeon mode.", "Fixed: with the guide in English the dungeon drawings did not show." },
      { t = "Windows", "The guide opens no new windows: /ga centro lists its tools, each with its command, in the usual report window.", "The loot window and the export/import settings window close with Esc; the export/import one can also be moved." },
    { t = "Tools", "About forty commands that already had a button or a checkbox, or repeated another one, are gone (for example /ga opciones, /ga compacto, /ga marca, /ga costeprofesion or /ga viajes). If you type one, the guide tells you where it is now; /ga ayuda only lists the ones left.", "New /ga centro: list of tools (search, character, travel and estimated costs) with their commands.", "Excavation: corrected loot sources and added combat tips.", "Questie: optional coexistence mode suspends this guide's world map marks and automatic quest acceptance and turn-ins while Questie is loaded.", "Leveling routes are unchanged and XP was not recalculated. Costs, maps, access, remaining loot and performance still need in-game verification.", "Combined shopping, plan comparison, confirmed recipes, visible auction prices when the API allows it, context and grouped visits. Questie: own waypoint creation is suspended; distance text capped at five queries per second. Catalog integrated into Search; gear, repair and profession rank recommendations. First Aid quantities revised." },
      { t = "Search", "Paginated results, responsive tabs, accent-insensitive and ID search, correct detail navigation and catalog invalidation when continents load. Tested with a simulated API; live Forever testing pending." },
      { t = "Data", "Dalaran: faction access, suggested 28–35 range, eight bosses with tactics and observed loot rates. Sunken City and Lordaeron: 16 boss entries, including two new rares, and cross-checked loot." },
      { t = "Pending", "Maps are illustrative: geometry and missing floors are not certified. Routes and XP unchanged. Professions and remaining loot still need full validation. No in-client Forever tests or actual CPU or memory measurements." },
      { t = "Maps", "Fixed: ten dungeon maps were missing the top of the drawing (Deadmines 2, Gnomeregan 1, Dire Maul, Dalaran City, Hall of the Feudals, Stratholme, Zul'Farrak and three more). Bosses and the entrance stay where they were.", "Client/Artwork button on the map: shows the game's own map when it has one and goes back to the guide's drawing. Magister Kalendris can now be clicked on his skull." },
  } } },
  { v = "9.7.5", resumen = "Ventana compacta con las misiones del paso, recetas que comprar y que no, pestañas que caben y muchos arreglos pequeños.", grupos = {
      { t = "Profesiones", "En el instructor de profesión, el panel de recetas dice también qué no hace falta comprar (lo que la guía no usa para subir) y qué recetas usará más adelante y con cuánta habilidad.", "Si la guía no tiene plan para esa profesión con tu personaje, lo dice en vez de poner que ya lo tienes todo.", "Instructor de clase: lo que la guía no usa sale como «Opcional», y si no hay nada que comprar te dice a qué nivel volver y para qué. Lo mismo en la pestaña Hechizos." },
      { t = "Buscador", "Las cinco pestañas del buscador (Todo, Misiones, PNJ, Mazmorras y Ajustes) caben en el panel: «Ajustes» ya no sale cortada.", "Texto de ayuda de la caja más corto, para que no se corte." },
      { t = "Pestañas", "Las pestañas de Oro (Ahorro, Farmear y Profesiones), Bandas («Equipo antes de banda»), Mazmorras y Vuelos miden lo que su texto y, si no caben juntas, se reparten el ancho de la ventana.", "Las vistas de Cuenta (Hoy, Personajes y Buscar objeto) se colocan bien nada más abrirla, no solo al cambiar el tamaño.", "Hechizos: el botón «Llevarme al instructor» es más ancho y el texto ya no se corta.", "Hechizos: los filtros por especialización miden su texto («Protección», «Restauración»...) y ya no salen cortados." },
      { t = "Ventana compacta", "Debajo del paso sale una línea por cada misión del paso que llevas en el diario, y cuánto llevas de cada objetivo (por ejemplo, Veneno de escórpidos salados 1/6) o «lista para entregar». Hasta cinco." },
      { t = "Cuenta", "Arreglado: el mismo personaje podía salir dos veces en Personajes (uno guardado por una versión anterior, con otro nivel y otra zona). Ahora se juntan solos al conectar con él.", "Clic derecho en un personaje: lo quita de la lista (si ya no existe). Al pasar el ratón sale su zona entera, el reino y cuándo se vio." },
      { t = "Otros arreglos", "Los avisos de arriba en el centro saltan de línea en vez de cortarse.", "Equipo: el texto «Nada mejor que lo tuyo» es más corto y ya no se corta.", "En inglés, las misiones con comillas en el nombre (por ejemplo, Wanted: \"Hogger\") salían en español o con barras: arreglado.", "Botón «Usar» junto a la flecha: ya no saca un objeto de misión que no es del paso (salía la ampolla de Gnogaine en Las Mil Agujas). Ahora solo el que el juego da para la misión del paso o el que el paso nombra.", "Si lo guardado de una versión anterior tenía un dato con otra forma (paso, sección, posiciones, estadísticas, personajes de la cuenta...), la ventana podía no abrirse. Ahora se corrige solo al conectar.", "Arreglado: /ga informe no abría el informe para avisar de un fallo. Sus cabeceras ya dicen Guía del Aventurero en vez del nombre antiguo.", "En inglés, algunos mensajes del chat salían a medias en español (activado/desactivado, los nombres de ruta de /ga rutas, el talento que acabas de recibir, «a 88 m»): arreglado.", "Con la ventana estrecha, el título de Mazmorras se cortaba: ahora es solo «Mazmorras por nivel»." },
    }, en = { resumen = "Compact window with the step's quests, which recipes to buy and which not, tabs that fit and many small fixes.", grupos = {
      { t = "Professions", "At a profession trainer, the recipes panel also says what you do not need to buy (what the guide does not use to level) and which recipes it will use later and at what skill.", "If the guide has no plan for that profession on your character, it says so instead of saying you have everything.", "Class trainer: what the guide does not use shows as «Optional», and when there is nothing to buy it tells you at what level to come back and for what. The same in the Spells tab." },
      { t = "Search", "The five search tabs (All, Quests, NPCs, Dungeons and Settings) fit in the panel: «Settings» is no longer cut off.", "Shorter hint text in the box, so it is not cut off." },
      { t = "Tabs", "The tabs in Gold (Savings, Farming and Professions), Raids («Pre-raid gear»), Dungeons and Flights are as wide as their text and, if they do not fit together, share the window width.", "The Account views (Today, Characters and Search item) are laid out right as soon as it opens, not only when resizing.", "Spells: the «Take me to the trainer» button is wider and its text is no longer cut off.", "Spells: the specialization filters are as wide as their text («Beast Mastery», «Restoration»...) and are no longer cut off." },
      { t = "Compact window", "Under the step there is one line for each quest of the step you have in your log, with how far along each objective is (for example, Salty Scorpid Venom 1/6) or «ready to turn in». Up to five." },
      { t = "Account", "Fixed: the same character could show twice in Characters (one saved by an older version, with another level and zone). They are now merged when you log in with it.", "Right-click a character to remove it from the list (if it no longer exists). Hovering shows its full zone, realm and when it was last seen." },
      { t = "Other fixes", "The warnings at the top centre now wrap instead of being cut off.", "Gear: the «Nothing better than yours» text is shorter and no longer cut off.", "In English, quests with quotes in their name (for example, Wanted: \"Hogger\") showed in Spanish or with backslashes: fixed.", "«Use» button next to the arrow: it no longer offers a quest item that is not for the step (the Gnogaine phial showed up in Thousand Needles). Now only the item the game gives for the step's quest, or the one the step names.", "If data saved by an older version had a value in another shape (step, section, positions, statistics, account characters...), the window could fail to open. It is now fixed by itself on login.", "Fixed: /ga informe did not open the bug report. Its headers now say Adventurer's Guide instead of the old name.", "In English, some chat messages were half in Spanish (on/off, route names in /ga rutas, the talent you just got, «a 88 m»): fixed.", "With a narrow window the Dungeons title was cut off: it is now just «Dungeons by level»." },
    } } },
  { v = "9.7.4", resumen = "Talentos según lo que tienes puesto, rangos nuevos en las barras y total de cada objeto.", grupos = {
      { t = "Talentos", "La pestaña Talentos mira lo que tienes puesto en tu árbol: si pusiste un talento antes de tiempo o en otro orden, ya no te lo pide y el siguiente es el primero del plan que aún te falta.", "En el plan completo, lo que ya tienes sale en gris y lo que toca, resaltado, aunque no coincida con tu nivel.", "La pestaña se actualiza sola al cambiar los talentos, también desde la ventana del juego." },
      { t = "Barras", "Arreglado: al aprender un rango nuevo no salía el aviso para cambiarlo en las barras. Ahora usa los rangos de la ruta (no depende de que el juego dé el «Rango N» ni encuentre el hechizo por su nombre) y también se entera por el cambio del libro de hechizos.", "Los rangos viejos que ya tenías en las barras al conectar no se preguntan; con /ga rangos se buscan todos." },
      { t = "Mazmorras", "Arreglado el error ADDON_ACTION_FORBIDDEN (RegisterEvent) al entrar: el modo mazmorra ya no escucha el registro de combate, que Forever no deja usar. Los jefes muertos se marcan al acabar el encuentro o cuando tu objetivo muere." },
      { t = "Objetos", "En la información de un objeto (Guía del Aventurero · Información) sale cuántos tienes en total, con lo de las bolsas y lo del banco.", "Si tus otros personajes también lo tienen, sale cuántos tiene cada uno (lo último que vio la guía)." },
    }, en = { resumen = "Talents follow what you actually have, new ranks on your bars, and how many of each item you own.", grupos = {
      { t = "Talents", "The Talents tab looks at what is actually in your tree: if you took a talent early or in another order, it no longer asks for it and the next one is the first plan talent you are still missing.", "In the full plan, what you already have shows in grey and the one to take is highlighted, even if it does not match your level.", "The tab updates by itself when your talents change, also from the game window." },
      { t = "Bars", "Fixed: learning a new rank did not offer to swap it on your bars. It now uses the route's rank data (it no longer needs the game to give «Rank N» or find the spell by name) and also notices spellbook changes.", "Old ranks already on your bars when you log in are not asked about; /ga rangos looks for all of them." },
      { t = "Dungeons", "Fixed the ADDON_ACTION_FORBIDDEN (RegisterEvent) error on login: dungeon mode no longer listens to the combat log, which Forever does not allow. Dead bosses are marked when the encounter ends or when your target dies." },
      { t = "Items", "The item information (Adventurer's Guide · Information) shows how many you have in total, split into bags and bank.", "If your other characters have it too, it shows how many each one has (as last seen by the guide)." },
    } } },
  { v = "9.7.3", resumen = "Menos viajes en las misiones extra y nuevo /ga auditoriaruta.", grupos = {
      { t = "Rutas", "Nuevo /ga auditoriaruta: cuenta recogidas, entregas y misiones extra de la ruta activa y avisa de las que son de nivel superior al tramo. No cambia la ruta ni los ajustes.", "Menos viajes: antes del nivel 16 ninguna misión extra te manda a otro continente, y después solo si en el tuyo no quedan (de 10.095 a 4.462).", "Las misiones extra de cada sección van agrupadas por zona, siempre después de sus previas.", "Al final de la ruta sobra experiencia: se añade alrededor de un 10 % de un nivel por encima del 60.", "Las 47 rutas tienen entre 649 y 825 misiones extra (34.418 en total).", "Con la guía en inglés faltaban unos nombres de misión; ya salen todos." },
      { t = "Herramientas", "/ga materiales enseña también tus circuitos de recolección (si tienes Minería, Herboristería o Desuello); sigue el circuito con /ga recoleccion.", "/ga comprobar recuerda, en las misiones extra, que el nivel que pone la ruta es orientativo.", "/ga rendimiento enseña la memoria del addon si el juego lo permite." },
      { t = "Pendiente", "Llegar al 60 es un cálculo con la experiencia de cada misión de Questie Forever y los enemigos de sus objetivos: falta comprobarlo en el juego.", "Hay misiones extra de nivel algo más alto que el tramo (hasta 3 por encima de tu nivel): se cogen cuando tu nivel llega." },
    }, en = { resumen = "Less travel for extra quests and a new /ga auditoriaruta.", grupos = {
      { t = "Routes", "New /ga auditoriaruta: counts pickups, turn-ins and extra quests on the active route and flags those above the section level. It does not change the route or settings.", "Less travel: before level 16 no extra quest sends you to another continent, and after that only if yours has none left (from 10,095 to 4,462).", "Extra quests in each section are grouped by zone, always after their prerequisites.", "Some experience to spare at the end: about 10% of a level beyond 60 is added.", "All 47 routes have 649 to 825 extra quests (34,418 in total).", "A few quest names were missing with the guide in English; they all show now." },
      { t = "Tools", "/ga materiales also shows your gathering circuits (if you have Mining, Herbalism or Skinning); follow it with /ga recoleccion.", "/ga comprobar reminds you, on extra quests, that the level on the route is only a guide.", "/ga rendimiento shows the addon memory when the game allows it." },
      { t = "Pending", "Reaching 60 is an estimate from each quest's experience in Questie Forever and the enemies of its objectives: it still needs checking in game.", "Some extra quests are a little above the section level (up to 3 above yours): you take them when your level allows." },
    } } },
  { v = "9.7.2", resumen = "Las 47 rutas contienen misiones extra; la llegada al 60 era una estimación no certificada.", grupos = {
      { t = "Rutas", "Las 47 rutas tienen entre 635 y 809 misiones extra (34.547 en total): con ellas y sus bichos se calcula que todas las razas y clases llegan al 60, con margen.", "Cuando una zona se queda sin misiones, la ruta te lleva a otra zona de tu nivel para terminar el tramo.", "Zonas nuevas para misiones extra: La Garganta de Fuego, Las Estepas Ardientes, Las Tierras Devastadas, Silithus y el Paso de la Muerte.", "También entran misiones que empiezan en un objeto y las que se entregan en otra zona o en una capital.", "Las mazmorras siguen siendo opcionales: dan mucha experiencia, pero tú decides." },
      { t = "Pendiente", "Los nombres en español salen de Questie Forever; alguno puede variar un poco del juego.", "Falta comprobar en el juego que se llega al 60." },
    }, en = { resumen = "All 47 routes include extra quests; reaching 60 was an unverified estimate.", grupos = {
      { t = "Routes", "All 47 routes have 635 to 809 extra quests (34,547 in total): with them and their enemies, every race and class is estimated to reach 60, with room to spare.", "When a zone runs out of quests, the route takes you to another zone at your level to finish that stretch.", "New zones for extra quests: Searing Gorge, Burning Steppes, Blasted Lands, Silithus and Deadwind Pass.", "Quests that start from an object and quests turned in at another zone or a capital are included too.", "Dungeons are still optional: they give a lot of experience, but it is your choice." },
      { t = "Pending", "Spanish names come from Questie Forever; a few may differ slightly from the game.", "Reaching 60 with the route still needs checking in game." },
    } } },
  { v = "9.7", resumen = "Arreglos de los informes de novato y veterano: misiones en su orden, avisos y textos más claros.", grupos = {
      { t = "Interfaz", "El estilo Rápida ahora se llama Solo ruta y avisa de que habrá que matar enemigos si falta experiencia.", "Al volver a un paso anterior se avisa de que Mi nivel te lleva al tuyo.", "Perfiles opcionales (/ga perfil), comprobación del paso (/ga comprobar) y aviso si llevas Questie (/ga compatibilidad)." },
      { t = "Rutas", "Gnomo mago: el Memorándum se recoge después de entregar Los enanos modistos.", "Horda: Mensaje al Poblado Viento Libre antes de Apaciguar al centauro (22 rutas).", "Magos: Ventisca y Escudo de maná nuevos al 44, como dice la tabla de entrenamiento.", "Varita mística superior: ya no se recomienda en 46-50 (12 rutas).", "Mercenarios: aviso de ogros élite y de que conviene ir en grupo (19 rutas).", "Las 47 rutas tienen entre 200 y 360 misiones extra (13.681 en total) para no quedarte corto de nivel: misiones reales de Questie Forever o del catálogo del addon, de tu facción, raza y clase, en orden de cadena y sin élites.", "Consejos › Equipo: las mazmorras de tu nivel dan mucha experiencia; se recomiendan, pero tú decides." },
      { t = "Pendiente", "Suministros para El Cruce y Sopa de fangorroca con tropezones: Questie pide una misión antes y Wowhead dice que no; hay que mirarlo en el juego.", "Sin atajos de teclado." },
    }, en = { resumen = "Fixes from the new-player and veteran reports: quests in the right order, clearer warnings and texts.", grupos = {
      { t = "Interface", "The Fast style is now called Route only and warns that you will need to kill enemies if experience runs short.", "Going back to an earlier step reminds you that My level takes you to yours.", "Optional profiles (/ga perfil), step check (/ga comprobar) and a notice if Questie is loaded (/ga compatibilidad)." },
      { t = "Routes", "Gnome mage: Glyphic Memorandum is picked up after turning in Dwarven Outfitters.", "Horde: Message to Freewind Post before Pacify the Centaur (22 routes).", "Mages: new Blizzard and Mana Shield ranks at 44, as the training table says.", "Greater Mystic Wand: no longer recommended at 46-50 (12 routes).", "Mercenaries: warning about elite ogres and that a group helps (19 routes).", "All 47 routes have 200 to 360 extra quests (13,681 in total) so you do not fall behind: real quests from Questie Forever or the addon catalog, for your faction, race and class, in chain order and without elites.", "Tips › Gear: dungeons at your level give a lot of experience; they are recommended, but it is your choice." },
      { t = "Pending", "Supplies for the Crossroads and Mudrock Soup and Bugs: Questie asks for an earlier quest and Wowhead says it is not needed; check in game.", "No keyboard shortcuts." },
    } } },
  { v = "9.6", resumen = "La pestaña Guía, más clara: cada misión en una tarjeta con lo que hay que coger, hacer y entregar, y las opcionales en un desplegable.", grupos = {
      { t = "Guía", "Cada misión del paso sale en una tarjeta con tres pasos: Coger (a quién y dónde), Hacer (dónde, con lo que llevas de cada objetivo según tu registro de misiones) y Entregar (a quién y dónde).", "El paso al que apunta la flecha va en morado y los hechos, en gris con una marca. Pulsa un paso y la flecha te lleva allí.", "Lo que no es una misión (entrenar, volar, piedra de hogar) sale como una tarjeta con un solo paso «Ir».", "Sin el icono del PNJ: su nombre ya sale en Coger y Entregar. El texto largo del paso sale al pasar el ratón por la tarjeta.", "Arriba sigue todo igual: barra de experiencia, niveles, sección y pasos hechos de la ruta. Abajo, una sola línea «Luego» con lo que viene después y los botones Atrás y Saltar paso.", "Las opcionales cercanas van en el desplegable «Otras misiones cerca», cerrado de serie. Al abrirlo salen con su nivel, la distancia y quién las da; un clic y la flecha va allí, y con clic derecho no vuelven a salir.", "Si prefieres la Guía de antes, quita «Guía clara» en Ajustes › Avanzado › Paso." },
      { t = "Pestañas más claras", "Con «Guía clara» puesto, Hechizos, Talentos, Exploración y Mazmorras enseñan arriba lo que toca ahora y pliegan lo demás, como la Guía.", "Hechizos: arriba «Para aprender ya», con lo que puedes comprar en el instructor, y el botón «Llevarme al instructor» (el de tu clase en la ruta, el más cercano a tu paso). Lo demás va en «Más adelante y aprendidos».", "Talentos: una tarjeta «Ahora» con el talento que toca, los puntos libres y el botón Poner. Sin puntos libres, te dice cuál llega en el nivel siguiente. El plan entero va en un desplegable.", "Automatismos (con o sin Guía clara): arriba, la misma elección del tutorial, Automático o Lo hago yo, con lo que hace cada una. Si mezclas casillas sale «A tu medida».", "Exploración: tres tarjetas, dónde estás (misiones de la guía por hacer y hechas), tu piedra de hogar y el vuelo más cercano que te falta. Las misiones de la zona, los vuelos y Tu viaje van en un desplegable.", "Mazmorras: arriba «Para tu nivel ahora», la mazmorra de tu facción que más te conviene, con sus misiones, Llevarme y Ver ficha. La lista entera va en un desplegable." },
      { t = "Para empezar", "El tutorial tiene una pantalla nueva para elegir cómo quieres jugar. «Automático»: la guía pasa sola los pasos hechos, la flecha salta al siguiente destino y los talentos se ponen solos. «Lo hago yo»: pulsas «Saltar paso», eliges adónde va la flecha y pones los talentos tú. La pantalla explica qué da cada una.", "Viene marcado «Lo hago yo», como hasta ahora. Se cambia cuando quieras en Ajustes › Automatismos.", "En la tarjeta, «Hacer» dice qué hay que hacer con una frase del paso (por ejemplo, «mata 8 lobos al norte del pueblo»). Si el paso no lo dice, pone «Completa los objetivos» y debajo lo que llevas.", "Abajo, entre Atrás y Saltar paso, vuelve el botón «Mi nivel»: te lleva al paso que te toca por tu nivel.", "Si estás en otro continente y tu paso no está allí, la Guía te lo dice y te explica cómo volver (barco, zepelín o piedra de hogar)." },
      { t = "Arreglos", "La entrada de la Ciudad de Dalaran se marca en las Montañas de Alterac, como dice su ficha (antes salía en el Bosque de Argénteos).", "Si volvías a un paso ya hecho con Saltar paso, la guía se quedaba quieta y dejaba de avanzar sola hasta que pulsabas otra vez. Ya sigue avanzando.", "Profesiones ya no pone «Pasos 1-0 de 0» cuando una profesión no tiene pasos.", "Talentos: más seguro al poner los talentos de elección." },
  },
    en = { resumen = "A clearer Guide tab: each quest in a card with what to pick up, do and turn in, and optional quests in a drop-down.", grupos = {
      { t = "Guide", "Each quest of the step shows in a card with three steps: Pick up (who and where), Do (where, with your progress on each objective from your quest log) and Turn in (who and where).", "The step the arrow points to is purple and the finished ones are grey with a check. Click a step and the arrow takes you there.", "Anything that is not a quest (training, flying, hearthstone) shows as a card with a single “Go” step.", "No NPC icon: the name already shows in Pick up and Turn in. The long step text shows when you hover the card.", "The top stays the same: experience bar, levels, section and route steps done. At the bottom, a single “Then” line with what comes next and the Back and Skip step buttons.", "Nearby optional quests are in the “Other quests nearby” drop-down, closed by default. Open it to see their level, distance and who gives them; click one and the arrow goes there, right-click and it won't show again.", "If you prefer the old Guide, turn off “Clear guide” in Settings › Advanced › Step." },
      { t = "Clearer tabs", "With “Clear guide” on, Spells, Talents, Exploration and Dungeons show what matters now at the top and fold the rest, like the Guide.", "Spells: “Learn now” at the top, with what you can buy at the trainer, and a “Take me to the trainer” button (your class trainer on the route, the closest to your step). The rest is under “Later and learned”.", "Talents: a “Now” card with the talent to take, your free points and a Spend button. With no free points, it tells you which one comes at the next level. The whole plan is in a drop-down.", "Automations (with or without Clear guide): at the top, the same choice as in the tutorial, Automatic or I'll do it, with what each one does. If you mix settings it says “Custom”.", "Exploration: three cards, where you are (guide quests to do and done), your hearthstone and the closest flight path you are missing. Zone quests, flight paths and Your journey are in a drop-down.", "Dungeons: “For your level now” at the top, the best dungeon for your faction, with its quests, Take me and Details. The whole list is in a drop-down." },
      { t = "Getting started", "The tutorial has a new screen to choose how you want to play. “Automatic”: the guide moves past finished steps by itself, the arrow jumps to the next destination and talents are spent for you. “I'll do it”: you press “Skip step”, choose where the arrow goes and spend talents yourself. The screen explains what each one gives you.", "“I'll do it” is selected by default, as before. Change it any time in Settings › Automations.", "On the card, “Do” tells you what to do with a sentence from the step (for example, “kill 8 wolves north of the village”). If the step doesn't say, it shows “Complete the objectives” with your progress below.", "At the bottom, between Back and Skip step, the “My level” button is back: it takes you to the step for your level.", "If you are on another continent and your step is not there, the Guide tells you and explains how to get back (ship, zeppelin or hearthstone)." },
      { t = "Fixes", "The City of Dalaran entrance is marked in Alterac Mountains, as its entry says (it used to show in Silverpine Forest).", "If you went back to a finished step with Skip step, the guide stood still and stopped advancing by itself until you pressed again. It keeps advancing now.", "Professions no longer shows “Steps 1-0 of 0” when a profession has no steps.", "Talents: choice talents are spent more safely." },
    } } },
  { v = "9.5", resumen = "Marcador en pantalla como en retail, con la distancia en metros, modo pesca con un botón, Profesiones con las que has aprendido y nombres que no se pisan en Tu viaje.", grupos = {
      { t = "Flecha", "Nuevo ajuste «Marcador en pantalla (como en retail)»: un rombo sobre el mundo que apunta al destino de la flecha. Viene encendido y se quita en Ajustes › Básico o en Avanzado › Flecha.", "La distancia del rombo sale en metros: «450 m», «1.8 km»." },
      { t = "Pesca (botón retirado en la 9.8.6)", "Modo pesca: si llevas caña, sale un botón en pantalla. Un clic te pone la caña, guarda tus armas, baja la música, el ambiente y los diálogos, sube los efectos y lanza. Otro clic cuando pica saca el pez.", "5 s después de guardar el pez, o en cuanto se acaban los 20 s sin pez, vuelven tus armas y tus volúmenes. Si lanzas antes, sigues con la caña.", "El botón brilla al pasar el ratón por un banco de peces. Mayús + arrastrar para moverlo; se quita en Ajustes › Avanzado › General." },
      { t = "Hechizos", "Al aprender un rango nuevo de un hechizo que tienes en las barras, sale un aviso con los botones que siguen en el rango viejo: «Sustituir» los cambia por el nuevo con un clic, «Ahora no» no vuelve a preguntar por ese rango y «Siempre solo» lo hace sin preguntar desde entonces.", "Si lo aprendes en combate, el aviso espera a que acabe. /ga rangos busca en las barras cuando quieras; se ajusta en Ajustes › General." },
      { t = "Profesiones", "La pestaña Profesiones enseña las que ha aprendido tu personaje, no las que recomienda la ruta, cada una con su guía para subirla de 1 a 300. Si aprendes u olvidas una, la pestaña cambia sola.", "Van en dos filas, como en el juego: Principales y Secundarias (Primeros auxilios, Cocina y Pesca).", "Si aún no tienes ninguna, te dice que puedes aprender dos principales, cuáles recomienda la guía para tu clase y que las tres secundarias se pueden aprender todas.", "Cocina y Pesca tienen guía: qué cocinar o dónde pescar en cada tramo, dónde se compra cada receta, los instructores de tu facción y cuántos materiales llevas." },
      { t = "Mascotas", "Cazador: 24 bestias propias de WoW Forever en la Isla Zephras, con su nivel, su velocidad de ataque y dónde salen.", "Dos familias nuevas de Forever: Zorro (Danza del embaucador) y Ave rapaz (¡Mío!). El Oso aprende Vapulear y el Cangrejo, Pellizco.", "Casi todas van con su nombre en inglés y están sin comprobar en el juego." },
      { t = "Arreglos", "Guerrero: las entregas de [Cicloniano] y [Esencia del exilio] (arma torbellino) ya tienen su destino y el paso avanza solo al entregarlas.", "La descripción del addon ya no dice que las mazmorras tienen mapa (están apagados mientras se rehacen).", "El botón Buscar de la barra lateral lleva una lupa: antes tenía el mismo catalejo que Exploración.", "Talentos: los puntos de cada talento (3/3) se leen mejor sobre el icono, en amarillo si está completo y en verde si le faltan; los puntos de cada rama ya no se cortan." },
      { t = "Mapas de mazmorras", "Vuelven los mapas de mazmorras, todos redibujados con el mismo estilo: 59 plantas de 24 mazmorras, cuadrados y con el nombre de la mazmorra arriba.", "Cada mapa lleva la entrada y una calavera en cada jefe. Pasa el ratón por una calavera y su botín sale debajo del mapa.", "Nuevos: las alcantarillas de Dalaran, el Bastión Krol'dok y la Ciudad Sumergida (estos dos sin jefes marcados: aún no se sabe dónde están)." },
      { t = "Exploración", "En «Tu viaje», los nombres de las zonas ya no se pisan: cada uno busca un hueco alrededor de su punto. Si no cabe, sale al pasar el ratón." },
      { t = "Nombre y comandos", "La carpeta del addon pasa a llamarse GuiaAventurero: borra la carpeta GuiaLeveo. Para no perder tu progreso, con el juego cerrado cambia el nombre de los archivos GuiaLeveo.lua de WTF (los de SavedVariables de tu cuenta y de cada personaje) a GuiaAventurero.lua; la guía pasa sola lo guardado. El LEEME dice dónde están.", "Los comandos son ahora /ga: /ga abre la guía, /ga ayuda enseña todos. /guialeveo y /gleveo siguen valiendo.", "El addon lleva licencia GPL-3.0." },
  },
    en = { resumen = "On-screen marker like retail, with the distance in metres, a one-button fishing mode, Professions with the ones you learned and names that no longer overlap in Your journey.", grupos = {
      { t = "Arrow", "New setting “On-screen marker (like retail)”: a diamond over the world pointing to the arrow's destination. It is on by default; turn it off in Settings › Basic or Advanced › Arrow.", "The diamond's distance is shown in metres: “450 m”, “1.8 km”." },
      { t = "Fishing (button removed in 9.8.6)", "Fishing mode: if you carry a fishing pole, a button shows on screen. One click equips the pole, stores your weapons, lowers music, ambience and dialogue, raises effects and casts. Another click when it bites reels in the fish.", "5 s after the fish is in your bags, or as soon as the 20 s run out with no fish, your weapons and volumes come back. If you cast again before that, you keep the pole.", "The button glows when you hover a fishing pool. Shift + drag to move it; turn it off in Settings › Advanced › General." },
      { t = "Spells", "When you learn a new rank of a spell on your action bars, a prompt lists the buttons still on the old rank: “Replace” swaps them in one click, “Not now” won't ask about that rank again and “Always, by itself” does it without asking from then on.", "If you learn it in combat, the prompt waits until combat ends. /ga rangos checks your bars whenever you want; adjust it in Settings › General." },
      { t = "Professions", "The Professions tab shows the ones your character has learned, not the ones the route recommends, each with its 1-300 leveling guide. If you learn or unlearn one, the tab changes by itself.", "They are in two rows, like in the game: Primary and Secondary (First Aid, Cooking and Fishing).", "If you have none yet, it tells you that you can learn two primary ones, which ones the guide recommends for your class and that you can learn all three secondary ones.", "Cooking and Fishing have a guide: what to cook or where to fish in each range, where to buy each recipe, your faction's trainers and how many materials you carry." },
      { t = "Pets", "Hunter: 24 beasts of WoW Forever on Zephra's Isle, with their level, attack speed and where they are.", "Two new Forever families: Fox (Trickster's Dance) and Bird of Prey (Mine!). Bears learn Swipe and Crabs, Pinch.", "Not checked in the game yet." },
      { t = "Fixes", "Warrior: the turn-ins of [Cyclonian] and [Essence of the Exile] (whirlwind weapon) now have their destination and the step advances by itself when you turn them in.", "The addon description no longer says dungeons have maps (they are off while being redone).", "The Search button on the side bar has a magnifying glass: it used to have the same spyglass as Exploration.", "Talents: the points of each talent (3/3) are easier to read on the icon, yellow when complete and green when not; the points of each tree are no longer cut off." },
      { t = "Dungeon maps", "Dungeon maps are back, all redrawn in the same style: 59 floors of 24 dungeons, square and with the dungeon name on top.", "Each map shows the entrance and a skull on every boss. Hover a skull and its loot shows below the map.", "New: the Dalaran sewers, Krol'dok Stronghold and the Drowned City (these two without boss marks: their locations are not known yet)." },
      { t = "Exploration", "In “Your journey”, zone names no longer overlap: each one finds a free spot around its dot. If none fits, it shows when you hover." },
      { t = "Name and commands", "The addon folder is now called GuiaAventurero: delete the GuiaLeveo folder. To keep your progress, with the game closed rename the GuiaLeveo.lua files in WTF (the SavedVariables of your account and of each character) to GuiaAventurero.lua; the guide moves your data over by itself. The README says where they are.", "Commands are now /ga: /ga opens the guide, /ga ayuda lists them all. /guialeveo and /gleveo still work.", "The addon is licensed under GPL-3.0." },
    } } },
  { v = "9.4.2", resumen = "Más sencilla: la Guía solo con la ruta, Ajustes Básico, avisos que llevan a arreglarlo, pestañas en las mazmorras y flechas en el equipo.", grupos = {
      { t = "Más sencilla", "La pestaña Guía enseña solo la ruta, sus misiones y las opcionales. Sin minimapa, sin el paso ya hecho y sin tarjetas de avisos, grupo ni ahorro. «Llegada al 60» sale solo al llegar al 60.", "Ajustes: nueva pestaña Básico con los 11 ajustes que más se usan. Los demás están en Avanzado.", "«Antes de salir» y los avisos de comida, bolsas y equipo salen flotando en el centro de la pantalla. Un clic te lleva a arreglarlo: el posadero, las bolsas, la pestaña Equipo o dónde comprar munición.", "Talentos y Profesiones se mueven con la rueda del ratón, como el resto de listas. La nota de cada talento ocupa una línea; entera, al pasar el ratón.", "Equipo sin el bloque Dinero (está en Oro) y con más objetos en «Mejor a tu nivel». Exploración sin «Destino de la flecha». Hechizos enseña solo el rango siguiente; todos los rangos, al pasar el ratón por el icono.", "/ga ayuda enseña los comandos útiles; todos, con /ga ayuda todo." },
      { t = "Mazmorras", "Cada mazmorra tiene dos pestañas: Misiones y Jefes y botín. Si ya tienes todas sus misiones, se abre en Jefes.", "La lista ya no salta de página con la rueda y se ve hasta abajo.", "Los mapas de mazmorras y bandas están apagados mientras se rehacen. En Bandas, el botón Botín enseña lo que sueltan sus jefes." },
      { t = "Equipo", "Flechas verdes y rojas en el botín y en los tooltips de los objetos, también en las bolsas. El veredicto dice cuánto mejor o peor es en %." },
      { t = "Arreglos", "Talentos daba un error si elegías una especialización distinta de la de la guía.", "Las ranuras vacías de Equipo salen con su icono.", "La Sima Ígnea ya no dice que es nueva de Forever.", "El mago con comida y bebida conjuradas ya no recibe el aviso de comprarlas.", "El botón Personaje enseña el icono de tu clase, no el de tu especialización.", "Sacerdote y Paladín Sagrado ponen sus 51 puntos de talento.", "Los símbolos que el juego no dibuja salen como iconos.", "En cada idioma, los talentos salen solo con su nombre en ese idioma." },
  },
    en = { resumen = "Simpler: the Guide with only the route, Basic settings, warnings that take you to the fix, dungeon tabs and arrows on gear.", grupos = {
      { t = "Simpler", "The Guide tab shows only the route, its quests and the optional ones. No minimap, no step you already did and no warning, group or savings cards. “Reaching 60” only shows at level 60.", "Settings: new Basic tab with the 11 most used settings. The rest are in Advanced.", "“Before you leave” and the food, bag and gear warnings float in the middle of the screen. Click one to fix it: the innkeeper, your bags, the Gear tab or where to buy ammo.", "Talents and Professions scroll with the mouse wheel, like the other lists. Each talent note takes one line; the full note is on mouse-over.", "Gear without the Money block (it is in Gold) and with more items in “Best at your level”. Exploration without “Arrow destination”. Spells shows only the next rank; all ranks on the icon's tooltip.", "/ga ayuda shows the useful commands; all of them with /ga ayuda todo." },
      { t = "Dungeons", "Each dungeon has two tabs: Quests and Bosses and loot. If you have done all its quests, it opens on Bosses.", "The list no longer jumps a page with the wheel and you can see it to the bottom.", "Dungeon and raid maps are off while they are being redone. In Raids, the Loot button shows what their bosses drop." },
      { t = "Gear", "Green and red arrows on loot and on item tooltips, also in your bags. The verdict says how much better or worse it is in %." },
      { t = "Fixes", "Talents gave an error if you chose a different spec from the guide's.", "Empty Gear slots show their icon.", "Ragefire Chasm no longer says it is new in Forever.", "A mage with conjured food and water no longer gets the warning to buy them.", "The Character button shows your class icon, not your spec's.", "Holy Priest and Holy Paladin place all 51 talent points.", "Symbols the game can't draw are shown as icons.", "In each language, talents show only their name in that language." },
    } } },
  { v = "9.4.1", resumen = "Mapas de mazmorra dibujados por la guía, más misiones de clase y arreglos en inglés.", grupos = {
      { t = "Mapas", "Los mapas de mazmorra que trae la guía son ahora dibujos propios, calcados a mano sala por sala, sin las imágenes de otras webs.", "La entrada de cada mazmorra sale marcada con un remolino azul.", "Los jefes se marcan encima como antes. El Bancal del Creador, la Ciudad Sumergida, el Bastión Krol'dok y la planta clásica de Atal'Hakkar ya no tienen dibujo: salen con su lista de jefes.", "Mapa grande: los jefes van debajo del dibujo y el botín del jefe elegido, a su derecha, dentro de la misma ventana." },
      { t = "Clase", "Sacerdote: las prendas del nivel 5 y los hechizos de raza de los niveles 10 y 20 (Oración desesperada, Custodia de miedo, La Gracia de Elune, Peste devoradora...).", "Mago: las togas de los niveles 15 y 26, la Varita Furia de hielo (30) y Poder celestial (35).", "Chamán de la Alianza: los cuatro tótems.", "Rhok'delar: las cinco misiones con la flecha hasta los Ancestros de Frondavil." },
      { t = "Inglés", "Los nombres de 25 misiones salían mal en inglés (por ejemplo, «Protección» en lugar de Report to Thomas).", "Los materiales de profesión salen en inglés.", "Traducidos el título de Novedades y la siguiente sección de la posada." },
      { t = "Arreglos", "El botón Personaje no se abría si la última subpestaña que miraste era Clase: volvía a la guía." },
  },
    en = { resumen = "Dungeon maps drawn by the guide, more class quests and English fixes.", grupos = {
      { t = "Maps", "The dungeon maps that come with the guide are now its own drawings, traced by hand room by room, without other websites' images.", "Each dungeon's entrance is marked with a blue swirl.", "Bosses are marked on top as before. The Maker's Terrace, the Sunken City, Krol'dok Bastion and the classic floor of Atal'Hakkar no longer have a drawing: they show their boss list.", "Big map: the bosses are below the drawing and the chosen boss's loot is to their right, in the same window." },
      { t = "Class", "Priest: the level 5 garments and the race spells at levels 10 and 20 (Desperate Prayer, Fear Ward, Elune's Grace, Devouring Plague...).", "Mage: the level 15 and 26 robes, the Icefury Wand (30) and Celestial Power (35).", "Alliance shaman: the four totems.", "Rhok'delar: the five quests with the arrow to the Ancients in Felwood." },
      { t = "English", "25 quest names were wrong in English (for example, \"Protección\" instead of Report to Thomas).", "Profession materials are shown in English.", "Translated the What's new title and the inn's next section." },
      { t = "Fixes", "The Character button didn't open if the last sub-tab you viewed was Class: it went back to the guide." },
    } } },
  { v = "9.4", resumen = "Nuevo nombre, Guía del Aventurero: mazmorras y bandas, oro, especialización a elegir, misiones de clase, vuelos por descubrir y más ayuda en grupo.", grupos = {
      { t = "Nombre", "La guía se llama ahora Guía del Aventurero (en inglés, Adventurer's Guide), porque ya no es solo para levear.", "Se sigue abriendo con /ga y conserva tus ajustes y tu progreso." },
      { t = "Especialización", "Al tener tu primer talento (nivel 10) la guía te pregunta qué especialización quieres y te recomienda la que sube más rápido.", "La de la guía sigue el plan de talentos de la ruta. Con las otras, la guía pone sola los talentos clave que encuentra en tu árbol y te dice los que tienes que poner a mano.", "Se cambia con /ga especializacion o en Personaje › Clase." },
      { t = "Mazmorras y bandas", "El botón Mazmorras se llama ahora Mazmorras y bandas y tiene dos pestañas, una para cada cosa.", "Bandas: cada banda con su entrada (Llevarme), los pasos para poder entrar de tu facción con el estado de cada misión y el equipo antes de banda de tu clase con dónde sale.", "Mapa grande en el centro de la pantalla con los jefes de la mazmorra o la banda: al pulsar un jefe ves su botín." },
      { t = "Oro", "Botón Oro en la barra lateral con tres pestañas.", "Ahorro (la principal): tu oro, el de la cuenta, lo ganado hoy y lo que te falta para la equitación y la montura.", "Farmear: sitios para sacar oro según tu nivel, con Llevarme.", "Profesiones: qué vender con cada profesión según tu habilidad, las tuyas primero." },
      { t = "Clase", "Pestaña Personaje › Clase: las misiones de clase importantes como rutas cortas (forma de oso, tótems, demonios y monturas del brujo, Destrero del paladín, Rhok'delar, actitudes del guerrero, venenos...), cada una con Llevarme.", "Cazador: pestaña Rangos en Mascotas, con cada habilidad de mascota, sus rangos y una bestia cercana que la enseña.", "Avisos nuevos: mascota descontenta y, para el brujo, sin piedra de salud teniendo fragmentos de sobra." },
      { t = "Vuelos", "Por descubrir: los puntos de vuelo de tu facción que aún no tienes, por continente y por cercanía, con Llevarme. Está en Exploración › Puntos de vuelo y en /ga vuelos." },
      { t = "Grupo", "«Ir» en cada compañero: la flecha te lleva a donde está.", "«Compartir misiones»: comparte con el grupo las misiones que algún compañero con la guía no lleva." },
  },
    en = { resumen = "New name, Adventurer's Guide: dungeons and raids, gold, a spec of your choice, class quests, flight paths to discover and more group help.", grupos = {
      { t = "Name", "The guide is now called Adventurer's Guide (Guía del Aventurero in Spanish), because it is no longer only for leveling.", "It still opens with /ga and keeps your settings and progress." },
      { t = "Specialization", "When you get your first talent (level 10) the guide asks which specialization you want and recommends the one that levels fastest.", "The guide's spec follows the route's talent plan. With the other two, the guide places the key talents it finds in your tree and tells you which ones to place by hand.", "Change it with /ga especializacion or in Character › Class." },
      { t = "Dungeons and raids", "The Dungeons button is now called Dungeons and raids and has two tabs, one for each.", "Raids: each raid with its entrance (Take me), your faction's attunement steps with the status of each quest, and your class's pre-raid gear with where it drops.", "Big map in the middle of the screen with the dungeon or raid bosses: click a boss to see its loot." },
      { t = "Gold", "Gold button on the side bar with three tabs.", "Savings (the main one): your gold, your account's gold, what you earned today and what you still need for riding and a mount.", "Farming: places to make gold for your level, with Take me.", "Professions: what to sell with each profession for your skill, yours first." },
      { t = "Class", "Character › Class tab: the important class quests as short routes (bear form, totems, warlock demons and mounts, paladin charger, Rhok'delar, warrior stances, poisons...), each with Take me.", "Hunter: Ranks tab in Pets, with each pet ability, its ranks and a nearby beast that teaches it.", "New alerts: unhappy pet and, for warlocks, no healthstone while carrying spare shards." },
      { t = "Flight paths", "To discover: your faction's flight paths you don't have yet, by continent and distance, with Take me. It is in Exploration › Flight paths and in /ga vuelos." },
      { t = "Group", "\"Go\" on each party member: the arrow takes you to where they are.", "\"Share quests\": shares with the group the quests a member with the guide doesn't have." },
    } } },
  { v = "9.3.5", resumen = "La guía, en inglés: ventana, opciones, rutas, misiones y datos, con la opción de idioma en Ajustes.", grupos = {
      { t = "Idioma", "Toda la guía se puede usar en inglés: ventana, opciones, avisos, pestañas y los textos de las 47 rutas.", "Misiones, PNJ, objetos y zonas salen con sus nombres oficiales en inglés.", "En Ajustes › General hay una opción de idioma: Automático (el del cliente), Español o English. El cambio vale del todo al recargar (/reload).", "/ga idioma es, en o auto cambia el idioma desde el chat." },
      { t = "Ruta", "Las palabras clave del paso (acepta, mata, entrega...) también se resaltan con la guía en inglés." },
      { t = "Novedades", "Esta pantalla sale en inglés desde esta versión; lo de las versiones anteriores sigue en español." },
  },
    en = { resumen = "The guide in English: window, options, routes, quests and data, with a language option in Settings.", grupos = {
      { t = "Language", "The whole guide can be used in English: window, options, alerts, tabs and the texts of all 47 routes.", "Quests, NPCs, items and zones use their official English names.", "Settings › General has a language option: Automatic (your client's), Español or English. The change takes full effect after a reload (/reload).", "/ga idioma es, en or auto changes the language from chat." },
      { t = "Route", "The step's key words (accept, kill, turn in...) are highlighted in English too." },
      { t = "What's new", "This screen is in English from this version on; older versions are still listed in Spanish." },
    } } },
  { v = "9.3", resumen = "Botón Mascotas para cazadores y brujos: familias y bestias que se pueden domesticar, tus mascotas, establos, demonios e instructores.", grupos = {
      { t = "Cazador", "Botón Mascotas en la barra lateral. Solo lo ven los cazadores y los brujos.",
        "Familias: las 17 familias con su icono, habilidades y dieta, y 484 bestias que se pueden domesticar con su nivel, zona y sitio, con Llevarme. Las raras llevan el dragón plateado en la esquina, como en el juego.",
        "Dentro de cada familia, tic verde si ya la tienes (activa o en el establo) y X roja si no. La seleccionada, con el color del tema.",
        "Mis mascotas: la que llevas y lo que sabe. Establos: Guardadas (las del establo, se apuntan al abrirlo) y Maestros (maestros de establos e instructores de mascotas de tu facción, los de tu zona primero, con Llevarme)." },
      { t = "Brujo", "Demonios: Diablillo, Abisario, Súcubo, Manáfago, Infernal y Guardia apocalíptico, con su papel, sus habilidades y dónde empieza la misión según tu raza.",
        "Mis demonios: el que llevas y los que ya sabes invocar, y tus fragmentos de alma. Instructores: los de demonios de tu facción, con Llevarme." },
  } },
  { v = "9.2.1", resumen = "Arreglo del mapa: las líneas de una zona ya no salen en las demás.", grupos = {
      { t = "Arreglos", "Mapa del mundo: las líneas de «Sección entera» de un mapa seguían saliendo al cambiar a otro mapa. Ahora cada mapa enseña solo las suyas, y se vuelven a dibujar aunque falle algún icono de destino." },
  } },
  { v = "9.2", resumen = "Resumen al acabar cada sección, la sección entera en el mapa, iconos y tiempos reales por paso, aviso grande de objetivo y estilo Clásico Blizzard.", grupos = {
      { t = "Ruta", "Al acabar una sección, un resumen: tiempo, niveles, XP, misiones, muertes, oro, cómo vas frente a la media de la cuenta, el paso que más te costó y lo que viene. /ga resumen lo vuelve a enseñar.",
        "Cada paso lleva un icono según lo que hay que hacer: aceptar, matar o recoger, entregar, vuelo, instructor, piedra de hogar o ir a un sitio.",
        "La Horda nunca coge una ruta de la Alianza: si no hay ruta de tu clase y raza, se usa otra de tu clase y de tu facción.",
        "Pícaros: el paso de Forzar cerraduras 70-80 avanza solo al llegar a 80.",
        "Horda: Clarofluvial (nivel 36-44) sale ya en las opcionales de la Horda, con 104 misiones (24 de las dos facciones y 80 solo de la Horda, de Wowhead). Nombres en inglés donde Wowhead aún no los tiene en español.",
        "Druida tauren: los pasos del colgante de Forma acuática avanzan solos al tener las piezas.",
        "Arreglos en las rutas de la Horda: El vínculo de los brujos orco, trol y no-muerto se hace en el círculo de Orgrimmar (antes apuntaba a Ventormenta); la lección de divinidad del paladín no-muerto, en Entrañas (antes en Elwynn); y el druida tauren y el elfo tenían cambiada la misión de Claro de la Luna (Una lección que aprender)." },
      { t = "Tus tiempos", "Lo que tarda cada paso sale de lo que tardas tú; si no, de la media de la cuenta corregida por tu ritmo, o de lo que tardas en pasos parecidos.",
        "Lo usan la línea de pasos, la vista previa, lo que queda de sección y la llegada al 60, que ahora dice lo fiable que es, los pasos donde más tardas y tus minutos por sección." },
      { t = "Mapa", "La sección entera en el mapa del mundo: los pasos numerados y unidos, verde lo hecho, tu color el actual y gris lo que falta. Casilla «Sección entera» en el propio mapa.",
        "«Me falta XP»: 12 sitios corregidos (campamento movido o niveles ajustados a los enemigos que hay de verdad).",
        "Recolección: 17 paradas de los circuitos que no tenían filones ni hierbas cerca, movidas al sitio con más." },
      { t = "Arreglos", "Cuenta: vuelve el selector Hoy / Personajes / Buscar objeto, que no se veía (solo salía Hoy). Tus personajes estaban guardados; solo faltaba el botón para verlos.", "Mapa del mundo: las líneas de colores de «Sección entera» salían corridas, fuera de su sitio; ahora unen los círculos de cada paso.", "Al instalar el addon con un personaje ya avanzado, la guía da por hechas las misiones de las que ya hiciste la versión alternativa o una parte posterior de la cadena (por ejemplo la misión de Redención del paladín humano), también las de clase." },
      { t = "Datos", "Botín de los jefes nuevos (Bancal del Creador, Prisión de Alcaz, Bastión Faucenegra) y de Bazzalan, con el % de caída.", "Personaje › Equipo › Mejor a tu nivel: además del botín de las mazmorras, las recompensas de las próximas misiones de tu ruta (hasta 2 niveles por encima) que mejoran lo que llevas.", "Biblioteca › Bolsas: 9 misiones más (4 de la Horda) y cada facción ve solo las suyas.", "Mazmorras: todas las misiones tienen ya su id y 13 su nombre en español. Reputación: intendentes del Alba y de Meilosh con Llevarme; la Hermandad de la Caballería (Clarofluvial, solo Alianza) con su nombre en español.", "Sastrería 205-234: cuántas Madejas (11) y Cinturones (21) de paño rúnico hacer, con sus materiales.", "Unos 40 nombres de personajes que seguían en inglés (jefes, dónde se recoge una misión, vendedores de monturas) ya salen en español." },
      { t = "Avisos", "Al completar un objetivo, aviso grande en el centro con sonido; si ya no queda nada, dice dónde entregar. Ajustes › Avisos: Grande, Pequeño o No." },
      { t = "Un solo addon", "Vuelve a ser una sola carpeta, GuiaLeveo. Al entrar, igual que elige tu ruta, la guía mira en qué continente estás y solo prepara las opcionales de ahí y de tu facción; las del otro continente se preparan solas al llegar, sin /reload. Si tenías la 9.1, borra GuiaLeveo_Kalimdor y GuiaLeveo_Reinos." },
      { t = "Aspecto", "Selector de estilo en Ajustes › Aspecto: Moderno (el de siempre, antes «estilo C») o Clásico Blizzard (borde dorado, cabecera y botones rojos, como las ventanas del juego)." },
  } },
  { v = "9.1", resumen = "La guía te recoloca sola, zonas de misión en el mapa, llegada al 60, recolección, editor de rutas, informe de fallos y un addon más ligero.", grupos = {
      { t = "Ruta", "Se recalcula sola si te saltas pasos (ya hiciste 3 o más de los siguientes), si mueres 3 veces en 10 minutos en un paso o si vas 2 niveles por encima de la sección. Siempre con Deshacer. Ajustes › Paso › Recalcular la ruta: Sola, Preguntar o No.",
        "< y > de la Guía abren una vista previa de la sección (zonas, pasos, tiempo, vuelos y mazmorras) sin mover tu progreso. Con Mayús cambian de sección como antes. También /ga vista.",
        "Editor de rutas (/ga editor o Ajustes › Datos): haz tu ruta o copia la sección en la que estás, ordena pasos, añade destinos con su misión y compártela con un código de texto." },
      { t = "Mapa", "Zona de misión sombreada en el mapa del mundo y en el minimapa para cada objetivo del paso.",
        "Botón junto a la flecha para usar el objeto de misión cuando estás cerca del objetivo." },
      { t = "Tu ritmo", "Llegada al 60: horas de juego que te faltan con tu ritmo real y en qué nivel y sección acabarás hoy si juegas 30 min, 1, 2, 3 o 4 h.",
        "«Me falta XP»: si te faltan niveles para la sección, sitios con enemigos de tu nivel cerca, con Llevarme.",
        "Al 60, «Y ahora qué»: profesiones por subir, reputaciones sin exaltar y mazmorras de nivel 60." },
      { t = "Profesiones", "Ruta de recolección por zona según tu nivel de Minería, Herboristería o Desuello. Solo sale si tienes alguna, y solo la tuya. La flecha te lleva por la vuelta." },
      { t = "Oro", "Ajustes › Avisos › Reservar oro para el 40: las compras automáticas en los instructores no gastan lo del ahorro (equitación, montura y doble especialización)." },
      { t = "Datos y fallos", "/ga informe: versión, personaje, paso, errores, pasos atascados y el diagnóstico, en un texto para copiar y pegar.",
        "Copia de seguridad de lo guardado al instalar una versión nueva. /ga restaurar (o Ajustes › Datos) la recupera.",
        "/ga ayuda por temas: ruta, personaje, profesiones, ventana, datos y diagnóstico." },
      { t = "Más ligero", "Las misiones opcionales van en dos carpetas nuevas, GuiaLeveo_Kalimdor y GuiaLeveo_Reinos, que se cargan solas al llegar a cada continente, y solo con lo de tu facción: unos 4 MB menos de memoria.",
        "La bienvenida al conectar se quita con «No volver a mostrar» en la propia ventana o en Ajustes › General (para toda la cuenta)." },
  } },
  { v = "9.0", resumen = "Interfaz nueva (estilo moderno): barra lateral, barra de XP siempre a la vista, línea de pasos, modo mazmorra, Cuenta › Hoy y mucho más.", grupos = {
      { t = "Ventana nueva", "Barra lateral de iconos: Guía, Personaje, Profesiones y Exploración arriba; Mazmorras, Reputación, Biblioteca, Cuenta y Colección debajo; Buscar, tamaño y Ajustes abajo. El nombre sale al pasar el ratón.",
        "Las subpestañas son un selector. Color de acento morado de serie (dorado, clase, verde y el resto en Ajustes › Aspecto).",
        "Tres tamaños: completa, compacta (XP y el paso) y franja (una línea con el paso y la distancia). Botón de abajo o doble clic en el retrato.",
        "La ventana se pega a los bordes de la pantalla y bajo el minimapa al soltarla cerca.",
        "Transparencia de toda la ventana (Ajustes › General) para ver el juego detrás; opaca al pasar el ratón." },
      { t = "Barra de experiencia", "Arriba en todas las pestañas: nivel, XP, lo que falta, la XP de las misiones completadas sin entregar (naranja) y la descansada (azul).",
        "Con el modo discreto en combate, la barra se queda en pantalla y brilla al matar." },
      { t = "Guía", "Línea de tiempo: el paso anterior arriba y los siguientes abajo con su XP y lo que tardan; al pasar el ratón, la recompensa (la recomendada, marcada).",
        "Minimapa en la caja del paso con tu posición, el camino y el destino. Clic: el mapa grande.",
        "Avisos en píldoras: clic para abrir cada uno; los urgentes salen abiertos.",
        "Con la ventana cerrada, compacta o en franja, los avisos urgentes y el talento por gastar salen unos segundos en pantalla.",
        "«Antes de salir» de una zona: también comida, bebida, reactivos y munición que conviene llevar." },
      { t = "Secciones", "Personaje › Equipo: muñeco con las ranuras del color de la calidad y flecha verde donde hay mejora cerca.",
        "Profesiones: tarjeta del tramo actual con su barra y los materiales que llevas.",
        "Exploración › Tu viaje: mapa del continente con las zonas de tu ruta (hechas, la de ahora y las que faltan).",
        "Mazmorras: cada jefe dice cuántos objetos te sirven. Modo mazmorra automático al entrar: jefes en orden, botín útil y misiones; al salir vuelve la guía.",
        "Cuenta: Hoy (XP, niveles, oro, misiones, pasos, gráfico de XP cada 15 min y cada personaje), Personajes y Buscar objeto. La sesión pasa de Estadísticas a Hoy.",
        "Grupo: icono que sale solo en grupo, con el paso de cada compañero y las misiones que compartís." },
      { t = "Más", "Buscador: misiones, PNJ, mazmorras, jefes y ajustes a la vez.",
        "Contadores en los iconos: rojo urgente, amarillo útil y verde oportunidad.",
        "Ajustes con interruptores. Colores para daltónicos (rojo-verde o azul-amarillo). Tutorial nuevo de tres pantallas.",
        "Reputación, Biblioteca y Colección se cargan al abrirlas. /ga memoria dice cuánto ocupa el addon.",
        "Sastrería: las descargas de paño se llaman como en el juego, madejas (de lino, lana, seda, tejido mágico y paño rúnico)." },
      { t = "Más ordenado", "Ajustes: cada pestaña empieza por lo básico y «Ver más ajustes» enseña el resto. Pestaña nueva Datos con los precios del ahorro, copiar y pasar datos, tutorial y carga de secciones; «Cambiar precios» en la tarjeta del ahorro lleva ahí.",
        "Un selector de tamaño (completa, compacta, franja) y otro de animaciones (ninguna, suaves, todas) en vez de varias casillas.",
        "Guía: Hechizos, Equipo y Profesión van juntos en un bloque plegable «Consejos de la sección».",
        "Estadísticas por nivel pasan a Cuenta › Hoy › Por nivel.",
        "Al conectar sale una sola ventana: el tutorial la primera vez y la bienvenida después.",
        "El aviso de comida solo sale cuando no te queda nada. Fuera: el chip de descansada (ya está en la barra de XP), la opacidad del fondo (ahora va la transparencia), los avisos plegables (ahora son píldoras), el mapa de fondo de la cabecera y las casillas repetidas de Exploración." },
  } },
  { v = "8.9.5", resumen = "La Guía se lee más clara (línea «Ahora», avisos plegables, colores, modo lectura) y Ajustes va por pestañas.", grupos = {
      { t = "Caja del paso", "Arriba, una línea «Ahora» con lo que toca hacer y a cuántos metros.",
        "En el texto, los PNJ salen en verde, los lugares en azul y las acciones (cruza, activa, habla...) en dorado.",
        "Botón Leer: modo lectura con solo el paso y la letra más grande. Otro clic lo quita." },
      { t = "Objetivos", "Cada objetivo de Siguiente lleva su casilla (vacía o marcada) y los metros hasta él: verde cerca, amarillo a media distancia, blanco lejos." },
      { t = "Avisos", "Se juntan en una barra «AVISOS (n)» que se abre con un clic; los urgentes se cuentan en rojo.",
        "Cada aviso con su color e icono: rojo urgente (sin comida, sin reactivos...), amarillo útil y gris informativo.",
        "Las misiones opcionales y la mazmorra ya no cortan el texto con «...»: pasan a dos líneas. Llevarme, Añadir, Ver y No son botones con icono (pasa el ratón para ver qué hacen)." },
      { t = "Cabecera y contraste", "Niveles, sección, ritmo y descansada en etiquetas separadas; el nivel en verde si la sección es de tu nivel.",
        "El texto gris es más claro y se lee mejor sobre el fondo oscuro.",
        "Se apagan en Ajustes > Paso (los avisos plegables, en Avisos y ayudas)." },
      { t = "Ajustes por pestañas", "Las opciones de Ajustes ya no van en una lista larga: seis pestañas según para qué sirven (General, Aspecto, Paso, Flecha y mapa, Avisos y ayudas y Efectos). La guía recuerda la última que abriste." },
  } },
  { v = "8.9.4", resumen = "La barra de ruta se lee limpia.", grupos = {
      { t = "Barra de ruta", "Los números de los hitos de nivel ya no se montan sobre el texto (quedan solo las marcas, más suaves) y el brillo pasa por debajo del texto en vez de taparlo." },
  } },
  { v = "8.9.3", resumen = "Los iconos de buffs ya no salen en combate si los llevas puestos.", grupos = {
      { t = "Buffs en pantalla", "En combate el juego no deja leer tus buffs: la guía ahora mantiene lo que vio antes de entrar en combate en vez de sacar los iconos como si te faltaran." },
  } },
  { v = "8.9.2", resumen = "El número de la pestaña Personaje se quita al abrirla.", grupos = {
      { t = "Pestañas", "El aviso de Personaje (hechizos por aprender y puntos de talento libres) se quita al abrir Personaje y solo vuelve si hay algo nuevo. Se apaga en Ajustes > Aspecto > Avisos en las pestañas." },
  } },
  { v = "8.9.1", resumen = "Cuatro temas nuevos, recompensas en el paso, «+XP» y aviso de objetivo en pantalla, brillos, fundido de pestañas, separadores y compacto con el estilo nuevo.", grupos = {
      { t = "Temas", "Cuatro temas nuevos, con su fondo y su borde: Hielo, Fuego, Sombra y Naturaleza (los temas van ahora en dos filas).", "El color del tema se funde en la cabecera, detrás del título." },
      { t = "Guía", "Los títulos (SIGUIENTE, AVISOS...) llevan una raya a cada lado.", "Los objetos del texto del paso salen con el color de su calidad (verde, azul o morado) si el juego ya los conoce.", "Al ir a entregar una misión, la caja del paso muestra los iconos de sus recompensas; la recomendada para tu equipo lleva una marca verde.", "La pantalla nueva aparece con un fundido corto al cambiar de pestaña.", "Un brillo suave recorre la barra de ruta cada pocos segundos." },
      { t = "En pantalla", "«+XP» que sube desde la ventana al entregar una misión.", "Al completar un objetivo, aviso en el centro: «Pañuelo de seda roja 10/10 ✔»." },
      { t = "Flecha", "Brilla cuando miras justo hacia el destino." },
      { t = "Modo compacto", "Retrato, borde del tema, barrita del destino y marco clásico (si lo eliges), como la ventana grande." },
      { t = "Ajustes", "Todo en Opciones > Ajustes > Aspecto, cada cosa por separado, y se copia entre personajes." },
  } },
  { v = "8.9", resumen = "Más mejoras gráficas: retrato, barra de XP y mapa de la zona en la cabecera, avisos en las pestañas, ayudas con estilo, hitos de nivel, flecha que crece, aviso de cueva y confeti.", grupos = {
      { t = "Cabecera", "Tu retrato en vez del icono de la ruta.", "Barra fina de XP bajo la cabecera; en azul, lo que te queda de descansada.", "De fondo, el mapa de la zona donde estás, muy tenue y centrado donde estás (se mueve contigo)." },
      { t = "Ventana", "Número en la pestaña Personaje con los hechizos recomendados que puedes aprender y los puntos de talento libres.", "Las ayudas de la guía (al pasar el ratón) con el fondo oscuro y el borde del tema.", "Marcas en la barra de ruta donde empiezan los niveles 10, 20, 30, 40 y 50." },
      { t = "Flecha", "Crece hasta un 30 % en los últimos 60 m.", "Cerca de un destino en cueva, mina, cripta o torre avisa «bajo tierra» o «en lo alto». El juego no da la altura: se saca del texto del paso." },
      { t = "Celebración", "Confeti al subir de nivel." },
      { t = "Ajustes", "Todo en Opciones > Ajustes > Aspecto, cada cosa por separado, y se copia entre personajes." },
  } },
  { v = "8.8", resumen = "Mejoras gráficas: tema Clase, barra por pasos, objetivos con barra, anillo y estilos de flecha, ruta en el mapa y más.", grupos = {
      { t = "Ventana", "Tema nuevo Clase: el acento y tu nombre salen con el color de tu clase.", "Escudo de tu facción (Alianza u Horda), muy tenue, en el fondo de la ventana.", "Marco Clásico: el borde del juego alrededor de la ventana y de la flecha (Ajustes > Marco de las ventanas).", "Atenuar fuera de uso: en combate o tras unos segundos sin el ratón encima, la ventana se vuelve casi transparente (apagado de serie).", "Fuente del texto del paso: la del juego, Friz, Arial, Morpheus o Skurri, y contorno opcional." },
      { t = "Guía", "Barra por pasos debajo de la barra de ruta: un tramo por paso de la sección, azul los hechos y del color del tema el actual.", "Cada objetivo con su barrita de progreso (6/10), que se pone verde y brilla al completarlo.", "Los destinos sin misión llevan el icono de lo que haces allí: vuelo, posada, instructor o vendedor.", "Al cambiar de paso, la caja nueva entra deslizándose desde la derecha.", "Al acabar una sección, una tarjeta tipo logro arriba de la pantalla con su tiempo, sus misiones y la siguiente." },
      { t = "Flecha", "Anillo de cercanía: un aro que se llena según te acercas y da un pulso al llegar.", "Estilos: Clásica, Brújula (con N, E, S y O que giran contigo) o Mínima (solo la flecha y los metros)." },
      { t = "Mapa", "En el mapa del mundo, una línea de puntos une en orden los destinos que te quedan del paso." },
      { t = "Ajustes", "Todo está en Opciones > Ajustes > Aspecto y se apaga por separado. Se copia entre personajes con Copiar." },
  } },
  { v = "8.7", resumen = "Skyborne de la Alianza, mazmorras dentro de la ruta y profesiones de la Horda.", grupos = {
      { t = "Rutas nuevas", "Guerrero, cazador, pícaro, mago y druida Skyborne de la Alianza, del 1 al 60: la Isla Zephras con sus instructores y misiones de clase, la llegada por Dalaran a Ventormenta y desde allí las mismas zonas que el humano o el elfo de la noche de su clase.", "Al 12 entrenas en Ventormenta (el druida, con Alfina y Sheldras y su viaje al Claro de la Luna)." },
      { t = "Nombres", "Las misiones salen con su nombre oficial en español del propio juego cuando el cliente lo tiene; si no, con el de la guía." },
      { t = "Opcionales", "Ya no te ofrece misiones de clase que ya has hecho con otra versión (la Actitud defensiva, los tótems, la mascota o la forma de oso)." },
      { t = "Mazmorras", "Nueva tarjeta en la Guía: cuando llegas al nivel de una mazmorra con misiones de tu facción te la sugiere, con Llevarme, Ver y No." },
      { t = "Profesiones de la Horda", "La guía de profesiones de la Biblioteca muestra los instructores y vendedores de la Horda (Orgrimmar, Cima del Trueno, Entrañas) a los personajes de la Horda." },
  } },
  { v = "8.6", resumen = "La raza nueva de Forever en la Horda: guerrero, cazador, pícaro, chamán y druida Skyborne.", grupos = {
      { t = "Rutas nuevas", "Guerrero, cazador, pícaro, chamán y druida Skyborne de la Horda, del 1 al 60: la Isla Zephras (Arboleda Thendal, Shen'dar, Valanaar y las Tierras Bajas de Gustberry, el Bosque Shadowgale y el Santuario de Akir), la nave celeste a Mulgore y Cima del Trueno, y desde Los Baldíos las mismas zonas que el tauren de su clase (el pícaro, las del orco o trol).", "Cada una con sus instructores de la isla y sus misiones de clase: el Baluarte Skybreaker del guerrero, la mascota de Quel'ana del cazador, los tótems de tierra y de fuego del chamán y el oso de Urs'endris y el gato del viento del druida. En Orgrimmar entregas la misión de Thrall." },
      { t = "Raza", "La guía reconoce al Skyborne por su número de raza y solo le da las rutas de su facción. Las misiones de la isla salen con nombre traducido por la guía (la base de datos aún no los trae en español)." },
      { t = "Opcionales", "Ya no salen opcionales de otra clase ni de otra raza (antes no se miraban bien la clase y la raza del personaje). Las de la Isla Zephras y las de los Skyborne cuentan para la Horda." },
      { t = "Exploración y Biblioteca", "Posadas de Shen'dar y Valanaar. El Skyborne en la Biblioteca, con sus clases por facción y Skysight, la habilidad de la Horda." },
  } },
  { v = "8.5", resumen = "Paladín no-muerto, y mazmorras, reputación, posadas, vuelos, colección, opcionales y biblioteca con los datos de la Horda.", grupos = {
      { t = "Ruta nueva", "Paladín no-muerto, nuevo en Forever, del 1 al 60: Camposanto, Rémol y el Bastión Bandarion, con la cadena de Redención, y desde Los Baldíos las mismas zonas que el guerrero, entrenando en Cima del Trueno o en Entrañas." },
      { t = "Mazmorras", "Con un personaje de la Horda salen las misiones de la Horda de cada mazmorra (QuestieDB y Warcraft Tavern) y la Sima Ígnea, con sus jefes y su botín." },
      { t = "Reputación y Colección", "Fichas de Orgrimmar, Trols Lanza Negra, Cima del Trueno y Entrañas, con su vendedor de monturas.", "Lobos, raptores, kodos y caballos esqueléticos, normales y épicos, y las mascotas de las capitales de la Horda. Cada facción solo ve lo suyo." },
      { t = "Exploración", "Posadas, maestros de vuelo y maestros de armas de la Horda; ya no salen los de la Alianza." },
      { t = "Opcionales", "308 misiones de las otras rutas de la Horda y 1.805 de QuestieDB que no salen en ninguna ruta de la Horda." },
      { t = "Biblioteca", "Durotar, Mulgore, Claros de Tirisfal y Bosque de Argénteos; orco, no-muerto, tauren y trol con sus raciales; misiones de la Horda en las mazmorras." },
  } },
  { v = "8.4", resumen = "Cinco rutas nuevas para el no-muerto: guerrero, pícaro, mago, sacerdote y brujo.", grupos = {
      { t = "Rutas nuevas", "Guerrero, pícaro, mago, sacerdote y brujo no-muerto, del 1 al 60: empiezan en Camposanto, siguen por Rémol, los Molinos de Agamand y el norte del Bosque de Argénteos, y en zepelín a Orgrimmar van por las mismas zonas que las rutas orco y trol.", "Cada una con sus instructores de Tirisfal y Entrañas y sus misiones de clase: las reliquias Agamand del guerrero, los Mortacechadores del pícaro, la Hacienda Balnir del mago, Toque de debilidad del sacerdote y el diablillo y el abisario del brujo.", "Las de tela (mago, sacerdote y brujo) llevan sastrería, encantamiento y primeros auxilios; el guerrero y el pícaro, minería y desuello. Todas con los instructores de Rémol y Entrañas." },
      { t = "Arreglos", "Las rutas de mago y de sacerdote ya no llaman «la prueba del guerrero» a la sección del sur de Los Baldíos." },
  } },
  { v = "8.3", resumen = "Cuatro rutas nuevas para el tauren: guerrero, cazador, chamán y druida (tanque).", grupos = {
      { t = "Rutas nuevas", "Guerrero, cazador, chamán y druida tauren, del 1 al 60: empiezan en el Campamento Narache, siguen por Mulgore y Cima del Trueno y luego van por las mismas zonas que las rutas orco y trol.", "Cada una con sus instructores de Mulgore y Cima del Trueno y sus misiones de clase: la mascota del cazador, los tótems de tierra y de fuego del chamán y las formas de oso, acuática y felina del druida, con sus viajes al Claro de la Luna.", "El druida lleva desuello y peletería para hacerse su armadura de cuero; las demás, minería y desuello. Todas con los instructores de Mulgore." },
  } },
  { v = "8.2", resumen = "Seis rutas nuevas de la Horda: cazador, pícaro, chamán, mago y brujo orco o trol, y sacerdote trol.", grupos = {
      { t = "Rutas nuevas", "Cazador, pícaro, chamán, mago y brujo orco o trol, y sacerdote trol, del 1 al 60, por las mismas zonas que el guerrero.", "Cada una con sus instructores (Valle de los Retos, Sen'jin, Cerrotajo, Orgrimmar, Entrañas y el Rocal) y sus misiones de clase: la mascota del cazador, los venenos y las ganzúas del pícaro, los tótems del chamán, los demonios del brujo y las misiones de raza del sacerdote trol.", "Las de tela (mago, brujo y sacerdote) llevan sastrería, encantamiento y primeros auxilios; las demás, minería y desuello." },
      { t = "Rutas de la Horda", "La ruta ya no te manda volar a un vuelo que aún no tienes: vas a pie o en zepelín la primera vez y activas el vuelo al llegar." },
  } },
  { v = "8.1", resumen = "Primera ruta de la Horda: guerrero orco o trol, del 1 al 60.", grupos = {
      { t = "Ruta nueva", "Guerrero orco o trol: Valle de los Retos, Durotar, Baldíos, Sierra Espolón, Vallefresno, Mil Agujas, Desolace, Marjal, Tanaris, Feralas, Un'Goro y más, hasta el 60.", "Misiones de clase de guerrero de la Horda (10, 20 y 30), instructores de Orgrimmar y Entrañas, y minería, desuello y primeros auxilios en Durotar." },
      { t = "Aún de la Alianza", "Mazmorras, reputación, posadas, vuelos, opcionales y la biblioteca siguen con los datos de la Alianza. Llegarán para la Horda más adelante." },
  } },
  { v = "7.9.8", resumen = "Buffs en pantalla también en combate y sin quedarse pegados al ratón; el marco de la flecha completo.", grupos = {
      { t = "Buffs en pantalla", "Siguen en combate. Cada icono solo se quita cuando ese buff está puesto.", "Se arrastran con el botón izquierdo y se quedan donde los sueltas (antes seguían al ratón)." },
      { t = "Flecha", "Al marco ya no le falta la raya de arriba: se coloca en píxeles enteros de la pantalla, también al moverla o cambiar su tamaño." },
  } },
  { v = "7.9.7", resumen = "Arreglados los botones que no hacían nada: Llevarme, Añadir y No de las opcionales, y otros.", grupos = {
      { t = "Botones", "Llevarme, Añadir, Ver y No de «Opcionales cerca» ya funcionan.", "También Ver en Equipo > Mejor a tu nivel, Seguir en la preparación antes de dejar una zona y las plantas del mapa de mazmorra." },
  } },
  { v = "7.9.6", resumen = "Arreglados los iconos de buffs que te faltan.", grupos = {
      { t = "Buffs en pantalla", "Ya salen. La guía pedía al juego un aviso (al aprender un hechizo) que este cliente ya no tiene, y eso cortaba la carga de los buffs sin decir nada.", "Ningún aviso que el juego no tenga puede cortar ya la carga de una parte de la guía: se apunta en el informe de /ga depurar, en «Fallos al cargar»." },
  } },
  { v = "7.9.5", resumen = "Equipo ya no muestra códigos como ITEM_MOD_CRIT_RATING_SHORT.", grupos = {
      { t = "Equipo", "Lo que busca la guía y el comparador de los tooltips dicen golpe, crítico, poder de ataque, maná cada 5 s... en español aunque el juego no traiga el nombre.", "Si algún día sale una estadística sin nombre, no se muestra en vez de salir el código." },
  } },
  { v = "7.9.4", resumen = "Quitado el texto raro del tooltip de los objetos.", grupos = {
      { t = "Tooltips", "La ranura del objeto sale en español (Cabeza, Pecho...) en vez de un código como INVTYPE_NON_EQUIP_IGNORE, y en lo que no se equipa no sale.", "Ya no se repite el precio de venta, que el juego ya lo pone." },
  } },
  { v = "7.9.3", resumen = "El ahorro para el nivel 40 sale desde el nivel 1.", grupos = {
      { t = "Ahorro", "La tarjeta de ahorro sale en Guía > Avisos desde el principio, no desde el nivel 30.", "Precios de Forever: Equitación 100 o con la primera montura incluida, así que la montura ya no se cuenta aparte." },
  } },
  { v = "7.9.2", resumen = "Si la ventana es pequeña, Guía y Equipo se bajan con la rueda del ratón. Arreglados los buffs en pantalla y la ficha de Colección.", grupos = {
      { t = "Ventana", "Cuando no cabe todo, sale una barra fina a la derecha: bajas con la rueda del ratón o arrastrándola. Si cabe, no sale.", "Guía: los consejos de la zona (Hechizos, Equipo, Profesión) ya no se cortan con la ventana pequeña.", "Equipo: todo va seguido de arriba abajo y los textos ya no se pisan." },
      { t = "Colección", "La ficha crece con su texto: Llevarme ya no tapa la reputación ni el nivel.", "Los nombres que salían como «?» se piden al servidor y aparecen al momento siguiente." },
      { t = "Buffs en pantalla", "Ya salen los iconos de los buffs que te faltan: el juego solo da por sabido el rango más alto de cada hechizo y la guía buscaba el rango 1. Ahora mira todos los rangos.", "El informe de /ga depurar dice qué buffs ve la guía y si la barra está visible." },
  } },
  { v = "7.9.1", resumen = "Arreglada la pestaña Personaje > Equipo, que salía vacía y saltaba a Talentos.", grupos = {
      { t = "Equipo", "La pestaña Equipo vuelve a salir. En este cliente el tooltip de objetos no se engancha como antes y eso impedía cargar la pestaña.", "Si una pestaña no se puede crear, el chat lo dice en vez de llevarte a Talentos sin avisar, y el informe de /ga depurar dice cuál y por qué." },
  } },
  { v = "7.9", resumen = "Misiones de Hyjal, Clarofluvial y Shen'dralas, jefes en español, flecha en todos los pasos y precios de monturas y armas.", grupos = {
      { t = "Opcionales", "Misiones de las zonas nuevas de Forever como opcionales: Monte Hyjal (119), Clarofluvial (96) y Shen'dralas (26). Los nombres que QuestieDB no trae en español salen en inglés.", "Cada opcional comprobada con las trazas de Forever (misiones que ya ha completado alguien): 1.210 de 1.545 vistas en Forever." },
      { t = "Mazmorras", "41 jefes traducidos al español (Don Mamporro, Capitán Verdetez, Embajador Latifuego...).", "En el mapa salen también los rivales del Anillo de la Ley y los raros del Claustro del Cementerio. Los jefes que el dibujo no marca salen nombrados en la leyenda." },
      { t = "Rutas", "Los 27 pasos opcionales que no tenían destino ya llevan flecha: Arma torbellino, Ravenholdt, mascotas del brujo y En defensa de las tierras del rey." },
      { t = "Biblioteca", "Coordenadas y Llevarme para 58 raros más.", "Precios: Equitación 40 (100 o con la primera montura, 20 o cada color más), Equitación 60 (1000 o) y monturas épicas (200 o); armas en el instructor, 10 plata cada una." },
  } },
  { v = "7.8", resumen = "Rellenado todo lo que faltaba: botín de jefes y raros, plan de Pesca, mascotas y juguetes, fichas de reputación y razas. Ya no sale «Próxima actualización».", grupos = {
      { t = "Botín", "Botín de 100 jefes de mazmorra que no lo tenían (QuestieDB y listas del clásico) y de 46 raros más.", "Las mazmorras nuevas de Forever que aún no están abiertas (Bancal del Creador, Prisión de Alcaz y Bastión Faucenegra) traen sus jefes, pero su botín no lo ha publicado nadie: se dice así." },
      { t = "Mazmorras", "Jefes de Prisión de Alcaz y los 11 de Bancal del Creador. Vista aérea de Bancal del Creador.", "Quién da cada misión de mazmorra que no lo decía." },
      { t = "Profesiones", "Plan de Pesca 1-300 con instructores y coordenadas.", "Tramos 225-300 de Herboristería, Minería y Desuello, y el instructor de Primeros auxilios en Theramore." },
      { t = "Colección", "23 mascotas y 5 juguetes con dónde se consiguen, precio y coordenadas." },
      { t = "Biblioteca", "Raciales de todas las razas. Fichas de reputación con su intendente comprobado y Llevarme. Monte Hyjal: nivel 56-60.", "Posada de Villa del Lago y Woo Ping en su sitio de Forever. Las opcionales ya no dicen «sin comprobar»." },
  } },
  { v = "7.7", resumen = "1.306 misiones de la Alianza que no estaban en tu ruta, como opcionales, y todo lo marcado «sin comprobar» repasado.", grupos = {
      { t = "Misiones", "Repasadas las misiones de las 20 rutas con la base de datos de Forever de QuestieDB: todas existen, son de la Alianza y el PNJ está donde dice la ruta.", "Las misiones de la Alianza que no salían en ninguna ruta (1.306) aparecen como opcionales cuando estás cerca y son de tu nivel, solo si tu raza y clase pueden cogerlas y ya hiciste la misión previa. Las que Forever no ha tocado dicen «sin comprobar en Forever».", "44 nombres de PNJ de las rutas que seguían en inglés, en español." },
      { t = "Mazmorras", "Misiones comprobadas: nombres en español, quitadas 9 que eran de la Horda y añadidas 68 que faltaban (también en Bancal del Creador y Ruinas de Lordaeron)." },
      { t = "Biblioteca", "Raros y élites: nombre en español (se puede buscar también en inglés) y coordenadas para «Llevarme» en 221 más.", "Bolsas: quién la da y dónde. Entrenadores, vendedores y monturas: sitio comprobado.", "Posadas de la piedra de hogar comprobadas, menos la de Villa del Lago." },
  } },
  { v = "7.6.6", resumen = "Mazmorras: jefes colocados en el mapa y mapas de 6 mazmorras nuevas. Buffs en pantalla más fiables.", grupos = {
      { t = "Mazmorras", "En el mapa, cada jefe sale en su sitio: pasa el ratón para ver su nombre y haz clic para ver su botín. A qué jefe corresponde cada marca está sin comprobar en Forever.", "Mapas nuevos de Warcraft Tavern: Salón de los Feudales, Ruinas de Lordaeron, Excavación, Ciudad de Dalaran, La Ciudad Sumergida y Bastión Krol'dok.", "El Templo de Atal'Hakkar tiene además el mapa clásico con todas las plantas.", "Siguen sin mapa: Prisión de Alcaz, Bastión Faucenegra y Bancal del Creador." },
      { t = "Buffs en pantalla", "Los iconos de los buffs que te faltan ya no dependen solo del libro de hechizos, y si algo falla se dice una vez en el chat." },
  } },
  { v = "7.6.5", resumen = "Mazmorras: el botón Mapa ya enseña el mapa de 18 mazmorras, incluido en el addon.", grupos = {
      { t = "Mazmorras", "Si tu juego no trae el mapa de la mazmorra, sale el de Wowhead en español, con sus plantas y los jefes marcados con calaveras.", "Son los mapas de la versión moderna del juego: pueden variar algo en Forever.", "Las mazmorras nuevas de Forever todavía no tienen mapa." },
  } },
  { v = "7.6.4", resumen = "Guía: los títulos «Siguiente» y «Avisos» ya no se montan, y el retrato no enseña un PNJ equivocado.", grupos = {
      { t = "Guía", "Los títulos «Siguiente», «Cerca de ti» y «Avisos» salían más arriba de su sitio y pisaban el paso y los botones.", "El retrato enseña el icono de la acción; el modelo 3D sale solo cuando tienes seleccionado a ese PNJ." },
  } },
  { v = "7.6.3", resumen = "Personaje > Equipo vuelve a salir aunque una parte falle.", grupos = {
      { t = "Personaje > Equipo", "La pantalla se pinta por partes: si una falla, las demás salen igual y el error se dice una vez en el chat." },
      { t = "Ventana", "Si una pantalla da error, las pestañas ya no se quedan marcando otra." },
  } },
  { v = "7.6.2", resumen = "Cuenta: ya no se pierden los datos de tus otros personajes, y sus profesiones salen en la Biblioteca.", grupos = {
      { t = "Cuenta", "Arreglado: al salir del juego se guardaban el oro y la mochila vacíos y se perdía lo de ese personaje. Conecta una vez con cada uno para recuperarlo.", "Las profesiones ya no salen repetidas." },
      { t = "Biblioteca", "En Profesiones salen también tus otros personajes que la tienen, con su nivel. Si tú no la tienes, los tramos se marcan para el que la tenga más alta." },
  } },
  { v = "7.6.1", resumen = "Repaso de la interfaz: nada sobresale del marco.", grupos = {
      { t = "Ventana", "La línea de tu personaje va debajo de los botones de la cabecera y se corta si no cabe.", "Las subpestañas de Personaje y de Opciones se reparten el ancho, como las pestañas.", "Los botones del lateral son más anchos: se lee el nombre entero.", "Cada pantalla recorta lo que no quepa, así que nada se sale del marco aunque hagas la ventana pequeña." },
      { t = "Pantallas", "Biblioteca: las categorías van en 3 filas de 3 y se ajustan al ancho.", "Exploración y Mazmorras: los títulos ya no pisan los botones y los tres botones de la mazmorra caben.", "Títulos y notas largas de Cuenta, Colección, Reputación, Equipo y Estadísticas: en una línea, dentro del marco." },
  } },
  { v = "7.6", resumen = "Datos de Wowhead, mapa de mazmorra, misiones opcionales, profesiones 1-300 y mejor equipo a tu nivel.", grupos = {
      { t = "Mazmorras", "27 mazmorras con niveles, entradas y misiones de la Alianza; jefes y botín en 26.", "Botón Mapa: el mapa de la mazmorra que trae el juego, con sus plantas y los jefes numerados en su sala. Clic en un número: su botín." },
      { t = "Guía", "Tarjeta de opcionales cerca: misiones de otras rutas de la Alianza que no están en la tuya, con Añadir o No. Las rutas no cambian.", "ÉLITE y GRUPO N en los objetivos, cuando el juego lo dice. Si vas solo, Ignorar lo salta." },
      { t = "Opciones > Ajustes", "Estilo de ruta: Rápida (sin opcionales), Normal (te ofrece las cercanas), Completa (todas las de la zona) o Con mazmorras (además, las misiones de mazmorra de tu nivel)." },
      { t = "Exploración", "Botón Cerca de ti: entrenadores de armas, vendedores, raros, misiones de bolsa y posadas por distancia, con Seguir." },
      { t = "Biblioteca", "Profesiones 1-300: tramos de cada profesión, el tuyo resaltado y lo que te falta contando bolsas y banco. También zonas, razas y clases, raros, vendedores, bolsas y entrenadores de armas con datos." },
      { t = "Personaje > Equipo", "Mejor a tu nivel: las 3 piezas del botín de las mazmorras de tu nivel que más mejoran lo tuyo, con Ver." },
      { t = "Sin comprobar", "Los datos salen de Wowhead (Forever) y aún no están comprobados en el juego." },
  } },
  { v = "7.5.16", resumen = "Jefes y botín, Colección y categorías nuevas, preparados para cuando estén los datos.", grupos = {
      { t = "Mazmorras", "Debajo de las misiones, los jefes. Clic en uno: su botín, con «Todo el botín» y «Útil para ti» (lo que puedes llevar y «▲ mejor» si mejora lo tuyo)." },
      { t = "Biblioteca", "Categorías nuevas: raros y élites (con su botín), vendedores con objetos buenos o limitados, misiones que dan bolsas y entrenadores de armas. Todas con Llevarme." },
      { t = "Colección", "Botón nuevo en el lateral: monturas, mascotas y juguetes con el icono del juego, en color si lo tienes y en gris si no. Clic: dónde se consigue, precio, reputación, coordenadas y Llevarme." },
      { t = "Próxima actualización", "Todo esto está vacío hasta que se rellenen los datos de Wowhead. Mientras, sale «Próxima actualización»." },
  } },
  { v = "7.5.15", resumen = "Reparar solo, qué tirar con las bolsas llenas y objetos de misión sobrantes.", grupos = {
      { t = "Vendedor", "Al abrir un vendedor que repara, arregla todo tu equipo con tu oro y te dice lo que ha costado. Si no te llega, te dice cuánto cuesta. Shift al abrirlo: no repara. Se quita en Opciones > Ajustes." },
      { t = "Avisos", "Con 2 huecos o menos, el aviso de las bolsas te sugiere qué vender o tirar: grises, objetos de misión que ya no usas y lo que menos vale. Nunca tira nada.", "Nuevo aviso con los objetos de misión que no pide ninguna misión de tu diario. Pasa el ratón por el aviso para ver la lista completa." },
  } },
  { v = "7.5.14", resumen = "Arreglo del brujo con Sacrificio demoníaco.", grupos = {
      { t = "Barra en pantalla", "Con el Sacrificio demoníaco puesto ya no avisa de que no tienes demonio." },
  } },
  { v = "7.5.13", resumen = "Copiar el progreso entre ordenadores.", grupos = {
      { t = "Opciones > Ajustes", "Exportar: un código de texto con tu ruta, paso, notas, pospuestos e ignorados, puntos de vuelo y ajustes. Importar: lo pegas en el otro ordenador y confirmas." },
  } },
  { v = "7.5.12", resumen = "Progreso por zonas.", grupos = {
      { t = "Exploración", "Botón Todas las zonas: las zonas de tu ruta en orden con el porcentaje de misiones de la guía hechas. Clic en una: sus misiones, con Seguir e Ir a su paso." },
  } },
  { v = "7.5.11", resumen = "Mascota y demonio en pantalla.", grupos = {
      { t = "Barra en pantalla", "Cazador: sin llamar sale el icono de Llamar mascota; con ella fuera, su cara de humor (alegre, contenta, hambrienta) o la calavera si está muerta. Brujo: sin demonio sale el icono de Invocar diablillo." },
  } },
  { v = "7.5.10", resumen = "Buffs en pantalla.", grupos = {
      { t = "Barra en pantalla", "Debajo de la flecha, los buffs de tu clase que te faltan con 0/1; en grupo o banda, los que das a otros dicen cuántos lo tienen (pasa el ratón para ver quién no). Cada icono se quita al ponértelo. Solo fuera de combate; se mueve arrastrando y se apaga en Ajustes.", "Pícaro: aviso de arma sin veneno desde el nivel 20." },
  } },
  { v = "7.5.9", resumen = "Compartir en el chat.", grupos = {
      { t = "Personaje > Estadísticas", "Botón Compartir en el chat (y /ga compartir): tu nivel, tiempo y ritmo en el chat de grupo, o de hermandad si no estás en grupo." },
  } },
  { v = "7.5.8", resumen = "Piedra de hogar.", grupos = {
      { t = "Exploración", "Dónde tienes la piedra de hogar, si está lista y la posada que te conviene para la sección siguiente, con sus coordenadas y el botón Llevarme a la posada.", "En Avisos: cuando la piedra vuelve a estar lista.", "Las posadas que no salen en las rutas están sin comprobar en Forever y lo dicen (Próxima actualización)." },
  } },
  { v = "7.5.7", resumen = "Tiempo estimado por sección.", grupos = {
      { t = "Pestaña Guía", "En la barra de la ruta: los pasos que te quedan en la sección y el tiempo aproximado, según lo que tardas de media por paso." },
  } },
  { v = "7.5.6", resumen = "Resumen de la sesión.", grupos = {
      { t = "Personaje > Estadísticas", "Esta sesión: tiempo, experiencia, oro y misiones. Y un resumen de la sesión anterior." },
  } },
  { v = "7.5.5", resumen = "Profesiones de la cuenta.", grupos = {
      { t = "Cuenta", "Al desplegar un personaje salen sus profesiones con su nivel." },
  } },
  { v = "7.5.4", resumen = "Copiar ajustes de otro personaje.", grupos = {
      { t = "Opciones > Ajustes", "Copia tema, tamaños, opacidad y casillas de otro personaje de la cuenta. No toca automatismos ni el progreso." },
  } },
  { v = "7.5.3", resumen = "Banco en Cuenta.", grupos = {
      { t = "Cuenta", "El banco se guarda al abrirlo; al desplegar un personaje eliges Mochila o Banco." },
  } },
  { v = "7.5.2", resumen = "Buscador en Cuenta.", grupos = {
      { t = "Cuenta", "Escribe un objeto y te dice qué personaje lo tiene, dónde (mochila o banco) y cuántos." },
  } },
  { v = "7.5.1", resumen = "Ahorro para el nivel 40.", grupos = {
      { t = "Pestaña Guía", "Desde el nivel 30, en Avisos: el oro para equitación, montura y doble especialización (10 o). Equitación y montura con los precios del clásico, editables en Ajustes. Paladín y brujo sin montura (la da su misión). Lo que ya tienes no sale.", "Arreglado: los avisos de reactivos de la 7.4 no salían." },
  } },
  { v = "7.4", resumen = "Avisos debajo de los objetivos, experiencia descansada, reactivos, notas y botón Cuenta.", grupos = {
      { t = "Pestaña Guía", "Primero el paso y sus objetivos; los avisos (equipo, bolsas, comida, reactivos, posada y grupo) van debajo.", "Experiencia descansada en la línea de niveles.", "Aviso de reactivos de tu clase y de munición del cazador cuando quedan pocos, y aviso de posada para desconectar con descanso.", "Botón Nota en la caja del paso: escribe tu propia nota, que sale debajo del texto del paso." },
      { t = "Cuenta", "Botón nuevo debajo de Biblioteca: tus personajes con nivel, zona y oro. Al pulsar uno se despliega su mochila (Shift+clic enlaza el objeto). Abajo, el oro total de la cuenta.", "Cada personaje se actualiza al conectar con él." },
      { t = "Próxima actualización", "Las partes que aún no están completas (fichas de reputación, mapas y datos de mazmorras, zonas, razas y clases, y profesiones de la Biblioteca) lo indican con «Próxima actualización»." },
  } },
  { v = "7.3", resumen = "El tutorial sale a todos al conectar.", grupos = {
      { t = "Tutorial", "Sale al conectar con cualquier personaje. La x y Empezar solo lo cierran por esa vez.", "Botón Desactivar tutorial: abre Opciones > Ajustes con la opción Mostrar el tutorial al conectar resaltada. Al quitar la marca no sale más en ningún personaje de la cuenta." },
  } },
  { v = "7.2", resumen = "Primer uso, enlace de misiones, seguimiento automático y sonidos.", grupos = {
      { t = "Pestaña Guía", "Shift+clic en un objetivo con misión: la enlaza en el chat.", "Las misiones del paso se ponen solas en el seguimiento de misiones y se quitan al cambiar de paso (solo las que puso el addon)." },
      { t = "Primer uso", "Con un personaje nuevo salen cuatro pantallas cortas que explican la ventana. Se pueden volver a ver con /ga tutorial." },
      { t = "Opciones", "En Ajustes: Seguir las misiones del paso (encendido) y Sonidos (apagado): al llegar a un destino, al completar los objetivos y al pasar de paso." },
  } },
  { v = "7.1", resumen = "Tema Pergamino y flecha de colores con rumbo.", grupos = {
      { t = "Opciones", "Tema nuevo Pergamino, que también cambia el fondo y el borde de la ventana." },
      { t = "Flecha", "Verde cerca, amarilla a media distancia y roja lejos (se apaga en Ajustes).", "Junto a la distancia, el rumbo (al norte, al sureste...)." },
  } },
  { v = "7.0", resumen = "Retrato del PNJ, celebraciones, destinos en el minimapa y bienvenida.", grupos = {
      { t = "Pestaña Guía", "Retrato del PNJ al que vas en la caja del paso. Clic en el retrato: lo selecciona si está cerca." },
      { t = "Celebraciones", "Al subir de nivel: tiempo y misiones del nivel y los hechizos nuevos con su icono y su precio.", "Al acabar una sección: cuál has hecho y cuál empieza." },
      { t = "Minimapa", "Los destinos del paso también salen en el minimapa." },
      { t = "Bienvenida", "Al conectar: dónde lo dejaste y cuánto te falta para el siguiente nivel, con botón Seguir." },
  } },
  { v = "6.9", resumen = "Ritmo de subida, avisos, vender lo gris, modo grupo, estadísticas y puntos de vuelo.", grupos = {
      { t = "Pestaña Guía", "Junto a la sección: tu experiencia por hora y cuánto te falta para el siguiente nivel.", "Avisos con botón Entendido: pieza a punto de romperse, pocos huecos en las bolsas y poca comida o bebida.", "Grupo: con compañeros que llevan la guía ves en qué paso va cada uno y qué misiones les puedes compartir." },
      { t = "Personaje > Estadísticas", "Tiempo jugado, misiones entregadas, ritmo medio y muertes, y una tabla por nivel. Cuenta desde esta versión." },
      { t = "Exploración", "Puntos de vuelo de la zona (activados o no) y los siguientes que te faltan en tu ruta, con Llevarme." },
      { t = "Opciones", "Automatismo nuevo Vender lo gris (apagado de serie; Mayús al abrir el vendedor para no hacerlo).", "En Ajustes se pueden apagar los avisos y el modo grupo." },
  } },
  { v = "6.8", resumen = "Biblioteca de datos del mundo, con su botón en el lateral derecho.", grupos = {
      { t = "Biblioteca", "Nuevo botón Biblioteca debajo de Mazmorras, con cinco categorías: Zonas, Facciones, Mazmorras, Razas y clases, y Profesiones.", "El buscador busca en todas a la vez.", "Al pulsar una entrada sale su ficha (descripción, niveles, puntos de interés) con botones a lo relacionado: la mazmorra, la reputación o la flecha.", "Facciones y Mazmorras usan las mismas fichas de la 6.6 y la 6.7. Las zonas son de ejemplo y el resto se irá rellenando con datos de Forever." },
  } },
  { v = "6.7", resumen = "Guía de mazmorras, con su botón en el lateral derecho.", grupos = {
      { t = "Mazmorras", "Nuevo botón Mazmorras debajo de Reputación: las mazmorras ordenadas por nivel, con el color según el tuyo.", "Incluye las 9 mazmorras nuevas de Forever: Salón de los Feudales, Ruinas de Lordaeron, Excavación, Ciudad de Dalaran, La Ciudad Sumergida, Bastión Krol'dok, Prisión de Alcaz, Bastión Faucenegra y Bancal del Creador.", "Pulsa una para desplegarla: zona y entrada, misiones de la Alianza (y si ya las llevas) y los botones Marcar entrada (punto en el mapa del mundo) y Llevarme (la flecha va a la entrada sin perder tu paso).", "Los datos solo se cargan al abrir Mazmorras y aún no están comprobados en WoW Forever." },
  } },
  { v = "6.6", resumen = "Guía de reputación, con botones nuevos en el lateral derecho de la ventana.", grupos = {
      { t = "Lateral derecho", "Dos botones pegados a la ventana: Guía (lo de siempre) y debajo Reputación. El activo se ve dorado.", "Guía te devuelve a la pestaña donde estabas y la ventana recuerda en qué modo la dejaste." },
      { t = "Reputación", "La lista de tus facciones con su barra y su rango, leídos del juego (rueda del ratón para ver más).", "Pulsa una para ver su ficha: cómo subirla, intendente y recompensas. Las fichas que aún no están comprobadas en WoW Forever lo dicen.", "Los datos de las fichas solo se cargan al abrir Reputación." },
  } },
  { v = "6.4", resumen = "Personaje > Equipo con tu equipo y tu dinero, y comparador de equipo en los tooltips.", grupos = {
      { t = "Personaje > Equipo", "Nuevo botón junto a Talentos y Hechizos: lo que busca la guía para tu clase (de los pesos de tu ruta), lo que llevas puesto con su nivel y durabilidad (lo más gastado primero) y las ranuras vacías.", "Dinero: lo que llevas, lo que cuesta ahora lo recomendado en tu instructor, el próximo entrenamiento y lo que costaba reparar todo en el último vendedor que repara. Solo precios del juego." },
      { t = "Comparador", "En el tooltip de las piezas que puedes equiparte: la diferencia de estadísticas con lo que llevas en esa ranura y si es mejor o peor según lo que busca la guía para tu clase. Si no es para tu clase o aún no tienes el nivel, lo dice.", "Se quita en Opciones > Ajustes (Comparador de equipo en los tooltips)." },
  } },
  { v = "6.3", resumen = "Aviso de preparación antes de dejar una zona: misiones, instructor y materiales.", grupos = {
      { t = "Antes de dejar la zona", "Cuando el paso siguiente es en otra zona, la pestaña Guía te dice lo que conviene hacer antes de irte: las misiones de tu diario con algo que hacer o entregar ahí (con su progreso), los hechizos que puedes aprender ya y el instructor de la ruta más cercano, los materiales que te faltan para el paso actual de tus profesiones (contando bolsas y banco) y cuántas misiones de la guía quedan en la zona.", "Seguir lleva la flecha ahí como desvío. Entendido cierra el aviso hasta la próxima zona. Si no falta nada, pone Todo listo para irte." },
      { t = "Comandos", "/ga preparar muestra el aviso cuando quieras." },
  } },
  { v = "6.2", resumen = "Desvíos sin perder tu paso y aviso para retomar la ruta si te alejas.", grupos = {
      { t = "Desvíos", "Seguir un objetivo de Cerca de ti, o una misión de Exploración, lleva la flecha ahí sin cambiar tu paso. La pestaña Guía lo indica con una barra azul y el botón Volver a mi paso; la flecha pone Desvío y se ve en azul.", "En Exploración, pulsa una misión: Seguir (como desvío) o Ir a su paso (la guía salta a ese paso)." },
      { t = "Recuperar la ruta", "Si estás en otra zona que la de tu paso, la pestaña Guía te dice cuál es el paso pendiente más cercano de esa zona, con dos botones: Retomar ahí o Seguir con mi paso (no vuelve a avisar mientras sigas en esa zona). En los viajes en grifo no avisa." },
  } },
  { v = "6.1", resumen = "Panel de aventura en la pestaña Guía: objetivos en grupos y botones Seguir, Posponer e Ignorar.", grupos = {
      { t = "Resumen", "Arriba, junto a tu nivel: el % de experiencia y cuántas misiones llevas en el diario.", "La barra cuenta los pasos que ya tienes hechos de verdad (por las misiones completadas), no el paso en el que estás." },
      { t = "Objetivos", "Los destinos del paso salen en grupos: Siguiente (lo que falta), Cerca de ti (destinos de los pasos siguientes a menos de 200 m, para hacerlos de paso) y Completado.", "Pulsa un objetivo y salen tres botones: Seguir (la flecha va ahí), Posponer (lo deja para el final del paso) e Ignorar (cuenta como hecho en este personaje).", "/ga ignorados recupera los ignorados y quita lo pospuesto." },
  } },
  { v = "6.0.3", resumen = "Cada personaje guarda lo suyo, con puesta al día ordenada, y /ga depurar revisa también la ruta.", grupos = {
      { t = "Preferencias por personaje", "Ajustes, automatismos, avisos, navegación, progreso y pasos atascados se guardan aparte en cada personaje: lo que cambias en uno no toca a los demás.", "Al actualizar, lo guardado se pone al día una sola vez y por orden, sin borrar nada (tampoco los pasos atascados apuntados)." },
      { t = "Diagnóstico", "/ga depurar revisa además la ruta: destinos sin mapa o coordenadas, mapas que el juego no reconoce y pasos que no pueden avanzar solos.", "También dice qué automatismos tienes encendidos, en qué punto está lo guardado y cuántos pasos atascados llevas apuntados." },
  } },
  { v = "6.0.2", resumen = "Automatismos separados en las opciones, cada uno con su descripción y su estado.", grupos = {
      { t = "Automatismos", "La rueda abre Opciones con tres botones: Ajustes, Automatismos y Novedades.", "En Automatismos está todo lo que la guía hace sola: avance de pasos, siguiente destino al llegar, aceptar y entregar misiones, aprender hechizos y recetas en el instructor y poner talentos. Cada uno dice qué hace y si está Encendido o Apagado (pulsa para cambiarlo). Arriba, cuántos llevas encendidos y Apagar todos.", "Nuevo: Siguiente destino al llegar se puede apagar (antes la flecha pasaba siempre sola al siguiente PNJ del paso).", "En los personajes nuevos empiezan todos apagados. Los personajes que ya usaban la guía conservan lo que tenían." },
      { t = "Distancias", "La flecha y Exploración dan la distancia en metros." },
      { t = "Comandos", "/ga automatismos abre esa parte de las opciones." },
  } },
  { v = "6.0.1", resumen = "Ventana nueva con cuatro pestañas: Guía, Personaje, Profesiones y Exploración.", grupos = {
      { t = "Pestañas", "Personaje junta Talentos y Hechizos, cada uno con su botón y su icono de siempre.", "Exploración (nueva): tu zona, subzona y coordenadas; cuántas misiones de la guía en esa zona llevas hechas, con su barra y la lista (rueda del ratón para ver más); y el destino de la flecha con la distancia y hacia dónde queda.", "Las misiones de Exploración son las de la guía con destino en tu zona: el juego no da la lista de todas las misiones de una zona." },
      { t = "Opciones", "Siguen en la rueda dentada de arriba (no son una pestaña), ahora con dos botones: Ajustes y Novedades." },
      { t = "Comandos", "/ga personaje y /ga exploracion abren esas pestañas. /ga talentos y /ga hechizos siguen funcionando." },
  } },
  { v = "5.9.7", resumen = "Druida elfo de la noche: el talento del 40 se llama ya como en el juego.", grupos = {
      { t = "Druida elfo de la noche", "Mordedura primigenia (antes la guía la llamaba Mordisco primigenio) en la ruta, los talentos y los consejos. Comprobados también los ids de Mordedura primigenia (407995) y Carga feral (16979)." },
  } },
  { v = "5.9.6", resumen = "Sacerdote elfo de la noche: nombres y descripciones de sus hechizos de raza corregidos.", grupos = {
      { t = "Sacerdote elfo de la noche", "La ruta y los consejos llaman ya por su nombre a Fragmentos estelares (al 10, con Estrellas de Elune): daño Arcano canalizado desde lejos, con 30 s de reutilización en Forever.", "Gracia de Elune (al 40, en Darnassus): durante 15 s los ataques cuerpo a cuerpo y a distancia te aciertan la mitad de veces. Antes la guía decía que solo protegía de los ataques a distancia." },
  } },
  { v = "5.9.5", resumen = "Arreglos en las rutas y un comando para apuntar los pasos que no avanzan solos.", grupos = {
      { t = "Rutas", "Inicio de Dun Morogh (las ocho rutas de enano y gnomo): la flecha pasa también por quien te da Cazador de jabalíes, La cueva de los trols, El diario robado, las entregas de correo y Las observaciones de Senir, que antes no tenían su punto de aceptar.", "Villanorte (las siete rutas humanas): el libro mordisqueado que sueltan los kóbolds tiene su punto, y el paso avanza solo al aceptar su misión.", "Mago gnomo y mago humano: fuera un paso de Poniente que daba por entregada La hermandad de los Defias antes de tiempo (se entrega en Villa del Lago).", "La leyenda de Stalvan se acepta y se entrega en Villa Oscura en todas las rutas, como en las de elfo desde la 5.9.4.", "Los pasos de profesión vuelven a llevar su icono propio (esencias, polvos, fórmulas y cajas de Forzar cerraduras)." },
      { t = "Comandos", "/ga atascado [nota]: si un paso no avanza solo, apúntalo. La guía guarda una foto del paso (ruta, sección, nivel, zona y el estado de cada misión) por personaje, hasta 30.", "/ga atascado ver enseña las fotos para copiarlas y pasármelas; /ga atascado borrar las quita." },
  } },
  { v = "5.9.4", resumen = "Arreglos en las cinco rutas de elfo de la noche.", grupos = {
      { t = "Rutas de elfo", "El colmillo de Githyiss (Cañada Umbría): la guía marca dónde cae el colmillo, te dice que lo abras con clic derecho para aceptar la misión y ya avanza sola en ese paso.", "La leyenda de Stalvan (Bosque del Ocaso): el paso ahora también la entrega en Villa Oscura, así que no se queda a medias en tu registro; el resto de la cadena, de élite, sigue siendo opcional." },
  } },
  { v = "5.9.3", resumen = "Nueva ruta: sacerdote elfo de la noche (Sombra), con sus misiones de clase y de raza.", grupos = {
      { t = "Sacerdote elfo de la noche", "Ruta 1-60 desde la Cañada Umbría con las instructoras de sacerdote de Aldrassil, Dolanaar y el Templo de la Luna de Darnassus; desde Poniente, los de Forjaz y Ventormenta.", "Misiones de clase: El sigilo sagrado al 1 y Prendas de la luna al 5 (curar a la centinela Shaya).", "Misiones de raza: La vuelta a casa y Estrellas de Elune al 10 (tu hechizo de raza de daño Arcano, con sus rangos en el instructor) y La Gracia de Elune, que la guía hace al 40 en Darnassus.", "Los mismos talentos, hechizos y consejos de equipo que el sacerdote enano o gnomo, con Sastrería, Encantamiento y Primeros auxilios en Dolanaar, Darnassus y Auberdine.", "Al 40 entrena en Darnassus: de paso, el sable de la noche." },
      { t = "Rutas de elfo", "Las rutas del druida, el guerrero y el pícaro elfos ya solo se construyen si son la de tu personaje, como las demás: la guía carga un poco más rápido." },
  } },
  { v = "5.9.2", resumen = "Nueva ruta: pícaro elfo de la noche, con sus misiones de clase, Venenos y Forzar cerraduras.", grupos = {
      { t = "Pícaro elfo de la noche", "Ruta 1-60 desde la Cañada Umbría con los instructores de pícaro de Aldrassil, Dolanaar y el Enclave Cenarion de Darnassus; desde Poniente, los de Forjaz y Ventormenta.", "Misiones de clase: El sigilo cifrado al 1, Cuando cae la manzana y La llamada del destino al 10 (el diario de Sethir, con Robar), La orden de Erion y el Molino de Alther al 16 (Forzar cerraduras) y La torre de Klaven al 20-24 (Venenos).", "Los mismos talentos, hechizos y consejos de equipo que el pícaro enano o gnomo, con Minería, Desuello, Primeros auxilios, Venenos y Forzar cerraduras.", "Al 40 entrena en Darnassus: de paso, el sable de la noche." },
  } },
  { v = "5.9.1", resumen = "Nueva ruta: guerrero elfo de la noche (Armas, arma de dos manos), con sus misiones de clase e instructores.", grupos = {
      { t = "Guerrero elfo de la noche", "Ruta 1-60 desde la Cañada Umbría con los instructores de guerrero de Aldrassil, Dolanaar y la Terraza del Guerrero de Darnassus; desde Poniente, los de Forjaz, Ventormenta, Theramore y el Pico Nidal.", "Misiones de clase: El sigilo simple al 1, Vorlus Pezuñavil al 10 (Actitud defensiva, Provocar y Hender armadura), La sombra de Elura y el arma de elunita al 16, La Reyerta al 30 (Actitud rabiosa) y el arma torbellino.", "Los mismos talentos, hechizos y consejos de equipo que el guerrero enano o gnomo, con Minería, Desuello y Primeros auxilios de los elfos.", "Al 40 entrena en Darnassus: placas y sable de la noche." },
  } },
  { v = "5.9", resumen = "Nueva ruta: druida elfo de la noche, leveado de tanque en forma de oso, con sus misiones de clase, hechizos, talentos, equipo y Peletería.", grupos = {
      { t = "Druida elfo de la noche", "Ruta 1-60 desde la Cañada Umbría, con los instructores de druida de Aldrassil, Dolanaar, Darnassus, Ventormenta y Claro de la Luna (Teletransporte: Claro de la Luna).", "Misiones de clase en la ruta: forma de oso al 10, Curar envenenamiento al 14, forma acuática al 16 y forma felina al 20.", "Consejos de tanque y de equipo en cada zona: cuero con Aguante y Agilidad, bastones, mazas, dagas y armas de puño, y mazmorras para ir de tanque." },
      { t = "Hechizos y talentos", "Lista de hechizos con prioridad para el oso tanque y aviso de los hechizos de misión y de talento.", "Talentos que se ponen solos: 41 en Combate feral (Carga feral, Lacerar, Líder de la manada, Reacción natural, Mordisco primigenio) y 10 en Restauración, con el árbol de Forever." },
      { t = "Profesiones", "Desuello, Peletería 1-300 y Primeros auxilios. La Peletería se aprende entera con Telonis, en Darnassus.", "Los pasos de profesión sin icono propio piden el icono del objeto al juego." },
  } },
  { v = "5.8.5", resumen = "Información del objeto en su ventana al pasar el ratón: nivel de objeto, nivel requerido, tipo y valor de venta.", grupos = {
      { t = "Objetos", "Información contextual en los tooltips de objetos: nivel de objeto, nivel requerido, tipo y valor de venta, cuando el cliente facilita esos datos.", "Nueva opción para activar o desactivar esta información desde Opciones.", "Función exclusivamente informativa: no vende, destruye ni modifica objetos." },
  } },
  { v = "5.8.4", resumen = "Nuevo modo discreto: la ventana principal y la flecha se ocultan durante el combate y vuelven al terminar.", grupos = {
      { t = "Modo discreto", "Nueva casilla en Opciones: Modo discreto durante el combate. Al entrar en combate oculta la ventana principal y la flecha si estaban visibles; al terminar las restaura. Si estaban ocultas antes, permanecen ocultas.", "Está desactivado por defecto y se puede activar o desactivar cuando quieras. No cambia rutas, pasos ni progreso guardado." },
  } },
  { v = "5.8.3", resumen = "Nuevo /ga depurar: un informe con la versión, el cliente, la ruta y el estado de la guía, listo para copiar y pegar.", grupos = {
      { t = "Diagnóstico", "/ga depurar abre una ventana con el informe: versión del addon y del cliente, personaje, ruta cargada y posición, tema, opciones cambiadas, tamaño de las ventanas, memoria y qué funciones del juego o módulos del addon faltan. Pulsa Ctrl+C para copiarlo y pégalo donde te lo pidan.", "Funciona aunque la ventana de la guía no haya cargado, que es cuando más hace falta.", "/ga depurar errores activa o quita los avisos de error de los módulos en el chat." },
  } },
  { v = "5.8.2", resumen = "La flecha dice el rumbo con palabras si el cliente no puede girar la imagen.", grupos = {
      { t = "Flecha", "Si el cliente no tiene la función que gira la flecha (SetRotation), la imagen se oculta y bajo la distancia sale el rumbo: delante, a la derecha, detrás a la izquierda... o norte, sudeste... si el juego no dice hacia dónde miras.", "Si la flecha gira, todo sigue igual." },
  } },
  { v = "5.8.1", resumen = "El tema de color se cambia al momento, sin recargar la interfaz.", grupos = {
      { t = "Opciones", "Al elegir un tema, las pestañas, botones, barras, casillas, deslizadores y el resto de la ventana cambian de color en el acto. El botón Recargar ya no hace falta y se quita.", "El tema elegido se guarda y se aplica igual al entrar." },
  } },
  { v = "5.8", resumen = "Temas de color, tamaño del texto del paso, destello al cambiar de paso, una flecha mucho más ligera y la guía solo carga la ruta de tu clase y raza.", grupos = {
      { t = "Opciones", "Tema: dorado (el de siempre), azul, verde o morado. Cambia el acento de pestañas, botones, barras, casillas y flecha. Se aplica al recargar: pulsa Recargar o escribe /reload.", "Tamaño del texto del paso, del 80 % al 150 %, con un deslizador. Cambia al momento.", "Destello al cambiar de paso: la caja del paso brilla un momento para que notes el cambio. Se quita con su casilla." },
      { t = "Más ligera", "La flecha es ahora una sola imagen que gira, en vez de una hoja con 64 dibujos: el archivo pasa de 1 MB a 16 KB, y gira con más suavidad.", "La guía solo construye la ruta de tu clase y raza. Las demás se leen al entrar, pero sus datos se tiran al momento: el addon ocupa unos 5 MB menos de memoria." },
      { t = "Sin cambios", "Rutas, talentos, hechizos, misiones y datos guardados siguen igual. Para cambiar de ruta, /ga ruta <id> y /reload, como antes." },
  } },
  { v = "5.7", resumen = "Interfaz renovada: tema oscuro con acento dorado, pestañas planas, barras finas, flecha con la distancia en grande y su borde de color, botón de cerrar, casillas y deslizadores propios y sombra en las ventanas.", grupos = {
      { t = "Ventana", "Marco plano de 1 píxel con sombra suave, banda de cabecera y una línea dorada arriba, en vez del borde biselado del juego. Lo mismo en la ventana compacta y en los paneles del instructor y de recetas.", "Pestañas planas: la activa se marca con una línea dorada debajo, y el resto se queda en gris.", "Botón de cerrar plano (se pone rojo al pasar el ratón) y esquina de redimensionar con puntitos, más discreta.", "Los botones se oscurecen al pulsarlos, y los principales (Siguiente, Poner talentos, Aprender lo recomendado y Aprender lo de la guía) llevan borde dorado." },
      { t = "Guía", "El texto del paso es más grande y con más aire entre líneas, y la caja lleva una raya de color a la izquierda: dorada en curso, verde hecha y gris sin misiones.", "La barra de ruta es plana y fina, con borde y un brillo suave. La de profesiones, igual pero dorada.", "Los destinos van con filas alternas y las coordenadas alineadas en una columna fija." },
      { t = "Flecha", "Ahora tiene su propio fondo semitransparente. La distancia sale en grande, con el nombre del destino debajo.", "El borde de la flecha cambia de color según lo cerca que estés: dorado a menos de 300 yardas, verde a menos de 60 y al llegar." },
      { t = "Listas y opciones", "Talentos, profesiones y destinos con filas alternas, y una raya verde en la fila que toca ahora. En Hechizos, una línea fina separa un hechizo del siguiente.", "Casillas y deslizadores propios, planos y con el mismo acento dorado, en vez de los del juego." },
      { t = "Sin cambios", "Rutas, talentos, hechizos, misiones y datos guardados siguen igual: solo cambia el aspecto. Los colores del tema están juntos en la tabla COLOR de GuiaLeveo.lua, por si quieres retocarlos." },
  } },
  { v = "5.6", resumen = "Las siete rutas humanas siguen ahora el orden de las guías: Elwynn, Poniente del 11 al 15, Loch Modan y la Costa Oscura antes del 20, y desde Crestagrana como siempre.", grupos = {
      { t = "Rutas humanas", "Al 10, Ventormenta (vuelo, misión de clase y profesiones) y después Poniente: las granjas de los Cejade y los Saldean (Estofado de los Páramos de Poniente, Pastel de hígado de dentosangre, La pobre y vieja Blanchy, La reliquia olvidada y Campos de la muerte), Las Milicias del Pueblo y las misiones de la Colina del Centinela y del faro.", "Del 15 al 18, en grifo a Ventormenta, tranvía a Forjaz y Loch Modan, con los entrenamientos de siempre.", "Del 18 al 20, la Costa Oscura: por Los Humedales hasta Menethil y en barco a Auberdine (el barco hundido, Rico marisco, los osos de Tierras infestadas, la Torre de Althalaxx, la cueva de los champiñones, Un amor eterno y Onus).", "Al 20 vuelas de Menethil a Ventormenta para entrenar y hacer tus misiones de clase, y sigues por Crestagrana.", "La ruta del mago humano también trae las misiones nuevas de Loch Modan de la 5.5." },
  } },
  { v = "5.5", resumen = "Ruta del gnomo mago: más misiones del 10 al 18 en Dun Morogh y Loch Modan, para que llegues al nivel de cada paso sin tener que buscar misiones por tu cuenta.", grupos = {
      { t = "Ruta del gnomo mago", "Dun Morogh, de camino a Loch Modan: La protección del rebaño (Vagash, en el Rancho Calmámbar), El piloto perdido y Vengar al piloto.", "Loch Modan: La tarea del montaraz Pico Tormenta y Zarpas asquerosas en la Mina de Arroyoplata, El cuchillo de Marek en la Cabaña del Errante, La excavación de Vetaferro, Recoger ídolos y el informe de la excavación, la segunda y la tercera parte de En defensa de las tierras del rey y El estandarte de los caídos en el Valle Rompepiedras." },
  } },
  { v = "5.4", resumen = "Nueva ruta 1-60 del cazador elfo de la noche: Teldrassil con tus instructores y las tres de Domesticar la bestia en Dolanaar al 10, Darnassus y la Costa Oscura hasta el 19, el barco a Menethil y, desde los Páramos de Poniente, la ruta del cazador con arco, con Desuello, Minería y Primeros auxilios.", grupos = {
      { t = "Ruta del cazador elfo de la noche", "Ruta completa del 1 al 60 para el cazador elfo de la noche, de Bestias. La guía la elige sola.", "Del 1 al 12 va por Teldrassil: la Cañada Umbría, Dolanaar, el Túmulo de Ban'ethil, Darnassus y El Claro del Oráculo, con las misiones nuevas de Forever (los tótems Tuercepinos, el colmillo de Githyiss, las pieles de sable de Aldia, la huida de Ban'ethil, las jefas de las arpías y el final de La corona de la Tierra en el Templo de la Luna). Tus instructores: Ayanna Semprerguida en lo alto de Aldrassil, Dazalar en Dolanaar y Jocaste en el Enclave Cenarion de Darnassus.", "Misiones de clase: al 1, El sigilo con grabados te lleva a Ayanna. Al 10, Dazalar te da las tres de Domesticar la bestia (con la fusta de domador: un rondador Tejemadera, un acechador sable de la noche y un estridador estrígido) y Entrenar a la bestia, que entregas a Jocaste en Darnassus: aprendes Domesticar bestia y lo de tu mascota.", "Del 12 al 19, la Costa Oscura desde Auberdine, con una vuelta a Darnassus al 16 para entrenar. Después, el barco a Menethil y el camino por Los Humedales y Loch Modan hasta Forjaz, activando los vuelos, y el entrenamiento del 18 con Olmin Barbanllamas.", "Desde los Páramos de Poniente sigue la ruta del cazador humano: activas el vuelo de Ventormenta al pasar, a Menethil llegas volando y al 40 entrenas en Darnassus y compras allí el sable de la noche.", "Talentos, hechizos y consejos: los mismos que los otros cazadores (31 puntos en Bestias y 20 en Puntería al 60). La pestaña Hechizos dice con qué misión de Dazalar y de Jocaste se aprende Domesticar bestia y lo de la mascota. Al elegir recompensa te marca arcos, bastones y dagas; en Darnassus, Ilyenia Fuegolunar enseña Bastones.", "Profesiones: Desuello, Minería y Primeros auxilios con los instructores elfos: los aprendices junto a Aldrassil, Desuello de oficial con Eladriel en Darnassus y Minería de oficial con Kurdram Rocamartillo en Auberdine. En Teldrassil no hay vetas: la minería empieza en la Costa Oscura." },
  } },
  { v = "5.3", resumen = "Nueva ruta 1-60 del cazador humano: Villanorte y Elwynn con tus instructores, las tres de Domesticar la bestia en Villadorada al 10 y desde Loch Modan la ruta del cazador con arco y flechas, con Desuello, Minería y Primeros auxilios.", grupos = {
      { t = "Ruta del cazador humano", "Ruta completa del 1 al 60 para el cazador humano, de Bestias. La guía la elige sola.", "Del 1 al 11 va por el bosque de Elwynn como las otras rutas humanas, con las misiones nuevas de Forever. Tus instructores: Tordrin Sternblade en el establo de detrás de la abadía de Villanorte y Josephine Carson junto a la herrería de Villadorada; después, Dargh Endiana en Loch Modan, Ulfir Barbaférrea en el Distrito de los Enanos de Ventormenta y Olmin Barbanllamas en Forjaz.", "Misiones de clase: al 1, Una carta garabateada te lleva a Tordrin. Al 10, Josephine Carson te da las tres de Domesticar la bestia (con la fusta de domador: un jabalí Ocultorroca, un lobo gris del bosque y un oso del bosque joven) y Entrenar a la bestia, que entregas a Isaac Chan, a su lado: aprendes Domesticar bestia y lo de tu mascota. La guía las pone al volver de Arroyoeste, porque piden nivel 10.", "Armas: empiezas con arco y dagas, así que la guía te manda a los vendedores de arcos y flechas en vez de a los de armas de fuego y balas, y al elegir recompensa te marca arcos, bastones y dagas. En Ventormenta, Woo Ping enseña Bastones.", "Desde Loch Modan sigue la ruta del cazador enano: al 24-26, al 40 y al 42-44 entrenas en Ventormenta con Ulfir Barbaférrea y Karrina Mekenda en vez de en Forjaz, y al 40 compras un caballo en el campamento maderero del este de Elwynn.", "Talentos, hechizos y consejos: los mismos que el cazador enano (31 puntos en Bestias y 20 en Puntería al 60). La pestaña Hechizos dice con qué misión de Josephine Carson se aprende Domesticar bestia y lo de la mascota.", "Profesiones: Desuello, Minería y Primeros auxilios con los instructores humanos: Desuello con Riley Desollapelambres en Villanorte, Minería con Kelsey Fargo en la Mina del Eco y los rangos de oficial en Ventormenta." },
      { t = "Otras rutas", "Cazador enano: los talentos nuevos o cambiados de Forever usan ya los nombres en español que publicó Blizzard (Aspectos letales, Fuego enfocado, Entrenamiento de robustez, Rapidez de bestias y Afinar la puntería). Si tu cliente los llama de otra forma, la guía los sigue encontrando por el nombre en inglés o por el icono." },
  } },
  { v = "5.2", resumen = "Nueva ruta 1-60 del sacerdote humano: Villanorte y Elwynn con tus instructoras, Las prendas de la Luz en Villadorada, tus misiones de raza Gracia divina y La reacción Arcana y desde Loch Modan la ruta del sacerdote, con las profesiones de tela en Elwynn y Ventormenta.", grupos = {
      { t = "Ruta del sacerdote humano", "Ruta completa del 1 al 60 para el sacerdote humano, de Sombra. La guía la elige sola.", "Del 1 al 11 va por el bosque de Elwynn como las otras rutas humanas, con las misiones nuevas de Forever. Tus instructoras: la sacerdotisa Anetta en la planta baja de la biblioteca de la abadía de Villanorte y la sacerdotisa Josetta en el piso de arriba de la posada de Villadorada; después, la suma sacerdotisa Laurena en la Catedral de la Luz de Ventormenta y el sumo sacerdote Rohan en Forjaz.", "Misiones de clase: al 1, Una carta sacralizada te lleva a Anetta, que al 5 te manda con Josetta (Al servicio de la Luz). Josetta te da Las prendas de la Luz: curar y fortalecer al guardia Roberts, herido en la orilla del lago, al este de Villadorada. Da las Togas de la luz de Friar.", "Misiones de raza: al 10, Josetta te da Gracia divina, que se entrega a Laurena en Ventormenta y te enseña Gracia divina (cura al instante a un aliado por debajo de la mitad de su vida; no sirve contigo). Al 20, Laurena te da La reacción Arcana, que le entregas a ella misma: aprendes Retroalimentación.", "Desde Loch Modan sigue la ruta del sacerdote enano o gnomo, sin sus misiones de raza: al 24-26 y al 40 entrenas con Laurena en Ventormenta en vez de en Forjaz, y al 40 compras un caballo en el campamento maderero del este de Elwynn.", "Talentos, hechizos y consejos: los mismos que el sacerdote enano o gnomo (42 puntos en Sombra y 9 en Disciplina al 60). La pestaña Hechizos dice con qué misión se aprende cada hechizo de raza.", "Profesiones: Sastrería, Encantamiento y Primeros auxilios con los instructores humanos, como el mago humano: Sastrería con Eldrin en el campamento maderero del este de Elwynn, Encantamiento en el Barrio de los Magos y Primeros auxilios con Michelle Belle, al lado de Josetta, o en la Plaza de la Catedral." },
      { t = "Otras rutas", "Mago humano: al 40 entrenas con Jennea Cannon en Ventormenta, que te da también Viaje al pantano, y compras un caballo en el campamento maderero del este de Elwynn. Antes te mandaba a Forjaz y a por el mecazancudo de Dun Morogh, que no es para humanos." },
  } },
  { v = "5.1", resumen = "Nueva ruta 1-60 del mago humano: Villanorte y Elwynn con tus instructores, Habla con Jennea y Lago Espejo al 10 y desde Loch Modan la ruta del mago, con las profesiones de tela en Elwynn y Ventormenta.", grupos = {
      { t = "Ruta del mago humano", "Ruta completa del 1 al 60 para el mago humano, de Escarcha. La guía la elige sola.", "Del 1 al 11 va por el bosque de Elwynn como las otras rutas humanas, con las misiones nuevas de Forever. Tus instructores: Khelden Bremen en el piso de arriba de la biblioteca de la abadía de Villanorte y Zaldimar Wefhellt en el piso de arriba de la posada de Villadorada; después, Jennea Cannon en el Barrio de los Magos de Ventormenta y Nittlebur Chispancio en Forjaz.", "Misiones de clase: al 1, Una carta con glifos te lleva a Khelden Bremen. Al 10, Zaldimar Wefhellt te da Habla con Jennea: en Ventormenta, Jennea Cannon te da Lago Espejo, que se hace con su frasco en el Lago Espejo, al sur de la ciudad, y da a elegir el Bastón Ley o el Orbe Ley.", "Desde Loch Modan sigue la ruta del mago gnomo, con Viaje al pantano y la varita de mago al 40.", "Talentos, hechizos y consejos: los mismos que el mago gnomo (33 puntos en Escarcha y 18 en Arcano al 60). El teletransporte recomendado sigue siendo el de Forjaz: desde Loch Modan casi todos los entrenamientos son allí.", "Profesiones: Sastrería, Encantamiento y Primeros auxilios con los instructores humanos, como el brujo humano: Sastrería con Eldrin en el campamento maderero del este de Elwynn, Encantamiento en el Barrio de los Magos y Primeros auxilios en Villadorada o en la Plaza de la Catedral." },
      { t = "Otras rutas", "Mago gnomo: al pasar por Ventormenta camino de Poniente, la ruta te pide activar allí el vuelo, que usas al 20 para volver a entrenar (antes decía que cogieras un vuelo que no tenías).", "Mago gnomo: Traslación ya sale con su nombre del juego (antes decía Parpadeo)." },
  } },
  { v = "5.0", resumen = "Nueva ruta 1-60 del brujo humano: el diablillo en Villanorte, el abisario con Gakin en Ventormenta y desde Loch Modan la ruta del brujo, con las profesiones de tela en Elwynn y Ventormenta.", grupos = {
      { t = "Ruta del brujo humano", "Ruta completa del 1 al 60 para el brujo humano, de Aflicción con el abisario. La guía la elige sola.", "Del 1 al 11 va por el bosque de Elwynn como las otras rutas humanas, con las misiones nuevas de Forever. Tus instructores: Drusilla La Salle en la abadía de Villanorte y Maximillian Crowe en el sótano de la posada de Villadorada; después, los de El Cordero Degollado, en el Barrio de los Magos de Ventormenta, y Brezospina en Forjaz.", "Misiones de clase: al 1, Una carta manchada te lleva a Drusilla La Salle, que te da El libro robado: el libro está entre los matones Defias del este de la abadía, y al entregarlo aprendes Invocar diablillo. Al 10, Remen Marcot, a su lado en Villadorada, te manda con Gakin el Presotenebra a Ventormenta: Surena Caledon está en el huerto de calabazas del sureste de Elwynn, y con El vínculo aprendes Invocar abisario.", "Desde Loch Modan sigue la ruta del brujo gnomo: la súcubo o el íncubo y el manáfago, opcionales, y el malignoecus al 40.", "Talentos, hechizos y consejos: los mismos que el brujo gnomo (40 puntos en Aflicción, 7 en Demonología y 4 en Destrucción al 60). La pestaña Hechizos dice que el diablillo se aprende con El libro robado.", "Profesiones: Sastrería, Encantamiento y Primeros auxilios con los instructores humanos. Sastrería con Eldrin en el campamento maderero del este de Elwynn; Encantamiento y los rangos siguientes de Sastrería en el Barrio de los Magos; Primeros auxilios en Villadorada o en la Plaza de la Catedral. La fórmula de intelecto inferior para armas de 2M solo se vende en Forjaz." },
      { t = "Otras rutas", "Brujo gnomo: para ir a Poniente, la ruta te dice que salgas de Ventormenta por el Valle de los Héroes (antes hablaba de una puerta oeste).", "Loch Modan, en todas las rutas: el paso opcional del jefe trogg Grawmug ya no repite dos veces el mismo nombre de misión." },
  } },
  { v = "4.9", resumen = "Nueva ruta 1-60 del pícaro humano: Villanorte y Elwynn con tus instructores, Busca el SI: 7 y El robo con Mathias Shaw y desde Loch Modan la ruta del pícaro.", grupos = {
      { t = "Ruta del pícaro humano", "Ruta completa del 1 al 60 para el pícaro humano, de Combate con dos armas. La guía la elige sola.", "Del 1 al 11 va por el bosque de Elwynn como el guerrero humano, con las misiones nuevas de Forever. Tus instructores: Jorik Kerridan en el establo de detrás de la abadía de Villanorte y Keryn Sylvius en la posada de Villadorada; después, Osborne en el Casco Antiguo de Ventormenta, junto al SI:7, y Hulfdan Barbanegra en Forjaz.", "Misiones de clase: al 1, Una carta cifrada te lleva a Jorik Kerridan. Al 10, Keryn Sylvius te da Busca el SI: 7: al llegar a Ventormenta le das su paquete a Mathias Shaw, que te da El robo. Al 18, camino de Poniente, matas al maestro de embarcadero Defias en el Embarcadero de Jerod, al sur de Elwynn, y al 20, cuando vas a entrenar, le llevas a Shaw el horario y te da Mathias y los Defias, la de los venenos.", "Desde Loch Modan sigue la ruta del pícaro enano o gnomo, sin sus misiones de clase de Dun Morogh: al 16, Una regia sacudida te lleva a las Herramientas de ladrón de Crestagrana, y al 20-24 La torre de Klaven te enseña Venenos. Al 40 la montura es un caballo del campamento maderero del este de Elwynn.", "Talentos, hechizos y consejos: los mismos que el pícaro enano o gnomo (35 puntos en Combate y 16 en Asesinato al 60).", "Profesiones: Minería, Desuello y Primeros auxilios con los instructores humanos, como el guerrero humano, y Venenos y Forzar cerraduras, como el pícaro enano o gnomo." },
      { t = "Otras rutas", "En las rutas del guerrero y del pícaro, la Ciudad Vieja de Ventormenta se llama ahora Casco Antiguo, como en el juego." },
  } },
  { v = "4.8", resumen = "Nueva ruta 1-60 del paladín humano: Villanorte y Elwynn con tus instructores, el Libro de la Divinidad de Ventormenta para aprender Redención y desde Loch Modan la ruta del paladín.", grupos = {
      { t = "Ruta del paladín humano", "Ruta completa del 1 al 60 para el paladín humano, de Reprensión con arma de dos manos. La guía la elige sola.", "Del 1 al 11 va por el bosque de Elwynn como el guerrero humano, con las misiones nuevas de Forever. Tus instructores: el hermano Sammuel en la abadía de Villanorte y el hermano Fijalontad junto a la herrería de Villadorada; después, lord Grisillo Quiebrasombras en la Catedral de la Luz de Ventormenta y Brandur Martiyerro en Forjaz.", "Misiones de clase: al 1, Una carta consagrada te lleva al hermano Sammuel. Al 18, Brandur te da Libro de la Divinidad, que sigue en Ventormenta: al 20, cuando vas a entrenar, hablas con Duthorian Rall y Gazin Tenorm en la Catedral y le das 10 paños de lino a Stephanie Turner. Camino de Crestagrana resucitas a Henze Faulk junto al lago del nordeste de Elwynn y consigues el Pergamino Defias, y al 22, de vuelta en la Catedral, aprendes Redención. Al 40, Libro de la nobleza te da el caballo de guerra, como al enano.", "Desde Loch Modan sigue la ruta del paladín enano, sin su misión de clase de Dun Morogh.", "Talentos, hechizos y consejos: los mismos que el paladín enano (16 puntos en Sagrado y 35 en Reprensión al 60). La pestaña Hechizos dice que Redención se aprende con el Libro de la Divinidad.", "Profesiones: Minería, Desuello y Primeros auxilios con los instructores humanos, como el guerrero humano. Guarda 10 paños de lino para tu misión de clase del 20." },
  } },
  { v = "4.7", resumen = "Nueva ruta 1-60 del guerrero humano: Villanorte, Villadorada y el este de Elwynn con las misiones nuevas de Forever, la actitud defensiva en Ventormenta y desde Loch Modan la ruta del guerrero.", grupos = {
      { t = "Ruta del guerrero humano", "Ruta completa del 1 al 60 para el guerrero humano. Es la primera ruta de humano y la guía la elige sola.", "Bosque de Elwynn del 1 al 11, con las misiones nuevas de Forever: en Villanorte, Un libro mordisqueado te lleva a la biblioteca de la abadía y empieza una cadena que pasa por la Mina del Eco y acaba en Villadorada con Devolución de libros; en Villadorada y el lago, Redes destrozadas, Asunto de múrlocs, Una oferta tentadora y Botellas y baratijas; en el este, Instrumentos delicados, Suministros de encantamiento robados y Río abajo.", "Croaky y Elmpaw son raros: la guía te dice por dónde andan y que su cabeza empieza una misión, pero no se para a esperarlos. Hogger es élite: solo en grupo.", "Misiones de clase: al 1, Una carta simple te lleva a Llane Beshere, en la abadía. Al 10, Lyria Du Lac, en Villadorada, o Ilsa Corbin, en Ventormenta, te mandan a Harry Burlguard, en el Casco Antiguo: vence a Bartleby y lleva su jarra para aprender Actitud defensiva, Provocar y Hender armadura. Después, en Forjaz, Muren Pico Tormenta te manda con Tormus Forjahonda al Complejo Vetaferro, camino de Loch Modan, y al volver eliges un arma, como los enanos.", "Desde Loch Modan sigue la ruta del guerrero enano o gnomo, con La Reyerta al 30. Al 40 la montura es un caballo del campamento maderero del este de Elwynn.", "Pasos para entrenar con tus instructores de guerrero: Llane Beshere en Villanorte, Lyria Du Lac en Villadorada y Wu Shen en los barracones de Ventormenta; después, los de la ruta del guerrero.", "Talentos, hechizos y consejos: los mismos que el guerrero enano o gnomo (Armas con arma de dos manos y Golpe mortal al 40). La pestaña Hechizos dice que la actitud defensiva se aprende con La jarra de Bartleby.", "Profesiones: Minería, Desuello y Primeros auxilios con los instructores humanos. Desuello en Villanorte, al oeste de la abadía, y Minería en la entrada de la Mina del Eco; los rangos siguientes, en Ventormenta o en Forjaz. Primeros auxilios en Villadorada y en la Plaza de la Catedral. Pieles de lobo bastas, junto al lago de Villadorada, te pide pieles de lobo." },
  } },
  { v = "4.6", resumen = "Nueva ruta 1-60 del brujo gnomo, de Aflicción con el abisario, con las misiones de tus demonios y las perdiciones de Forever.", grupos = {
      { t = "Ruta del brujo gnomo", "Ruta completa del 1 al 60 para el brujo gnomo. Va por las mismas zonas que el sacerdote, con las misiones de clase del brujo en lugar de las suyas.", "Misiones de clase: al 1, Memorándum corrupto te lleva a Alamar Grimm, que te da Novato: lo que pide se consigue en la cueva de Grik'nir, en el mismo paso que El diario robado, y al entregarla aprendes Invocar diablillo. Al 10, Llago Llavenegra te manda a El Cordero Degollado, en Ventormenta: Surena Caledon y El vínculo te dan el abisario, tu demonio para toda la ruta. Al 40, Brezospina te da Invoca un malignoecus, que se entrega en Trinquete: aprendes tu montura y con ella la equitación.", "La súcubo o el íncubo (20), el manáfago (30) y el infernal (50) tienen pasos opcionales que dicen lo que pide cada cadena. No llevan puntos, así que la guía no se para en ellos.", "Pasos para entrenar con tus instructores de brujo: Yunquemar, Kharanos, Forjaz y El Cordero Degollado de Ventormenta. En Kalimdor la Alianza no tiene instructor de brujo, así que la ruta te lleva a entrenar a Forjaz o a Ventormenta.", "Talentos de Aflicción con el abisario: Corrupción mejorada al 10 (Corrupción instantánea), Poder profano y Energías demoníacas del 20 al 26 para tu demonio, Pandemia al 35 (nueva en Forever), Sifón de alma al 38, Succionar vida al 41 y después Malevolencia, Maestría en las Sombras, Concentración vil y Anochecer; los últimos puntos, a Descarga de las Sombras mejorada (40, 7 y 4 puntos). Se ponen solos como los de las otras clases.", "Hechizos con su prioridad: Corrupción, Perdición de agonía, Transfusión de vida, Drenar vida, Cauce de salud y Drenar alma van primero. En Forever la Perdición de agonía y la del Apocalipsis son perdiciones, no maldiciones: llevas una perdición y una maldición tuyas a la vez. La Maldición de debilidad solo se compra hasta el 19 y desde el 20 la cambias por la Maldición de los elementos. La piedra de hechizo, que en Forever es un encantamiento temporal del arma, se compra; la piedra de fuego, Drenar maná y Desterrar son opcionales; Lluvia de Fuego, Fuego infernal, el Ojo de Kilrogg y los talentos de Destrucción se saltan.", "Los rangos de Succionar vida que vende el instructor se compran en cuanto tienes el talento.", "La pestaña Hechizos dice con qué misión se aprende cada demonio, el Ritual de fatalidad y el malignoecus, y filtra por Aflicción, Demonología y Destrucción.", "Profesiones: Sastrería, Encantamiento y Primeros auxilios, como el mago y el sacerdote. Equipo: tela; varitas, bastones, dagas, espadas de una mano y objetos de la mano izquierda. La varita es tu mayor mejora: rematas con ella sin gastar maná." },
  } },
  { v = "4.5", resumen = "Nueva ruta 1-60 del pícaro enano o gnomo, de Combate con dos armas, y la guía sabe qué nivel de Venenos pide cada veneno del instructor.", grupos = {
      { t = "Ruta del pícaro enano o gnomo", "Ruta completa del 1 al 60 para el pícaro enano o gnomo. La misma ruta sirve para las dos razas y la guía la elige sola. Va por las mismas zonas que el guerrero, con las misiones de clase del pícaro en lugar de las suyas.", "Misiones de clase: al 1, Runa encriptada si eres enano o Memorándum encriptado si eres gnomo te llevan a tu instructor; al 10, Hogral te manda a Forjaz y a buscar a Onin MacHammar junto a Gnomeregan, y te dan la Hoja de Astucia; al 16, Renzik \"Cuchillo\" te manda a Lucius, en Crestagrana, que te da las Herramientas de ladrón; al 20-24, Mathias y los Defias y La torre de Klaven, en Poniente, te enseñan Venenos y el Veneno instantáneo.", "Forzar cerraduras: la ruta te lleva a los arcones de prácticas del Molino de Alther y a los baúles del fondo del lago Sempiterno para llegar a 80, lo que pide el cofre de la torre de Klaven.", "Pasos para entrenar con tus instructores de pícaro: Yunquemar, Kharanos, Forjaz y la Ciudad Vieja de Ventormenta. En Kalimdor la Alianza solo tiene instructor de pícaro en Darnassus, así que la ruta te lleva a entrenar a Forjaz o a Ventormenta, y los rangos del 52 y del 54 los compras al 58.", "Talentos de Combate para levear con dos armas: Golpes eficientes al 10 (nuevo en Forever), Respuesta al 21, Aluvión de acero al 30, Destello de acero al 35 (mejora Navajazo) y Subidón de adrenalina al 40; después, Asesinato: Malicia, Despiadado, Hacer picadillo mejorado, Letalidad, Vigor y Sangre fría al 60 (35 y 16 puntos). Se ponen solos como los de las otras clases.", "Hechizos con su prioridad: Golpe siniestro, Eviscerar, Hacer picadillo y Navajazo, nuevo en Forever, van primero. Puñalada solo se compra mientras llevas la daga del principio: con Combate llevas un arma lenta en la mano derecha. Emboscada, Garrote, Ruptura y Porrazo son opcionales; las trampas y los venenos de aturdimiento mental e hiriente se saltan.", "Equipo: cuero; dagas, espadas, mazas, hachas de una mano y armas de puño, una en cada mano. Al 36-39 la ruta te dice dónde está la Mansión Ravenholdt, por si quieres hacer sus misiones de pícaro nuevas de Forever." },
      { t = "Venenos y Forzar cerraduras", "En Forever, Venenos y Forzar cerraduras son habilidades aparte, como Primeros auxilios, y la pestaña Profesiones del pícaro las trae con sus pasos. Venenos sube 1 punto con cualquier veneno, así que se sube con el Veneno instantáneo más barato, y cada paso dice qué venenos hacer para tus armas; Forzar cerraduras dice dónde abrir arcones, baúles y cajas de trastos del 1 al 300.", "Los venenos del instructor piden un nivel de Venenos además del nivel de personaje. El aviso al subir de nivel lo dice (\"Veneno instantáneo (rango 2, con Venenos 120)\"), la pestaña Hechizos los marca en rojo hasta que llegas y añade la línea \"Sube Venenos para aprender\" con los que solo esperan a eso, y la guía no te los pide antes.", "Los venenos que sabes no salen en el libro de hechizos, pero la guía los reconoce igual.", "Con cinco profesiones, los botones de la pestaña Profesiones llevan un nombre corto y quitan el icono para que quepan; el nombre entero sale al elegirla." },
      { t = "Recompensas", "Con un arma en cada mano, un arma de una mano se compara con la peor de las dos que llevas, y no te recomienda armas de dos manos, escudos ni objetos de la mano izquierda que no son armas.", "Las armas arrojadizas cuentan como armas a distancia: para el pícaro su daño pesa poco." },
      { t = "Rutas", "Un hechizo del instructor puede pedir un nivel de una habilidad (hab en R.entrenamiento, con su nombre en R.habilidades), una ruta puede llevar un arma en cada mano (dobleArma en R.equipo) y una profesión puede traer un nombre corto para su botón (corto). El LEEME explica cómo se escribe." },
  } },
  { v = "4.4", resumen = "Nueva ruta 1-60 del cazador enano, de Dominio de bestias, con su mascota desde el 10, y la guía también te ayuda en el instructor de mascotas.", grupos = {
      { t = "Ruta del cazador enano", "Ruta completa del 1 al 60 para el cazador enano. Va por las mismas zonas que el paladín y el sacerdote, con las misiones de clase del cazador en lugar de las suyas.", "Misiones de clase: al 1, Runa con grabados te lleva a tu instructor; al 10, Grif Corazón Salvaje, en Kharanos, te manda domar un jabalí, un leopardo de la nieve y un oso con la Fusta de domador (el oso se queda como tu primera mascota), y Entrenar a la bestia, en Forjaz, te enseña a llamar, alimentar, revivir y adiestrar a tu mascota.", "Pasos para entrenar con tus instructores de cazador y de mascotas: Yunquemar, Kharanos, el Barrio Militar de Forjaz, la Cabaña del Errante (Loch Modan), el Distrito de los Enanos de Ventormenta, el Pico Nidal y el norte de Frondavil. En las zonas de Kalimdor de la ruta no hay instructor de cazador hasta Frondavil, así que mientras tanto la ruta te lleva a entrenar a Forjaz o a Ventormenta.", "Talentos de Dominio de bestias para levear con tu mascota: Aspectos mortales al 10 (nuevo en Forever), Rapidez bestial al 20, Intimidación al 30 y Cólera de las bestias al 40; después, Puntería: Ataques letales, Puntería cuidadosa, Eficiencia y Disparos mortales (31 y 20 puntos al 60). Se ponen solos como los de las otras clases.", "Hechizos con su prioridad: Disparo Arcano, Picadura de serpiente, Marca del cazador y Aspecto del halcón van primero. En Forever Disparo de puntería ya no es un talento: lo vende el instructor al 20. Picadura de escórpido, Disparo distractor y los rastreos de un solo tipo de enemigo se saltan.", "Profesiones: Minería, Desuello y Primeros auxilios, como el paladín. Equipo: cuero y, desde el 40, malla; armas de fuego y hachas, las que sabe usar un cazador enano (las de dos manos te las enseña el maestro de armas de Forjaz). No te recomienda arcos, ballestas, escudos ni nada para la mano izquierda.", "Sin munición no disparas: cada zona te dice quién la vende, y la ruta te avisa de cuándo cambiarla por una mejor (al 10, al 25 y al 40)." },
      { t = "Instructor de mascotas", "La guía también te ayuda en el instructor de mascotas: el aviso al subir de nivel dice qué se compra allí (\"Gran aguante (rango 2, en el instructor de mascotas)\") y, al hablar con él, la ventana de la guía sale a su lado y aprende sola lo recomendado, como en tu instructor de clase.", "Lo que aprendes en el instructor de mascotas no va a tu libro de hechizos, así que la guía lo apunta ella misma: al aprenderlo y cada vez que abres Adiestramiento de bestias. Si ya lo tenías de antes de esta versión, abre Adiestramiento de bestias una vez y la guía lo sabrá.", "En la ventana de Adiestramiento de bestias la guía no compra ni enseña nada a tu mascota: solo mira lo que sabes.", "La pestaña Hechizos dice de cada uno de ellos \"Se compra en el instructor de mascotas.\"" },
      { t = "Hechizos", "Aliviar mascota sale con \"Necesita Domesticar bestia\" hasta que acabas las misiones de domar, y el aviso al subir de nivel no te lo pide antes." },
      { t = "Recompensas", "El daño de las armas a distancia (arcos, armas de fuego y ballestas) tiene su propio peso: para el cazador cuenta mucho más que el de un arma cuerpo a cuerpo." },
      { t = "Rutas", "Una ruta puede decir dónde se compran los hechizos que no vende tu instructor de clase (R.donde) y cuánto pesa el daño de un arma a distancia (DISTANCIA en R.equipo.pesos). El LEEME explica cómo se escribe." },
  } },
  { v = "4.3", resumen = "Nueva ruta 1-60 del sacerdote enano o gnomo, de Sombra, con las misiones de raza de cada uno: la guía solo te enseña los hechizos de la tuya.", grupos = {
      { t = "Ruta del sacerdote enano o gnomo", "Ruta completa del 1 al 60 para el sacerdote enano o gnomo. La misma ruta sirve para las dos razas y la guía la elige sola. Va por las mismas zonas que el paladín, sin sus misiones de clase.", "Misiones de clase: al 1, si eres enano, Runa sagrada te lleva a tu instructor; al 5, Las prendas de la Luz (curar al montaraz Dolf en Kharanos), para las dos razas.", "Misiones de raza: al 10, Oración desesperada si eres enano (se entrega en Ventormenta) o Destello desconcertante si eres gnomo (en Forjaz); al 20, Sin miedo, que te enseña Castigo, o Plan de contingencia. Las dos del 20 te las da la suma sacerdotisa Laurena en Ventormenta y se entregan en Forjaz.", "Pasos para entrenar con tus instructores de sacerdote: Silo Khalder en Yunquemar, Maxan Anvol en Kharanos, el sumo sacerdote Rohan en Forjaz y la suma sacerdotisa Laurena en la Catedral de Ventormenta. En Kalimdor solo hay instructores en Darnassus, así que mientras subes allí la ruta te lleva a entrenar a Forjaz o a Ventormenta.", "Talentos de Sombra para levear: Golpe de espíritu al 10, Tortura mental al 20, Abrazo vampírico al 25, Silencio al 30 y Forma de las Sombras al 40; después, Especialización en varitas, Disciplinas gemelas y Fuerza mental en Disciplina (42 y 9 puntos al 60). Se ponen solos como los de las otras clases.", "Hechizos con su prioridad: Palabra de las Sombras: dolor, Explosión mental, Palabra de poder: escudo y Tortura mental van primero. En Forever Palabra de las Sombras: muerte (al 32) es nueva, Peste devoradora la aprenden todas las razas y Espíritu divino lo vende el instructor. Punición se deja de comprar al 20, cuando tienes Tortura mental.", "Profesiones: Sastrería, Encantamiento y Primeros auxilios, como el mago. Equipo: tela, mazas de una mano, bastones, dagas y varitas; no te recomienda malla, placas, escudos ni espadas." },
      { t = "Hechizos", "Los hechizos de una sola raza salen solo a esa raza, en la lista, en el aviso al subir de nivel y en el instructor: Oración desesperada y Castigo al enano, Destello desconcertante y Plan de contingencia al gnomo.", "Rezo de espíritu ya no se toma por un rango de Espíritu divino: sale aparte, con \"Necesita Espíritu divino (rango 4)\"." },
      { t = "Rutas", "Los hechizos del instructor y los de fuera de él (R.entrenamiento y R.hechizosExtra) pueden llevar raza, como los puntos: al cargar la ruta se quitan los de las otras razas. El LEEME explica cómo se escribe." },
  } },
  { v = "4.2", resumen = "Nueva ruta 1-60 del enano paladín, con sus misiones de clase: Redención al 12 y el caballo de guerra al 40.", grupos = {
      { t = "Ruta del enano paladín", "Ruta completa del 1 al 60 para el enano paladín. Va por las mismas zonas que el guerrero, con las misiones de clase del paladín en lugar de las suyas.", "Misiones de clase: al 1, Runa consagrada te lleva a tu instructor; al 12, El Libro de la Divinidad (de Forjaz al Lago Lecho de Helm y vuelta a Forjaz al 18) te enseña Redención; al 40, Duthorian Rall, en la Catedral de Ventormenta, te da el caballo de guerra, y con él la equitación.", "Para El Libro de la Divinidad hacen falta 10 paños de lino: la guía te lo recuerda desde Kharanos. La parte que empieza el Escrito sobre Divinidad tiene su propio destino en la flecha, junto a Tiza Forjabatalla.", "Pasos para entrenar con tus instructores de paladín: Bromos Grummner en Yunquemar, Azar Martillopujante en Kharanos, Brandur Martiyerro en Forjaz, lord Grisillo Quiebrasombras en la Catedral de Ventormenta y el hermano Karman en Theramore. En el Pico Nidal no hay instructor de paladín: al 46 la ruta te manda a Forjaz.", "Talentos para levear con un arma de dos manos: 16 puntos en Sagrado (Fuerza divina, Sellos mejorados y Conducto sagrado) y 35 en Reprensión (Sello de orden al 32, Árbitro sagrado al 37, Venganza al 45, Campeón de la Luz al 48 y Cólera sin sello al 53). Se ponen solos como los de las otras clases.", "Hechizos con su prioridad: Sentencia (en Forever ya no gasta el sello), Golpe sagrado, tu sello y Consagración van primero. Lo de tanque (Sello de furia y Furia recta), las auras de resistencia y las bendiciones superiores se saltan.", "Profesiones: Minería, Desuello y Primeros auxilios, como el chamán y el guerrero. Equipo: mazas, hachas, espadas y armas de asta de dos manos, malla y, desde el 40, placas; no te recomienda escudos, dagas ni bastones." },
      { t = "Hechizos", "El Sello de rectitud del principio cambia de número en el juego cuando aprendes Sentencia. La guía lo sigue reconociendo: te ofrece su rango 2 al 10 y la lista lo marca como aprendido.", "Si un hechizo pide un rango concreto de otro, la lista dice cuál: \"Necesita Bendición de poderío (rango 6)\"." },
      { t = "Rutas", "Una ruta puede decir qué hechizos cambian de número en el juego (R.equivalentes): la guía da el hechizo por conocido si tienes cualquiera de ellos. El LEEME explica cómo se escribe." },
  } },
  { v = "4.1", resumen = "Nueva ruta 1-60 del guerrero enano o gnomo, con las misiones de clase de las actitudes, y la lista de hechizos te dice qué actitud pide cada uno.", grupos = {
      { t = "Ruta del guerrero enano o gnomo", "Ruta completa del 1 al 60 para el guerrero enano o gnomo. La misma ruta sirve para las dos razas y la guía la elige sola; los pasos de una sola raza (tu primera misión de clase y la montura) solo te salen con los PNJ de la tuya.", "Misiones de clase: al 10, Vejrek te da Actitud defensiva, Provocar y Hender armadura, y después eliges un arma en Forjaz; al 30, La Reyerta, en una isla de Los Baldíos, te da Actitud rabiosa e Interceptar. Sin la Actitud rabiosa el instructor no te vende Ira rabiosa, Torbellino, Zurrar ni Temeridad.", "Pasos para entrenar con tus instructores de guerrero: Thran Khorman en Yunquemar, Granis Hachaveloz en Kharanos, Kelstrum Rompepedras en Forjaz, Wu Shen en Ventormenta, el Capitán Sempremimbre en Theramore y Bordolf Axegrim en el Pico Nidal.", "Talentos de Armas para levear con un arma de dos manos (Control de la ira, Golpes de barrido, Embate mejorado y Golpe mortal al 40) y después Furia: 31 y 20 puntos al 60. Se ponen solos como los de las otras clases.", "Hechizos con su prioridad: Embate, que en Forever es tu golpe principal con arma de dos manos, va primero. Lo de tanque y los rangos de los talentos que no coges se saltan.", "El arma torbellino (de Bath'rah, en las Montañas de Alterac) va en pasos opcionales: si no la haces, la ruta sigue igual.", "Profesiones: Minería, Desuello y Primeros auxilios, como el chamán. Equipo: armas de dos manos, malla y, desde el 40, placas; no te recomienda escudos." },
      { t = "Hechizos", "Los hechizos que piden una actitud (Revancha, Torbellino y otros) ya no se toman por un rango de esa actitud: salen con sus propios rangos.", "Si te falta la actitud, la lista te lo dice (\"Necesita Actitud rabiosa, que se aprende con la misión La Reyerta\") y los rangos de tu nivel salen en rojo hasta que la tengas. El aviso al subir de nivel tampoco te los pide antes.", "El aviso al subir de nivel ya escribe bien el singular: \"Hay 1 más que no hace falta\" y \"1 hechizo nuevo\"." },
      { t = "Rutas", "Una ruta puede tener puntos solo para una raza: al cargarla se quitan los de las otras razas. El LEEME explica cómo se escriben." },
  } },
  { v = "4.0", resumen = "Nueva ruta 1-60 del enano chamán, con sus misiones de tótem, y la guía elige sola la ruta de tu clase y raza.", grupos = {
      { t = "Ruta del enano chamán", "Ruta completa del 1 al 60 para el enano chamán, con las cuatro cadenas de tótem nuevas de Forever: tierra al 4 en el Valle de Crestanevada, fuego al 10 entre Dun Morogh y Loch Modan, agua al 20 con los tres odres (Los Humedales, Crestagrana y Vallefresno) y aire al 30 en Arathi.", "Pasos para entrenar con tus instructores de chamán: Teo en Yunquemar, Ingrid en Kharanos, Eldrun en Forjaz y Maret en el Pico Nidal. En Kalimdor no hay instructor de chamán de la Alianza: la guía te dice cuándo volver con la piedra de hogar o con Regreso astral.", "Talentos de Mejora para levear con un arma de dos manos (Golpe de tormenta, Aluvión, Arma vorágine e Ira del clarividente) y después Elemental; se ponen solos como los del mago.", "Hechizos con su prioridad: el instructor compra solo lo que hace falta. Arma Muerdepiedras se compra hasta el 30 y después se salta, porque la cambias por Arma Viento Furioso.", "Profesiones de la ruta: Minería y Desuello (dan oro para los entrenamientos) y Primeros auxilios. En el instructor de Minería se aprenden solas las fundiciones que usa la guía.", "Equipo pensado para el chamán: armas de dos manos, cuero y, desde el 40, malla." },
      { t = "Rutas", "La guía elige sola la ruta de tu clase y raza (gnomo mago o enano chamán). Escribe /ga rutas para verlas y /ga ruta <id> para cambiar de ruta." },
      { t = "Flecha", "Al llegar a un PNJ del paso que no es de misión (instructor, maestro de vuelo, vendedor), la flecha pasa sola al siguiente destino." },
      { t = "Ruta del mago", "En Kharanos se añaden las misiones nuevas de Forever \"Asegurar la montaña\" (sin ellas no te dan Los informes) y el cargamento de Tognus Fuegosílex, en la misma cueva de los wendigos.", "La ruta te recuerda activar el vuelo de Forjaz la primera vez que llegas, comprar en Theramore las especias que pide \"Ojolodo\" Jarl y entregar La cerveza perfecta de camino a Kharanos.", "Ya no deja misiones a medias: se quitan Cerveza rivales, Mira las estrellas y Superpegajoso, que no se podían terminar en la ruta, y se añaden las misiones que faltaba aceptar (Pescado a la venta, la pista de la presa, Despejando el camino y otras)." },
  } },
  { v = "3.7", resumen = "La lista de hechizos ya no repite lo que hace cada hechizo: lo ves al pasar el ratón por su icono.", grupos = {
      { t = "Hechizos", "Cada hechizo de la pestaña Hechizos ya no lleva la descripción del juego escrita debajo: sale en la ventana del hechizo al pasar el ratón por el icono. La lista es más corta y se lee mejor.", "Los hechizos que tienes desde el principio ya no repiten \"Lo tienes desde el principio\" en otra línea: lo dice el rango 1." },
      { t = "Novedades", "Si te saltas alguna versión, el aviso del chat al actualizar dice también lo nuevo de esas." },
  } },
  { v = "3.6", resumen = "En el instructor de profesión, la guía aprende sola el rango nuevo y las recetas que usa para seguir subiendo.", grupos = {
      { t = "Profesiones", "Al hablar con el instructor de una profesión que ya tienes, la guía aprende sola el rango nuevo (oficial, experto, artesano) y las recetas que usan los pasos de la pestaña Profesiones que aún te quedan, en orden: primero el rango y luego la receta del paso más cercano.", "También aprende la receta de un material que pide un paso que te queda, por ejemplo la descarga de paño de lana para el manteo de lana.", "No aprende recetas de pasos que ya has pasado ni las que la guía no usa. Si no te llega el dinero para todo, aprende lo que puedas pagar, en orden: el rango siempre primero. Mantén Mayús al hablar con el instructor si no quieres que aprenda nada.", "Panel junto al instructor con lo que hace falta, en orden, para qué sirve cada cosa y lo que cuesta, con el botón \"Aprender lo de la guía\" para hacerlo a mano.", "El rango de aprendiz (empezar una profesión) y las recetas que se compran a vendedores o caen de enemigos siguen siendo cosa tuya: la pestaña Profesiones dice dónde están." },
      { t = "Opciones", "Casilla nueva \"Aprender solas las recetas de la guía\". La ayuda en el instructor ahora vale para los dos instructores, el de clase y el de profesión.", "Si la ventana es pequeña, las opciones bajan con la rueda del ratón." },
      { t = "Comandos", "/ga autorecetas activa o quita el aprendizaje automático de recetas." },
  } },
  { v = "3.5", resumen = "Pestaña Hechizos: todos los hechizos de tu clase con el nivel, lo que cuestan y lo que hacen, con filtro por especialización.", grupos = {
      { t = "Hechizos", "Pestaña nueva con todos los hechizos de tu clase. Cada uno dice el nivel de cada rango, lo que cuesta en el instructor y lo que hace, con la descripción del propio juego en español.", "Filtro por especialización: Todas, General (lo que usa cualquier mago), Arcano, Fuego y Escarcha. Descarga de pirofrío sale en Fuego y en Escarcha.", "Colores de cada rango: verde lo que ya tienes, amarillo lo que puedes aprender ya, gris lo que viene más adelante y rojo los rangos de un talento que no tienes.", "Cada hechizo dice si viene de un talento (y a qué nivel lo coge la guía), de una misión o si lo tienes desde el principio, y el consejo de la guía: Compra, Opcional o Sáltalo.", "Arriba ves lo que cuesta lo que puedes aprender ya y lo que te falta hasta el 60, todo junto y solo lo recomendado.", "Botón \"Solo lo disponible\" para ver solo lo que puedes aprender ya. Al pasar el ratón por el icono sale la ventana del hechizo del juego." },
      { t = "Ventana", "Si la haces estrecha, las pestañas quitan el icono para que se lea el nombre entero." },
      { t = "Comandos", "/ga hechizos abre la pestaña. También con filtro, por ejemplo /ga hechizos escarcha." },
  } },
  { v = "3.4", resumen = "Hechizos por orden de prioridad que se aprenden solos en el instructor, talentos que se ponen solos al subir de nivel y pasos de la ruta para ir al instructor.", grupos = {
      { t = "Instructor", "El panel del instructor numera los hechizos que hay que comprar por orden de prioridad: el 1 es el más importante. Debajo salen los opcionales y los que puedes saltarte.", "Al abrir la ventana del instructor, la guía aprende sola lo marcado con Compra, en ese orden. Si no te llega el dinero para uno, se para ahí para no gastarlo en algo menos importante. Mantén Mayús pulsada al hablar con el instructor si no quieres que compre nada.", "Botón \"Aprender lo recomendado\" en el panel, para hacerlo a mano cuando quieras." },
      { t = "Talentos", "Al subir de nivel, la guía gasta el punto nuevo en el talento que toca según el plan, en el mismo orden que la pestaña Talentos. Nunca quita puntos que ya tengas puestos.", "Botón \"Poner talentos\" en la pestaña Talentos para gastar los puntos libres cuando quieras.", "Si estás en combate, los pone al salir. Si el juego no los aplica, lo intenta otra vez, y si un talento del plan no aparece en tu árbol, te avisa para que lo pongas a mano." },
      { t = "Ruta", "Pasos nuevos para ir al instructor de clase en los niveles que toca, con el nombre y el sitio del instructor. El paso se marca solo cuando aprendes el hechizo importante de ese nivel.", "La pestaña Hechizos dice qué puedes aprender ya, por prioridad y con lo que cuesta, y en qué nivel es el siguiente entrenamiento.", "Al subir de nivel, el chat dice qué hechizos nuevos tienes en el instructor, lo importante primero. Usa los datos de entrenamiento de WoW Forever (nivel y precio de cada rango)." },
      { t = "Opciones y comandos", "Opciones nuevas: \"Aprender solo lo recomendado en el instructor\" y \"Poner los talentos de la guía al subir de nivel\". Las dos vienen activadas.", "/ga autohechizos, ponertalentos y autotalentos." },
  } },
  { v = "3.3", resumen = "Progreso de cada misión, misiones que se aceptan y entregan solas, marcas en el mapa, ayuda en el instructor, materiales de profesión, modo compacto y opciones.", grupos = {
      { t = "Guía", "Cada destino muestra cómo vas en su misión (por ejemplo 3/4) y \"lista\" cuando ya puedes entregarla. Al pasar el ratón ves cada objetivo.", "Los pasos sin misiones se marcan solos: al aprender las profesiones, al llegar a la zona que toca, al conocer la ruta de vuelo (se lee al abrir el mapa de vuelo) o al llegar al nivel 60." },
      { t = "Misiones", "Acepta y entrega solas las misiones de la guía al hablar con el PNJ. Solo toca misiones de la ruta y, si mantienes Mayús pulsada, no hace nada.", "Cuando hay que elegir recompensa, marca la que mejora tu equipo y, si ninguna lo mejora, la que más vale en el vendedor. La eliges tú." },
      { t = "Mapa", "Pone el punto de ruta del juego en el destino de la flecha: lo ves en el mapa, en el minimapa y en pantalla con la distancia.", "Dibuja en el mapa del mundo los destinos del paso con su icono. Si pulsas uno, la flecha apunta ahí. Los que están en el mismo sitio van juntos en un icono." },
      { t = "Profesiones", "Cada paso dice cuántos materiales llevas en bolsas y banco y cuántos hacen falta, por ejemplo \"Tienes: 20/15 Descarga de paño de lana\"." },
      { t = "Instructor", "Al hablar con el instructor de clase sale un panel al lado con los hechizos que conviene comprar, los opcionales y los que puedes saltarte, y lo que cuesta lo recomendado." },
      { t = "Ventana", "Modo compacto: una ventana pequeña con el paso y el destino actual (botón de la nota, arriba).", "Opciones (botón de la rueda dentada): tamaño de la ventana, opacidad del fondo, tamaño de la flecha, bloquear ventanas y activar o quitar cada función.", "Botón en el minimapa: clic para mostrar u ocultar la guía, clic derecho para las opciones y arrastrar para moverlo. También está en el menú de addons del minimapa.", "Este registro de novedades (botón Novedades en las opciones). Cuando el addon se actualiza, te avisa en el chat." },
      { t = "Comandos nuevos", "/ga compacto, opciones, misiones, instructor, marca, minimapa y novedades." },
  } },
  { v = "3.2", resumen = "Imágenes en los talentos, interfaz nueva y ventana redimensionable.", grupos = {
      { "Cada talento lleva su icono del juego con los puntos encima, y arriba ves los puntos que llevas en cada rama (por ejemplo Escarcha 15/33).", "Barra con lo que llevas de ruta y el estado del paso (En curso o Hecho).", "Destinos en lista con iconos: recoger, objetivo, entregar y hecho. Si pulsas uno, la flecha apunta ahí.", "Profesiones con el icono de lo que fabricas en cada paso y una barra con tu nivel y el tope de tu rango (por ejemplo 87/150).", "La ventana cambia de tamaño arrastrando la esquina de abajo a la derecha (de 360x460 a 900x1100). El tamaño se guarda por personaje y /ga reset lo devuelve al inicial." },
  } },
  { v = "3.1", resumen = "Avance automático con las misiones que ya tienes hechas.", grupos = {
      { "El addon mira en el juego qué misiones de la guía tienes aceptadas, con los objetivos listos o entregadas, y pasa solo al siguiente paso.", "Dentro de un paso, la flecha salta sola al siguiente destino que te falta y los hechos salen marcados.", "Al entrar con un personaje que ya ha avanzado, salta los pasos que tengas hechos. \"Mi nivel\" hace lo mismo desde la sección de tu nivel.", "Si vuelves a mano a un paso ya hecho, no te mueve de ahí hasta que cambies de paso.", "/ga auto lo quita o lo vuelve a poner." },
  } },
  { v = "3.0", resumen = "Guía Leveo para el cliente de WoW Forever.", grupos = {
      { "Nuevo nombre: Guía Leveo (antes Guía Gnomo Mago), preparada para añadir rutas de otras clases y razas. Se abre con /ga.", "Adaptada al cliente moderno de WoW Forever; la versión anterior, hecha para la 1.12, no cargaba.", "Misiones, PNJ y enemigos revisados con los datos de Forever, con coordenadas nuevas en Crestagrana, Ventormenta y las Tierras de la Peste del Este.", "Talentos rehechos con los árboles de Forever (Lanza de hielo, Dedos de Escarcha y Hacer añicos de 3 rangos).", "Profesiones con los instructores y las recetas de Forever; Primeros auxilios también hace pociones. Hechizos nuevos de Forever.", "\"Creado por JKRiveroF\" abajo a la derecha de la ventana." },
  } },
  { v = "2.0", resumen = "Nombres en español, flecha, talentos y profesiones.", grupos = {
      { "Misiones, PNJ, objetos y zonas con sus nombres oficiales del cliente en español.", "Flecha que te lleva a cada destino del paso (recoger, hacer y entregar), con las yardas que faltan y la zona a la que ir. Con < y > cambias de destino.", "Pestaña de talentos con el que toca en cada nivel, del 10 al 60.", "Pestaña de profesiones paso a paso, leyendo tu nivel del juego.", "\"Creado por JKRiveroF\" como autor del addon y en la ventana.", "Corregidos niveles, sitios y una misión de la primera versión." },
  } },
  { v = "1.0", resumen = "Primera versión: Guía Gnomo Mago para el cliente 1.12.", grupos = {
      { "Ruta del 1 al 60 en 17 zonas y 86 pasos, del Valle de Crestanevada a las Tierras de la Peste.", "Pestañas de mago (hechizos y talentos), equipo y oficios (Sastrería, Encantamiento y Primeros auxilios).", "Botón \"Mi nivel\", progreso guardado por personaje y aviso para ir al instructor en cada nivel par." },
  } },
}

GL.NOVEDADES = NOVEDADES
GL.VERSION = NOVEDADES[1].v

local panel, scroll, hijo, barra
local titulos, lineas = {}, {}
local previa                          -- versión que usaste la última vez con este personaje (nil: primera vez)
-- 10.2.3 (calidad, Q04/Q05): con 180 versiones la pestaña creaba unas 3.000 líneas de texto al abrirse y las
-- recolocaba todas cada vez. Ahora enseña las más recientes (y todas las nuevas desde tu última versión) y, al
-- final, una línea que despliega el resto. No se quita ninguna novedad: todo sigue a un clic y en NOVEDADES.txt.
local RECIENTES = 12
local todas = false
local masBoton
if GL.AnadirIngles then GL.AnadirIngles({
  ["Ver las %d versiones anteriores"] = "Show the %d older versions",
  ["Ocultar las versiones anteriores"] = "Hide the older versions",
}) end
GL.Novedades103 = { Lista = NOVEDADES, Ver = Ver, Previa = function() return previa end }   -- 10.2.4: para VistaOpciones103.lua
local function Visibles()
  if todas then return #NOVEDADES end
  local n = RECIENTES
  if previa then for i = 1, #NOVEDADES do if NOVEDADES[i].v == previa then n = math.max(n, i); break end end end
  return math.min(#NOVEDADES, n)
end

------------------------------------------------------------------------
-- Pantalla de novedades (dentro de la ventana, como las opciones)
------------------------------------------------------------------------
local function Escribir(lista, n, fuente, texto, x, y, ancho)
  local fs = lista[n]
  if not fs then
    fs = GL.Texto(hijo, fuente)
    lista[n] = fs
  end
  fs:ClearAllPoints()
  fs:SetPoint("TOPLEFT", hijo, "TOPLEFT", x, -y)
  fs:SetWidth(ancho)
  fs:SetText(GL.Simbolos and GL.Simbolos(texto) or texto)   -- 9.4.2: ▲ ✔... como iconos
  fs:Show()
  return GL.Alto(fs, texto, 12, ancho)
end

local function Colocar()
  if not panel then return end
  local ancho = scroll:GetWidth() or 0
  if ancho <= 40 then ancho = 330 end
  hijo:SetWidth(ancho)
  local nt, nl, y = 0, 0, 0
  local hasta, corte = Visibles(), false
  for v = 1, #NOVEDADES do
    local n = NOVEDADES[v]
    if v > hasta then corte = true; break end
    if GL.ingles and not n.en then   -- 9.4.2: en inglés, solo lo que está en inglés
      nl = nl + 1
      y = y + Escribir(lineas, nl, "GameFontHighlightSmall", C.GRIS .. "Older versions: only in Spanish, in NOVEDADES.txt." .. C.FIN, 0, y, ancho) + 5
      break
    end
    local cabecera = L"Versión " .. n.v
    if n.v == GL.VERSION then cabecera = cabecera .. C.VERDE .. L"  (la que tienes)" .. C.FIN end
    nt = nt + 1
    y = y + Escribir(titulos, nt, "GameFontNormal", cabecera, 0, y, ancho) + 2
    nl = nl + 1
    y = y + Escribir(lineas, nl, "GameFontHighlightSmall", C.GRIS .. Ver(n).resumen .. C.FIN, 0, y, ancho) + 5
    for g = 1, #Ver(n).grupos do
      local grupo = Ver(n).grupos[g]
      if grupo.t then
        nl = nl + 1
        y = y + Escribir(lineas, nl, "GameFontHighlightSmall", C.AZUL .. grupo.t .. C.FIN, 0, y, ancho) + 2
      end
      for i = 1, #grupo do
        nl = nl + 1
        Escribir(lineas, nl, "GameFontHighlightSmall", C.GRIS .. "-" .. C.FIN, 2, y, 10)
        nl = nl + 1
        y = y + Escribir(lineas, nl, "GameFontHighlightSmall", grupo[i], 12, y, ancho - 12) + 3
      end
      y = y + 3
    end
    y = y + 12
  end
  -- línea para desplegar (o recoger) las versiones anteriores
  if corte or todas then
    if not masBoton then
      masBoton = CreateFrame("Button", nil, hijo)
      masBoton.texto = GL.Texto(masBoton, "GameFontNormal")
      masBoton.texto:SetPoint("TOPLEFT", masBoton, "TOPLEFT", 0, 0)
      masBoton:SetScript("OnClick", function() todas = not todas; Colocar() end)
    end
    local resto = #NOVEDADES - hasta
    local texto = corte and string.format(L"Ver las %d versiones anteriores", resto) or L"Ocultar las versiones anteriores"
    masBoton.texto:SetText(C.AZUL .. texto .. C.FIN)
    masBoton:ClearAllPoints(); masBoton:SetPoint("TOPLEFT", hijo, "TOPLEFT", 0, -y)
    masBoton:SetWidth(ancho); masBoton:SetHeight(16); masBoton:Show()
    y = y + 22
  elseif masBoton then masBoton:Hide() end
  for i = nt + 1, #titulos do titulos[i]:Hide() end
  for i = nl + 1, #lineas do lineas[i]:Hide() end
  hijo:SetHeight(math.max(1, y))
  local maximo = math.max(0, math.floor(y - (scroll:GetHeight() or 0) + 0.5))
  barra:SetMinMaxValues(0, maximo)
  GL.Mostrar(barra, maximo > 0)
  local actual = barra:GetValue() or 0
  if actual > maximo then actual = maximo end
  barra:SetValue(actual)
  scroll:SetVerticalScroll(actual)
end

local function CrearPanel()
  local frame = GL.frame
  if panel or not frame then return end
  panel = CreateFrame("Frame", nil, frame)
  panel:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -(GL.ARRIBA + GL.ALTO_SUB))   -- debajo de las subpestañas
  panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  panel:Hide()
  local titulo = GL.Texto(panel, "GameFontNormalLarge")
  titulo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
  titulo:SetText(L"Novedades")
  local nota = GL.Texto(panel, "GameFontHighlightSmall", "RIGHT")
  nota:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -4)
  nota:SetText(C.GRIS .. L"Lo nuevo de cada versión" .. C.FIN)

  scroll = CreateFrame("ScrollFrame", nil, panel)
  scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -28)
  scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -16, 0)
  hijo = CreateFrame("Frame", nil, scroll)
  hijo:SetWidth(330)
  hijo:SetHeight(1)
  scroll:SetScrollChild(hijo)

  -- barra para bajar: también se usa la rueda del ratón
  barra = CreateFrame("Slider", nil, panel)
  barra:SetOrientation("VERTICAL")
  barra:SetWidth(10)
  barra:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -28)
  barra:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
  local pista = barra:CreateTexture(nil, "BACKGROUND")
  pista:SetPoint("TOP", barra, "TOP", 0, 0)
  pista:SetPoint("BOTTOM", barra, "BOTTOM", 0, 0)
  pista:SetWidth(4)
  pista:SetColorTexture(1, 1, 1, 0.12)
  local pulgar = barra:CreateTexture(nil, "OVERLAY")
  pulgar:SetWidth(8)
  pulgar:SetHeight(28)
  GL.PorTema(function() local a = GL.COLOR.acento; pulgar:SetColorTexture(a[1], a[2], a[3], 0.85) end)
  barra:SetThumbTexture(pulgar)
  barra:SetMinMaxValues(0, 0)
  barra:SetValueStep(1)
  barra:SetValue(0)
  barra:EnableMouse(true)
  barra:SetScript("OnValueChanged", function(self, v) scroll:SetVerticalScroll(v) end)
  scroll:EnableMouseWheel(true)
  scroll:SetScript("OnMouseWheel", function(self, delta)
    local minimo, maximo = barra:GetMinMaxValues()
    local v = (barra:GetValue() or 0) - delta * 36
    if v < minimo then v = minimo end
    if v > maximo then v = maximo end
    barra:SetValue(v)
  end)
  GL.modos.novedades = { panel = panel, refrescar = Colocar }
end

function GL.AbrirNovedades()
  local db = GuiaAventureroDB
  if GL.MostrarVentanaCompletaR10 then GL.MostrarVentanaCompletaR10() else
    if db.compacto and GL.SalirCompacto then GL.SalirCompacto() end
  if GL.frame then GL.frame:Show(); db.oculto = false end
  end
  if barra then barra:SetValue(0) end
  GL.AbrirModo("novedades")
end

------------------------------------------------------------------------
-- Aviso en el chat cuando el addon se ha actualizado
------------------------------------------------------------------------
-- Las variables guardadas se cargan justo antes de ADDON_LOADED: ahí se ve con qué versión jugaste la última vez.
GL.LeerVersionAnteriorR13 = function()
  if type(GuiaAventureroDB) == "table" and next(GuiaAventureroDB) ~= nil then
    previa = GuiaAventureroDB.version or "3.2"   -- hasta la 3.2 no se guardaba la versión
  end
end

table.insert(GL.alIniciar, function()
  CrearPanel()
  local db = GuiaAventureroDB
  if GL.ui and GL.ui.autor then
    GL.ui.autor:SetText(C.GRIS .. L"Versión " .. GL.VERSION .. "  ·  " .. GL.AUTOR .. C.FIN)
  end
  -- Una versión anterior no debe cambiar la procedencia de un esquema posterior.
  if GL.GuardadosEsquemaPosterior then return end
  if previa and previa ~= GL.VERSION then
    -- si te has saltado alguna versión, también se dice lo de esas (como mucho las tres últimas)
    local function Avisar()
      local resumenes = {}
      for i = 1, #NOVEDADES do
        local n = NOVEDADES[i]
        if n.v == previa or #resumenes >= 3 then break end
        table.insert(resumenes, (i > 1 and (n.v .. ": ") or "") .. Ver(n).resumen)
      end
      GL.Mensaje(L"se ha actualizado a la versión " .. GL.VERSION .. ". " .. table.concat(resumenes, " ") ..
        L" Escribe /ga novedades para verlo todo.")
    end
    if C_Timer and C_Timer.After then C_Timer.After(3, Avisar) else Avisar() end
  end
  db.version = GL.VERSION
end)

GL.comandos["novedades"] = function() GL.AbrirNovedades() end
GL.comandos["cambios"] = GL.comandos["novedades"]
GL.comandos["version"] = function()
  GL.Mensaje(L"versión " .. GL.VERSION .. L". /ga novedades para ver lo nuevo de cada versión.")
end
GL.comandos["versión"] = GL.comandos["version"]
