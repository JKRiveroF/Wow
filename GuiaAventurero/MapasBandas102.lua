-- MapasBandas102.lua (10.2.0): plantas nuevas de bandas y mazmorras para el mapa de Mazmorras.lua. Generado por
-- herramientas/mapas102/generar_lua.py y retocado por parche_alpha2.py (estilo y rótulos) e integra8.py (Alcaz y Faucenegra). Dos clases de planta:
--   · Dibujo propio (b-*.blp): la forma sale del mapa clásico del juego como referencia geométrica o, en las Cavernas del
--     Túmulo y Cima Hyjal, de los dibujos GPL de Forever Dungeon Routes (Checkov23). Posiciones de jefes, entradas y
--     conexiones: datos GPL-3.0-or-later de Forever Dungeon Routes 1.7.3, contrastados con guías publicadas.
--   · Minimapa del cliente («piezas»): se colocan las imágenes que el juego ya trae (por su FileID) sobre un marco vacío:
--     { FileID, x, y, ancho, alto, 8 coordenadas de textura, nivel }. Desde la 10.2.0-a3 no lo usa ninguna planta; Mazmorras.lua
--     lo sigue admitiendo para las que aún no tengan dibujo.
-- Nada de esto está certificado dentro del juego. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or type(GL._mapasAddon) ~= "table" then return end
local L = GL.L
GL.WH = GL.WH or {}
GL.WH.jefes = GL.WH.jefes or {}
local MAPAS = GL._mapasAddon
local FUENTE = "dibujo de la guía"

-- Jefes de las dos bandas nuevas de Forever. Sin PNJ ni botín: no hay datos fiables todavía.
GL.WH.jefes["Cavernas del Túmulo"] = GL.WH.jefes["Cavernas del Túmulo"] or {
  { n = "Aullido Gélido", ing = "Chillhowl", botin = {} },
  { n = "Amethrax", ing = "Amethrax", botin = {} },
  { n = "Anciano Garranudo", ing = "Elder Tangleclaw", botin = {} },
  { n = "Khalith la Tejepavor", ing = "Khalith the Dreadspinner", botin = {} },
  { n = "Pozo de las Penas", ing = "Well of Sorrow", botin = {} },
  { n = "Del'lynar Melomadera", ing = "Del'lynar Songwood", botin = {} },
  { n = "Ravus y Darlissa", ing = "Ravus and Darlissa", botin = {} },
  { n = "Sonya Sombrasanto", ing = "Sonya Darkhallow", botin = {} },
  { n = "Umbrinoth", ing = "Umbrinoth", botin = {} },   -- opcional; lo nombran dos guías, no la tabla de encuentros de 1.60.1.71346
}
GL.WH.jefes["Cima Hyjal"] = GL.WH.jefes["Cima Hyjal"] or {
  { n = "Bandalar", ing = "Bandalar", botin = {} },
  { n = "Anciano de la Descomposición", ing = "Ancient of Decay", botin = {} },
  { n = "Batallón Tiempo Perdido", ing = "Time-Lost Battalion", botin = {} },
  { n = "Sylvestris Cantocaso", ing = "Sylvestris Dusksong", botin = {} },
  { n = "Viejo Acechapenumbras", ing = "Old Gloomlurker", botin = {} },
  { n = "Gharalis el Abisal", ing = "Gharalis the Abyssal", botin = {} },
  { n = "Kathris el Embrujado", ing = "Kathris the Haunted", botin = {} },
  { n = "Anara Viento Gélido", ing = "Anara Chillwind", botin = {} },
  { n = "Anciano Minderel", ing = "Elder Minderel", botin = {} },
  { n = "Rastreador Ventoleve", ing = "Tracker Stillwind", botin = {} },
  { n = "Consejo de las Espinas", ing = "Council of Thorns", botin = {} },
  { n = "Nythus el Vinculasueño", ing = "Nythus the Dreambound", botin = {} },
  { n = "El Rey Salvaje", ing = "The Wild King", botin = {} },
}
-- Dos raros de Bastión Faucenegra que documentan Forever Dungeon Routes y Warcraft Tavern.
local faucenegra = GL.WH.jefes["Bastión Faucenegra"]
if type(faucenegra) == "table" then
  faucenegra[#faucenegra + 1] = { n = "Moontouched Wanderer (raro)", ing = "Moontouched Wanderer (rare)", botin = {} }
  faucenegra[#faucenegra + 1] = { n = "Gortek the Apprentice (raro)", ing = "Gortek the Apprentice (rare)", botin = {} }
end

-- Bandas: dibujo propio.
MAPAS["Guarida de Onyxia"] = { fuente = L(FUENTE), plantas = {
  { f = "b-onyxia", placas = { { 0.1877, 0.1758 } }, titulo = L"Guarida de Onyxia", n = "1", entrada = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.1877, 0.2126 } },
    jefes = { { 0.6785, 0.3114, "Onyxia" } } },
} }
MAPAS["Cavernas del Túmulo"] = { fuente = L(FUENTE), plantas = {
  { f = "b-tumulo", placas = { { 0.0882, 0.657 }, { 0.0879, 0.2217 }, { 0.5384, 0.8758 } }, titulo = L"Cavernas del Túmulo", n = "1", entrada = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.1598, 0.657 }, { 0.0879, 0.2584 }, { 0.4669, 0.8758 } },
    jefes = { { 0.4116, 0.2465, L"Khalith la Tejepavor" }, { 0.5858, 0.5098, "Amethrax" }, { 0.4371, 0.5254, L"Aullido Gélido" }, { 0.6195, 0.7698, L"Anciano Garranudo" }, { 0.2161, 0.3864, L"Pozo de las Penas" } } },
} }
MAPAS["Cima Hyjal"] = { fuente = L(FUENTE), plantas = {
  { f = "b-hyjal-1", placas = { { 0.1593, 0.5035 } }, titulo = L"Cima Hyjal", n = L"Cima", entrada = true, escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.2309, 0.5035 } },
    jefes = { { 0.3674, 0.5088, "Bandalar" }, { 0.5802, 0.5094, L"Anciano de la Descomposición" }, { 0.7314, 0.5095, L"Batallón Tiempo Perdido" }, { 0.9046, 0.5071, L"Sylvestris Cantocaso" }, { 0.4553, 0.3513, L"Viejo Acechapenumbras" }, { 0.2893, 0.6524, L"Anara Viento Gélido" }, { 0.2143, 0.8223, L"Anciano Minderel" }, { 0.1052, 0.7841, L"Rastreador Ventoleve" } } },
  { f = "b-hyjal-2", titulo = L"Sotoarboleda", n = L"Sotoarboleda", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.3127, 0.3823, L"Gharalis el Abisal" }, { 0.8596, 0.7357, L"Kathris el Embrujado" } } },
  { f = "b-hyjal-3", titulo = L"La Agujarraíz", n = L"La Agujarraíz", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.3768, 0.545, L"Consejo de las Espinas" }, { 0.2465, 0.5382, L"Nythus el Vinculasueño" } } },
  { f = "b-hyjal-4", titulo = L"Pináculo vinculado al Sueño", n = L"Pináculo", geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.4961, 0.8379, L"El Rey Salvaje" } } },
} }
MAPAS["Núcleo de Magma"] = { fuente = L(FUENTE), plantas = {
  { f = "b-nucleo", placas = { { 0.0815, 0.2393 } }, titulo = L"Núcleo de Magma", n = "1", entrada = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.0815, 0.276 } },
    jefes = { { 0.6164, 0.413, "Lucifron" }, { 0.6646, 0.2886, "Magmadar" }, { 0.1738, 0.5123, "Gehennas" }, { 0.1524, 0.6961, "Garr" }, { 0.4345, 0.7742, L"Barón Geddon" }, { 0.4811, 0.8429, "Shazzrah" }, { 0.8456, 0.8185, L"Sulfuron Presagista" }, { 0.6571, 0.5943, L"Golemagg el Incinerador" }, { 0.8634, 0.663, L"Mayordomo Executus" }, { 0.4863, 0.5561, "Ragnaros" } } },
} }
MAPAS["Guarida Alanegra"] = { fuente = L(FUENTE), plantas = {
  { f = "b-alanegra-1", placas = { { 0.8179, 0.9321 } }, titulo = L"Cuartel Faucedraco", n = L"Cuartel", entrada = true, escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.7464, 0.9321 } },
    jefes = { { 0.5641, 0.6657, L"Sangrevaja el Indomable" }, { 0.4226, 0.3094, L"Vaelastrasz el Corrupto" } } },
  { f = "b-alanegra-2", titulo = L"Salas de los Conflictos", n = L"Conflictos", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = {  } },
  { f = "b-alanegra-3", titulo = L"Laboratorios Carmesí", n = L"Laboratorios", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.6238, 0.6435, L"Señor de prole Capazote" }, { 0.5603, 0.4513, L"Faucefogo" }, { 0.3835, 0.2266, L"Ebanorroca" } } },
  { f = "b-alanegra-4", titulo = L"Guarida de Nefarian", n = "Nefarian", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.3517, 0.3541, L"Flamagor" }, { 0.4006, 0.6525, "Chromaggus" }, { 0.7907, 0.651, "Nefarian" } } },
} }
MAPAS["Zul'Gurub"] = { fuente = L(FUENTE), plantas = {
  { f = "b-zulgurub", placas = { { 0.2837, 0.4789 } }, titulo = L"Zul'Gurub", n = "1", entrada = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.2837, 0.5156 } },
    jefes = { { 0.4712, 0.7719, L"Suma Sacerdotisa Jeklik" }, { 0.6603, 0.583, L"Sumo Sacerdote Venoxis" }, { 0.6637, 0.8563, L"Suma Sacerdotisa Mar'li" }, { 0.8207, 0.8732, L"Señor sangriento Mandokir" }, { 0.8157, 0.4852, "Gri'lek", aviso = L"Extremo de la Locura: solo aparece uno de los cuatro jefes en cada reinicio." }, { 0.8966, 0.3199, L"Sumo Sacerdote Thekal" }, { 0.7701, 0.3199, "Gahz'ranka" }, { 0.5929, 0.1901, L"Suma Sacerdotisa Arlokk" }, { 0.3261, 0.2406, L"Jin'do el Malhechor" }, { 0.6433, 0.4144, "Hakkar" } } },
} }
MAPAS["Ruinas de Ahn'Qiraj"] = { fuente = L(FUENTE), plantas = {
  { f = "b-ahnqiraj20", placas = { { 0.691, 0.1501 } }, titulo = L"Ruinas de Ahn'Qiraj", n = "1", entrada = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.6195, 0.1501 } },
    jefes = { { 0.5567, 0.3743, "Kurinnaxx" }, { 0.5848, 0.4962, "General Rajaxx" }, { 0.2357, 0.3771, "Moam" }, { 0.7404, 0.6139, L"Buru el Manducador" }, { 0.6296, 0.873, L"Ayamiss el Cazador" }, { 0.3731, 0.6825, L"Osirio el Sinmarcas" } } },
} }
MAPAS["Templo de Ahn'Qiraj"] = { fuente = L(FUENTE), plantas = {
  { f = "b-ahnqiraj40-1", placas = { { 0.3475, 0.319 } }, titulo = L"Las Puertas del Templo", n = L"Puertas", entrada = true, escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.419, 0.319 } },
    jefes = { { 0.2843, 0.6547, L"El profeta Skeram" } } },
  { f = "b-ahnqiraj40-2", titulo = L"El Subterráneo de la Colmena", n = L"Colmena", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.1475, 0.5319, L"Los tres insectos (Yauj, Vem y Kri)" }, { 0.4027, 0.3614, L"Guardia de batalla Sartura" }, { 0.6838, 0.238, L"Fankriss el Implacable" }, { 0.8399, 0.1958, "Viscidus" }, { 0.3864, 0.5385, L"Princesa Huhuran" }, { 0.6578, 0.7431, L"Los emperadores gemelos" }, { 0.1752, 0.8715, "Ouro" } } },
  { f = "b-ahnqiraj40-3", titulo = L"Cámara de C'Thun", n = "C'Thun", escaleras = true, geometria = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    jefes = { { 0.5119, 0.6518, "C'Thun" } } },
} }

-- Excavación y las dos plantas de la Cumbre superior: dibujo propio desde la Alpha 2; Prisión de Alcaz y Bastión Faucenegra, desde
-- la Alpha 3. Todas conservan el marco que ocupaba el minimapa del cliente, así que ningún jefe, entrada o peldaño se ha movido.
MAPAS["Prisión de Alcaz"] = { fuente = L(FUENTE), plantas = {
  { f = "b-alcaz-1", id = "cliente-1029941", geometria = true, placas = { { 0.6432, 0.3935 } }, titulo = L"Prisión de Alcaz", n = L"Prisión", entrada = true, escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.6432, 0.4302 } },
    conexiones = { { 0.4591, 0.3017, "baja" } },
    jefes = { { 0.2275, 0.4231, L"Maestra de las mareas Ca'zass" }, { 0.5105, 0.7662, L"Sobrestante Wrex" }, { 0.6582, 0.3022, L"El Interrogador" } } },
  { f = "b-alcaz-2", id = "cliente-1029942", geometria = true, titulo = L"Máxima seguridad", n = L"Máxima seguridad", escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    conexiones = { { 0.4963, 0.3177, "sube" } },
    jefes = { { 0.5013, 0.4598, L"Katerina la Limpiadora" }, { 0.4289, 0.5079, "Commander Folkar" }, { 0.3624, 0.7879, L"Zarla Ober / Rugellama" } } },
} }
MAPAS["Bastión Faucenegra"] = { fuente = L(FUENTE), plantas = {
  { f = "b-faucenegra-1", id = "cliente-1029741", geometria = true, placas = { { 0.2291, 0.615 } }, titulo = L"Bastión Faucenegra", n = L"Bastión", entrada = true, escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.3006, 0.615 } },
    conexiones = { { 0.4989, 0.4454, "baja" }, { 0.6437, 0.4597, "baja" }, { 0.6866, 0.5641, "baja" } },
    jefes = { { 0.4482, 0.6501, L"Diapaan el Diabólico" }, { 0.5902, 0.5903, L"Morrohueso el Inquebrantable" }, { 0.607, 0.6444, L"Moontouched Wanderer (raro)" } } },
  { f = "b-faucenegra-2", id = "cliente-1029742", geometria = true, titulo = L"Gruta Purulenta", n = L"Gruta", escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    conexiones = { { 0.5063, 0.6851, "sube" }, { 0.734, 0.6106, "sube" } },
    jefes = { { 0.2014, 0.4547, L"Faucemarchita" } } },
  { f = "b-faucenegra-3", id = "cliente-1029743", geometria = true, titulo = L"Profundidades de la Arboleda Caída", n = L"Arboleda Caída", escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    conexiones = { { 0.0491, 0.5478, "sube" }, { 0.7217, 0.54, "baja" } },
    jefes = { { 0.7053, 0.8978, L"Espíritu desvinculado" } } },
  { f = "b-faucenegra-4", id = "cliente-1029744", geometria = true, titulo = L"Profundidades de los Ancestros", n = L"Ancestros", escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    conexiones = { { 0.6278, 0.8084, "sube" }, { 0.1013, 0.5403, "baja" } },
    jefes = { { 0.6544, 0.2889, L"Chamán anciano Melenasangre" } } },
  { f = "b-faucenegra-5", id = "cliente-1029745", geometria = true, titulo = L"Profundidades de la Madriguera", n = L"Madriguera", escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    conexiones = { { 0.2999, 0.2665, "sube" }, { 0.7982, 0.7386, "baja" } },
    jefes = { { 0.6598, 0.5133, L"Gortek the Apprentice (raro)" }, { 0.7616, 0.5951, L"Behemoth Faucenegra" } } },
  { f = "b-faucenegra-6", id = "cliente-1029746", geometria = true, titulo = L"Profundidades de la Magia Prohibida", n = L"Magia Prohibida", escaleras = true, w = 1024, h = 1024, retratos = false,
    entradas = {  },
    conexiones = { { 0.7115, 0.6548, "sube" } },
    jefes = { { 0.4608, 0.4222, L"Varrox Pezuña Lúgubre" } } },
} }
MAPAS["Excavación"] = { fuente = L(FUENTE), plantas = {
  { f = "b-excavacion", id = "cliente-1029981", geometria = true, placas = { { 0.9176, 0.4056 } }, titulo = L"Excavación: Los Humedales", n = "1", entrada = true, w = 1024, h = 1024, retratos = false,
    entradas = { { 0.8461, 0.4056 } },
    conexiones = {  },
    jefes = { { 0.5506, 0.4817, L"Espinasal" }, { 0.3511, 0.5245, L"Sombradiente" }, { 0.1456, 0.4686, L"Horror de las Tierras Altas" }, { 0.3682, 0.6308, L"Guardián de reliquias" } } },
} }

-- Cumbre de Roca Negra, parte superior: las dos plantas que faltaban, antes del Estadio («Sup.»).
local cumbre = MAPAS["Cumbre de Roca Negra"]
if type(cumbre) == "table" and type(cumbre.plantas) == "table" then
  local nuevas = {
    { f = "b-cumbre-1", id = "cliente-1002295", geometria = true, placas = { { 0.591, 0.4858 } }, titulo = L"Sala Dracopico", n = L"Sup. 1", entrada = true, escaleras = true, w = 1024, h = 1024, retratos = false,
      entradas = { { 0.5195, 0.4858 } },
      conexiones = { { 0.3287, 0.3345, "baja" } },
      jefes = {  } },
    { f = "b-cumbre-2", id = "cliente-1002296", geometria = true, titulo = L"Sala de Vínculos", n = L"Sup. 2", escaleras = true, w = 1024, h = 1024, retratos = false,
      entradas = {  },
      conexiones = { { 0.3549, 0.1513, "sube" }, { 0.3654, 0.4094, "baja" } },
      jefes = { { 0.3465, 0.2793, L"Superior: Piroguardián brasadivino" }, { 0.6436, 0.5244, L"Superior: Solakar Corona de Fuego" } } },
  }
  local sitio = #cumbre.plantas
  for i, p in ipairs(cumbre.plantas) do if p.f == "m1583-7" then sitio = i end end
  for i, p in ipairs(nuevas) do table.insert(cumbre.plantas, sitio + i - 1, p) end
end

-- Los cuatro jefes del Extremo de la Locura comparten sitio, y Morphaz y Hazzas son un mismo encuentro.
if GL._grupoCartografico102 then
  GL._grupoCartografico102({ id = "zulgurub-filo", { 15082, "Gri'lek" }, { 15083, "Hazza'rah" }, { 15084, "Renataki" }, { 15085, "Wushoolay" } })
  GL._grupoCartografico102({ id = "atalhakkar-dragones", { 5719, "Morphaz" }, { 5722, "Hazzas" } })
end
-- 10.2.0-a3: rótulos pintados en español de los mapas anteriores, para escribirlos en inglés encima (Mazmorras.lua, PintarPiezas102).
-- t: título; placas: centro de cada «Entrada»; salas: centro, ancho, alto y nombre. Generado por rotulos.py.
GL._rotulos102 = {
  ["m1176"] = { t = "Zul'Farrak", placas = { { 0.6299, 0.8633 } } },
  ["m1337-2"] = { t = "Uldaman" },
  ["m1477-1"] = { t = "Templo de Atal'Hakkar", placas = { { 0.5947, 0.1611 } }, salas = { { 0.21, 0.4619, 0.1035, 0.0645, "Sagrario del Dios Caído" }, { 0.5068, 0.4102, 0.1055, 0.0605, "La Fosa de los Sacrificios" }, { 0.8018, 0.4619, 0.0957, 0.0645, "Guarida de los Elegidos" }, { 0.6416, 0.8438, 0.0879, 0.0684, "Cámara de los Sueños" } } },
  ["m1581-1"] = { t = "Las Minas de la Muerte", placas = { { 0.415, 0.1533 } } },
  ["m1581-2"] = { t = "Las Minas de la Muerte", salas = { { 0.5508, 0.6904, 0.1719, 0.0508, "Cala del Acorazado" } } },
  ["m1583-1"] = { t = "Cumbre de Roca Negra · Inferior", placas = { { 0.7031, 0.709 } }, salas = { { 0.5586, 0.4463, 0.1719, 0.0254, "Ciudad Hordemar" }, { 0.6592, 0.6055, 0.0957, 0.0254, "Tazz'Alor" } } },
  ["m1583-2"] = { t = "Cumbre de Roca Negra · Inferior", salas = { { 0.5664, 0.5195, 0.1621, 0.0254, "Ciudad Hordemar" } } },
  ["m1583-3"] = { t = "Cumbre de Roca Negra · Inferior", salas = { { 0.6396, 0.5195, 0.1426, 0.0273, "Ciudad Hordemar" }, { 0.4121, 0.5645, 0.0957, 0.0264, "Mok'Doom" } } },
  ["m1583-4"] = { t = "Cumbre de Roca Negra · Inferior", salas = { { 0.3486, 0.3965, 0.1133, 0.0508, "Sala de Puño Negro" }, { 0.5557, 0.3291, 0.1133, 0.0303, "Ciudad Hordemar" }, { 0.5615, 0.6641, 0.1094, 0.0547, "Túneles de Arácnidas" } } },
  ["m1583-5"] = { t = "Cumbre de Roca Negra · Inferior" },
  ["m1583-6"] = { t = "Cumbre de Roca Negra · Inferior", salas = { { 0.6328, 0.5234, 0.1133, 0.0566, "Sala de la Batalla" } } },
  ["m1583-7"] = { t = "Cumbre de Roca Negra · Superior", salas = { { 0.3467, 0.2324, 0.1074, 0.0508, "Sala de Puño Negro" }, { 0.6875, 0.4346, 0.0918, 0.0273, "El Horno" } } },
  ["m1584-1"] = { t = "Profundidades de Roca Negra", placas = { { 0.4268, 0.7871 } } },
  ["m1584-2"] = { t = "Profundidades de Roca Negra", salas = { { 0.543, 0.2295, 0.0713, 0.043, "Lyceum" }, { 0.4053, 0.334, 0.0742, 0.0352, "Tumba del Invocador" }, { 0.4629, 0.4492, 0.1211, 0.0625, "Cámara del Encantamiento" }, { 0.4678, 0.5586, 0.1045, 0.0488, "Ciudad Forjatiniebla" }, { 0.4912, 0.7402, 0.0879, 0.0273, "Dormitorio" }, { 0.3916, 0.8086, 0.0723, 0.0449, "Círculo de la Ley" } } },
  ["m2017-1"] = { t = "Stratholme · Vivo", placas = { { 0.7422, 0.8945 } }, salas = { { 0.6992, 0.5391, 0.0938, 0.0449, "Plaza del Rey" } } },
  ["m2017-2"] = { t = "Stratholme · No-muerto", placas = { { 0.5693, 0.8994 } }, salas = { { 0.5801, 0.4053, 0.0918, 0.0508, "El Guantelete" }, { 0.4746, 0.7344, 0.1133, 0.0449, "Plaza de los Ancestros" } } },
  ["m209-1"] = { t = "Castillo de Colmillo Oscuro", placas = { { 0.9512, 0.5557 } } },
  ["m209-2"] = { t = "Castillo de Colmillo Oscuro" },
  ["m209-3"] = { t = "Castillo de Colmillo Oscuro" },
  ["m209-4"] = { t = "Castillo de Colmillo Oscuro" },
  ["m209-5"] = { t = "Castillo de Colmillo Oscuro" },
  ["m209-6"] = { t = "Castillo de Colmillo Oscuro" },
  ["m209-7"] = { t = "Castillo de Colmillo Oscuro" },
  ["m2100-1"] = { t = "Maraudon", placas = { { 0.708, 0.3428 }, { 0.8828, 0.6816 } }, salas = { { 0.4424, 0.2842, 0.0977, 0.0508, "Hoya Ponzoñosa" }, { 0.4736, 0.7354, 0.0918, 0.0508, "Trono de Lenguavil" } } },
  ["m2100-2"] = { t = "Maraudon", salas = { { 0.4473, 0.5029, 0.1445, 0.0508, "Cascadas del Canto de la Tierra" } } },
  ["m2557-1"] = { t = "La Masacre · Norte", placas = { { 0.8164, 0.9199 } } },
  ["m2557-2"] = { t = "La Masacre · Oeste", placas = { { 0.9395, 0.5146 }, { 0.9365, 0.7744 } }, salas = { { 0.2988, 0.3115, 0.123, 0.0488, "Corte de los Altonato" } } },
  ["m2557-3"] = { t = "La Masacre · Oeste", salas = { { 0.5596, 0.5176, 0.1035, 0.041, "Corte de los Altonato" } } },
  ["m2557-4"] = { t = "La Masacre · Oeste", salas = { { 0.3525, 0.3877, 0.1465, 0.0645, "Prisión de Immol'thar" }, { 0.7471, 0.2051, 0.1191, 0.0605, "El Athenaeum" } } },
  ["m2557-5"] = { t = "La Masacre · Este", placas = { { 0.1152, 0.4326 }, { 0.9434, 0.5703 }, { 0.2031, 0.8721 } } },
  ["m2557-6"] = { t = "La Masacre · Este", placas = { { 0.3242, 0.5645 } } },
  ["m491-1"] = { t = "Horado Rajacieno", placas = { { 0.8223, 0.8662 } } },
  ["m717-1"] = { t = "Mazmorras de Ventormenta", placas = { { 0.5654, 0.8574 } } },
  ["m718-1"] = { t = "Cavernas de los Lamentos", placas = { { 0.6387, 0.6621 } } },
  ["m719-1"] = { t = "Cavernas de Brazanegra", placas = { { 0.6309, 0.1602 } } },
  ["m719-2"] = { t = "Cavernas de Brazanegra" },
  ["m719-3"] = { t = "Cavernas de Brazanegra" },
  ["m721-1"] = { t = "Gnomeregan", placas = { { 0.6709, 0.2549 } } },
  ["m721-2"] = { t = "Gnomeregan" },
  ["m721-3"] = { t = "Gnomeregan", placas = { { 0.9512, 0.5342 } } },
  ["m721-4"] = { t = "Gnomeregan" },
  ["m722-1"] = { t = "Zahúrda Rajacieno", placas = { { 0.1973, 0.2227 } } },
  ["m796-1"] = { t = "Monasterio Escarlata · Cementerio", placas = { { 0.9355, 0.8711 } } },
  ["m796-2"] = { t = "Monasterio Escarlata · Biblioteca", placas = { { 0.1201, 0.291 } } },
  ["m796-3"] = { t = "Monasterio Escarlata · Arsenal", placas = { { 0.458, 0.9258 } } },
  ["m796-4"] = { t = "Monasterio Escarlata · Catedral", placas = { { 0.6982, 0.9473 } } },
  ["t-dalaran"] = { t = "Ciudad de Dalaran" },
  ["t-dalaran-2"] = { t = "Ciudad de Dalaran · Alcantarillas" },
  ["t-feudales"] = { t = "Salón de los Feudales", placas = { { 0.5645, 0.9287 } }, salas = { { 0.415, 0.7012, 0.1387, 0.0488, "Descanso de Anvilmar" } } },
  ["t-kroldok"] = { t = "Bastión Krol'dok", placas = { { 0.2109, 0.7529 } } },
  ["t-lordaeron"] = { t = "Ruinas de Lordaeron", placas = { { 0.5879, 0.3252 } }, salas = { { 0.5352, 0.6885, 0.1299, 0.0576, "Mirador de Lordamere" }, { 0.3037, 0.7549, 0.1211, 0.0615, "Cementerio de Lordaeron" } } },
  ["t-sumergida-1"] = { t = "La Ciudad Sumergida" },
  ["t-sumergida-2"] = { t = "La Ciudad Sumergida" },
}
