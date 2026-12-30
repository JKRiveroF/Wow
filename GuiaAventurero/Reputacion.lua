-- Reputacion.lua: guía de reputación (6.6). Se abre con el botón Reputación del lateral derecho.
-- Lista las facciones del personaje (barra y rango leídos del juego) y, al pulsar una, su ficha:
-- cómo subirla, intendente y recompensas. Solo lee datos: no cambia la ruta ni el progreso.
-- Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L

local C = GL.colores
local ALTO_FILA = 18
local FILAS = 8                  -- filas de la lista; el resto del panel es la ficha
local CADA = 10                  -- sondeo de respaldo, solo con el panel visible
local DEMORA = 0.25              -- agrupar ráfagas de eventos

local panel, ui = nil, { filas = {} }
local desde, sel = 0, nil        -- desplazamiento de la lista y facción pulsada (factionID o nombre)
local FICHAS = nil               -- se rellenan al abrir el panel por primera vez

local RANGOS = { "Odiado", "Hostil", "Adverso", "Neutral", "Amistoso", "Honorable", "Reverenciado", "Exaltado" }
local COLORES = { { 0.8, 0.13, 0.13 }, { 0.8, 0.13, 0.13 }, { 0.75, 0.27, 0 }, { 0.9, 0.7, 0 },
  { 0, 0.6, 0.1 }, { 0, 0.6, 0.1 }, { 0, 0.6, 0.1 }, { 0, 0.6, 0.1 } }

------------------------------------------------------------------------
-- Datos de las fichas (bajo demanda). confirmado = true: intendente y su sitio comprobados con QuestieDB (Forever) en la 7.8.
-- 7.6: vendedores de monturas de la guía de Wowhead (Forever) y el resto de las guías de reputación del clásico.
-- d = destino del intendente para la flecha ({ m = uiMapID, x, y, n }); sin d no sale "Llévame".
------------------------------------------------------------------------
local function CargarFichas()
  return {
    [72] = { n = L"Ventormenta", confirmado = true, lado = "A",
      subir = { L"Misiones de Bosque de Elwynn, Páramos de Poniente y Ventormenta", L"Entregas de tela en Ventormenta", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Katie Hunter, vendedora de caballos en el campamento maderero del Valle del Este (Elwynn)",
      d = { m = 1429, x = 84.2, y = 65.5, n = "Katie Hunter" },
      recompensas = { L"Monturas raciales: caballos de Ventormenta. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [47] = { n = L"Forjaz", confirmado = true, lado = "A",
      subir = { L"Misiones de Dun Morogh, Loch Modan y Forjaz", L"Entregas de tela en Forjaz", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Veron Calmámbar, vendedor de carneros en la cantera de Gol'Bolar (Dun Morogh)",
      d = { m = 1426, x = 63.6, y = 50.6, n = L"Veron Calmámbar" },
      recompensas = { L"Monturas raciales: carneros de Forjaz. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [54] = { n = L"Exiliados de Gnomeregan", confirmado = true, lado = "A",
      subir = { L"Misiones de gnomos en Dun Morogh y Forjaz", L"Entregas de tela en Forjaz (Ciudad Manitas)", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Milli Plumasilba, vendedora de mecazancudos en Kharanos (Dun Morogh)",
      d = { m = 1426, x = 49.2, y = 48.0, n = L"Milli Plumasilba" },
      recompensas = { L"Monturas raciales: mecazancudos. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [69] = { n = "Darnassus", confirmado = true, lado = "A",
      subir = { L"Misiones de Teldrassil, Costa Oscura y Darnassus", L"Entregas de tela en Darnassus", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Lelanai, vendedora de sables en Darnassus",
      d = { m = 1457, x = 38.6, y = 15.6, n = "Lelanai" },
      recompensas = { L"Monturas raciales: sables de la noche. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    -- 8.5: capitales de la Horda; vendedores de monturas comprobados con QuestieDB (Forever).
    [76] = { n = "Orgrimmar", confirmado = true, lado = "H",
      subir = { L"Misiones de Durotar, Los Baldíos y Orgrimmar", L"Entregas de tela en Orgrimmar", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Ogunaro Correlobo, vendedor de lobos en el Valle del Honor (Orgrimmar)",
      d = { m = 1454, x = 69.4, y = 12.2, n = L"Ogunaro Correlobo" },
      recompensas = { L"Monturas raciales: lobos de Orgrimmar. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [530] = { n = L"Trols Lanza Negra", confirmado = true, lado = "H",
      subir = { L"Misiones de los trols en Durotar (Valle de los Retos y Poblado Sen'jin)", L"Entregas de tela en Orgrimmar (Valle de los Espíritus)", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Zjolnir, vendedor de raptores en el Poblado Sen'jin (Durotar)",
      d = { m = 1411, x = 55.2, y = 75.7, n = "Zjolnir" },
      recompensas = { L"Monturas raciales: raptores. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [81] = { n = L"Cima del Trueno", confirmado = true, lado = "H",
      subir = { L"Misiones de Mulgore, Los Baldíos y Cima del Trueno", L"Entregas de tela en Cima del Trueno", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Harb Garrapezuña, vendedor de kodos en el Poblado Pezuña de Sangre (Mulgore)",
      d = { m = 1412, x = 46.6, y = 62.1, n = L"Harb Garrapezuña" },
      recompensas = { L"Monturas raciales: kodos. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [68] = { n = L"Entrañas", confirmado = true, lado = "H",
      subir = { L"Misiones de Claros de Tirisfal, Bosque de Argénteos y Entrañas", L"Entregas de tela en Entrañas", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Zacarías Posta, vendedor de caballos esqueléticos en Rémol (Claros de Tirisfal)",
      d = { m = 1420, x = 59.9, y = 52.7, n = L"Zacarías Posta" },
      recompensas = { L"Monturas raciales: caballos esqueléticos. Exaltado para otras razas compatibles; comprueba la equitación y las restricciones." } },
    [21] = { n = L"Bahía del Botín", confirmado = true,
      subir = { L"Misiones de Bahía del Botín", L"Matar piratas Velasangre (baja la de los Velasangre)" },
      intendente = nil,
      recompensas = { L"Equipo con requisitos de reputación desde Amistoso; comprobar nivel, coste y disponibilidad de cada pieza.", L"La reputación con los Bucaneros Velasangre puede ser incompatible con la de los cárteles goblin; comprueba las consecuencias antes de atacar." } },
    [609] = { n = L"Círculo Cenarion", confirmado = true, fuente = L"Blizzard: correcciones de noviembre de 2026; intendente contrastado con QuestieDB (Forever).",
      subir = { L"Misiones de Silithus", L"Derrotar cultistas del Martillo Crepuscular; comprobar el límite de reputación.", L"Forever: la entrega repetible de textos crepusculares para reputación está deshabilitada. Still Believing puede dar recetas por correo." },
      intendente = L"Vargus, intendente del Círculo Cenarion, en Fuerte Cenarion (Silithus 51.2, 38.9)",
      d = { m = 1451, x = 51.2, y = 38.9, n = "Vargus" },
      recompensas = { L"Recetas de peletería y sastrería, abalorios y piezas de equipo" } },
    [529] = { n = L"El Alba Argenta", confirmado = true,
      subir = { L"Misiones de las Tierras de la Peste y jefes de Stratholme y Scholomance.",
        L"Desde nivel 50, consigue y equipa el abalorio Comisión del Alba Argenta para obtener piedras de la Plaga.",
        L"Entrega 20 piedras de esbirro, 10 de invasor o 1 de corruptor: 25 de reputación base y una ficha de valor." },
      intendente = L"Intendente Argenta Chispillo, en el Campamento Ventofrío (Tierras de la Peste del Oeste 42.8, 83.7); o la intendente Cerrobrecha, en la Capilla de la Esperanza de la Luz (Tierras de la Peste del Este 71.8, 50.2)",
      d = { m = 1422, x = 42.8, y = 83.7, n = L"Intendente Argenta Chispillo" },
      recompensas = { L"Honorable: planos, patrones y fórmulas de profesión", L"Reverenciado: hombreras de resistencia del Alba", L"Exaltado: Manto cromático del Alba" } },
    [576] = { n = L"Bastión Fauces de Madera", confirmado = true,
      subir = { L"Misiones y furbolgs Muertobosque (Frondavil) y Nevada (Cuna del Invierno); guarda las entregas para los rangos altos.",
        L"Tras desbloquear las entregas: 5 plumas Muertobosque o 5 abalorios Nevada por 50 de reputación base.",
        L"Forever: Ekkal en Azshara acepta 5 cuernos Legashi o 5 bolsas de Blackmaw (mazmorra), por 100 de reputación base en las repetibles." },
      intendente = L"Meilosh, en el Bastión Fauces de Madera (Frondavil 65.7, 2.8)",
      d = { m = 1448, x = 65.7, y = 2.8, n = "Meilosh" },
      recompensas = { L"Amistoso: recetas y patrones de oso de guerra", L"Honorable: Encantar arma: agilidad", L"Exaltado: Defensor de los Fauces de Madera" } },
    [59] = { n = L"Hermandad del Torio", confirmado = true,
      subir = { L"Neutral a Amistoso: desbloquea las entregas de flujo ígneo del maestro herrero Cremación (Garganta de Fuego).",
        L"Amistoso a Honorable: 4 residuos de hierro negro por 25 de reputación base; la cantidad total depende de tu progreso.",
        L"Desde Honorable: Lokhtos, en Profundidades de Roca Negra, acepta 10 menas de hierro negro por 50; otros materiales de banda requieren acceso confirmado." },
      intendente = L"Lokhtos Tratoscuro, en la Taberna del Rencor (dentro de Profundidades de Roca Negra)",
      recompensas = { L"Recetas de herrería, peletería y sastrería de fuego" } },
    -- 7.6: facción nueva de Forever (guía de zona de Wowhead).
    [2826] = { n = L"Hermandad de la Caballería", confirmado = false, lado = "A", pendiente = true, fuente = L"Wowhead (Forever): guías y datos de facción",
      subir = { L"Misiones de la Hermandad en Clarofluvial (Riverglades), especialmente en Farholde." },
      recompensas = { L"Recompensas y requisitos pendientes de confirmar." } },
    [2586] = { n = L"Autoridad Comercial de Azeroth", fuente = L"Wowhead (Forever): guías y datos de facción", confirmado = false, lado = "A",
      subir = { L"Libranzas de artesano: 75 (oficial), 125 (experto) o 200 (artesano) de reputación base; comprueba el límite diario.", L"Rellenar y entregar cajas de suministros para obtener Favor de mercader; no confundir la moneda con la reputación." },
      intendente = L"Huey Sunnydale, vendedor del kodo de carga en Montañas Crestagrana",
      d = { m = 1433, x = 8.5, y = 72.1, n = "Huey Sunnydale", z = L"Montañas Crestagrana" },
      recompensas = { L"Recetas, coleccionables y cosméticos; comprobar el rango y el coste de cada recompensa.", L"Exaltado: kodo de carga por 6000 de Favor del comerciante; nivel 60 y equitación avanzada." } },
    [2587] = { n = L"Suministros y Logística de Durotar", fuente = L"Wowhead (Forever): guías y datos de facción", confirmado = false, lado = "H",
      subir = { L"Libranzas de artesano: 75 (oficial), 125 (experto) o 200 (artesano) de reputación base; comprueba el límite diario.", L"Rellenar y entregar cajas de suministros para obtener Favor de mercader; no confundir la moneda con la reputación." },
      intendente = L"Okamache, vendedor del kodo de carga en Los Baldíos",
      d = { m = 1413, x = 49.7, y = 28.8, n = "Okamache", z = L"Los Baldíos" },
      recompensas = { L"Recetas, coleccionables y cosméticos; comprobar el rango y el coste de cada recompensa.", L"Exaltado: kodo de carga por 6000 de Favor del comerciante; nivel 60 y equitación avanzada." } },
    [2798] = { n = L"Asaltantes Lanza Negra", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "H",
      subir = { L"Participar en el campo de batalla Islas Lanza Negra." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [2799] = { n = L"Fuerza Expedicionaria de Theramore", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "A",
      subir = { L"Participar en el campo de batalla Islas Lanza Negra." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [2758] = { n = L"Druidas Garra Nocturna", fuente = L"Wowhead (Forever): guías y datos de facción", confirmado = false,
      subir = { L"Misiones de los druidas en el noreste de Isla Zephras.", L"Tras desbloquear la misión repetible de Vayn, entrega 5 orejas de cultista Al’Aketh por 200 de reputación base." },
      recompensas = { L"Amistoso: recetas de profesión; comprobar coste individual.", L"Reverenciado: ardilla de Shadowgale.", L"Exaltado: manto cosmético de los Nightclaw." },
      intendente = L"Vayn Moongaze, Isla Zephras",
      d = { m = 2521, x = 63.8, y = 36.0, n = "Vayn Moongaze", z = L"Isla Zephras" } },
    [92] = { n = L"Centauros del clan Gelkis", fuente = L"Wowhead (Forever): guías y datos de facción", confirmado = false,
      subir = { L"Misiones de los Gelkis en Desolace; derrotar centauros Magram favorece a los Gelkis.", L"Elegir un clan puede perjudicar la reputación con su rival." },
      recompensas = { L"Recetas de encantamiento, peletería y sastrería mediante misiones exclusivas." } },
    [93] = { n = L"Centauros del clan Magram", fuente = L"Wowhead (Forever): guías y datos de facción", confirmado = false,
      subir = { L"Misiones de los Magram en Desolace; derrotar centauros Gelkis favorece a los Magram.", L"Elegir un clan puede perjudicar la reputación con su rival." },
      recompensas = { L"Recetas de alquimia, herrería e ingeniería mediante misiones exclusivas." } },
    [2782] = { n = L"Clan Bolder'ok", fuente = L"Wowhead (Forever): guías y datos de facción", confirmado = false, lado = "H", pendiente = true,
      subir = { L"Misiones del clan en Clarofluvial (Riverglades)." },
      recompensas = { L"Recompensas y requisitos pendientes de confirmar." } },
    [2827] = { n = L"Powderfuse", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Facción del puerto de Powderfuse en Clarofluvial (Riverglades).", L"Método de obtención de reputación pendiente de confirmar." },
      recompensas = { L"Recompensas y requisitos pendientes de confirmar." } },
    [2819] = { n = L"Los Vigilantes", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Método de obtención de reputación pendiente de confirmar." },
      recompensas = { L"Anillos de nivel 60 documentados; disponibilidad y acceso pendientes de confirmar." } },
    [730] = { n = L"Guardia Pico Tormenta", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "A",
      subir = { L"Participar en el Valle de Alterac y completar objetivos y misiones; los ajustes del 25 de noviembre reducen la reputación por derrotar al general enemigo." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [729] = { n = L"Clan Lobo Gélido", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "H",
      subir = { L"Participar en el Valle de Alterac y completar objetivos y misiones; los ajustes del 25 de noviembre reducen la reputación por derrotar al general enemigo." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [890] = { n = L"Centinelas Ala de Plata", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "A",
      subir = { L"Participar en Garganta Grito de Guerra, capturar banderas y completar las misiones correspondientes." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [889] = { n = L"Escoltas Grito de Guerra", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "H",
      subir = { L"Participar en Garganta Grito de Guerra, capturar banderas y completar las misiones correspondientes." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [509] = { n = L"Liga de Arathor", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "A",
      subir = { L"Participar en Cuenca de Arathi, capturar y defender bases y completar las misiones correspondientes." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [510] = { n = L"Los Rapiñadores", fuente = L"Blizzard y datos de Forever", confirmado = false, lado = "H",
      subir = { L"Participar en Cuenca de Arathi, capturar y defender bases y completar las misiones correspondientes." },
      recompensas = { L"Equipo JcJ: comprobar los requisitos y el coste de cada pieza.", L"Exaltado: un punto de Legado por campo de batalla, compartido por la cuenta en los reinos no Extremo; no uno por cada facción." } },
    [749] = { n = L"Srs. del Agua de Hydraxis", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"La facción figura en los datos de Forever; su acceso, métodos y calendario de disponibilidad deben confirmarse." },
      recompensas = { L"Recetas y recompensas de reputación documentadas; acceso a las fuentes pendiente." } },
    [270] = { n = L"Tribu Zandalar", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"La facción figura en los datos de Forever; su acceso, métodos y calendario de disponibilidad deben confirmarse." },
      recompensas = { L"Recetas y recompensas de reputación documentadas; no se confirma su obtención actual." } },
    [910] = { n = L"Linaje de Nozdormu", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"La facción figura en los datos de Forever; su acceso, métodos y calendario de disponibilidad deben confirmarse." },
      recompensas = { L"Anillos de reputación presentes en los datos; obtención pendiente." } },
    [2740] = { n = L"Kirin Tor", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, lado = "A", pendiente = true,
      subir = { L"La facción figura en los datos de Forever; su acceso, métodos y calendario de disponibilidad deben confirmarse." },
      recompensas = { L"Patrones de profesión y recompensa de Exaltado documentados; comprobar acceso y coste." } },
    [2787] = { n = L"Anillo de la Tierra", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, lado = "H", pendiente = true,
      subir = { L"La facción figura en los datos de Forever; su acceso, métodos y calendario de disponibilidad deben confirmarse." },
      recompensas = { L"Patrones de profesión documentados; comprobar acceso y coste." } },
    [2765] = { n = L"Guardianes de Hyjal", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"La facción figura en los datos de Forever; su acceso, métodos y calendario de disponibilidad deben confirmarse." },
      recompensas = { L"Recompensas de Reverenciado y Exaltado documentadas; comprobar disponibilidad." } },
    [369] = { n = L"Gadgetzan", fuente = L"Forever: datos de facción y misiones", confirmado = false,
      subir = { L"Misiones de los goblins de Gadgetzan (Tanaris).", L"La reputación con los Bucaneros Velasangre puede ser incompatible con la de los cárteles goblin; comprueba las consecuencias antes de atacar." },
      recompensas = { L"Equipo con requisitos de reputación desde Amistoso; comprobar nivel, coste y disponibilidad de cada pieza." } },
    [470] = { n = L"Trinquete", fuente = L"Forever: datos de facción y misiones", confirmado = false,
      subir = { L"Misiones de los goblins de Trinquete (Los Baldíos).", L"La reputación con los Bucaneros Velasangre puede ser incompatible con la de los cárteles goblin; comprueba las consecuencias antes de atacar." },
      recompensas = { L"Equipo con requisitos de reputación desde Amistoso; comprobar nivel, coste y disponibilidad de cada pieza." } },
    [577] = { n = L"Vista Eterna", fuente = L"Forever: datos de facción y misiones", confirmado = false,
      subir = { L"Misiones de los goblins de Vista Eterna (Cuna del Invierno).", L"La reputación con los Bucaneros Velasangre puede ser incompatible con la de los cárteles goblin; comprueba las consecuencias antes de atacar." },
      recompensas = { L"Equipo con requisitos de reputación desde Amistoso; comprobar nivel, coste y disponibilidad de cada pieza." } },
    [2779] = { n = L"High Order", fuente = L"Forever: datos de facción y misiones", confirmado = false, lado = "A",
      subir = { L"Misiones de inicio de los Skyborne en Isla Zephras; no asumir que las misiones de otras capitales aumentan esta reputación.", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Genn Fairweather, instructor de equitación y vendedor de monturas en Isla Zephras",
      d = { m = 2521, x = 53.8, y = 81.3, n = "Genn Fairweather", z = L"Isla Zephras" },
      recompensas = { L"Genn Fairweather: descuento de equitación corregido tras el lanzamiento; consultar el precio real en el vendedor." } },
    [2778] = { n = L"Windshapers", fuente = L"Forever: datos de facción y misiones", confirmado = false, lado = "H",
      subir = { L"Misiones de inicio de los Skyborne en Isla Zephras; no asumir que las misiones de otras capitales aumentan esta reputación.", L"Donaciones únicas: 60 de lana, seda, tejido mágico y paño rúnico (150 de reputación cada una).", L"Tras las donaciones previas, desde nivel 50: 20 paños rúnicos por 50 de reputación base." },
      intendente = L"Genn Fairweather, instructor de equitación y vendedor de monturas en Isla Zephras",
      d = { m = 2521, x = 53.8, y = 81.3, n = "Genn Fairweather", z = L"Isla Zephras" },
      recompensas = { L"Genn Fairweather: descuento de equitación corregido tras el lanzamiento; consultar el precio real en el vendedor." } },
    [2747] = { n = L"Barkskin Burrow", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Facción furbolg de Monte Hyjal documentada en los datos del cliente." },
      recompensas = { L"Método de obtención y disponibilidad de recompensas pendientes de verificar en Forever." } },
    [2719] = { n = L"Cenarion Scouts", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Facción de exploradores del Círculo Cenarion documentada en los datos del cliente." },
      recompensas = { L"Método de obtención y disponibilidad de recompensas pendientes de verificar en Forever." } },
    [87] = { n = L"Bucaneros Velasangre", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"La reputación se relaciona con Bahía del Botín; atacar a sus guardias puede perjudicar gravemente las reputaciones goblin." },
      recompensas = { L"Recompensas de pirata documentadas; confirmar misiones y requisitos en Forever." } },
    [349] = { n = L"Ravenholdt", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Facción vinculada a la Mansión Ravenholdt y a misiones de pícaro; comprobar métodos disponibles." },
      recompensas = { L"Método de obtención y disponibilidad de recompensas pendientes de verificar en Forever." } },
    [809] = { n = L"Shen'dralar", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Misiones documentadas en La Masacre (Feralas); comprobar entregas y requisitos." },
      recompensas = { L"Método de obtención y disponibilidad de recompensas pendientes de verificar en Forever." } },
    [909] = { n = L"Feria de la Luna Negra", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, pendiente = true,
      subir = { L"Misiones y entregas de la feria; comprobar el calendario y la ubicación activos en Forever." },
      recompensas = { L"Método de obtención y disponibilidad de recompensas pendientes de verificar en Forever." } },
    [589] = { n = L"Instructores de sableinvernales", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, lado = "A", pendiente = true,
      subir = { L"Misiones de instructores de sableinvernales en Cuna del Invierno." },
      recompensas = { L"Montura de reputación documentada; comprobar requisitos actuales y precio." } },
    [630] = { n = L"Instructores de ravasaurios", fuente = L"Forever: datos del cliente; disponibilidad pendiente", confirmado = false, lado = "H", pendiente = true,
      subir = { L"Facción documentada en el Cráter de Un'Goro; comprobar acceso y misiones." },
      recompensas = { L"Método de obtención y disponibilidad de recompensas pendientes de verificar en Forever." } },
  }
end

------------------------------------------------------------------------
-- Lectura del juego
------------------------------------------------------------------------
local function Publico(v)
  return not (issecretvalue and issecretvalue(v))
end
local function Numero(v)
  return Publico(v) and type(v) == "number" and v == v and math.abs(v) < math.huge
end
local function Entero(v, min, max)
  return Numero(v) and v % 1 == 0 and v >= min and v <= max
end
local function Texto(v)
  return Publico(v) and type(v) == "string" and v ~= ""
end
local function Booleano(v)
  return Publico(v) and type(v) == "boolean"
end
local function Consulta(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, v = pcall(fn, ...)
  if ok and Publico(v) then return v end
end
local function Faccion(nombre, rango, minimo, maximo, valor, cabecera, conRep, id)
  if not Texto(nombre) or not Booleano(cabecera) or (cabecera and (not Booleano(conRep) or conRep ~= true)) then return nil end
  local f = { nombre = nombre, rango = Entero(rango, 1, 8) and rango or nil,
    id = Entero(id, 1, 2147483647) and id or nil }
  if Numero(minimo) and Numero(maximo) and Numero(valor) and maximo >= minimo and valor >= minimo and valor <= maximo then
    f.min, f.max, f.valor = minimo, maximo, valor
  end
  return f
end
local function Moderno(d)
  if type(d) ~= "table" then return nil end
  return Faccion(d.name, d.reaction, d.currentReactionThreshold, d.nextReactionThreshold, d.currentStanding,
    d.isHeader, d.isHeaderWithRep, d.factionID)
end
local function Legado(fn, i)
  if type(fn) ~= "function" then return nil end
  local ok, nombre, _, rango, minimo, maximo, valor, _, _, cabecera, _, conRep, _, _, id = pcall(fn, i)
  if not ok then return nil end
  if Booleano(cabecera) and cabecera and Booleano(conRep) and not conRep then return nil, true end
  local f = Faccion(nombre, rango, minimo, maximo, valor, cabecera, conRep, id)
  return f, f ~= nil
end
local function InfoFaccion(i, moderna)
  if moderna then
    local d = Consulta(C_Reputation and C_Reputation.GetFactionDataByIndex, i)
    -- Una cabecera sin reputación es válida, no debe reinterpretarse con otro índice.
    if type(d) == "table" and Booleano(d.isHeader) and d.isHeader and Booleano(d.isHeaderWithRep) and not d.isHeaderWithRep then return nil, true end
    local f = Moderno(d)
    return f, f ~= nil
  end
  return Legado(GetFactionInfo, i)
end
local function LeerFuente(n, moderna)
  local lista, vistos, leidas = {}, {}, 0
  if not Entero(n, 0, 4096) then return lista, false end
  for i = 1, n do
    local f, ok = InfoFaccion(i, moderna)
    if ok then leidas = leidas + 1 end
    if f then
      local clave = f.id or f.nombre
      if not vistos[clave] then vistos[clave] = true; lista[#lista+1] = f end
    end
  end
  return lista, n == 0 or leidas > 0, leidas == n
end
local function LeerFacciones()
  local n = Consulta(C_Reputation and C_Reputation.GetNumFactions)
  if Entero(n, 0, 4096) and C_Reputation and type(C_Reputation.GetFactionDataByIndex) == "function" then
    local lista, ok, completa = LeerFuente(n, true)
    if ok then return lista, true, completa end
  end
  -- Cambiar de fuente completa, nunca mezclar índices de dos listas.
  return LeerFuente(Consulta(GetNumFactions), false)
end
local function FaccionPorID(id)
  if not Entero(id, 1, 2147483647) then return nil end
  local f = Moderno(Consulta(C_Reputation and C_Reputation.GetFactionDataByID, id))
  if f and f.id == id and f.rango then return f end
  local vieja = Legado(GetFactionInfoByID, id)
  if vieja and vieja.id == id and vieja.rango then return vieja end
  if f and f.id == id then return f end
end
-- 10.2.4: los grupos del juego (Alianza, Cártel Bonvapor, Otro…), en su mismo orden. Devuelve { { n, plegado, [i] = facción }, … }
-- o nil si el cliente no da cabeceras. Un grupo que tengas plegado en la ventana del juego no enseña sus facciones a los
-- addons: se usan las que se le conocen de otras veces (GuiaAventureroDB.repGrupos), leídas por su identificador.
local function LeerGrupos(lista)
  local moderna = C_Reputation and type(C_Reputation.GetFactionDataByIndex) == "function"
  local n = moderna and Consulta(C_Reputation.GetNumFactions) or nil
  if not Entero(n, 1, 4096) then moderna, n = false, Consulta(GetNumFactions) end
  if not Entero(n, 1, 4096) then return nil end
  local db = type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {}
  if type(db.repGrupos) ~= "table" then db.repGrupos = {} end
  local por = {}
  for _, f in ipairs(lista or {}) do por[f.id or f.nombre] = f end
  local grupos, actual, puesta = {}, nil, {}
  for i = 1, n do
    local nombre, cabecera, plegado, id
    if moderna then
      local d = Consulta(C_Reputation.GetFactionDataByIndex, i)
      if type(d) == "table" then nombre, cabecera, plegado, id = d.name, d.isHeader, d.isCollapsed, d.factionID end
    elseif type(GetFactionInfo) == "function" then
      local ok, a, _, _, _, _, _, _, _, h, col, _, _, _, fid = pcall(GetFactionInfo, i)
      if ok then nombre, cabecera, plegado, id = a, h, col, fid end
    end
    if Texto(nombre) then
      if Booleano(cabecera) and cabecera then
        actual = { n = nombre, plegado = Booleano(plegado) and plegado or false }
        grupos[#grupos + 1] = actual
      end
      local clave = Entero(id, 1, 2147483647) and id or nombre
      local f = por[clave] or por[nombre]
      if f and not puesta[f] then
        puesta[f] = true
        if not actual then actual = { n = nil }; grupos[1] = actual end
        actual[#actual + 1] = f
      end
    end
  end
  if #grupos == 0 or not grupos[1].n and #grupos == 1 then return nil end
  for _, g in ipairs(grupos) do
    if g.n then
      if #g > 0 and not g.plegado then
        local ids = {}
        for _, f in ipairs(g) do if f.id then ids[#ids + 1] = f.id end end
        db.repGrupos[g.n] = ids
      elseif g.plegado then
        for _, id in ipairs(type(db.repGrupos[g.n]) == "table" and db.repGrupos[g.n] or {}) do
          local f = not por[id] and FaccionPorID(id)
          if f then por[id] = f; g[#g + 1] = f; lista[#lista + 1] = f end
        end
      end
    end
  end
  return grupos
end
local function Progreso(f)
  if not f.rango or not f.min or not f.max or not f.valor then return nil end
  local total, actual = f.max - f.min, f.valor - f.min
  if not Numero(total) or not Numero(actual) then return nil end
  if total > 0 then return actual / total, actual, total end
  if f.rango == 8 and actual == 0 then return 1 end
end
GL.LeerReputaciones977 = LeerFacciones
GL.ReputacionPorID977 = FaccionPorID

-- Requisitos estructurados: no inferir reputaciones a partir de descripciones de objetos.
local IDS_REP = { ["Ventormenta"]=72, ["Forjaz"]=47, ["Gnomeregan"]=54, ["Darnassus"]=69,
  ["Orgrimmar"]=76, ["Trols Lanza Negra"]=530, ["Cima del Trueno"]=81, ["Entrañas"]=68,
  ["Stormwind"]=72, ["Ironforge"]=47, ["Darkspear Trolls"]=530, ["Thunder Bluff"]=81, ["Undercity"]=68,   -- con el cliente en inglés el catálogo llega traducido
  ["Nightclaw Druids"]=2758, ["Azeroth Commerce Authority"]=2586, ["Durotar Supply and Logistics"]=2587,
  ["Autoridad Comercial de Azeroth"]=2586, ["Suministros y Logística de Durotar"]=2587 }
local RANGOS_REP = { ["Odiado"]=1, ["Hostil"]=2, ["Adverso"]=3, ["Neutral"]=4, ["Amistoso"]=5,
  ["Honorable"]=6, ["Venerado"]=7, ["Reverenciado"]=7, ["Exaltado"]=8 }
-- { n, nivel } de un objeto → número de la facción y del rango, o nil
function GL.RequisitoReputacion103(rep)
  if type(rep) ~= "table" then return nil end
  return rep.id or IDS_REP[rep.n], RANGOS_REP[rep.nivel]
end
function GL.EstadoRequisitoReputacion977(rep)
  if type(rep) ~= "table" then return nil end
  local id = rep.id or IDS_REP[rep.n]
  local rango = RANGOS_REP[rep.nivel]
  if not Entero(id, 1, 2147483647) or not rango then return "desconocido" end
  local f = FaccionPorID(id)
  if not f or not f.rango then return "desconocido", id end
  return f.rango >= rango and "cumple" or "insuficiente", id
end
function GL.TextoEstadoReputacion977(estado)
  if estado == "cumple" then return L"Reputación requerida alcanzada." end
  if estado == "insuficiente" then return L"Reputación requerida aún no alcanzada." end
  if estado == "desconocido" then return L"Reputación actual sin confirmar." end
end

local function TextoProgreso(f)
  local _, actual, total = Progreso(f)
  if total and total > 0 then return tostring(actual) .. " / " .. tostring(total) end
  return ""
end
local LADOS = { [72]="A", [47]="A", [54]="A", [69]="A", [76]="H", [530]="H", [81]="H", [68]="H" }
local ZONAS = { [1429]="Bosque de Elwynn", [1426]="Dun Morogh", [1457]="Darnassus", [1454]="Orgrimmar", [1411]="Durotar", [1412]="Mulgore", [1420]="Claros de Tirisfal", [1451]="Silithus", [1422]="Tierras de la Peste del Oeste", [1448]="Frondavil" }
local function EstadoFaccion(ficha, id)
  local lado = ficha and ficha.lado or LADOS[id]
  if not lado then return nil end
  local actual = Consulta(UnitFactionGroup, "player")
  if actual ~= "Alliance" and actual ~= "Horde" then return "desconocido" end
  return actual == (lado == "A" and "Alliance" or "Horde") and "compatible" or "incompatible"
end
function GL.AvisoFaccion977(ficha, id)
  local estado = EstadoFaccion(ficha, id)
  if estado == "incompatible" then return L"Reputación de la facción contraria; comprueba las restricciones de acceso." end
  if estado == "desconocido" then return L"Facción del personaje sin confirmar." end
end
local function Destino(ficha, id)
  local d = ficha and not ficha.pendiente and ficha.d
  if type(d) ~= "table" or not Entero(d.m, 1, 2147483647) or not Numero(d.x) or not Numero(d.y) or d.x < 0 or d.x > 100 or d.y < 0 or d.y > 100 or (d.x == 0 and d.y == 0) or not Texto(d.n) then return nil end
  if GL.AvisoFaccion977(ficha, id) then return nil end
  local info = Consulta(C_Map and C_Map.GetMapInfo, d.m)
  local zona = type(info) == "table" and info.name or nil
  if not Texto(zona) then zona = d.z or (GL.LC or L)(ZONAS[d.m]) end
  if not Texto(zona) or not zona:find("%S") then return nil end
  return { m=d.m, x=d.x, y=d.y, n=d.n, z=zona }
end

local function Etiqueta(rango)
  if not Entero(rango, 1, 8) then return L"Reputación actual sin confirmar." end
  local t = _G["FACTION_STANDING_LABEL" .. rango]
  if GL.ingles == GL.clienteIngles and Texto(t) then return t end
  return L(RANGOS[rango]) or "?"
end

local function ColorRango(rango)
  if not Entero(rango, 1, 8) then return 0.5, 0.5, 0.5 end
  local c = FACTION_BAR_COLORS and FACTION_BAR_COLORS[rango]
  if type(c) == "table" and Numero(c.r) and Numero(c.g) and Numero(c.b) and c.r >= 0 and c.r <= 1 and c.g >= 0 and c.g <= 1 and c.b >= 0 and c.b <= 1 then return c.r, c.g, c.b end
  c = COLORES[rango] or COLORES[4]
  return c[1], c[2], c[3]
end

local function Hex(r, g, b)
  return string.format("|cff%02x%02x%02x", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255))
end

------------------------------------------------------------------------
-- Refrescar
------------------------------------------------------------------------
local function NombreFaccion(f)
  local ficha = FICHAS and f.id and FICHAS[f.id]
  if GL.ingles ~= GL.clienteIngles and ficha and Texto(ficha.n) then return ficha.n end
  return f.nombre
end

-- 10.1.1 (C16 U-04): «Llévame al intendente» mide al menos su texto (en inglés no cabía en 150 px), sin
-- pasar del ancho de la ficha menos sus márgenes. Mismo texto y misma traducción.
local function AjustarLlevarme()
  local b = ui.llevarme
  if not b then return end
  local fs = b.texto
  local f = fs and (fs.GetUnboundedStringWidth or fs.GetStringWidth)
  local ok, w = false, nil
  if f then ok, w = pcall(f, fs) end
  w = ok and tonumber(w) or 0
  if w ~= w or w < 0 or w == math.huge then w = 0 end
  local ancho = math.max(150, math.ceil(w) + 16)
  local maximo = ui.ficha and tonumber(ui.ficha:GetWidth()) or 0
  if maximo and maximo == maximo and maximo > 0 then ancho = math.min(ancho, math.max(150, math.floor(maximo - 24))) end
  b:SetWidth(ancho)
end
------------------------------------------------------------------------
-- 10.1.1 (C17 P-05, Alpha 9): misiones de la ruta que suben cada facción. Dato externo (E-06): QuestieDB para
-- Forever (commit 8599550, 21-12-2026), leído como datos en el orden de QuestieDB (crudos, heredadas, delta-base,
-- trazas de jugadores de Forever y correcciones de autor). Solo las 1 494 misiones de las 8 rutas principales:
-- 1 143 con reputación (1 094 de las trazas de Forever), 321 sin reputación y 30 sin dato. Valores base, sin
-- bonificaciones; incluye el reparto a otras facciones cuando la fuente lo trae. Sin comprobar en el juego.
-- repP05 = ";misión:facción,valor[,facción,valor...];". repP05Bando: valores distintos por bando (reemplazan a repP05).
-- Generado con scripts/a9/gen_p03_p05.py.
local repP05=";6:72,75;7:72,100;8:68,25;9:47,25,54,25,69,25,72,100,469,25;10:21,50,169,50,369,100,470,50,577,50,2827,50;11:72,100;12:47,25,54,25,69,25,72,100,469,25;13:47,25,54,25,69,25,72,100,469,25;15:72,100;18:72,100;19:47,37.5,54,37.5,69,37.5,72,150,469,37.5;20:47,25,54,25,69,25,72,100,469,25;21:72,100;22:47,25,54,25,69,25,72,100,469,25;25:67,25,68,25,76,100,81,25,530,25;32:21,75,67,150,68,150,76,150,81,150,169,75,369,150,470,75,530,150,577,75,2827,75;33:72,100;34:47,25,54,25,69,25,72,100,469,25;35:72,50;36:47,12.5,54,12.5,69,12.5,72,50,469,12.5;37:72,25;38:47,25,54,25,69,25,72,100,469,25;39:72,150;40:72,10;45:72,50;46:72,100;47:72,100;52:72,75;54:72,50;56:47,18.75,54,18.75,69,18.75,72,75,469,18.75;57:47,25,54,25,69,25,72,100,469,25;58:47,25,54,25,69,25,72,100,469,25;60:72,75;61:72,150;62:72,75;64:47,25,54,25,69,25,72,100,469,25;65:47,25,54,25,69,25,72,100,469,25;66:47,6.25,54,6.25,69,6.25,72,25,469,6.25;67:47,12.5,54,12.5,69,12.5,72,50,469,12.5;68:47,18.75,54,18.75,69,18.75,72,75,469,18.75;69:47,6.25,54,6.25,69,6.25,72,25,469,6.25;70:47,18.75,54,18.75,69,18.75,72,75,469,18.75;71:72,25;74:47,12.5,54,12.5,69,12.5,72,50,469,12.5;75:47,12.5,54,12.5,69,12.5,72,50,469,12.5;76:72,100;78:47,6.25,54,6.25,69,6.25,72,25,469,6.25;79:47,6.25,54,6.25,69,6.25,72,25,469,6.25;80:47,6.25,54,6.25,69,6.25,72,25,469,6.25;82:21,37,169,37,369,75,470,37,577,37,2827,37;83:72,100;84:72,25;85:72,25;86:72,75;87:72,150;88:72,100;89:47,25,54,25,69,25,72,100,469,25;91:47,25,54,25,69,25,72,100,469,25;92:47,25,54,25,69,25,72,100,469,25;95:47,12.5,54,12.5,69,12.5,72,50,469,12.5;97:47,6.25,54,6.25,69,6.25,72,25,469,6.25;98:47,50,54,50,69,50,72,200,469,50;101:47,37.5,54,37.5,69,37.5,72,150,469,37.5;102:47,25,54,25,69,25,72,100,469,25;106:72,25;107:72,25;110:21,5,169,5,369,10,470,5,577,5,2827,5;111:72,25;112:72,50;113:21,5,169,5,369,10,470,5,577,5,2827,5;114:72,150;115:47,37.5,54,37.5,69,37.5,72,150,469,37.5;125:47,18.75,54,18.75,69,18.75,72,75,469,18.75;127:47,18.75,54,18.75,69,18.75,72,75,469,18.75;128:47,25,54,25,69,25,72,100,469,25;132:47,12.5,54,12.5,69,12.5,72,50,469,12.5;135:47,12.5,54,12.5,69,12.5,72,50,469,12.5;150:47,25,54,25,69,25,72,100,469,25;151:47,25,54,25,69,25,72,100,469,25;153:47,25,54,25,69,25,72,100,469,25;162:21,75,47,150,54,150,69,150,72,150,169,75,369,150,469,150,470,75,577,75,2827,75;164:47,12.5,54,12.5,69,12.5,72,50,469,12.5;165:47,12.5,54,12.5,69,12.5,72,50,469,12.5;167:47,100,54,25,69,25,72,25,469,25;169:47,37.5,54,37.5,69,37.5,72,150,469,37.5;170:47,100,54,100;173:47,12.5,54,12.5,69,12.5,72,50,469,12.5;174:47,25,54,25,69,25,72,100,469,25;177:47,18.75,54,18.75,69,18.75,72,75,469,18.75;179:47,100,54,100;180:47,37.5,54,37.5,69,37.5,72,150,469,37.5;181:47,25,54,25,69,25,72,100,469,25;182:47,100,54,100;183:47,100,54,100;189:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;198:47,12.5,54,12.5,69,12.5,72,50,469,12.5;199:47,100,54,25,69,25,72,25,469,25;200:47,18.75,54,18.75,69,18.75,72,75,469,18.75;201:21,50,169,25,369,25,470,25,577,25,2827,25,87,-250;202:47,25,54,25,69,25,72,100,469,25;203:47,18.75,54,18.75,69,18.75,72,75,469,18.75;204:47,25,54,25,69,25,72,100,469,25;205:47,25,54,25,69,25,72,100,469,25;206:47,37.5,54,37.5,69,37.5,72,150,469,37.5;207:47,37.5,54,37.5,69,37.5,72,150,469,37.5;209:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;210:21,50,169,25,369,25,470,25,577,25,2827,25,87,-250;212:47,50,54,50,69,50,72,200,469,50;213:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;215:47,12.5,54,12.5,69,12.5,72,50,469,12.5;216:67,25,68,25,76,100,81,25,530,25;217:47,150,54,37.5,69,37.5,72,37.5,469,37.5;218:47,150,54,200;219:47,37.5,54,37.5,69,37.5,72,150,469,37.5;221:47,18.75,54,18.75,69,18.75,72,75,469,18.75;222:47,18.75,54,18.75,69,18.75,72,75,469,18.75;223:47,37.5,54,37.5,69,37.5,72,150,469,37.5;224:47,100,54,25,69,25,72,25,469,25;226:47,18.75,54,18.75,69,18.75,72,75,469,18.75;230:47,12.5,54,12.5,69,12.5,72,50,469,12.5;232:67,2.5,68,10,76,2.5,81,2.5,530,2.5;233:47,75,54,75;234:47,75,54,75;237:47,100,54,25,69,25,72,25,469,25;238:67,2.5,68,10,76,2.5,81,2.5,530,2.5;239:72,25;243:67,12.5,68,50,76,12.5,81,12.5,530,12.5;244:47,6.25,54,6.25,69,6.25,72,25,469,6.25;245:47,18.75,54,18.75,69,18.75,72,75,469,18.75;246:47,18.75,54,18.75,69,18.75,72,75,469,18.75;248:47,18.75,54,18.75,69,18.75,72,75,469,18.75;250:47,50,54,12.5,69,12.5,72,12.5,469,12.5;253:47,200,54,200,69,200,72,200,469,200;256:47,100,54,25,69,25,72,25,469,25;262:47,6.25,54,6.25,69,6.25,72,25,469,6.25;263:47,100,54,25,69,25,72,25,469,25;267:47,100,54,25,69,25,72,25,469,25;268:47,6.25,54,6.25,69,6.25,72,25,469,6.25;269:47,6.25,54,6.25,69,6.25,72,25,469,6.25;270:47,12.5,54,12.5,69,12.5,72,50,469,12.5;279:47,25,54,25,69,25,72,100,469,25;281:47,6.25,54,6.25,69,6.25,72,25,469,6.25;282:47,75,54,75;284:47,6.25,54,6.25,69,6.25,72,25,469,6.25;285:47,12.5,54,12.5,69,12.5,72,50,469,12.5;286:47,18.75,54,18.75,69,18.75,72,75,469,18.75;287:47,75,54,75;289:47,18.75,54,18.75,69,18.75,72,75,469,18.75;290:47,12.5,54,12.5,69,12.5,72,50,469,12.5;291:47,50,54,50;292:47,12.5,54,12.5,69,12.5,72,50,469,12.5;293:47,25,54,25,69,25,72,100,469,25;294:47,100,54,25,69,25,72,25,469,25;295:47,100,54,25,69,25,72,25,469,25;296:47,150,54,37.5,69,37.5,72,37.5,469,37.5;297:47,100,54,25,69,25,72,25,469,25;298:47,25,54,6.25,69,6.25,72,6.25,469,6.25;299:47,100,54,25,69,25,72,25,469,25;304:47,150,54,37.5,69,37.5,72,37.5,469,37.5;305:47,50,54,12.5,69,12.5,72,12.5,469,12.5;306:47,25,54,6.25,69,6.25,72,6.25,469,6.25;307:47,150,54,37.5,69,37.5,72,37.5,469,37.5;313:47,100,54,100;315:47,100,54,100;317:47,150,54,150;321:47,6.25,54,6.25,69,6.25,72,25,469,6.25;322:47,50,54,12.5,69,12.5,72,12.5,469,12.5;323:47,25,54,25,69,25,72,100,469,25;324:47,75,54,18.75,69,18.75,72,18.75,469,18.75;325:47,6.25,54,6.25,69,6.25,72,25,469,6.25;328:47,12.5,54,12.5,69,12.5,72,50,469,12.5;329:47,12.5,54,12.5,69,12.5,72,50,469,12.5;331:47,25,54,25,69,25,72,100,469,25;343:47,2.5,54,2.5,69,2.5,72,10,469,2.5;344:47,6.25,54,6.25,69,6.25,72,25,469,6.25;345:47,6.25,54,6.25,69,6.25,72,25,469,6.25;347:47,12.5,54,12.5,69,12.5,72,50,469,12.5;348:21,200,169,100,369,100,470,100,577,100,2827,100,87,-1000;354:68,100;355:68,10;356:68,75;358:68,100;359:68,25;360:68,50;362:68,50;363:68,50;364:68,100;365:68,100;367:68,100;368:68,100;369:68,25;370:68,100;371:68,100;374:68,100;375:68,100;376:68,100;377:47,25,54,25,69,25,72,100,469,25;379:21,37,67,18.75,68,75,76,18.75,81,18.75,169,37,369,75,470,37,530,18.75,577,37,2827,37;380:68,100;381:68,100;382:68,200;383:68,75;384:47,100,54,100;385:47,100,54,25,69,25,72,25,469,25;386:47,25,54,25,69,25,72,100,469,25;388:47,37.5,54,37.5,69,37.5,72,150,469,37.5;398:68,100;404:68,75;405:68,25;407:68,25;412:47,100,54,100;416:47,100,54,25,69,25,72,25,469,25;417:47,75,54,75;418:47,100,54,25,69,25,72,25,469,25;419:47,50,54,50;420:47,75,54,75;425:67,18.75,68,75,76,18.75,81,18.75,530,18.75;426:68,150;427:68,100;428:67,6.25,68,25,76,6.25,81,6.25,530,6.25;429:67,12.5,68,50,76,12.5,81,12.5,530,12.5;430:67,18.75,68,75,76,18.75,81,18.75,530,18.75;432:47,75,54,75;433:47,75,54,75;435:67,25,68,100,76,25,81,25,530,25;436:47,25,54,6.25,69,6.25,72,6.25,469,6.25;445:68,75;447:67,25,68,100,76,25,81,25,530,25;449:67,12.5,68,50,76,12.5,81,12.5,530,12.5;453:47,12.5,54,12.5,69,12.5,72,50,469,12.5;455:47,75,54,18.75,69,18.75,72,18.75,469,18.75;456:69,100;457:69,100;458:69,50;459:69,100;464:47,100,54,25,69,25,72,25,469,25;465:47,75,54,18.75,69,18.75,72,18.75,469,18.75;468:47,25;469:47,12.5,54,12.5,69,12.5,72,50,469,12.5;470:47,150,54,37.5,69,37.5,72,37.5,469,37.5;471:47,25,54,25,69,25,72,100,469,25;472:47,50,54,12.5,69,12.5,72,12.5,469,12.5;473:47,25;474:47,100,54,25,69,25,72,25,469,25;475:69,50;476:69,100;483:69,100;484:47,25,54,25,69,25,72,100,469,25;487:69,100;489:69,200;492:68,100;496:67,6.25,68,25,76,6.25,81,6.25,530,6.25;498:67,37.5,68,37.5,76,150,81,37.5,530,37.5;499:67,25,68,100,76,25,81,25,530,25;500:47,25,54,25,69,25,72,100,469,25;501:67,25,68,100,76,25,81,25,530,25;502:67,18.75,68,75,76,18.75,81,18.75,530,18.75;503:67,25,68,25,76,100,81,25,530,25;505:47,18.75,54,18.75,69,18.75,72,75,469,18.75;506:67,18.75,68,18.75,76,75,81,18.75,530,18.75;509:67,25,68,100,76,25,81,25,530,25;510:47,12.5,54,12.5,69,12.5,72,50,469,12.5;511:47,12.5,54,12.5,69,12.5,72,50,469,12.5;512:47,25,54,25,69,25,72,100,469,25;513:67,12.5,68,50,76,12.5,81,12.5,530,12.5;514:47,50,54,12.5,69,12.5,72,12.5,469,12.5;515:67,37.5,68,150,76,37.5,81,37.5,530,37.5;517:67,12.5,68,50,76,12.5,81,12.5,530,12.5;524:67,50,68,200,76,50,81,50,530,50;525:47,12.5,54,12.5,69,12.5,72,50,469,12.5;526:47,75,54,18.75,69,18.75,72,18.75,469,18.75;527:67,25,68,100,76,25,81,25,530,25;528:67,25,68,100,76,25,81,25,530,25;529:67,25,68,100,76,25,81,25,530,25;532:67,25,68,100,76,25,81,25,530,25;533:67,25,68,25,76,100,81,25,530,25;537:47,25,54,25,69,25,72,100,469,25;539:67,25,68,100,76,25,81,25,530,25;543:47,50,54,50,69,50,72,200,469,50;544:67,37.5,68,150,76,37.5,81,37.5,530,37.5;545:67,18.75,68,75,76,18.75,81,18.75,530,18.75;546:67,37.5,68,150,76,37.5,81,37.5,530,37.5;547:67,37.5,68,150,76,37.5,81,37.5,530,37.5;549:67,25,68,100,76,25,81,25,530,25;552:67,25,68,100,76,25,81,25,530,25;553:67,37.5,68,150,76,37.5,81,37.5,530,37.5;555:47,25,54,25,69,25,72,100,469,25;556:67,25,68,100,76,25,81,25,530,25;557:67,25,68,100,76,25,81,25,530,25;564:47,25,54,25,69,25,72,100,469,25;565:47,25,54,25,69,25,72,100,469,25;567:67,25,68,100,76,25,81,25,530,25;568:67,25,68,25,76,100,81,25,530,25;569:67,25,68,25,76,100,81,25,530,25;570:67,25,68,25,76,100,81,25,530,25;574:47,25,54,25,69,25,72,100,469,25;575:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;576:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;577:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;578:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;581:67,25,68,25,76,25,81,25,530,100;582:67,25,68,25,76,25,81,25,530,100;584:67,25,68,25,76,25,81,25,530,100;586:67,25,68,25,76,25,81,25,530,100;587:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;590:68,50;595:21,75,169,37,369,37,470,37,577,37,2827,37,87,-375;596:67,25,68,25,76,25,81,25,530,100;597:21,75,169,37,369,37,470,37,577,37,2827,37,87,-375;598:67,25,68,25,76,25,81,25,530,100;599:21,25,169,12,369,12,470,12,577,12,2827,12,87,-125;601:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;602:47,12.5,54,12.5,69,12.5,72,50,469,12.5;603:21,50,169,25,369,25,470,25,577,25,2827,25,87,-250;604:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;605:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;606:21,25,169,12,369,12,470,12,577,12,2827,12,87,-125;607:21,75,169,37,369,37,470,37,577,37,2827,37,87,-375;608:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;609:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;610:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;611:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;613:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;617:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;621:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;622:47,25,54,25,69,25,72,100,469,25;623:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;627:21,75,169,37,369,37,470,37,577,37,2827,37,87,-375;628:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;629:67,25,68,25,76,25,81,25,530,100;631:47,100,54,25,69,25,72,25,469,25;632:47,100,54,25,69,25,72,25,469,25;638:67,6.25,68,6.25,76,6.25,81,6.25,530,25;639:67,25,68,25,76,25,81,25,530,100;640:67,25,68,25,76,100,81,25,530,25;641:67,6.25,68,6.25,76,6.25,81,6.25,530,25;643:67,25,68,25,76,25,81,25,530,100;644:67,25,68,25,76,25,81,25,530,100;645:67,6.25,68,6.25,76,6.25,81,6.25,530,25;646:67,37.5,68,37.5,76,37.5,81,37.5,530,150;647:47,150,54,37.5,69,37.5,72,37.5,469,37.5;655:67,6.25,68,6.25,76,25,81,6.25,530,6.25;658:47,25,54,25,69,25,72,100,469,25;659:47,12.5,54,12.5,69,12.5,72,50,469,12.5;662:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;663:21,25,169,12,369,12,470,12,577,12,2827,12,87,-125;664:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;665:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;666:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;667:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;668:21,50,169,25,369,25,470,25,577,25,2827,25,87,-250;669:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;670:21,100,169,50,369,50,470,50,577,50,2827,50,87,-500;671:67,25,68,25,76,25,81,25,530,100;672:67,25,68,25,76,100,81,25,530,25;673:67,25,68,25,76,25,81,25,530,100;674:76,25;675:76,25;676:67,25,68,25,76,25,81,25,530,100;677:67,25,68,25,76,100,81,25,530,25;678:67,25,68,25,76,100,81,25,530,25;680:67,37.5,68,37.5,76,150,81,37.5,530,37.5;681:47,25,54,25,69,25,72,100,469,25;682:47,37.5,54,37.5,69,37.5,72,150,469,37.5;684:47,37.5,54,37.5,69,37.5,72,150,469,37.5;685:47,37.5,54,37.5,69,37.5,72,150,469,37.5;690:47,75,54,18.75,69,18.75,72,18.75,469,18.75;691:47,37.5,54,37.5,69,37.5,72,150,469,37.5;693:47,100,54,25,69,25,72,25,469,25;694:47,25,54,25,69,25,72,100,469,25;698:67,25,68,25,76,100,81,25,530,25;699:67,25,68,25,76,100,81,25,530,25;701:67,25,68,25,76,100,81,25,530,25;702:67,6.25,68,6.25,76,25,81,6.25,530,6.25;703:21,75,169,37,369,37,470,37,577,37,2827,37,87,-375;705:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;706:47,100,54,25,69,25,72,25,469,25;707:47,25,54,6.25,69,6.25,72,6.25,469,6.25;718:47,75,54,18.75,69,18.75,72,18.75,469,18.75;719:47,100,54,25,69,25,72,25,469,25;720:47,50,54,12.5,69,12.5,72,12.5,469,12.5;721:47,100,54,25,69,25,72,25,469,25;722:47,100,54,25,69,25,72,25,469,25;723:47,75,54,18.75,69,18.75,72,18.75,469,18.75;724:47,100,54,25,69,25,72,25,469,25;725:47,50,54,12.5,69,12.5,72,12.5,469,12.5;726:47,75,54,18.75,69,18.75,72,18.75,469,18.75;729:47,75,54,18.75,69,18.75,72,18.75,469,18.75;731:47,150,54,37.5,69,37.5,72,37.5,469,37.5;732:47,25,54,25,69,25,72,100,469,25;733:47,100,54,25,69,25,72,25,469,25;738:47,50,54,12.5,69,12.5,72,12.5,469,12.5;739:47,100,54,25,69,25,72,25,469,25;741:47,75,54,18.75,69,18.75,72,18.75,469,18.75;743:81,100;744:67,25,68,25,76,25,81,100,530,25;745:81,100;746:81,100;747:81,100;748:81,100;749:81,75;750:81,100;751:81,75;752:81,50;753:81,100;754:81,100;755:81,100;756:81,100;757:81,150;758:81,100;759:81,100;760:81,150;761:81,150;762:47,150,54,37.5,69,37.5,72,37.5,469,37.5;763:81,75;764:81,75;765:81,100;766:81,100;767:81,25;771:81,100;772:81,75;773:81,100;775:81,50;780:81,150;782:67,25,68,25,76,100,81,25,530,25;783:72,50;784:76,100,530,100;786:76,100,530,100;788:76,100,530,100;789:76,100,530,100;790:76,100,530,100;791:76,100,530,100;793:67,37.5,68,37.5,76,150,81,37.5,530,37.5;804:76,25,530,25;806:76,100,530,100;808:76,100,530,100;809:76,50,530,50;815:76,100,530,100;816:76,100,530,100;817:76,100,530,100;818:76,100,530,100;823:76,50,530,50;825:76,100,530,100;827:76,100,530,100;828:76,10,530,10;829:76,50,530,50;833:81,75;834:76,100,530,100,470,100;835:76,100,530,100,470,100;837:76,75,530,75;840:76,50,530,50;842:76,100,530,100;843:67,25,68,25,76,25,81,100,530,25;844:67,25,68,25,76,100,81,25,530,25;845:67,25,68,25,76,100,81,25,530,25;846:67,25,68,25,76,25,81,100,530,25;847:67,25,68,25,76,100,81,25,530,25;848:67,25,68,100,76,25,81,25,530,25;849:67,25,68,25,76,25,81,100,530,25;850:67,18.75,68,18.75,76,75,81,18.75,530,18.75;851:67,18.75,68,18.75,76,75,81,18.75,530,18.75;852:67,18.75,68,18.75,76,75,81,18.75,530,18.75;855:67,37.5,68,37.5,76,150,81,37.5,530,37.5;858:21,50,169,50,369,50,470,100,577,50,2827,50;860:67,2.5,68,2.5,76,2.5,81,10,530,2.5;861:81,100;863:21,75,169,75,369,75,470,150,577,75,2827,75;865:470,100;867:67,25,68,25,76,100,81,25,530,25;868:67,25,68,25,76,25,81,25,530,100;869:67,25,68,25,76,100,81,25,530,25;870:67,18.75,68,18.75,76,18.75,81,75,530,18.75;871:67,25,68,25,76,100,81,25,530,25;872:67,25,68,25,76,100,81,25,530,25;873:67,37.5,68,37.5,76,37.5,81,150,530,37.5;874:67,6.25,68,6.25,76,6.25,81,25,530,6.25;875:67,25,68,25,76,100,81,25,530,25;876:67,37.5,68,37.5,76,150,81,37.5,530,37.5;877:67,25,68,25,76,25,81,100,530,25;878:67,25,68,25,76,100,81,25,530,25;879:67,18.75,68,18.75,76,75,81,18.75,530,18.75;880:67,25,68,25,76,25,81,100,530,25;881:67,37.5,68,37.5,76,150,81,37.5,530,37.5;882:67,37.5,68,37.5,76,37.5,81,150,530,37.5;886:67,2.5,68,2.5,76,2.5,81,10,530,2.5;887:21,50,169,50,369,50,470,100,577,50,2827,50;888:21,75,169,75,369,75,470,150,577,75,2827,75;890:21,25,169,25,369,25,470,50,577,25,2827,25;891:21,50,67,50,68,50,76,50,81,50,169,50,369,50,470,100,530,50,577,50,2827,50;892:21,25,169,25,369,25,470,50,577,25,2827,25;893:67,25,68,25,76,100,81,25,530,25;894:21,50,169,50,369,50,470,100,577,50,2827,50;895:21,75,169,75,369,75,470,150,577,75,2827,75;896:21,75,169,75,369,75,470,150,577,75,2827,75;898:21,75,169,75,369,75,470,150,577,75,2827,75;899:67,37.5,68,37.5,76,150,81,37.5,530,37.5;900:21,25,169,25,369,25,470,50,577,25,2827,25;901:21,50,169,50,369,50,470,100,577,50,2827,50;902:21,75,169,75,369,75,470,150,577,75,2827,75;903:67,25,68,25,76,100,81,25,530,25;905:67,25,68,25,76,100,81,25,530,25;906:67,50,68,50,76,200,81,50,530,50;907:67,37.5,68,37.5,76,37.5,81,150,530,37.5;913:67,37.5,68,37.5,76,37.5,81,150,530,37.5;916:69,100;917:69,150;918:69,100;919:69,150;920:69,10;921:69,75;922:69,50;923:47,37.5,54,37.5,69,150,72,37.5,469,37.5;924:67,37.5,68,37.5,76,150,81,37.5,530,37.5;928:69,50;929:69,100;930:69,100;931:69,100;932:69,100;933:69,100;935:69,150;936:67,2.5,68,2.5,76,2.5,81,10,530,2.5;937:69,50;938:69,100;940:69,50;944:47,12.5,54,12.5,69,50,72,12.5,469,12.5;947:47,25,54,25,69,100,72,25,469,25;948:47,12.5,54,12.5,69,50,72,12.5,469,12.5;949:47,25,54,25,69,100,72,25,469,25;950:47,18.75,54,18.75,69,75,72,18.75,469,18.75;953:47,25,54,25,69,100,72,25,469,25;954:47,18.75,54,18.75,69,75,72,18.75,469,18.75;955:47,25,54,25,69,100,72,25,469,25;956:47,25,54,25,69,100,72,25,469,25;957:47,18.75,54,18.75,69,75,72,18.75,469,18.75;958:47,25,54,25,69,100,72,25,469,25;959:470,100;963:47,18.75,54,18.75,69,75,72,18.75,469,18.75;965:47,12.5,54,12.5,69,50,72,12.5,469,12.5;966:47,25,54,25,69,100,72,25,469,25;971:47,50,54,12.5,69,12.5,72,12.5,469,12.5;977:21,37,169,37,369,37,470,37,577,75,2827,37;978:47,25,54,25,69,100,72,25,469,25;979:47,12.5,54,12.5,69,50,72,12.5,469,12.5;982:47,25,54,25,69,100,72,25,469,25;983:47,25,54,100,69,25,72,25,469,25;984:47,18.75,54,18.75,69,75,72,18.75,469,18.75;985:47,25,54,25,69,100,72,25,469,25;992:21,37,169,37,369,75,470,37,577,37,2827,37;997:69,50;1000:67,2.5,68,2.5,76,2.5,81,10,530,2.5;1001:47,37.5,54,150,69,37.5,72,37.5,469,37.5;1002:47,25,54,100,69,25,72,25,469,25;1003:47,25,54,100,69,25,72,25,469,25;1010:47,12.5,54,12.5,69,50,72,12.5,469,12.5;1011:47,25,54,25,69,100,72,25,469,25;1012:47,37.5,54,37.5,69,150,72,37.5,469,37.5;1013:67,25,68,100,76,25,81,25,530,25;1014:67,50,68,200,76,50,81,50,530,50;1020:47,37.5,54,37.5,69,150,72,37.5,469,37.5;1021:69,100;1022:47,25,54,25,69,100,72,25,469,25;1031:69,100;1032:69,100;1033:47,25,54,25,69,100,72,25,469,25;1034:47,25,54,25,69,100,72,25,469,25;1035:47,37.5,54,37.5,69,150,72,37.5,469,37.5;1050:47,150,54,37.5,69,37.5,72,37.5,469,37.5;1054:47,25,54,25,69,100,72,25,469,25;1058:67,25,68,25,76,25,81,25,530,100;1060:67,25,68,25,76,25,81,25,530,100;1062:67,25,68,25,76,100,81,25,530,25;1068:67,25,68,25,76,100,81,25,530,25;1069:21,75,169,75,369,75,470,150,577,75,2827,75;1078:54,100,72,100;1090:21,75,169,75,369,75,470,150,577,75,2827,75;1092:21,37,169,37,369,37,470,75,577,37,2827,37;1093:21,50,169,50,369,50,470,100,577,50,2827,50;1094:21,25,169,25,369,25,470,50,577,25,2827,25;1095:21,25,169,25,369,25,470,50,577,25,2827,25;1096:21,50,169,50,369,50,470,100,577,50,2827,50;1102:67,50,68,50,76,50,81,200,530,50;1109:67,37.5,68,150,76,37.5,81,37.5,530,37.5;1113:67,37.5,68,150,76,37.5,81,37.5,530,37.5;1123:609,25;1124:609,50;1125:609,100;1126:609,100;1131:67,25,68,25,76,25,81,100,530,25;1136:67,50,68,50,76,50,81,200,530,50;1138:47,100,54,25,69,25,72,25,469,25;1139:47,200,54,50,69,50,72,50,469,50;1141:47,100,54,25,69,25,72,25,469,25;1145:67,12.5,68,12.5,76,50,81,12.5,530,12.5;1146:67,18.75,68,18.75,76,75,81,18.75,530,18.75;1147:67,25,68,25,76,100,81,25,530,25;1149:67,12.5,68,12.5,76,12.5,81,50,530,12.5;1150:67,25,68,25,76,25,81,100,530,25;1151:67,37.5,68,37.5,76,37.5,81,150,530,37.5;1152:67,12.5,68,12.5,76,12.5,81,50,530,12.5;1153:67,25,68,25,76,100,81,25,530,25;1154:67,18.75,68,18.75,76,18.75,81,75,530,18.75;1159:67,12.5,68,50,76,12.5,81,12.5,530,12.5;1160:67,18.75,68,75,76,18.75,81,18.75,530,18.75;1164:67,25,68,100,76,25,81,25,530,25;1176:470,100;1178:21,12,169,12,369,12,470,25,577,12,2827,12;1179:47,25,54,100,69,25,72,25,469,25;1185:609,50;1190:21,25,169,25,369,25,470,50,577,25,2827,25;1194:21,25,169,25,369,25,470,50,577,25,2827,25;1195:67,37.5,68,37.5,76,37.5,81,150,530,37.5;1196:67,6.25,68,6.25,76,6.25,81,25,530,6.25;1197:67,25,68,25,76,25,81,100,530,25;1199:69,150,529,150;1201:67,25,68,25,76,100,81,25,530,25;1202:67,25,68,25,76,100,81,25,530,25;1204:47,25,54,25,69,25,72,100,469,25;1205:67,25,68,25,76,25,81,100,530,25;1219:47,6.25,54,6.25,69,6.25,72,25,469,6.25;1220:47,25,54,25,69,25,72,100,469,25;1221:21,75,169,75,369,75,470,150,577,75,2827,75;1238:67,18.75,68,18.75,76,75,81,18.75,530,18.75;1239:67,18.75,68,18.75,76,75,81,18.75,530,18.75;1240:67,25,68,25,76,25,81,25,530,100;1248:47,6.25,54,6.25,69,6.25,72,25,469,6.25;1249:47,12.5,54,12.5,69,12.5,72,50,469,12.5;1258:47,25,54,25,69,25,72,100,469,25;1260:47,6.25,54,6.25,69,6.25,72,25,469,6.25;1261:67,25,68,25,76,100,81,25,530,25;1262:67,25,68,25,76,100,81,25,530,25;1264:47,12.5,54,12.5,69,12.5,72,50,469,12.5;1270:21,50,169,50,369,50,470,100,577,50,2827,50;1339:47,50,54,12.5,69,12.5,72,12.5,469,12.5;1360:47,100,54,25,69,25,72,25,469,25;1361:67,6.25,68,6.25,76,25,81,6.25,530,6.25;1363:47,6.25,54,6.25,69,6.25,72,25,469,6.25;1364:47,25,54,25,69,25,72,100,469,25;1365:67,37.5,68,37.5,76,150,81,37.5,530,37.5;1366:67,37.5,68,37.5,76,150,81,37.5,530,37.5;1367:93,250,92,-1250;1368:92,250,93,-1250;1382:92,250,93,-1250;1385:93,250,92,-1250;1387:47,37.5,54,37.5,69,37.5,72,150,469,37.5;1393:469,50,67,50;1394:67,200,68,200,76,200,81,200,530,200;1396:47,25,54,25,69,25,72,100,469,25;1398:47,25,54,25,69,25,72,100,469,25;1418:67,12.5,68,12.5,76,50,81,12.5,530,12.5;1419:67,25,68,25,76,100,81,25,530,25;1420:67,18.75,68,18.75,76,75,81,18.75,530,18.75;1421:47,25,54,25,69,25,72,100,469,25;1424:67,37.5,68,37.5,76,150,81,37.5,530,37.5;1425:47,18.75,54,18.75,69,18.75,72,75,469,18.75;1430:67,25,68,25,76,100,81,25,530,25;1431:67,6.25,68,6.25,76,25,81,6.25,530,6.25;1432:67,12.5,68,12.5,76,50,81,12.5,530,12.5;1434:67,25,68,100,76,25,81,25,530,25;1435:67,25,68,100,76,25,81,25,530,25;1436:67,25,68,25,76,100,81,25,530,25;1437:47,18.75,54,18.75,69,75,72,18.75,469,18.75;1438:47,25,54,25,69,100,72,25,469,25;1439:47,25,54,25,69,100,72,25,469,25;1440:47,37.5,54,37.5,69,150,72,37.5,469,37.5;1444:67,37.5,68,37.5,76,150,81,37.5,530,37.5;1445:67,37.5,68,37.5,76,150,81,37.5,530,37.5;1447:47,12.5,54,12.5,69,12.5,72,50,469,12.5;1448:47,100,54,25,69,25,72,25,469,25;1452:471,100;1453:47,50,54,12.5,69,12.5,72,12.5,469,12.5;1454:47,100,54,25,69,25,72,25,469,25;1455:47,50,54,12.5,69,12.5,72,12.5,469,12.5;1456:47,100,54,25,69,25,72,25,469,25;1458:47,100,54,25,69,25,72,25,469,25;1459:47,100,54,25,69,25,72,25,469,25;1465:47,18.75,54,18.75,69,75,72,18.75,469,18.75;1466:47,100,54,25,69,25,72,25,469,25;1467:47,100,54,25,69,25,72,25,469,25;1469:47,75,54,18.75,69,18.75,72,18.75,469,18.75;1475:47,200,54,50,69,50,72,50,469,50;1477:47,6.25,54,6.25,69,6.25,72,25,469,6.25;1491:21,50,169,50,369,50,470,100,577,50,2827,50;1656:81,25;1690:21,50,169,50,369,100,470,50,577,50,2827,50;1691:21,50,169,50,369,100,470,50,577,50,2827,50;1707:21,37,169,37,369,75,470,37,577,37,2827,37;2038:47,25,54,100,69,25,72,25,469,25;2040:47,25,54,125,69,25,72,100,469,25;2098:47,100,54,25,69,25,72,25,469,25;2118:47,25,54,25,69,100,72,25,469,25;2138:47,25,54,25,69,100,72,25,469,25;2139:47,25,54,25,69,100,72,25,469,25;2158:72,25;2159:69,25;2160:47,25,54,25;2161:76,25,530,25;2202:67,25,68,25,76,25,81,25,530,100;2258:67,25,68,25,76,25,81,25,530,100;2283:67,18.75,68,18.75,76,75,81,18.75,530,18.75;2342:67,25,68,100,76,25,81,25,530,25;2399:69,10;2418:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;2438:69,75;2459:69,150;2498:69,10;2499:69,150;2519:69,10;2541:69,100;2561:69,150;2605:21,50,169,50,369,100,470,50,577,50,2827,50;2641:21,50,169,50,369,100,470,50,577,50,2827,50;2661:21,12,169,12,369,25,470,12,577,12,2827,12;2742:67,25,68,25,76,25,81,25,530,100;2768:21,100,169,100,369,200,470,100,577,100,2827,100;2781:21,75,169,75,369,150,470,75,577,75,2827,75;2782:67,12.5,68,50,76,12.5,81,12.5,530,12.5;2821:47,25,54,25,69,100,72,25,469,25;2822:67,25,68,25,76,25,81,100,530,25;2841:67,25,68,25,76,100,81,25,530,25;2862:67,18.75,68,18.75,76,18.75,81,75,530,18.75;2863:67,18.75,68,18.75,76,18.75,81,75,530,18.75;2864:21,12,169,12,369,25,470,12,577,12,2827,12;2865:21,50,169,50,369,100,470,50,577,50,2827,50;2866:47,18.75,54,18.75,69,75,72,18.75,469,18.75;2867:47,12.5,54,12.5,69,50,72,12.5,469,12.5;2869:47,18.75,54,18.75,69,75,72,18.75,469,18.75;2870:47,18.75,54,18.75,69,75,72,18.75,469,18.75;2871:47,25,54,25,69,100,72,25,469,25;2875:21,50,169,50,369,100,470,50,577,50,2827,50;2877:471,100;2879:47,25,54,25,69,100,72,25,469,25;2880:471,100;2902:67,12.5,68,12.5,76,12.5,81,50,530,12.5;2903:67,25,68,25,76,25,81,100,530,25;2922:47,37.5,54,150,69,37.5,72,37.5,469,37.5;2923:47,6.25,54,25,69,6.25,72,6.25,469,6.25;2924:47,37.5,54,150,69,37.5,72,37.5,469,37.5;2927:47,2.5,54,10,69,2.5,72,2.5,469,2.5;2928:47,25,54,125,69,25,72,100,469,25;2930:47,50,54,200,69,50,72,50,469,50;2939:47,6.25,54,6.25,69,25,72,6.25,469,6.25;2940:47,6.25,54,6.25,69,25,72,6.25,469,6.25;2942:47,25,54,25,69,100,72,25,469,25;2943:47,18.75,54,18.75,69,75,72,18.75,469,18.75;2944:47,25,54,25,69,100,72,25,469,25;2969:47,18.75,54,18.75,69,75,72,18.75,469,18.75;2970:47,18.75,54,18.75,69,75,72,18.75,469,18.75;2972:47,37.5,54,37.5,69,150,72,37.5,469,37.5;2973:76,100;2974:76,100;2975:67,18.75,68,18.75,76,75,81,18.75,530,18.75;2976:76,150;2980:67,25,68,25,76,100,81,25,530,25;2981:67,6.25,68,6.25,76,25,81,6.25,530,6.25;2982:47,25,54,25,69,100,72,25,469,25;2987:67,25,68,25,76,100,81,25,530,25;2988:471,100;2989:471,100;2990:47,50,54,12.5,69,12.5,72,12.5,469,12.5;2991:47,150,54,37.5,69,37.5,72,37.5,469,37.5;2992:47,25,54,6.25,69,6.25,72,6.25,469,6.25;2993:471,50;2994:471,200;3062:67,37.5,68,37.5,76,37.5,81,150,530,37.5;3063:67,18.75,68,18.75,76,18.75,81,75,530,18.75;3121:67,12.5,68,12.5,76,50,81,12.5,530,12.5;3122:67,6.25,68,6.25,76,6.25,81,6.25,530,25;3123:67,25,68,25,76,25,81,25,530,100;3124:67,25,68,25,76,25,81,25,530,100;3125:67,25,68,25,76,25,81,25,530,100;3126:67,25,68,25,76,25,81,25,530,100;3127:67,25,68,25,76,25,81,25,530,100;3128:67,25,68,25,76,25,81,25,530,100;3129:67,25,68,25,76,25,81,25,530,100;3130:47,6.25,54,6.25,69,25,72,6.25,469,6.25;3161:21,50,169,50,369,100,470,50,577,50,2827,50;3221:67,2.5,68,10,76,2.5,81,2.5,530,2.5;3261:67,2.5,68,2.5,76,2.5,81,10,530,2.5;3281:67,25,68,25,76,100,81,25,530,25;3341:67,37.5,68,150,76,37.5,81,37.5,530,37.5;3361:47,100,54,100;3362:21,50,169,50,369,100,470,50,577,50,2827,50;3364:47,50,54,50;3365:47,100,54,100;3367:47,100,54,25,69,25,72,25,469,25;3368:47,100,54,25,69,25,72,25,469,25;3371:47,100,54,25,69,25,72,25,469,25;3372:47,100,54,25,69,25,72,25,469,25;3376:81,200;3378:47,37.5,54,37.5,69,150,72,37.5,469,37.5;3504:76,50;3505:67,25,68,25,76,100,81,25,530,25;3519:69,25;3521:69,100;3522:69,150;3524:47,18.75,54,18.75,69,75,72,18.75,469,18.75;3566:47,200,54,50,69,50,72,50,469,50;3601:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;3661:47,25,54,25,69,100,72,25,469,25;3701:47,100,54,25,69,25,72,25,469,25;3702:47,10,54,2.5,69,2.5,72,2.5,469,2.5;3741:72,100;3761:67,25,68,25,76,25,81,100,530,25;3763:47,2.5,54,2.5,69,10,72,2.5,469,2.5;3764:47,25,54,25,69,100,72,25,469,25;3781:47,2.5,54,2.5,69,10,72,2.5,469,2.5;3782:67,2.5,68,2.5,76,2.5,81,10,530,2.5;3783:21,37,169,37,369,37,470,37,577,75,2827,37;3785:47,25,54,25,69,100,72,25,469,25;3786:67,25,68,25,76,25,81,100,530,25;3787:47,6.25,54,6.25,69,25,72,6.25,469,6.25;3791:47,25,54,25,69,100,72,25,469,25;3821:67,25,68,25,76,25,81,25,530,100;3822:67,25,68,25,76,100,81,25,530,25;3823:47,100,54,25,69,25,72,25,469,25;3824:47,100,54,25,69,25,72,25,469,25;3825:47,100,54,25,69,25,72,25,469,25;3841:47,6.25,54,6.25,69,25,72,6.25,469,6.25;3842:47,12.5,54,12.5,69,50,72,12.5,469,12.5;3843:47,25,54,25,69,100,72,25,469,25;3901:68,100;3902:68,150;3903:72,10;3904:72,50;3905:72,100;3921:21,25,67,25,68,25,76,25,81,25,169,25,369,25,470,50,530,25,577,25,2827,25;3922:21,50,67,50,68,50,76,50,81,50,169,50,369,50,470,100,530,50,577,50,2827,50;3923:21,12,67,10,68,10,76,10,81,10,169,12,369,12,470,25,530,10,577,12,2827,12;3924:21,75,67,75,68,75,76,75,81,75,169,75,369,75,470,150,530,75,577,75,2827,75;4021:67,37.5,68,37.5,76,150,81,37.5,530,37.5;4120:67,25,68,25,76,25,81,100,530,25;4125:47,18.75,54,18.75,69,75,72,18.75,469,18.75;4131:47,18.75,54,18.75,69,75,72,18.75,469,18.75;4135:47,18.75,54,18.75,69,75,72,18.75,469,18.75;4265:47,25,54,25,69,100,72,25,469,25;4266:47,200,54,200,69,200,72,200,469,200;4283:47,100,54,25,69,25,72,25,469,25;4286:47,100,54,25,69,25,72,25,469,25;4293:67,25,68,100,76,25,81,25,530,25;4294:67,25,68,100,76,25,81,25,530,25;4297:47,25,54,25,69,100,72,25,469,25;4298:47,6.25,54,6.25,69,25,72,6.25,469,6.25;4300:67,25,68,25,76,25,81,25,530,100;4402:76,200,530,200;4450:21,75,169,75,369,150,470,75,577,75,2827,75;4493:47,2.5,54,2.5,69,10,72,2.5,469,2.5;4494:67,2.5,68,2.5,76,10,81,2.5,530,2.5;4495:69,75;4496:21,50,169,50,369,100,470,50,577,50,2827,50;4504:21,50,169,50,369,100,470,50,577,50,2827,50;4505:67,25,68,100,76,25,81,25,530,25;4506:67,25,68,100,76,25,81,25,530,25;4508:47,6.25,54,6.25,69,25,72,6.25,469,6.25;4509:67,2.5,68,2.5,76,2.5,81,2.5,530,10;4510:47,200,54,200,69,200,72,200,469,200;4511:67,200,68,200,76,200,81,200,530,200;4512:47,37.5,54,150,69,37.5,72,37.5,469,37.5;4513:47,37.5,54,150,69,37.5,72,37.5,469,37.5;4521:67,25,68,25,76,100,81,25,530,25;4542:67,6.25,68,6.25,76,6.25,81,25,530,6.25;4581:47,6.25,54,6.25,69,25,72,6.25,469,6.25;4641:76,50,530,50;4642:67,37.5,68,150,76,37.5,81,37.5,530,37.5;4681:47,25,54,25,69,100,72,25,469,25;4721:67,25,68,25,76,100,81,25,530,25;4722:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4723:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4725:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4726:21,100,169,100,369,100,470,100,577,100,2827,100;4727:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4728:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4730:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4740:47,37.5,54,37.5,69,150,72,37.5,469,37.5;4741:67,25,68,25,76,100,81,25,530,25;4761:47,2.5,54,2.5,69,10,72,2.5,469,2.5;4762:47,18.75,54,18.75,69,75,72,18.75,469,18.75;4763:47,37.5,54,37.5,69,150,72,37.5,469,37.5;4767:67,18.75,68,18.75,76,18.75,81,75,530,18.75;4770:67,25,68,25,76,25,81,100,530,25;4808:21,25,169,25,369,25,470,25,577,50,2827,25;4809:21,50,169,50,369,50,470,50,577,100,2827,50;4810:21,50,169,50,369,50,470,50,577,50,2827,50;4811:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4812:47,12.5,54,12.5,69,50,72,12.5,469,12.5;4813:47,25,54,25,69,100,72,25,469,25;4821:67,25,68,25,76,25,81,100,530,25;4841:67,25,68,25,76,25,81,100,530,25;4842:21,50,169,50,369,50,470,50,577,100,2827,50;4864:47,100,54,25,69,25,72,25,469,25;4865:67,12.5,68,12.5,76,12.5,81,50,530,12.5;4901:47,18.75,54,18.75,69,75,72,18.75,469,18.75;4904:67,25,68,25,76,25,81,100,530,25;4921:67,18.75,68,18.75,76,75,81,18.75,530,18.75;4984:609,75;4985:609,75;4986:47,25,54,25,69,100,72,25,469,25;5021:529,5;5022:47,12.5,54,12.5,69,12.5,72,50,469,12.5;5041:67,25,68,25,76,100,81,25,530,25;5048:47,25,54,25,69,25,72,100,469,25;5052:67,18.75,68,18.75,76,75,81,18.75,530,18.75;5064:67,25,68,25,76,25,81,100,530,25;5082:21,50,169,50,369,50,470,50,577,100,2827,50;5088:67,25,68,25,76,25,81,100,530,25;5090:47,2.5,54,2.5,69,2.5,72,10,469,2.5;5092:47,25,54,25,69,25,72,100,469,25;5093:67,2.5,68,10,76,2.5,81,2.5,530,2.5;5096:67,25,68,100,76,25,81,25,530,25;5097:47,25,54,25,69,25,72,100,469,25;5147:67,25,68,25,76,25,81,100,530,25;5163:21,75,169,75,369,75,470,75,577,150,2827,75;5244:47,10,54,2.5,69,2.5,72,2.5,469,2.5;5245:47,25,54,25,69,25,72,25,469,25;5246:47,25,54,25,69,25,72,25,469,25;5247:47,25,54,25,69,25,72,25,469,25;5249:47,2.5,54,2.5,69,10,72,2.5,469,2.5;5261:72,50;5361:67,18.75,68,18.75,76,18.75,81,75,530,18.75;5381:67,25,68,25,76,25,81,100,530,25;5386:67,18.75,68,18.75,76,18.75,81,75,530,18.75;5441:76,150,530,150;5481:68,50;5482:68,100;5501:21,37,169,37,369,37,470,75,577,37,2827,37;5529:529,100;5534:21,150,169,75,369,75,470,75,577,75,2827,75,87,-750;5541:47,100,54,100;5561:21,37,169,37,369,37,470,75,577,37,2827,37;5581:67,37.5,68,37.5,76,37.5,81,150,530,37.5;5726:67,25,68,25,76,100,81,25,530,25;5741:529,100;5821:21,50,169,50,369,50,470,100,577,50,2827,50;5863:21,50,169,50,369,100,470,50,577,50,2827,50;5881:81,50;5943:21,50,169,50,369,50,470,100,577,50,2827,50;6021:529,75;6027:529,150;6042:67,25,68,100,76,25,81,25,530,25;6142:67,25,68,25,76,25,81,25,530,100;6143:67,25,68,25,76,25,81,25,530,100;6162:67,25,68,25,76,100,81,25,530,25;6282:67,25,68,25,76,25,81,100,530,25;6283:67,25,68,25,76,25,81,100,530,25;6284:67,25,68,25,76,25,81,100,530,25;6301:67,18.75,68,18.75,76,18.75,81,75,530,18.75;6321:68,25;6322:68,25;6323:68,50;6324:68,150;6341:69,25;6342:69,50;6343:69,150;6344:69,25;6361:81,25;6362:81,50;6363:81,25;6364:81,150;6381:67,25,68,25,76,25,81,100,530,25;6394:76,150,530,150;6395:68,100;6441:21,50,169,50,369,50,470,100,577,50,2827,50;6461:67,25,68,25,76,25,81,25,530,100;6462:67,25,68,25,76,25,81,25,530,100;6482:67,37.5,68,37.5,76,37.5,81,150,530,37.5;6503:67,25,68,25,76,25,81,25,530,100;6504:67,25,68,25,76,100,81,25,530,25;6543:67,37.5,68,37.5,76,150,81,37.5,530,37.5;6544:67,37.5,68,37.5,76,150,81,37.5,530,37.5;6548:67,25,68,25,76,25,81,100,530,25;6562:530,25,2787,100;6563:67,25,68,25,76,25,81,25,530,100,2787,150;6571:67,37.5,68,37.5,76,150,81,37.5,530,37.5;6605:67,2.5,68,10,76,2.5,81,2.5,530,2.5;6761:47,2.5,54,2.5,69,10,72,2.5,469,2.5;6762:609,25;6844:609,50;6845:609,150;6921:67,37.5,68,37.5,76,37.5,81,37.5,530,150,2787,150;7003:21,150,169,150,369,150,470,150,577,150,2827,150;7068:67,37.5,68,37.5,76,37.5,81,37.5,530,150;7070:47,37.5,54,37.5,69,37.5,72,150,469,37.5;7383:69,75;7541:67,37.5,68,37.5,76,150,81,37.5,530,37.5;7701:59,100;7721:21,150,169,150,369,150,470,150,577,150,2827,150;7722:59,100;7723:59,100;7724:59,100;7727:59,100;7728:59,100;7729:59,100;7730:67,100,68,100,76,100,81,100,530,100;7731:67,150,68,150,76,150,81,150,530,150;7732:67,50,68,50,76,50,81,50,530,50;7733:47,25,54,25,69,100,72,25,469,25;7734:67,25,68,25,76,25,81,100,530,25;8273:67,12.5,68,50,76,12.5,81,12.5,530,12.5;8277:609,75;8278:609,100;8280:609,75;8281:609,100;8282:609,100;8283:609,100;8284:609,100;8285:609,50;8365:21,50,169,50,369,100,470,50,577,50,2827,50;8366:21,50,169,50,369,100,470,50,577,50,2827,50;8460:576,150;8461:576,150;8462:576,25;8464:576,150;8465:576,25;8551:21,75,169,37,369,37,470,37,577,37,2827,37,87,-375;86585:47,100,54,25,69,25,72,25,469,25;86758:47,100,54,25,69,25,72,25,469,25;87288:69,100,54,25,469,25,47,25,72,25;91497:67,25,68,25,76,100,81,25,530,25;91500:67,25,68,25,76,100,81,25,530,25;91531:67,37.5,68,37.5,76,150,81,37.5,530,37.5;91723:72,75;91724:72,100;91725:72,75;91733:72,75;91741:47,12.5,54,12.5,69,12.5,72,50,469,12.5;91743:72,100;91745:72,10;91752:72,100;91758:72,10;91772:72,100;91775:72,100;91920:67,12.5,68,50,76,12.5,81,12.5,530,12.5;91921:67,18.75,68,75,76,18.75,81,18.75,530,18.75;92124:72,10;92460:2778,25,2779,25;92461:2778,50,2779,50;92462:2778,50,2779,50;92463:2778,50,2779,50;92464:2778,50,2779,50;92465:2778,50,2779,50;92470:2778,50,2779,50;92471:2778,10,2779,10;92473:2778,50,2779,50;92474:2778,50,2779,50;92514:2778,50;92515:2778,50,2779,50;92516:2778,50,2779,50;92517:2778,50,2779,50;92544:2778,50,2779,50;92550:2778,50,2779,50;92551:2778,50,2779,50;92553:2778,50,2779,50;92579:2778,10;92595:2778,50;92596:2779,50;92640:2778,50,2779,50;92642:2778,50,2779,50;92643:2778,50,2779,50;92644:2778,10,2779,10;92645:2778,50,2779,50;92646:2778,100;92699:2779,50;92700:2778,50;92703:2778,100,2779,100;92708:2778,10;92709:2779,10;92727:2779,100;92741:2779,50;92834:2779,50;92840:2779,100;92849:2779,100;92850:2779,100;92860:2779,50;92871:2778,50;92880:2778,25,2779,25;92881:2778,10,2779,10;92947:2778,50,2779,50;93036:2778,50,2779,50;93089:2779,25;93090:2778,25;93165:2758,1000;93318:2778,50,2779,50;93319:2778,50,2779,50;93320:2778,50,2779,50;93552:2778,50,2779,50;93735:2778,100;93736:2778,50;93737:2778,100;93738:2778,100;93740:2778,50;93746:2778,50;93835:2779,150;93836:2778,25;93926:2778,50,2779,50;93927:2778,50,2779,50;93948:2778,50,2779,50;93951:2778,50,2779,50;93958:2778,50,2779,50;94369:2779,25;94411:2778,100;94413:2779,100;94414:2778,10,2779,10;94484:2758,100;94485:2758,500;94486:2758,500;94487:2758,500;94488:2758,1000;94489:2758,500;94490:2758,500;94491:2758,500;94493:2758,100;94568:2778,50,2779,50;94946:2740,100;94947:2779,25;95349:2787,100;95350:2778,25;95805:67,12.5,68,12.5,76,12.5,81,50,530,12.5;96130:67,12.5,68,12.5,76,12.5,81,50,530,12.5;97236:69,100;97279:76,100,530,100;97977:69,100;98021:2779,25;98024:2778,25;98025:47,37.5,54,37.5,69,150,72,37.5,469,37.5;98046:69,150;98065:69,150;98221:47,100,54,25,69,25,72,25,469,25;98319:47,100,54,100;98321:47,100,54,100;98322:47,100,54,100;98323:47,10,54,10;98387:47,25,54,25,69,25,72,100,469,25;98424:81,100;98427:81,150;98430:81,100;98435:81,10;98512:2778,50,2779,50;99079:81,10;99080:81,100;99081:81,10;99082:81,10;99101:81,10;99108:81,75;99260:2779,10;"
local repP05Bando={Horde=";1393:67,50;3741:;92460:2778,25;92461:2778,50;92462:2778,50;92463:2778,50;92464:2778,50;92465:2778,50;92470:2778,50;92471:2778,10;92473:2778,50;92474:2778,50;92515:2778,50;92516:2778,50;92517:2778,50;92544:2778,50;92550:2778,50;92551:2778,50;92553:2778,50;92640:2778,50;92642:2778,50;92643:2778,50;92644:2778,10;92645:2778,50;92703:2778,100;92880:2778,25;92881:2778,10;92947:2778,50;93036:2778,50;93318:2778,50;93319:2778,50;93320:2778,50;93552:2778,50;93926:2778,50;93927:2778,50;93948:2778,50;93951:2778,50;93958:2778,50;94414:2778,10;94568:2778,50;98512:2778,50;",Alliance=";1393:469,50;92460:2779,25;92461:2779,50;92462:2779,50;92463:2779,50;92464:2779,50;92465:2779,50;92470:2779,50;92471:2779,10;92473:2779,50;92474:2779,50;92515:2779,50;92516:2779,50;92517:2779,50;92544:2779,50;92550:2779,50;92551:2779,50;92553:2779,50;92640:2779,50;92642:2779,50;92643:2779,50;92644:2779,10;92645:2779,50;92703:2779,100;92880:2779,25;92881:2779,10;92947:2779,50;93036:2779,50;93318:2779,50;93319:2779,50;93320:2779,50;93552:2779,50;93926:2779,50;93927:2779,50;93948:2779,50;93951:2779,50;93958:2779,50;94414:2779,10;94568:2779,50;98512:2779,50;"}
local sinDatoP05=";92469;92472;92528;92529;92679;92682;92683;92684;92685;92693;92698;92701;93065;93461;93680;93949;94896;94897;96101;96638;96659;98392;98398;99053;99127;99128;99129;99130;99131;99143;"
-- Búsqueda literal (string.find sin patrón): unas 10 veces más rápida que match y sin tabla de índice en memoria.
local function CampoP05(s, q)
  local clave = ";" .. q .. ":"
  local i = s:find(clave, 1, true)
  if not i then return nil end
  i = i + #clave
  return s:sub(i, s:find(";", i, true) - 1)
end
local function RepMisionP05(q, bando)
  local s = repP05Bando[bando]
  local cad = s and CampoP05(s, q) or CampoP05(repP05, q)
  local t
  for f, v in (cad or ""):gmatch("(%d+),(-?[%d.]+)") do
    t = t or {}; t[tonumber(f)] = (t[tonumber(f)] or 0) + tonumber(v)
  end
  return t
end
GL.RepMisionP05 = RepMisionP05
local rutaP05, bandoP05, listaP05 = nil, nil, nil
-- Entregas de la ruta activa con reputación: { {q, s, p, n, rep = {[facción] = valor}}, ... } en orden de la ruta.
function GL.MisionesRepRutaP05()
  local R = GL.RUTA
  local bando = R and R.faccion
  if type(R) ~= "table" or type(R.secciones) ~= "table" then return {} end
  if listaP05 and rutaP05 == R and bandoP05 == bando then return listaP05 end
  local l, visto = {}, {}
  for s, sec in ipairs(R.secciones) do
    for p, paso in ipairs(type(sec.pasos) == "table" and sec.pasos or {}) do
      for _, w in ipairs(type(paso.wp) == "table" and paso.wp or {}) do
        local q = type(w) == "table" and w.a == "T" and tonumber(w.q)
        if q and not visto[q] then
          visto[q] = true
          local rep = RepMisionP05(q, bando)
          if rep then l[#l + 1] = { q = q, s = s, p = p, n = w.n, rep = rep } end
        end
      end
    end
  end
  rutaP05, bandoP05, listaP05 = R, bando, l
  return l
end
local function NombreMisionP05(n)
  local t = type(n) == "string" and L(n) or ""
  t = t:gsub("^[^:]+:%s*", ""):gsub("%s*%b()%s*$", "")
  return t
end
-- El juego enseña la reputación en números enteros; los repartos a otras facciones del bando (p. ej. +6,25) se redondean.
local function Signo(v)
  local n = math.floor(v + 0.5)
  return (n > 0 and "+" or "") .. ("%d"):format(n)
end
-- Líneas para la ficha de una facción: pendientes de la ruta que la suben (las 5 siguientes desde el paso actual).
function GL.LineasRepRutaP05(id)
  if not Entero(id, 1, 2147483647) then return nil end
  local db = type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {}
  local sAct, pAct = tonumber(db.seccion) or 1, tonumber(db.paso) or 1
  local total, pendientes, suma, siguientes = 0, 0, 0, {}
  for _, m in ipairs(GL.MisionesRepRutaP05()) do
    local v = m.rep[id]
    if v and v > 0 then
      total = total + 1
      local hecha = GL.HistorialRequisitoR37 and GL.HistorialRequisitoR37(m.q) == true
      if not hecha then
        pendientes = pendientes + 1; suma = suma + v
        if #siguientes < 5 and (m.s > sAct or (m.s == sAct and m.p >= pAct)) then
          siguientes[#siguientes + 1] = "• " .. NombreMisionP05(m.n) .. " (" .. Signo(v) .. ")"
        end
      end
    end
  end
  if total == 0 then return nil end
  local l = { C.AMARILLO .. L"Misiones de tu ruta que la suben" .. C.FIN,
    "• " .. L"Pendientes: " .. pendientes .. " / " .. total .. (pendientes > 0 and (" (" .. Signo(suma) .. ")") or "") }
  for _, x in ipairs(siguientes) do l[#l + 1] = x end
  l[#l + 1] = C.GRIS .. L"Reputación por misión: QuestieDB (Forever), sin comprobar en el juego; valores base, sin bonificaciones." .. C.FIN
  return l
end
if GL.AnadirIngles then GL.AnadirIngles({
  ["Misiones de tu ruta que la suben"] = "Route quests that raise it",
  ["Pendientes: "] = "Pending: ",
  ["Reputación por misión: QuestieDB (Forever), sin comprobar en el juego; valores base, sin bonificaciones."] = "Reputation per quest: QuestieDB (Forever), not verified in game; base values, without bonuses.",
}) end

local function Ficha(f)
  local ficha = FICHAS and f.id and FICHAS[f.id]
  local r, g, b = ColorRango(f.rango)
  local _, actual, total = Progreso(f)
  ui.fichaTitulo:SetText(GL.Mayusculas(NombreFaccion(f)))
  ui.fichaRango:SetText(Hex(r, g, b) .. Etiqueta(f.rango) .. C.FIN .. (total and total > 0 and (C.GRIS .. " · " .. actual .. " / " .. total .. C.FIN) or ""))
  local lineas = {}
  if not ficha then
    table.insert(lineas, C.GRIS .. L"Aún no hay ficha para esta facción." .. C.FIN)
    local okRep, rep = pcall(GL.LineasRepRutaP05, f.id)   -- 10.1.1 (C17 P-05)
    if okRep and rep then table.insert(lineas, " "); for i = 1, #rep do table.insert(lineas, rep[i]) end end
  else
    if f.soloCatalogo then table.insert(lineas, C.GRIS .. L"Ficha del catálogo: progreso del personaje sin confirmar." .. C.FIN) end
    local aviso = GL.AvisoFaccion977(ficha, f.id)
    if aviso then table.insert(lineas, C.AMARILLO .. aviso .. C.FIN) end
    table.insert(lineas, C.AMARILLO .. L"Cómo subirla" .. C.FIN)
    for i = 1, #ficha.subir do table.insert(lineas, "• " .. ficha.subir[i]) end
    local okRep, rep = pcall(GL.LineasRepRutaP05, f.id)   -- 10.1.1 (C17 P-05)
    if okRep and rep then table.insert(lineas, " "); for i = 1, #rep do table.insert(lineas, rep[i]) end end
    if ficha.intendente then
      table.insert(lineas, " ")
      table.insert(lineas, C.AMARILLO .. L"Intendente" .. C.FIN)
      table.insert(lineas, "• " .. C.AZUL .. ficha.intendente .. C.FIN)
    end
    if ficha.recompensas and #ficha.recompensas > 0 then
      table.insert(lineas, " ")
      table.insert(lineas, C.AMARILLO .. L"Recompensas" .. C.FIN)
      for i = 1, #ficha.recompensas do table.insert(lineas, "• " .. ficha.recompensas[i]) end
    end
    table.insert(lineas, " ")
    if ficha.pendiente then table.insert(lineas, C.AMARILLO .. L"Datos parciales: comprobar en Forever." .. C.FIN) end
    if ficha.fuente then
      table.insert(lineas, C.GRIS .. L"Fuente: " .. ficha.fuente .. C.FIN)
    else
    table.insert(lineas, C.GRIS .. L"Fuente: guías de reputación de Wowhead" .. (ficha.confirmado and ficha.d and L"; intendentes comprobados con QuestieDB (Forever)." or ".") .. C.FIN)
    end
  end
  ui.actualizarTexto(table.concat(lineas, "\n"), f.id or f.nombre)
  ui.llevarme.destino = Destino(ficha, f.id)
  AjustarLlevarme()
  GL.Mostrar(ui.llevarme, ui.llevarme.destino ~= nil and type(GL.SeguirDesvio) == "function")
  ui.ficha:Show()
end

local cache, disponibleCache, porID = nil, nil, {}
local espera, demora, sucio = 0, 0, true
local personaje = nil
local function Invalidar()
  cache, disponibleCache, porID = nil, nil, {}
  if not sucio then demora = 0 end
  sucio = true
end
local function Visible()
  return panel and panel:IsShown() and (not panel.IsVisible or panel:IsVisible())
end
local function Refrescar(reutilizar)
  if not Visible() then return end
  if not FICHAS then FICHAS = CargarFichas() end
  if not reutilizar or not cache then
    cache, disponibleCache = LeerFacciones()
    porID = {}
    espera, demora, sucio = 0, 0, false
  end
  local lista, disponible = cache, disponibleCache
  desde = math.max(0, math.min(desde, #lista - FILAS))
  local elegida = nil
  for i = 1, #lista do
    if sel and (lista[i].id or lista[i].nombre) == sel then elegida = lista[i] end
  end
  if not elegida and type(sel) == "number" then
    if porID[sel] == nil then porID[sel] = FaccionPorID(sel) or false end
    elegida = porID[sel] or nil
    if not elegida and FICHAS[sel] then
      elegida = { id = sel, nombre = FICHAS[sel].n, soloCatalogo = true }
    end
  end
  if not elegida and lista[1] and not sel then elegida = lista[1]; sel = lista[1].id or lista[1].nombre end
  for i = 1, FILAS do
    local fila, f = ui.filas[i], lista[desde + i]
    fila.faccion = f
    if f then
      local r, g, b = ColorRango(f.rango)
      local progreso = Progreso(f)
      fila.nombre:SetText(NombreFaccion(f))
      fila.barra:SetStatusBarColor(r, g, b, 0.95)
      fila.barra:SetValue(progreso or 0)
      fila.barra.texto:SetText(TextoProgreso(f))
      GL.Mostrar(fila.barra, progreso ~= nil)
      fila.rango:SetText(Hex(r, g, b) .. Etiqueta(f.rango) .. C.FIN)
      fila.ayudaTitulo = NombreFaccion(f)
      local valor = TextoProgreso(f)
      fila.ayudaTexto = Etiqueta(f.rango) .. (valor ~= "" and " · " .. valor or "")
      GL.Mostrar(fila.marca, f == elegida)
      fila:Show()
    else
      fila.barra.texto:SetText("")
      fila.ayudaTitulo, fila.ayudaTexto = nil, nil
      fila:Hide()
    end
  end
  if #lista > FILAS then
    ui.mas:SetText(C.GRIS .. L"Facciones " .. (desde + 1) .. "-" .. math.min(#lista, desde + FILAS) .. L" de " .. #lista .. C.FIN)
  elseif #lista == 0 then
    ui.mas:SetText(C.GRIS .. (disponible and L"El juego aún no muestra ninguna reputación." or L"Reputaciones: lectura no disponible.") .. C.FIN)
  else
    ui.mas:SetText("")
  end
  if elegida then Ficha(elegida) else ui.llevarme.destino = nil; ui.ficha:Hide() end
end

------------------------------------------------------------------------
-- Crear
------------------------------------------------------------------------
local function CrearPanel()
  local frame = GL.frame
  if panel or not frame then return end
  panel = CreateFrame("Frame", nil, frame)
  panel:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -GL.ARRIBA)   -- sin pestañas: empieza bajo la cabecera
  panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  panel:Hide()

  local titulo = GL.Texto(panel, "GameFontNormal")
  titulo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
  titulo:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, 0); GL.UnaLinea(titulo)   -- 7.6.1: dentro del marco
  titulo:SetText(L"Tus reputaciones " .. C.GRIS .. L"(las lee del juego)" .. C.FIN)

  for i = 1, FILAS do
    local f = CreateFrame("Button", nil, panel)
    f:SetHeight(ALTO_FILA)
    f:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -20 - (i - 1) * ALTO_FILA)
    f:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -20 - (i - 1) * ALTO_FILA)
    f.marca = f:CreateTexture(nil, "BACKGROUND")
    f.marca:SetAllPoints()
    GL.PorTema(function() local a = GL.COLOR.acento; f.marca:SetColorTexture(a[1], a[2], a[3], 0.18) end)
    f.marca:Hide()
    local brillo = f:CreateTexture(nil, "HIGHLIGHT")
    brillo:SetAllPoints()
    brillo:SetColorTexture(1, 1, 1, 0.06)
    f.nombre = GL.Texto(f, "GameFontHighlightSmall")
    f.nombre:SetPoint("LEFT", f, "LEFT", 4, 0)
    f.nombre:SetWidth(122)
    GL.UnaLinea(f.nombre)
    f.rango = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")
    f.rango:SetPoint("RIGHT", f, "RIGHT", -2, 0)
    f.rango:SetWidth(78)
    GL.UnaLinea(f.rango)
    f.barra = GL.CrearBarra(f, 0, 0.6, 0.1)
    f.barra:SetHeight(14)
    f.barra:SetPoint("LEFT", f, "LEFT", 130, 0)
    f.barra:SetPoint("RIGHT", f.rango, "LEFT", -6, 0)
    f.barra.texto:ClearAllPoints()
    f.barra.texto:SetPoint("LEFT", f.barra, "LEFT", 2, 0)
    f.barra.texto:SetPoint("RIGHT", f.barra, "RIGHT", -2, 0)
    GL.UnaLinea(f.barra.texto)
    f.barra.texto:SetJustifyH("CENTER")
    if GL.Ayuda then GL.Ayuda(f) end
    f:SetScript("OnClick", function(self)
      if not self.faccion then return end
      sel = self.faccion.id or self.faccion.nombre
      Refrescar(true)
    end)
    ui.filas[i] = f
  end
  ui.mas = GL.Texto(panel, "GameFontHighlightSmall")
  ui.mas:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -22 - FILAS * ALTO_FILA)
  ui.mas:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -22 - FILAS * ALTO_FILA); GL.UnaLinea(ui.mas)   -- 7.6.1: dentro del marco

  -- ficha de la facción pulsada
  local ficha = CreateFrame("Frame", nil, panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
  ficha:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -40 - FILAS * ALTO_FILA)
  ficha:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 4)
  if GL.Caja and GL.COLOR then GL.Caja(ficha, GL.COLOR.caja, GL.COLOR.cajaBorde) end
  local borde = ficha:CreateTexture(nil, "ARTWORK")   -- línea dorada a la izquierda, como la caja del paso
  borde:SetWidth(3)
  borde:SetPoint("TOPLEFT", ficha, "TOPLEFT", 0, 0)
  borde:SetPoint("BOTTOMLEFT", ficha, "BOTTOMLEFT", 0, 0)
  borde:SetColorTexture(1, 0.78, 0.25, 1)
  ui.ficha = ficha
  ui.fichaTitulo = GL.Texto(ficha, "GameFontNormalSmall")
  ui.fichaTitulo:SetPoint("TOPLEFT", ficha, "TOPLEFT", 12, -8)
  ui.fichaTitulo:SetPoint("TOPRIGHT", ficha, "TOPRIGHT", -8, -8)
  ui.fichaTitulo:SetHeight(28)
  if ui.fichaTitulo.SetWordWrap then ui.fichaTitulo:SetWordWrap(true) end
  if ui.fichaTitulo.SetMaxLines then ui.fichaTitulo:SetMaxLines(2) end
  ui.fichaRango = GL.Texto(ficha, "GameFontHighlightSmall", "RIGHT")
  ui.fichaRango:SetPoint("TOPRIGHT", ficha, "TOPRIGHT", -8, -38)
  ui.fichaRango:SetPoint("TOPLEFT", ficha, "TOPLEFT", 12, -38)
  GL.UnaLinea(ui.fichaRango)
  if GL.CrearTextoDesplazableR10 then
    ui.fichaTexto, ui.actualizarTexto = GL.CrearTextoDesplazableR10(ficha, 55, 30)
  else
    ui.fichaTexto = GL.Texto(ficha, "GameFontHighlightSmall")
    ui.fichaTexto:SetPoint("TOPLEFT", ficha, "TOPLEFT", 12, -55)
    ui.fichaTexto:SetPoint("BOTTOMRIGHT", ficha, "BOTTOMRIGHT", -8, 30)
    ui.actualizarTexto = function(t) ui.fichaTexto:SetText(t) end
  end
  ui.llevarme = GL.CrearBoton(ficha, L"Llévame al intendente", function()
    local d = type(sel) == "number" and Destino(FICHAS and FICHAS[sel], sel)
    if d and type(GL.SeguirDesvio) == "function" then GL.SeguirDesvio(d) end
  end, nil, 20)
  ui.llevarme:SetWidth(150)
  if GL.Ayuda then GL.Ayuda(ui.llevarme, L"Llévame al intendente", L"La flecha te lleva al intendente de esta facción como desvío, sin cambiar tu paso.") end   -- 10.1.1 (C16 U-06)
  ui.llevarme:SetPoint("BOTTOMLEFT", ficha, "BOTTOMLEFT", 12, 6)
  ui.llevarme:Hide()

  panel:EnableMouseWheel(true)
  panel:SetScript("OnMouseWheel", function(_, delta)
    desde = math.max(0, desde - delta * 2)
    Refrescar(true)
  end)
  local eventos = { UPDATE_FACTION=true, PLAYER_ENTERING_WORLD=true, PLAYER_LOGIN=true,
    PLAYER_LEVEL_UP=true, MAJOR_FACTION_RENOWN_LEVEL_CHANGED=true, UPDATE_FACTION_STANDING=true }
  for evento in pairs(eventos) do pcall(panel.RegisterEvent, panel, evento) end
  panel:SetScript("OnEvent", function(_, evento, inicial)
    if not eventos[evento] then return end
    local guid = Consulta(UnitGUID, "player")
    local cambio = Texto(guid) and personaje and guid ~= personaje
    if Texto(guid) then personaje = guid end
    if cambio or evento == "PLAYER_LOGIN" or (evento == "PLAYER_ENTERING_WORLD" and Booleano(inicial) and inicial) then
      desde, sel = 0, nil
      -- No permitir una ruta de la selección anterior durante la carga.
      ui.llevarme.destino = nil
      ui.ficha:Hide()
      for _, fila in ipairs(ui.filas) do
        fila.faccion = nil; fila.barra.texto:SetText(""); fila:Hide()
      end
      ui.mas:SetText("")
    end
    Invalidar()
  end)
  panel:SetScript("OnShow", function()
    local guid = Consulta(UnitGUID, "player")
    if Texto(guid) then
      if personaje and guid ~= personaje then desde, sel = 0, nil end
      personaje = guid
    end
    Invalidar()
    Refrescar()
  end)
  panel:SetScript("OnHide", function()
    Invalidar(); espera, demora = 0, 0
  end)
  panel:SetScript("OnUpdate", function(_, dt)
    if not Visible() or not Numero(dt) or dt < 0 then return end
    espera = espera + dt
    if sucio then demora = demora + dt end
    if espera >= CADA or (sucio and demora >= DEMORA) then Refrescar() end
  end)
  GL.modos.reputacion = { panel = panel, refrescar = Refrescar }
end

-- 9.0: se crea al abrirla por primera vez (Ajustes › General › Cargar cada sección al abrirla)
GL.perezosos = GL.perezosos or {}
GL.perezosos.reputacion = CrearPanel
table.insert(GL.alIniciar, function() if type(GuiaAventureroDB) == "table" and GuiaAventureroDB.cargarAlAbrir == false then CrearPanel() end end)

-- 6.8: la Biblioteca usa las mismas fichas y abre una facción aquí.
GL.DatosReputacion = CargarFichas
-- 10.2.4: lo que usa la vista nueva (VistaSaber103.lua)
GL.Rep103 = { Leer = LeerFacciones, Grupos = LeerGrupos, PorID = FaccionPorID, Progreso = Progreso, Etiqueta = Etiqueta, Color = ColorRango, Destino = Destino,
  Fichas = function() if not FICHAS then FICHAS = CargarFichas() end; return FICHAS end,
  Nombre = function(f) if not FICHAS then FICHAS = CargarFichas() end; return NombreFaccion(f) end,
  Elegida = function(n) if n ~= nil then sel = n or nil end; return sel end }
GL._reputacion977 = { Progreso=Progreso, Etiqueta=Etiqueta, Color=ColorRango, Leer=LeerFacciones, PorID=FaccionPorID, TextoProgreso=TextoProgreso, Destino=Destino }
GL.AbrirFaccion = function(id)
  sel = id
  if GL.AbrirModo then GL.AbrirModo("reputacion") end
end
