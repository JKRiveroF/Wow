-- Oro.lua (9.4): botón Oro de la barra lateral, con cinco pestañas.
--  · Ahorro (la principal): el oro que tienes, el de la cuenta y lo que llevas ganado hoy, y lo que te falta para
--    Equitación y montura y para la doble especialización (los mismos precios que la tarjeta de la Guía, en Ajustes › Datos).
--  · Farmear: sitios para sacar oro según tu nivel, con Llévame. Los bichos y sus sitios, de QuestieDB (Classic).
--  · Profesiones: qué vender con cada profesión según tu nivel de habilidad; las tuyas primero.
--  · Metas: presupuesto personal de nivel 60, sin afectar a la reserva automática.
--  · Subastas: cálculo manual de margen de un lote; no lee ni ejecuta operaciones.
-- Precios y sitios orientativos de Classic: en WoW Forever pueden cambiar. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores

local function DB() return GuiaAventureroDB end
local function Num(v)
  if issecretvalue and issecretvalue(v) then return nil end
  if GL.Seguro then v = GL.Seguro(v) end
  if type(v) == "number" and v == v and math.abs(v) <= 9007199254740991 then return v end
end
local function Consulta(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, v = pcall(fn, ...)
  if ok and not (issecretvalue and issecretvalue(v)) then return v end
end
local function Nivel()
  local v = Num(Consulta(UnitLevel, "player"))
  if v and v >= 1 and v <= 60 and v % 1 == 0 then return v end
end
local function Cobre(v)
  v = Num(v)
  if v and v >= 0 and v % 1 == 0 then return v end
end
local function Dinero(c) return (GL.Dinero and GL.Dinero(c)) or (math.floor((c or 0) / 10000) .. L" o") end

------------------------------------------------------------------------
-- 10.1.0 Alpha 16: metas de ahorro propias (Oro › Ahorro). Nombre e importe en oro que pone el jugador,
-- por personaje, como mucho METAS_PROPIAS_MAX. Solo planificación: no entran en la reserva automática
-- (GL.MetasAhorro no cambia) ni bloquean compras.
------------------------------------------------------------------------
if GL.AnadirIngles then GL.AnadirIngles({
  ["Añadir meta"] = "Add goal",
  ["Nueva meta de ahorro"] = "New savings goal",
  ["Nombre"] = "Name",
  ["Oro"] = "Gold",
  ["Guardar meta"] = "Save goal",
  ["Cancelar"] = "Cancel",
  ["Quitar esta meta"] = "Remove this goal",
  ["Quitar meta"] = "Remove goal",
  ["Editar"] = "Edit",
  ["Meta modificada."] = "Goal updated.",
  ["La meta ha cambiado; vuelve a abrirla."] = "The goal has changed; reopen it.",
  ["Meta de cuenta: el precio también modifica la reserva automática si está activa."] = "Account goal: the price also changes the automatic reserve if enabled.",
  ["Oro: de 0 a 999999, hasta cuatro decimales (punto o coma)."] = "Gold: 0 to 999999, up to four decimal places (dot or comma).",
  ["Meta de este personaje."] = "Goal for this character.",
  ["Falta el nombre."] = "Name missing.",
  ["Oro: número entero de 1 a 999999."] = "Gold: whole number from 1 to 999999.",
  ["Máximo 5 metas propias."] = "Up to 5 custom goals.",
  ["Ya hay una meta con ese nombre."] = "A goal with that name already exists.",
  ["Meta añadida."] = "Goal added.",
  ["Tus metas: solo para planificar; no reservan oro para las compras automáticas."] = "Your goals are for planning only; they do not reserve gold for automatic purchases.",
  ["Añade algo para lo que quieras ahorrar: nombre y oro."] = "Add something you want to save for: name and gold.",
}) end

local METAS_PROPIAS_MAX = 5
local NOMBRE_META_MAX = 32   -- letras, no bytes
local ORO_META_MAX = 999999

local function LimpiarNombreMeta(v)
  if issecretvalue and issecretvalue(v) then return nil end
  if type(v) ~= "string" then return nil end
  v = v:gsub("|", ""):gsub("[%c]", " "):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s%s+", " ")
  local partes, n = {}, 0
  for ch in v:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    n = n + 1
    if n > NOMBRE_META_MAX then break end
    partes[n] = ch
  end
  v = table.concat(partes):gsub("%s+$", "")
  if v == "" then return nil end
  return v
end

local function LeerOroMeta(v)
  if issecretvalue and issecretvalue(v) then return nil end
  if type(v) == "string" then
    v = v:gsub("%s", ""):gsub("%.", ""):gsub("[oOgG]$", "")
    if not v:match("^%d+$") then return nil end
    v = tonumber(v)
  end
  if type(v) ~= "number" or v ~= v or v % 1 ~= 0 or v < 1 or v > ORO_META_MAX then return nil end
  return v
end

-- Lista saneada de las metas guardadas: las entradas dañadas se ignoran, nunca rompen el panel.
local function LeerMetasPropias(datos)
  local r = {}
  if issecretvalue and issecretvalue(datos) then return r end
  if type(datos) ~= "table" then return r end
  for i = 1, #datos do
    local m = rawget(datos, i)
    if type(m) == "table" then
      local n, o = LimpiarNombreMeta(rawget(m, "n")), LeerOroMeta(rawget(m, "o"))
      if n and o then
        r[#r + 1] = { n = n, o = o }
        if #r >= METAS_PROPIAS_MAX then break end
      end
    end
  end
  return r
end

-- Clave de comparación: ignora mayúsculas y diacríticos de vocales, no cambia el nombre guardado.
-- La ñ es una letra distinta de la n; acepta también su representación UTF-8 descompuesta.
local VOCALES_META = {
  ["à"] = "a", ["á"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["å"] = "a",
  ["è"] = "e", ["é"] = "e", ["ê"] = "e", ["ë"] = "e",
  ["ì"] = "i", ["í"] = "i", ["î"] = "i", ["ï"] = "i",
  ["ò"] = "o", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o",
  ["ù"] = "u", ["ú"] = "u", ["û"] = "u", ["ü"] = "u",
  ["ý"] = "y", ["ÿ"] = "y", ["Ÿ"] = "y",
}
local function ClaveNombre(v)
  v = v:lower():gsub("\195([\128-\158])", function(c)
    local b = c:byte(); if b == 151 then return "\195" .. c end
    return "\195" .. string.char(b + 32)
  end)
  v = v:gsub("n\204\131", "ñ")
  v = v:gsub("[\194-\244][\128-\191]+", VOCALES_META)
  -- Marcas combinantes UTF-8: grave, aguda, circunfleja, tilde, diéresis y anillo.
  local n
  repeat
    v, n = v:gsub("([aeiouy])\204[\128\129\130\131\136\138]", "%1")
  until n == 0
  return v
end

local function AnadirMetaPropia(db, nombre, oro)
  if type(db) ~= "table" then return false, L"Metas no disponibles" end
  local n = LimpiarNombreMeta(nombre)
  if not n then return false, L"Falta el nombre." end
  local o = LeerOroMeta(oro)
  if not o then return false, L"Oro: número entero de 1 a 999999." end
  local lista = LeerMetasPropias(db.metasPropias)
  if #lista >= METAS_PROPIAS_MAX then return false, L"Máximo 5 metas propias." end
  for _, m in ipairs(lista) do
    if ClaveNombre(m.n) == ClaveNombre(n) then return false, L"Ya hay una meta con ese nombre." end
  end
  lista[#lista + 1] = { n = n, o = o }
  db.metasPropias = lista
  return true
end

-- B1-UI-005: editar sin consumir una plaza ni cambiar el orden de las metas propias.
local function EditarMetaPropia(db, i, nombre, oro, anterior)
  if type(db) ~= "table" then return false, L"Metas no disponibles" end
  local lista = LeerMetasPropias(db.metasPropias)
  local actual = type(i) == "number" and lista[i]
  if not actual or (anterior and (actual.n ~= anterior.n or actual.o ~= anterior.o)) then
    return false, L"La meta ha cambiado; vuelve a abrirla."
  end
  local n = LimpiarNombreMeta(nombre)
  if not n then return false, L"Falta el nombre." end
  -- A diferencia de la entrada histórica para añadir, no interpretar 4.5 como 45.
  local o = type(oro) == "string" and oro:match("^%s*(%d+)%s*$") or (type(oro) == "number" and oro or nil)
  o = LeerOroMeta(o)
  if not o then return false, L"Oro: número entero de 1 a 999999." end
  for j, m in ipairs(lista) do
    if j ~= i and ClaveNombre(m.n) == ClaveNombre(n) then return false, L"Ya hay una meta con ese nombre." end
  end
  lista[i] = { n = n, o = o }; db.metasPropias = lista
  return true
end

local CLAVES_SERIE = { equitacion = "Equitación", montura = "Montura", doble = "Doble especialización" }
-- Nombres de serie opcionales, por cuenta y por clave estable, nunca por texto traducido.
local function NombreMetaAhorro(k, defecto)
  local c = GuiaAventureroCuenta
  local nombres = type(c) == "table" and c.nombresMetasAhorro
  local n = CLAVES_SERIE[k] and type(nombres) == "table" and LimpiarNombreMeta(rawget(nombres, k))
  return n or defecto
end
GL.NombreMetaAhorro = NombreMetaAhorro

local function LeerPrecioSerie(v)
  if type(v) == "string" then
    v = v:match("^%s*(.-)%s*$"):gsub(",", ".")
    if not v:match("^%d+$") and not v:match("^%d+%.%d%d?%d?%d?$") then return nil end
    v = tonumber(v)
  end
  if type(v) ~= "number" or v ~= v or v < 0 or v > ORO_META_MAX then return nil end
  if math.abs(v * 10000 - math.floor(v * 10000 + 0.5)) > 0.00001 then return nil end
  return v
end
local function EditarMetaSerie(k, nombre, oro, anterior)
  local c = GuiaAventureroCuenta
  if not CLAVES_SERIE[k] or type(c) ~= "table" or not GL.PreciosAhorro then return false, L"Metas no disponibles" end
  local n = LimpiarNombreMeta(nombre)
  if not n then return false, L"Falta el nombre." end
  local o = LeerPrecioSerie(oro)
  if not o then return false, L"Oro: de 0 a 999999, hasta cuatro decimales (punto o coma)." end
  local precios = GL.PreciosAhorro()
  if anterior and (precios[k] ~= anterior.o or NombreMetaAhorro(k, L(CLAVES_SERIE[k])) ~= anterior.n) then
    return false, L"La meta ha cambiado; vuelve a abrirla."
  end
  if type(c.precios) ~= "table" then c.precios = {} end
  c.precios[k] = o
  -- Si el nombre no cambia, no fijar la traducción del nombre de serie.
  if not anterior or n ~= anterior.n then
    if type(c.nombresMetasAhorro) ~= "table" then c.nombresMetasAhorro = {} end
    c.nombresMetasAhorro[k] = n
  end
  return true
end

local function QuitarMetaPropia(db, i)
  if type(db) ~= "table" then return false end
  local lista = LeerMetasPropias(db.metasPropias)
  if type(i) ~= "number" or not lista[i] then return false end
  table.remove(lista, i)
  db.metasPropias = lista
  return true
end

-- Reparte el oro que queda tras las metas de la guía entre las propias, en orden (como hace GL.MetasAhorro).
local function CalcularMetasPropias(lista, oroLibre)
  local falta = 0
  for _, m in ipairs(lista) do
    if oroLibre ~= nil then
      m.tengo = math.min(m.o, math.max(0, oroLibre)); oroLibre = oroLibre - m.o
      falta = falta + (m.o - m.tengo)
    end
  end
  return lista, (oroLibre ~= nil) and falta or nil
end

-- rc2 (Q12): subir o bajar una meta propia. Solo cambia el orden de la lista (y con él qué meta propia se llena
-- antes con el oro sobrante); nunca toca las metas de serie ni la reserva automática.
local function MoverMetaPropia(db, i, d)
  if type(db) ~= "table" or type(i) ~= "number" or (d ~= 1 and d ~= -1) then return false end
  local lista = LeerMetasPropias(db.metasPropias)
  local j = i + d
  if not lista[i] or not lista[j] then return false end
  lista[i], lista[j] = lista[j], lista[i]
  db.metasPropias = lista
  return true
end

-- rc2 (Q09): nombre y precio de serie de Equitación, Montura y Doble especialización (los de Ajustes › Datos).
-- Solo borra lo personalizado de esas tres claves; las metas propias y el resto de la cuenta no se tocan.
local function RestablecerMetasSerie()
  local c = GuiaAventureroCuenta
  if type(c) ~= "table" then return false end
  local cambio = false
  for k in pairs(CLAVES_SERIE) do
    if type(c.precios) == "table" and c.precios[k] ~= nil then c.precios[k] = nil; cambio = true end
    if type(c.nombresMetasAhorro) == "table" and c.nombresMetasAhorro[k] ~= nil then c.nombresMetasAhorro[k] = nil; cambio = true end
  end
  return cambio
end
-- ¿Hay algo personalizado que restablecer?
local function SeriePersonalizada()
  local c = GuiaAventureroCuenta
  if type(c) ~= "table" then return false end
  for k in pairs(CLAVES_SERIE) do
    if (type(c.precios) == "table" and c.precios[k] ~= nil) or (type(c.nombresMetasAhorro) == "table" and c.nombresMetasAhorro[k] ~= nil) then return true end
  end
  return false
end

-- rc2 (Q13/Q15): progreso, lo que falta y el tiempo estimado al ritmo neto de la sesión (cobre por hora).
-- Sin ritmo positivo o con menos de 5 min de sesión: N/D.
local function ProgresoMeta(m, ritmo)
  local o, t = tonumber(m.o) or 0, math.max(0, tonumber(m.tengo) or 0)
  local hecho = m.hecho or (o > 0 and t >= o) or o == 0
  local pct = hecho and 100 or (o > 0 and math.floor(t / o * 100) or 0)
  local resto = hecho and 0 or math.max(0, o - t)
  local eta
  if not hecho and type(ritmo) == "number" and ritmo > 0 and ritmo < math.huge then eta = resto * 10000 / ritmo * 3600 end
  return pct, resto, eta, hecho
end
local function RitmoSesion()
  local ses = GL.SesionActual and select(2, pcall(GL.SesionActual))
  local t = type(ses) == "table" and Num(ses.t)
  local delta = type(ses) == "table" and Num(ses.oro)
  if not t or t < 300 or not delta then return nil end
  return delta / t * 3600
end

GL.MetasPropias = { Leer = LeerMetasPropias, Anadir = AnadirMetaPropia, Quitar = QuitarMetaPropia,
  Editar = EditarMetaPropia, Calcular = CalcularMetasPropias, MAX = METAS_PROPIAS_MAX,
  Mover = MoverMetaPropia, RestablecerSerie = RestablecerMetasSerie, SeriePersonalizada = SeriePersonalizada,
  Progreso = ProgresoMeta, Ritmo = RitmoSesion }

------------------------------------------------------------------------
-- Farmear: { min, max, bicho, qué sacas, m, x, y, z }
------------------------------------------------------------------------
local SITIOS = {
  { 10, 14, L"Tejespina Crines de Acero", L"Lino, grises y monedas", 1413, 55.0, 26.2, L"Los Baldíos" },
  { 12, 15, L"Trampero Defias", L"Lino y grises", 1436, 46.4, 34.6, L"Páramos de Poniente" },
  { 12, 16, L"Brigadier del Mar del Sur", L"Lino, grises y monedas", 1413, 63.8, 46.2, L"Los Baldíos" },
  { 32, 36, L"Asaltante de caminos del Sindicato", L"Lana, seda y monedas", 1416, 57.7, 68.0, L"Montañas de Alterac" },
  { 34, 37, L"Ogro Aplastacresta", L"Seda y monedas; muchos y juntos", 1416, 50.1, 43.2, L"Montañas de Alterac" },
  { 37, 40, L"Elemental de piedra inferior", L"Tierra elemental: consulta el precio de subasta", 1418, 19.2, 43.1, L"Tierras Inhóspitas" },
  { 41, 44, L"Pícaro Deambulador", L"Tejido mágico y monedas", 1446, 61.8, 38.1, "Tanaris" },
  { 41, 44, L"Brujo Velasangre", L"Tejido mágico y monedas", 1434, 27.5, 81.1, L"Vega de Tuercespina" },
  { 46, 49, L"Yeti Estigmodio", L"Cuero grueso si tienes Desuello", 1444, 53.1, 31.8, "Feralas" },
  { 48, 50, L"Guerrero Muertobosque", L"Paño rúnico y reputación con los Fauces de Madera", 1448, 48.6, 91.4, L"Frondavil" },
  { 53, 56, L"Llamarada viviente", L"Fuego elemental y esencias de fuego", 1449, 50.1, 48.4, L"Cráter de Un'Goro" },
  { 54, 56, L"Demosaurio", L"Cuero de demosaurio si tienes Desuello; enemigo de élite", 1449, 34.6, 23.7, L"Cráter de Un'Goro" },
  { 55, 58, L"Elemental obsidiano superior", L"Tierra elemental y esencias de tierra", 1428, 49.5, 46.3, L"Las Estepas Ardientes" },
  { 55, 58, L"Ursa Nevada", L"Paño rúnico y reputación con los Fauces de Madera", 1452, 66.8, 37.8, L"Cuna del Invierno" },
  { 56, 60, L"Taumaturgo oscuro", L"Paño rúnico y monedas", 1423, 59.2, 68.0, L"Tierras de la Peste del Este" },
  { 57, 60, L"Vengador Crepuscular", L"Paño rúnico y textos crepusculares", 1451, 26.9, 43.9, "Silithus" },
  { 53, 54, L"Horror tóxico", L"Esencia de agua", 1448, 50, 27, L"Frondavil", npc = 7132, punto = "aproximado" },
  { 55, 57, L"Sirocoso", L"Esencia de aire", 1451, 23.6, 23.1, "Silithus", npc = 11744, punto = "aproximado" },
  { 52, 53, L"Desollador de musgo Alabeo (7100)", L"Esencia de vida", 1448, nil, nil, L"Frondavil", npc = 7100, punto = "zona" },
  { 52, 53, L"Traidor Fuego de Jade (7108)", L"Tela vil", 1448, nil, nil, L"Frondavil", npc = 7108, punto = "zona" },
}

------------------------------------------------------------------------
-- Profesiones: por id de habilidad, consejos por tramos de habilidad { desde, texto }
------------------------------------------------------------------------
local PROF = {
  { id = 186, n = "Minería", ing = "Mining", tramos = {
    { 1, L"Cobre (Dun Morogh, Durotar, Elwynn): compara mineral y barras para Herrería e Ingeniería." },
    { 65, L"Estaño y plata (Laderas de Trabalomas, Sierra Espolón): consulta precios y demanda." },
    { 125, L"Hierro y oro (Tierras Altas de Arathi, Desolace): materiales de fabricación; compara mineral y barras." },
    { 175, L"Mitril y verdinita (Tierras Inhóspitas, Tanaris): compara precios antes de fundir." },
    { 245, L"Torio (Cráter de Un'Goro, Las Estepas Ardientes): torio y las piedras preciosas que salen de él." } } },
  { id = 182, n = "Herboristería", ing = "Herbalism", tramos = {
    { 1, L"Flor de paz y hojaplata: materiales para recetas iniciales de Alquimia." },
    { 70, L"Raíz de tierra, Brezospina y Sangrerregia: pociones de salud y de maná." },
    { 160, L"Hierba cardenal y Flor de khadgar: materiales para recetas de nivel medio." },
    { 230, L"Sansam dorado, Hoja de sueño y Muérdago de montaña (Un'Goro, Frondavil): para frascos y pociones de banda." } } },
  { id = 393, n = "Desuello", ing = "Skinning", tramos = {
    { 1, L"Cuero ligero: bestias que admitan Desuello en zonas iniciales." },
    { 100, L"Cuero medio y pesado (Tierras Altas de Arathi, Los Humedales)." },
    { 200, L"Cuero grueso (Feralas, Tanaris): material de Peletería." },
    { 250, L"Cuero basto y cuero de demosaurio (este último en Un'Goro): verifica habilidad y dificultad." } } },
  { id = 197, n = "Sastrería", ing = "Tailoring", tramos = {
    { 1, L"Bolsas de lino y lana: compara coste de telas e hilo con el precio de venta." },
    { 175, L"Bolsas de tejido mágico y piezas verdes para desencantar." },
    { 230, L"Paño lunar: Sastrería 230, 2 telas viles, reutilización de 95 h; requiere patrón y fuente lunar." },
    { 260, L"Bolsas de paño rúnico: comprueba receta, materiales y margen. Paño lunar: Sastrería 230, 2 telas viles, reutilización de 95 h; requiere patrón y fuente lunar." } } },
  { id = 164, n = "Herrería", ing = "Blacksmithing", tramos = {
    { 1, L"Piedras de afilar y de peso: comprueba costes y demanda." },
    { 200, L"Piedras de afilar densas y piezas de mitril para desencantar." },
    { 275, L"Armas y armaduras de torio por encargo; arcanita si alguien la transmuta." } } },
  { id = 171, n = "Alquimia", ing = "Alchemy", tramos = {
    { 1, L"Pociones de salud y maná: compara materiales, viales y precio de venta." },
    { 200, L"Pociones de maná superiores y elixires de banda." },
    { 275, L"Arcanita o Legionite: reutilización compartida de 47 h; requiere receta. Compara los materiales antes de elegir." } } },
  { id = 333, n = "Encantamiento", ing = "Enchanting", tramos = {
    { 1, L"Vende polvos y esencias de desencantar lo verde que no uses." },
    { 150, L"Encantamientos por encargo en las ciudades: pide los materiales y cobra la mano de obra." },
    { 250, L"Fragmentos grandes y encantamientos de arma: compara materiales y valor del objeto antes de desencantar." } } },
  { id = 202, n = "Ingeniería", ing = "Engineering", tramos = {
    { 1, L"Munición y miras para cazadores." },
    { 150, L"Dinamita y bombas: verifica requisitos del comprador y si se pueden comerciar." },
    { 250, L"Munición de torio, miras y armas: comprueba receta, especialización y posibilidad de venta." } } },
  { id = 165, n = "Peletería", ing = "Leatherworking", tramos = {
    { 1, L"Kits de armadura: compara materiales y precio de venta." },
    { 200, L"Kits de armadura gruesos y piezas para desencantar." },
    { 250, L"Sal de roca profunda refinada: Peletería 250, sal de roca profunda y salero; reutilización de 71 h." },
    { 275, L"Piezas de demosaurio y armaduras de banda por encargo. Sal de roca profunda refinada: Peletería 250, sal de roca profunda y salero; reutilización de 71 h." } } },
  { id = 185, n = "Cocina", ing = "Cooking", tramos = {
    { 1, L"Comida con bonificaciones: comprueba receta, ingredientes y demanda." },
    { 225, L"Pescado y comida de estadísticas para las bandas." } } },
  { id = 356, n = "Pesca", ing = "Fishing", tramos = {
    { 1, L"Pescado para los cocineros y pescado aceitoso para los alquimistas." },
    { 225, L"Anguilas de escama pétrea: para los frascos y las pociones de banda." } } },
}

local function MisProfesiones()
  local r, conflictos, parcial = {}, {}, false
  local datos = Consulta(GL.Habilidades)
  if type(datos) ~= "table" or next(datos) == nil then return r, "no" end
  for _, h in pairs(datos) do
    if (issecretvalue and issecretvalue(h)) or type(h) ~= "table" then parcial = true
    else
      local id, nombre = Num(h.id), h.n
      if issecretvalue and issecretvalue(nombre) then nombre = nil end
      local pID, pNombre
      for _, p in ipairs(PROF) do
        if id == p.id then pID = p end
        if nombre == p.n or nombre == p.ing then pNombre = p end
      end
      local p = pID or pNombre
      if p then
        local rango = Num(h.rango)
        if (pID and pNombre and pID ~= pNombre) or not rango or rango < 1 or rango % 1 ~= 0 or rango > 1000 then
          parcial = true
          conflictos[p.id] = true
          if pNombre then conflictos[pNombre.id] = true end
        elseif r[p.id] and r[p.id] ~= rango then
          parcial = true; conflictos[p.id] = true
        else r[p.id] = rango end
      elseif not id and type(nombre) ~= "string" then parcial = true end
    end
  end
  for id in pairs(conflictos) do r[id] = nil end
  return r, parcial and "parcial" or "ok"
end

------------------------------------------------------------------------
-- Subastas: importes totales del mismo lote, en cobre. Sin API ni escrituras.
------------------------------------------------------------------------
local CAMPOS_SUBASTA = {
  { "venta", L"Venta bruta" }, { "materiales", L"Materiales o compra" },
  { "otros", L"Otros gastos" }, { "comision", L"Comisión" },
  { "depositos", L"Depósitos perdidos" },
}
local MAX_IMPORTE = 1000000000000 -- límite defensivo por campo, no límite del juego
local function ImporteSubasta(v)
  if issecretvalue and issecretvalue(v) then return nil end
  if type(v) == "string" then
    v = v:match("^%s*(%d+)%s*$")
    if not v or #v > 13 then return nil end
    v = tonumber(v)
  end
  if type(v) ~= "number" or v ~= v or v < 0 or v > MAX_IMPORTE or v % 1 ~= 0 then return nil end
  return v
end
local function CalcularSubasta(datos)
  if (issecretvalue and issecretvalue(datos)) or type(datos) ~= "table" then return nil, "datos" end
  local v = {}
  for _, campo in ipairs(CAMPOS_SUBASTA) do
    local clave = campo[1]
    local n = ImporteSubasta(rawget(datos, clave))
    if n == nil then return nil, clave end
    v[clave] = n
  end
  local costes = v.materiales + v.otros + v.comision + v.depositos
  return { bruto = v.venta, costes = costes, neto = v.venta - costes }
end
GL.CalcularSubastaA08 = CalcularSubasta

-- Metas personales: tres importes simultáneos, en cobre, independientes de la reserva.
local METAS_PERSONALES = { {"equipo", L"Equipo de nivel 60"}, {"consumibles", L"Consumibles de banda"}, {"otra", L"Otra meta personal"} }
local function LeerMetasPersonales(datos)
  if issecretvalue and issecretvalue(datos) then return nil end
  if datos == nil then return {} end
  if type(datos) ~= "table" then return nil end
  local resultado = {}
  for _, campo in ipairs(METAS_PERSONALES) do
    local k = campo[1]
    local v = rawget(datos, k)
    if issecretvalue and issecretvalue(v) then return nil, k end
    if v ~= nil then
      local n = ImporteSubasta(v)
      if n == nil then return nil, k end
      if n > 0 then resultado[k] = n end
    end
  end
  return resultado
end
local function CalcularMetasPersonales(datos, saldo, reserva)
  local metas = LeerMetasPersonales(datos)
  if not metas then return nil end
  local total, cantidad = 0, 0
  for _, campo in ipairs(METAS_PERSONALES) do
    local v = metas[campo[1]]
    if v then total, cantidad = total + v, cantidad + 1 end
  end
  local r = {total=total, cantidad=cantidad}
  saldo, reserva = Cobre(saldo), Cobre(reserva)
  if saldo ~= nil and reserva ~= nil then
    r.disponible = math.max(0, saldo - reserva)
    r.falta = math.max(0, total - r.disponible)
    r.sobra = math.max(0, r.disponible - total)
    if total > 0 then r.progreso = math.min(1, r.disponible / total) end
  end
  return r
end
local function GuardarMetasPersonales(db, datos)
  if (issecretvalue and (issecretvalue(db) or issecretvalue(datos))) or type(db) ~= "table" or type(datos) ~= "table" then return false end
  local metas = LeerMetasPersonales(datos)
  if not metas then return false end
  db.metasPersonalesA08 = metas
  return true
end
GL.CalcularMetasPersonalesA08 = CalcularMetasPersonales
GL.GuardarMetasPersonalesA08 = GuardarMetasPersonales

------------------------------------------------------------------------
-- Panel
------------------------------------------------------------------------
local panel, ui = nil, { metas = {} }
local function Pestana()
  local p = DB().pestanaOro
  if p == "farmear" or p == "profesiones" or p == "subastas" or p == "metas" then return p end
  return "ahorro"
end

local function RefrescarSubastas()
  local datos = {}
  for _, campo in ipairs(CAMPOS_SUBASTA) do
    datos[campo[1]] = ui.camposSubasta[campo[1]]:GetText()
  end
  local r = CalcularSubasta(datos)
  if not r then
    ui.resultadoSubasta:SetText(L"Completa los cinco importes en cobre; escribe 0 solo si ese coste es cero.")
    return
  end
  local signo = r.neto < 0 and "-" or (r.neto > 0 and "+" or "")
  ui.resultadoSubasta:SetText(L"Costes totales (cobre): " .. string.format("%.0f", r.costes) .. "\n" ..
    L"Resultado del lote (cobre): " .. signo .. string.format("%.0f", math.abs(r.neto)))
end

local function CrearSubastas()
  local f = CreateFrame("Frame", nil, panel)
  ui.subastas, ui.camposSubasta = f, {}
  f:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -52)
  f:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
  f:Hide()
  local texto = GL.Texto(f, "GameFontHighlightSmall")
  texto:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  texto:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  texto:SetText(L"Cálculo manual: importes totales del mismo lote en cobre (1 oro = 10000 cobre). No son precios en directo.")
  local anterior = texto
  for _, campo in ipairs(CAMPOS_SUBASTA) do
    local fila = CreateFrame("Frame", nil, f)
    fila:SetHeight(26)
    fila:SetPoint("TOPLEFT", anterior, "BOTTOMLEFT", 0, -3)
    fila:SetPoint("RIGHT", f, "RIGHT", 0, 0)
    local e = CreateFrame("EditBox", nil, fila, BackdropTemplateMixin and "BackdropTemplate" or nil)
    e:SetSize(106, 20); e:SetPoint("RIGHT", fila, "RIGHT", 0, 0)
    e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
    e:SetTextInsets(5, 5, 0, 0)
    if GL.Caja and GL.COLOR then GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end
    e:SetText("")
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    ui.camposSubasta[campo[1]] = e
    local label = GL.Texto(fila, "GameFontHighlightSmall")
    label:SetPoint("LEFT", fila, "LEFT", 0, 0)
    label:SetPoint("RIGHT", e, "LEFT", -5, 0)
    label:SetText(campo[2]); label:SetJustifyH("LEFT")
    anterior = fila
  end
  ui.resultadoSubasta = GL.Texto(f, "GameFontHighlightSmall")
  ui.resultadoSubasta:SetPoint("TOPLEFT", anterior, "BOTTOMLEFT", 0, -6)
  ui.resultadoSubasta:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  local nota = GL.Texto(f, "GameFontHighlightSmall")
  nota:SetPoint("TOPLEFT", ui.resultadoSubasta, "BOTTOMLEFT", 0, -5)
  nota:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  nota:SetText(C.GRIS .. L"Incluye el valor de tus materiales; no restes depósitos devueltos. Usa la comisión de tu subasta. Una venta prevista no es beneficio realizado." .. C.FIN)
  for _, e in pairs(ui.camposSubasta) do e:SetScript("OnTextChanged", RefrescarSubastas) end
  f:SetScript("OnHide", function() for _, e in pairs(ui.camposSubasta) do e:ClearFocus() end end)
  RefrescarSubastas()
end

-- Los campos solo se escriben en SavedVariables mediante Guardar.
local function RefrescarMetasPersonales()
  local db = DB()
  local datos
  -- Una tabla guardada dañada no equivale a no tener metas.
  if type(db) == "table" then datos = db.metasPersonalesA08 end
  local reserva
  if type(db) == "table" and db.reservaOro == true then reserva = Consulta(GL.ReservaOro, true) else reserva = 0 end
  local r = CalcularMetasPersonales(datos, Consulta(GetMoney), reserva)
  local fmt = function(v) return string.format("%.0f", v) end
  local texto
  if not r then texto = L"Metas guardadas inválidas; corrige los importes y guarda."
  elseif r.cantidad == 0 then texto = L"Sin metas personales guardadas."
  else
    texto = L"Meta conjunta (cobre): " .. fmt(r.total)
    if r.disponible == nil then texto = texto .. "\n" .. L"Saldo o reserva no disponible."
    else
      texto = texto .. "\n" .. L"Disponible tras reserva (cobre): " .. fmt(r.disponible) .. "\n" ..
        L"Falta para tus metas (cobre): " .. fmt(r.falta) .. " · " .. math.floor(r.progreso * 100) .. "%"
    end
  end
  ui.resultadoMetas:SetText(texto)
end
local function CargarMetasPersonales()
  local db = DB()
  local datos
  if type(db) == "table" then datos = db.metasPersonalesA08 end
  local metas = LeerMetasPersonales(datos)
  for _, campo in ipairs(METAS_PERSONALES) do
    local v = metas and metas[campo[1]]
    ui.camposMetas[campo[1]]:SetText(v and string.format("%.0f", v) or "")
  end
  ui.estadoMetas:SetText("")
end
local function CrearMetasPersonales()
  local f = CreateFrame("Frame", nil, panel)
  ui.personales, ui.camposMetas = f, {}
  f:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -52)
  f:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
  f:Hide()
  local intro = GL.Texto(f, "GameFontHighlightSmall")
  intro:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0); intro:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  intro:SetText(L"Metas por personaje en cobre (1 oro = 10000 cobre). 0 elimina una meta. No incluyas gastos ya reservados.")
  local anterior = intro
  for _, campo in ipairs(METAS_PERSONALES) do
    local fila = CreateFrame("Frame", nil, f); fila:SetHeight(26)
    fila:SetPoint("TOPLEFT", anterior, "BOTTOMLEFT", 0, -3); fila:SetPoint("RIGHT", f, "RIGHT", 0, 0)
    local e = CreateFrame("EditBox", nil, fila, BackdropTemplateMixin and "BackdropTemplate" or nil)
    e:SetSize(106, 20); e:SetPoint("RIGHT", fila, "RIGHT", 0, 0)
    e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlightSmall); e:SetTextInsets(5, 5, 0, 0)
    if GL.Caja and GL.COLOR then GL.Caja(e, {0,0,0,0.4}, GL.COLOR.botonBorde) end
    e:SetText(""); e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    ui.camposMetas[campo[1]] = e
    local label = GL.Texto(fila, "GameFontHighlightSmall")
    label:SetPoint("LEFT", fila, "LEFT", 0, 0); label:SetPoint("RIGHT", e, "LEFT", -5, 0)
    label:SetText(campo[2]); label:SetJustifyH("LEFT"); anterior = fila
  end
  ui.guardarMetas = GL.CrearBoton(f, L"Guardar metas", function()
    local datos = {}
    for _, campo in ipairs(METAS_PERSONALES) do
      local t = ui.camposMetas[campo[1]]:GetText()
      -- Vacío significa sin meta, no un coste de fabricación desconocido.
      if (issecretvalue and issecretvalue(t)) or type(t) ~= "string" then
        ui.estadoMetas:SetText(L"Importes inválidos; no se han guardado cambios."); return
      end
      if t:match("^%s*$") then t = "0" end
      datos[campo[1]] = t
    end
    local ok = GuardarMetasPersonales(DB(), datos)
    ui.estadoMetas:SetText(ok and L"Metas guardadas." or L"Importes inválidos; no se han guardado cambios.")
    if ok then RefrescarMetasPersonales() end
  end, nil, 20)
  ui.guardarMetas:SetWidth(120); ui.guardarMetas:SetPoint("TOPLEFT", anterior, "BOTTOMLEFT", 0, -5)
  ui.estadoMetas = GL.Texto(f, "GameFontHighlightSmall")
  ui.estadoMetas:SetPoint("TOPLEFT", ui.guardarMetas, "BOTTOMLEFT", 0, -5); ui.estadoMetas:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  ui.resultadoMetas = GL.Texto(f, "GameFontHighlightSmall")
  ui.resultadoMetas:SetPoint("TOPLEFT", ui.estadoMetas, "BOTTOMLEFT", 0, -5); ui.resultadoMetas:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  local nota = GL.Texto(f, "GameFontHighlightSmall")
  nota:SetPoint("TOPLEFT", ui.resultadoMetas, "BOTTOMLEFT", 0, -5); nota:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  nota:SetText(C.GRIS .. L"Solo planificación: estas metas no bloquean compras ni reservan oro. El saldo se comparte entre todas." .. C.FIN)
  f:SetScript("OnHide", function() for _, e in pairs(ui.camposMetas) do e:ClearFocus() end end)
end

local function FilasFarmear()
  local nv, filas = Nivel(), {}
  local fac = Consulta(UnitFactionGroup, "player")
  local cerca, resto = {}, {}
  for _, s in ipairs(SITIOS) do
    local aqui = nv and ((nv == 60 and s[1] >= 50) or (nv < 60 and nv >= s[1] - 2 and nv <= s[2] + 3))
    table.insert(aqui and cerca or resto, s)
  end
  local function Fila(s, aqui)
    local destino, aviso
    if s[6] ~= nil and s[7] ~= nil then
      destino = { m = s[5], x = s[6], y = s[7], z = s[8], n = s[3] .. " (" .. s[8] .. ")" }
      aviso = s.punto == "aproximado" and L"Punto aproximado; verifica el lugar en el mapa." or L"Punto heredado de Classic; pendiente de verificar en Forever."
    else aviso = L"Solo zona; coordenadas pendientes de confirmar." end
    if s[5] == 1436 and fac ~= "Alliance" then aviso = aviso .. " " .. L"Zona de inicio de la Alianza; evita guardias hostiles." end
    if s[5] == 1413 and fac ~= "Horde" then aviso = aviso .. " " .. L"Zona de inicio de la Horda; evita guardias hostiles." end
    table.insert(filas, { titulo = aqui or nil, texto = s[3] .. C.GRIS .. "  (" .. s[1] .. "-" .. s[2] .. ")" .. C.FIN,
      detalle = s[4] .. " · " .. s[8], destino = destino,
      ayudaTitulo = s[3], ayudaTexto = s[4] .. ".\n" .. s[8] .. (destino and (" " .. s[6] .. ", " .. s[7]) or "") .. "\n" .. aviso })
  end
  for _, s in ipairs(cerca) do Fila(s, true) end
  for _, s in ipairs(resto) do Fila(s, false) end
  local cab = L"Sitios de farmeo por nivel; a nivel 60 se priorizan enemigos de nivel 50 o superior. Los botines y puntos son orientativos: comprueba disponibilidad, costes y precios en Forever."
  if not nv then cab = L"Nivel del personaje no disponible." .. " " .. cab end
  return filas, cab
end

local function FilasProfesiones()
  local mias, estado = MisProfesiones()
  local filas = {}
  local function Poner(p, rango)
    local tengo = rango ~= nil
    table.insert(filas, { titulo = true, hecha = tengo or nil,
      texto = L(p.n) .. (tengo and (C.GRIS .. L"  · tienes " .. rango .. C.FIN) or ""), ayudaTitulo = L(p.n) })
    for i, t in ipairs(p.tramos) do
      local siguiente = p.tramos[i + 1]
      local ahora = tengo and rango >= t[1] and (not siguiente or rango < siguiente[1])
      table.insert(filas, { texto = (ahora and (GL.Icono("▶") .. " ") or "") .. L"Desde " .. t[1], detalle = t[2],
        ayudaTitulo = L(p.n) .. " " .. t[1] .. "+", ayudaTexto = t[2] })
    end
  end
  for _, p in ipairs(PROF) do if mias[p.id] then Poner(p, mias[p.id]) end end
  for _, p in ipairs(PROF) do if not mias[p.id] then Poner(p, nil) end end
  local cab = L"Oportunidades por habilidad (no garantizan ventas). Tus profesiones detectadas primero; ▶ indica tramo orientativo, no receta aprendida. Comprueba materiales, requisitos y precios."
  if estado == "no" then cab = L"Lectura de profesiones no disponible; no se puede confirmar cuáles tienes." .. " " .. cab
  elseif estado == "parcial" then cab = L"Lectura de profesiones parcial; las marcas pueden estar incompletas." .. " " .. cab end
  return filas, cab
end

local function RefrescarAhorro()
  -- 10.1.1 (C18, Alpha 7, refactorización): las partes de la pestaña Ahorro tienen nombre propio. Los bloques no
  -- cambian, solo su sangría. Van dentro de RefrescarAhorro porque dos pruebas históricas de Codex copian esta
  -- función entera por su texto (R4) y el bloque de la reserva (auditoría 1001) y los ejecutan solos.
  -- Saldo de la cuenta y variación de esta sesión.
  local function PintarCuenta(oro)
    local total, n = 0, 0
    local pjs = type(GuiaAventureroCuenta) == "table" and type(GuiaAventureroCuenta.personajes) == "table" and GuiaAventureroCuenta.personajes or {}
    local parcial = false
    for _, p in pairs(pjs) do
      local saldo = type(p) == "table" and Cobre(p.oro)
      if saldo ~= nil and saldo ~= false and saldo <= 9007199254740991 - total then
        total, n = total + saldo, n + 1
      else parcial = true end
    end
    local ses = Consulta(GL.SesionActual)
    local lineas = {}
    if n > 1 then
      local etiqueta = parcial and L"Oro registrado en la cuenta: " or (L"En la cuenta (" .. n .. L" personajes): ")
      table.insert(lineas, etiqueta .. C.AMARILLO .. Dinero(total) .. C.FIN)
    end
    local t = type(ses) == "table" and Num(ses.t)
    local delta = type(ses) == "table" and Num(ses.oro)
    if oro ~= nil and t and t >= 0 and delta and delta % 1 == 0 then
      local signo = delta < 0 and "-" or "+"
      local ritmo = t >= 300 and Num(math.floor(math.abs(delta) / t * 3600)) or nil
      table.insert(lineas, L"Esta sesión: " .. (delta >= 0 and C.VERDE or "|cffff7070") .. signo .. Dinero(math.abs(delta)) .. C.FIN ..
        (ritmo and (C.GRIS .. "  (" .. signo .. Dinero(ritmo) .. L" por hora)" .. C.FIN) or "") .. C.GRIS .. L" · variación del saldo, no beneficio|r")
    else
      table.insert(lineas, L"Sin datos de esta sesión.")
    end
    ui.cuenta:SetText(table.concat(lineas, "\n"))
  end
  -- Metas de la guía validadas, y lo que falta (nil si no se pueden calcular).
  local function LeerMetas(oro)
    local metas, falta
    if oro ~= nil and GL.MetasAhorro then
      local ok, m, f = pcall(GL.MetasAhorro, true)
      if ok then metas, falta = m, f end
    end
    if type(metas) == "table" then
      for _, m in ipairs(metas) do
        if type(m) ~= "table" or type(m.o) ~= "number" or m.o ~= m.o or m.o < 0 or m.o >= math.huge
          or (m.tengo ~= nil and (type(m.tengo) ~= "number" or m.tengo ~= m.tengo or m.tengo < 0 or m.tengo >= math.huge)) then
          metas = nil; break
        end
      end
    end
    if type(metas) ~= "table" or type(falta) ~= "number" or falta ~= falta or falta < 0 or falta >= math.huge then
      metas = {}
      ui.falta:SetText(L"Metas no disponibles")
    else
      ui.falta:SetText(falta > 0 and (L"Te faltan " .. C.AMARILLO .. math.ceil(falta) .. L" de oro" .. C.FIN) or (C.VERDE .. L"Tienes lo que necesitas" .. C.FIN))
    end
    return metas, falta
  end
  -- Total, reservado, disponible y presupuesto para compras automáticas.
  local function PintarPresupuesto(oro)
    -- R4: misma reserva estricta que el instructor, aunque la tarjeta esté oculta.
    local reserva = Consulta(GL.ReservaOro, true)
    if DB().reservaOro ~= true then reserva = 0 end
    local disponible
    if oro ~= nil and Cobre(reserva) ~= nil then
      disponible = math.max(0, oro - reserva)
    end
    local consejo = {}
    -- rc2 (Q14): oro total, reservado y disponible, separados (la reserva solo cuenta si está activa).
    -- R4: con la reserva activa y desconocida no se enseña el saldo como disponible (ni el total): no sale la línea.
    if oro ~= nil and (DB().reservaOro ~= true or Cobre(reserva) ~= nil) then
      local reservado = (DB().reservaOro == true and Cobre(reserva) ~= nil) and math.min(oro, reserva) or 0
      consejo[#consejo + 1] = L"Total: " .. Dinero(oro) .. "  ·  " .. L"Reservado: " .. Dinero(reservado) .. "  ·  " .. L"Disponible: " .. Dinero(oro - reservado)
    end
    consejo[#consejo + 1] = L"Presupuesto para compras automáticas: " .. (disponible ~= nil and Dinero(disponible) or L"No disponible")
    if DB().reservaOro == true then
      consejo[#consejo + 1] = L"Reserva objetivo: " .. (disponible ~= nil and Dinero(reserva) or L"No disponible")
    else
      consejo[#consejo + 1] = L"Reserva automática de oro inactiva"
    end
    consejo[#consejo + 1] = L"Las compras manuales pueden utilizar todo tu oro."
    ui.consejo:SetText(C.GRIS .. table.concat(consejo, "\n") .. C.FIN)
  end
  -- Filas de metas (guía, montura incluida y propias) y el botón de ocultar las completadas.
  local function FilasAhorro(oro, metas, falta)
    -- Alpha 16: metas propias detrás de las de la guía, con el oro que sobra tras ellas.
    local MP = GL.MetasPropias
    local propias = MP and MP.Leer(DB().metasPropias) or {}
    local oroLibre
    if oro ~= nil and type(falta) == "number" then
      oroLibre = oro / 10000
      for _, m in ipairs(metas) do if not m.hecho then oroLibre = oroLibre - (m.tengo or 0) end end
    end
    local faltaPropia
    if MP then propias, faltaPropia = MP.Calcular(propias, oroLibre) end
    if #propias > 0 and faltaPropia ~= nil and type(falta) == "number" then
      local total = falta + faltaPropia
      ui.falta:SetText(total > 0 and (L"Te faltan " .. C.AMARILLO .. math.ceil(total) .. L" de oro" .. C.FIN) or (C.VERDE .. L"Tienes lo que necesitas" .. C.FIN))
    end
    local filas = {}
    for _, m in ipairs(metas) do
      filas[#filas + 1] = m
      -- Montura incluida (0 oro) no entra en la reserva, pero puede editarse desde Ahorro.
      if m.k == "equitacion" and GL.PreciosAhorro and GL.PreciosAhorro().montura == 0 then
        filas[#filas + 1] = { k = "montura", n = NombreMetaAhorro("montura", L"Montura"), o = 0, tengo = 0 }
      end
    end
    for k, m in ipairs(propias) do m.propia = k; m.nPropias = #propias; filas[#filas + 1] = m end
    -- rc2 (Q11): ocultar las completadas solo en la vista (los cálculos ya están hechos y no cambian)
    -- rc2: por la tabla exportada, no por los locales (hay pruebas que ejecutan esta función extraída del archivo)
    local MP = GL.MetasPropias or {}
    local Progreso = MP.Progreso
    local ritmo = MP.Ritmo and MP.Ritmo() or nil
    local QoL = GL.QoL
    local ocultar = QoL and QoL.Pref("ocultarMetasHechas", false, "boolean") == true
    local ocultas = 0
    if ocultar then
      local vis = {}
      for _, m in ipairs(filas) do
        local hecho = Progreso and select(4, Progreso(m, ritmo))
        if hecho then ocultas = ocultas + 1 else vis[#vis + 1] = m end
      end
      filas = vis
    end
    if ui.ocultarHechas then
      ui.ocultarHechas.texto:SetText(ocultar and (L"Mostrar completadas" .. (ocultas > 0 and (" (" .. ocultas .. ")") or "")) or L"Ocultar completadas")
      ui.ocultarHechas:SetWidth(math.max(110, math.ceil(ui.ocultarHechas.texto:GetStringWidth() or 0) + 16))
    end
    return filas, propias, MP, Progreso, ritmo, QoL
  end
  -- Una fila nueva de meta: nombre, barra, valor y botones (quitar, subir, bajar, editar).
  local function CrearFila()
    local r = {}
    r.n = GL.Texto(ui.ahorro, "GameFontHighlight")
    r.barra = GL.CrearBarra(ui.ahorro, 1, 0.82, 0)
    r.barra:SetHeight(12)
    r.v = GL.Texto(ui.ahorro, "GameFontHighlightSmall", "RIGHT")
    if GL.CrearBoton then
      r.quitar = GL.CrearBoton(ui.ahorro, L"Quitar meta", function(self)
        if not (self.indice and self:IsVisible() and GL.MetasPropias) then return end
        -- rc2 (Q10): confirmar con el nombre; al aceptar se comprueba que la meta sigue siendo la misma
        local i, nombre, oroMeta = self.indice, self.nombre, self.oroMeta
        local function Quitar()
          local lista = GL.MetasPropias.Leer(DB().metasPropias)
          if not lista[i] or lista[i].n ~= nombre or lista[i].o ~= oroMeta then
            if GL.QoL then GL.QoL.Aviso(L"La meta ha cambiado; vuelve a abrirla.", "metas") end
            return
          end
          if GL.MetasPropias.Quitar(DB(), i) then
            if ui.formMeta.edicion then ui.formMeta:Hide() end
            if GL.QoL then GL.QoL.Aviso(L"Meta quitada: " .. nombre .. ".", "metas") end
            RefrescarAhorro()
          end
        end
        if not (GL.QoL and GL.QoL.Confirmar((L"¿Quitar la meta «%s»? No se puede deshacer."):format(nombre or "?"), Quitar)) then
          if GL.QoL then GL.QoL.Aviso(L"No se pudo pedir confirmación: la meta no se ha quitado.", "metas") end
        end
      end, nil, 20)
      -- rc2 (Q12): subir y bajar (solo metas propias)
      r.subir = GL.CrearBoton(ui.ahorro, GL.Icono and GL.Icono("▲") or "^", function(self)
        if self.indice and GL.MetasPropias.Mover(DB(), self.indice, -1) then RefrescarAhorro() end
      end, nil, 20)
      r.subir:SetWidth(22)
      r.bajar = GL.CrearBoton(ui.ahorro, GL.Icono and GL.Icono("▼") or "v", function(self)
        if self.indice and GL.MetasPropias.Mover(DB(), self.indice, 1) then RefrescarAhorro() end
      end, nil, 20)
      r.bajar:SetWidth(22)
      if GL.Ayuda then
        GL.Ayuda(r.subir, L"Subir meta", L"Cambia el orden de tus metas. El oro que sobra se asigna en este orden; no cambia la reserva automática.")
        GL.Ayuda(r.bajar, L"Bajar meta", L"Cambia el orden de tus metas. El oro que sobra se asigna en este orden; no cambia la reserva automática.")
      end
      r.quitar:SetWidth(88)
      r.editar = GL.CrearBoton(ui.ahorro, L"Editar", function(self)
        if not self:IsVisible() or not self.meta then return end
        local fm, t = ui.formMeta, self.meta
        fm.edicion = { propia = t.propia, k = t.k, n = t.n, o = t.o }
        fm.nombre:SetText(t.n); fm.oro:SetText(tostring(t.o)); fm.estado:SetText("")
        fm:Show(); RefrescarAhorro()
        local d = ui.despAhorro
        if d then d.pos = d.necesario; d:Ajustar(d.necesario) end
        fm.nombre:SetFocus()
      end, nil, 20)
      r.editar:SetWidth(60)
      if GL.Ayuda then GL.Ayuda(r.editar, L"Editar meta", L"Cambia el nombre o el importe de esta meta propia, sin cambiar su orden. No mueve oro.") end   -- 10.1.1 (C16 U-06)
      if GL.Ayuda then GL.Ayuda(r.quitar, L"Quitar esta meta", L"Tus metas: solo para planificar; no reservan oro para las compras automáticas.") end
    end
    return r
  end
  -- Coloca y rellena una fila (o la oculta si no hay meta); devuelve la altura siguiente.
  local function ColocarFila(r, m, y, ALTO_FILA, Progreso, ritmo, QoL)
    local propia = m and m.propia
    local editable = m and (propia or CLAVES_SERIE[m.k])
    r.n:ClearAllPoints(); r.n:SetPoint("TOPLEFT", ui.ahorro, "TOPLEFT", 0, y)
    if r.quitar then r.quitar:ClearAllPoints(); r.quitar:SetPoint("TOPRIGHT", ui.ahorro, "TOPRIGHT", 0, y + 1) end
    r.v:ClearAllPoints(); r.barra:ClearAllPoints()
    if r.editar then
      r.editar:ClearAllPoints()
      if propia and r.subir then
        r.bajar:ClearAllPoints(); r.bajar:SetPoint("RIGHT", r.quitar, "LEFT", -4, 0)
        r.subir:ClearAllPoints(); r.subir:SetPoint("RIGHT", r.bajar, "LEFT", -2, 0)
        r.editar:SetPoint("RIGHT", r.subir, "LEFT", -4, 0)
      elseif propia then r.editar:SetPoint("RIGHT", r.quitar, "LEFT", -4, 0)
      else r.editar:SetPoint("TOPRIGHT", ui.ahorro, "TOPRIGHT", 0, y + 1) end
      GL.Mostrar(r.editar, editable ~= nil and editable ~= false)
      r.editar.meta = editable and { propia = propia, k = m.k, n = m.n, o = m.o } or nil
    end
    if editable and r.editar then
      r.n:SetPoint("RIGHT", r.editar, "LEFT", -8, 0)
      if r.n.SetWordWrap then r.n:SetWordWrap(true) end
      r.n:SetText(m.n)
      local altoNombre = math.max(20, math.ceil(r.n:GetStringHeight() or 0))
      local linea = y - altoNombre - 4
      r.v:SetPoint("TOPRIGHT", ui.ahorro, "TOPRIGHT", 0, linea)
      r.barra:SetPoint("TOPLEFT", ui.ahorro, "TOPLEFT", 0, linea - 1)
      r.barra:SetPoint("TOPRIGHT", r.v, "TOPLEFT", -8, -1)
      y = linea - 22
    else
      r.v:SetPoint("TOPRIGHT", ui.ahorro, "TOPRIGHT", 0, y)
      r.n:SetPoint("RIGHT", r.v, "LEFT", -8, 0)
      if r.n.SetWordWrap then r.n:SetWordWrap(false) end
      r.barra:SetPoint("TOPLEFT", ui.ahorro, "TOPLEFT", 0, y - 16)
      r.barra:SetPoint("TOPRIGHT", ui.ahorro, "TOPRIGHT", 0, y - 16)
      if m then y = y - ALTO_FILA end
    end
    r.n:SetJustifyH("LEFT")
    GL.Mostrar(r.n, m ~= nil); GL.Mostrar(r.v, m ~= nil); GL.Mostrar(r.barra, m ~= nil)
    if r.info and not m then r.info:Hide() end
    if r.quitar then GL.Mostrar(r.quitar, propia ~= nil); r.quitar.indice = propia; r.quitar.nombre = m and m.n; r.quitar.oroMeta = m and m.o end
    if r.subir then
      GL.Mostrar(r.subir, propia ~= nil); GL.Mostrar(r.bajar, propia ~= nil)
      r.subir.indice, r.bajar.indice = propia, propia
      if r.subir.SetEnabled then r.subir:SetEnabled(propia ~= nil and propia > 1); r.bajar:SetEnabled(propia ~= nil and propia < (m.nPropias or 0)) end
    end
    if m then
      r.n:SetText(m.n)
      r.barra:SetMinMaxValues(0, math.max(1, m.o)); r.barra:SetValue(m.tengo or 0)
      r.v:SetText(m.hecho and (C.VERDE .. L"ya lo tienes ✓" .. C.FIN) or ((m.tengo or 0) >= m.o and (C.VERDE .. m.o .. L" o" .. " " .. GL.Icono("✓") .. C.FIN))
        or (math.floor(m.tengo or 0) .. " / " .. m.o .. L" o"))
      -- rc2 (Q13/Q15): porcentaje, lo que falta y tiempo estimado al ritmo de la sesión, sobre la barra
      if not r.info then
        r.info = GL.Texto(r.barra, "GameFontHighlightSmall")
        r.info:SetPoint("CENTER", r.barra, "CENTER", 0, 0)
        GL.UnaLinea(r.info)
      end
      local pct, resto, eta, hecho
      if Progreso then pct, resto, eta, hecho = Progreso(m, ritmo) end
      if not pct then r.info:SetText("")
      elseif hecho then r.info:SetText("100%")
      else
        local tEta = eta and QoL and QoL.Duracion(eta)
        r.info:SetText(pct .. "%  ·  " .. L"faltan " .. (math.ceil(resto * 100) / 100) .. L" o" .. "  ·  " .. (tEta and ("~" .. tEta) or L"tiempo N/D"))
      end
      r.info:SetWidth(math.max(40, (tonumber(r.barra:GetWidth()) or 200) - 4))
      r.info:Show()
    end
    return y
  end
  -- Botones del pie, formulario y presupuesto, y el alto desplazable.
  local function ColocarPie(y, propias, MP)
    local yBotones = y - 6
    ui.precios:ClearAllPoints()
    ui.precios:SetPoint("TOPLEFT", ui.ahorro, "TOPLEFT", 0, yBotones)
    if ui.restablecerSerie then
      ui.restablecerSerie:ClearAllPoints()
      ui.restablecerSerie:SetPoint("TOPLEFT", ui.precios, "BOTTOMLEFT", 0, -4)
      if ui.restablecerSerie.SetEnabled then ui.restablecerSerie:SetEnabled(MP.SeriePersonalizada and MP.SeriePersonalizada() or false) end
      ui.ocultarHechas:ClearAllPoints()
      ui.ocultarHechas:SetPoint("LEFT", ui.restablecerSerie, "RIGHT", 6, 0)
    end
    local formulario = false
    if ui.anadirMeta and ui.formMeta and MP then
      ui.anadirMeta:ClearAllPoints()
      ui.anadirMeta:SetPoint("LEFT", ui.precios, "RIGHT", 6, 0)
      -- El formulario también debe caber en el ancho mínimo (380 px de ventana).
      ui.formMeta.nombre:SetWidth(math.max(80, math.min(150, ui.ahorro:GetWidth() - 172)))
      local lleno = #propias >= MP.MAX
      if lleno and ui.formMeta:IsShown() and not ui.formMeta.edicion then ui.formMeta:Hide() end
      if ui.anadirMeta.SetEnabled then ui.anadirMeta:SetEnabled(not lleno) end
      formulario = ui.formMeta:IsShown() and true or false
      if formulario then
        local fm = ui.formMeta
        fm.ambito:SetText(fm.edicion and fm.edicion.k and L"Meta de cuenta: el precio también modifica la reserva automática si está activa." or L"Meta de este personaje.")
        fm:SetHeight(76 + math.ceil(fm.estado:GetStringHeight() or 0) + math.ceil(fm.ambito:GetStringHeight() or 0))
      end
    end
    -- Con el formulario abierto no cabe todo: el presupuesto vuelve al cerrarlo.
    GL.Mostrar(ui.consejo, not formulario)
    ui.consejo:ClearAllPoints()
    ui.consejo:SetPoint("TOPLEFT", ui.restablecerSerie or ui.precios, "BOTTOMLEFT", 0, -12)
    ui.consejo:SetPoint("RIGHT", ui.ahorro, "RIGHT", 0, 0)
    if ui.despAhorro then
      local extra = formulario and (8 + ui.formMeta:GetHeight()) or (12 + math.ceil(ui.consejo:GetStringHeight() or 0))
      ui.despAhorro:Ajustar(-yBotones + ui.precios:GetHeight() + (ui.restablecerSerie and 22 or 0) + extra + 12)
    end
  end
  local oro = Cobre(Consulta(GetMoney))
  ui.oro:SetText(oro ~= nil and Dinero(oro) or L"No disponible")
  PintarCuenta(oro)
  local metas, falta = LeerMetas(oro)
  PintarPresupuesto(oro)
  local filas, propias, MP, Progreso, ritmo, QoL = FilasAhorro(oro, metas, falta)
  local ALTO_FILA = #filas > 4 and 30 or 40
  -- B1-UI-004: metas propias con acción explícita y una segunda línea de progreso.
  local y = -112
  for i = 1, math.max(#filas, #ui.metas) do
    local r, m = ui.metas[i], filas[i]
    if m and not r then
      r = CrearFila()
      ui.metas[i] = r
    end
    if r then y = ColocarFila(r, m, y, ALTO_FILA, Progreso, ritmo, QoL) end
  end
  ColocarPie(y, propias, MP)
end

local Refrescar
function Refrescar()
  if not panel or not panel:IsShown() then return end
  local p = Pestana()
  ui.pest.Marcar(p)
  if p ~= "ahorro" and ui.formMeta:IsShown() then ui.formMeta:Hide() end
  GL.Mostrar(ui.ahorro, p == "ahorro")
  GL.Mostrar(ui.cuerpo, p == "farmear" or p == "profesiones")
  GL.Mostrar(ui.subastas, p == "subastas")
  local abrirMetas = p == "metas" and not ui.personales:IsShown()
  GL.Mostrar(ui.personales, p == "metas")
  if p == "metas" then
    if abrirMetas then CargarMetasPersonales() end
    RefrescarMetasPersonales(); return
  end
  if p == "subastas" then RefrescarSubastas(); return end
  if p == "ahorro" then RefrescarAhorro(); return end
  if panel.incrustado103 and (p == "farmear" or p == "profesiones") then DB().pestanaOro = "ahorro"; return Refrescar() end   -- 10.2.4: están en la vista nueva
  local filas, cab
  if p == "farmear" then filas, cab = FilasFarmear() else filas, cab = FilasProfesiones() end
  ui.lista:Poner(filas, C.GRIS .. cab .. C.FIN)
end

local function CrearPanel()
  local frame = GL.frame
  if panel or not frame then return end
  panel = CreateFrame("Frame", nil, frame)
  panel:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -GL.ARRIBA)
  panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  panel:Hide()
  ui.titulo = GL.Texto(panel, "GameFontNormal")
  ui.titulo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
  ui.titulo:SetText(L"Oro")
  ui.pest = GL.CrearPestanas94(panel, { { "ahorro", L"Ahorro" }, { "farmear", L"Farmear" }, { "profesiones", L"Profesiones" }, { "subastas", L"Subastas" }, { "metas", L"Metas personales" } }, function(id)
    DB().pestanaOro = id; Refrescar()
  end, 104)
  ui.pest[1]:ClearAllPoints()
  for _, b in ipairs(ui.pest) do   -- 10.1.1 (C16 U-06): «Metas personales» no se distingue a simple vista de las metas de Ahorro
    if b.clave == "metas" and GL.Ayuda then
      GL.Ayuda(b, L"Metas personales", L"Importes en cobre que quieres reunir con este personaje (equipo, consumibles u otra meta). Solo para planificar: no reservan oro.")
    end
  end
  ui.pest[1]:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -22)
  -- Ahorro
  local a = CreateFrame("Frame", nil, panel)
  a:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -52)
  a:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -8, 0)
  ui.ahorro = a
  ui.despAhorro = GL.Desplazable(a)
  ui.despAhorro:Ajustar(0)
  local k = GL.Texto(a, "GameFontHighlightSmall")
  k:SetPoint("TOPLEFT", a, "TOPLEFT", 0, 0)
  k:SetText(C.GRIS .. L"TIENES AHORA" .. C.FIN)
  ui.oro = GL.Texto(a, "GameFontNormalLarge")
  ui.oro:SetPoint("TOPLEFT", a, "TOPLEFT", 0, -16)
  ui.cuenta = GL.Texto(a, "GameFontHighlightSmall")
  ui.cuenta:SetPoint("TOPLEFT", a, "TOPLEFT", 0, -42)
  ui.cuenta:SetPoint("RIGHT", a, "RIGHT", 0, 0)
  if ui.cuenta.SetSpacing then ui.cuenta:SetSpacing(2) end
  ui.metasTitulo = GL.Texto(a, "GameFontHighlightSmall")
  ui.metasTitulo:SetPoint("TOPLEFT", a, "TOPLEFT", 0, -90)
  ui.metasTitulo:SetText(C.GRIS .. L"TUS METAS DE AHORRO" .. C.FIN)
  ui.metasTitulo:SetPoint("RIGHT", a, "RIGHT", 0, 0); if ui.metasTitulo.SetWordWrap then ui.metasTitulo:SetWordWrap(false) end; ui.metasTitulo:SetJustifyH("LEFT")
  ui.falta = GL.Texto(a, "GameFontHighlightSmall", "RIGHT")
  ui.falta:SetPoint("TOPRIGHT", a, "TOPRIGHT", 0, -16)
  ui.precios = GL.CrearBoton(a, L"Cambiar precios", function()
    DB().pestanaAjustes = "datos"
    if GL.AbrirModo then GL.AbrirModo("opciones") end
  end, nil, 18)
  ui.precios:SetWidth(120)
  GL.Ayuda(ui.precios, L"Cambiar precios", L"Los precios de Equitación, montura y doble especialización están en Ajustes › Datos.")
  -- Alpha 16: añadir metas propias
  ui.anadirMeta = GL.CrearBoton(a, L"Añadir meta", function()
    if ui.formMeta:IsShown() then ui.formMeta:Hide() else
      ui.formMeta.nombre:SetText(""); ui.formMeta.oro:SetText(""); ui.formMeta.estado:SetText("")
      ui.formMeta:Show(); ui.formMeta.nombre:SetFocus()
    end
    RefrescarAhorro()
  end, nil, 18)
  ui.anadirMeta:SetWidth(110)
  GL.Ayuda(ui.anadirMeta, L"Añadir meta", L"Añade algo para lo que quieras ahorrar: nombre y oro." .. "\n" ..
    L"Tus metas: solo para planificar; no reservan oro para las compras automáticas.")
  -- rc2 (Q09): volver al nombre y precio de serie de las metas de la guía (con confirmación; sincroniza Ajustes)
  ui.restablecerSerie = GL.CrearBoton(a, L"Restablecer metas de serie", function()
    local function Hacer()
      if RestablecerMetasSerie() then
        if GL.Refrescar then pcall(GL.Refrescar) end
        local op = GL.modos and GL.modos.opciones
        if op and op.refrescar and op.panel and op.panel.IsShown and op.panel:IsShown() then pcall(op.refrescar) end
        if GL.QoL then GL.QoL.Aviso(L"Metas de serie restablecidas.", "metas") end
      end
      RefrescarAhorro()
    end
    if not (GL.QoL and GL.QoL.Confirmar(L"¿Restablecer el nombre y el precio de serie de Equitación, Montura y Doble especialización? Tus metas propias no cambian.", Hacer)) then
      if GL.QoL then GL.QoL.Aviso(L"No se pudo pedir confirmación: no se ha restablecido nada.", "metas") end
    end
  end, nil, 18)
  ui.restablecerSerie:SetWidth(170)
  GL.Ayuda(ui.restablecerSerie, L"Restablecer metas de serie", L"Vuelve al nombre y al precio de serie de Equitación, Montura y Doble especialización (los mismos de Ajustes › Datos). Pide confirmación.")
  -- rc2 (Q11)
  ui.ocultarHechas = GL.CrearBoton(a, L"Ocultar completadas", function()
    if GL.QoL then GL.QoL.PonerPref("ocultarMetasHechas", not (GL.QoL.Pref("ocultarMetasHechas", false, "boolean") == true) or nil) end
    RefrescarAhorro()
  end, nil, 18)
  ui.ocultarHechas:SetWidth(130)
  GL.Ayuda(ui.ocultarHechas, L"Ocultar completadas", L"Oculta o vuelve a mostrar las metas ya conseguidas. No las borra ni cambia los cálculos.")
  local fm = CreateFrame("Frame", nil, a)
  ui.formMeta = fm
  fm:SetHeight(44); fm:Hide()
  fm:SetPoint("TOPLEFT", ui.restablecerSerie, "BOTTOMLEFT", 0, -8)
  fm:SetPoint("RIGHT", a, "RIGHT", 0, 0)
  local function Caja(ancho)
    local e = CreateFrame("EditBox", nil, fm, BackdropTemplateMixin and "BackdropTemplate" or nil)
    e:SetSize(ancho, 20); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
    e:SetTextInsets(5, 5, 0, 0)
    if GL.Caja and GL.COLOR then GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus(); fm:Hide(); RefrescarAhorro() end)
    return e
  end
  fm.nombre = Caja(150); fm.nombre:SetPoint("TOPLEFT", fm, "TOPLEFT", 0, 0)
  if fm.nombre.SetMaxLetters then fm.nombre:SetMaxLetters(NOMBRE_META_MAX) end
  fm.oro = Caja(70); fm.oro:SetPoint("LEFT", fm.nombre, "RIGHT", 6, 0)
  if fm.oro.SetMaxLetters then fm.oro:SetMaxLetters(11) end
  local function Guardar()
    if not fm:IsVisible() then return end
    local t, ok, err = fm.edicion
    if t and t.propia then ok, err = EditarMetaPropia(DB(), t.propia, fm.nombre:GetText(), fm.oro:GetText(), t)
    elseif t and t.k then ok, err = EditarMetaSerie(t.k, fm.nombre:GetText(), fm.oro:GetText(), t)
    else ok, err = AnadirMetaPropia(DB(), fm.nombre:GetText(), fm.oro:GetText()) end
    if ok then
      if GL.QoL then GL.QoL.Aviso(t and L"Meta modificada." or L"Meta añadida.", "metas") end
      fm.nombre:ClearFocus(); fm.oro:ClearFocus(); fm:Hide()
    else
      fm.estado:SetText("|cffff7070" .. (err or "") .. "|r")
    end
    RefrescarAhorro()
  end
  fm.nombre:SetScript("OnEnterPressed", function() fm.oro:SetFocus() end)
  fm.nombre:SetScript("OnTabPressed", function() fm.oro:SetFocus() end)
  fm.oro:SetScript("OnEnterPressed", Guardar)
  fm.oro:SetScript("OnTabPressed", function() fm.nombre:SetFocus() end)
  fm.guardar = GL.CrearBoton(fm, L"Guardar meta", Guardar, nil, 20)
  fm.guardar:SetWidth(90); fm.guardar:SetPoint("LEFT", fm.oro, "RIGHT", 6, 0)
  fm.etiqueta = GL.Texto(fm, "GameFontHighlightSmall")
  fm.etiqueta:SetPoint("TOPLEFT", fm.nombre, "BOTTOMLEFT", 2, -3)
  fm.etiqueta:SetText(C.GRIS .. L"Nombre" .. C.FIN)
  fm.etiquetaOro = GL.Texto(fm, "GameFontHighlightSmall")
  fm.etiquetaOro:SetPoint("TOPLEFT", fm.oro, "BOTTOMLEFT", 2, -3)
  fm.etiquetaOro:SetText(C.GRIS .. L"Oro" .. C.FIN)
  fm.estado = GL.Texto(fm, "GameFontHighlightSmall")
  fm.cancelar = GL.CrearBoton(fm, L"Cancelar", function() fm:Hide(); RefrescarAhorro() end, nil, 20)
  fm.cancelar:SetWidth(90); fm.cancelar:SetPoint("TOPLEFT", fm, "TOPLEFT", 0, -42)
  fm.estado:SetPoint("TOPLEFT", fm.cancelar, "BOTTOMLEFT", 0, -4)
  fm.estado:SetPoint("RIGHT", fm, "RIGHT", 0, 0)
  fm.estado:SetText("")
  fm.ambito = GL.Texto(fm, "GameFontHighlightSmall")
  fm.ambito:SetPoint("TOPLEFT", fm.estado, "BOTTOMLEFT", 0, -3)
  fm.ambito:SetPoint("RIGHT", fm, "RIGHT", 0, 0)
  fm:SetScript("OnHide", function() fm.nombre:ClearFocus(); fm.oro:ClearFocus(); fm.edicion = nil end)
  ui.consejo = GL.Texto(a, "GameFontHighlightSmall")
  if ui.consejo.SetSpacing then ui.consejo:SetSpacing(2) end
  ui.consejo:SetText("")
  -- Farmear y Profesiones
  ui.cuerpo = CreateFrame("Frame", nil, panel)
  ui.cuerpo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -52)
  ui.cuerpo:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
  ui.lista = GL.CrearLista(ui.cuerpo)
  CrearSubastas()
  CrearMetasPersonales()
  panel:SetScript("OnHide", function() fm:Hide() end)
  local espera = 0
  panel:SetScript("OnUpdate", function(_, dt)
    if not panel:IsShown() then return end
    espera = espera + dt
    if espera >= 2 then espera = 0; if Pestana() == "ahorro" then RefrescarAhorro() elseif Pestana() == "metas" then RefrescarMetasPersonales() end end
  end)
  GL.modos.oro = { panel = panel, refrescar = Refrescar }
end

GL.perezosos = GL.perezosos or {}
GL.perezosos.oro = CrearPanel
GL.comandos = GL.comandos or {}
GL.comandos["oro"] = function() if GL.AbrirModo then if GL.MostrarVentanaCompletaR10 then GL.MostrarVentanaCompletaR10() elseif GL.frame then GL.frame:Show() end; GL.AbrirModo("oro") end end

-- Botón de la barra lateral, tras los de Mazmorras y bandas, Reputación... (antes que Mascotas y Grupo)
table.insert(GL.alIniciar, 1, function()
  local ui0 = GL.ui
  if not (ui0 and GL.BotonLateral and GL.frame) then return end
  if GL.LADO then GL.LADO.oro = true end
  local b = GL.BotonLateral("oro", L"Oro", "Interface\\Icons\\INV_Misc_Coin_01", L"Tu oro, el ahorro para la montura y la doble especialización, dónde farmear y qué vender con tus profesiones.", function()
    if DB().modo == "oro" then GL.AbrirModo(DB().modoGuia or "guia") else GL.AbrirModo("oro") end
  end)
  b:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", GL.LAT_X or (GL.RAIL - 36) / 2, ui0.yLateral or -300)
  ui0.yLateral = (ui0.yLateral or -300) - (GL.LAT_PASO or 34)
  table.insert(ui0.lado, b)
  if DB().cargarAlAbrir == false then CrearPanel() end
end)

GL.Oro103 = { Farmear = FilasFarmear, Sitios = SITIOS, Prof = PROF, Mias = MisProfesiones, Nivel = Nivel, Cobre = Cobre, NombreMeta = NombreMetaAhorro, ui = ui,
  EditarSerie = EditarMetaSerie, Precio = LeerPrecioSerie, Personales = METAS_PERSONALES, LeerPersonales = LeerMetasPersonales, CamposSubasta = CAMPOS_SUBASTA }   -- 10.2.4
GL._oro = { Farmear = FilasFarmear, Profesiones = FilasProfesiones, SITIOS = SITIOS, PROF = PROF, ui = ui }   -- para las pruebas

-- rc2: textos nuevos del bloque Oro y ahorro (Q09–Q15)
if GL.AnadirIngles then GL.AnadirIngles({
  ["Total: "] = "Total: ", ["Reservado: "] = "Reserved: ", ["Disponible: "] = "Available: ",
  ["Mostrar completadas"] = "Show completed", ["Ocultar completadas"] = "Hide completed",
  ["Oculta o vuelve a mostrar las metas ya conseguidas. No las borra ni cambia los cálculos."] =
    "Hides or shows again the goals already reached. It does not delete them or change the calculations.",
  ["Meta quitada: "] = "Goal removed: ",
  ["¿Quitar la meta «%s»? No se puede deshacer."] = "Remove the goal “%s”? This cannot be undone.",
  ["No se pudo pedir confirmación: la meta no se ha quitado."] = "Confirmation could not be requested: the goal was not removed.",
  ["Subir meta"] = "Move goal up", ["Bajar meta"] = "Move goal down",
  ["Cambia el orden de tus metas. El oro que sobra se asigna en este orden; no cambia la reserva automática."] =
    "Changes the order of your goals. Leftover gold is assigned in this order; it does not change the automatic reserve.",
  ["faltan "] = "left ", ["tiempo N/D"] = "time N/A",
  ["Restablecer metas de serie"] = "Reset default goals",
  ["Metas de serie restablecidas."] = "Default goals reset.",
  ["¿Restablecer el nombre y el precio de serie de Equitación, Montura y Doble especialización? Tus metas propias no cambian."] =
    "Reset the default name and price of Riding, Mount and Dual specialization? Your own goals do not change.",
  ["No se pudo pedir confirmación: no se ha restablecido nada."] = "Confirmation could not be requested: nothing was reset.",
  ["Vuelve al nombre y al precio de serie de Equitación, Montura y Doble especialización (los mismos de Ajustes › Datos). Pide confirmación."] =
    "Goes back to the default name and price of Riding, Mount and Dual specialization (the same as in Settings › Data). Asks for confirmation.",
}) end
