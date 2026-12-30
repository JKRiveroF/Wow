-- GuiaAventurero.lua
-- Guia de leveo 1-60 con rutas por facción para WoW Forever. Creado por JKRiveroF.
-- Cada ruta vive en Rutas\<Nombre>.lua y se registra en GuiaAventurero_Rutas.
-- Cliente moderno de Forever (interfaz 16001, Lua 5.1): self, C_Map, C_SkillInfo, C_QuestLog y GetPlayerFacing.
-- Los demas archivos (Opciones, Misiones, Instructor, Mapa) usan lo que este exporta en la tabla del addon (GL).

local _, GL = ...
if type(GL) ~= "table" then GL = {} end
GL.alIniciar = GL.alIniciar or {}      -- funciones que se llaman al cargar la ruta y crear las ventanas
GL.trasRefrescar = GL.trasRefrescar or {} -- funciones que se llaman despues de cada refresco
GL.comandos = GL.comandos or {}        -- subcomandos de /ga que añaden los otros archivos
GL.modos = GL.modos or {}
GL.tarjetasGuia = GL.tarjetasGuia or {}   -- 6.9: funciones (panel, y, ancho) -> alto, encima de la caja del paso              -- paneles extra de la ventana (por ejemplo "opciones")
GL.alReiniciar = GL.alReiniciar or {}  -- funciones que se llaman con /ga reset
GL.erroresCarga = GL.erroresCarga or {}
-- 9.1: errores de los módulos mientras juegas (los últimos 20, sin repetir), para /ga informe.
-- Devuelve si hay que avisar también en el chat (/ga depurar errores).
GL.erroresJuego = GL.erroresJuego or {}
function GL.Fallo(origen, err)
  local texto = tostring(origen or "?") .. ": " .. tostring(err)
  local lista = GL.erroresJuego
  for i = 1, #lista do
    if lista[i].texto == texto then lista[i].veces = lista[i].veces + 1; return GL.depurar end
  end
  table.insert(lista, { texto = texto, veces = 1, hora = (date and date("%H:%M")) or "?" })
  while #lista > 20 do table.remove(lista, 1) end
  return GL.depurar
end
-- 8.6: token de la raza del jugador. Los Skyborne (raza nueva de Forever, en las dos facciones) se reconocen por su
-- número de raza (95 Alianza, 96 Horda), por si el token del cliente no es "Skyborne".
function GL.Raza()
  if not UnitRace then return nil end
  local _, token, id = UnitRace("player")
  if id == 95 or id == 96 or (type(token) == "string" and token:lower():find("skyborne")) then return "Skyborne" end
  return token == "Undead" and "Scourge" or token
end
-- Solo marcos propios registrados antes de recibir los guardados. Si el esquema
-- es posterior, ni los módulos independientes ni sus relojes deben arrancar.
do
  local marcos = {}
  function GL.MarcoInicio(f)
    if marcos then marcos[f] = true end
    return f
  end
  function GL.CerrarRegistroInicio(suspender)
    if suspender and marcos then
      for f in pairs(marcos) do
        f:UnregisterAllEvents()
        f:SetScript("OnUpdate", nil)
      end
    end
    marcos = nil
  end
end
-- 7.9.6: registra un evento sin romper el archivo si el cliente no lo tiene (LEARNED_SPELL_IN_TAB ya no existe
-- en 1.60 y cortaba la carga de Pantalla.lua: por eso no salían los buffs). Se pueden dar varios nombres: vale el primero que exista.
function GL.Evento(frame, ...)
  GL.MarcoInicio(frame)
  for i = 1, select("#", ...) do
    local e = select(i, ...)
    local ok, registrado = pcall(frame.RegisterEvent, frame, e)
    -- Algunos clientes devuelven false en vez de lanzar un error. nil sigue siendo válido.
    if ok and registrado ~= false then return true end
  end
  table.insert(GL.erroresCarga, GL.L"evento que el juego no tiene: " .. table.concat({ ... }, " / "))
  return false
end
-- 9.8.1: igual, pero sin apuntarlo en «Fallos al cargar»: para eventos que solo sirven de refuerzo y que el cliente
-- 1.60.1 de Forever ya no tiene (TRADE_SKILL_UPDATE; los oficios se siguen viendo con TRADE_SKILL_SHOW, SKILL_LINES_CHANGED y CHAT_MSG_SKILL).
function GL.EventoOpcional(frame, ...)
  GL.MarcoInicio(frame)
  for i = 1, select("#", ...) do
    local ok, registrado = pcall(frame.RegisterEvent, frame, (select(i, ...)))
    if ok and registrado ~= false then return true end
  end
  return false
end

local AZUL = "|cff69ccf0"
local AMARILLO = "|cffffd100"
local VERDE = "|cff1eff00"
local GRIS = "|cffb4b4b8"   -- 8.9.5: más claro, se lee mejor sobre el fondo oscuro
local BLANCO = "|cffffffff"
local FIN = "|r"
local AUTOR = GL.L"Creado por JKRiveroF"

-- Texturas del juego y del addon
local RUTA_FLECHA = "Interface\\AddOns\\GuiaAventurero\\flecha"
local BLANCO8 = "Interface\\Buttons\\WHITE8X8"
local BORDE_VENTANA = "Interface\\Tooltips\\UI-Tooltip-Border"
local INTERROGANTE = "Interface\\Icons\\INV_Misc_QuestionMark"
local ICONO_HECHO = "Interface\\Buttons\\UI-CheckBox-Check"
local ICONO_LUGAR = "Interface\\Icons\\INV_Misc_Map_01"
local ICONO_ACCION = {
  A = "Interface\\GossipFrame\\AvailableQuestIcon",          -- recoger (!)
  C = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1",   -- objetivo (estrella)
  T = "Interface\\GossipFrame\\ActiveQuestIcon",             -- entregar (?)
}

-- Medidas (la ventana se redimensiona desde la esquina inferior derecha)
-- 10.0.1 (Quini): ventana más pequeña con el mismo contenido: 470×620 -> 400×490 (-33 %), barra lateral, cabecera,
-- subpestañas y márgenes más justos. Los tamaños guardados se reducen una vez en la misma proporción (CrearVentana).
local ANCHO, ALTO = 400, 490     -- 9.0: estilo moderno, con la barra lateral de iconos
local ANCHO_ANTES, ALTO_ANTES = 470, 620   -- 10.0.1: tamaño de serie hasta la 10.0.1 (para reducir los guardados)
local MIN_ANCHO, MIN_ALTO = 380, 460   -- 9.4: cabe el botón Oro con Mascotas y Grupo (10.0.1: con los botones de 24 px)
local MAX_ANCHO, MAX_ALTO = 900, 1100
local MARGEN = 8               -- margen derecho del contenido (9.0: el izquierdo es GL.IZQ, tras la barra lateral)
local ARRIBA, ABAJO = 42, 15   -- 10.0.1: 54, 20 -> 42, 14; 9.0: arriba solo va la barra de XP; abajo, el autor
local ALTO_SUB = 26            -- 10.0.1: 32 -> 26; fila de subpestañas (Personaje y Opciones), 9.0: selector segmentado
GL.RAIL = 42                   -- 9.0: ancho de la barra lateral de iconos (10.0.1: 52 -> 42)
GL.IZQ = GL.RAIL + 8           -- 9.0: margen izquierdo del contenido (10.0.1: 12 -> 8)
-- 10.0.1: botones de la barra lateral (antes 36×32, icono 20, cada 34 px)
GL.LAT_ANCHO, GL.LAT_ALTO, GL.LAT_ICONO, GL.LAT_PASO = 32, 24, 17, 26
GL.LAT_X = (GL.RAIL - GL.LAT_ANCHO) / 2
GL.LAT_PASO_MIN = 21   -- 10.2.4: el mínimo, con todos los botones y la ventana en su alto mínimo
GL.LAT_PASO_MAX = 38   -- 10.1.0 Alpha 17: con sitio, los botones de arriba se separan hasta este paso
-- Subpestañas (6.0.1): Personaje junta Talentos y Hechizos; Opciones (la rueda) junta Ajustes y Novedades.
local LADO = { reputacion = true, mazmorras = true, biblioteca = true, cuenta = true, coleccion = true }   -- 6.6/6.7: modos de los botones del lateral derecho
local GRUPOS = { clase = "personaje", talentos = "personaje", hechizos = "personaje", estadisticas = "personaje", opciones = "opciones", automatismos = "opciones", novedades = "opciones" }
-- Automatismos (6.0.2): apagados en los personajes nuevos; los ya empezados conservan lo que tenían.
local AUTOMATISMOS = { "auto", "autoDestino", "autoMisiones", "autoHechizos", "autoRecetas", "autoTalentos", "autoVender", "autoReparar" }
-- Una desactivación cancela el trabajo diferido, aunque se reactive antes del temporizador.
function GL.NotificarAutomatismo(k, v)
  if v ~= false then return end
  if k == "autoTalentos" and GL.CancelarTalentosAutomaticos then GL.CancelarTalentosAutomaticos()
  elseif k == "autoHechizos" and GL.CancelarCompraHechizos then GL.CancelarCompraHechizos()
  elseif k == "autoRecetas" and GL.CancelarCompraRecetas then GL.CancelarCompraRecetas() end
end
local Y_CAJA = 82              -- más las líneas de zonas del tramo (GL.CabeceraTramo); 10.0.1: 92 -> 82; donde empieza la caja del paso en la pestaña Guía
local ALTO_DESTINO = 18
local MAX_DESTINOS = 12         -- filas de objetivos: Siguiente, Cerca de ti y Completado (6.1)
local MAX_CERCA = 3
local CERCA = 219               -- yardas (200 m) para "Cerca de ti"
local MAX_FILAS = 12
local HUECO = 4
local LLEGADA = 12             -- yardas para dar el destino por alcanzado

local COLOR = {
  fondo = { 0.082, 0.090, 0.122, 0.97 },   -- 9.0: estilo moderno (#15171f)
  borde = { 0.165, 0.176, 0.227, 1 },
  caja = { 0.114, 0.125, 0.161, 0.92 },    -- tarjetas (#1d2029)
  cajaBorde = { 0.184, 0.200, 0.259, 1 },
  boton = { 0.133, 0.145, 0.184, 1 },      -- #22252f
  botonBorde = { 0.133, 0.145, 0.184, 1 },
  rail = { 0.055, 0.063, 0.086, 1 },       -- 9.0: barra lateral (#0e1016)
  segmento = { 0.165, 0.176, 0.227, 1 },   -- 9.0: opción elegida del selector segmentado
  activo = { 0.27, 0.21, 0.07, 1 },
  activoBorde = { 1, 0.78, 0.25, 1 },
  actual = { 0.12, 1, 0, 0.09 },
  elegido = { 1, 0.82, 0, 0.12 },
  icono = { 0, 0, 0, 1 },
  iconoBorde = { 0.45, 0.42, 0.35, 1 },
  iconoActual = { 0.12, 1, 0, 1 },
  iconoPasado = { 0.25, 0.25, 0.25, 1 },
  -- tema: un solo acento dorado y un secundario cian
  acento = { 1, 0.78, 0.25, 1 },
  cian = { 0.41, 0.80, 0.94, 1 },
  verde = { 0.25, 0.85, 0.35, 1 },
  gris = { 0.66, 0.67, 0.73, 1 },   -- 8.9.5: más contraste
  pestana = { 0, 0, 0, 0 },
  pestanaActiva = { 0.49, 0.42, 1, 0.14 },
  accion = { 0.20, 0.16, 0.06, 1 },
  accionBorde = { 0.65, 0.50, 0.18, 1 },
  flechaFondo = { 0.04, 0.045, 0.065, 0.80 },
  flechaBorde = { 0.30, 0.31, 0.39, 1 },
}

-- Temas: solo cambian los colores del acento. Se eligen en Opciones y se aplican al momento.
local TEMAS = {
  -- 9.0: el morado del estilo moderno es el tema de partida; la acción va rellena del color del acento
  { id = "morado", nombre = GL.L"Morado", acento = { 0.49, 0.42, 1 }, oscuro = { 0.17, 0.15, 0.36 }, accion = { 0.42, 0.36, 0.90 }, accionBorde = { 0.49, 0.42, 1 } },
  { id = "dorado", nombre = GL.L"Dorado", acento = { 1, 0.78, 0.25 }, oscuro = { 0.27, 0.21, 0.07 }, accion = { 0.20, 0.16, 0.06 }, accionBorde = { 0.65, 0.50, 0.18 } },
  { id = "azul", nombre = GL.L"Azul", acento = { 0.38, 0.66, 1 }, oscuro = { 0.08, 0.16, 0.30 }, accion = { 0.06, 0.12, 0.22 }, accionBorde = { 0.22, 0.42, 0.72 } },
  { id = "verde", nombre = GL.L"Verde", acento = { 0.55, 0.92, 0.38 }, oscuro = { 0.12, 0.24, 0.08 }, accion = { 0.09, 0.18, 0.06 }, accionBorde = { 0.32, 0.60, 0.20 } },
  -- 7.1: pergamino, el único que cambia también el fondo y el borde de la ventana (cuero oscuro y borde de pergamino)
  { id = "pergamino", nombre = GL.L"Pergamino", acento = { 0.88, 0.70, 0.40 }, oscuro = { 0.30, 0.22, 0.10 }, accion = { 0.24, 0.17, 0.08 }, accionBorde = { 0.70, 0.52, 0.25 },
    fondo = { 0.17, 0.13, 0.08 }, borde = { 0.62, 0.48, 0.26 } },
  -- 8.8: el acento toma el color de la clase del personaje (se calcula al aplicarlo)
  -- 8.9.1: cuatro temas más, con su fondo y su borde
  { id = "hielo", nombre = GL.L"Hielo", acento = { 0.55, 0.86, 1 }, oscuro = { 0.10, 0.20, 0.27 }, accion = { 0.07, 0.15, 0.20 }, accionBorde = { 0.32, 0.58, 0.72 },
    fondo = { 0.035, 0.055, 0.08 }, borde = { 0.30, 0.42, 0.52 } },
  { id = "fuego", nombre = GL.L"Fuego", acento = { 1, 0.48, 0.16 }, oscuro = { 0.30, 0.12, 0.04 }, accion = { 0.22, 0.09, 0.03 }, accionBorde = { 0.72, 0.32, 0.10 },
    fondo = { 0.075, 0.04, 0.03 }, borde = { 0.48, 0.24, 0.14 } },
  { id = "sombra", nombre = GL.L"Sombra", acento = { 0.66, 0.50, 0.92 }, oscuro = { 0.17, 0.11, 0.25 }, accion = { 0.12, 0.08, 0.18 }, accionBorde = { 0.42, 0.30, 0.62 },
    fondo = { 0.03, 0.02, 0.045 }, borde = { 0.28, 0.22, 0.38 } },
  { id = "naturaleza", nombre = GL.L"Naturaleza", acento = { 0.56, 0.85, 0.36 }, oscuro = { 0.13, 0.22, 0.08 }, accion = { 0.09, 0.16, 0.06 }, accionBorde = { 0.36, 0.56, 0.22 },
    fondo = { 0.04, 0.06, 0.035 }, borde = { 0.28, 0.38, 0.22 } },
  { id = "clase", nombre = GL.L"Clase", clase = true, acento = { 0.78, 0.61, 0.43 }, oscuro = { 0.21, 0.16, 0.12 }, accion = { 0.16, 0.12, 0.09 }, accionBorde = { 0.51, 0.40, 0.28 } },
}

-- 8.8: color de la clase del jugador (r, g, b) y su código para el texto
-- (va en GL y no como local: el archivo está en el límite de 200 locales de Lua 5.1)
function GL.ColorDeClase()
  if not UnitClass then return nil end
  local ok, _, token = pcall(UnitClass, "player")
  if not ok or (issecretvalue and issecretvalue(token)) or type(token) ~= "string" then return nil end
  local function RGB(c)
    if not c or (issecretvalue and issecretvalue(c)) then return nil end
    local r, g, b = c.r, c.g, c.b
    local function Canal(v)
      return not (issecretvalue and issecretvalue(v)) and type(v) == "number" and v >= 0 and v <= 1
    end
    if Canal(r) and Canal(g) and Canal(b) then return r, g, b end
  end
  if C_ClassColor and type(C_ClassColor.GetClassColor) == "function" then
    local valido, r, g, b = pcall(function() return RGB(C_ClassColor.GetClassColor(token)) end)
    if valido and r ~= nil then return r, g, b end
  end
  local valido, r, g, b = pcall(function() return RGB(RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]) end)
  if valido then return r, g, b end
end
local FONDO_BASE, BORDE_BASE = { 0.082, 0.090, 0.122 }, { 0.165, 0.176, 0.227 }

local function BuscarTema(id)
  for i = 1, #TEMAS do
    if TEMAS[i].id == id then return TEMAS[i] end
  end
  return TEMAS[1]
end

-- Cambia en la tabla COLOR los colores del acento. Las tablas se cambian por dentro (no se sustituyen) para
-- que los botones, que ya las tienen guardadas, vean el color nuevo.
local function Poner(destino, r, g, b, a)
  destino[1], destino[2], destino[3], destino[4] = r, g, b, a
end

local function AplicarTema(id)
  local t = BuscarTema(id)
  -- No mutar los colores de referencia: si la API deja de estar disponible,
  -- el tema Clase debe volver a su paleta neutra y no conservar datos obsoletos.
  local a, oscuro, accion, accionBorde = t.acento, t.oscuro, t.accion, t.accionBorde
  if t.clase then
    local okC, r, g, b = pcall(GL.ColorDeClase)
    if okC and r ~= nil then
      a, oscuro = {r, g, b}, {r * 0.27, g * 0.27, b * 0.27}
      accion, accionBorde = {r * 0.2, g * 0.2, b * 0.2}, {r * 0.65, g * 0.65, b * 0.65}
    end
  end
  Poner(COLOR.acento, a[1], a[2], a[3], 1)
  Poner(COLOR.activoBorde, a[1], a[2], a[3], 1)
  Poner(COLOR.pestanaActiva, a[1], a[2], a[3], 0.10)
  Poner(COLOR.elegido, a[1], a[2], a[3], 0.12)
  Poner(COLOR.activo, oscuro[1], oscuro[2], oscuro[3], 1)
  Poner(COLOR.accion, accion[1], accion[2], accion[3], 1)
  Poner(COLOR.accionBorde, accionBorde[1], accionBorde[2], accionBorde[3], 1)
  local f, b = t.fondo or FONDO_BASE, t.borde or BORDE_BASE
  Poner(COLOR.fondo, f[1], f[2], f[3], COLOR.fondo[4])
  Poner(COLOR.borde, b[1], b[2], b[3], 1)
  return t
end

-- Al cambiar de tema se repinta lo que ya esta creado. Cada pieza que usa el acento se apunta con PorTema,
-- que ademas la pinta una vez al crearla; los botones se repintan todos juntos (botonesTema).
local alCambiarTema = {}
local botonesTema = {}
local function PorTema(pintar)
  table.insert(alCambiarTema, pintar)
  pintar()
end

-- Respaldo si el cliente no da posiciones del mundo: tamano aproximado de cada mapa en yardas.
local TAMANO_ZONA = {
  ["Dun Morogh"] = { 4925, 3283 },
  ["Forjaz"] = { 790, 527 },
  ["Loch Modan"] = { 2758, 1839 },
  ["Ciudad de Ventormenta"] = { 1737, 1158 },
  ["Bosque de Elwynn"] = { 3470, 2314 },
  ["Páramos de Poniente"] = { 3500, 2333 },
  ["Montañas Crestagrana"] = { 2170, 1447 },
  ["Los Humedales"] = { 4135, 2756 },
  ["Bosque del Ocaso"] = { 2700, 1800 },
  ["Las Mil Agujas"] = { 4400, 2933 },
  ["Desolace"] = { 4495, 2997 },
  ["Vega de Tuercespina"] = { 6381, 4254 },
  ["Laderas de Trabalomas"] = { 3200, 2133 },
  ["Montañas de Alterac"] = { 2800, 1866 },
  ["Tierras Altas de Arathi"] = { 3600, 2400 },
  ["Marjal Revolcafango"] = { 5250, 3500 },
  ["Tanaris"] = { 6900, 4600 },
  ["Feralas"] = { 6950, 4633 },
  ["Tierras del Interior"] = { 3850, 2566 },
  ["Cráter de Un'Goro"] = { 3700, 2466 },
  ["Frondavil"] = { 5750, 3833 },
  ["Cuna del Invierno"] = { 7100, 4733 },
  ["Tierras de la Peste del Oeste"] = { 4300, 2866 },
  ["Tierras de la Peste del Este"] = { 3870, 2581 },
}

local RUTA                -- ruta activa (tabla registrada en GuiaAventurero_Rutas)
local frame, flecha
-- Elementos de la ventana (en una tabla para no pasar del limite de variables de Lua 5.1)
local ui = { modos = {}, subs = {}, nav = {}, destinos = {}, info = {}, ramas = {}, filasTal = {}, oficios = {}, filasOfi = {}, pagTal = {}, pagOfi = {} }
-- Paginas de alto variable: inicio = primer elemento mostrado, fin = ultimo, pila = inicios anteriores.
local inicioTal, finTal, pilaTal = 1, 1, {}
local inicioOfi, finOfi, pilaOfi = 1, 1, {}

local pestanasInfo = { "entrenar", "equipo", "profesion" }
local nombresInfo = { entrenar = "Hechizos", equipo = "Equipo", profesion = "Profesión" }

------------------------------------------------------------------------
-- Utilidades
------------------------------------------------------------------------
local function Mensaje(texto)
  DEFAULT_CHAT_FRAME:AddMessage(AZUL .. GL.L"Guía del Aventurero" .. ":" .. FIN .. " " .. texto)
end

-- 8.7: las misiones nuevas de Forever sin nombre en español en la base de datos llevan en la ruta un nombre nuestro
-- (R.nombresPropios = { [id] = { "nuestro", "inglés" } }). Si el juego sabe el nombre de la misión y no es el inglés,
-- es el oficial de tu cliente: se usa ese y se guarda para la próxima vez.
-- En un bloque y en GL: el archivo está al límite de 200 variables locales de Lua.
do
local trad, tradRuta = nil, nil
local function TituloCliente(q, en)
  local db = GuiaAventureroDB
  if db and db.titulos and db.titulos[q] then return db.titulos[q] end
  local t
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then
    local ok, r = pcall(C_QuestLog.GetTitleForQuestID, q); if ok and type(r) == "string" then t = r end
  end
  if (not t or t == "") and C_QuestLog and C_QuestLog.GetQuestInfo then
    local ok, r = pcall(C_QuestLog.GetQuestInfo, q); if ok and type(r) == "string" then t = r end
  end
  if not t or t == "" then
    if C_QuestLog and C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, q) end
    return nil
  end
  if t == en then return nil end
  if db then db.titulos = db.titulos or {}; db.titulos[q] = t end
  return t
end
GL.NombreOficial = function(n)
  local R = RUTA or GL.RUTA
  if not (R and R.nombresPropios) then return n end
  if tradRuta ~= R then
    trad, tradRuta = {}, R
    for q, v in pairs(R.nombresPropios) do trad[v[1]] = trad[v[1]] or { q = q, en = v[2] } end
  end
  local e = trad[n]
  if not e then return n end
  return TituloCliente(e.q, e.en) or n
end
end

local function Colorear(texto)
  texto = string.gsub(texto or "", "%[(.-)%]", function(n) return AMARILLO .. GL.NombreOficial(n) .. FIN end)
  texto = string.gsub(texto, "<(.-)>", function(n) return ((GL.ColorObjeto and GL.ColorObjeto(n)) or VERDE) .. n .. FIN end)   -- 8.9.1: color de su calidad
  return texto
end

-- Forever puede devolver "valores secretos" en algunas situaciones: no se pueden usar en cuentas.
local function Seguro(v)
  if v == nil then return nil end
  if issecretvalue and issecretvalue(v) then return nil end
  return v
end

local function Mostrar(region, si)
  if si then region:Show() else region:Hide() end
end

local function Rango(d, h)
  if d == h then return tostring(d) end
  return d .. "-" .. h
end

local function NumSecciones()
  return #RUTA.secciones
end

local function SeccionPorNivel(nivel)
  if not GL.NivelValidoR14(nivel) or not RUTA or type(RUTA.secciones) ~= "table" then return nil end
  local inicio, fin = GL.LimitesInicio(RUTA, nivel, NumSecciones())
  local anterior, primera
  for i = inicio, fin do
    local s = RUTA.secciones[i]
    if GL.NivelValidoR14(s.min) and GL.NivelValidoR14(s.max) then
      primera = primera or i
      if nivel >= s.min and nivel < s.max then return i end
      if nivel >= s.min then anterior = i end
    end
  end
  -- Por debajo del mínimo, la primera; en un hueco, la última sección accesible.
  return anterior or primera
end

-- Las consultas de otros módulos pueden llegar antes de iniciar o después de un fallo de carga.
function GL.EnteroGuardado(v)
  v = tonumber(v)
  if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
  return math.floor(v)
end
local function PasoActual(soloNavegacion)
  local db = GuiaAventureroDB
  if type(db) ~= "table" or not RUTA or type(RUTA.secciones) ~= "table" then return nil, nil end
  local s = RUTA.secciones[db.seccion]
  if type(s) ~= "table" or type(s.pasos) ~= "table" then return nil, nil end
  local p = s.pasos[db.paso]
  if type(p) ~= "table" then return s, nil end
  if soloNavegacion and GL.PasoDisponibleNavegacionR29 then
    return s, GL.PasoDisponibleNavegacionR29(p)
  end
  return s, GL.PasoDisponible(p)
end

-- 10.1.1 A-04: los relojes de navegación (minimapa, flecha, zonas, seguimiento y objeto de misión) piden el
-- mismo paso varias veces en un mismo fotograma. Dentro de GL.EnRelojA04, PasoActual reutiliza la vista ya
-- calculada en ese fotograma si no ha cambiado nada de lo que la determina. Fuera de un reloj (eventos,
-- clics, repintados) se calcula siempre. Cualquier evento de diario, bolsas, banco, nivel, zona o
-- profesiones invalida la caché aunque llegue en el mismo fotograma.
do
  local enReloj, genA04, memo = nil, 0, { {}, {} }
  local sinCache = PasoActual
  function GL.InvalidarPasoA04() genA04 = genA04 + 1 end
  function GL.EnRelojA04(f, ...)
    local antes = enReloj
    enReloj = GetTime and GetTime() or nil
    local ok, a, b = pcall(f, ...)
    enReloj = antes
    return ok, a, b
  end
  PasoActual = function(soloNavegacion)
    local db = GuiaAventureroDB
    if not enReloj or GL.SinCachePasoA04 or type(db) ~= "table" or not RUTA or type(RUTA.secciones) ~= "table" or GetTime() ~= enReloj then
      return sinCache(soloNavegacion)
    end
    local s = RUTA.secciones[db.seccion]
    local p = type(s) == "table" and type(s.pasos) == "table" and s.pasos[db.paso]
    if type(p) ~= "table" then return sinCache(soloNavegacion) end
    local c = memo[(soloNavegacion and GL.PasoDisponibleNavegacionR29) and 2 or 1]
    if c.t == enReloj and c.p == p and c.s == s and c.ruta == RUTA and c.db == db and c.gen == GL._genEstados and
        c.g == genA04 and c.estilo == db.estiloRuta and c.idioma == GL.ingles and c.destino == db.destino then
      return s, c.v
    end
    c.t = nil
    local s2, v = sinCache(soloNavegacion)
    c.t, c.p, c.s, c.ruta, c.db, c.gen, c.g = enReloj, p, s, RUTA, db, GL._genEstados, genA04
    c.estilo, c.idioma, c.destino, c.v = db.estiloRuta, GL.ingles, db.destino, v
    return s2, v
  end
  local ev = CreateFrame and GL.MarcoInicio(CreateFrame("Frame"))
  if ev then
    for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "QUEST_COMPLETE",
        "QUEST_FINISHED", "UNIT_QUEST_LOG_CHANGED", "UI_INFO_MESSAGE", "BAG_UPDATE", "BAG_UPDATE_DELAYED",
        "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE",
        "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "SKILL_LINES_CHANGED",
        "LEARNED_SPELL_IN_TAB", "SPELLS_CHANGED", "CHAT_MSG_SKILL", "PLAYER_MONEY", "PLAYER_DEAD", "PLAYER_ALIVE",
        "PLAYER_UNGHOST", "TAXIMAP_OPENED" }) do
      pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", function() genA04 = genA04 + 1 end)
  end
end

-- 6.1: objetivos pospuestos o ignorados por el jugador (por personaje). La clave no depende del orden del paso.
local destinoExtra = nil   -- destino de "Cerca de ti" que sigue la flecha sin cambiar de paso (no se guarda)
local function ClaveDestino(d)
  return tostring(d.q or "") .. ":" .. tostring(d.a or "") .. ":" .. tostring(d.n or "")
end
-- R36: una posición de la vista no es una identidad. Guardar solo objetivos
-- de misión verificables, por personaje, ruta, inicio geográfico y paso.
do
  local function finito(n) return type(n)=="number" and n==n and n>-math.huge and n<math.huge end
  local function identidad(d)
    return type(d)=="table" and finito(d.q) and d.q>0 and d.q%1==0 and
      (d.a=="A" or d.a=="C" or d.a=="T") and finito(d.m) and d.m>0 and d.m%1==0 and
      finito(d.x) and d.x>=0 and d.x<=100 and finito(d.y) and d.y>=0 and d.y<=100 and
      (d.objetivoItemR22==nil or (finito(d.objetivoItemR22) and d.objetivoItemR22>0)) and
      (d.objetivoNombreR23ES==nil or (type(d.objetivoNombreR23ES)=="string" and #d.objetivoNombreR23ES<=256))
  end
  local function coincide(a,b)
    return type(b)=="table" and a.q==b.q and a.a==b.a and a.m==b.m and a.x==b.x and a.y==b.y and
      a.objetivoItemR22==b.objetivoItemR22 and a.objetivoNombreR23ES==b.objetivoNombreR23ES
  end
  function GL.RegistroDestinoR36(db,r,s,p,i)
    local a=db and db.destinoR36
    if type(r)=="table" and type(r.id)=="string" and type(r.inicio)=="string" and not r.propia and
      identidad(a) and a.ruta==r.id and a.inicio==r.inicio and a.s==s and a.p==p and a.i==i and
      finito(i) and i>=1 and i<=100 and i%1==0 then return a end
  end
  local function unica(d,wp)
    local n
    for i,w in ipairs(wp) do
      if coincide(d,w) then if n then return nil end; n=i end
    end
    return n
  end
  local function guardar(db,r,wp)
    local i=db.destino
    local d=wp and wp[i]
    if not (type(r)=="table" and type(r.id)=="string" and type(r.inicio)=="string" and not r.propia and
      finito(i) and i>=1 and i<=100 and i%1==0 and identidad(d) and unica(d,wp)==i) then
      db.destinoR36=nil; return
    end
    db.destinoR36={ruta=r.id,inicio=r.inicio,s=db.seccion,p=db.paso,i=i,q=d.q,a=d.a,m=d.m,x=d.x,y=d.y,
      objetivoItemR22=d.objetivoItemR22,objetivoNombreR23ES=d.objetivoNombreR23ES}
  end
  function GL.ReconciliarDestinoR36(db,r,v)
    if type(db)~="table" then return end
    local a=GL.RegistroDestinoR36(db,r,db.seccion,db.paso,db.destino)
    if not a then db.destinoR36=nil end
    local wp=v and v.wp
    -- Espera de diario/nivel o vista vacía: no reemplazar la identidad por un índice sin destino.
    if type(wp)~="table" or #wp==0 then return end
    if a then
      -- Camino caliente: sin crear tablas ni recorrer la lista si el objetivo no se movió.
      if coincide(a,wp[db.destino]) then return end
      local i=unica(a,wp)
      if i then db.destino,a.i=i,i; return end
      -- Ya no está en la vista (o es ambiguo). No resucitar objetivos ni
      -- convertir el antiguo índice en otra misión al azar. Respeta las marcas.
      local primero
      for j,d in ipairs(wp) do
        if not (GL.DestinoHecho and GL.DestinoHecho(d)==true) then
          primero=primero or j
          local k=GL.ClaveDestino and GL.ClaveDestino(d)
          if not (k and type(db.pospuestos)=="table" and db.pospuestos[k]) then primero=j; break end
        end
      end
      db.destino=primero or 1
    end
    db.destino=math.max(1,math.min(#wp,GL.EnteroGuardado(db.destino) or 1))
    guardar(db,r,wp)
  end
end

local function Marcado(lista, d)
  local t = GuiaAventureroDB and GuiaAventureroDB[lista]
  return d ~= nil and type(t) == "table" and t[ClaveDestino(d)] == true
end
local function Marcar(lista, d, v)
  local db = GuiaAventureroDB
  GL._genEstados = (GL._genEstados or 0) + 1   -- 10.0.1 (C4): los pasos hechos se vuelven a contar
  if type(db[lista]) ~= "table" then db[lista] = {} end
  db[lista][ClaveDestino(d)] = v == true and true or nil
end

local function DestinoActual()
  if destinoExtra then return destinoExtra, 1 end
  local _, p = PasoActual(true)
  if not p or not p.wp then return nil, 0 end
  local total = #p.wp
  if total == 0 then return nil, 0 end
  local db = GuiaAventureroDB
  if db.destinoR36 and GL.ReconciliarDestinoR36 then GL.ReconciliarDestinoR36(db,RUTA,p) end
  db.destino = math.max(1, math.min(total, GL.EnteroGuardado(db.destino) or 1))
  return p.wp[db.destino], total
end

------------------------------------------------------------------------
-- Profesiones: Forever usa C_SkillInfo (por id de habilidad); los clientes antiguos, la API global.
------------------------------------------------------------------------
local NivelProfesion
 do
  -- Nombres de respaldo para clientes que no exponen el identificador de habilidad.
  local nombres = {
    [171]={"Alquimia","Alchemy"}, [164]={"Herrería","Blacksmithing"},
    [333]={"Encantamiento","Enchanting"}, [202]={"Ingeniería","Engineering"},
    [182]={"Herboristería","Herbalism","Botánica"}, [165]={"Peletería","Leatherworking"},
    [186]={"Minería","Mining"}, [393]={"Desuello","Skinning","Desollar"}, [197]={"Sastrería","Tailoring","Costura"},
    [129]={"Primeros auxilios","First Aid"}, [185]={"Cocina","Cooking"}, [356]={"Pesca","Fishing"},
    [40]={"Venenos","Poisons"}, [633]={"Forzar cerraduras","Lockpicking"},
  }
  local claves
  local function ClaveProfesion(nom)
    if issecretvalue and issecretvalue(nom) then return nil end
    if type(nom) ~= "string" or nom == "" then return nil end
    local normalizar = GL.Normalizar
    if not normalizar then return string.lower(nom) end
    if not claves then
      claves = {}
      for _, alias in pairs(nombres) do
        local canonica = normalizar(alias[1])
        for _, nombre in ipairs(alias) do claves[normalizar(nombre)] = canonica end
      end
    end
    local clave = normalizar(nom)
    if clave ~= "" then return claves[clave] or clave end
  end
  GL.ClaveProfesion = ClaveProfesion

  local function Entero(v, minimo)
    v = Seguro(v)
    if type(v) == "number" and v >= minimo and v < math.huge and v == math.floor(v) then return v end
  end
  local function NoCabecera(v)
    if issecretvalue and issecretvalue(v) then return false end
    return not v
  end
  local function Coincide(prof, nom, id)
    local objetivo = Entero(prof.skill, 1)
    id = Entero(id, 1)
    if objetivo and id then return objetivo == id end
    local clave = ClaveProfesion(nom)
    if not clave then return false end
    if clave == ClaveProfesion(prof.nombre) then return true end
    for _, alias in ipairs(nombres[objetivo] or {}) do
      if clave == ClaveProfesion(alias) then return true end
    end
    return false
  end
  local function RangoValido(rango, tope)
    rango = Entero(rango, 1)
    if not rango then return nil end
    tope = Entero(tope, rango)
    return rango, tope
  end
  local function Cuenta(fn)
    if type(fn) ~= "function" then return nil end
    local ok, n = pcall(fn)
    if ok then return Entero(n, 0) end
  end
  local function BuscarModerna(prof)
    local n = Cuenta(C_SkillInfo.GetNumSkillLines)
    if not n then return nil end
    for i = 1, n do
      local ok, info = pcall(C_SkillInfo.GetSkillLineInfo, i)
      if ok and type(Seguro(info)) == "table" and NoCabecera(info.isHeader)
        and Coincide(prof, info.name, info.skillID) then
        local r,t = RangoValido(info.rank, Seguro(info.maxRank) or Seguro(info.skillMaxRank) or Seguro(info.maxSkillRank))
        if r then return r,t end
      end
    end
  end
  local expandiendo = false
  NivelProfesion = function(prof)
    if type(prof) ~= "table" then return nil end
    if C_SkillInfo and type(C_SkillInfo.GetSkillLineInfo) == "function" then
      local rango, tope = BuscarModerna(prof)
      if rango then return rango, tope end
      -- Mantener el acceso a las líneas plegadas sin volver a expandir desde un evento síncrono.
      if not expandiendo and type(C_SkillInfo.ExpandSkillHeader) == "function" then
        expandiendo = true
        local n = Cuenta(C_SkillInfo.GetNumSkillLines) or 0
        for i = n, 1, -1 do
          local ok, info = pcall(C_SkillInfo.GetSkillLineInfo, i)
          if ok and type(Seguro(info)) == "table" and Seguro(info.isHeader) == true and Seguro(info.isCollapsed) == true then
            pcall(C_SkillInfo.ExpandSkillHeader, i)
          end
        end
        expandiendo = false
        rango, tope = BuscarModerna(prof)
        if rango then return rango, tope end
      end
    end
    if type(GetProfessions) == "function" and type(GetProfessionInfo) == "function" then
      local lista = { pcall(GetProfessions) }
      if lista[1] then
        for i = 2, 7 do
          local indice = Entero(lista[i], 1)
          if indice then
            local ok, nom, _, rango, tope, _, _, linea = pcall(GetProfessionInfo, indice)
            if ok and Coincide(prof, nom, linea) then
              local r,t = RangoValido(rango,tope)
              if r then return r,t end
            end
          end
        end
      end
    end
    if type(GetSkillLineInfo) == "function" then
      for i = 1, Cuenta(GetNumSkillLines) or 0 do
        local ok, nom, cabecera, _, rango, _, _, tope = pcall(GetSkillLineInfo, i)
        if ok and NoCabecera(cabecera) and Coincide(prof, nom) then
          local r,t = RangoValido(rango,tope)
          if r then return r,t end
        end
      end
    end
    return nil
  end
end

------------------------------------------------------------------------
local bloqueo, MisionEnDiario, MisionCompletada, ObjetivosListos, DestinoHecho, ProgresoDestino   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Misiones hechas: el addon las comprueba para avanzar solo
------------------------------------------------------------------------
local entregadas = {}   -- entregadas en esta sesion (el juego tarda un momento en marcarlas)
bloqueo = false   -- «s:p» del paso ya hecho al que volviste a mano.
function GL.BloqueoPasoR09(v)
  bloqueo = v or false
  if type(GuiaAventureroDB) == "table" then GuiaAventureroDB.bloqueoPasoR09 = bloqueo or nil end
end

function MisionEnDiario(q)
  local i = GL.IndiceMisionR14(q)
  if i == nil then return GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsOnQuest, q) end
  return i > 0
end

-- R37: el historial puede ser desconocido. Conservar el contrato booleano
-- de MisionCompletada y exponer el estado real solo a los requisitos.
function GL.HistorialRequisitoR37(q)
  if not GL.IdMisionR14(q) then return nil end
  if entregadas[q] then return true end
  -- Una misión activa (incluida una repetible) no se da por entregada
  -- por una marca histórica ni por una alternativa de la cadena.
  local enDiario = MisionEnDiario(q)
  if enDiario == true then return false end
  local f = (C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted) or IsQuestFlaggedCompleted
  local hecha = GL.ConsultarMisionR14(f, q)
  if hecha == nil and f ~= IsQuestFlaggedCompleted then
    local antigua = GL.ConsultarMisionR14(IsQuestFlaggedCompleted, q)
    if antigua ~= nil then hecha, f = antigua, IsQuestFlaggedCompleted end
  end
  if hecha == true then return true end
  -- No aceptar inferencias de cadena mientras el diario no sea legible.
  if enDiario ~= false then return nil end
  if GL.MisionImplicita and GL.MisionImplicita(q, f) == true then return true end
  return hecha
end

function MisionCompletada(q)
  return GL.HistorialRequisitoR37(q) == true
end

function ObjetivosListos(q)
  return GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete, q) == true
end

function GL.CambioMisionR14(evento, a, b)
  local q = a
  if evento == "QUEST_ACCEPTED" and b ~= nil then q = b end
  if GL.IdMisionR14(q) then
    if evento == "QUEST_TURNED_IN" then entregadas[q] = true
    elseif evento == "QUEST_ACCEPTED" then entregadas[q] = nil end
    -- QUEST_REMOVED también puede llegar tras una entrega: no borrarla.
  end
  if GL.OlvidarImplicitas then GL.OlvidarImplicitas(evento ~= "QUEST_TURNED_IN") end
end

-- R22: objetivo de objeto explícito, independiente del idioma y del orden del diario.
-- No contar el banco ni convertir lecturas desconocidas en objetivos hechos.
function GL.CantidadObjetivoR22(d)
  local id = d and d.objetivoItemR22
  if type(id) ~= "number" or id <= 0 or id % 1 ~= 0 or not GL.BolsasProfesion975 then return nil end
  local ok, n = pcall(GL.BolsasProfesion975, id)
  n = ok and Seguro(n) or nil
  if type(n) == "number" and n >= 0 and n < math.huge and n % 1 == 0 then return n end
end

-- R23: leer cantidades del diario sin suponer el orden de los objetivos.
-- Para objetivos de combate, exigir un único nombre exacto de la fila (ES/EN).
-- No marcar objetivos por coincidencias parciales ni deducir requisitos del nivel.
function GL.ProgresoObjetivoR23(d)
  if not d or d.a ~= "C" or MisionEnDiario(d.q) ~= true then return nil end
  local function entero(v)
    v = Seguro(v)
    if type(v) == "number" and v >= 0 and v < math.huge and v % 1 == 0 then return v end
  end
  local cantidad = d.objetivoCantidadR23
  local combate = d.objetivoNombreR23ES and d.objetivoNombreR23EN
  if combate or cantidad then
    local f = C_QuestLog and C_QuestLog.GetQuestObjectives
    local ok, lista
    if type(f) == "function" then ok, lista = pcall(f, d.q) end
    lista = ok and Seguro(lista) or nil
    if type(lista) == "table" then
      local fila, ambiguo
      for _, o in ipairs(lista) do
        if type(Seguro(o)) == "table" then
          local tipo, texto = Seguro(o.type), Seguro(o.text)
          local coincide = false
          if combate and tipo == "monster" and type(texto) == "string" then
            local nombre = texto:match("^%s*([^:]+):%s*%d+%s*/%s*%d+%s*$") or texto
            nombre = nombre:gsub("^%s+", ""):gsub("%s+$", ""):lower()
            coincide = nombre == d.objetivoNombreR23ES:lower() or nombre == d.objetivoNombreR23EN:lower()
          elseif not combate and cantidad and #lista == 1 and tipo == "item" then
            -- Solo se usa esta vía en misiones documentadas de un único objeto.
            coincide = true
          end
          if coincide then if fila then ambiguo = true else fila = o end end
        end
      end
      if fila and not ambiguo then
        local n, total, fin = entero(fila.numFulfilled), entero(fila.numRequired), Seguro(fila.finished)
        if n and total and total > 0 then
          return n, total, fin == true and n >= total
        end
      end
    end
    -- Si el diario no identifica el objetivo, el inventario sirve de orientación
    -- para cantidades múltiples, pero no confirma por sí solo su finalización.
    if combate then return nil end
    local total = entero(cantidad)
    local n = GL.CantidadObjetivoR22(d)
    if n ~= nil and total and total > 0 then return n, total, false end
    return nil
  end
  local n = GL.CantidadObjetivoR22(d)
  if n ~= nil then return n, 1, n >= 1 end
end

-- true o false si el destino es de una mision; nil si no se puede comprobar (PNJ o punto del mapa).
-- A = recoger (la tienes en el diario), C = objetivos (listos para entregar), T = entregar.
function DestinoHecho(d)
  if d and Marcado("ignorados", d) then return true end   -- ignorado: cuenta como hecho
  if not d or not d.q then return nil end
  if MisionCompletada(d.q) then return true end
  local enDiario = MisionEnDiario(d.q)
  -- Solo seguir la alternativa si el diario confirma que la misión principal no está activa.
  if d.alternativa and enDiario == false and
     (MisionEnDiario(d.alternativa) == true or MisionCompletada(d.alternativa)) then return true end
  if d.a == "A" then return enDiario == true end
  if d.a == "C" then
    if enDiario ~= true then return false end
    if ObjetivosListos(d.q) then return true end
    local _, _, listo = GL.ProgresoObjetivoR23(d)
    return listo == true
  end
  return false
end

-- Objetivos de una mision del diario: "3/4" para la lista de destinos y el detalle para el tooltip.
local function ProgresoMision(q)
  if not q or not (C_QuestLog and C_QuestLog.GetQuestObjectives) or not MisionEnDiario(q) then return nil end
  local ok, objetivos = pcall(C_QuestLog.GetQuestObjectives, q)
  if not ok or type(objetivos) ~= "table" or #objetivos == 0 then return nil end
  local partes, lineas = {}, {}
  for i = 1, #objetivos do
    local o = objetivos[i]
    local hechos, total = Seguro(o.numFulfilled), Seguro(o.numRequired)
    local texto, listo = Seguro(o.text), Seguro(o.finished)
    if type(hechos) == "number" and type(total) == "number" and total > 0 then
      table.insert(partes, ((hechos >= total) and VERDE or AMARILLO) .. hechos .. "/" .. total .. FIN)
    end
    if type(texto) == "string" and texto ~= "" then
      table.insert(lineas, (listo and VERDE or BLANCO) .. texto .. FIN)
    end
  end
  return table.concat(partes, " "), table.concat(lineas, "\n")
end

-- Texto corto para la lista de destinos: "3/4" en los objetivos y "lista" cuando ya se puede entregar.
function ProgresoDestino(d, hecho)
  if not d or not d.q or hecho then return nil end
  if d.a == "C" then
    local cantidad, total, listo = GL.ProgresoObjetivoR23(d)
    if cantidad ~= nil and total then
      local _, detalle = ProgresoMision(d.q)
      return (listo and VERDE or AMARILLO) .. math.min(total,cantidad) .. "/" .. total .. FIN, detalle
    end
    return ProgresoMision(d.q)
  end
  if d.a == "T" and MisionEnDiario(d.q) and ObjetivosListos(d.q) then
    local _, detalle = ProgresoMision(d.q)
    return VERDE .. "lista" .. FIN, detalle
  end
  return nil
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local GuardarVuelos, HechizoConocido, ComprobacionesHechas, EstadoPaso, PasoDespues, PuedeSaltar   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Pasos sin misiones: el addon tambien los da por hechos cuando puede comprobarlos
-- (profesiones aprendidas, zona a la que hay que llegar, ruta de vuelo aprendida o nivel).
------------------------------------------------------------------------
local function EnMapa(objetivo)
  return GL.EnMapaR14(objetivo)
end

local function VueloConocido(nombre)
  if type(GL.VueloConocidoPorNombreL23) == "function" then
    local conocido = GL.VueloConocidoPorNombreL23(nombre)
    if conocido ~= nil then return conocido end
  end
  local db = GuiaAventureroDB
  local vuelos = type(db) == "table" and db.vuelos
  if type(vuelos) ~= "table" or type(nombre) ~= "string" or nombre == "" then return false end
  -- El nombre de la localidad puede llevar prefijo (Puerto de Menethil) y zona tras una coma.
  -- No contar la zona secundaria ni coincidencias dentro de otra palabra.
  local function Coincide(nodo, buscado)
    if type(buscado) ~= "string" or buscado == "" then return false end
    local localidad = string.lower(string.match(nodo, "^[^,]+") or "")
    buscado = string.lower(buscado)
    local inicio = 1
    while true do
      local i, j = string.find(localidad, buscado, inicio, true)
      if not i then return false end
      local antes, despues = string.sub(localidad, i-1, i-1), string.sub(localidad, j+1, j+1)
      if (i == 1 or antes:match("[%s%p]")) and (j == #localidad or despues:match("[%s%p]")) then return true end
      inicio = j + 1
    end
  end
  local traducir = GL.EnIngles
  local ingles = traducir and traducir(nombre) or nombre
  for nodo, descubierto in pairs(vuelos) do
    if descubierto == true and type(nodo) == "string" then
      if Coincide(nodo, nombre) or Coincide(nodo, ingles) then return true end
      -- Las claves del guardado pueden venir de un cliente en otro idioma.
      local localidad = string.match(nodo, "^[^,]+")
      if traducir and localidad and Coincide(traducir(localidad), ingles) then return true end
    end
  end
  return false
end

-- Las rutas de vuelo que conoces solo se pueden leer con el mapa de vuelo abierto: se guardan por personaje.
-- Solo estados positivos documentados; no inferir descubrimiento de estados desconocidos.
function GL.EstadoVueloConocido(estado)
  if issecretvalue and issecretvalue(estado) then return false end
  if type(estado) ~= "number" then return false end
  local e = Enum and Enum.FlightPathState
  local actual = e and e.Current or 0
  local alcanzable = e and e.Reachable or 1
  return estado == actual or estado == alcanzable
end

function GuardarVuelos()
  local db = GuiaAventureroDB
  if type(db) ~= "table" then return end
  if type(db.vuelos) ~= "table" then db.vuelos = {} end
  local function Leer(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if ok then return Seguro(v) end
  end
  local cantidad = Leer(NumTaxiNodes)
  if type(cantidad) == "number" and cantidad >= 0 and cantidad <= 10000 and cantidad % 1 == 0 then
    for i = 1, cantidad do
      local tipo = Leer(TaxiNodeGetType, i)
      local nombre = Leer(TaxiNodeName, i)
      if type(nombre) == "string" and nombre ~= "" and (tipo == "CURRENT" or tipo == "REACHABLE") then db.vuelos[nombre] = true end
    end
  end
  if C_TaxiMap and C_TaxiMap.GetAllTaxiNodes then
    local mapa = Leer(GetTaxiMapID)
    if type(mapa) ~= "number" or mapa <= 0 or mapa >= math.huge or mapa % 1 ~= 0 then return end
    local nodos = Leer(C_TaxiMap.GetAllTaxiNodes, mapa)
    if type(nodos) == "table" then
      for i = 1, #nodos do
        local n = Seguro(nodos[i])
        local nombre = type(n) == "table" and Seguro(n.name)
        if type(nombre) == "string" and nombre ~= "" and GL.EstadoVueloConocido(Seguro(n.state)) then db.vuelos[nombre] = true end
      end
    end
  end
end

-- true si conoces el hechizo (ese rango en concreto). Forever usa C_SpellBook; los clientes antiguos, la API global.
-- Los venenos del pícaro son recetas de la habilidad Venenos y no van al libro de hechizos: si el libro dice que no,
-- se pregunta también si está en el libro (como hace What's Training) y si el juego lo cuenta como hechizo tuyo.
local function ConocidoEnLibro(id)
  if C_SpellBook and C_SpellBook.IsSpellKnown then
    local banco = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    local ok, r = pcall(C_SpellBook.IsSpellKnown, id, banco)
    if ok and r then return true end
    if C_SpellBook.IsSpellInSpellBook then
      local ok2, r2 = pcall(C_SpellBook.IsSpellInSpellBook, id, banco, false)
      if ok2 and r2 then return true end
    end
    if IsPlayerSpell then
      local ok3, r3 = pcall(IsPlayerSpell, id)
      if ok3 and r3 then return true end
    end
    if ok then return false end
  end
  local f = IsPlayerSpell or IsSpellKnown
  if f then
    local ok, r = pcall(f, id)
    if ok then return r and true or false end
  end
  return false
end
-- Cuenta también los hechizos que el juego cambia por otro id (R.equivalentes de la ruta): el Sello de rectitud
-- del principio del paladín pasa a ser otro hechizo al aprender Sentencia, y sin esto el rango 2 no se ofrecería.
function HechizoConocido(id)
  if not id then return false end
  if ConocidoEnLibro(id) then return true end
  local eq = RUTA and RUTA.equivalentes and RUTA.equivalentes[id]
  if eq then
    for i = 1, #eq do
      if ConocidoEnLibro(eq[i]) then return true end
    end
  end
  -- lo del instructor de mascotas del cazador no va al libro de hechizos: la guía apunta lo que aprendes
  if GL.ConocidoFuera and GL.ConocidoFuera(id) then return true end
  return false
end

-- true si el paso trae comprobaciones y se cumplen todas; si no, nil (el paso sigue siendo "manual").
function ComprobacionesHechas(p)
  local c = p and p.comprobar
  if not c then return nil end
  if c.nivel then
    local nivel = GL.NivelJugadorR14()
    if not nivel or nivel < c.nivel then return nil end
  end
  if c.llegar and not EnMapa(c.llegar) then return nil end
  if c.vuelo and not VueloConocido(c.vuelo) then return nil end
  if c.hechizos then
    for i = 1, #c.hechizos do
      if not HechizoConocido(c.hechizos[i]) then return nil end
    end
  end
  if c.oficios then
    for i = 1, #c.oficios do
      if not NivelProfesion({ skill = c.oficios[i], nombre = "" }) then return nil end
    end
  end
  -- 9.2: llevar alguno de estos objetos (o tener ya hecha la misión que los pide)
  if c.objetos then
    local GetItemCount = GetItemCount or C_Item and C_Item.GetItemCount   -- A11-D22
    local tiene = c.mision and MisionCompletada(c.mision) or false
    for i = 1, #c.objetos do
      if not tiene and GetItemCount and (GetItemCount(c.objetos[i]) or 0) > 0 then tiene = true end
    end
    if not tiene then return nil end
  end
  -- 9.2: un nivel mínimo de una habilidad (por ejemplo Forzar cerraduras 80)
  if c.oficioMin then
    for i = 1, #c.oficioMin do
      local o = c.oficioMin[i]
      local n = NivelProfesion(o)
      if type(n) ~= "number" or n < (o.min or 1) then return nil end
    end
  end
  return true
end

-- "hecho" (todas sus misiones hechas), "pendiente" o "manual" (sin misiones que comprobar)
function EstadoPaso(p)
  local hay = false
  if p and p.wp then
    for i = 1, #p.wp do
      local h = DestinoHecho(p.wp[i])
      if h == false then return "pendiente" end
      if h then hay = true end
    end
  end
  -- R34: los requisitos explícitos también cuentan en pasos mixtos.
  -- Una misión entregada no confirma un vuelo, una llegada o una meta XP.
  if p and p.espera then return "pendiente" end
  if p and p.comprobar then
    return ComprobacionesHechas(p) == true and "hecho" or "pendiente"
  end
  return hay and "hecho" or "manual"
end

function PasoDespues(sec, paso)
  if paso < #RUTA.secciones[sec].pasos then return sec, paso + 1 end
  if sec < NumSecciones() then return sec + 1, 1 end
  return nil
end

-- Se puede pasar de largo si el paso esta hecho, o si no tiene misiones y el siguiente paso con misiones ya esta hecho.
function PuedeSaltar(sec, paso)
  local vista = GL.PasoDisponibleNavegacionR29 or GL.PasoDisponible
  local actual = vista(RUTA.secciones[sec].pasos[paso])
  if actual.aplazado then return true end
  local estado = EstadoPaso(actual)
  if actual.meta or actual.espera or actual.viaje then return estado == "hecho" end
  if estado ~= "manual" then return estado == "hecho" end
  local s, p = sec, paso
  for _ = 1, 10 do
    s, p = PasoDespues(s, p)
    if not s then return false end
    local siguiente = vista(RUTA.secciones[s].pasos[p])
    -- Un paso manual anterior no debe desaparecer porque una misión situada
    -- después de un viaje o de una comprobación pendiente esté entregada.
    if siguiente.meta or siguiente.espera or siguiente.viaje then return false end
    local e = EstadoPaso(siguiente)
    if siguiente.comprobar and e ~= "hecho" then return false end
    if e ~= "manual" then return e == "hecho" end
  end
  return false
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
-- Rutas y talentos
------------------------------------------------------------------------
local function ElegirRuta()
  local db = GuiaAventureroDB
  if db.rutaElegida then
    local elegida = GL.RutaPermitida(db.rutaElegida)
    if elegida then return elegida end
    db.rutaElegida = nil
  end
  local faccion = GL.FaccionJugador()
  for _, r in ipairs(GuiaAventurero_Rutas or {}) do
    if not r.propia and faccion and r.faccion == faccion then return r end
  end
end

-- Al iniciar se rellena solo la ruta elegida; las demas sueltan sus datos y el juego libera esa memoria.
-- Una ruta sin R.cargar (escrita a la antigua, con todo ya dentro) tambien vale.
local function CargarRuta(R)
  local rutas = GuiaAventurero_Rutas or {}
  local function FalloCarga(err)
    local texto = GL.L"error al cargar la ruta " .. tostring(R.id) .. ": " .. tostring(err)
    table.insert(GL.erroresCarga, texto)
    Mensaje(texto)
    return false
  end
  if R.cargar then
    local ok, err = pcall(R.cargar, R)
    if not ok then return FalloCarga(err) end
  end
  -- No continuar el arranque con una ruta incompleta ni descartar los cargadores antes de validarla.
  if type(R.secciones) ~= "table" or #R.secciones == 0 or
     type(R.talentos) ~= "table" or type(R.profesiones) ~= "table" then
    return FalloCarga(GL.L"datos de ruta incompletos")
  end
  for _, sec in ipairs(R.secciones) do
    if type(sec) ~= "table" or type(sec.pasos) ~= "table" or #sec.pasos == 0 then
      return FalloCarga(GL.L"datos de ruta incompletos")
    end
  end
  for i = 1, #rutas do rutas[i].cargar = nil end
  collectgarbage("collect")
  return true
end

-- Puntos solo para una raza (raza = token de UnitRace): se quitan los de las otras razas al cargar la ruta.
-- Lo mismo con los hechizos de una sola raza del instructor y de la lista (los de raza del sacerdote).
local function AdaptarARaza(R)
  local raza = GL.Raza()
  if not raza or R.adaptada == raza then return end
  R.adaptada = raza
  local function DeMiRaza(lista)
    -- La mayoría de listas no contienen exclusiones raciales. No duplicarlas
    -- salvo que haya que quitar una entrada; conserva orden y referencias.
    local quedan
    for i, e in ipairs(lista) do
      if e.raza and e.raza ~= raza then
        if not quedan then
          quedan = {}
          for j = 1, i - 1 do quedan[j] = lista[j] end
        end
      elseif quedan then
        quedan[#quedan + 1] = e
      end
    end
    return quedan or lista
  end
  for _, s in ipairs(R.secciones or {}) do
    for _, p in ipairs(s.pasos or {}) do
      if p.wp then p.wp = DeMiRaza(p.wp) end
    end
  end
  if R.instructoresClase then R.instructoresClase = DeMiRaza(R.instructoresClase) end
  if R.destinosClase then R.destinosClase = DeMiRaza(R.destinosClase) end
  if R.entrenamiento then R.entrenamiento = DeMiRaza(R.entrenamiento) end
  if R.hechizosExtra then R.hechizosExtra = DeMiRaza(R.hechizosExtra) end
end

local function ListarRutas()
  local rutas = GuiaAventurero_Rutas or {}
  for i = 1, #rutas do
    local marca = (RUTA and rutas[i].id == RUTA.id) and (VERDE .. GL.L" (activa)" .. FIN) or ""
    Mensaje(rutas[i].id .. ": " .. GL.L(tostring(rutas[i].nombre or "")) .. marca)   -- 9.7.4: en inglés salía el nombre en español
  end
  Mensaje(GL.L"Para cambiar: /ga ruta <id> y después /reload")
end

local function Rama(nombre)
  local ramas = RUTA.ramas or {}
  for i = 1, #ramas do
    if ramas[i].nombre == nombre then return ramas[i] end
  end
  return nil
end

-- Puntos de una rama segun el plan hasta un nivel (un punto por nivel desde el 10).
local function PuntosRama(nombre, nivel)
  local total = 0
  for i = 1, #RUTA.talentos do
    local t = RUTA.talentos[i]
    if t.rama == nombre and nivel >= t.d then
      total = total + math.min(nivel, t.h) - t.d + 1
    end
  end
  return total
end
GL.PuntosRama103 = PuntosRama

------------------------------------------------------------------------
-- Piezas de la interfaz (estilo propio: fondos planos, bordes finos e iconos del juego)
------------------------------------------------------------------------
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil

local function Color(t)
  return t[1], t[2], t[3], t[4] or 1
end

-- Fondo plano con borde de 1 pixel (o solo fondo si el cliente no tiene backdrops).
local function Caja(f, fondo, borde)
  if f.SetBackdrop then
    if not f.cajaHecha then
      f:SetBackdrop({ bgFile = BLANCO8, edgeFile = BLANCO8, edgeSize = 1 })
      f.cajaHecha = true
    end
    f:SetBackdropColor(Color(fondo))
    f:SetBackdropBorderColor(Color(borde or fondo))
  else
    if not f.fondoCaja then
      f.fondoCaja = f:CreateTexture(nil, "BACKGROUND")
      f.fondoCaja:SetAllPoints()
    end
    f.fondoCaja:SetColorTexture(Color(fondo))
  end
end
GL.CajaRC3 = Caja   -- rc3 (RC2-REAL-006): el mismo fondo con borde para el desplegable de ranuras

-- Borde de 1 pixel hecho con cuatro lineas (sirve sobre barras, que no admiten backdrop).
local function Marco4(f, c)
  local function Linea()
    local t = f:CreateTexture(nil, "OVERLAY")
    t:SetColorTexture(Color(c))
    return t
  end
  local arriba, abajo, izq, der = Linea(), Linea(), Linea(), Linea()
  arriba:SetHeight(1); arriba:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0); arriba:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  abajo:SetHeight(1); abajo:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0); abajo:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  izq:SetWidth(1); izq:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0); izq:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  der:SetWidth(1); der:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0); der:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  return { arriba, abajo, izq, der }
end

-- Sombra suave alrededor de una ventana (un halo oscuro y translucido detras).
local function Sombra(f)
  if not PLANTILLA then return end
  local ok, sombra = pcall(CreateFrame, "Frame", nil, f, PLANTILLA)
  if not ok or not sombra or not sombra.SetBackdrop then return end
  sombra:SetPoint("TOPLEFT", f, "TOPLEFT", -4, 4)
  sombra:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 4, -4)
  sombra:SetFrameLevel(math.max((f:GetFrameLevel() or 1) - 1, 0))
  sombra:SetBackdrop({ edgeFile = BLANCO8, edgeSize = 4 })
  sombra:SetBackdropBorderColor(0, 0, 0, 0.30)
  f.sombra = sombra
end

-- Linea fina de color en el borde de arriba de una ventana.
local function Acento(f, alto)
  local t = f:CreateTexture(nil, "ARTWORK")
  t:SetHeight(alto or 2)
  t:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
  t:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
  PorTema(function() t:SetColorTexture(Color(COLOR.acento)) end)
  return t
end

-- Pone un icono; si el archivo no existe en el cliente, pone el interrogante.
local function PonerIcono(tex, ruta, recortar)
  local tipo = type(ruta)
  if (issecretvalue and issecretvalue(ruta)) or (tipo ~= "string" and tipo ~= "number") or ruta == "" then ruta = INTERROGANTE end
  local ok, puesto = pcall(tex.SetTexture, tex, ruta)
  if not ok or puesto == false then
    local respaldo, resultado = pcall(tex.SetTexture, tex, INTERROGANTE)
    if not respaldo or resultado == false then pcall(tex.SetTexture, tex, nil) end
  end
  if recortar == false then
    tex:SetTexCoord(0, 1, 0, 1)
  else
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)   -- quita el borde de los iconos
  end
end

local function Texto(padre, fuente, horizontal)
  local t = padre:CreateFontString(nil, "OVERLAY", fuente or "GameFontHighlightSmall")
  t:SetJustifyH(horizontal or "LEFT")
  t:SetJustifyV("TOP")
  return t
end

local function UnaLinea(fs)
  if fs.SetWordWrap then fs:SetWordWrap(false) end
end

-- Área de lectura dentro de una ficha existente. No crea una ventana independiente.
-- Conservar la posición mientras se refresca la misma ficha y reiniciarla al cambiar de entrada.
function GL.CrearTextoDesplazableR10(padre, arriba, abajo)
  local visor = CreateFrame("ScrollFrame", nil, padre, "UIPanelScrollFrameTemplate")
  visor:SetPoint("TOPLEFT", padre, "TOPLEFT", 12, -arriba)
  visor:SetPoint("BOTTOMRIGHT", padre, "BOTTOMRIGHT", -32, abajo)
  local hijo = CreateFrame("Frame", nil, visor)
  hijo:SetSize(1, 1)
  visor:SetScrollChild(hijo)
  local texto = Texto(hijo, "GameFontHighlightSmall")
  texto:SetPoint("TOPLEFT", hijo, "TOPLEFT", 0, 0)
  texto:SetPoint("TOPRIGHT", hijo, "TOPRIGHT", 0, 0)
  if texto.SetWordWrap then texto:SetWordWrap(true) end
  local clave, anterior, maximo, pendienteReinicio = nil, nil, 0, false
  local function Numero(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
  local function Ajustar(reiniciar)
    pendienteReinicio = pendienteReinicio or reiniciar
    local ancho, alto = visor:GetWidth(), visor:GetHeight()
    if not Numero(ancho) or not Numero(alto) or ancho <= 0 or alto <= 0 then return end
    local pos = visor:GetVerticalScroll()
    hijo:SetWidth(ancho)
    local h = texto:GetStringHeight()
    if not Numero(h) or h < 0 then h = 0 end
    local altura = math.max(alto, math.ceil(h) + 2)
    hijo:SetHeight(altura)
    if visor.UpdateScrollChildRect then visor:UpdateScrollChildRect() end
    maximo = math.max(0, altura - alto)
    visor:SetVerticalScroll(pendienteReinicio and 0 or math.max(0, math.min(maximo, Numero(pos) and pos or 0)))
    pendienteReinicio = false
  end
  visor:EnableMouseWheel(true)
  visor:SetScript("OnMouseWheel", function(_, delta)
    if not Numero(delta) then return end
    local pos = visor:GetVerticalScroll()
    visor:SetVerticalScroll(math.max(0, math.min(maximo, (Numero(pos) and pos or 0) - delta * 36)))
  end)
  visor:HookScript("OnSizeChanged", function() Ajustar(false) end)
  visor:HookScript("OnShow", function() Ajustar(false) end)
  return texto, function(valor, id)
    local reiniciar = clave ~= id
    clave = id
    if anterior ~= valor then anterior = valor; texto:SetText(valor) end
    Ajustar(reiniciar)
  end
end

-- Tooltip: fijo (titulo y texto) o leido de los campos ayudaTitulo y ayudaTexto del marco.
local function Ayuda(f, titulo, texto)
  f.ayudaTitulo, f.ayudaTexto = titulo, texto
  f:SetScript("OnEnter", function(self)
    if not GameTooltip or not self.ayudaTitulo then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.ayudaTitulo, 1, 0.82, 0)
    if self.ayudaTexto then GameTooltip:AddLine(self.ayudaTexto, 1, 1, 1, true) end
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave", function()
    if GameTooltip then GameTooltip:Hide() end
  end)
end

-- estilo: nil (boton normal), "pestana" (plana, con linea de color abajo si esta activa),
-- "accion" (boton principal, con borde dorado) o "cerrar" (la X de la ventana).
local function CrearBoton(padre, texto, funcion, icono, alto, estilo)
  -- 9.4.2: con el idioma elegido a mano, los textos de las tablas de cada archivo se tradujeron antes de saber
  -- el idioma; aquí se traducen otra vez (lo que ya está traducido no cambia)
  if type(texto) == "string" and texto ~= "" and GL.L then texto = GL.L(texto) end
  alto = alto or 22
  local b = CreateFrame("Button", nil, padre, PLANTILLA)
  b:SetHeight(alto)
  b:SetWidth(80)
  local fondo, borde, colTexto = COLOR.boton, COLOR.botonBorde, { 0.82, 0.83, 0.88 }   -- 9.0: texto claro en vez de dorado
  if estilo == "pestana" then
    fondo, borde, colTexto = COLOR.pestana, COLOR.pestana, { 0.68, 0.68, 0.74 }
  elseif estilo == "accion" then
    fondo, borde, colTexto = COLOR.accion, COLOR.accionBorde, { 1, 1, 1 }
  elseif estilo == "cerrar" then
    fondo, borde, colTexto = COLOR.pestana, COLOR.pestana, { 0.80, 0.80, 0.85 }
  end
  b.estilo, b.colFondo, b.colBorde, b.colTexto = estilo, fondo, borde, colTexto
  table.insert(botonesTema, b)
  Caja(b, fondo, borde)
  local brillo = b:CreateTexture(nil, "HIGHLIGHT")
  brillo:SetAllPoints()
  if estilo == "cerrar" then
    brillo:SetColorTexture(0.90, 0.25, 0.25, 0.35)
  else
    brillo:SetColorTexture(1, 1, 1, 0.08)
  end
  b.brillo = brillo
  -- al pulsar, se oscurece
  b:SetPushedTexture(BLANCO8)
  local pulsado = b:GetPushedTexture()
  if pulsado then
    pulsado:SetAllPoints()
    pulsado:SetVertexColor(0, 0, 0, 0.30)
  end
  if estilo == "pestana" then
    b.linea = b:CreateTexture(nil, "OVERLAY")
    b.linea:SetHeight(2)
    b.linea:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    b.linea:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    PorTema(function() b.linea:SetColorTexture(Color(COLOR.acento)) end)
    b.linea:Hide()   -- 9.0: ya no se usa (selector segmentado)
  end
  b.texto = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  b.texto:SetTextColor(colTexto[1], colTexto[2], colTexto[3])
  if icono then
    b.icono = b:CreateTexture(nil, "ARTWORK")
    b.icono:SetWidth(alto - 8)
    b.icono:SetHeight(alto - 8)
    b.icono:SetPoint("LEFT", b, "LEFT", 5, 0)
    PonerIcono(b.icono, icono)
    b.texto:SetPoint("LEFT", b.icono, "RIGHT", 2, 0)
  else
    b.texto:SetPoint("LEFT", b, "LEFT", 4, 0)
  end
  b.texto:SetPoint("RIGHT", b, "RIGHT", -4, 0)
  UnaLinea(b.texto)
  b.texto:SetText(texto)
  b.etiqueta = texto
  b:SetScript("OnClick", function(self, ...) funcion(self, ...) end)   -- 7.9.7: el botón se pasa a la función (antes llegaba vacío y Llévame, No y Ver no hacían nada)
  b.SetActivo = function(self, activo)
    self.esActivo = activo and true or false
    if self.estilo == "pestana" then
      if activo then
        Caja(self, COLOR.segmento, COLOR.segmento)   -- 9.0: selector segmentado (sin línea abajo)
        self.texto:SetTextColor(1, 1, 1)
      else
        Caja(self, self.colFondo, self.colBorde)
        self.texto:SetTextColor(self.colTexto[1], self.colTexto[2], self.colTexto[3])
      end
    elseif activo and self.marcaTema then   -- 10.2.4: solo la flecha y los botones de las filas llevan el borde del tema
      Caja(self, COLOR.activo, COLOR.activoBorde)
      self.texto:SetTextColor(1, 1, 1)
    elseif activo then   -- 10.2.4 (C1): lo elegido, siempre con el relleno gris de Mazmorras y bandas
      Caja(self, COLOR.segmento, COLOR.segmento)
      self.texto:SetTextColor(1, 1, 1)
    else
      Caja(self, self.colFondo, self.colBorde)
      self.texto:SetTextColor(self.colTexto[1], self.colTexto[2], self.colTexto[3])
    end
  end
  return b
end

-- Con otro tema, todos los botones se pintan de nuevo con su estado de ahora.
table.insert(alCambiarTema, function()
  for i = 1, #botonesTema do
    local b = botonesTema[i]
    if b.esActivo or b.estilo == "accion" then b:SetActivo(b.esActivo) end   -- solo estos usan el color del tema
  end
end)

local function CrearBarra(padre, r, g, b)
  local barra = CreateFrame("StatusBar", nil, padre)
  barra:SetHeight(16)
  barra:SetStatusBarTexture(BLANCO8)
  barra:SetStatusBarColor(r, g, b, 0.95)
  barra:SetMinMaxValues(0, 1)
  barra:SetValue(0)
  local fondo = barra:CreateTexture(nil, "BACKGROUND")
  fondo:SetAllPoints()
  fondo:SetColorTexture(0.02, 0.02, 0.04, 0.90)
  -- brillo suave en la mitad de arriba y borde fino
  local brillo = barra:CreateTexture(nil, "OVERLAY")
  brillo:SetPoint("TOPLEFT", barra, "TOPLEFT", 1, -1)
  brillo:SetPoint("TOPRIGHT", barra, "TOPRIGHT", -1, -1)
  brillo:SetHeight(6)
  brillo:SetColorTexture(1, 1, 1, 0.08)
  Marco4(barra, COLOR.botonBorde)
  barra.texto = barra:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  barra.texto:SetPoint("CENTER", barra, "CENTER", 0, 0)
  barra.texto:SetShadowOffset(1, -1)
  barra.texto:SetShadowColor(0, 0, 0, 1)
  return barra
end

-- Marco con borde fino y un icono dentro.
local function CrearMarcoIcono(padre, lado)
  local m = CreateFrame("Frame", nil, padre, PLANTILLA)
  m:SetWidth(lado)
  m:SetHeight(lado)
  Caja(m, COLOR.icono, COLOR.iconoBorde)
  m.icono = m:CreateTexture(nil, "ARTWORK")
  m.icono:SetPoint("TOPLEFT", m, "TOPLEFT", 1, -1)
  m.icono:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", -1, 1)
  return m
end

-- Coloca botones en fila, todos del mismo ancho.
local ANCHO_PONER_TAL = 104   -- botón "Poner talentos" a la derecha de las ramas

local function Encadenar(botones, padre, x, y)
  for i = 1, #botones do
    if i == 1 then
      botones[i]:SetPoint("TOPLEFT", padre, "TOPLEFT", x, y)
    else
      botones[i]:SetPoint("LEFT", botones[i - 1], "RIGHT", 6, 0)
    end
  end
end

local function Repartir(botones, ancho, porTexto)
  local n = #botones
  if n == 0 then return end
  local w = math.floor((ancho - (n - 1) * 6) / n)
  -- 10.1.1 (C16 U-01): con porTexto, reparto por el ancho de cada texto. Si todos caben en el reparto igual, o si
  -- juntos no caben, se reparte como antes; si solo alguno se corta y hay sitio, cada botón mide su texto (más el
  -- icono y los márgenes) y el sobrante se reparte por igual. El ancho total de la fila no cambia.
  -- (A7-C02: va dentro de Repartir para no añadir locales al trozo principal.)
  if porTexto then
    local libre = ancho - (n - 1) * 6
    local necesita, suma, cortado = {}, 0, false
    for i = 1, n do
      local b = botones[i]
      local fs = b.texto
      local f = fs and (fs.GetUnboundedStringWidth or fs.GetStringWidth)
      local ok, t = false, nil
      if f then ok, t = pcall(f, fs) end
      t = ok and tonumber(t) or 0
      if not (t == t and t > 0 and t < math.huge) then t = 0 end
      local icono = b.icono and ((tonumber(b.icono:GetWidth()) or 0) + 2) or 0
      necesita[i] = math.ceil(t) + 8 + icono
      suma = suma + necesita[i]
      if necesita[i] > w then cortado = true end
    end
    if cortado and suma <= libre then
      local extra = math.floor((libre - suma) / n)
      for i = 1, n do botones[i]:SetWidth(necesita[i] + extra) end
      return
    end
  end
  for i = 1, n do botones[i]:SetWidth(w) end
end

local function AnchoContenido()
  return ((frame and frame:GetWidth()) or ANCHO) - GL.IZQ - MARGEN
end

local function AltoContenido()
  local sub = (GuiaAventureroDB and GRUPOS[GuiaAventureroDB.modo]) and ALTO_SUB or 0
  return ((frame and frame:GetHeight()) or ALTO) - ARRIBA - ABAJO - sub
end

-- Tamano de letra del texto del paso: 13 por el deslizador de Opciones (del 80 % al 150 %).
local function TamTextoPaso()
  local f = (GuiaAventureroDB and GuiaAventureroDB.tamTexto) or 1
  if GuiaAventureroDB and GuiaAventureroDB.lectura == true then f = f * 1.3 end   -- 8.9.5: modo lectura
  return math.floor(13 * f + 0.5)
end

-- Alto real de un texto ya escrito; si el juego aun no lo sabe, se estima.
local function Alto(fs, texto, linea, ancho)
  local h = fs.GetStringHeight and fs:GetStringHeight()
  if not h or h <= 0 then
    local limpio = string.gsub(texto or "", "|c%x%x%x%x%x%x%x%x", "")
    limpio = string.gsub(limpio, "|r", "")
    local porLinea = math.max(10, math.floor((ancho or 360) / ((linea or 12) * 0.5)))
    local lineas = 0
    for parte in string.gmatch(limpio .. "\n", "(.-)\n") do
      lineas = lineas + math.max(1, math.ceil(string.len(parte) / porLinea))
    end
    h = lineas * (linea or 12)
  end
  return h
end

-- Rellena las filas desde 'inicio' mientras quepan en 'disponible' (pixeles). Devuelve el ultimo mostrado.
local function LlenarLista(filas, disponible, inicio, total, rellenar)
  local usado, ultimo, cortar = 0, inicio - 1, false
  for k = 1, #filas do
    local fila = filas[k]
    local i = inicio + k - 1
    if not cortar and i <= total then
      local h = rellenar(fila, i)
      if k == 1 or usado + h + HUECO <= disponible then
        usado = usado + h + HUECO
        ultimo = i
        fila:Show()
      else
        cortar = true
        fila:Hide()
      end
    else
      fila:Hide()
    end
  end
  return ultimo
end

------------------------------------------------------------------------
local PosicionEnRuta, PasosHechos, RefrescarCabecera   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Refresco de los paneles
------------------------------------------------------------------------
function PosicionEnRuta()
  if GL.PosicionItinerario then
    local n, t = GL.PosicionItinerario()
    if n then return n, t end
  end
  local db = GuiaAventureroDB
  local antes, total = 0, 0
  for i = 1, NumSecciones() do
    local n = #RUTA.secciones[i].pasos
    if i < db.seccion then antes = antes + n end
    total = total + n
  end
  return antes + db.paso, total
end

-- Pasos hechos de verdad (6.1): misiones completadas o ignoradas; los manuales cuentan si quedaron atrás.
-- R5: invalidar al cambiar la generación de estados, incluso sin mover el paso. Mantener el límite
-- de 3 s para cambios sin evento. Un prefijo de manuales y los comienzos de sección permiten
-- contar en O(1) al avanzar, retroceder o repintar sin volver a recorrer todos los pasos.
local cachePasos = { t = -100 }
function PasosHechos()
  if GL.ProgresoItinerario then
    local h, t, hs, ts = GL.ProgresoItinerario()
    if h then return h, t, hs, ts end
  end
  local ahora = (GetTime and GetTime()) or 0
  local gen = GL._genEstados or 0
  local db = GuiaAventureroDB
  local prefijo, inicios = cachePasos.prefijo, cachePasos.inicios
  local valida = GetTime and prefijo and cachePasos.ruta == RUTA and cachePasos.secciones == RUTA.secciones
    and cachePasos.db == db and cachePasos.gen == gen and ahora >= cachePasos.t and ahora - cachePasos.t < 3
  if not valida then
    -- Si una consulta falla, no reutilizar un prefijo a medio reconstruir.
    cachePasos.ruta = nil
    prefijo, inicios = prefijo or {}, inicios or {}
    prefijo[0] = 0
    local n, hechos, manuales = 0, 0, 0
    local secciones = NumSecciones()
    local prefijoH = cachePasos.prefijoH or {}   -- rc2 (Q17): pasos hechos acumulados, para el progreso de la sección
    prefijoH[0] = 0
    for i = 1, secciones do
      inicios[i] = n
      local pasos = RUTA.secciones[i].pasos
      for j = 1, #pasos do
        n = n + 1
        local e = EstadoPaso(pasos[j])
        if e == "hecho" then hechos = hechos + 1
        elseif e == "manual" then manuales = manuales + 1 end
        prefijo[n] = manuales
        prefijoH[n] = hechos
      end
    end
    for k = #prefijoH, n + 1, -1 do prefijoH[k] = nil end
    cachePasos.prefijoH = prefijoH
    for k = #prefijo, n + 1, -1 do prefijo[k] = nil end
    for k = #inicios, secciones + 1, -1 do inicios[k] = nil end
    cachePasos.prefijo, cachePasos.inicios = prefijo, inicios
    cachePasos.total, cachePasos.hechos = n, hechos
    cachePasos.t, cachePasos.ruta, cachePasos.gen = ahora, RUTA, gen
    cachePasos.secciones, cachePasos.db = RUTA.secciones, db
  end
  local actual = inicios[db.seccion] and (inicios[db.seccion] + db.paso) or PosicionEnRuta()
  local n = cachePasos.total
  local anteriores = math.max(0, math.min(n, math.ceil(actual) - 1))
  -- rc2 (Q17): también los de la sección actual (hechos + manuales que ya dejaste atrás en ella), sin recalcular nada
  local hs, ts
  local ini = inicios[db.seccion]
  local sec = RUTA.secciones[db.seccion]
  local pH = cachePasos.prefijoH
  if ini and sec and pH and pH[ini] and pH[ini + #sec.pasos] then
    ts = #sec.pasos
    local antes = math.max(ini, math.min(anteriores, ini + ts))
    hs = (pH[ini + ts] - pH[ini]) + (prefijo[antes] - prefijo[ini])
    hs = math.max(0, math.min(ts, hs))
  end
  return cachePasos.hechos + prefijo[anteriores], n, hs, ts
end

-- 9.0: el subtítulo ya no se ve; su texto solo hace falta en la ayuda del icono, así que se calcula al pasar el ratón
function GL.TextoCabecera()
  local nivel = UnitLevel("player") or 1
  local extra = ""
  local xp, xpMax = Seguro(UnitXP and UnitXP("player")), Seguro(UnitXPMax and UnitXPMax("player"))
  if type(xp) == "number" and type(xpMax) == "number" and xpMax > 0 then
    extra = extra .. "  ·  " .. AZUL .. math.floor(xp * 100 / xpMax) .. GL.L" % de XP" .. FIN
  end
  local contar = (C_QuestLog and C_QuestLog.GetNumQuestLogEntries) or GetNumQuestLogEntries
  if contar then
    local ok, _, misiones = pcall(contar)
    misiones = ok and Seguro(misiones)
    if type(misiones) == "number" then
      extra = extra .. GRIS .. "  ·  " .. misiones .. (misiones == 1 and GL.L" misión" or GL.L" misiones") .. FIN
    end
  end
  local colorNombre = AMARILLO   -- 8.8: con el tema Clase, el nombre sale en el color de la clase
  if GL.temaActivo == "clase" then
    local okC, r, g, b = pcall(GL.ColorDeClase)
    if okC and r then colorNombre = string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5)) end
  end
  return colorNombre .. RUTA.nombre .. FIN .. GRIS .. GL.L"  ·  nivel " .. nivel .. FIN .. extra
end

function RefrescarCabecera()
  if ui.botonFlecha and flecha then ui.botonFlecha:SetActivo(flecha:IsShown()) end
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local Preparacion, RefrescarGuia, RefrescarTalentos, ContarObjeto, MaterialesPaso   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- 6.2: recuperación de ruta. Si estás en otra zona que la de tu paso, busca el paso pendiente más cercano
-- de la zona donde estás para ofrecer retomar ahí.
------------------------------------------------------------------------
local function MapasDeMiZona()
  return GL.MapasZonaR14()
end

local cacheRetomar = { t = -100 }
local function BuscarRetomar(zona, mapas)
  local ahora = (GetTime and GetTime()) or 0
  if GetTime and cacheRetomar.ruta == RUTA and cacheRetomar.zona == zona
      and cacheRetomar.seccion == GuiaAventureroDB.seccion and cacheRetomar.paso == GuiaAventureroDB.paso
      and ahora >= cacheRetomar.t and ahora - cacheRetomar.t < 5 then
    -- La zona puede tener varios mapas con el mismo nombre. Comparar también el conjunto de mapas.
    local iguales = true
    for m in pairs(mapas) do if not cacheRetomar.mapas[m] then iguales = false; break end end
    if iguales then for m in pairs(cacheRetomar.mapas) do if not mapas[m] then iguales = false; break end end end
    if iguales then return cacheRetomar.r end
  end
  local mejor, mejorDist, mejorOrden
  local actual = PosicionEnRuta()
  local n = 0
  for s = 1, NumSecciones() do
    local pasos = RUTA.secciones[s].pasos
    for p = 1, #pasos do
      n = n + 1
      local visibles
      for _, destino in ipairs(pasos[p].wp or {}) do
        if destino.q and (mapas[destino.m] or (zona ~= "" and destino.z == zona)) then
          visibles = GL.PasoDisponible(pasos[p]).wp
          break
        end
      end
      for i, d in ipairs(visibles or {}) do
        if (mapas[d.m] or (zona ~= "" and d.z == zona)) and DestinoHecho(d) == false then
          local ok, este, _, dist = false, nil, nil, nil
          if GL.Vector then ok, este, _, dist = pcall(GL.Vector, d) end
          dist = (ok and este and dist) or 1e9
          local orden = math.abs(n - actual)
          if not mejor or dist < mejorDist or (dist == mejorDist and orden < mejorOrden) then
            mejor, mejorDist, mejorOrden = { s = s, p = p, i = i, d = d, dist = dist }, dist, orden
          end
        end
      end
    end
  end
  cacheRetomar.t, cacheRetomar.ruta, cacheRetomar.zona = ahora, RUTA, zona
  cacheRetomar.seccion, cacheRetomar.paso = GuiaAventureroDB.seccion, GuiaAventureroDB.paso
  cacheRetomar.mapas = cacheRetomar.mapas or {}
  for m in pairs(cacheRetomar.mapas) do cacheRetomar.mapas[m] = nil end
  for m in pairs(mapas) do cacheRetomar.mapas[m] = true end
  cacheRetomar.r = mejor
  return mejor
end

-- (declarada antes del do) local Preparacion   -- 6.3: se define más abajo (necesita ContarObjeto)

-- 6.3: ¿el paso siguiente es en otra zona? Devuelve la zona actual del paso y la del siguiente.
local function CambioDeZona(p)
  local d = p.wp and p.wp[1]
  local proximo = GL.ProximosPasos(1)[1]
  local sig = proximo and proximo.paso
  local d2 = sig and sig.wp and sig.wp[1]
  if d and d2 and d.z and d2.z and d.z ~= d2.z then return d.z, d2.z, d.m end
  return nil
end

-- Avisos encima de la caja del paso: desvío de la flecha, paso en otra zona y preparación antes de irte.
-- Devuelve el alto que ocupan.
local function RefrescarAvisos(p, ancho)
  local db = GuiaAventureroDB
  local y = 0
  if destinoExtra and DestinoHecho(destinoExtra) == true then destinoExtra = nil end
  if destinoExtra then
    ui.desvio.texto:SetText(AZUL .. GL.L"Desvío:" .. FIN .. GL.L" la flecha va a " .. tostring(destinoExtra.n))
    ui.desvio:Show()
    y = y + 28
  else
    ui.desvio:Hide()
  end
  ui.aviso:Hide()
  ui.aviso.retomar, ui.aviso.contextoR14 = nil, nil
  local d = p.wp and p.wp[db.destino]
  local zona = GL.ZonaTextoR14(GetZoneText)
  if d and d.z and zona ~= "" and GL.TransitoLibreR14() and ui.zonaDescartada ~= zona then
    local mapas, origen = MapasDeMiZona()
    if origen and not mapas[d.m] and d.z ~= zona then
      local r = BuscarRetomar(zona, mapas)
      if r then
        local donde = GL.TituloTramo(RUTA.secciones[r.s])
        local lejos = (r.dist < 1e8) and (GL.L", a " .. math.floor(r.dist * 0.9144 + 0.5) .. " m") or ""   -- 9.7.4: en inglés salía «a 88 m»
        ui.aviso.retomar = r
        ui.aviso.contextoR14 = { ruta=RUTA, mapa=origen, zona=zona, s=db.seccion, p=db.paso, i=db.destino }
        ui.aviso.texto:SetWidth(ancho - 18)
        ui.aviso.texto:SetText(AMARILLO .. GL.L"Te has desviado:" .. FIN .. GL.L" estás en " .. BLANCO .. zona .. FIN ..
          GL.L" y tu paso es en " .. d.z .. ".\n" .. GRIS .. GL.L"El paso pendiente más cercano: sección " .. r.s .. GL.L", paso " ..
          r.p .. " (" .. donde .. ")" .. lejos .. "." .. FIN)
        ui.aviso:ClearAllPoints()
        ui.aviso:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, -(Y_CAJA - 4 + y))
        ui.aviso:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, -(Y_CAJA - 4 + y))
        ui.aviso:Show()
        y = y + 76
      else
        local directo = GL.TextoTransporteDirecto and GL.TextoTransporteDirecto(d.m)
        local otro = GL.OtroContinente and GL.OtroContinente(d.m)
        if directo or otro then
        -- 9.6: en otro continente y sin pasos de la ruta aquí: al menos decir dónde está tu paso
        ui.aviso.retomar = nil
        ui.aviso.texto:SetWidth(ancho - 18)
        ui.aviso.texto:SetText(AMARILLO .. (otro and GL.L"Estás en otro continente:" or GL.L"Transporte entre zonas:") .. FIN .. " " .. BLANCO .. zona .. FIN ..
          GL.L". Tu paso es en " .. tostring(d.z) .. ".\n" .. GRIS .. (directo or (GL.TextoTransporte and GL.TextoTransporte(d.m)) or GL.L"Vuelve en barco, zepelín o con la piedra de hogar; la flecha te guía al llegar.") .. FIN)
        ui.aviso:ClearAllPoints()
        ui.aviso:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, -(Y_CAJA - 4 + y))
        ui.aviso:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, -(Y_CAJA - 4 + y))
        ui.aviso:Show()
        y = y + 76
        end
      end
    end
  end
  if ui.aviso.btnRetomar then GL.Mostrar(ui.aviso.btnRetomar, ui.aviso.retomar ~= nil) end
  -- 6.3: preparación antes de dejar la zona (o cuando la pides con /ga preparar)
  ui.prep:Hide()
  local zonaPaso, zonaSig, mapaPaso = CambioDeZona(p)
  if ui.prepForzada then zonaPaso = zonaPaso or (d and d.z) end
  -- 9.4.2: fuera de la Guía. Al cambiar de zona sale como aviso en el centro de la pantalla, una vez por zona;
  -- /ga preparar la sigue enseñando aquí entera.
  -- Comparar el mapa del primer destino, incluso si el juego y la guía usan idiomas distintos.
  -- Un paso pendiente en otro continente no consume el aviso para cuando lleguemos.
  if zonaPaso and not ui.prepForzada and ui.prepAvisada ~= zonaPaso and GL.LineasAntesDeSalir and GL.LanzarAvisoFuera
      and ((mapaPaso and GL.EnMapaR14(mapaPaso)) or (not mapaPaso and zona == zonaPaso)) then
    ui.prepAvisada = zonaPaso
    local okS, lineasS = pcall(GL.LineasAntesDeSalir, zonaPaso)
    -- 10.1.1 (C17 P-01): en ciudad o posada, también reparar y los hechizos por aprender (avisos que ya existen)
    if okS and type(lineasS) == "table" and GL.LineasCiudadP01 then
      local okC, ciudad = pcall(GL.LineasCiudadP01, zonaPaso)
      if okC and type(ciudad) == "table" then for _, l in ipairs(ciudad) do lineasS[#lineasS + 1] = l end end
    end
    if okS and type(lineasS) == "table" and #lineasS > 0 then
      local primera = tostring(lineasS[1][1] or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
      pcall(GL.LanzarAvisoFuera, GL.L"Antes de salir de " .. zonaPaso, primera .. (#lineasS > 1 and ("  (+" .. (#lineasS - 1) .. ")") or ""), false,
        function()   -- 9.4.2: clic: la lista entera de la zona en la Guía
          -- 10.1.1 (corrección A7-C01): antes llamaba a GL.comandos["preparar"], que desde la 9.7 es la preparación
          -- de mazmorras de Herramientas97.lua, y el clic enseñaba esa lista en vez de «Antes de salir de» la zona.
          ui.prepForzada = true
          if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
          if GL.AbrirModo then GL.AbrirModo("guia") end
        end)
    end
  end
  if zonaPaso and Preparacion and ui.prepForzada then
    local ok, alto = pcall(Preparacion, zonaPaso, zonaSig, ancho)
    if ok and alto then
      ui.prep:ClearAllPoints()
      ui.prep:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, -(Y_CAJA - 4 + y))
      ui.prep:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, -(Y_CAJA - 4 + y))
      ui.prep:SetHeight(alto)
      ui.prep:Show()
      y = y + alto + 6
    elseif not ok and GL.Fallo(GL.L"preparación", alto) then
      Mensaje(GL.L"error en la preparación: " .. tostring(alto))
    end
  end
  if ui.desvio:IsShown() then
    ui.desvio:ClearAllPoints()
    ui.desvio:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, -(Y_CAJA - 4))
    ui.desvio:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, -(Y_CAJA - 4))
  end
  return y
end

-- B1-UI-001: la lista consultiva no puede desplazar la misión actual.
-- Se pinta después de los objetivos y queda plegada por defecto (solo estado de interfaz).
function GL.PintarMaterialesRutaBeta1(y, ancho)
  if ui.materialesRutaR3 then ui.materialesRutaR3:Hide() end
  if ui.materialesResumenRC2 then ui.materialesResumenRC2:Hide() end
  local boton = ui.materialesRutaBoton
  if boton then boton:Hide() end
  if not boton or not GL.TextoMaterialesRutaR3 then return y end
  local ok, texto, materiales = pcall(GL.TextoMaterialesRutaR3)
  if not ok then texto, materiales = nil, nil end
  if GL.TextoParadaRutaR17 then
    local bien, parada = pcall(GL.TextoParadaRutaR17, materiales)
    if bien and type(parada) == "string" and parada ~= "" then
      texto = parada .. (type(texto) == "string" and texto ~= "" and ("\n\n" .. texto) or "")
      ok = true
    end
  end
  if not ok or type(texto) ~= "string" or texto == "" then return y end
  local abierto = ui.materialesRutaAbiertos == true
  -- rc2 (Q23): lo que tienes, lo que falta y lo que no se puede confirmar, con los datos ya calculados
  local resumen = GL.QoL and type(materiales) == "table" and GL.QoL.ResumenMateriales(materiales) or nil
  boton:ClearAllPoints()
  boton:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, y - 6)
  boton:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, y - 6)
  boton.texto:SetText((abierto and "-  " or "+  ") .. (GL.ingles and "Materials and town stops" or "Materiales y paradas") ..
    (resumen and GL.QoL.EtiquetaMateriales(resumen) or ""))

  boton:SetActivo(abierto)
  boton:Show()
  y = y - 28
  if abierto then
    -- rc2 (Q23): resumen aparte, encima del listado (el texto del listado no cambia: B1-UI-002)
    local lineas = resumen and GL.QoL.LineasMateriales(resumen)
    if lineas then
      if not ui.materialesResumenRC2 then ui.materialesResumenRC2 = GL.Texto(ui.panelGuia, "GameFontHighlightSmall") end
      local r = ui.materialesResumenRC2
      local anchoR = math.max(1, ancho - 16)
      y = y - 6
      r:ClearAllPoints(); r:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 8, y)
      r:SetWidth(anchoR); r:SetText(lineas); r:Show()
      y = y - Alto(r, lineas, 15, anchoR) - 4
    end
    -- B1-UI-002: solo presentación. Cada fila consultiva es un bloque separado.
    -- Los datos originales y los otros consumidores de los avisos no cambian.
    local filas = {}
    local cabecera = true
    for linea in (texto .. "\n"):gmatch("(.-)\n") do
      if linea == "" then
        cabecera = true  -- separación de paradas y materiales
      else
        local nombre, detalle = linea:match("^(.- x%d+ %([^)]*%):) (.+)$")
        if not nombre then nombre, detalle = linea:match("^(.- x%d+) · (.+)$")
          if nombre then detalle = "· " .. detalle end
        end
        if not nombre then nombre, detalle = linea:match("^(Capítulo [IVX]+:) (.+)$") end
        if not nombre then nombre, detalle = linea:match("^(Chapter [IVX]+:) (.+)$") end
        if cabecera or linea:sub(-1) == ":" then
          filas[#filas+1] = AMARILLO .. linea .. FIN
        elseif nombre then
          filas[#filas+1] = AMARILLO .. nombre .. FIN .. "\n" .. detalle:gsub(" · ", "\n· ")
        else
          filas[#filas+1] = linea
        end
        cabecera = false
      end
    end
    local presentado = table.concat(filas, "\n\n")
    if not ui.materialesRutaR3 then ui.materialesRutaR3 = GL.Texto(ui.panelGuia, "GameFontHighlightSmall") end
    local f = ui.materialesRutaR3
    local anchoTexto = math.max(1, ancho - 16)
    y = y - 6
    f:ClearAllPoints(); f:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 8, y)
    if f.SetSpacing then f:SetSpacing(2) end
    f:SetWidth(anchoTexto); f:SetText(presentado); f:Show()
    y = y - Alto(f, presentado, 15, anchoTexto) - 12
  end
  return y
end

function RefrescarGuia()
  local db = GuiaAventureroDB
  local s, p = PasoActual()
  local ancho, alto = AnchoContenido(), AltoContenido()

  Y_CAJA = 82 + GL.CabeceraTramo(ui, ancho)
  local tramo, numTramo = GL.TramoActual()
  local ritmo = GL.TextoRitmo and GL.TextoRitmo()   -- 6.9: XP por hora y tiempo para el siguiente nivel
  ui.niveles:SetText(GRIS .. GL.L"Sección " .. numTramo .. GL.L" de " .. NumSecciones() .. FIN .. (ritmo and ("  ·  " .. ritmo) or "") ..
    ((GL.TextoDescansada and GL.TextoDescansada()) or ""))   -- 7.4
  if GL.PintarChips then pcall(GL.PintarChips, ui, tramo, db, ritmo, numTramo) end   -- 8.9.5: la misma información en etiquetas
  local hechos, total, hechosSec, totalSec = PasosHechos()
  ui.progreso:SetMinMaxValues(0, total)
  ui.progreso:SetValue(hechos)
  local estim = GL.TextoTiempoSeccion and GL.TextoTiempoSeccion()   -- 7.5.7: tiempo estimado para acabar la sección
  -- rc2 (Q17): progreso de la sección actual (pasos y porcentaje)
  local textoSec = (hechosSec and totalSec and totalSec > 0) and (GL.L"Sección " .. hechosSec .. "/" .. totalSec .. " · " .. math.floor(hechosSec * 100 / totalSec) .. " %") or nil
  if estim then
    ui.progreso.texto:SetText(GL.L"Ruta " .. hechos .. "/" .. total .. " · " .. math.floor(hechos * 100 / total) .. " %  ·  " .. (textoSec and (textoSec .. "  ·  ") or "") .. estim)
  elseif textoSec then
    ui.progreso.texto:SetText(GL.L"Ruta " .. hechos .. "/" .. total .. " · " .. math.floor(hechos * 100 / total) .. " %  ·  " .. textoSec)
  else
    ui.progreso.texto:SetText(GL.L"Ruta: " .. hechos .. GL.L" de " .. total .. GL.L" pasos hechos  (" .. math.floor(hechos * 100 / total) .. " %)")
  end
  GL._progresoSeccionRC2 = { hechosSec, totalSec }   -- pruebas

  -- 9.6: Guía clara (GuiaClara.lua): tarjetas Coger, Hacer y Entregar en lugar de la caja del paso y los objetivos
  local clara = (GL.PintarGuiaClara and GL.GuiaClaraActiva() and not (GL.ModoLectura and GL.ModoLectura())) and true or false
  if GL.GuiaClaraOcultar then pcall(GL.GuiaClaraOcultar, clara) end
  if ui.ultimoPasoExtra ~= db.seccion .. ":" .. db.paso then
    destinoExtra = nil; ui.sel = nil
    ui.materialesRutaAbiertos = false
    if ui.despGuia then ui.despGuia:Arriba() end
  end
  ui.ultimoPasoExtra = db.seccion .. ":" .. db.paso
  if ui.materialesRutaR3 then ui.materialesRutaR3:Hide() end
  if ui.materialesResumenRC2 then ui.materialesResumenRC2:Hide() end
  if ui.materialesRutaBoton then ui.materialesRutaBoton:Hide() end

  -- 6.2: avisos de desvío y de zona encima de la caja del paso
  local yAvisos = RefrescarAvisos(p, ancho)
  local y
  if clara then
    -- 9.7.9.7: la fila Atrás / Mi nivel / Siguiente / ? se queda arriba: las tarjetas empiezan donde la caja del paso
    local okC, hC = pcall(GL.PintarGuiaClara, ui.panelGuia, Y_CAJA + yAvisos, ancho)
    if okC and type(hC) == "number" then
      ui.caja:Hide(); ui.acciones:Hide(); ui.sinDestino:Hide(); ui.cabAvisos:Hide()
      for g = 1, 3 do ui.grupos[g]:Hide() end
      for i = 1, MAX_DESTINOS do ui.destinos[i]:Hide() end
      if GL.OcultarLinea then pcall(GL.OcultarLinea) end
      ui.ultimoPaso = db.seccion .. ":" .. db.paso
      y = -(Y_CAJA + yAvisos + hC)
    else
      clara = false
      if GL.Fallo(GL.L"guía clara", hC) then Mensaje(GL.L"guía clara: " .. tostring(hC)) end
      if GL.GuiaClaraOcultar then pcall(GL.GuiaClaraOcultar, false) end
    end
  end
  if not clara then   -- 9.6: la Guía de antes (sin sangrar de nuevo para no mover todo el bloque)
  ui.caja:Show()
  if GL.LineaAntes then   -- 9.0: línea de tiempo, el paso anterior encima de la caja (Guia9.lua)
    local okL, hL = pcall(GL.LineaAntes, ui.panelGuia, Y_CAJA - 4 + yAvisos, ancho)
    if okL and type(hL) == "number" then yAvisos = yAvisos + hL elseif not okL and GL.Fallo(GL.L"línea de tiempo", hL) then Mensaje(GL.L"línea de tiempo: " .. tostring(hL)) end
  end
  ui.caja:ClearAllPoints()
  ui.caja:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, -(Y_CAJA + yAvisos))
  ui.caja:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, -(Y_CAJA + yAvisos))

  -- caja del paso
  local estado = EstadoPaso(p)
  -- 10.0.1 (C6): «Paso n/m» como la compacta; antes «Paso n de m · tipo» se cortaba con la ventana de 400 px
  ui.pasoNum:SetText(AMARILLO .. GL.TextoContador():gsub("^%l", string.upper) .. FIN .. ((GL.EtiquetaPaso and db.iconosPaso ~= false) and ("   " .. GL.EtiquetaPaso(db.seccion, db.paso)) or ""))
  if estado == "hecho" then
    ui.pasoEstado:SetText(VERDE .. GL.L"Hecho" .. FIN)
  elseif estado == "pendiente" then
    ui.pasoEstado:SetText(AMARILLO .. GL.L"En curso" .. FIN)
  else
    ui.pasoEstado:SetText(GRIS .. GL.L"Sin misiones" .. FIN)
  end
  local texto = Colorear(p.t)
  if GL.Resaltar then   -- 8.9.5: PNJ, lugares y acciones con color
    local okT, t2 = pcall(GL.Resaltar, texto, p)
    if okT and type(t2) == "string" then texto = t2 end
  end
  -- 7.0: retrato del PNJ del destino a la izquierda del texto (Experiencia.lua); devuelve el hueco que ocupa
  local okR, r = pcall(function() return GL.ActualizarRetrato and GL.ActualizarRetrato(ui.caja, DestinoActual()) end)
  r = (okR and type(r) == "number") and r or 0
  -- 8.9.5: línea «Ahora» (qué hacer y a cuántos metros) encima del texto
  local okA, hA = pcall(function() return GL.PintarAhora and GL.PintarAhora(ui.caja, DestinoActual(), r, ancho) end)
  hA = (okA and type(hA) == "number") and hA or 0
  ui.pasoTexto:ClearAllPoints()
  ui.pasoTexto:SetPoint("TOPLEFT", ui.caja, "TOPLEFT", 14 + r, -26 - hA)
  ui.pasoTexto:SetWidth(ancho - 24 - r)
  ui.pasoTexto:SetText(texto)
  local altoCaja = 30 + hA + Alto(ui.pasoTexto, texto, math.floor(TamTextoPaso() * 1.25 + 0.5), ancho - 24 - r) + 10
  if r > 0 then altoCaja = math.max(altoCaja, 26 + 58 + 8) end
  if GL.AltoRecompensas then   -- 8.9.1: iconos de las recompensas de la misión que entregas
    local okRec, extraRec = pcall(GL.AltoRecompensas, ui.caja, p, ancho, altoCaja)
    if okRec and type(extraRec) == "number" then altoCaja = altoCaja + extraRec end
  end
  local nota = db.notas and db.notas[db.seccion .. ":" .. db.paso]   -- 7.4
  if nota and nota ~= "" then
    local tn = GRIS .. GL.L"Tu nota: " .. FIN .. "|cffcccccc" .. nota .. FIN
    ui.notaTexto:ClearAllPoints()
    ui.notaTexto:SetPoint("TOPLEFT", ui.caja, "TOPLEFT", 14 + r, -(altoCaja - 4))
    ui.notaTexto:SetWidth(ancho - 24 - r)
    ui.notaTexto:SetText(tn)
    ui.notaTexto:Show()
    altoCaja = altoCaja + Alto(ui.notaTexto, tn, 13, ancho - 24 - r) + 4
  else
    ui.notaTexto:Hide()
  end
  -- destello al cambiar de paso (no al abrir la ventana ni al refrescar el mismo paso)
  local clavePaso = db.seccion .. ":" .. db.paso
  if ui.ultimoPaso and ui.ultimoPaso ~= clavePaso and db.destello ~= false then
    local d = ui.caja.destello
    if d and d.anim then d.anim:Stop(); d.anim:Play() end
  end
  if ui.ultimoPaso and ui.ultimoPaso ~= clavePaso and GL.AlCambiarPaso then pcall(GL.AlCambiarPaso, ui.caja) end   -- 8.8: transición
  ui.ultimoPaso = clavePaso
  ui.caja:SetHeight(altoCaja)
  local colRaya = COLOR.gris
  if estado == "hecho" then colRaya = COLOR.verde elseif estado == "pendiente" then colRaya = COLOR.acento end
  ui.caja.raya:SetColorTexture(colRaya[1], colRaya[2], colRaya[3], 1)

  -- 8.9.5: modo lectura: solo el paso (con letra más grande); se quita con el botón Leer de la caja
  if GL.ModoLectura and GL.ModoLectura() then
    for g = 1, 3 do ui.grupos[g]:Hide() end
    for i = 1, MAX_DESTINOS do ui.destinos[i]:Hide() end
    ui.acciones:Hide(); ui.sinDestino:Hide(); ui.cabAvisos:Hide()
    if ui.contAvisos then ui.contAvisos:Hide() end
    if GL.CabeceraAvisos then pcall(GL.CabeceraAvisos, nil, 0) end
    for i = 1, #ui.info do ui.info[i]:Hide() end
    ui.infoTexto:Hide()
    if ui.despGuia then ui.despGuia:Ajustar(Y_CAJA + yAvisos + altoCaja + 10) end
    return
  end
  for i = 1, #ui.info do ui.info[i]:Show() end
  ui.infoTexto:Show()

  -- objetivos (6.1): Siguiente (lo que falta del paso; lo pospuesto al final), Cerca de ti (destinos de los pasos
  -- siguientes a menos de 200 m) y Completado (lo hecho del paso). Clic en uno: Seguir, Posponer o Ignorar.
  if ui.ultimoPasoExtra ~= clavePaso then destinoExtra = nil; ui.sel = nil end
  ui.ultimoPasoExtra = clavePaso
  if destinoExtra and DestinoHecho(destinoExtra) == true then destinoExtra = nil end
  local grupos = { {}, {}, {} }
  local pospuestos = {}
  for i = 1, ((p.wp and #p.wp) or 0) do
    local d = p.wp[i]
    local hecho = DestinoHecho(d)
    local e = { d = d, i = i, hecho = hecho }
    if hecho then table.insert(grupos[3], e)
    elseif Marcado("pospuestos", d) then e.pospuesto = true; table.insert(pospuestos, e)
    else table.insert(grupos[1], e) end
  end
  for _, e in ipairs(pospuestos) do table.insert(grupos[1], e) end
  if GL.Vector and not (GL.ProteccionUrgenteR51 and GL.ProteccionUrgenteR51()) then
    local vistos = {}
    for _, proximo in ipairs(GL.ProximosPasos(4)) do
      local sig = proximo.paso
      for _, d in ipairs(sig.wp or {}) do
        local clave = ClaveDestino(d)
        if not vistos[clave] and d.m and DestinoHecho(d) ~= true then
          vistos[clave] = true
          local ok, este, _, dist = pcall(GL.Vector, d)
          if ok and este and dist and dist <= CERCA then table.insert(grupos[2], { d = d, dist = dist }) end
        end
      end
    end
    table.sort(grupos[2], function(x, z) return x.dist < z.dist end)
    for k = #grupos[2], MAX_CERCA + 1, -1 do grupos[2][k] = nil end
  end
  local nombresGrupo = { GL.L"Siguiente", GL.L"Cerca de ti (pasos siguientes)", GL.L"Completado en este paso" }
  y = -(Y_CAJA + yAvisos + altoCaja + 4)
  local usadas, haySel = 0, false
  ui.acciones:Hide()
  for g = 1, 3 do
    local cab = ui.grupos[g]
    if #grupos[g] > 0 and usadas < MAX_DESTINOS then
      cab:ClearAllPoints()
      cab:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, y)
      cab:SetText(GRIS .. string.upper(nombresGrupo[g]) .. FIN)
      cab:Show()
      y = y - 14
      for k, e in ipairs(grupos[g]) do
        if usadas >= MAX_DESTINOS then break end
        usadas = usadas + 1
        local fila, d = ui.destinos[usadas], e.d
        fila.entrada, fila.grupo = e, g
        fila:ClearAllPoints()
        fila:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, y)
        fila:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, y)
        if e.hecho then
          PonerIcono(fila.icono, ICONO_HECHO, false)
        elseif d.a and ICONO_ACCION[d.a] then
          PonerIcono(fila.icono, ICONO_ACCION[d.a], false)
        else
          PonerIcono(fila.icono, ICONO_LUGAR)
        end
        local etiqueta, grupoN = "", nil   -- 7.6: ÉLITE / GRUPO N (lo dice el juego)
        if d.q and GL.EtiquetaMision and not e.hecho then etiqueta, grupoN = GL.EtiquetaMision(d.q) end
        fila.texto:SetText(((e.hecho or e.pospuesto) and GRIS or BLANCO) .. d.n .. FIN .. etiqueta)
        fila.coords:SetText(GRIS .. string.format("%.1f, %.1f", d.x or 0, d.y or 0) .. FIN)
        local progreso, detalle = ProgresoDestino(d, e.hecho)
        if g == 2 then progreso = string.format("%d m", math.floor(e.dist * 0.9144 + 0.5))
        elseif e.pospuesto then progreso = GRIS .. GL.L"pospuesto" .. FIN
        elseif e.hecho then progreso = GRIS .. (Marcado("ignorados", d) and GL.L"ignorado" or GL.L"hecho") .. FIN end
        fila.progreso:SetText(progreso or "")
        local sigue = (destinoExtra and destinoExtra == d) or (not destinoExtra and g ~= 2 and e.i == db.destino)
        Mostrar(fila.elegido, sigue)
        Mostrar(fila.raya, sigue)
        Mostrar(fila.par, k % 2 == 0)
        fila.ayudaTitulo = d.n
        fila.ayudaTexto = (GL.ZonaDestinoGuiaR11 and GL.ZonaDestinoGuiaR11(d) or tostring(d.z or "")) .. "  " .. string.format("%.1f, %.1f", d.x or 0, d.y or 0) ..
          (e.hecho and ("\n" .. VERDE .. GL.L"Hecho" .. FIN) or "") ..
          ((detalle and detalle ~= "") and ("\n" .. detalle) or "") ..
          ((etiqueta ~= "") and ("\n" .. (grupoN and grupoN > 1 and (GL.L"Recomendado ir con " .. grupoN .. GL.L" jugadores. ") or GL.L"Mejor ir en grupo. ") ..
            GL.L"Si vas solo, Ignorar lo salta.") or "") ..
          "\n" .. GRIS .. GL.L"Clic: Seguir, Posponer o Ignorar." .. (d.q and GL.L"\nShift+clic: enlazar la misión en el chat." or "") .. FIN
        fila:Show()
        y = y - ALTO_DESTINO
        if ui.sel == ClaveDestino(d) then
          haySel = true
          ui.acciones.entrada = e
          ui.acciones:ClearAllPoints()
          ui.acciones:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 22, y - 2)
          Mostrar(ui.acciones.posponer, g == 1)
          ui.acciones.ignorar:ClearAllPoints()
          ui.acciones.ignorar:SetPoint("LEFT", g == 1 and ui.acciones.posponer or ui.acciones.seguir, "RIGHT", 4, 0)
          ui.acciones.ignorar.texto:SetText((e.hecho and Marcado("ignorados", d)) and GL.L"No ignorar" or GL.L"Ignorar")
          ui.acciones:Show()
          y = y - 22
        end
      end
      y = y - 2
    else
      cab:Hide()
    end
  end
  if not haySel then ui.sel = nil end
  for i = usadas + 1, MAX_DESTINOS do ui.destinos[i]:Hide() end
  if usadas == 0 then
    ui.sinDestino:ClearAllPoints()
    ui.sinDestino:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 2, y - 2)
    ui.sinDestino:SetPoint("TOPRIGHT", ui.panelGuia, "TOPRIGHT", 0, y - 2); UnaLinea(ui.sinDestino)
    ui.sinDestino:Show()
    y = y - ALTO_DESTINO
  else
    ui.sinDestino:Hide()
  end

  if GL.LineaDespues then   -- 9.0: línea de tiempo, los pasos siguientes debajo de los objetivos (Guia9.lua)
    local okL, hL = pcall(GL.LineaDespues, ui.panelGuia, -y + 4, ancho)
    if okL and type(hL) == "number" and hL > 0 then y = y - hL - 4 elseif not okL and GL.Fallo(GL.L"línea de tiempo", hL) then Mensaje(GL.L"línea de tiempo: " .. tostring(hL)) end
  end
  end   -- 9.6: fin de la Guía de antes
  -- 7.4: avisos de otros módulos (equipo, bolsas, comida, reactivos, posada, grupo) debajo de los objetivos
  -- 8.9.5: las tarjetas van en un marco propio para poder plegarlas todas juntas
  if not ui.contAvisos then
    ui.contAvisos = CreateFrame("Frame", nil, ui.panelGuia)
    ui.contAvisos:SetAllPoints(ui.panelGuia)
  end
  local yTarjetas = -y + 6   -- 9.4.2: sin cabecera AVISOS (solo quedan opcionales y cambios de ruta)
  local altoTarjetas, nTarjetas = 0, 0
  for i = 1, #GL.tarjetasGuia do
    local ok, h = pcall(GL.tarjetasGuia[i], ui.contAvisos, yTarjetas + altoTarjetas, ancho)
    if ok and type(h) == "number" and h > 0 then altoTarjetas = altoTarjetas + h + 6; nTarjetas = nTarjetas + 1
    elseif not ok then GL.Fallo("tarjeta #" .. i, h) end
  end
  ui.cabAvisos:Hide()
  if GL.CabeceraAvisos then pcall(GL.CabeceraAvisos, nil, 0) end
  if altoTarjetas > 0 then
    ui.contAvisos:Show()
    y = y - 6 - altoTarjetas
  end
  if clara and GL.PintarLuego then   -- 9.6: «Luego» y los botones Atrás y Saltar paso
    local okL, hL = pcall(GL.PintarLuego, ui.panelGuia, -y + 6, ancho)
    if okL and type(hL) == "number" then y = y - 6 - hL elseif not okL and GL.Fallo(GL.L"guía clara", hL) then Mensaje(GL.L"guía clara: " .. tostring(hL)) end
  end

  -- B1-UI-001: después del paso, objetivos y navegación de ambas vistas.
  y = GL.PintarMaterialesRutaBeta1(y, ancho)

  -- 9.4.2: sin «Consejos de la sección» en la Guía (lo mismo está en Personaje › Hechizos y Equipo y en Profesiones)
  if not ui.conConsejos then
    ui.info[1]:Hide(); ui.infoTexto:Hide()
    if ui.despGuia then ui.despGuia:Ajustar(-y + 8) end
    return
  end
  -- consejos de la zona (ocupan el resto del alto)
  y = y - 8
  ui.info[1]:ClearAllPoints()
  ui.info[1]:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 0, y)
  -- 9.0: un solo bloque plegable "Consejos de la sección" (antes tres pestañas Hechizos / Equipo / Profesión)
  local abiertos = db.consejosAbiertos == true
  ui.info[1].texto:SetText((abiertos and "-  " or "+  ") .. GL.L"Consejos de la sección")
  ui.info[1]:SetActivo(abiertos)
  y = y - 20 - 6
  ui.infoTexto:ClearAllPoints()
  ui.infoTexto:SetPoint("TOPLEFT", ui.panelGuia, "TOPLEFT", 2, y)
  ui.infoTexto:SetWidth(ancho - 4)
  ui.infoTexto:SetHeight(math.max(14, alto + y))
  local info = ""
  if abiertos then
    local partes = {}
    for _, clave in ipairs(pestanasInfo) do
      local t = Colorear(s[clave] or "")
      -- en Hechizos, primero lo que puedes aprender ya en el instructor, por orden de prioridad (Instructor.lua)
      if clave == "entrenar" and GL.TextoHechizosNivel then
        local ok, extra = pcall(GL.TextoHechizosNivel)
        if ok and extra and extra ~= "" then t = (t ~= "" and (extra .. "\n\n" .. t)) or extra end
      end
      if t ~= "" then partes[#partes + 1] = "|cffffd100" .. GL.L(nombresInfo[clave]) .. "|r\n" .. t end
    end
    info = table.concat(partes, "\n\n")
  end
  ui.infoTexto:SetText(info)
  -- 7.9.2: si los consejos no caben, el panel crece y sale la barra para bajar
  local altoInfo = math.max(14, (ui.infoTexto:GetStringHeight() or 0) + 4)
  if altoInfo > alto + y then ui.infoTexto:SetHeight(altoInfo) end
  if ui.despGuia then ui.despGuia:Ajustar(-y + altoInfo) end
end

local function RellenarTalento(fila, i, ancho, nivel, real, adelanto)
  local t = RUTA.talentos[i]
  local estado = "futuro"
  if real then   -- 9.7.4: lo que tienes puesto en tu árbol, no solo tu nivel
    if real.hecho[i] or (real.omitido and real.omitido[i]) then estado = "pasado" elseif real.primero == i then estado = "actual" end
  elseif adelanto and nivel + adelanto >= t.d and nivel + adelanto <= t.h then estado = "actual" end
  PonerIcono(fila.marco.icono, (real and real.icono and real.icono[i]) or t.icono)   -- 9.7.9.1: el icono de tu árbol
  fila.marco.icono:SetDesaturated(estado == "pasado")
  fila.marco.icono:SetAlpha(estado == "pasado" and 0.55 or 1)
  if estado == "actual" then
    Caja(fila.marco, COLOR.icono, COLOR.iconoActual)
  elseif estado == "pasado" then
    Caja(fila.marco, COLOR.icono, COLOR.iconoPasado)
  else
    Caja(fila.marco, COLOR.icono, COLOR.iconoBorde)
  end
  Mostrar(fila.fondo, estado == "actual")
  Mostrar(fila.raya, estado == "actual")
  -- 9.5: como en el juego: amarillo si el talento queda completo, verde si aún le faltan puntos
  local pa, pb = string.match(t.puntos or "", "^(%d+)/(%d+)$")
  fila.puntos:SetText(((pa and pa == pb) and "|cffffd100" or "|cff4dff4d") .. tostring(t.puntos or "") .. FIN)
  -- 9.8.3 (opción A): plan ajustado a tus talentos propios
  local omitido983 = real and real.omitido and real.omitido[i]
  local limite983 = real and real.limite and real.limite[i]
  if omitido983 then fila.puntos:SetText(GRIS .. "0/" .. tostring(pb or "?") .. FIN)
  elseif limite983 then fila.puntos:SetText("|cff4dff4d" .. limite983 .. "/" .. tostring(pb or "?") .. FIN) end
  fila.nivel:SetText(AZUL .. GL.L"Nv " .. (adelanto and Rango(t.d - adelanto, t.h - adelanto) or "?") .. FIN)
  local color = BLANCO
  if estado == "actual" then color = VERDE elseif estado == "pasado" then color = GRIS end
  -- 9.4.2: solo el nombre en el idioma de la guía (el del otro idioma, entre paréntesis, sigue en los datos para buscarlo en el árbol)
  local nombreTalento = (real and real.nombres and real.nombres[i]) or string.match(t.nombre, "^(.-)%s*%(.-%)%s*$") or t.nombre
  local titulo = color .. nombreTalento .. FIN
  fila.titulo:SetWidth(ancho - 44 - 58)
  fila.titulo:SetText(titulo)
  local rama = Rama(t.rama)
  local nombreRama = rama and ("|cff" .. rama.color .. t.rama .. FIN) or t.rama
  local nota = nombreRama .. GRIS .. (t.fila and (GL.L", fila " .. t.fila) or "") .. ". " .. t.nota .. FIN
  if real and real.falta and real.falta[i] then nota = AMARILLO .. GL.L"No está en tu árbol con este nombre: la guía lo salta." .. FIN .. " " .. nota end
  if omitido983 then nota = AMARILLO .. GL.L"Fuera del plan: lo sustituyes con tus talentos." .. FIN .. " " .. nota
  elseif limite983 then nota = AMARILLO .. string.format(GL.L"Se queda en %d puntos: el resto los pones en tus talentos.", limite983) .. FIN .. " " .. nota end
  fila.nota:SetWidth(ancho - 44 - 4)
  fila.nota:SetText(nota)
  -- 9.4.2: la nota en una línea; entera, al pasar el ratón por la fila
  if not fila.notaUnaLinea then
    fila.notaUnaLinea = true
    UnaLinea(fila.nota)
    fila:EnableMouse(true)
    fila:SetScript("OnEnter", function(self)
      if not (GameTooltip and self.notaTitulo) then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(self.notaTitulo, 1, 0.82, 0)
      GameTooltip:AddLine(self.notaCompleta or "", 1, 1, 1, true)
      GameTooltip:Show()
    end)
    fila:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  end
  fila.notaTitulo = nombreTalento
  local descripcion = real and real.descripciones and real.descripciones[i]
  if not descripcion and GL.ResumenTalento then descripcion = GL.ResumenTalento(t) end
  fila.notaCompleta = nota .. (descripcion and ("\n\n" .. descripcion) or "")
  local h = 3 + Alto(fila.titulo, titulo, 13, ancho - 102) + 2 + 14 + 4
  if h < 38 then h = 38 end
  fila:SetHeight(h)
  return h
end

function RefrescarTalentos()
  local nivel = UnitLevel("player") or 1
  local ancho, alto = AnchoContenido(), AltoContenido()
  local total = #RUTA.talentos
  if inicioTal > total then inicioTal = total end
  if inicioTal < 1 then inicioTal = 1 end

  -- 9.7.7.1: si el juego deja leer tu árbol, los puntos que tienes de verdad en cada rama (antes, los del plan)
  local reales = GL.PuntosRealesPorRama and GL.PuntosRealesPorRama() or nil
  local libres = GL.PuntosTalentoLibres()
  local progreso = GL.ProgresoTalentos(nivel, libres, reales)
  local resumen = BLANCO .. (progreso.texto or
    (GL.L"Nivel " .. nivel .. ": " .. (progreso.puntos or "?") .. GL.L" de 51 puntos.")) .. FIN
  -- 9.4.2: los talentos ya salen solo en el idioma de la guía: fuera la frase de los paréntesis
  local intro = tostring(RUTA.talentosIntro or ""):gsub("%s*Nombres en español con el inglés entre paréntesis%.", "")
  if progreso.disponible and not reales then
    resumen = resumen .. "  " .. AMARILLO .. (GL.ingles and "Actual talents not verified; the plan is a guide only." or "Talentos reales sin verificar; el plan es orientativo.") .. FIN
  end
  resumen = resumen .. "  " .. GRIS .. intro .. FIN
  ui.talResumen:SetWidth(ancho)
  ui.talResumen:SetText(resumen)

  local y = -(36 + Alto(ui.talResumen, resumen, 12, ancho) + 8)
  -- 9.6: con la Guía clara, tarjeta «Ahora» (Pestanas96.lua) y el plan entero en un desplegable
  local claraTal = GL.PestanasClaras and GL.PestanasClaras() and GL.PintarTalentoAhora
  Mostrar(ui.ponerTal, not claraTal and progreso.disponible and libres ~= 0 and not (progreso.tope and not libres))
  -- 9.7.9.1 (captura de Quini): con «Poner talentos» oculto (Guía clara) las ramas ocupan todo el ancho; si aun así
  -- no cabe el nombre, la rama se reconoce por su icono y su color, enseña solo los puntos y el nombre va en la ayuda.
  Repartir(ui.ramas, ancho - ((not claraTal and ui.ponerTal) and (ANCHO_PONER_TAL + 6) or 0))
  local realTal983 = GL.EstadoTalentosReal and GL.EstadoTalentosReal() or nil
  for i = 1, #ui.ramas do
    local chip = ui.ramas[i]
    local r = chip.rama
    local tengo = reales and ((reales.ramas or {})[r.nombre] or 0) or "?"
    local puntos = BLANCO .. tengo .. FIN .. GRIS .. " / " .. PuntosRama(r.nombre, 60) .. FIN
    local sitio = (chip:GetWidth() or 0) - 36
    chip.texto:SetText(r.nombre)
    local nombreAncho = (chip.texto.GetStringWidth and chip.texto:GetStringWidth()) or (string.len(r.nombre) * 6)
    if sitio >= nombreAncho then
      chip.texto:SetText("|cff" .. r.color .. r.nombre .. FIN .. "\n" .. puntos)
    else
      chip.texto:SetText(puntos)
    end
    local ayuda = reales and string.format(GL.L"Tienes %d puntos en esta rama; el plan llega a %d al nivel 60.", tengo, PuntosRama(r.nombre, 60))
      or (GL.ingles and "Actual points unknown." or "Puntos reales desconocidos.")
    local fueraRama = realTal983 and realTal983.fueraRama and realTal983.fueraRama[r.nombre]
    if reales and fueraRama and fueraRama > 0 then ayuda = ayuda .. " " .. string.format(GL.L"%d de ellos, fuera del plan (tuyos).", fueraRama) end
    Ayuda(chip, "|cff" .. r.color .. r.nombre .. FIN, ayuda)
  end
  if claraTal then
    local yy, abierto = GL.PintarTalentoAhora(ui.panelTal, -y, ancho, RefrescarTalentos, progreso)
    y = -yy
    if not abierto then
      for i = 1, #ui.filasTal do ui.filasTal[i]:Hide() end
      ui.talPagina:SetText("")
      return
    end
  elseif GL.OcultarTalentoAhora then
    GL.OcultarTalentoAhora()
  end
  local primera = ui.filasTal[1]
  primera:ClearAllPoints()
  primera:SetPoint("TOPLEFT", ui.panelTal, "TOPLEFT", 0, y)
  primera:SetPoint("TOPRIGHT", ui.panelTal, "TOPRIGHT", 0, y)
  local disponible = alto + y - 22 - 22
  local real = GL.EstadoTalentosReal and GL.EstadoTalentosReal() or nil
  finTal = LlenarLista(ui.filasTal, disponible, inicioTal, total, function(fila, i)
    return RellenarTalento(fila, i, ancho, nivel, real, progreso.adelanto)
  end)
  ui.talPagina:SetText(GRIS .. GL.L"Talentos " .. Rango(inicioTal, finTal) .. GL.L" de " .. total .. FIN)
end

-- Cuantos tienes de un objeto en las bolsas para fabricar ahora.
function ContarObjeto(id)
  if GL.BolsasProfesion975 then return GL.BolsasProfesion975(id) end
  return nil
end

-- Línea de materiales del tramo: cantidades estimadas, agrupadas por objeto; ? si no están confirmadas.
function MaterialesPaso(paso, nivel)
  if not paso.mat or #paso.mat == 0 then return nil end
  local partes = {}
  local materiales, incompleto = GL.MaterialesTramo975(paso,nivel)
  for _,m in ipairs(materiales) do
    local n = ContarObjeto(m.id)
    local necesario = m.incompleto and (m.cantidad>0 and (m.cantidad .. "+?") or "?") or tostring(m.cantidad)
    local color = (n==nil or m.incompleto) and GRIS or ((n>=m.cantidad) and VERDE or AMARILLO)
    table.insert(partes, color .. (n==nil and "?" or n) .. "/" .. necesario .. FIN .. " " .. GL.T(m.nombre))
  end
  if incompleto then table.insert(partes, GRIS .. GL.L"Cantidad necesaria sin confirmar." .. FIN) end
  if #partes == 0 then return nil end
  return GRIS .. GL.L"En bolsas: " .. FIN .. table.concat(partes, GRIS .. ", " .. FIN)
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local Refrescar, ProgramarRefresco   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- 6.3: preparación antes de dejar una zona. Solo con datos de la guía o del juego: misiones del diario con algo
-- que hacer aquí, hechizos que puedes aprender y el instructor de la ruta más cercano, materiales que faltan
-- para el paso actual de tus profesiones y misiones de la guía que quedan en la zona.
------------------------------------------------------------------------
Preparacion = function(zona, zonaSig, ancho)
  local lineas = {}   -- { texto, destino para Seguir o nil }
  local seccion = RUTA.secciones[GuiaAventureroDB.seccion]
  -- misiones del diario con objetivos o entrega en esta zona; y misiones de la guía que quedan aquí
  local vistas, diario, quedan = {}, {}, 0
  for _, sec in ipairs(RUTA.secciones) do
    for _, paso in ipairs(sec.pasos or {}) do
      for _, wp in ipairs(paso.wp or {}) do
        if wp.q and wp.z == zona and not vistas[wp.q .. tostring(wp.a)] then
          vistas[wp.q .. tostring(wp.a)] = true
          if (wp.a == "C" or wp.a == "T") and MisionEnDiario(wp.q) and not MisionCompletada(wp.q) and not Marcado("ignorados", wp) then
            if not vistas[wp.q] then
              vistas[wp.q] = true
              local prog = ProgresoDestino(wp, false)
              table.insert(diario, { wp = wp, prog = prog })
            end
          end
          if wp.a == "T" and not MisionCompletada(wp.q) then quedan = quedan + 1 end
        end
      end
    end
  end
  if #diario > 0 then
    local partes = {}
    for i = 1, math.min(#diario, 2) do
      local nombre = string.gsub(string.gsub(diario[i].wp.n, "^[^:]-:%s*", ""), "%s*%b()%s*$", "")
      table.insert(partes, AMARILLO .. nombre .. FIN .. (diario[i].prog and (" " .. diario[i].prog) or ""))
    end
    table.insert(lineas, { #diario .. (#diario == 1 and GL.L" misión" or GL.L" misiones") .. GL.L" del diario por acabar aquí: " ..
      table.concat(partes, ", ") .. (#diario > 2 and (" y " .. (#diario - 2) .. GL.L" más") or ""), diario[1].wp })
  end
  -- 10.1.1 (C17 P-01): en ciudad o posada, reparar (el aviso «equipo» de Mejoras.lua), antes de lo demás para
  -- que no quede fuera de las 8 líneas; los hechizos salen justo debajo, con su instructor
  if GL.LineasCiudadP01 then
    local okC, ciudad = pcall(GL.LineasCiudadP01, zona, true)
    if okC and type(ciudad) == "table" then for _, l in ipairs(ciudad) do table.insert(lineas, { l[1] }) end end
  end
  -- hechizos que puedes aprender ya y el instructor de clase de la ruta en esta zona (el más cercano)
  local n = GL.HechizosParaAprender and GL.HechizosParaAprender() or 0
  if n > 0 then
    local mejor, mejorDist = GL.InstructorCercano(RUTA, zona)
    local donde = ""
    if mejor then
      donde = ": " .. AMARILLO .. mejor.n .. FIN .. ((mejorDist and mejorDist < 1e8) and (" (a " .. math.floor(mejorDist * 0.9144 + 0.5) .. " m)") or "")
    end
    table.insert(lineas, { GL.L"Puedes aprender " .. n .. (n == 1 and GL.L" hechizo" or GL.L" hechizos") .. donde, mejor })
  end
  -- materiales que faltan para el paso actual de cada profesión de la ruta que tengas
  for _, prof in ipairs(RUTA.profesiones or {}) do
    local nivel = NivelProfesion(prof)
    if nivel then
      for _, paso in ipairs(prof.pasos or {}) do
        if nivel >= paso.d and nivel < paso.h and paso.mat then
          local faltan = {}
          local incierto = false
          local materiales, sinCantidad = GL.MaterialesTramo975(paso,nivel)
          for _, m in ipairs(materiales) do
            local tengo = ContarObjeto(m.id)
            if tengo~=nil and m.cantidad>0 then
              if tengo<m.cantidad then table.insert(faltan, "|cffff7070" .. (m.cantidad-tengo) .. " " .. GL.T(m.nombre) .. FIN) end
            elseif m.cantidad>0 then incierto = true end
          end
          if sinCantidad then table.insert(lineas, { (prof.corto and GL.L(prof.corto) or prof.nombre) .. ": " .. GL.L"Cantidad necesaria sin confirmar." }) end
          if incierto then table.insert(lineas, { (prof.corto and GL.L(prof.corto) or prof.nombre) .. ": " .. GL.L"Inventario no disponible para algunos materiales." }) end
          if #faltan > 0 then
            table.insert(lineas, { (prof.corto and GL.L(prof.corto) or prof.nombre) .. GL.L" (paso " .. paso.d .. "-" .. paso.h .. GL.L"): te faltan " ..
              table.concat(faltan, ", ") })
          end
          break
        end
      end
    end
  end
  if GL.LineasAntesDeSalir then   -- 9.0: comida, bebida y reactivos que conviene comprar (Guia9.lua)
    local okS, extra = pcall(GL.LineasAntesDeSalir, zona)
    if okS and type(extra) == "table" then for _, l in ipairs(extra) do table.insert(lineas, l) end end
  end
  local resumen = (#lineas == 0) and (VERDE .. GL.L"Todo listo para irte." .. FIN) or nil
  if quedan > 0 then
    table.insert(lineas, { GRIS .. GL.L"Quedan " .. quedan .. (quedan == 1 and GL.L" misión" or GL.L" misiones") ..
      GL.L" de la guía por entregar en esta zona (Exploración)." .. FIN })
  end
  if resumen then table.insert(lineas, 1, { resumen }) end

  GL._prep103 = { zona = zona, siguiente = zonaSig, lineas = lineas }   -- 10.2.4: lo pinta Guía › Más (VistaGuia103.lua)
  -- pintar
  local c = ui.prep
  local cosas = 0
  for _, l in ipairs(lineas) do if l[3] ~= "info" and l[1] ~= resumen then cosas = cosas + 1 end end
  c.titulo:SetText(VERDE .. GL.L"Antes de salir de " .. zona .. FIN .. (cosas > 0 and (GRIS .. "  ·  " .. cosas .. (cosas == 1 and GL.L" cosa" or GL.L" cosas") .. FIN) or ""))
  c.sig:SetText(zonaSig and (GRIS .. GL.L"el siguiente paso es en " .. zonaSig .. FIN) or "")
  local y = -24
  for i = 1, #c.lineas do c.lineas[i].texto:Hide(); c.lineas[i].boton:Hide() end
  for i = 1, math.min(#lineas, #c.lineas) do
    local l, f = lineas[i], c.lineas[i]
    local conBoton = l[2] ~= nil
    local w = ancho - 18 - (conBoton and 64 or 0)
    f.texto:ClearAllPoints()
    f.texto:SetPoint("TOPLEFT", c, "TOPLEFT", 9, y)
    f.texto:SetWidth(w)
    f.texto:SetText(l[1])
    f.texto:Show()
    if conBoton then
      f.boton.destino = l[2]
      f.boton:ClearAllPoints()
      f.boton:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, y + 2)
      f.boton:Show()
    end
    y = y - math.max(18, Alto(f.texto, l[1], 12, w)) - 4
  end
  return -y + 26   -- más el botón Entendido
end

local function RellenarPasoOficio(fila, i, ancho, prof, nivel)
  local paso = prof.pasos[i]
  local estado = "futuro"
  if nivel and nivel >= paso.h then
    estado = "pasado"
  elseif nivel and nivel >= paso.d then
    estado = "actual"
  end
  -- 5.9: un paso sin icono propio trae iconoObjeto (id del objeto) y el icono se pide al juego
  local icono = paso.icono or prof.icono
  if paso.iconoObjeto and C_Item and C_Item.GetItemIconByID then
    local ok, fid = pcall(C_Item.GetItemIconByID, paso.iconoObjeto)
    if ok and fid then icono = fid end
  end
  PonerIcono(fila.marco.icono, icono)
  fila.marco.icono:SetDesaturated(estado == "pasado")
  fila.marco.icono:SetAlpha(estado == "pasado" and 0.55 or 1)
  Mostrar(fila.fondo, estado == "actual")
  Mostrar(fila.raya, estado == "actual")
  local texto
  if estado == "pasado" then
    texto = GRIS .. Rango(paso.d, paso.h) .. "  " .. string.gsub(GL.TextoPasoProfesion979 and GL.TextoPasoProfesion979(paso, false) or paso.t, "[<>%[%]]", "") .. FIN
  else
    texto = AZUL .. Rango(paso.d, paso.h) .. FIN .. "  " .. Colorear(GL.TextoPasoProfesion979 and GL.TextoPasoProfesion979(paso, estado == "actual", GL.topeOficio979) or paso.t)
    if estado == "actual" then
      if GL.topeOficio979 and nivel >= GL.topeOficio979 and GL.topeOficio979 < 300 then
        texto = texto .. AMARILLO .. GL.L"  < límite alcanzado" .. FIN
      else texto = texto .. VERDE .. GL.L"  < estás aquí" .. FIN end
    end
    local materiales = MaterialesPaso(paso, nivel)
    if materiales then texto = texto .. "\n" .. materiales end
  end
  fila.texto:SetWidth(ancho - 32)
  fila.texto:SetText(texto)
  local h = Alto(fila.texto, texto, 12, ancho - 32) + 6
  if h < 26 then h = 26 end
  fila:SetHeight(h)
  return h
end

local function RefrescarOficios()
  local db = GuiaAventureroDB
  local prof = RUTA.profesiones[db.profesion] or RUTA.profesiones[1]
  local nivel, tope = NivelProfesion(prof)
  GL.topeOficio979 = tope
  local ancho, alto = AnchoContenido(), AltoContenido()
  local total = #prof.pasos
  -- Seguir el tramo al ganar habilidad solo si el jugador estaba en él.
  local indice = GL.IndiceTramoProfesion975 and GL.IndiceTramoProfesion975(prof, nivel)
  if GL.OFI.profTramo == prof and GL.OFI.indiceTramo and inicioOfi == GL.OFI.indiceTramo and indice and indice ~= inicioOfi then
    inicioOfi, pilaOfi = indice, {}
  end
  GL.OFI.profTramo, GL.OFI.indiceTramo = prof, indice
  if inicioOfi > total then inicioOfi = total end
  if inicioOfi < 1 then inicioOfi = 1 end

  for i, b in pairs(ui.oficios) do b:SetActivo(i == db.profesion) end
  -- No sobrescribir la selección persistente durante un refresco con una lista provisional.
  PonerIcono(ui.ofiMarco.icono, prof.icono)
  ui.ofiNombre:SetText(prof.nombre)
  Mostrar(ui.ofiBarra, not prof.vacia)   -- 9.5: sin profesiones no hay barra que llenar
  if nivel then
    local maximo = tope or 300
    ui.ofiBarra:SetMinMaxValues(0, maximo)
    ui.ofiBarra:SetValue(nivel)
    local txt = nivel .. " / " .. maximo
    if tope and tope < 300 and nivel >= tope then txt = txt .. GL.L"  -  límite alcanzado" end
    ui.ofiBarra.texto:SetText(txt)
  else
    ui.ofiBarra:SetMinMaxValues(0, 300)
    ui.ofiBarra:SetValue(0)
    ui.ofiBarra.texto:SetText(GL.L"Aún no la tienes")
  end

  -- 9.7.9.1 (Quini): arriba solo lo que importa para tu nivel de la profesión. La explicación completa (rangos, plan,
  -- cantidades estimadas, Tienes x/y, y en Pesca señuelos, cañas, concurso...) pasa a la ayuda del icono.
  local completa = Colorear(prof.intro or "")
  for i = 1, #prof.pasos do
    if prof.pasos[i].mat then
      completa = completa .. "\n\n" .. GL.L"Tienes x/y: existencias (bolsas y banco) y materiales estimados para el tramo restante. Compra en tandas; no todas las fabricaciones dan habilidad."
      break
    end
  end
  -- 9.8.2: versión corta (como la 9.7.9.1): el aviso de especialización solo se ve desde 200 o si hay un conflicto;
  -- antes, en la ayuda del icono de la profesión
  local especialidad = nivel and GL.AvisoEspecialidades975 and GL.AvisoEspecialidades975(prof.skill)
  local verEspecialidad = especialidad and ((tonumber(nivel) or 0) >= 200
    or (GL.EstadoEspecialidades975 and GL.EstadoEspecialidades975(prof.skill) == "conflicto"))
  if especialidad and not verEspecialidad then completa = completa .. "\n\n" .. especialidad end
  Ayuda(ui.ofiMarco, prof.nombre or "", completa)
  local intro = ""
  if not nivel then
    intro = GRIS .. Colorear(prof.intro or "") .. FIN
  elseif GL.AvisoRangoProfesion975 then
    local aviso = GL.AvisoRangoProfesion975(prof, nivel, tope)
    if aviso then intro = AMARILLO .. aviso .. FIN end
  end
  if verEspecialidad then intro = intro .. (intro ~= "" and "\n" or "") .. GRIS .. especialidad .. FIN end
  if prof.skill == 356 and GL.NecesidadesPesca977 then
    local faltan=GL.NecesidadesPesca977(GL.RUTA and GL.RUTA.profesiones)
    if #faltan>0 then
      local partes={}
      for i=1,math.min(4,#faltan) do
        local m=faltan[i]
        partes[#partes+1]=((GL.NombreMaterialR11 and GL.NombreMaterialR11(m.id,m.nombre)) or GL.L(m.nombre)).." ×"..m.falta..(m.desconocido and " (?)" or "")
      end
      intro=(intro~="" and (intro.."\n") or "")..GRIS..GL.L("Peces que te faltan para Cocina y Alquimia (según tus planes, descontando lo que llevas en las bolsas; no todos se pescan aquí): ")..table.concat(partes,", ")..FIN
    end
  end
  ui.ofiIntro:SetWidth(ancho)
  ui.ofiIntro:SetText(intro)
  local y = -(80 + GL.OFI.fila + Alto(ui.ofiIntro, intro, 12, ancho) + 8)
  if GL.TarjetaTramo then   -- 9.0: el tramo actual en una tarjeta propia (Secciones9.lua)
    local okT, hT = pcall(GL.TarjetaTramo, ui.panelOfi, -y, ancho, prof, nivel, tope)
    if okT and type(hT) == "number" and hT > 0 then y = y - hT - 8 elseif not okT and GL.Fallo("tramo", hT) then Mensaje(GL.L"tramo: " .. tostring(hT)) end
  end
  if GL.TarjetaRecoleccion then   -- 9.1: ruta de recolección (Recoleccion.lua), solo con Minería, Herboristería o Desuello
    local okR, hR = pcall(GL.TarjetaRecoleccion, ui.panelOfi, -y, ancho)
    if okR and type(hR) == "number" and hR > 0 then y = y - hR - 8 elseif not okR and GL.Fallo(GL.L"recolección", hR) then Mensaje(GL.L"recolección: " .. tostring(hR)) end
  end
  local primera = ui.filasOfi[1]
  primera:ClearAllPoints()
  primera:SetPoint("TOPLEFT", ui.panelOfi, "TOPLEFT", 0, y)
  primera:SetPoint("TOPRIGHT", ui.panelOfi, "TOPRIGHT", 0, y)
  local disponible = alto + y - 22 - 22
  finOfi = LlenarLista(ui.filasOfi, disponible, inicioOfi, total, function(fila, i)
    return RellenarPasoOficio(fila, i, ancho, prof, nivel)
  end)
  ui.ofiPagina:SetText((total > 0) and (GRIS .. GL.L"Pasos " .. Rango(inicioOfi, finOfi) .. GL.L" de " .. total .. FIN) or "")   -- 9.6: sin «Pasos 1-0 de 0»
end

-- R10: los paneles se crean una vez, al abrirlos o tras inicializar los módulos.
function GL.PanelModoR10(modo)
  if modo == "guia" then return ui.panelGuia, RefrescarGuia end
  if modo == "talentos" then return ui.panelTal, RefrescarTalentos end
  if modo == "oficios" then return ui.panelOfi, RefrescarOficios end
  local extra = type(modo) == "string" and GL.modos[modo]
  if type(extra) == "table" and extra.panel and type(extra.panel.Show) == "function" and type(extra.panel.Hide) == "function" and type(extra.panel.IsShown) == "function" then
    return extra.panel, extra.refrescar
  end
end
function GL.ErrorPanelR10(modo, err, carga)
  GL.Fallo("panel " .. tostring(modo), err)
  ui.erroresPantalla = ui.erroresPantalla or {}
  if not ui.erroresPantalla[modo] then
    ui.erroresPantalla[modo] = true
    Mensaje((carga and GL.L"error al cargar " or GL.L"error en la pantalla ") .. tostring(modo) .. ": " .. tostring(err))
  end
end
function GL.PrepararModoR10(modo)
  if type(modo) ~= "string" or not frame or GL._iniciandoPanelesR10 then return false end
  if modo == "mascotas" and not LADO.mascotas then return false end
  if GL.PanelModoR10(modo) then return true end
  local crear = GL.perezosos and GL.perezosos[modo]
  if type(crear) ~= "function" then return false end
  GL._panelesFallidosR10 = GL._panelesFallidosR10 or {}
  if GL._panelesFallidosR10[modo] or GL._creandoPanelR10 then return false end
  local anteriores = {}
  if frame.GetChildren then for _, hijo in ipairs({frame:GetChildren()}) do anteriores[hijo] = true end end
  GL._creandoPanelR10 = true
  local ok, err = pcall(crear)
  GL._creandoPanelR10 = nil
  if ok and GL.PanelModoR10(modo) then return true end
  -- Un constructor interrumpido puede haber dejado un panel parcial visible.
  -- No repetirlo en la misma sesión ni eliminar los controles ya existentes.
  GL._panelesFallidosR10[modo] = true
  GL.modos[modo] = nil
  -- Los paneles principales también pueden construirse bajo demanda. Un
  -- constructor parcial no debe parecer válido ni entrar en Disponer().
  if modo == "talentos" then
    ui.panelTal, ui.ponerTal = nil, nil
    ui.ramas, ui.filasTal, ui.pagTal = {}, {}, {}
  elseif modo == "oficios" then
    ui.panelOfi = nil
    ui.oficios, ui.ofiPri, ui.ofiSec, ui.filasOfi, ui.pagOfi = {}, {}, {}, {}, {}
  end
  if frame.GetChildren then
    for _, hijo in ipairs({frame:GetChildren()}) do
      if not anteriores[hijo] then pcall(hijo.Hide, hijo) end
    end
  end
  GL.ErrorPanelR10(modo, ok and GL.L"no se ha podido crear el panel." or err, true)
  return false
end

function Refrescar()
  if not frame or GL._iniciandoPanelesR10 or GL._creandoPanelR10 or GL._refrescandoR10 then return end
  local db = GuiaAventureroDB
  -- 10.1.1 (C15-H01): una sección o un paso que no existen en la ruta (escritos durante la sesión con /run u otro
  -- addon) dejaban la ventana sin paso hasta recargar. Se reparan como al cargar (RepararIndicesRutaR35) y se anota
  -- en las incidencias. Coste: tres consultas a tablas por repintado.
  if RUTA and type(db) == "table" and type(RUTA.secciones) == "table" then
    local sec = RUTA.secciones[db.seccion]
    if type(sec) ~= "table" or type(sec.pasos) ~= "table" or type(sec.pasos[db.paso]) ~= "table" then
      local ok, err = pcall(GL.RepararIndicesRutaR35, db)
      GL.Fallo(GL.ingles and "saved data" or "guardados", ok and (GL.ingles and "missing section or step during the session: repaired as on load"
        or "sección o paso inexistente durante la sesión: reparado como al cargar") or err)
    end
  end
  -- 10.1.1 (C14): las lecturas del diario por repintado (R58) valen también a nivel 60 y en rutas propias: un
  -- repintado de la guía consultaba unas 560 veces el índice del diario y 230 el historial de las mismas misiones.
  -- GL.SinLecturasC14 = true vuelve a limitarlo a la ruta oficial de leveo, como en 10.1.0.
  if GL.RepintarLeveo and not GL._lecturasLeveo and (not GL.SinLecturasC14 or GL.MisionesManualesLeveo()) then
    return GL.RepintarLeveo(Refrescar)
  end
  -- R5: omitir únicamente huecos filtrados aunque el avance de misiones esté desactivado.
  -- No se omiten esperas, metas XP, viajes ni pasos manuales; no se toca el historial.
  if RUTA and GL.PersonajeVivoR14() and GL.NormalizarPasoR5 then GL.NormalizarPasoR5(RUTA, db) end
  if RUTA then
    local _, v = PasoActual(true)
    GL.ReconciliarDestinoR36(db,RUTA,v)
  end
  -- 10.0.1 (C4): con la ventana grande cerrada (compacta, franja u oculta) no se pinta su cabecera ni su pestaña;
  -- su OnShow la refresca al abrirla. El desvío de la flecha se olvida igual al cambiar de paso, y la compacta,
  -- la franja, la flecha y el resto de lo que va tras el refresco se actualizan como siempre.
  if not frame:IsShown() then
    local clave = db.seccion .. ":" .. db.paso
    if ui.ultimoPasoExtra ~= clave then destinoExtra = nil; ui.sel = nil; ui.ultimoPasoExtra = clave end
    if destinoExtra and DestinoHecho(destinoExtra) == true then destinoExtra = nil end
    for i = 1, #GL.trasRefrescar do
      local ok, err = pcall(GL.trasRefrescar[i])
      if not ok and GL.Fallo(GL.L"tras refrescar", err) then Mensaje(GL.L"error: " .. tostring(err)) end
    end
    return true
  end
  GL._refrescandoR10 = true
  local okC, errC = pcall(RefrescarCabecera)
  if not okC then GL.Fallo("cabecera", errC) end
  local function MostrarPanel(modo)
    local objetivo, actualizar = GL.PanelModoR10(modo)
    if not objetivo then return false, GL.L"no se ha podido crear el panel." end
    local function Ocultar(p)
      if p and p ~= objetivo and not p.incrustado103 and p:IsShown() then p:Hide() end
    end
    for _, p in pairs({ui.panelGuia, ui.panelTal, ui.panelOfi}) do Ocultar(p) end
    for _, extra in pairs(GL.modos) do if type(extra) == "table" then Ocultar(extra.panel) end end
    if not objetivo:IsShown() then objetivo:Show() end
    if actualizar then actualizar() end
    return true
  end
  local ok, mostrado, err = pcall(MostrarPanel, db.modo)
  if not ok or not mostrado then
    GL.ErrorPanelR10(db.modo or "guia", ok and err or mostrado)
    if db.modo ~= "guia" then
      db.modo = "guia"
      local bien, resultado, fallo = pcall(MostrarPanel, "guia")
      if not bien or not resultado then GL.ErrorPanelR10("guia", bien and fallo or resultado) end
    end
  end
  -- Liberar antes de las tareas auxiliares, incluso si el panel falló.
  GL._refrescandoR10 = nil
  local grupo = GRUPOS[db.modo] or db.modo
  local rep = LADO[db.modo]   -- 6.6: en Reputación y Mazmorras no salen las pestañas de la guía
  for i = 1, #ui.modos do ui.modos[i]:SetActivo(ui.modos[i].clave == grupo) end   -- 9.0: iconos de la barra lateral
  if ui.lado then for i = 1, #ui.lado do ui.lado[i]:SetActivo(ui.lado[i].clave == (rep and db.modo or nil)) end end
  for clave, fila in pairs(ui.subs) do
    if ui.fondosSub and ui.fondosSub[clave] then Mostrar(ui.fondosSub[clave], clave == grupo) end
    for i = 1, #fila do
      fila[i]:SetActivo(fila[i].clave == db.modo)
    end
  end
  if ui.botonOpciones then ui.botonOpciones:SetActivo(grupo == "opciones") end
  if GL.PintarSeccion103 then pcall(GL.PintarSeccion103, db.modo, grupo) end   -- 10.2.4 (C6)
  for i = 1, #GL.trasRefrescar do
    local ok, err = pcall(GL.trasRefrescar[i])
    if not ok and GL.Fallo(GL.L"tras refrescar", err) then Mensaje(GL.L"error: " .. tostring(err)) end
  end
  return ok and mostrado == true
end

-- Al redimensionar se refresca como mucho cada 0,05 s.
-- R14: un temporizador antiguo no debe ejecutar trabajo de una entrada posterior al mundo.
function GL.NuevoTemporizadorR14()
  local pendiente, suspendido
  local function Programar(seg, accion)
    if suspendido or pendiente then return end
    local token = {}
    pendiente = token
    local function Hacer()
      if pendiente ~= token or suspendido then return end
      pendiente = nil
      local ok, err = pcall(accion)
      if not ok then GL.Fallo("Temporizador", err) end
    end
    if C_Timer and type(C_Timer.After) == "function" then
      local ok, resultado = pcall(C_Timer.After, seg, Hacer)
      if not ok or resultado == false then Hacer() end
    else Hacer() end
  end
  return { programar = Programar, pendiente = function() return pendiente ~= nil and not suspendido end, mundo = function(activo)
    pendiente, suspendido = nil, not activo
  end }
end
GL._refrescoR14 = GL.NuevoTemporizadorR14()
function ProgramarRefresco()
  GL._refrescoR14.programar(0.05, Refrescar)
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local Siguiente, Anterior, CambiarSeccion, PaginaTal, PaginaOfi, RuedaTal, RuedaOfi, TalentosDeMiNivel, ProfesionDeMiNivel, AbrirModo, Sincronizar, ProgramarSync, IrAMiNivel, PrimerPendiente, AlternarAuto   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Navegacion
------------------------------------------------------------------------
-- rc2 (Q16): deshacer un avance manual. Siguiente apunta dónde estabas; si lo siguiente que pulsas es Atrás y la
-- guía sigue en el paso al que te llevó, vuelves exactamente a ese sitio (sección, paso y destino). Solo mueve la
-- posición: no toca misiones, entregas, pasos marcados ni datos del servidor. Se guarda solo en memoria.
function GL.DeshacerAvanceRC2() return GL._deshacerR16 end   -- pruebas (en GL: hay pruebas que extraen estas funciones; 10.1.1 C10: el bloque principal ya no está al límite de 200 locales)
function Siguiente()
  local db = GuiaAventureroDB
  local origen = { ruta = RUTA, seccion = db.seccion, paso = db.paso, destino = db.destino, destinoR36 = db.destinoR36,
    itinerario = GL.FotoItinerario and GL.FotoItinerario() }
  local s, p, cadena
  if GL.ItinerarioActivo and GL.ItinerarioActivo() then s, p, cadena = GL.SaltarItinerario()
  else s, p = GL.BuscarPasoAplicableR5(RUTA, db.seccion, db.paso, 1, false) end
  if s then db.seccion, db.paso = s, p
  else Mensaje(GL.L"Has llegado al final de la guía. ¡Enhorabuena!") end
  db.destino = 1
  db.destinoR36=nil
  -- 9.6: hacia delante no se bloquea: si caes en un paso ya hecho, la guía sigue sola hasta el primero que falte
  -- (antes se quedaba quieta para siempre tras pulsar Siguiente sobre un paso hecho)
  GL.BloqueoPasoR09(false)
  Refrescar()
  if s and (db.seccion ~= origen.seccion or db.paso ~= origen.paso) then
    origen.llegada = { db.seccion, db.paso }
    origen.t = GetTime and GetTime() or 0
    GL._deshacerR16 = origen
    local dependen = cadena and GL.DependientesItinerario(cadena) or 0
    if dependen > 0 and GL.QoL then
      GL.QoL.Aviso(GL.ingles and (dependen .. (dependen == 1 and " step depends" or " steps depend") .. " on the one you skipped. «< Back» returns to it; otherwise the guide offers it again before you leave the zone.") or
        (dependen .. (dependen == 1 and " paso depende" or " pasos dependen") .. " del que has saltado. «< Atrás» te devuelve a él; si no, la guía te lo ofrece otra vez antes de salir de la zona."), "deshacer")
    elseif not GL._avisoDeshacerR16 and GL.QoL then
      GL._avisoDeshacerR16 = true
      GL.QoL.Aviso(GL.L"Has pasado de paso a mano. «< Atrás» te devuelve justo donde estabas.", "deshacer")
    end
  else GL._deshacerR16 = nil end
  if GL.ProgramarSync then GL.ProgramarSync() end
end

function Anterior()
  local db = GuiaAventureroDB
  local u = GL._deshacerR16
  GL._deshacerR16 = nil
  -- Vale si sigues donde te dejó Siguiente o donde la guía avanzó sola desde allí (solo pasos que se pueden pasar
  -- de largo, como hace Sincronizar), y durante 5 minutos. Cualquier otro movimiento lo anula.
  local valido = u and u.ruta == RUTA and RUTA.secciones[u.seccion] and RUTA.secciones[u.seccion].pasos[u.paso]
    and ((GetTime and GetTime() or 0) - (u.t or 0)) <= 300
  if valido then
    local s, p = u.llegada[1], u.llegada[2]
    local n, despues = 0, GL.PasoDespues
    while not (s == db.seccion and p == db.paso) do
      if u.itinerario then valido = false; break end   -- con itinerario, los avances solos ya mueven «llegada» (Itinerario.lua)
      n = n + 1
      if n > 500 or not s or not despues or not PuedeSaltar(s, p) then valido = false; break end
      s, p = despues(s, p)
    end
  end
  if valido then
    db.seccion, db.paso = u.seccion, u.paso
    db.destino = u.destino or 1
    db.destinoR36 = u.destinoR36
    if u.itinerario then GL.RestaurarItinerario(u.itinerario) end
    GL.BloqueoPasoR09(PuedeSaltar(db.seccion, db.paso) and (db.seccion .. ":" .. db.paso) or false)
    Refrescar()
    if GL.QoL then GL.QoL.Aviso(GL.L"Avance deshecho: vuelves al paso en el que estabas.", "deshacer") end
    return
  end
  local s, p
  if GL.ItinerarioActivo and GL.ItinerarioActivo() then s, p = GL.RetrocederItinerario()
  else s, p = GL.BuscarPasoAplicableR5(RUTA, db.seccion, db.paso, -1, false) end
  if s then db.seccion, db.paso = s, p end
  db.destino = 1
  db.destinoR36=nil
  GL.BloqueoPasoR09(PuedeSaltar(db.seccion, db.paso) and (db.seccion .. ":" .. db.paso) or false)
  Refrescar()
  -- A12-08: el aviso contextual se conserva en Asistente97, sin inundar el chat.
end

function CambiarSeccion(delta)
  local db = GuiaAventureroDB
  GL._deshacerR16 = nil
  local nueva = select(2, GL.TramoActual()) + delta
  -- Un cambio pedido por el jugador lleva a esa sección, no a recuperar una misión de otra anterior.
  local paso
  if GL.EntradaSeccion then nueva, paso = GL.EntradaSeccion(nueva, delta) end
  if nueva >= 1 and nueva <= NumSecciones() then
    db.seccion = nueva
    db.paso = paso or 1
    db.destino = 1
    db.destinoR36=nil
  end
  GL.BloqueoPasoR09(PuedeSaltar(db.seccion, db.paso) and (db.seccion .. ":" .. db.paso) or false)
  Refrescar()
end

-- Paginas de Talentos y Profesiones
function PaginaTal(delta)
  if delta > 0 then
    if finTal < #RUTA.talentos then
      table.insert(pilaTal, inicioTal)
      inicioTal = finTal + 1
    end
  elseif #pilaTal > 0 then
    inicioTal = table.remove(pilaTal)
  else
    inicioTal = math.max(1, inicioTal - (finTal - inicioTal + 1))
  end
  Refrescar()
end

function PaginaOfi(delta)
  local prof = RUTA.profesiones[GuiaAventureroDB.profesion] or RUTA.profesiones[1]
  if delta > 0 then
    if finOfi < #prof.pasos then
      table.insert(pilaOfi, inicioOfi)
      inicioOfi = finOfi + 1
    end
  elseif #pilaOfi > 0 then
    inicioOfi = table.remove(pilaOfi)
  else
    inicioOfi = math.max(1, inicioOfi - (finOfi - inicioOfi + 1))
  end
  Refrescar()
end

-- 9.4.2: rueda del ratón, de una fila en una (como en el resto de pestañas)
function RuedaTal(delta)
  if delta < 0 and finTal >= #RUTA.talentos then return end
  pilaTal = {}
  inicioTal = math.max(1, inicioTal - delta)
  Refrescar()
end

function RuedaOfi(delta)
  local prof = RUTA.profesiones[GuiaAventureroDB.profesion] or RUTA.profesiones[1]
  if delta < 0 and finOfi >= #prof.pasos then return end
  pilaOfi = {}
  inicioOfi = math.max(1, inicioOfi - delta)
  Refrescar()
end

-- Al abrir Talentos o Profesiones, la lista empieza en lo que toca a tu nivel.
function TalentosDeMiNivel()
  local nivel = GL.NivelJugadorR14()
  if not nivel then return end
  inicioTal, pilaTal = 1, {}
  nivel = nivel + 10 - GL.NivelPrimerTalento(nivel)
  for i = 1, #RUTA.talentos do
    if RUTA.talentos[i].h >= nivel then inicioTal = i; return end
  end
  inicioTal = #RUTA.talentos
end

function ProfesionDeMiNivel()
  local prof = RUTA.profesiones[GuiaAventureroDB.profesion] or RUTA.profesiones[1]
  local nivel = NivelProfesion(prof)
  inicioOfi, pilaOfi = 1, {}
  if not nivel then return end
  inicioOfi = (GL.IndiceTramoProfesion975 and GL.IndiceTramoProfesion975(prof, nivel)) or 1
end

-- 7.6.1: red de seguridad. Cada panel recorta lo que se salga de él, para que nada sobresalga del marco.
local function RecortarPaneles()
  for _, m in pairs(GL.modos or {}) do
    local p = type(m) == "table" and m.panel
    if p and p.SetClipsChildren and not p.recortado then p:SetClipsChildren(true); p.recortado = true end
  end
  for _, p in pairs({ ui.panelGuia, ui.panelTal, ui.panelOfi }) do
    if p and p.SetClipsChildren and not p.recortado then p:SetClipsChildren(true); p.recortado = true end
  end
end

function AbrirModo(modo)
  local db = GuiaAventureroDB
  if type(db) ~= "table" or type(modo) ~= "string" or GL._iniciandoPanelesR10 or GL._creandoPanelR10 or GL._refrescandoR10 then return false end
  -- 10.2.4: los accesos que solo dicen «equipo» abren Equipo JcE, que es donde se comparan las mejoras de la guía
  if modo == "equipo" then modo = "equipojce" end
  if modo == "personaje" then
    local sub = db.subPersonaje
    modo = type(sub) == "string" and GRUPOS[sub] == "personaje" and sub ~= "estadisticas" and sub or "talentos"
  end
  local estadisticas = modo == "estadisticas"
  if estadisticas then modo = "cuenta" end
  local foto = GL.Foto103 and GL.Foto103()   -- 10.2.4: para el botón Atrás
  if not GL.PrepararModoR10(modo) then return false end
  RecortarPaneles() -- también el panel recién creado
  if estadisticas then db.vistaCuenta, db.hoyModo = "hoy", "nivel" end
  local ok, err = pcall(function()
    if modo == "talentos" then TalentosDeMiNivel() elseif modo == "oficios" then ProfesionDeMiNivel() end
  end)
  if not ok then GL.ErrorPanelR10(modo, err); return false end
  db.modo = modo
  if not Refrescar() or db.modo ~= modo then return false end
  if GRUPOS[modo] == "personaje" then db.subPersonaje = modo end
  if not LADO[modo] then
    db.modoGuia = modo
  elseif type(db.modoGuia) ~= "string" or LADO[db.modoGuia] or
      (not GL.PanelModoR10(db.modoGuia) and not (GL.perezosos and type(GL.perezosos[db.modoGuia]) == "function")) then
    db.modoGuia = "guia"
  end
  if foto then GL.Recordar103(foto) end
  return true
end

-- Avanza solo mientras las misiones del paso ya esten hechas, y lleva la flecha al primer destino que falte.
function Sincronizar()
  local db = GuiaAventureroDB
  if not RUTA or not frame then return end
  local vivo = GL.PersonajeVivoR14()
  if vivo and GL.NormalizarPasoR5 then GL.NormalizarPasoR5(RUTA, db) end
  if vivo and db.auto ~= false and not (bloqueo and bloqueo == db.seccion .. ":" .. db.paso) then
    local saltados, aplazados = 0, 0
    while saltados < 500 and PuedeSaltar(db.seccion, db.paso) do
      local _, previo = PasoActual(true)
      local s, p
      if GL.ItinerarioActivo and GL.ItinerarioActivo() then s, p = GL.AvanzarItinerario()
      else s, p = PasoDespues(db.seccion, db.paso) end
      if not s then break end
      if previo.aplazado then aplazados = aplazados + 1 end
      db.seccion, db.paso, db.destino = s, p, 1
      saltados = saltados + 1
    end
    if GL.DesvioItinerario then GL.DesvioItinerario() end
    local _, paso = PasoActual(true)
    if GL.ReconciliarDestinoR36 then GL.ReconciliarDestinoR36(db,RUTA,paso) end
    if paso and paso.wp and not paso.wp[db.destino] and (#paso.wp>0 or not db.destinoR36) then db.destino = 1 end
    local actual = paso and paso.wp and paso.wp[db.destino]
    -- Si se pierde un objeto después de llegar a la entrega, recuperar el
    -- primer objetivo individual que consta pendiente. No inferir una pérdida
    -- a partir de una lectura desconocida ni saltarse las marcas del usuario.
    if actual and actual.a == "T" and actual.q then
      for i, d in ipairs(paso.wp) do
        if d.a == "C" and d.q == actual.q and (d.objetivoItemR22 or d.objetivoNombreR23ES) and
           MisionEnDiario(actual.q) == true and not ObjetivosListos(actual.q) and
           not Marcado("ignorados", d) and not Marcado("pospuestos", d) then
          local n, total, listo = GL.ProgresoObjetivoR23(d)
          if n ~= nil and total and listo == false and n < total then
            db.destino, actual = i, d
            break
          end
        end
      end
    end
    if actual and (DestinoHecho(actual) or Marcado("pospuestos", actual)) then
      -- el primero que falte y no esté pospuesto; si solo quedan pospuestos, el primero de ellos
      local elegido
      for i = 1, #paso.wp do
        if not DestinoHecho(paso.wp[i]) and not Marcado("pospuestos", paso.wp[i]) then elegido = i; break end
      end
      if not elegido and DestinoHecho(actual) then
        for i = 1, #paso.wp do
          if not DestinoHecho(paso.wp[i]) then elegido = i; break end
        end
      end
      if elegido then db.destino = elegido end
    end
    saltados = saltados - aplazados
    if saltados == 1 then
      Mensaje(GL.L"paso hecho: pasas al siguiente.")
    elseif saltados > 1 then
      Mensaje(saltados .. GL.L" pasos ya hechos: sigues en " .. GL.TituloTramo(RUTA.secciones[db.seccion]) .. GL.L", paso " .. db.paso .. ".")
    end
  end
  Refrescar()
end

GL._syncR14 = GL.NuevoTemporizadorR14()
-- R32: coalescer exclusivamente avisos de datos (bolsas/diario). Si hay
-- sincronización pendiente, esta ya refresca todos los paneles. No retrasar
-- solicitudes genéricas (interacción, tamaño, etc.) ni estados del diario.
GL._datosR32 = GL.NuevoTemporizadorR14()
function GL.ProgramarRefrescoDatosR32()
  if GL._syncR14.pendiente() or GL._refrescoR14.pendiente() then return end
  -- Las bolsas tienen su propio escaneo de 0,05 s; esperar a esa lectura.
  GL._datosR32.programar(0.1, function()
    if not GL._syncR14.pendiente() and not GL._refrescoR14.pendiente() then Refrescar() end
  end)
end
function ProgramarSync()
  GL._syncR14.programar(0.5, function()
    local ok, err = pcall(Sincronizar)
    if not ok then
      GL.Fallo("Sincronizar", err)
      -- Si se absorbió un refresco de datos, no perderlo por un fallo de sync.
      GL.ProgramarRefrescoDatosR32()
    end
  end)
end

-- 9.8.2 (Quini): «Mi nivel» te lleva al siguiente paso pendiente de la sección de tu nivel, no a su paso 1.
-- (declarada antes del do) local IrAMiNivel
function PrimerPendiente(seccion, desde)
  if GL.ItinerarioActivo and GL.ItinerarioActivo() then return GL.PendienteItinerario(seccion, desde) or nil end
  local pasos = RUTA.secciones[seccion] and RUTA.secciones[seccion].pasos or {}
  for i = math.max(1, desde or 1), #pasos do
    local ok, saltar = pcall(PuedeSaltar, seccion, i)
    if not ok or not saltar then return i end
  end
  return nil
end
GL._PrimerPendiente982 = PrimerPendiente   -- pruebas
do
-- R35: validar los índices sin perder notas, marcas ni posiciones válidas.
function GL.RepararIndicesRutaR35(db)
  local s,p,i=GL.EnteroGuardado(db.seccion),GL.EnteroGuardado(db.paso),GL.EnteroGuardado(db.destino)
  if not s or not RUTA.secciones[s] then
    s=SeccionPorNivel(GL.NivelJugadorR14()) or 1
    p,i=1,1
    db.destinoR36=nil
  elseif not p or not RUTA.secciones[s].pasos[p] then
    p,i=1,1
    db.destinoR36=nil
  end
  local wp=RUTA.secciones[s].pasos[p].wp or {}
  -- Un destino agregado dinámicamente puede superar la longitud original.
  if not i or i<1 or (i>math.max(1,#wp) and not (GL.RegistroDestinoR36 and GL.RegistroDestinoR36(db,RUTA,s,p,i))) then i=1 end
  db.seccion,db.paso,db.destino=s,p,i
end
-- En una visita explícita a «Mi nivel» recuperar objetivos activos anteriores
-- del mismo tramo, solo si están en la zona actual y no se cruza una barrera.
local function ActivoLocalR35(v)
  for i,d in ipairs(v.wp or {}) do
    if d.q and (d.a=="C" or d.a=="T") and MisionEnDiario(d.q)==true and
       not DestinoHecho(d) and not Marcado("pospuestos",d) and GL.EnMapaR14(d.m) and
       (d.a=="C" or ObjetivosListos(d.q)==true) then return i end
  end
end
local function DestinoPendienteR35(v)
  local primero
  for i,d in ipairs(v.wp or {}) do
    if not DestinoHecho(d) then
      primero=primero or i
      if not Marcado("pospuestos",d) then return i end
    end
  end
  return primero or 1
end
IrAMiNivel = function()
  GL._deshacerR16 = nil   -- rc2 (Q16)
  local db = GuiaAventureroDB
  if not RUTA or not db then return end
  local nivel=GL.NivelJugadorR14()
  local seccion=SeccionPorNivel(nivel)
  if not seccion then return end
  -- Desde una opcional se cuenta a partir del paso de la ruta al que se vuelve, no de su puesto en la lista.
  local enSeccion,enPaso=db.seccion,GL.EnteroGuardado(db.paso)
  local crudo=GL.ItinerarioActivo and GL.ItinerarioActivo() and enPaso and RUTA.secciones[enSeccion] and RUTA.secciones[enSeccion].pasos[enPaso]
  if crudo and crudo.extra then enSeccion,enPaso=GL.BaseDespues(enSeccion,enPaso) end
  if GL.OlvidarOmitidosItinerario then GL.OlvidarOmitidosItinerario() end
  local pasos=RUTA.secciones[seccion].pasos
  local desde=(enSeccion==seccion and enPaso) or 1
  if desde<1 or desde>#pasos then desde=1 end
  local vista=GL.PasoDisponibleNavegacionR29 or GL.PasoDisponible
  local paso=PrimerPendiente(seccion,desde)
  local elegido
  -- No sustituir un objetivo local que ya está activo ni atravesar viajes,
  -- comprobaciones explícitas sin confirmar, esperas o metas pendientes.
  if not RUTA.propia and RUTA.inicio and desde>1 and GL.MapaUnidadR14() then
    local actual=paso and vista(pasos[paso])
    if not (actual and ActivoLocalR35(actual)) then
      for i=desde-1,1,-1 do
        local v=vista(pasos[i])
        if v.espera or v.viaje or ((v.comprobar or v.meta) and not PuedeSaltar(seccion,i)) then break end
        local d=ActivoLocalR35(v)
        if d then paso,elegido=i,d;break end
      end
    end
  end
  paso=paso or (desde>1 and PrimerPendiente(seccion,1))
  -- Si la sección está hecha, buscar la siguiente pendiente dentro del
  -- itinerario geográfico actual, también con avance automático desactivado.
  if not paso then
    local _,fin=GL.LimitesInicio(RUTA,nivel,NumSecciones())
    for i=seccion+1,math.min(fin,NumSecciones()) do
      local p=PrimerPendiente(i,1)
      if p then seccion,paso=i,p;break end
    end
  end
  local todoHecho=not paso
  paso=paso or #RUTA.secciones[seccion].pasos
  destinoExtra=nil
  db.seccion,db.paso=seccion,paso
  db.destino=elegido or DestinoPendienteR35(vista(RUTA.secciones[seccion].pasos[paso]))
  db.destinoR36=nil
  db.modo="guia"
  -- Una cadena empezada en secciones anteriores: primero la misión que la desbloquea, si se coge en esta zona.
  if not elegido and GL.PreviaItinerario then
    local previa,espera=GL.PreviaItinerario(seccion)
    if previa then GL.IrAPreviaItinerario(previa,espera);todoHecho=false end
  end
  GL.BloqueoPasoR09(false)
  if todoHecho then Refrescar() else Sincronizar() end
end

end -- R35: ámbito privado de los auxiliares de Mi nivel

function AlternarAuto()
  local db = GuiaAventureroDB
  if db.auto == false then
    db.auto = true
    GL.BloqueoPasoR09(false)
    Mensaje(GL.L"avance automático activado: la guía pasa sola los pasos con las misiones hechas.")
    Sincronizar()
  else
    db.auto = false
    Mensaje(GL.L"avance automático desactivado: usa Siguiente para avanzar.")
  end
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local PosicionJugador, Vector, CrearFlecha, AlternarFlecha   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Flecha
------------------------------------------------------------------------
local function OrientacionJugador()
  if not GetPlayerFacing then return nil end
  local ok, f = pcall(GetPlayerFacing)
  if not ok then return nil end
  return GL.NumeroMapaSeguro(f)
end

-- Mapa y posicion (0-1) del jugador.
function GL.NumeroMapaSeguro(v)
  v = Seguro(v)
  if type(v) == "number" and v == v and math.abs(v) < math.huge then return v end
end

function GL.CoordenadasDestinoR10(d)
  if type(Seguro(d)) ~= "table" then return false end
  local m, x, y = GL.NumeroMapaSeguro(d.m), GL.NumeroMapaSeguro(d.x), GL.NumeroMapaSeguro(d.y)
  return m ~= nil and m > 0 and m % 1 == 0 and x ~= nil and y ~= nil and x >= 0 and x <= 100 and y >= 0 and y <= 100
end

function PosicionJugador()
  if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
  local ok, mapa, x, y = pcall(function()
    local m = GL.MapaUnidadR14()
    if not m then return nil end
    local pos = C_Map.GetPlayerMapPosition(m, "player")
    if not Seguro(pos) then return nil end
    local px, py = pos:GetXY()
    -- No combinar una posición obtenida durante la transición con el mapa anterior.
    if GL.MapaUnidadR14() ~= m then return nil end
    return m, GL.NumeroMapaSeguro(px), GL.NumeroMapaSeguro(py)
  end)
  if not ok or not mapa or not x or not y or x < 0 or x > 1 or y < 0 or y > 1 or (x == 0 and y == 0) then return nil end
  return mapa, x, y
end

-- Punto de un mapa (0-1) en coordenadas del mundo (yardas) y su continente.
local function AMundo(mapa, x, y)
  mapa, x, y = GL.NumeroMapaSeguro(mapa), GL.NumeroMapaSeguro(x), GL.NumeroMapaSeguro(y)
  if not (mapa and mapa > 0 and mapa % 1 == 0 and x and x >= 0 and x <= 1 and y and y >= 0 and y <= 1 and C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
  local ok, c, wx, wy = pcall(function()
    local continente, pos = C_Map.GetWorldPosFromMapPos(mapa, CreateVector2D(x, y))
    continente = GL.NumeroMapaSeguro(continente)
    if not continente or not Seguro(pos) then return nil end
    local a, b = pos:GetXY()
    return continente, GL.NumeroMapaSeguro(a), GL.NumeroMapaSeguro(b)
  end)
  if ok and c and wx and wy then return c, wx, wy end
end

-- Direcciones "este" y "sur" de un mapa en el mundo (vectores unitarios), calculadas una vez por mapa.
local ejesMapa = {}
local function Ejes(mapa)
  local e = ejesMapa[mapa]
  if e == nil then
    e = false
    -- Se usan puntos a media distancia: en algunos mapas el borde (1, 1) se traduce mal.
    local c0, x0, y0 = AMundo(mapa, 0, 0)
    local c1, x1, y1 = AMundo(mapa, 0.5, 0)
    local c2, x2, y2 = AMundo(mapa, 0, 0.5)
    if c0 and c0 == c1 and c0 == c2 then
      local ex, ey = x1 - x0, y1 - y0
      local sx, sy = x2 - x0, y2 - y0
      local le = math.sqrt(ex * ex + ey * ey)
      local ls = math.sqrt(sx * sx + sy * sy)
      if GL.NumeroMapaSeguro(le) and GL.NumeroMapaSeguro(ls) and le > 0 and ls > 0 then
        local a, b, c, d = ex / le, ey / le, sx / ls, sy / ls
        if math.abs(a * d - b * c) > 0.000001 then e = { a, b, c, d } end
      end
    end
    if e then ejesMapa[mapa] = e end
  end
  return e or nil
end

-- Devuelve este, sur (yardas) y distancia del jugador al destino; o nil y un motivo.
-- 10.0.1 (C4): la posición en el mundo de un destino no cambia: se calcula una vez (solo si sale bien) y se reutiliza
-- mientras sus coordenadas sigan siendo las mismas. La del jugador se reutiliza dentro del mismo fotograma
-- (mismo GetTime), cuando la flecha, el minimapa y la compacta piden varios destinos seguidos. Mismo resultado.
-- (declarada antes del do) local Vector
do   -- 10.0.1: en un bloque, para no pasar del límite de 200 variables locales del archivo
  -- Como mucho 64 destinos (los del paso y los cercanos): si una pestaña recorre toda la ruta, se vacía y no crece.
  local mundoDestino, enCache = setmetatable({}, { __mode = "k" }), 0
  local function AMundoDestino(d)
    local c = mundoDestino[d]
    if c and c[1] == d.m and c[2] == d.x and c[3] == d.y then return c[4], c[5], c[6] end
    local cd, dx, dy = AMundo(d.m, d.x / 100, d.y / 100)
    if cd then
      if not c then
        if enCache >= 64 then mundoDestino, enCache = setmetatable({}, { __mode = "k" }), 0 end
        enCache = enCache + 1
      end
      mundoDestino[d] = { d.m, d.x, d.y, cd, dx, dy }
    end
    return cd, dx, dy
  end
  local jugadorT, jugador = nil, {}
  local function JugadorEnMundo()
    local t = GetTime and GetTime()
    if t and jugadorT == t then return jugador[1], jugador[2], jugador[3], jugador[4], jugador[5], jugador[6] end
    jugadorT = nil
    local mapa, px, py = PosicionJugador()
    if not mapa then return nil end
    local cj, jx, jy = AMundo(mapa, px, py)
    jugador[1], jugador[2], jugador[3], jugador[4], jugador[5], jugador[6] = mapa, px, py, cj, jx, jy
    jugadorT = t
    return mapa, px, py, cj, jx, jy
  end

  Vector = function(d)
    if not GL.CoordenadasDestinoR10(d) then return nil, "destino" end
    local mapa, px, py, cj, jx, jy = JugadorEnMundo()
    if not mapa then return nil, "sinpos" end
    local cd, dx, dy = AMundoDestino(d)
    local ejes = Ejes(mapa)
    if cj and cd and cj ~= cd then return nil, "continente" end
    if cj and cd and ejes then
      local vx, vy = dx - jx, dy - jy
      local este = vx * ejes[1] + vy * ejes[2]
      local sur = vx * ejes[3] + vy * ejes[4]
      local dist = GL.NumeroMapaSeguro(math.sqrt(vx * vx + vy * vy))
      if dist and GL.NumeroMapaSeguro(este) and GL.NumeroMapaSeguro(sur) then return este, sur, dist, mapa ~= d.m end
    end
    if mapa == d.m then
      local tam = TAMANO_ZONA[Seguro(d.z)] or { 1500, 1000 }
      local este = (d.x / 100 - px) * tam[1]
      local sur = (d.y / 100 - py) * tam[2]
      return este, sur, math.sqrt(este * este + sur * sur), false
    end
    return nil, "zona"
  end
end

-- Al llegar a un PNJ sin mision (instructor, maestro de vuelo, vendedor...), la flecha pasa sola al siguiente
-- destino del paso que falte. Una sola vez por destino: si luego lo eliges a mano, la flecha se queda en el.
local llegados = {}
local function LlegadaAPnj(d)
  local db = GuiaAventureroDB
  if not GL.PersonajeVivoR14() then return false end
  if db.autoDestino == false then return false end   -- automatismo "Siguiente destino al llegar"
  if destinoExtra or not d.npc or d.q then return false end
  local clave = db.seccion .. ":" .. db.paso .. ":" .. db.destino
  if llegados[clave] then return false end
  llegados[clave] = true
  local _, p = PasoActual(true)
  if not p or not p.wp then return false end
  for i = db.destino + 1, #p.wp do
    if DestinoHecho(p.wp[i]) ~= true then
      db.destino = i
      Refrescar()
      return true
    end
  end
  return false
end

-- El borde de la flecha cambia de color segun lo cerca que estes del destino.
local function BordeFlecha(c)
  if flecha and flecha.SetBackdropBorderColor then
    flecha:SetBackdropBorderColor(c[1], c[2], c[3], c[4] or 1)
  end
end

-- Si el cliente no puede girar la imagen (SetRotation), la flecha dice el rumbo con palabras.
local RUMBOS_RELATIVOS = { "delante", "delante a la derecha", "a la derecha", "detrás a la derecha", "detrás",
  "detrás a la izquierda", "a la izquierda", "delante a la izquierda" }
local RUMBOS_BRUJULA = { "norte", "nordeste", "este", "sudeste", "sur", "suroeste", "oeste", "noroeste" }

-- rel: angulo en radianes, en sentido horario, desde delante (o desde el norte si no se sabe hacia donde miras).
local function RumboEnPalabras(rel, conBrujula)
  local lista = conBrujula and RUMBOS_BRUJULA or RUMBOS_RELATIVOS
  local sector = math.floor(rel / (math.pi / 4) + 0.5) % 8
  return GL.L(lista[sector + 1])
end

-- QA-11: sólo una posición confirmada por la API del cadáver, nunca el destino de misión.
function GL.DestinoCadaverQA()
  if not UnitIsGhost or not C_DeathInfo or type(C_DeathInfo.GetCorpseMapPosition) ~= "function" then return nil end
  local ok, fantasma = pcall(UnitIsGhost, "player")
  if not ok or GL.EstadoMisionR14(fantasma) ~= true then return nil end
  local origen = GL.MapaUnidadR14()
  local mapa, vistos = origen, {}
  for _ = 1, 6 do
    if not mapa or vistos[mapa] then break end
    vistos[mapa] = true
    local bien, x, y = pcall(function()
      local pos = Seguro(C_DeathInfo.GetCorpseMapPosition(mapa))
      if not pos then return nil end
      local a, b = pos:GetXY()
      return GL.NumeroMapaSeguro(a), GL.NumeroMapaSeguro(b)
    end)
    if bien and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 and (x ~= 0 or y ~= 0) then
      if GL.MapaUnidadR14() ~= origen then return nil end
      return { m = mapa, x = x * 100, y = y * 100, n = GL.L"Tu cadáver" }
    end
    local tipo, padre = GL.InfoMapaR14(mapa)
    if not tipo or tipo <= 2 then break end
    mapa = padre
  end
end

-- QA-12: iniciales geográficas dentro de la flecha. O/NO/SO en ES; W/NW/SW en EN.
do
  local es, en = {"N","NE","E","SE","S","SO","O","NO"}, {"N","NE","E","SE","S","SW","W","NW"}
  function GL.RumboCortoQA(angulo)
    return (GL.ingles and en or es)[math.floor(angulo / (math.pi / 4) + 0.5) % 8 + 1]
  end
end
-- 10.2.4: sin destino, la flecha no estorba: se vuelve transparente y deja pasar el ratón. No se usa Hide porque así
-- su reloj sigue y vuelve sola en cuanto el paso tiene adónde ir.
function GL.OcultarFlecha103(si)
  if (flecha.sinDestino103 or false) == si then return end
  flecha.sinDestino103 = si
  flecha:SetAlpha(si and 0 or 1)
  flecha:EnableMouse(not si)
end
local function ActualizarFlecha()
  flecha.estado = nil   -- 8.8: lo que necesita Graficos.lua (anillo y estilos de flecha)
  flecha.dist:SetText("")
  if flecha.rumbo then flecha.rumbo:Hide() end
  GL.OcultarFlecha103(false)
  BordeFlecha(COLOR.flechaBorde)
  local cadaver, d = false, nil
  if not GL.PersonajeVivoR14() then
    d = GL.DestinoCadaverQA()
    if not d then
      flecha.tex:Hide()
      flecha.texto:SetText(GRIS .. GL.L"Navegación en pausa: posición del cadáver no disponible." .. FIN)
      return
    end
    cadaver = true
  else d = DestinoActual() end
  if not GL.CoordenadasDestinoR10(d) then
    flecha.tex:Hide()
    flecha.texto:SetText(GRIS .. GL.L"Sin destino en este paso" .. FIN)
    GL.OcultarFlecha103(not cadaver)
    return
  end
  local nombre = Seguro(d.n)
  if type(nombre) ~= "string" or nombre == "" then nombre = GL.L"Destino" end
  local zona = Seguro(d.z)
  if type(zona) ~= "string" or zona == "" then
    local ok, info = pcall(function() return C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(d.m) end)
    zona = ok and type(Seguro(info)) == "table" and Seguro(info.name) or nil
    if type(zona) ~= "string" or zona == "" then zona = nombre end
  end
  local este, sur, dist, otroMapa = Vector(d)
  if not este then
    flecha.tex:Hide()
    if cadaver then
      flecha.texto:SetText(GRIS .. GL.L"No se puede calcular el camino al cadáver." .. FIN)
    elseif sur == "continente" then
      flecha.texto:SetText(AMARILLO .. GL.L"Ve a " .. zona .. FIN .. GL.L" (otro continente)\n" .. GRIS .. nombre .. FIN)
    elseif sur == "zona" then
      flecha.texto:SetText(AMARILLO .. GL.L"Ve a " .. zona .. FIN .. "\n" .. GRIS .. nombre .. FIN)
    else
      flecha.texto:SetText(GRIS .. GL.L"Sin posición (cueva o mazmorra)" .. FIN .. "\n" .. zona .. " " .. string.format("%.1f, %.1f", d.x, d.y))
    end
    return
  end

  if dist < LLEGADA then
    if not cadaver and LlegadaAPnj(d) then return end
    flecha.tex:Hide()
    BordeFlecha(COLOR.verde)
    flecha.estado = { d = d, dist = dist, llegado = true, cadaver = cadaver }
    flecha.dist:SetText(VERDE .. (cadaver and GL.L"Cerca de tu cadáver" or GL.L"¡Has llegado!") .. FIN)
    flecha.texto:SetText(GRIS .. nombre .. FIN)
    if not cadaver and GL.AlLlegar then pcall(GL.AlLlegar, d) end   -- 7.2: sonido al llegar (una vez por destino)
    return
  end

  local angulo = math.atan2(este, -sur)          -- desde el norte, en sentido horario
  local orient = OrientacionJugador()            -- 0 = norte, crece hacia la izquierda
  local rel = angulo
  if orient then rel = angulo + orient end
  local dosPi = 2 * math.pi
  rel = rel % dosPi
  -- flecha.tga es una sola flecha que apunta hacia arriba: se gira (SetRotation va en sentido antihorario)
  local girada = false
  if flecha.puedeGirar then
    local ok, resultado = pcall(flecha.tex.SetRotation, flecha.tex, -rel)
    girada = ok and resultado ~= false
  end
  if girada then flecha.tex:Show() else flecha.tex:Hide() end

  -- la distancia cambia de color al acercarte; 7.1: la flecha también (verde cerca, amarilla a media distancia, roja lejos)
  local colorDist = BLANCO
  local cd = GL.COLORES_DIST   -- 9.0: el modo daltónico los cambia
  local r, g, b = cd.lejos[1], cd.lejos[2], cd.lejos[3]
  if dist < 60 then
    colorDist = GL.colores.VERDE; BordeFlecha(COLOR.verde); r, g, b = cd.cerca[1], cd.cerca[2], cd.cerca[3]
  elseif dist < 300 then
    colorDist = AMARILLO; BordeFlecha(COLOR.acento); r, g, b = cd.medio[1], cd.medio[2], cd.medio[3]
  end
  if GuiaAventureroDB.flechaColor == false then r, g, b = 1, 1, 1 end
  flecha.tex:SetVertexColor(r, g, b)
  flecha.estado = { d = d, dist = dist, rel = rel, orient = orient, girada = girada, r = r, g = g, b = b, cadaver = cadaver }
  local donde = GRIS .. nombre .. FIN
  if otroMapa then donde = donde .. "\n" .. AMARILLO .. zona .. FIN end
  if girada then
    if not orient then donde = donde .. "\n" .. GRIS .. GL.L"(norte arriba)" .. FIN end
  else
    donde = AMARILLO .. RumboEnPalabras(rel, not orient) .. FIN .. "\n" .. donde
  end
  if girada and flecha.rumbo then
    flecha.rumbo:SetText(GL.RumboCortoQA(angulo)); flecha.rumbo:Show()
  end
  flecha.dist:SetText(colorDist .. string.format("%d m", math.floor(dist * 0.9144)) .. FIN)
  if destinoExtra and not cadaver then BordeFlecha(COLOR.cian) end
  flecha.texto:SetText(destinoExtra and not cadaver and (AZUL .. GL.L"Desvío" .. FIN .. "\n" .. donde) or donde)
end

-- 7.9.8: el marco de la flecha se pone en píxeles enteros de la pantalla. Con la escala de la interfaz, un borde
-- de 1 unidad podía caer entre dos píxeles y no dibujarse (faltaba la raya de arriba).
local function FlechaAlPixel()
  if not flecha or not GetPhysicalScreenSize then return false end
  local _, alto = GetPhysicalScreenSize()
  local escala = flecha:GetEffectiveScale()
  local l, t = flecha:GetLeft(), flecha:GetTop()
  if not alto or alto <= 0 or not escala or escala <= 0 or not l or not t then return false end
  local u = 768 / alto / escala   -- un píxel de la pantalla, en unidades de la flecha
  local function Redondo(v) return math.floor(v / u + 0.5) * u end
  flecha:ClearAllPoints()
  flecha:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", Redondo(l), Redondo(t))
  flecha:SetWidth(Redondo(190)); flecha:SetHeight(Redondo(134))
  if flecha.SetBackdrop then
    local r, g, b, a = flecha:GetBackdropBorderColor()
    local fr, fg, fb, fa = flecha:GetBackdropColor()
    flecha:SetBackdrop({ bgFile = BLANCO8, edgeFile = BLANCO8, edgeSize = u })
    flecha:SetBackdropColor(fr or 0, fg or 0, fb or 0, fa or 1)
    flecha:SetBackdropBorderColor(r or 1, g or 1, b or 1, a or 1)
  end
  return true
end
GL.FlechaAlPixel = function() if flecha then flecha.alPixel = false end end

function CrearFlecha()
  flecha = CreateFrame("Frame", "GuiaAventureroFlecha", UIParent, PLANTILLA)
  flecha:SetWidth(190)
  flecha:SetHeight(134)
  Caja(flecha, COLOR.flechaFondo, COLOR.flechaBorde)
  flecha:SetFrameStrata("MEDIUM")
  flecha:SetMovable(true)
  flecha:EnableMouse(true)
  flecha:SetClampedToScreen(true)
  flecha:RegisterForDrag("LeftButton")
  flecha:SetScript("OnDragStart", function(self)
    if not GuiaAventureroDB.bloqueada then self:StartMoving() end
  end)
  flecha:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    pcall(FlechaAlPixel)
    local p, _, rp, x, y = self:GetPoint()
    GuiaAventureroDB.posFlecha = { p, rp, x, y }
  end)
  local db = GuiaAventureroDB
  if db.posFlecha then
    flecha:SetPoint(db.posFlecha[1], UIParent, db.posFlecha[2], db.posFlecha[3], db.posFlecha[4])
  else
    flecha:SetPoint("TOP", UIParent, "TOP", 0, -120)
  end

  flecha.tex = flecha:CreateTexture(nil, "ARTWORK")
  flecha.tex:SetTexture(RUTA_FLECHA)
  flecha.puedeGirar = flecha.tex.SetRotation ~= nil
  flecha.tex:SetWidth(56)
  flecha.tex:SetHeight(56)
  flecha.tex:SetPoint("TOP", flecha, "TOP", 0, -10)
  flecha.rumbo = flecha:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  flecha.rumbo:SetPoint("CENTER", flecha.tex, "CENTER", 0, 0)
  flecha.rumbo:SetTextColor(1, 1, 1)
  flecha.rumbo:SetShadowColor(0, 0, 0, 1)
  flecha.rumbo:SetShadowOffset(1, -1)
  flecha.rumbo:Hide()

  -- distancia en grande y, debajo, el nombre del destino
  flecha.dist = flecha:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  flecha.dist:SetPoint("TOP", flecha.tex, "BOTTOM", 0, -4)
  flecha.dist:SetWidth(176)
  flecha.dist:SetHeight(18)
  flecha.dist:SetJustifyH("CENTER")
  flecha.dist:SetShadowOffset(1, -1)
  flecha.dist:SetShadowColor(0, 0, 0, 1)

  flecha.texto = flecha:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  flecha.texto:SetPoint("TOP", flecha.dist, "BOTTOM", 0, -2)
  flecha.texto:SetWidth(176)
  flecha.texto:SetJustifyH("CENTER")
  flecha.texto:SetJustifyV("TOP")
  flecha.texto:SetShadowOffset(1, -1)
  flecha.texto:SetShadowColor(0, 0, 0, 1)

  local acumulado = 0
  flecha:SetScript("OnUpdate", function(self, elapsed)
    acumulado = acumulado + (elapsed or 0)
    if acumulado < 0.1 then return end
    acumulado = 0
    if not flecha.alPixel then
      local okP, hecho = pcall(FlechaAlPixel); flecha.alPixel = okP and hecho
      if not okP then GL.Fallo("FlechaAlPixel", hecho) end
    end
    local ok, err = GL.EnRelojA04(ActualizarFlecha)   -- 10.1.1 A-04: caché del paso en este fotograma
    if not ok then GL.Fallo("ActualizarFlecha", err) end
    if GL.TrasFlecha then
      local okT, errT = pcall(GL.TrasFlecha, flecha)
      if not okT then GL.Fallo("TrasFlecha", errT) end
    end   -- 8.8: anillo de cercanía y estilos
    if not ok then
      flecha.tex:Hide()
      if flecha.rumbo then flecha.rumbo:Hide() end
      flecha.estado = nil
      flecha.texto:SetText(GRIS .. GL.L"Flecha no disponible ahora" .. FIN)
    end
  end)

  if db.flecha == false then flecha:Hide() end
end

function AlternarFlecha()
  if flecha:IsShown() then
    flecha:Hide(); GuiaAventureroDB.flecha = false
  else
    flecha:Show(); GuiaAventureroDB.flecha = true
  end
  if ui.botonFlecha then ui.botonFlecha:SetActivo(flecha:IsShown()) end
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local CrearVentana   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Ventana principal
------------------------------------------------------------------------
local function NuevoPanel()
  local p = CreateFrame("Frame", nil, frame)
  p:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -ARRIBA)
  p:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -MARGEN, ABAJO)
  return p
end

local function CrearPanelGuia()
  local p = NuevoPanel()
  ui.panelGuia = p
  ui.despGuia = GL.Desplazable(p)   -- 7.9.2: si la ventana es pequeña, se baja con la rueda

  ui.zona = Texto(p, "GameFontNormalLarge")
  ui.zona:SetPoint("TOPLEFT", p, "TOPLEFT", 0, 0)
  ui.zona:SetPoint("TOPRIGHT", p, "TOPRIGHT", -58, 0)
  UnaLinea(ui.zona)
  ui.niveles = Texto(p, "GameFontHighlightSmall")
  ui.niveles:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -20)   -- 10.0.1: -21 -> -20
  ui.niveles:SetPoint("TOPRIGHT", p, "TOPRIGHT", -58, -20)
  UnaLinea(ui.niveles)
  -- 9.1: < y > abren la vista previa de la sección (no mueven tu progreso); con Mayús cambian de sección como antes
  local function VerSeccion(delta)
    if GL.VistaPrevia and not (IsShiftKeyDown and IsShiftKeyDown()) then GL.VistaPrevia(select(2, GL.TramoActual()) + delta) else CambiarSeccion(delta) end
  end
  local secSig = CrearBoton(p, ">", function() VerSeccion(1) end)
  secSig:SetWidth(26)
  secSig:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -4)
  Ayuda(secSig, GL.L"Sección siguiente", GL.L"Clic: verla sin mover tu progreso. Mayús+clic: ir a ella.")
  local secAnt = CrearBoton(p, "<", function() VerSeccion(-1) end)
  secAnt:SetWidth(26)
  secAnt:SetPoint("RIGHT", secSig, "LEFT", -4, 0)
  Ayuda(secAnt, GL.L"Sección anterior", GL.L"Clic: verla sin mover tu progreso. Mayús+clic: ir a ella.")

  ui.progreso = CrearBarra(p, 0.30, 0.72, 0.92)
  ui.progreso:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -36)   -- 10.0.1: -40 -> -36
  ui.progreso:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -36)

  -- 9.7.9.7 (Quini): esta fila se ve siempre, también con la Guía clara (antes iban abajo y con muchas misiones no se
  -- veían). «Saltar paso» pasa a ser Siguiente y «¿Atascado? Comprobar paso» es el botón «?».
  ui.nav[1] = CrearBoton(p, GL.L"< Atrás", Anterior, nil, 22)   -- 10.0.1: 24 -> 22 de alto y 4 px más arriba
  ui.nav[2] = CrearBoton(p, GL.L"Mi nivel", IrAMiNivel, nil, 22)
  ui.nav[3] = CrearBoton(p, GL.L"Siguiente >", Siguiente, nil, 22, "accion")
  ui.nav[4] = CrearBoton(p, "?", function() if GL.comandos and GL.comandos["comprobar"] then GL.comandos["comprobar"]() end end, nil, 22)
  Encadenar(ui.nav, p, 0, -55)
  Ayuda(ui.nav[1], GL.L"Atrás", GL.L"Vuelve al paso anterior.")
  Ayuda(ui.nav[2], GL.L"Mi nivel", GL.L"Si te pierdes: la guía vuelve a la sección de tu nivel y al primer paso que te falta.")
  Ayuda(ui.nav[3], GL.L"Siguiente", GL.L"Pasa al paso siguiente aunque este no esté hecho.")
  Ayuda(ui.nav[4], GL.L"¿Atascado? Comprobar paso", GL.L"Comprueba qué misiones están en el diario y cuáles están entregadas; no altera tu progreso.")

  ui.caja = CreateFrame("Frame", nil, p, PLANTILLA)
  ui.caja:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -Y_CAJA)
  ui.caja:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -Y_CAJA)
  ui.caja:SetHeight(80)
  Caja(ui.caja, COLOR.caja, COLOR.cajaBorde)
  -- raya de color a la izquierda: dorada en curso, verde hecha, gris sin misiones
  ui.caja.raya = ui.caja:CreateTexture(nil, "ARTWORK")
  ui.caja.raya:SetWidth(3)
  ui.caja.raya:SetPoint("TOPLEFT", ui.caja, "TOPLEFT", 0, 0)
  ui.caja.raya:SetPoint("BOTTOMLEFT", ui.caja, "BOTTOMLEFT", 0, 0)
  ui.caja.raya:SetColorTexture(Color(COLOR.acento))
  ui.pasoNum = Texto(ui.caja, "GameFontNormalSmall")
  ui.pasoNum:SetPoint("TOPLEFT", ui.caja, "TOPLEFT", 14, -8)
  ui.pasoEstado = Texto(ui.caja, "GameFontNormalSmall", "RIGHT")
  ui.pasoEstado:SetPoint("TOPRIGHT", ui.caja, "TOPRIGHT", -10, -8)
  ui.pasoTexto = Texto(ui.caja, "GameFontHighlight")
  ui.pasoTexto:SetPoint("TOPLEFT", ui.caja, "TOPLEFT", 14, -26)
  -- 7.4: nota propia del jugador en cada paso
  ui.notaBoton = CrearBoton(ui.caja, GL.L"Nota", function() if GL.EditarNota then GL.EditarNota() end end, nil, 16)
  ui.notaBoton:SetWidth(40)   -- 10.0.1: 44 -> 40
  ui.notaBoton:SetPoint("RIGHT", ui.pasoEstado, "LEFT", -6, 0)
  -- 9.4.2: «En curso» con su ancho (antes «Nota» se le montaba encima) y «Paso n de m · tipo» se corta
  -- antes de los botones Leer y Nota en lugar de pasar por debajo
  ui.pasoEstado:SetWidth(72)
  if ui.pasoEstado.SetWordWrap then ui.pasoEstado:SetWordWrap(false) end
  ui.pasoNum:SetPoint("RIGHT", ui.notaBoton, "LEFT", -48, -4)   -- -4: deja alto de sobra a la línea (10.0.1: -50 -> -48)
  UnaLinea(ui.pasoNum)
  Ayuda(ui.notaBoton, GL.L"Nota", GL.L"Escribe tu propia nota para este paso. Se guarda en este personaje.")
  ui.notaTexto = Texto(ui.caja, "GameFontHighlightSmall")
  ui.notaTexto:Hide()
  ui.cabAvisos = Texto(p, "GameFontHighlightSmall")
  ui.cabAvisos:Hide()
  -- el texto del paso es lo que mas se lee jugando: un poco mas grande y con mas aire entre lineas
  local fuentePaso, _, opcionesPaso = ui.pasoTexto:GetFont()
  ui.fuentePaso, ui.opcionesPaso = fuentePaso, opcionesPaso
  if fuentePaso then ui.pasoTexto:SetFont(fuentePaso, TamTextoPaso(), opcionesPaso) end
  -- destello breve al cambiar de paso
  ui.caja.destello = ui.caja:CreateTexture(nil, "OVERLAY")
  ui.caja.destello:SetAllPoints()
  PorTema(function() ui.caja.destello:SetColorTexture(COLOR.acento[1], COLOR.acento[2], COLOR.acento[3], 0.22) end)
  ui.caja.destello:SetAlpha(0)
  if ui.caja.destello.CreateAnimationGroup then
    local ag = ui.caja.destello:CreateAnimationGroup()
    local entra = ag:CreateAnimation("Alpha")
    entra:SetFromAlpha(0); entra:SetToAlpha(1); entra:SetDuration(0.12); entra:SetOrder(1)
    local sale = ag:CreateAnimation("Alpha")
    sale:SetFromAlpha(1); sale:SetToAlpha(0); sale:SetDuration(0.45); sale:SetOrder(2)
    ag:SetScript("OnFinished", function() ui.caja.destello:SetAlpha(0) end)
    ui.caja.destello.anim = ag
  end
  if ui.pasoTexto.SetSpacing then ui.pasoTexto:SetSpacing(2) end

  for i = 1, MAX_DESTINOS do
    local f = CreateFrame("Button", nil, p)
    f:SetHeight(ALTO_DESTINO)
    f.par = f:CreateTexture(nil, "BACKGROUND")
    f.par:SetAllPoints()
    f.par:SetColorTexture(1, 1, 1, 0.035)
    f.elegido = f:CreateTexture(nil, "BACKGROUND")
    f.elegido:SetAllPoints()
    PorTema(function() f.elegido:SetColorTexture(Color(COLOR.elegido)) end)
    f.raya = f:CreateTexture(nil, "BORDER")
    f.raya:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.raya:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
    f.raya:SetWidth(2)
    PorTema(function() f.raya:SetColorTexture(Color(COLOR.acento)) end)
    local brillo = f:CreateTexture(nil, "HIGHLIGHT")
    brillo:SetAllPoints()
    brillo:SetColorTexture(1, 1, 1, 0.06)
    f.icono = f:CreateTexture(nil, "ARTWORK")
    f.icono:SetWidth(14)
    f.icono:SetHeight(14)
    f.icono:SetPoint("LEFT", f, "LEFT", 6, 0)
    f.coords = Texto(f, "GameFontHighlightSmall", "RIGHT")
    f.coords:SetPoint("RIGHT", f, "RIGHT", -4, 0)
    f.coords:SetWidth(64)   -- columna fija: las coordenadas quedan alineadas
    -- progreso de la mision (3/4) o "lista" para entregar, entre el nombre y las coordenadas
    f.progreso = Texto(f, "GameFontHighlightSmall", "RIGHT")
    f.progreso:SetPoint("RIGHT", f.coords, "LEFT", -8, 0)
    UnaLinea(f.progreso)
    f.texto = Texto(f, "GameFontHighlightSmall")
    f.texto:SetPoint("LEFT", f.icono, "RIGHT", 6, 0)
    f.texto:SetPoint("RIGHT", f.progreso, "LEFT", -6, 0)
    UnaLinea(f.texto)
    f:SetScript("OnClick", function(self)
      -- 6.1: el clic abre (o cierra) los botones Seguir, Posponer e Ignorar debajo del objetivo
      local e = self.entrada
      if not e then return end
      if IsShiftKeyDown and IsShiftKeyDown() and e.d.q and GL.EnlazarMision and GL.EnlazarMision(e.d) then return end   -- 7.2
      local clave = ClaveDestino(e.d)
      ui.sel = (ui.sel ~= clave) and clave or nil
      Refrescar()
    end)
    Ayuda(f)
    ui.destinos[i] = f
  end
  ui.sinDestino = Texto(p, "GameFontHighlightSmall")
  ui.sinDestino:SetText(GRIS .. GL.L"Este paso no tiene destino para la flecha." .. FIN)

  -- 6.2: barra de desvío y aviso de "te has desviado"
  local desvio = CreateFrame("Frame", nil, p, PLANTILLA)
  desvio:SetHeight(24)
  Caja(desvio, { 0.41, 0.80, 0.94, 0.08 }, { 0.41, 0.80, 0.94, 0.5 })
  desvio.boton = CrearBoton(desvio, GL.L"Volver a mi paso", function()
    destinoExtra = nil
    Refrescar()
  end, nil, 18)
  desvio.boton:SetWidth(108)
  desvio.boton:SetPoint("RIGHT", desvio, "RIGHT", -4, 0)
  Ayuda(desvio.boton, GL.L"Volver a mi paso", GL.L"La flecha vuelve al destino de tu paso.")
  desvio.texto = Texto(desvio, "GameFontHighlightSmall")
  desvio.texto:SetPoint("LEFT", desvio, "LEFT", 8, 0)
  desvio.texto:SetPoint("RIGHT", desvio.boton, "LEFT", -6, 0)
  UnaLinea(desvio.texto)
  desvio:Hide()
  ui.desvio = desvio

  local aviso = CreateFrame("Frame", nil, p, PLANTILLA)
  aviso:SetHeight(70)
  PorTema(function() Caja(aviso, { COLOR.acento[1], COLOR.acento[2], COLOR.acento[3], 0.08 }, { COLOR.acento[1], COLOR.acento[2], COLOR.acento[3], 0.55 }) end)
  aviso.texto = Texto(aviso, "GameFontHighlightSmall")
  aviso.texto:SetPoint("TOPLEFT", aviso, "TOPLEFT", 9, -7)
  if aviso.texto.SetSpacing then aviso.texto:SetSpacing(2) end
  local avisoBotones = {}
  avisoBotones[1] = CrearBoton(aviso, GL.L"Retomar ahí", function()
    local r = aviso.retomar
    local db = GuiaAventureroDB
    local c = aviso.contextoR14
    if not r or not c or c.ruta~=RUTA or c.s~=db.seccion or c.p~=db.paso or c.i~=db.destino
        or not GL.TransitoLibreR14() or GL.MapaUnidadR14()~=c.mapa or GL.ZonaTextoR14(GetZoneText)~=c.zona
        or DestinoHecho(r.d)~=false then
      aviso.retomar, aviso.contextoR14 = nil, nil
      Refrescar()
      return
    end
    db.seccion, db.paso, db.destino = r.s, r.p, r.i
    db.destinoR36=nil
    destinoExtra = nil
    GL.BloqueoPasoR09(false)
    Refrescar()
  end, nil, 20, "accion")
  Ayuda(avisoBotones[1], GL.L"Retomar ahí", GL.L"La guía salta a ese paso, que está en la zona donde estás.")
  avisoBotones[2] = CrearBoton(aviso, GL.L"Seguir con mi paso", function()
    ui.zonaDescartada = GL.ZonaTextoR14(GetZoneText)
    Refrescar()
  end, nil, 20)
  Ayuda(avisoBotones[2], GL.L"Seguir con mi paso", GL.L"No vuelve a avisar mientras sigas en esta zona.")
  avisoBotones[1]:SetPoint("BOTTOMLEFT", aviso, "BOTTOMLEFT", 8, 7)
  avisoBotones[2]:SetPoint("LEFT", avisoBotones[1], "RIGHT", 4, 0)
  aviso:SetScript("OnSizeChanged", function(self)
    local w = math.floor(((self:GetWidth() or 300) - 20) / 2)
    avisoBotones[1]:SetWidth(w); avisoBotones[2]:SetWidth(w)
  end)
  avisoBotones[1]:SetWidth(150); avisoBotones[2]:SetWidth(150)
  aviso.btnRetomar = avisoBotones[1]   -- 9.6: sin paso que retomar (otro continente) solo queda «Seguir con mi paso»
  aviso:Hide()
  ui.aviso = aviso

  -- 6.3: tarjeta de preparación antes de dejar la zona
  local prep = CreateFrame("Frame", nil, p, PLANTILLA)
  Caja(prep, { 0.25, 0.85, 0.35, 0.07 }, { 0.25, 0.85, 0.35, 0.5 })
  prep.titulo = Texto(prep, "GameFontNormalSmall")
  prep.titulo:SetPoint("TOPLEFT", prep, "TOPLEFT", 9, -7)
  prep.sig = Texto(prep, "GameFontHighlightSmall", "RIGHT")
  prep.sig:SetPoint("TOPRIGHT", prep, "TOPRIGHT", -9, -7)
  prep.lineas = {}
  for i = 1, 8 do
    local l = {}
    l.texto = Texto(prep, "GameFontHighlightSmall")
    l.boton = CrearBoton(prep, GL.L"Seguir", function(self)
      local b = prep.lineas[i].boton
      if b.destino and GL.SeguirDesvio then GL.SeguirDesvio(b.destino) end
    end, nil, 18)
    l.boton:SetWidth(56)
    Ayuda(l.boton, GL.L"Seguir", GL.L"La flecha va ahí como desvío, sin cambiar tu paso.")
    prep.lineas[i] = l
  end
  prep.entendido = CrearBoton(prep, GL.L"Entendido", function()
    local _, pa = PasoActual()
    ui.prepDescartada = (pa and pa.wp and pa.wp[1] and pa.wp[1].z) or ui.prepDescartada
    ui.prepForzada = nil
    Refrescar()
  end, nil, 18)
  GL.CerrarPreparacion103 = function() prep.entendido:Click() end
  prep.entendido:SetWidth(80)
  prep.entendido:SetPoint("BOTTOMRIGHT", prep, "BOTTOMRIGHT", -8, 6)
  Ayuda(prep.entendido, GL.L"Entendido", GL.L"Cierra este aviso hasta que vayas a dejar otra zona.")
  prep:Hide()
  ui.prep = prep

  -- 6.1: títulos de los grupos de objetivos y botones del objetivo pulsado
  ui.grupos = {}
  for g = 1, 3 do
    ui.grupos[g] = Texto(p, "GameFontHighlightSmall")
    ui.grupos[g]:Hide()
  end
  local acc = CreateFrame("Frame", nil, p)
  acc:SetHeight(18)
  acc:SetWidth(240)
  acc:Hide()
  ui.acciones = acc
  local function Hecho()
    ui.sel = nil
    Refrescar()
    ProgramarSync()
  end
  acc.seguir = CrearBoton(acc, GL.L"Seguir", function()
    local e = acc.entrada
    if not e then return end
    if e.i then
      Marcar("pospuestos", e.d, false)
      GuiaAventureroDB.destino = e.i
      GuiaAventureroDB.destinoR36=nil
      destinoExtra = nil
    else
      destinoExtra = e.d          -- Cerca de ti: la flecha va ahí sin cambiar de paso
    end
    ui.sel = nil
    Refrescar()
  end, nil, 18, "accion")
  acc.seguir:SetWidth(62)
  acc.seguir:SetPoint("LEFT", acc, "LEFT", 0, 0)
  Ayuda(acc.seguir, GL.L"Seguir", GL.L"La flecha te lleva a este objetivo.")
  acc.posponer = CrearBoton(acc, GL.L"Posponer", function()
    local e = acc.entrada
    if not e or not e.i then return end
    Marcar("pospuestos", e.d, true)
    Hecho()
  end, nil, 18)
  acc.posponer:SetWidth(70)
  acc.posponer:SetPoint("LEFT", acc.seguir, "RIGHT", 4, 0)
  Ayuda(acc.posponer, GL.L"Posponer", GL.L"Lo deja para el final del paso: la flecha va antes a lo demás.")
  acc.ignorar = CrearBoton(acc, GL.L"Ignorar", function()
    local e = acc.entrada
    if not e then return end
    if Marcado("ignorados", e.d) then
      Marcar("ignorados", e.d, false)
    else
      Marcar("ignorados", e.d, true)
      Marcar("pospuestos", e.d, false)
      if destinoExtra == e.d then destinoExtra = nil end
      Mensaje(GL.L"objetivo ignorado: cuenta como hecho en este personaje. /ga ignorados lo deshace.")
    end
    Hecho()
  end, nil, 18)
  acc.ignorar:SetWidth(74)
  Ayuda(acc.ignorar, GL.L"Ignorar", GL.L"Lo da por hecho en este personaje. /ga ignorados los recupera todos.")

  ui.materialesRutaBoton = CrearBoton(p, "", function()
    ui.materialesRutaAbiertos = not ui.materialesRutaAbiertos
    Refrescar()
  end, nil, 22)
  ui.materialesRutaBoton:Hide()

  ui.info[1] = CrearBoton(p, GL.L"+  Consejos de la sección", function()
    GuiaAventureroDB.consejosAbiertos = not GuiaAventureroDB.consejosAbiertos
    Refrescar()
  end, nil, 20)
  Ayuda(ui.info[1], GL.L"Consejos de la sección", GL.L"Hechizos que entrenar, equipo y profesiones para esta parte de la ruta. Clic para abrir o cerrar.")
  ui.infoTexto = Texto(p, "GameFontHighlightSmall")
end

-- Pie de una lista con paginas: texto y botones < Página, Mi nivel, Página >.
local function CrearPie(p, botones, pagina, irANivel, rueda)
  botones[1] = CrearBoton(p, GL.L"< Página", function() pagina(-1) end)
  botones[2] = CrearBoton(p, GL.L"Mi nivel", function() irANivel(); Refrescar() end)
  botones[3] = CrearBoton(p, GL.L"Página >", function() pagina(1) end)
  botones[1]:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 0, 0)
  botones[2]:SetPoint("LEFT", botones[1], "RIGHT", 6, 0)
  botones[3]:SetPoint("LEFT", botones[2], "RIGHT", 6, 0)
  -- 9.4.2: la lista se mueve con la rueda del ratón; de los botones solo queda «Mi nivel»
  if rueda then
    botones[1]:Hide(); botones[3]:Hide()
    botones[2]:ClearAllPoints()
    botones[2]:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 0, 0)
    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel", function(_, delta) rueda(delta) end)
  end
  local t = Texto(p, "GameFontHighlightSmall")
  t:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 2, 28)
  return t
end

local function CrearFilas(p, filas, lado)
  for i = 1, MAX_FILAS do
    local f = CreateFrame("Frame", nil, p)
    f:SetHeight(lado + 4)
    if i > 1 then
      f:SetPoint("TOPLEFT", filas[i - 1], "BOTTOMLEFT", 0, -HUECO)
      f:SetPoint("TOPRIGHT", filas[i - 1], "BOTTOMRIGHT", 0, -HUECO)
    end
    -- filas alternas con un tono muy suave
    f.zebra = f:CreateTexture(nil, "BACKGROUND")
    f.zebra:SetAllPoints()
    f.zebra:SetColorTexture(1, 1, 1, 0.03)
    if i % 2 == 1 then f.zebra:Hide() end
    f.fondo = f:CreateTexture(nil, "BACKGROUND")
    f.fondo:SetAllPoints()
    f.fondo:SetColorTexture(Color(COLOR.actual))
    -- raya verde a la izquierda de la fila que toca ahora
    f.raya = f:CreateTexture(nil, "BORDER")
    f.raya:SetWidth(3)
    f.raya:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.raya:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
    f.raya:SetColorTexture(Color(COLOR.verde))
    f.raya:Hide()
    f.marco = CrearMarcoIcono(f, lado)
    f.marco:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -2)
    filas[i] = f
  end
end

local function CrearPanelTalentos()
  local p = NuevoPanel()
  p:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -(ARRIBA + ALTO_SUB))   -- debajo de las subpestañas
  ui.panelTal = p

  -- puntos por rama (solo las ramas que usa el plan o que tienen plan de especialización, 9.7.7.1)
  local ramas = RUTA.ramas or {}
  local conPlan = {}
  for _, e in ipairs((GL.ESPECIALIZACIONES or {})[select(2, UnitClass("player")) or ""] or {}) do
    if e.plan then conPlan[GL.L(e.rama)] = true end
  end
  for i = 1, #ramas do
    local r = ramas[i]
    if PuntosRama(r.nombre, 60) > 0 or conPlan[r.nombre] then
      local chip = CreateFrame("Frame", nil, p, PLANTILLA)
      chip:SetHeight(30)
      Caja(chip, COLOR.caja, COLOR.cajaBorde)
      chip.icono = chip:CreateTexture(nil, "ARTWORK")
      chip.icono:SetWidth(22)
      chip.icono:SetHeight(22)
      chip.icono:SetPoint("LEFT", chip, "LEFT", 4, 0)
      PonerIcono(chip.icono, r.icono)
      chip.texto = Texto(chip, "GameFontHighlightSmall")
      chip.texto:SetPoint("LEFT", chip.icono, "RIGHT", 6, 0)
      chip.texto:SetPoint("RIGHT", chip, "RIGHT", -4, 0)   -- 9.5: nombre arriba y puntos debajo, para que no se corten
      if chip.texto.SetSpacing then chip.texto:SetSpacing(1) end
      chip.rama = r
      table.insert(ui.ramas, chip)
    end
  end
  Encadenar(ui.ramas, p, 0, 0)
  -- botón para gastar ya los puntos libres siguiendo el plan (lo hace Talentos.lua)
  ui.ponerTal = CrearBoton(p, GL.L"Poner talentos", function() if GL.PonerTalentos then GL.PonerTalentos(true) end end, nil, 30, "accion")
  ui.ponerTal:SetWidth(ANCHO_PONER_TAL)
  ui.ponerTal:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, 0)
  Ayuda(ui.ponerTal, GL.L"Poner talentos", GL.L"Gasta los puntos de talento que tengas libres siguiendo el plan de la guía. " ..
    GL.L"Con la opción automática se hace solo al subir de nivel.")
  ui.talResumen = Texto(p, "GameFontHighlightSmall")
  ui.talResumen:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -36)

  CrearFilas(p, ui.filasTal, 34)
  for i = 1, MAX_FILAS do
    local f = ui.filasTal[i]
    -- puntos sobre el icono, como en la ventana de talentos del juego
    local insignia = CreateFrame("Frame", nil, f.marco)
    insignia:SetAllPoints(f.marco)
    -- 9.5: cifras con la fuente de números del juego (con contorno), en una placa oscura con borde que sobresale
    -- un poco por la esquina, para que se lean sobre los iconos claros
    f.puntos = insignia:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    if NumberFontNormal then pcall(f.puntos.SetFontObject, f.puntos, NumberFontNormal) end
    f.puntos:SetPoint("BOTTOMRIGHT", f.marco, "BOTTOMRIGHT", 3, -2)
    local bordePuntos = insignia:CreateTexture(nil, "BACKGROUND")
    bordePuntos:SetPoint("TOPLEFT", f.puntos, "TOPLEFT", -3, 2)
    bordePuntos:SetPoint("BOTTOMRIGHT", f.puntos, "BOTTOMRIGHT", 3, -2)
    bordePuntos:SetColorTexture(0.45, 0.45, 0.5, 0.9)
    local fondoPuntos = insignia:CreateTexture(nil, "BORDER")
    fondoPuntos:SetPoint("TOPLEFT", bordePuntos, "TOPLEFT", 1, -1)
    fondoPuntos:SetPoint("BOTTOMRIGHT", bordePuntos, "BOTTOMRIGHT", -1, 1)
    fondoPuntos:SetColorTexture(0, 0, 0, 0.92)
    f.nivel = Texto(f, "GameFontHighlightSmall", "RIGHT")
    f.nivel:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)
    f.titulo = Texto(f, "GameFontNormal")
    f.titulo:SetPoint("TOPLEFT", f, "TOPLEFT", 44, -3)
    f.nota = Texto(f, "GameFontHighlightSmall")
    f.nota:SetPoint("TOPLEFT", f.titulo, "BOTTOMLEFT", 0, -2)
  end
  ui.talPagina = CrearPie(p, ui.pagTal, PaginaTal, TalentosDeMiNivel, RuedaTal)
end

-- 9.5: profesiones secundarias, como las agrupa el juego
-- (en GL y no en locales: GuiaAventurero.lua está en el tope de 200 locales)
GL.OFI = { secundaria = { [129] = true, [185] = true, [356] = true, [40] = true }, fila = 30, titulo = 78 }

-- 9.5: botones de las profesiones que has aprendido; se rehacen cuando aprendes o olvidas una
GL.OFI.botones = function(p)
  for _, b in ipairs(ui.oficios) do b:Hide() end
  ui.oficios, ui.ofiPri, ui.ofiSec = {}, {}, {}
  for i = 1, #RUTA.profesiones do
    local indice = i
    local prof = RUTA.profesiones[i]
    if not prof.vacia then
      -- corto: nombre para el botón cuando el entero no cabe (el entero sale al elegirla)
      local b = CrearBoton(p, prof.corto and GL.L(prof.corto) or prof.nombre, function()
        GuiaAventureroDB.profesion = indice
        GuiaAventureroDB.profesionSkill = prof.skill
        ProfesionDeMiNivel()
        Refrescar()
      end, prof.icono, 26)
      ui.oficios[i] = b
      if not b:GetScript("OnEnter") then Ayuda(b, prof.nombre or "", nil) end   -- 9.7.9.1: nombre entero si se corta
      table.insert(GL.OFI.secundaria[prof.skill] and ui.ofiSec or ui.ofiPri, b)
    end
  end
  Mostrar(ui.ofiNingunaPri, #ui.ofiPri == 0)
  Mostrar(ui.ofiNingunaSec, #ui.ofiSec == 0)
  Encadenar(ui.ofiPri, p, GL.OFI.titulo, 0)
  Encadenar(ui.ofiSec, p, GL.OFI.titulo, -GL.OFI.fila)
end

local function CrearPanelOficios()
  local p = NuevoPanel()
  ui.panelOfi = p

  -- 9.5: como en el juego, dos filas: principales y secundarias (Primeros auxilios, Cocina y Pesca)
  ui.ofiTitPri = Texto(p, "GameFontNormalSmall")
  ui.ofiTitPri:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -7)
  ui.ofiTitPri:SetText(GL.L"Principales")
  ui.ofiTitSec = Texto(p, "GameFontNormalSmall")
  ui.ofiTitSec:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -7 - GL.OFI.fila)
  ui.ofiTitSec:SetText(GL.L"Secundarias")
  ui.ofiNingunaPri = Texto(p, "GameFontHighlightSmall")
  ui.ofiNingunaPri:SetPoint("TOPLEFT", p, "TOPLEFT", GL.OFI.titulo, -7)
  ui.ofiNingunaPri:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -7)
  ui.ofiNingunaPri:SetText(GRIS .. GL.L"Ninguna aprendida." .. FIN)
  ui.ofiNingunaSec = Texto(p, "GameFontHighlightSmall")
  ui.ofiNingunaSec:SetPoint("TOPLEFT", p, "TOPLEFT", GL.OFI.titulo, -7 - GL.OFI.fila)
  ui.ofiNingunaSec:SetText(GRIS .. GL.L"Ninguna aprendida." .. FIN)
  GL.OFI.botones(p)

  ui.ofiMarco = CrearMarcoIcono(p, 38)
  ui.ofiMarco:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -34 - GL.OFI.fila)
  ui.ofiNombre = Texto(p, "GameFontNormalLarge")
  ui.ofiNombre:SetPoint("TOPLEFT", p, "TOPLEFT", 46, -35 - GL.OFI.fila)
  ui.ofiNombre:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -35 - GL.OFI.fila); UnaLinea(ui.ofiNombre)   -- 7.6.1: dentro del marco
  ui.ofiBarra = CrearBarra(p, COLOR.acento[1], COLOR.acento[2], COLOR.acento[3])
  PorTema(function() ui.ofiBarra:SetStatusBarColor(COLOR.acento[1], COLOR.acento[2], COLOR.acento[3], 0.95) end)
  ui.ofiBarra:SetPoint("TOPLEFT", p, "TOPLEFT", 46, -57 - GL.OFI.fila)
  ui.ofiBarra:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -57 - GL.OFI.fila)
  ui.ofiIntro = Texto(p, "GameFontHighlightSmall")
  ui.ofiIntro:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -80 - GL.OFI.fila)

  CrearFilas(p, ui.filasOfi, 22)
  for i = 1, MAX_FILAS do
    local f = ui.filasOfi[i]
    f.texto = Texto(f, "GameFontHighlightSmall")
    f.texto:SetPoint("TOPLEFT", f, "TOPLEFT", 32, -4)
  end
  ui.ofiPagina = CrearPie(p, ui.pagOfi, PaginaOfi, ProfesionDeMiNivel, RuedaOfi)
end

-- Reparte el ancho de las filas de botones; se llama al crear la ventana y al redimensionarla.
-- Con la ventana estrecha, las pestañas quitan el icono para que quepa el nombre entero; los botones de las
-- profesiones, también cuando son muchos (el pícaro tiene cinco).
local function IconosSegunAncho(botones, minimo)
  for i = 1, #botones do
    local b = botones[i]
    if b.icono then
      local cabe = (b:GetWidth() or 0) >= minimo
      Mostrar(b.icono, cabe)
      if cabe then b.texto:SetPoint("LEFT", b.icono, "RIGHT", 2, 0)
      else b.texto:SetPoint("LEFT", b, "LEFT", 4, 0) end
    end
  end
end

-- 10.1.0 Alpha 17: reparte los botones de arriba de la barra lateral (modos, raya y los de debajo de la raya)
-- en el alto de la ventana, entre GL.LAT_PASO y GL.LAT_PASO_MAX, sin pasar del botón Buscar (anclado abajo).
-- Grupo cuenta siempre, aunque esté oculto, para que los demás no se muevan al entrar o salir de un grupo.
function GL.RepartirLateral()
  local ui, f = GL.ui, GL.frame
  if not (ui and f and ui.modos and ui.lado) then return end
  local alto = f.GetHeight and f:GetHeight()
  if type(alto) ~= "number" or alto ~= alto or alto <= 0 then return end
  local botones, nModos = {}, #ui.modos
  for i = 1, nModos do botones[#botones + 1] = ui.modos[i] end
  for i = 1, #ui.lado do local b = ui.lado[i]; if b and b.clave ~= "buscar" then botones[#botones + 1] = b end end
  local n = #botones
  if n < 2 then return end
  local Y0, SEP = 40, 8
  local abajo = 6 + 2 * GL.LAT_PASO + GL.LAT_ALTO + 10   -- encima de Buscar, que va sobre tamaño y opciones
  local paso = (alto - abajo - Y0 - SEP - GL.LAT_ALTO) / (n - 1)
  -- 10.2.4: con dos botones más, en la ventana más baja se juntan un poco y se encogen lo justo para no pisarse
  paso = math.floor(math.max(GL.LAT_PASO_MIN, math.min(GL.LAT_PASO_MAX, paso)))
  local altoB = math.min(GL.LAT_ALTO, paso - 1)
  -- con los botones separados, el primero también se aparta un poco del retrato de arriba
  local y = -Y0 - (paso >= 34 and 4 or 0)
  for i = 1, n do
    local b = botones[i]
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", f, "TOPLEFT", GL.LAT_X, y); b:SetHeight(altoB)
    if i == nModos then
      local hueco = paso + SEP - altoB
      if ui.separadorLateral then
        ui.separadorLateral:ClearAllPoints()
        ui.separadorLateral:SetPoint("TOPLEFT", f, "TOPLEFT", (GL.RAIL - 24) / 2, y - altoB - math.floor(hueco / 2))
      end
      y = y - paso - SEP
    else
      y = y - paso
    end
  end
  ui.yLateral = y
  GL.pasoLateral = paso   -- para las pruebas
end

local function Disponer()
  if not frame then return end
  local ancho = AnchoContenido()
  -- 9.7.9.7: Atrás, Mi nivel y Siguiente se reparten el ancho; «?» es estrecho
  Repartir({ ui.nav[1], ui.nav[2], ui.nav[3] }, ancho - 26 - 6)
  if ui.nav[4] then ui.nav[4]:SetWidth(26) end
  Repartir(ui.info, ancho)
  Repartir(ui.ramas, ancho - (ui.ponerTal and (ANCHO_PONER_TAL + 6) or 0))
  -- 9.5: cada fila (principales y secundarias) se reparte el ancho que queda tras su título
  Repartir(ui.ofiPri or ui.oficios, ancho - GL.OFI.titulo, true)   -- 10.1.1 (C16 U-01)
  Repartir(ui.ofiSec or {}, ancho - GL.OFI.titulo, true)
  -- 9.7.9.1 (Quini: «falta el icono de las profesiones secundarias»): el icono sale siempre que quepa él con algo de
  -- texto; antes se quitaba por debajo de 100 y en la fila de tres secundarias nunca salía. El nombre largo se corta
  -- y entero va en la ayuda del botón.
  IconosSegunAncho(ui.oficios, 44)
  Repartir(ui.pagTal, ancho)
  Repartir(ui.pagOfi, ancho)
  -- 7.6.1: las subpestañas (Personaje y Opciones) se reparten el ancho, como las pestañas: ya no se salen del marco
  for _, lista in pairs(ui.subs or {}) do
    local n = #lista
    if n > 0 then   -- 9.0: selector segmentado, sin hueco entre opciones
      local w = math.floor((ancho - 6 - (n - 1) * 6) / n)
      for i = 1, n do lista[i]:SetWidth(w) end
    end
  end
end

-- 9.5: rehace la lista de profesiones (las aprendidas) y sus botones; mantiene elegida la que tenías
GL.OFI.reconstruir = function()
  if not (GL.ProfesionesDelPersonaje and RUTA) then return end
  local db = GuiaAventureroDB
  local anterior = RUTA.profesiones[db.profesion]
  local ok, cambia = pcall(GL.ProfesionesDelPersonaje, RUTA)
  if not ok or not cambia then return end
  if ui.panelOfi then GL.OFI.botones(ui.panelOfi) end
  db.profesion = 1
  local skill = GL.EnteroGuardado(db.profesionSkill) or (anterior and anterior.skill)
  for i, prof in ipairs(RUTA.profesiones) do
    if skill and prof.skill == skill then db.profesion = i; break end
  end
  if ui.panelOfi then Disponer() end
  if RUTA.profesiones[db.profesion] ~= anterior then ProfesionDeMiNivel() end
end

-- Coalescer eventos de habilidad/receta y descartar callbacks de una ruta antigua.
GL.OFI.programar = function()
  if not RUTA or not frame or GL.OFI.pendienteRuta == RUTA then return end
  local ruta = RUTA
  GL.OFI.pendienteRuta = ruta
  local function Hacer()
    if GL.OFI.pendienteRuta ~= ruta then return end
    GL.OFI.pendienteRuta = nil
    if RUTA ~= ruta or not frame then return end
    GL.OFI.reconstruir()
    local db = GuiaAventureroDB
    if frame:IsShown() and db and (db.modo == "oficios" or db.modo == "biblioteca") then ProgramarRefresco() end
  end
  if C_Timer and C_Timer.After then C_Timer.After(0.1,Hacer) else Hacer() end
end

local function GuardarPosicion()
  local p, _, rp, x, y = frame:GetPoint()
  GuiaAventureroDB.pos = { p, rp, x, y }
end

local function GuardarTamano()
  GuiaAventureroDB.tam = { math.floor(frame:GetWidth() + 0.5), math.floor(frame:GetHeight() + 0.5) }
end

local function Limitar(v, minimo, maximo)
  if v < minimo then return minimo end
  if v > maximo then return maximo end
  return v
end

-- Escala efectiva de ventanas hijas de UIParent: respetar el ajuste guardado,
-- reduciéndolo temporalmente solo si la ventana no cabe en la pantalla.
function GL.EscalaVisibleR10(f, preferida)
  local function positivo(v) return type(v) == "number" and v > 0 and v < math.huge end
  if not f or not f.SetScale then return end
  local escala = positivo(preferida) and preferida or 1
  if UIParent and UIParent.GetWidth and UIParent.GetHeight and f.GetWidth and f.GetHeight then
    local w, h, fw, fh = UIParent:GetWidth(), UIParent:GetHeight(), f:GetWidth(), f:GetHeight()
    if positivo(w) and positivo(h) and positivo(fw) and positivo(fh) then
      escala = math.min(escala, w / fw, h / fh)
    end
  end
  if positivo(escala) and (not f.GetScale or f:GetScale() ~= escala) then f:SetScale(escala) end
  return escala
end

function CrearVentana()
  local db = GuiaAventureroDB
  frame = CreateFrame("Frame", "GuiaAventureroFrame", UIParent, PLANTILLA)
  -- 10.0.1: una sola vez, el tamaño guardado se reduce en la misma proporción que el de serie
  if not db.tam1001 then
    if type(db.tam) == "table" and tonumber(db.tam[1]) and tonumber(db.tam[2]) then
      db.tam = { math.floor(tonumber(db.tam[1]) * ANCHO / ANCHO_ANTES + 0.5), math.floor(tonumber(db.tam[2]) * ALTO / ALTO_ANTES + 0.5) }
    end
    db.tam1001 = true
  end
  local tam = db.tam or {}
  frame:SetWidth(Limitar(tonumber(tam[1]) or ANCHO, MIN_ANCHO, MAX_ANCHO))
  frame:SetHeight(Limitar(tonumber(tam[2]) or ALTO, MIN_ALTO, MAX_ALTO))
  frame:SetFrameStrata("MEDIUM")
  frame:SetToplevel(true)
  Caja(frame, COLOR.fondo, COLOR.borde)
  table.insert(alCambiarTema, function()   -- 7.1: el tema Pergamino cambia el fondo y el borde
    Caja(frame, COLOR.fondo, COLOR.borde)
    if GL.AplicarAjustes then GL.AplicarAjustes() end
  end)
  Sombra(frame)
  frame:SetMovable(true)
  frame:SetResizable(true)
  if frame.SetResizeBounds then
    frame:SetResizeBounds(MIN_ANCHO, MIN_ALTO, MAX_ANCHO, MAX_ALTO)
  elseif frame.SetMinResize then
    frame:SetMinResize(MIN_ANCHO, MIN_ALTO)
    frame:SetMaxResize(MAX_ANCHO, MAX_ALTO)
  end
  frame:EnableMouse(true)
  frame:SetClampedToScreen(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", function(self)
    if not GuiaAventureroDB.bloqueada then self:StartMoving() end
  end)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    GuardarPosicion()
  end)
  if db.pos then
    frame:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
  end

  -- 9.0: estilo moderno. A la izquierda, la barra lateral de iconos (retrato, secciones y, abajo, tamaño y opciones);
  -- arriba a la derecha, la barra de XP (Interfaz.lua) con la flecha y cerrar a su lado.
  local rail = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
  rail:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
  rail:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
  rail:SetWidth(GL.RAIL - 1)
  rail:SetColorTexture(Color(COLOR.rail))
  local railLinea = frame:CreateTexture(nil, "BORDER")
  railLinea:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.RAIL, -1)
  railLinea:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", GL.RAIL, 1)
  railLinea:SetWidth(1)
  railLinea:SetColorTexture(1, 1, 1, 0.06)
  ui.rail = rail
  ui.icono = CrearMarcoIcono(frame, 28)   -- 10.0.1: 34 -> 28
  ui.icono:SetPoint("TOPLEFT", frame, "TOPLEFT", (GL.RAIL - 28) / 2, -7)
  PorTema(function() Caja(ui.icono, COLOR.icono, COLOR.acento) end)
  PonerIcono(ui.icono.icono, RUTA.icono)
  ui.icono.nivel = ui.icono:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  ui.icono.nivel:SetPoint("BOTTOMRIGHT", ui.icono, "BOTTOMRIGHT", 6, -5)
  ui.icono.nivel:SetShadowOffset(1, -1)
  ui.icono.nivel:SetShadowColor(0, 0, 0, 1)
  ui.icono:EnableMouse(true)
  ui.icono:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(GL.L"Guía del Aventurero", 1, 0.82, 0)
    local okT, t = pcall(GL.TextoCabecera)
    if okT and t then GameTooltip:AddLine(t, 1, 1, 1, true) end
    GameTooltip:AddLine(AUTOR, 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  ui.icono:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  -- el título y el subtítulo de antes siguen existiendo (otros archivos los leen), pero ya no se ven:
  -- el subtítulo sale en la ayuda del retrato
  local titulo = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  titulo:SetText(BLANCO .. GL.L"Guía del " .. FIN .. AMARILLO .. GL.L"Aventurero" .. FIN)
  titulo:Hide()
  ui.titulo = titulo
  -- 10.2.4 (C6): en la cabecera vacía, el nombre de la sección
  ui.seccion = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  ui.seccion:SetJustifyH("LEFT")
  UnaLinea(ui.seccion)

  local cerrar = CrearBoton(frame, "×", function()
    -- 9.7.9.8: abierta desde la compacta, cerrar vuelve a la compacta
    if GuiaAventureroDB.volverCompacto and GL.VolverACompacta then GL.VolverACompacta(); return end
    frame:Hide()
    GuiaAventureroDB.oculto = true
  end, nil, 22, "cerrar")
  cerrar:SetWidth(22)
  cerrar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -8)
  if GameFontNormalLarge then
    cerrar.texto:SetFontObject(GameFontNormalLarge)
    cerrar.texto:SetTextColor(cerrar.colTexto[1], cerrar.colTexto[2], cerrar.colTexto[3])
  end
  Ayuda(cerrar, GL.L"Cerrar", GL.L"Oculta la ventana. /ga la vuelve a mostrar.")
  ui.cerrar = cerrar

  ui.botonFlecha = CrearBoton(frame, "", AlternarFlecha, nil, 22)
  ui.botonFlecha:SetWidth(22)
  ui.botonFlecha.marcaTema = true
  ui.botonFlecha:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -34, -8)
  local dibujo = ui.botonFlecha:CreateTexture(nil, "ARTWORK")
  dibujo:SetTexture(RUTA_FLECHA)
  dibujo:SetPoint("TOPLEFT", ui.botonFlecha, "TOPLEFT", 2, -2)
  dibujo:SetPoint("BOTTOMRIGHT", ui.botonFlecha, "BOTTOMRIGHT", -2, 2)
  Ayuda(ui.botonFlecha, GL.L"Flecha", GL.L"Muestra u oculta la flecha que te lleva al siguiente destino.")

  -- botón de la barra lateral: solo el icono; el activo lleva fondo del acento y una raya a la izquierda
  local function BotonLateral(clave, nombre, icono, ayuda, funcion)
    local b = CreateFrame("Button", nil, frame)
    b:SetWidth(GL.LAT_ANCHO); b:SetHeight(GL.LAT_ALTO)   -- 10.0.1: 36×32 -> 32×24
    b.fondo = b:CreateTexture(nil, "BACKGROUND", nil, 2)
    b.fondo:SetAllPoints()
    b.fondo:SetColorTexture(0, 0, 0, 0)
    b.raya = b:CreateTexture(nil, "ARTWORK")
    b.raya:SetPoint("TOPLEFT", b, "TOPLEFT", 0, -3)
    b.raya:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 3)
    b.raya:SetWidth(3)
    b.raya:Hide()
    b.icono = b:CreateTexture(nil, "ARTWORK")
    b.icono:SetWidth(GL.LAT_ICONO); b.icono:SetHeight(GL.LAT_ICONO)
    b.icono:SetPoint("CENTER", b, "CENTER", 1, 0)
    PonerIcono(b.icono, icono)
    b.icono:SetAlpha(0.65)
    local brillo = b:CreateTexture(nil, "HIGHLIGHT")
    brillo:SetAllPoints()
    brillo:SetColorTexture(1, 1, 1, 0.06)
    b.texto = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")   -- lo usan las insignias; no se ve
    b.texto:Hide()
    b.clave, b.etiqueta, b.iconoRuta = clave, nombre, icono
    GL.botonesLaterales = GL.botonesLaterales or {}   -- 9.7.9.8: el tutorial los marca todos con su nombre
    table.insert(GL.botonesLaterales, b)
    b:SetScript("OnClick", function(self, ...)
      -- 9.7.9.8: si vienes de la compacta, Guía te devuelve a ella
      if GL.AntesLateral and GL.AntesLateral(self) then return end
      funcion(self, ...)
    end)
    Ayuda(b, nombre, ayuda)
    b.SetActivo = function(self, activo)
      self.esActivo = activo and true or false
      if activo then
        self.fondo:SetColorTexture(COLOR.acento[1], COLOR.acento[2], COLOR.acento[3], 0.16)
        self.raya:SetColorTexture(Color(COLOR.acento)); self.raya:Show()
        self.icono:SetAlpha(1)
      else
        self.fondo:SetColorTexture(0, 0, 0, 0)
        self.raya:Hide()
        self.icono:SetAlpha(0.65)
      end
    end
    return b
  end
  GL.BotonLateral = BotonLateral   -- Interfaz.lua pone con ella Buscar, Grupo, tamaño y opciones

  local primeraRama = RUTA.ramas and RUTA.ramas[1]
  -- 9.4.2: el botón Personaje lleva el icono de la clase, no el de una rama (un paladín de Reprensión veía el de Sagrado)
  local claseJ = UnitClass and select(2, UnitClass("player"))
  local ICONO_CLASE = type(claseJ) == "string" and ("Interface\\Icons\\ClassIcon_" .. claseJ:sub(1, 1) .. claseJ:sub(2):lower()) or nil
  local ICONO_HECHIZOS = "Interface\\Icons\\INV_Misc_Book_09"
  local equipo = GL.CrearLateralEquipo103()
  local modos = {
    { "guia", GL.L"Guía", ICONO_LUGAR, GL.L"El paso actual de tu ruta y lo que viene." },
    { "personaje", GL.L"Personaje", ICONO_CLASE or (primeraRama and primeraRama.icono) or "Interface\\Icons\\INV_Misc_Head_Gnome_01", GL.ingles and "Talents, spells and class." or "Talentos, hechizos y clase." },
    equipo[1], equipo[2],
    { "oficios", GL.L"Profesiones", RUTA.profesiones[1] and RUTA.profesiones[1].icono, GL.L"Lo que toca fabricar ahora y los materiales." },
    { "exploracion", GL.L"Exploración", "Interface\\Icons\\INV_Misc_Spyglass_03", GL.L"Cerca de ti, misiones de la zona y tu viaje." },   -- el panel lo hace Exploracion.lua
  }
  local y = -40   -- 10.0.1: -54 -> -40
  for i = 1, #modos do
    local clave = modos[i][1]
    local b = BotonLateral(clave, modos[i][2], modos[i][3], modos[i][4], function() AbrirModo(clave) end)
    -- si el cliente no trae ClassIcon_*, el círculo de la clase de la pantalla de personajes
    if clave == "personaje" and ICONO_CLASE and b.icono.GetTexture and not b.icono:GetTexture() and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[claseJ] then
      b.icono:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
      b.icono:SetTexCoord(unpack(CLASS_ICON_TCOORDS[claseJ]))
    end
    b:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.LAT_X, y)
    ui.modos[i] = b
    y = y - GL.LAT_PASO
  end
  local sep = frame:CreateTexture(nil, "ARTWORK")
  sep:SetHeight(1); sep:SetWidth(24)
  sep:SetPoint("TOPLEFT", frame, "TOPLEFT", (GL.RAIL - 24) / 2, y - 2)
  sep:SetColorTexture(1, 1, 1, 0.10)
  ui.separadorLateral = sep
  y = y - 6

  -- subpestañas: selector segmentado (un fondo oscuro y la opción elegida más clara)
  local subs = {
    personaje = { { "talentos", GL.L"Talentos" }, { "hechizos", GL.L"Hechizos" }, { "clase", GL.L"Clase" } },   -- 9.4: Clase; 9.0: Estadísticas pasa a Cuenta › Hoy › Por nivel
    opciones = { { "opciones", GL.L"Ajustes" }, { "automatismos", GL.L"Automatismos" }, { "novedades", GL.L"Novedades" } },
  }
  ui.fondosSub = {}
  for grupo, lista in pairs(subs) do
    ui.subs[grupo] = {}
    local fondoSub = CreateFrame("Frame", nil, frame, PLANTILLA)
    fondoSub:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -ARRIBA)
    fondoSub:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -MARGEN, -ARRIBA)
    fondoSub:SetHeight(ALTO_SUB - 4)   -- 10.0.1: con ALTO_SUB 26, 22 de alto
    Caja(fondoSub, COLOR.rail, COLOR.rail)
    fondoSub:Hide()
    ui.fondosSub[grupo] = fondoSub
    for i = 1, #lista do
      local clave = lista[i][1]
      local b = CrearBoton(fondoSub, lista[i][2], function() AbrirModo(clave) end, nil, ALTO_SUB - 10, "pestana")
      b.texto:SetJustifyH("CENTER")
      b.clave = clave
      ui.subs[grupo][i] = b
    end
    Encadenar(ui.subs[grupo], fondoSub, 3, -3)
  end

  -- 6.6: lo que antes eran botones fuera de la ventana, ahora en la barra, bajo la raya
  local lado = {
    { GL.L"Mazmorras y bandas", "Interface\\Icons\\INV_Misc_Key_03", "mazmorras", GL.L"Mazmorras de tu nivel (misiones, jefes y botín) y bandas (cómo entrar y equipo antes de banda)." },
    { GL.L"Reputación", "Interface\\Icons\\INV_BannerPVP_02", "reputacion", GL.L"Guías de reputación." },
    { GL.L"Biblioteca", "Interface\\Icons\\INV_Misc_Book_11", "biblioteca", GL.L"Datos del mundo: zonas, facciones, profesiones." },
    { GL.L"Cuenta", "Interface\\Icons\\INV_Misc_GroupNeedMore", "cuenta", GL.L"Hoy, tus personajes y buscar objetos." },   -- 7.4
    { GL.L"Colección", "Interface\\Icons\\Ability_Mount_RidingHorse", "coleccion", GL.L"Monturas, mascotas y juguetes." },   -- 7.5.16
  }
  ui.lado = {}
  for i = 1, #lado do
    local clave = lado[i][3]
    local b = BotonLateral(clave, lado[i][1], lado[i][2], lado[i][4], function()
      if GuiaAventureroDB.modo == clave then AbrirModo(GuiaAventureroDB.modoGuia or "guia") else AbrirModo(clave) end
    end)
    b:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.LAT_X, y)
    ui.lado[i] = b
    y = y - GL.LAT_PASO
  end
  ui.yLateral = y   -- Interfaz.lua sigue poniendo iconos desde aquí

  CrearPanelGuia()
  -- R12: mantener los datos de talentos/oficios disponibles sin construir
  -- sus controles hasta que se abran. El ajuste anterior permite precargarlos.
  GL.perezosos = GL.perezosos or {}
  GL.perezosos.talentos = function()
    CrearPanelTalentos()
    ui.panelTal:Hide()
    Disponer()
  end
  GL.perezosos.oficios = function()
    CrearPanelOficios()
    ui.panelOfi:Hide()
    Disponer()
  end
  if db.cargarAlAbrir == false then
    GL.perezosos.talentos()
    GL.perezosos.oficios()
  end

  -- pie: autor abajo a la derecha y esquina para cambiar el tamaño
  local autor = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  autor:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -22, 3)   -- 10.0.1: 5 -> 3   -- 9.4.2: más abajo, para no pisar los pies de las listas
  autor:SetJustifyH("RIGHT")
  autor:SetText(GRIS .. AUTOR .. FIN)
  autor:SetAlpha(0.6)   -- 10.2.4: la prueba 03 lo había quitado; Quini lo quiere siempre abajo
  ui.autor = autor

  local agarre = CreateFrame("Button", nil, frame)
  agarre:SetWidth(16)
  agarre:SetHeight(16)
  agarre:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -5, 5)
  -- seis puntitos en triangulo, mas discretos que la textura del chat
  local puntosAgarre = {}
  for fila = 0, 2 do
    for col = 0, 2 - fila do
      local p = agarre:CreateTexture(nil, "ARTWORK")
      p:SetWidth(2)
      p:SetHeight(2)
      p:SetPoint("BOTTOMRIGHT", agarre, "BOTTOMRIGHT", -2 - col * 4, 2 + fila * 4)
      p:SetColorTexture(1, 1, 1, 0.28)
      table.insert(puntosAgarre, p)
    end
  end
  local function TonoAgarre(a, r, g, b)
    for i = 1, #puntosAgarre do puntosAgarre[i]:SetColorTexture(r, g, b, a) end
  end
  -- A12-09: medir desplazamiento desde el punto pulsado, no saltar a la esquina.
  -- El cliente solo cambia tamaño después de superar un pequeño umbral de arrastre.
  local arrastreTamano
  local function FinTamano()
    local a = arrastreTamano
    arrastreTamano = nil
    agarre:SetScript("OnUpdate", nil)
    if a and a.movido then
      GuardarTamano()
      GL.EscalaVisibleR10(frame, GuiaAventureroDB.escala or 1)
      GuardarPosicion()
    end
  end
  local function ActualizarTamano()
    local a = arrastreTamano
    if not a then return end
    if GuiaAventureroDB.bloqueada or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then FinTamano(); return end
    local x, y = GetCursorPosition()
    local dx, dy = (x - a.x) / a.escala, (a.y - y) / a.escala
    if not a.movido then
      if dx * dx + dy * dy < 16 then return end
      a.movido = true
      frame:ClearAllPoints()
      frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", a.izq, a.arriba)
    end
    local w = Limitar(a.w + dx, MIN_ANCHO, MAX_ANCHO)
    local h = Limitar(a.h + dy, MIN_ALTO, MAX_ALTO)
    if frame:GetWidth() ~= w or frame:GetHeight() ~= h then frame:SetSize(w, h) end
  end
  agarre:SetScript("OnMouseDown", function(_, boton)
    if boton ~= "LeftButton" or GuiaAventureroDB.bloqueada then return end
    local x, y = GetCursorPosition()
    local escala, izq, arriba = frame:GetEffectiveScale(), frame:GetLeft(), frame:GetTop()
    if not (escala and escala > 0 and izq and arriba) then return end
    arrastreTamano = { x = x, y = y, escala = escala, izq = izq, arriba = arriba, w = frame:GetWidth(), h = frame:GetHeight() }
    agarre:SetScript("OnUpdate", ActualizarTamano)
  end)
  agarre:SetScript("OnMouseUp", function(_, boton) if boton == "LeftButton" then FinTamano() end end)
  agarre:HookScript("OnHide", FinTamano)
  Ayuda(agarre, GL.L"Tamaño", GL.L"Arrastra para cambiar el tamaño de la ventana.")
  agarre:HookScript("OnEnter", function() TonoAgarre(0.9, COLOR.acento[1], COLOR.acento[2], COLOR.acento[3]) end)
  agarre:HookScript("OnLeave", function() TonoAgarre(0.28, 1, 1, 1) end)

  frame:SetScript("OnSizeChanged", function()
    Disponer()
    pcall(GL.RepartirLateral)
    ProgramarRefresco()
  end)
  -- Al mostrarse se refresca: los altos de los textos solo se conocen con la ventana visible.
  frame:SetScript("OnShow", function() Refrescar() end)
  Disponer()
  if db.oculto then frame:Hide() end
  Refrescar()
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local ESQUEMA, RevisarRuta   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Eventos
------------------------------------------------------------------------
------------------------------------------------------------------------
-- Guardados (6.0.3): GuiaAventureroDB es de cada personaje (SavedVariablesPerCharacter), así que sus preferencias
-- no se mezclan con las de otros. db.esquema dice qué migraciones tiene ya; cada una se hace una sola vez,
-- en orden, y nunca borra datos que no conoce (atascos, posiciones, notas...).
------------------------------------------------------------------------
ESQUEMA = 2
GL.ESQUEMA_GUARDADOS = ESQUEMA
-- Incrementar al cambiar el orden/identidad de pasos (p.ej. las dos rutas generales).
-- No depende de la versión comercial; el respaldo captura los datos antes de migrar.
GL.REVISION_RUTAS_GUARDADOS = 3   -- Alpha 20.1: L45 inserta dos pasos en Alianza (respaldo estructural antes de migrar)
local MIGRACIONES = {
  -- 1 (6.0.2): mantener el comportamiento histórico solo si el guardado antiguo es reconocible.
  function(db, legado)
    if db.automatismos602 == true then return end
    for _, k in ipairs(AUTOMATISMOS) do
      if db[k] == nil then db[k] = legado and k ~= "autoVender" and k ~= "autoReparar" end
    end
  end,
  -- 2 (6.9): vender lo gris requiere activación expresa.
  function(db)
    if db.autoVender == nil then db.autoVender = false end
  end,
}

local function Migrar(db)
  local original = db.esquema
  local desde = tonumber(original)
  local valido = desde and desde == desde and desde >= 0 and desde < math.huge and desde % 1 == 0
  if GL.GuardadosEsquemaPosterior or GL.EsquemaFuturo(db) then return false end
  if not valido then desde = 0 end
  local marca = db.automatismos602
  local marcaValida = marca == nil or type(marca) == "boolean"
  local legado = (original == nil or valido) and marcaValida and marca ~= true
    and type(db.ruta) == "string" and db.ruta ~= ""
  -- Preparar las migraciones sobre una tabla de campos propios; no tocar datos ajenos.
  local cambios = { automatismos602 = marca }
  for _, k in ipairs(AUTOMATISMOS) do cambios[k] = db[k] end
  for i = desde + 1, ESQUEMA do
    local ok, err = pcall(MIGRACIONES[i], cambios, legado)
    if not ok then
      Mensaje(GL.L"no se pudo poner al día lo guardado (paso " .. i .. "): " .. tostring(err))
      return false
    end
  end
  -- Los consumidores antiguos usan ~= false. Un campo ausente no debe activarlos.
  for _, k in ipairs(AUTOMATISMOS) do
    if type(cambios[k]) ~= "boolean" then cambios[k] = false end
  end
  local function archivar(k, v)
    if v == nil then return end
    local t = db.reparacionesR09
    if type(t) ~= "table" then t = { anterior = GL.CopiaDiagnosticoR14(t) }; db.reparacionesR09 = t end
    if t[k] == nil then t[k] = GL.CopiaDiagnosticoR14(v) end
  end
  if original ~= nil and (not valido or type(original) ~= "number") then archivar("esquema", original) end
  if not marcaValida then archivar("automatismos602", marca) end
  for _, k in ipairs(AUTOMATISMOS) do
    if db[k] ~= nil and type(db[k]) ~= "boolean" then archivar(k, db[k]) end
    db[k] = cambios[k]
  end
  db.esquema = ESQUEMA
  db.automatismos602 = nil
  return true
end

-- Revisa los datos de la ruta cargada: destinos sin mapa o sin coordenadas, mapas que el juego no conoce y
-- pasos sin forma de darse por hechos. Lo usa /ga depurar.
function RevisarRuta()
  local r = { pasos = 0, destinos = 0, sinCoord = {}, mapasRaros = {}, sinFin = {} }
  if not RUTA or not RUTA.secciones then return r end
  local mapasVistos = {}
  for s, sec in ipairs(RUTA.secciones) do
    for p, paso in ipairs(sec.pasos or {}) do
      r.pasos = r.pasos + 1
      local donde = s .. "." .. p
      local conMision = false
      for _, wp in ipairs(paso.wp or {}) do
        r.destinos = r.destinos + 1
        if wp.q then conMision = true end
        if not (wp.m and wp.x and wp.y) then
          table.insert(r.sinCoord, donde)
        elseif mapasVistos[wp.m] == nil then
          local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(wp.m)
          mapasVistos[wp.m] = (type(info) == "table") and true or false
          if not mapasVistos[wp.m] then table.insert(r.mapasRaros, wp.m .. " (" .. tostring(wp.z) .. ")") end
        end
      end
      if not conMision and not paso.comprobar and #(paso.wp or {}) > 0 then
        local soloPnj = true
        for _, wp in ipairs(paso.wp) do if not wp.npc then soloPnj = false end end
        if not soloPnj then table.insert(r.sinFin, donde) end
      end
    end
  end
  return r
end

-- R09: reparar solo campos conocidos antes de construir las ventanas o migrar.
-- La primera forma dañada de cada campo queda en el mismo personaje para diagnóstico.
function GL.PrepararGuardadosR09(db)
  local function finito(v)
    return type(v) == "number" and v == v and v > -math.huge and v < math.huge
  end
  if type(db) ~= "table" then
    local anterior = db
    db = {}
    if anterior ~= nil then db.reparacionesR09 = { raiz = GL.CopiaDiagnosticoR14(anterior) } end
  end
  local function reparar(k, nuevo)
    local viejo = db[k]
    if viejo == nil then return end
    local t = db.reparacionesR09
    if type(t) ~= "table" then
      t = { anterior = GL.CopiaDiagnosticoR14(t) }; db.reparacionesR09 = t
    end
    -- R15: conservar diagnósticos independientes y serializables.
    if t[k] == nil then t[k] = GL.CopiaDiagnosticoR14(viejo) end
    db[k] = nuevo
  end
  local puntos = { TOP=true, BOTTOM=true, LEFT=true, RIGHT=true, CENTER=true,
    TOPLEFT=true, TOPRIGHT=true, BOTTOMLEFT=true, BOTTOMRIGHT=true }
  for _, k in ipairs({ "pos", "posFlecha", "posCompacto", "posFranja", "posMazmorra", "posBuffs" }) do
    local v = db[k]
    if v ~= nil and (type(v) ~= "table" or type(v[1]) ~= "string" or not puntos[v[1]]
      or type(v[2]) ~= "string" or not puntos[v[2]] or not finito(v[3]) or not finito(v[4])) then
      reparar(k, nil)
    end
  end
  local tam = db.tam
  if tam ~= nil and (type(tam) ~= "table" or not finito(tonumber(tam[1])) or not finito(tonumber(tam[2]))
    or tonumber(tam[1]) <= 0 or tonumber(tam[2]) <= 0) then reparar("tam", nil) end
  for k, limites in pairs({ escala={0.6,1.5}, escalaFlecha={0.6,2}, tamTexto={0.8,1.5},
      alphaVentana={0.3,1}, opacidad={0.2,1} }) do
    local v = db[k]
    if v ~= nil then
      local n = tonumber(v)
      if not finito(n) or n < limites[1] or n > limites[2] then reparar(k, nil)
      elseif type(v) ~= "number" then reparar(k, n) end
    end
  end
  if db.anguloMinimapa ~= nil then
    local n = tonumber(db.anguloMinimapa)
    if not finito(n) then reparar("anguloMinimapa", nil)
    elseif type(db.anguloMinimapa) ~= "number" then reparar("anguloMinimapa", n) end
  end
  for _, k in ipairs({ "notas", "titulos", "atascos", "pospuestos", "ignorados", "vuelos", "aprendidosFuera", "domadas", "mazNo" }) do
    if db[k] ~= nil and type(db[k]) ~= "table" then reparar(k, nil) end
  end
  for _, k in ipairs({ "notas", "titulos" }) do
    if type(db[k]) == "table" then
      local nuevo, mal = {}, false
      for clave, v in pairs(db[k]) do
        if type(v) == "string" then nuevo[clave] = v else mal = true end
      end
      if mal then reparar(k, nuevo) end
    end
  end
  for _, k in ipairs({ "pospuestos", "ignorados" }) do
    if type(db[k]) == "table" then
      local nuevo, mal = {}, false
      for clave, v in pairs(db[k]) do
        if type(clave) == "string" and v == true then nuevo[clave] = true else mal = true end
      end
      if mal then reparar(k, nuevo) end
    end
  end
  if db.progresoR09 ~= nil and type(db.progresoR09) ~= "table" then reparar("progresoR09", nil) end
  if type(db.atascos) == "table" then
    local claves, nuevo, mal = {}, {}, false
    for k, v in pairs(db.atascos) do
      if finito(k) and k >= 1 and k % 1 == 0 and type(v) == "string" then claves[#claves+1] = k
      else mal = true end
    end
    table.sort(claves)
    for i, k in ipairs(claves) do nuevo[i] = db.atascos[k]; if k ~= i then mal = true end end
    if mal then reparar("atascos", nuevo) end
  end
  for _, k in ipairs({ "modo", "modoGuia", "subPersonaje", "pestana", "ruta", "rutaElegida" }) do
    if db[k] ~= nil and (type(db[k]) ~= "string" or db[k] == "") then reparar(k, nil) end
  end
  for _, k in ipairs({ "autoSeguimiento", "modoPesca", "rangosBarras", "rangosAuto" }) do
    if db[k] ~= nil and type(db[k]) ~= "boolean" then reparar(k, false) end
  end
  for _, k in ipairs({ "oculto", "ocultoCompacto", "ocultoFranja", "compacto", "franja", "bloqueada", "flecha", "alphaRaton", "minimapa", "discretoCombate" }) do
    if db[k] ~= nil and type(db[k]) ~= "boolean" then reparar(k, nil) end
  end
  -- Las banderas antiguas son las que realmente controlaban la visibilidad.
  -- Solo usar tamano como fuente si no hay ninguna bandera guardada.
  if db.tamano ~= nil and db.tamano ~= "completo" and db.tamano ~= "compacto" and db.tamano ~= "franja" then
    reparar("tamano", nil)
  end
  if db.compacto ~= nil or db.franja ~= nil or db.tamano ~= nil then
    local elegido
    if db.franja == true then elegido = "franja"
    elseif db.compacto == true then elegido = "compacto"
    elseif db.franja == nil and db.compacto == nil then elegido = db.tamano or "completo"
    else elegido = "completo" end
    if db.tamano ~= nil and db.tamano ~= elegido then reparar("tamano", elegido) end
    if db.compacto == true and elegido ~= "compacto" then reparar("compacto", false) end
    db.tamano, db.compacto, db.franja = elegido, elegido == "compacto", elegido == "franja"
  end
  for _, k in ipairs(AUTOMATISMOS) do
    -- Un valor dañado no equivale a consentimiento para una acción automática.
    if db[k] ~= nil and type(db[k]) ~= "boolean" then reparar(k, false) end
  end
  return db
end

function GL.AjusteCopiableValidoR09(k, v)
  local limites = { escala={0.6,1.5}, opacidad={0.2,1}, escalaFlecha={0.6,2}, tamTexto={0.8,1.5}, alphaVentana={0.3,1} }
  local lim = limites[k]
  if lim then return type(v) == "number" and v == v and v >= lim[1] and v <= lim[2] end
  if k == "tema" then return type(v) == "string" and BuscarTema(v).id == v end
  if k == "estiloFlecha" then return v == "clasica" or v == "brujula" or v == "minima" end
  if k == "marco" then return v == "plano" or v == "clasico" end
  if k == "fuentePaso" then return v == "juego" or v == "friz" or v == "arial" or v == "morpheus" or v == "skurri" end
  return type(v) == "boolean"
end

-- Los índices y las notas de una ruta no identifican pasos de otra.
-- Mantener los campos activos originales para los módulos y las versiones antiguas.
do
  local campos = { "seccion", "paso", "destino", "notas", "pospuestos", "ignorados", "bloqueoPasoR09", "destinoR36" }
  local function Archivo(db)
    if type(db.progresoR09) ~= "table" then GL.PrepararGuardadosR09(db); db.progresoR09 = {} end
    return db.progresoR09
  end
  local function GuardarDanado(db, id, v)
    local a = db.reparacionesR09
    if type(a) ~= "table" then a = { anterior=GL.CopiaDiagnosticoR14(a) }; db.reparacionesR09=a end
    local k = "progresoR09:" .. id
    if a[k] == nil then a[k] = GL.CopiaDiagnosticoR14(v) end
  end
  function GL.CambiarProgresoRutaR09(db, id, inicio)
    if type(db) ~= "table" or type(id) ~= "string" or id == "" then return false end
    if db.ruta == id then return true end
    if GL.InvalidarIdentidadesGuardadoL31 then GL.InvalidarIdentidadesGuardadoL31(db,"cambio-ruta") end
    local a = Archivo(db)
    local anterior = db.ruta
    local foto = {}
    for _, k in ipairs(campos) do foto[k] = db[k] end
    if type(anterior) == "string" and anterior ~= "" then
      if a[anterior] ~= nil then GuardarDanado(db, anterior, a[anterior]) end
      a[anterior] = foto
    elseif next(foto) then GuardarDanado(db, "sin-ruta", foto) end
    local destino = a[id]
    if destino ~= nil and type(destino) ~= "table" then GuardarDanado(db, id, destino); destino = nil end
    for _, k in ipairs(campos) do
      if destino then db[k] = destino[k] else db[k] = nil end
    end
    a[id] = nil
    db.ruta = id
    if not destino then db.seccion, db.paso, db.destino = inicio or 1, 1, 1 end
    GL.PrepararGuardadosR09(db)
    return true
  end
  -- Una importación de otra ruta queda pendiente de cargar esa ruta: no mezcla sus
  -- índices con la ruta que sigue abierta hasta /reload.
  function GL.PrepararProgresoImportadoR09(db, datos)
    if type(db) ~= "table" or type(datos) ~= "table" or type(datos.ruta) ~= "string" or datos.ruta == "" then return false end
    local a = Archivo(db)
    local anterior = a[datos.ruta]
    local foto = {}
    if type(anterior) == "table" then for _, k in ipairs(campos) do foto[k] = anterior[k] end end
    if anterior ~= nil then GuardarDanado(db, datos.ruta, anterior) end
    for _, k in ipairs(campos) do if datos[k] ~= nil then foto[k] = datos[k] end end
    foto.bloqueoPasoR09 = nil
    foto.destino = datos.destino or 1
    foto.destinoR36 = nil -- una importación antigua no acredita la identidad del índice
    a[datos.ruta] = foto
    db.rutaElegida = datos.ruta
    return true
  end
end

-- R12: medición ligera de PLAYER_LOGIN; no fuerza GC para medir ni modifica SavedVariables.
function GL.MarcarInicioR12(etapa)
  if etapa == "inicio" then GL.perfilInicioR12 = {} end
  local perfil = GL.perfilInicioR12
  if not perfil then return end
  local function Numero(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, n = pcall(fn, ...)
    if ok and type(n) == "number" and n >= 0 and n < math.huge then return n end
  end
  local ms = Numero(debugprofilestop)
  local kb = Numero(collectgarbage, "count")
  if etapa == "inicio" then perfil.baseMS = ms end
  perfil[etapa] = { ms = ms and perfil.baseMS and ms >= perfil.baseMS and (ms - perfil.baseMS) or nil, kb = kb }
end

local function Iniciar()
  GL.MarcarInicioR12("inicio")
  -- La preferencia puede llegar después de ejecutar los archivos Lua.
  AUTOR = GL.L"Creado por JKRiveroF"; GL.AUTOR = AUTOR
  local respaldoOK = not GL.RespaldoAntesDeMigrarR09 or GL.RespaldoAntesDeMigrarR09()
  if not respaldoOK and GL.NecesitaRespaldoEstructuralR6 and GL.NecesitaRespaldoEstructuralR6() then
    GL.MarcarInicioR12("fallo"); return
  end
  GuiaAventureroDB = GL.PrepararGuardadosR09(GuiaAventureroDB)
  local db = GuiaAventureroDB
  if not Migrar(db) then GL.MarcarInicioR12("fallo"); return end
  if GL.ResolverTraspasoPendienteR6 and not GL.GuardadosEsquemaPosterior then GL.ResolverTraspasoPendienteR6() end
  GL.MarcarInicioR12("guardados")
  GL.temaActivo = AplicarTema(db.tema).id
  RUTA = ElegirRuta()
  if not RUTA then
    Mensaje(GL.L"no hay ninguna ruta instalada en la carpeta Rutas.")
    GL.MarcarInicioR12("fallo")
    return
  end
  if not CargarRuta(RUTA) then RUTA = nil; GL.MarcarInicioR12("fallo"); return end
  -- 10.1.1 C05: si al cargar se descartó un identificador de ruta que no era texto
  -- (número, tabla...), es un daño del archivo y no otra ruta: se conserva la
  -- posición, que después validan el sello L31 (si existe) y RepararIndicesRutaR35.
  -- El valor dañado ya quedó anotado en reparacionesR09. Un texto desconocido sigue
  -- tratándose como otra ruta (se archiva su progreso).
  if GL.rutaDanadaC05 and db.ruta == nil and not RUTA.propia
    and not (type(db.progresoR09) == "table" and db.progresoR09[RUTA.id] ~= nil) then
    db.ruta = RUTA.id
  end
  -- L31: únicamente perfiles con sello previo o realmente nuevos. No
  -- construir índices en cada refresco ni atribuir procedencia a un legado.
  if db.version=="10.0.1" and db.revisionRutasR6==2 and db.ruta==RUTA.id and not RUTA.propia
    and db.identidadesPasosL31==nil and not GL.GuardadosEsquemaPosterior then
    local ok,hecho,motivo=pcall(function()
      if not respaldoOK then return nil,"respaldo" end
      return GL.MigrarGeneral1001(db,RUTA)
    end)
    if not ok or not hecho then
      GL.motivoMigracionL31=ok and motivo or "error-1001"
      Mensaje(GL.ingles and "Unable to verify saved progress from 10.0.1. Check your backup and use /ga incidencia." or
        "No se pudo verificar el progreso de 10.0.1. Revisa tu respaldo y usa /ga incidencia.")
      RUTA=nil;GL.MarcarInicioR12("fallo");return
    end
  end
  local selloL31, guidL31
  if GL.ComprobarIdentidadesGuardadoL31 and (db.identidadesPasosL31~=nil or GL.nuevoGuardadoIdentidadesL31) then
    guidL31=UnitGUID and UnitGUID("player")
    if db.ruta and db.ruta~=RUTA.id and RUTA.propia and db.rutaElegida==RUTA.id then
      GL.InvalidarIdentidadesGuardadoL31(db,"cambio-ruta")
    end
    local estado,detalle=GL.ComprobarIdentidadesGuardadoL31(db,RUTA,GL.Raza(),guidL31,
      GL.nuevoGuardadoIdentidadesL31==true and not db.ruta and not GL.GuardadosEsquemaPosterior)
    -- Alpha 20.1: si la ruta nueva solo inserta pasos, trasladar la posición con el
    -- respaldo previo ya hecho; cualquier otro cambio sigue bloqueado.
    if estado=="bloqueado" and respaldoOK and not GL.GuardadosEsquemaPosterior and GL.MigrarSelloInsercionL31 then
      local ok,reg,motivo=pcall(GL.MigrarSelloInsercionL31,db,RUTA,GL.Raza(),guidL31,detalle)
      if ok and type(reg)=="table" then
        estado,detalle="vigente",nil
        GL.migracionL31=reg
        Mensaje(GL.ingles and ("The route has been updated: your progress was moved to the new layout (" .. reg.pasosNuevos .. " new optional steps). A backup was made first; /ga restaurar restores it.") or
          ("La ruta se ha actualizado: tu progreso se ha trasladado a la nueva estructura (" .. reg.pasosNuevos .. " pasos opcionales nuevos). Antes se hizo una copia; /ga restaurar la recupera."))
      else
        GL.motivoMigracionL31=ok and motivo or tostring(reg)
      end
    end
    if estado=="bloqueado" then
      -- A191-020: decir qué hacer. El progreso no se ha tocado y el respaldo previo se conserva.
      Mensaje(GL.ingles and "Saved route layout has changed or cannot be verified, so the guide was not loaded. Your progress was not modified and a backup was kept. Report it with /ga incidencia (it includes the diagnosis) before restoring anything. Check your backup with /ga restaurar." or
        "La estructura de la ruta guardada ha cambiado o no se puede acreditar, así que la guía no se ha cargado. Tu progreso no se ha modificado y se conserva la copia. Avísalo con /ga incidencia (incluye el diagnóstico) antes de restaurar nada. Consulta la copia con /ga restaurar.")
      GL.estadoIdentidadesL31=detalle;RUTA=nil;GL.MarcarInicioR12("fallo");return
    end
    if estado=="nuevo" then selloL31=detalle end
  end
  AdaptarARaza(RUTA)
  if GL.TraducirRuta then GL.TraducirRuta(RUTA) end   -- 9.3.5: en inglés (Idioma.lua)
  if GL.RetocarRuta then GL.RetocarRuta(RUTA) end   -- Rutas/Retoques.lua: después de comprobar el guardado
  GL.TextosRuta(RUTA)
  if GL.ProfesionesDelPersonaje then pcall(GL.ProfesionesDelPersonaje, RUTA) end   -- 9.5: las que has aprendido (Secundarias.lua)
  local primerInicio = not db.ruta and not (db.progresoR09 and db.progresoR09[RUTA.id]) and not RUTA.propia
  if db.ruta ~= RUTA.id then
    -- Las notas e índices antiguos se archivan bajo su identificador original.
    local migrar = RUTA.idPerfil and db.ruta == RUTA.idPerfil and
        not (db.progresoR09 and db.progresoR09[RUTA.id])
    GL.CambiarProgresoRutaR09(db, RUTA.id, SeccionPorNivel(GL.NivelJugadorR14()) or 1)
    if migrar then GL.MigrarPerfilR6(RUTA, db, db.progresoR09[RUTA.idPerfil]) end
    db.profesion = 1
  end
  -- Los bloques de equivalencias solo se necesitan en la primera migración.
  GL.IndiceAnteriorR6 = nil
  -- 9.7.4: lo guardado puede venir raro (texto, decimales, negativos): se pasa a un número entero válido
  GL.RepararIndicesRutaR35(db)
  local clave = db.seccion .. ":" .. db.paso
  GL.BloqueoPasoR09(db.bloqueoPasoR09 == clave and clave or false)
  if not db.pestana then db.pestana = "entrenar" end
  if not db.modo then db.modo = "guia" end
  -- El índice cambia al aprender/olvidar otras profesiones; recuperar la selección por habilidad.
  if db.profesionSkill then
    local skill = GL.EnteroGuardado(db.profesionSkill)
    db.profesion = 1
    for i, prof in ipairs(RUTA.profesiones) do
      if skill and prof.skill == skill then db.profesion = i; break end
    end
  else
    db.profesion = GL.EnteroGuardado(db.profesion) or 1
    if not RUTA.profesiones[db.profesion] then db.profesion = 1 end
    db.profesionSkill = RUTA.profesiones[db.profesion] and RUTA.profesiones[db.profesion].skill
  end
  GL.MarcarInicioR12("ruta")
  TalentosDeMiNivel()
  ProfesionDeMiNivel()
  CrearFlecha()
  GL._iniciandoPanelesR10 = true
  CrearVentana()
  GL.RUTA, GL.frame, GL.flecha = RUTA, frame, flecha
  -- Al instalar la guía a mitad del leveo, la primera entrega de la sección puede
  -- depender de una misión que el personaje nunca recogió. Resolver antes de pintar.
  if primerInicio and db.paso == 1 then
    local ok, vista = pcall(GL.PasoDisponible, RUTA.secciones[db.seccion].pasos[1])
    if ok and vista and vista.aplazado then db.paso = PrimerPendiente(db.seccion, 2) or 1 end
  end
  GL.MarcarInicioR12("ventana")
  for i = 1, #GL.alIniciar do
    local ok, err = pcall(GL.alIniciar[i])
    if not ok then
      Mensaje(GL.L"error al iniciar un módulo: " .. tostring(err))
      table.insert(GL.erroresCarga, GL.L"al iniciar: " .. "#" .. i .. ": " .. tostring(err))
    end
  end
  pcall(GL.RepartirLateral)   -- Alpha 17: con todos los botones ya creados
  GL.MarcarInicioR12("modulos")
  GL._iniciandoPanelesR10 = nil
  if GL.EquipoRecomendaciones and GL.EquipoRecomendaciones.MigrarSecciones then pcall(GL.EquipoRecomendaciones.MigrarSecciones) end   -- 10.2.4
  if not AbrirModo(db.modo) then AbrirModo("guia") end
  if GL.Reanudar103 then pcall(GL.Reanudar103) end   -- 10.2.4: la pestaña y lo elegido antes de desconectar
  Mensaje(GL.L"cargada la ruta " .. RUTA.nombre .. " (" .. AUTOR .. GL.L"). /ga muestra u oculta la ventana." ..
    (db.auto == false and "" or GL.L" La guía avanza sola cuando ya tienes hechas las misiones de un paso (se quita en Ajustes)."))
  ProgramarSync()
  if respaldoOK and not GL.GuardadosEsquemaPosterior and GL.MarcarRevisionRutasR6 then GL.MarcarRevisionRutasR6() end
  if selloL31 and GL.ConfirmarIdentidadesNuevasL31 and not GL.GuardadosEsquemaPosterior then
    GL.ConfirmarIdentidadesNuevasL31(db,RUTA,selloL31,guidL31)
  end
  GL.MarcarInicioR12("fin")
end

local eventos = CreateFrame("Frame")
GL.Evento(eventos, "PLAYER_LOGIN")
GL.Evento(eventos, "PLAYER_DEAD")
GL.Evento(eventos, "PLAYER_ALIVE")
GL.Evento(eventos, "PLAYER_UNGHOST")
GL.Evento(eventos, "PLAYER_REGEN_DISABLED")
GL.Evento(eventos, "PLAYER_REGEN_ENABLED")
GL.Evento(eventos, "PLAYER_LEVEL_UP")
GL.Evento(eventos, "SKILL_LINES_CHANGED")
GL.Evento(eventos, "PLAYER_ENTERING_WORLD")
GL.Evento(eventos, "PLAYER_LEAVING_WORLD")
GL.Evento(eventos, "PLAYER_LOGOUT")
GL.Evento(eventos, "QUEST_LOG_UPDATE")
GL.Evento(eventos, "QUEST_ACCEPTED")
GL.Evento(eventos, "QUEST_TURNED_IN")
GL.Evento(eventos, "QUEST_REMOVED")
GL.Evento(eventos, "ZONE_CHANGED_NEW_AREA")
GL.Evento(eventos, "TAXIMAP_OPENED")
GL.Evento(eventos, "BAG_UPDATE_DELAYED", "BAG_UPDATE")
GL.Evento(eventos, "BANKFRAME_OPENED")
GL.Evento(eventos, "BANKFRAME_CLOSED")
GL.Evento(eventos, "PLAYERBANKSLOTS_CHANGED")
GL.Evento(eventos, "SPELLS_CHANGED")
GL.Evento(eventos, "LEARNED_SPELL_IN_SKILL_LINE")
GL.Evento(eventos, "TRADE_SKILL_SHOW")
GL.EventoOpcional(eventos, "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_UPDATE")   -- 9.8.1: 1.60.1 ya no tiene TRADE_SKILL_UPDATE
GL.Evento(eventos, "CHAT_MSG_SKILL")
eventos:SetScript("OnEvent", function(self, event, ...)
  GL._genEstados = (GL._genEstados or 0) + 1   -- 10.0.1 (C4): algo del personaje ha cambiado: recontar los pasos hechos
  if event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_LOGOUT" then
    GL._refrescoR14.mundo(false); GL._syncR14.mundo(false); GL._datosR32.mundo(false)
    if GL.EventoBancoProfesion975 then pcall(GL.EventoBancoProfesion975, event) end
    if GL.EventoMaterialesRutaR3 then pcall(GL.EventoMaterialesRutaR3, event) end
    return
  elseif event == "PLAYER_ENTERING_WORLD" then
    GL._refrescoR14.mundo(true); GL._syncR14.mundo(true); GL._datosR32.mundo(true)
    if GL.EventoBancoProfesion975 then pcall(GL.EventoBancoProfesion975, event) end
    if GL.EventoMaterialesRutaR3 then pcall(GL.EventoMaterialesRutaR3, event) end
    if RUTA and frame then GL.OFI.programar(); ProgramarSync() end
    return
  elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
    if RUTA and frame then ProgramarSync() end
    return
  elseif event == "PLAYER_REGEN_DISABLED" then
    if GL.ModoDiscretoCombate then GL.ModoDiscretoCombate(true) end
    return
  elseif event == "PLAYER_REGEN_ENABLED" then
    if GL.ModoDiscretoCombate then GL.ModoDiscretoCombate(false) end
    return
  elseif event == "PLAYER_LOGIN" then
    if GL.InicializarGuardadosR13 and not GL.InicializarGuardadosR13() then return end
    if GL.EventoBancoProfesion975 then
      local ok, err = pcall(GL.EventoBancoProfesion975, event)
      if not ok then GL.Fallo("Banco/PLAYER_LOGIN", err) end
    end
    if GL.EventoMaterialesRutaR3 then pcall(GL.EventoMaterialesRutaR3, event) end
    Iniciar()
    if GL.FinalizarRespaldoInicio then GL.FinalizarRespaldoInicio(GL.frame ~= nil) end
  elseif event == "TAXIMAP_OPENED" then
    pcall(GuardarVuelos)
    if RUTA and frame then ProgramarSync() end
  elseif event == "BANKFRAME_OPENED" or event == "BANKFRAME_CLOSED" or event == "PLAYERBANKSLOTS_CHANGED" or event == "BAG_UPDATE_DELAYED" or event == "BAG_UPDATE" then
    if GL.EventoBancoProfesion975 then GL.EventoBancoProfesion975(event) end
    if GL.EventoMaterialesRutaR3 then pcall(GL.EventoMaterialesRutaR3, event) end
    local db = GuiaAventureroDB
    -- R22: un cambio de bolsas puede resolver o reabrir un objetivo individual.
    -- Solo solicitar la sincronización existente si el paso actual lo utiliza.
    if RUTA and frame and db and (event == "BAG_UPDATE_DELAYED" or event == "BAG_UPDATE") then
      local sec = RUTA.secciones and RUTA.secciones[db.seccion]
      local paso = sec and sec.pasos and sec.pasos[db.paso]
      local individual = destinoExtra and destinoExtra.objetivoItemR22 or paso and paso.comprobar and paso.comprobar.objetos
      if not individual then
        for _, d in ipairs(paso and paso.wp or {}) do
          if d.objetivoItemR22 then individual = true; break end
        end
      end
      if individual then ProgramarSync() end
    end
    if frame and frame:IsShown() and db and (db.modo == "oficios" or db.modo == "biblioteca" or (db.modo == "guia" and ui.materialesRutaBoton and ui.materialesRutaBoton:IsShown() and db.materialesRutaR3 ~= false) or (db.modo == "mazmorras" and db.pestanaMaz == "bandas")) then GL.ProgramarRefrescoDatosR32() end
  elseif event == "PLAYER_LEVEL_UP" then
    if not RUTA or not frame then return end
    local nivel = GL.NivelJugadorR14((...))
    if not nivel then ProgramarSync(); return end
    -- hechizos nuevos de este nivel por orden de prioridad (Instructor.lua); si no hay datos, el aviso de siempre
    local okE, entreno = pcall(function() return GL.MensajeEntrenamiento and GL.MensajeEntrenamiento(nivel) end)
    if okE and entreno then
      Mensaje(entreno)
    elseif nivel % 2 == 0 and not (okE and RUTA.entrenamiento and #RUTA.entrenamiento > 0) then
      -- con datos del instructor, «nada nuevo» es la respuesta: no se manda a nadie de viaje para nada
      Mensaje(GL.L"Nivel " .. nivel .. GL.L": visita a tu " .. (RUTA.instructor or GL.L"instructor de clase") .. GL.L" para aprender hechizos nuevos.")
    end
    -- con los talentos automáticos (Talentos.lua) ya se avisa de lo que se pone
    if not (GL.AutoTalentos and GL.AutoTalentos()) then
      for i = 1, #RUTA.talentos do
        local t = RUTA.talentos[i]
        if nivel >= t.d and nivel <= t.h then
          local nombreT = t.nombre
          if GL.ingles then nombreT = string.match(nombreT or "", "^(.-)%s*%(.-%)%s*$") or nombreT end   -- 9.7.4: en inglés, sin el nombre español entre paréntesis
          Mensaje(GL.L"Talento: " .. tostring(nombreT) .. " (" .. t.rama .. GL.L", fila " .. t.fila .. ").")
        end
      end
    end
    local s = RUTA.secciones[GuiaAventureroDB.seccion]
    if s and nivel >= s.max and GuiaAventureroDB.seccion < NumSecciones() then
      -- saltar deja sin hacer lo pendiente de esta: se dice, y se deja a elección
      Mensaje(GL.ingles and "You are already high enough for the next section. Finish this one, the guide moves on by itself, or press 'My level' or '>' to skip what is left." or
        "Ya tienes nivel para la siguiente sección. Termina esta y la guía seguirá sola, o pulsa 'Mi nivel' o '>' para saltarte lo que queda.")
    end
    if GuiaAventureroDB.modo == "talentos" then TalentosDeMiNivel() end
    Refrescar()
    ProgramarSync()   -- por si el paso era subir de nivel
  elseif event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_SKILL_LINE" then
    -- hechizo aprendido: puede cerrar un paso de instructor y cambia la lista de Hechizos
    if RUTA and frame then
      ProgramarSync()
      GL.OFI.programar()
      if frame:IsShown() and GuiaAventureroDB.modo == "guia" and GuiaAventureroDB.consejosAbiertos then ProgramarRefresco() end
    end
  elseif event == "SKILL_LINES_CHANGED" or event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_UPDATE" or event == "TRADE_SKILL_LIST_UPDATE"
      or event == "CHAT_MSG_SKILL" then
    if RUTA and frame then GL.OFI.programar(); ProgramarSync() end
  else
    -- cambios en el diario de misiones: comprobar si el paso ya esta hecho
    if event == "QUEST_TURNED_IN" or event == "QUEST_ACCEPTED" or event == "QUEST_REMOVED" then
      GL.CambioMisionR14(event, ...)
    end
    if RUTA and frame then ProgramarSync() end
  end
end)

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local MostrarInforme, SiNo, InformeDiagnostico, Depurar   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Diagnostico (/ga depurar): un informe para copiar y pegar cuando algo no va
------------------------------------------------------------------------
local informe   -- ventana con el texto del informe
-- 10.1.0 (incidencias): otros módulos pueden añadir controles a esta misma ventana sin crear otra.
-- GL.alCrearInforme: fn(ventana) una vez, al crearla. GL.alMostrarInforme: fn(ventana, opciones) cada vez que se
-- enseña un texto, antes de ponerlo. opciones (opcional): { editable = true, titulo = "...", ayuda = "..." }.
GL.alCrearInforme = GL.alCrearInforme or {}
GL.alMostrarInforme = GL.alMostrarInforme or {}

function MostrarInforme(texto, opciones)
  if not informe then
    local f = CreateFrame("Frame", "GuiaAventureroInforme", UIParent, PLANTILLA)
    f:SetWidth(520)
    f:SetHeight(420)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    Caja(f, COLOR.fondo, COLOR.borde)
    Sombra(f)
    Acento(f, 2)
    local titulo = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titulo:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -14)
    titulo:SetText(BLANCO .. GL.L"Informe de " .. FIN .. AMARILLO .. GL.L"Guía del Aventurero" .. FIN)
    local ayuda = Texto(f, "GameFontHighlightSmall")
    ayuda:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -36)
    ayuda:SetText(GRIS .. GL.L"Pulsa Ctrl+C para copiarlo y pégalo donde te lo pidan." .. FIN)
    if GL.Cabecera103 then GL.Cabecera103(f, { icono = "Interface\\Icons\\INV_Letter_15", titulo = titulo, sub = ayuda, alto = 48, margen = 12 }) end   -- 10.2.4

    local caja = CreateFrame("Frame", nil, f, PLANTILLA)
    caja:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -56)
    caja:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 46)
    Caja(caja, COLOR.caja, COLOR.cajaBorde)
    local scroll = CreateFrame("ScrollFrame", nil, caja)
    scroll:SetPoint("TOPLEFT", caja, "TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", caja, "BOTTOMRIGHT", -6, 6)
    local editor = CreateFrame("EditBox", nil, scroll)
    editor:SetMultiLine(true)
    editor:SetAutoFocus(false)
    editor:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
    editor:SetWidth(480)
    scroll:SetScrollChild(editor)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
      local v = (self:GetVerticalScroll() or 0) - delta * 28
      local maximo = self:GetVerticalScrollRange() or 0
      if v < 0 then v = 0 end
      if v > maximo then v = maximo end
      self:SetVerticalScroll(v)
    end)
    -- el texto no se edita: si se teclea algo, vuelve a ponerse el informe
    editor:SetScript("OnTextChanged", function(self, usuario)
      if usuario and self.textoFijo and self:GetText() ~= self.textoFijo then
        self:SetText(self.textoFijo)
        self:HighlightText()
      end
    end)
    editor:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    editor:SetScript("OnEscapePressed", function() f:Hide() end)

    local todo = CrearBoton(f, GL.L"Seleccionar todo", function()
      editor:SetFocus()
      editor:HighlightText()
    end, nil, 24)
    todo:SetWidth(120)
    todo:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12)
    local cerrar = CrearBoton(f, GL.L"Cerrar", function() f:Hide() end, nil, 24, "accion")
    cerrar:SetWidth(90)
    cerrar:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12)
    if UISpecialFrames then GL.RegistrarCierreEscapeR13("GuiaAventureroInforme") end
    f.editor, f.scroll = editor, scroll
    f.titulo, f.ayuda, f.caja, f.todo, f.cerrar = titulo, ayuda, caja, todo, cerrar   -- 10.1.0 (incidencias)
    informe = f
    for i = 1, #GL.alCrearInforme do
      local ok, err = pcall(GL.alCrearInforme[i], f)
      if not ok and GL.Fallo then GL.Fallo("informe", err) end
    end
  end
  for i = 1, #GL.alMostrarInforme do
    local ok, err = pcall(GL.alMostrarInforme[i], informe, opciones)
    if not ok and GL.Fallo then GL.Fallo("informe", err) end
  end
  if opciones ~= nil or informe.conOpciones then   -- 10.1.0: sin opciones, la ventana queda como siempre
    informe.conOpciones = opciones ~= nil
    informe.titulo:SetText((opciones and opciones.titulo) or (BLANCO .. GL.L"Informe de " .. FIN .. AMARILLO .. GL.L"Guía del Aventurero" .. FIN))
    informe.ayuda:SetText((opciones and opciones.ayuda) or (GRIS .. GL.L"Pulsa Ctrl+C para copiarlo y pégalo donde te lo pidan." .. FIN))
  end
  local editor = informe.editor
  editor.textoFijo = not (opciones and opciones.editable) and texto or nil
  editor:SetText(texto)
  -- el cuadro de texto necesita un alto: una linea por salto y otra por cada ~72 caracteres de mas
  local lineas = 0
  for linea in string.gmatch(texto .. "\n", "(.-)\n") do
    lineas = lineas + math.max(1, math.ceil(string.len(linea) / 72))
  end
  editor:SetHeight(math.max(lineas * 14 + 12, 300))
  informe.scroll:SetVerticalScroll(0)
  informe:Show()
  editor:SetFocus()
  editor:HighlightText()
end

function SiNo(v) return v and GL.L"sí" or "no" end

function InformeDiagnostico()
  local L = {}
  local function Linea(t) table.insert(L, t) end
  -- Cada bloque va protegido: si una consulta falla, el informe sigue y lo dice.
  local function Bloque(nombre, consulta)
    local ok, err = pcall(consulta)
    if not ok then Linea(nombre .. GL.L": no se pudo consultar (" .. tostring(err) .. ")") end
  end
  local db = (type(GuiaAventureroDB) == "table") and GuiaAventureroDB or {}

  Linea(GL.L"GUÍA DEL AVENTURERO · INFORME DE DIAGNÓSTICO")
  Bloque(GL.L"Versión", function()
    local leer = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local toc = leer and leer("GuiaAventurero", "Version") or "?"
    local v = GL.VERSION or "?"
    Linea(GL.L"Versión: " .. tostring(v) .. " (toc: " .. tostring(toc) .. ")" ..
      (tostring(v) ~= tostring(toc) and GL.L"  ¡NO COINCIDEN: puede haber archivos de versiones distintas!" or ""))
  end)
  Bloque(GL.L"Cliente", function()
    local version, build, fecha, interfaz = GetBuildInfo()
    Linea(GL.L"Cliente: " .. tostring(version) .. " (build " .. tostring(build) .. ", " .. tostring(fecha) ..
      GL.L"), interfaz " .. tostring(interfaz) .. GL.L", idioma " .. tostring(GetLocale()))
  end)
  Bloque(GL.L"Personaje", function()
    local _, clase = UnitClass("player")
    local raza = GL.Raza()
    Linea(GL.L"Personaje: " .. tostring(clase) .. ", " .. tostring(raza) .. GL.L", nivel " .. tostring(UnitLevel("player")))
  end)
  Bloque(GL.L"Ruta", function()
    local registradas = {}
    local rutas = GuiaAventurero_Rutas or {}
    for i = 1, #rutas do table.insert(registradas, tostring(rutas[i].id)) end
    if RUTA then
      Linea(GL.L"Ruta: " .. tostring(RUTA.id) .. " (" .. tostring(RUTA.nombre) .. "), " ..
        tostring(#(RUTA.secciones or {})) .. GL.L" secciones")
      Linea(GL.L"Posición: sección " .. tostring(db.seccion) .. GL.L", paso " .. tostring(db.paso) ..
        GL.L", destino " .. tostring(db.destino) .. GL.L", pestaña " .. tostring(db.pestana) .. GL.L", modo " .. tostring(db.modo))
    else
      Linea(GL.L"Ruta: NINGUNA cargada")
    end
    Linea(GL.L"Rutas registradas (" .. #registradas .. "): " .. table.concat(registradas, ", "))
    if db.rutaElegida then Linea(GL.L"Ruta elegida a mano: " .. tostring(db.rutaElegida)) end
  end)
  Bloque(GL.L"Datos de la ruta", function()
    local r = RevisarRuta()
    local function Lista(t) return #t == 0 and "ninguno" or (#t .. ": " .. table.concat(t, ", ", 1, math.min(#t, 12)) .. (#t > 12 and "..." or "")) end
    Linea(GL.L"Revisión de la ruta: " .. r.pasos .. GL.L" pasos, " .. r.destinos .. GL.L" destinos")
    Linea(GL.L"  Destinos sin mapa o coordenadas (sección.paso): " .. Lista(r.sinCoord))
    Linea(GL.L"  Mapas que el juego no reconoce: " .. Lista(r.mapasRaros))
    Linea(GL.L"  Pasos que no avanzan solos (sin misión ni comprobación; se pasan con Siguiente): " .. Lista(r.sinFin))
  end)
  Bloque(GL.L"Automatismos y guardado", function()
    local t = {}
    for i = 1, #AUTOMATISMOS do
      local k = AUTOMATISMOS[i]
      table.insert(t, k .. "=" .. (db[k] == true and GL.L"sí" or "no"))
    end
    Linea(GL.L"Automatismos: " .. table.concat(t, ", "))
    Linea(GL.L"Guardado de este personaje: esquema " .. tostring(db.esquema) .. GL.L" de " .. ESQUEMA ..
      GL.L", pasos atascados apuntados " .. ((type(db.atascos) == "table") and #db.atascos or 0))
  end)
  Bloque(GL.L"Tema", function()
    Linea(GL.L"Tema: elegido " .. tostring(BuscarTema(db.tema).id) .. GL.L", activo " .. tostring(GL.temaActivo))
  end)
  Bloque(GL.L"Opciones", function()
    -- Una copia de traspaso también es una cadena y puede contener notas.
    -- Incluir solo ajustes técnicos conocidos, nunca texto libre ni claves nuevas.
    local claves = { "ahorro", "autoSeguimiento", "avisos", "compacto", "comparador",
      "escala", "flecha", "franja", "grupo", "instructor", "minimapa", "modoPesca",
      "oculto", "paso", "rangosAuto", "rangosBarras", "revisionRutasR6", "seccion" }
    local datos = {}
    for _, k in ipairs(claves) do
      local v = db[k]
      if type(v) == "boolean" then
        datos[#datos + 1] = k .. "=" .. tostring(v)
      elseif type(v) == "number" and v == v and math.abs(v) < math.huge then
        datos[#datos + 1] = k .. "=" .. string.format("%.3g", v)
      end
    end
    Linea(GL.L"Datos guardados: " .. (#datos > 0 and table.concat(datos, ", ") or "ninguno"))
  end)
  Bloque(GL.L"Ventana", function()
    if frame then
      Linea(GL.L"Ventana: creada, visible " .. SiNo(frame:IsShown()) .. ", " .. math.floor(frame:GetWidth() + 0.5) ..
        "x" .. math.floor(frame:GetHeight() + 0.5) .. GL.L", escala " .. string.format("%.2f", frame:GetScale()))
    else
      Linea(GL.L"Ventana: NO creada")
    end
    if flecha then
      Linea(GL.L"Flecha: creada, visible " .. SiNo(flecha:IsShown()) .. GL.L", puede girar (SetRotation) " ..
        SiNo(flecha.puedeGirar) .. GL.L", escala " .. string.format("%.2f", flecha:GetScale()))
    else
      Linea(GL.L"Flecha: NO creada")
    end
  end)
  Bloque(GL.L"Funciones del juego", function()
    local necesarias = {
      { "C_Map.GetPlayerMapPosition", C_Map and C_Map.GetPlayerMapPosition },
      { "C_Map.SetUserWaypoint", C_Map and C_Map.SetUserWaypoint },
      { "C_Timer.After", C_Timer and C_Timer.After },
      { "C_AddOns", C_AddOns },
      { "BackdropTemplate", BackdropTemplateMixin },
      { "GetPlayerFacing", GetPlayerFacing },
      { "SetResizeBounds", UIParent.SetResizeBounds },
      { "Settings", Settings and Settings.RegisterCanvasLayoutCategory },
    }
    if flecha then table.insert(necesarias, { "Texture:SetRotation", flecha.puedeGirar }) end
    local faltan = {}
    for i = 1, #necesarias do
      if not necesarias[i][2] then table.insert(faltan, necesarias[i][1]) end
    end
    Linea(GL.L"Funciones del juego que faltan (algunas son opcionales según el cliente): " ..
      (#faltan > 0 and table.concat(faltan, ", ") or "ninguna"))
  end)
  Bloque(GL.L"Módulos", function()
    local esperadas = { "NOVEDADES", "RefrescarHechizos", "AprenderRecomendado", "AprenderRecetas",
      "AplicarTamTexto", "CambiarTema" }
    local faltan = {}
    for i = 1, #esperadas do
      if not GL[esperadas[i]] then table.insert(faltan, esperadas[i]) end
    end
    Linea(GL.L"Módulos del addon que faltan: " .. (#faltan > 0 and table.concat(faltan, ", ") or "ninguno"))
    local sinPantalla = {}
    for _, m in ipairs({ "equipojce", "equipojcj", "hechizos", "estadisticas" }) do
      if not GL.modos[m] then table.insert(sinPantalla, m) end
    end
    Linea(GL.L"Pantallas que no se han creado: " .. (#sinPantalla > 0 and table.concat(sinPantalla, ", ") or "ninguna"))
    if GL.InformeBuffs then local ok, t = pcall(GL.InformeBuffs); Linea(GL.L"Buffs en pantalla: " .. (ok and t or (GL.L"error: " .. tostring(t)))) end
    Linea(GL.L"Fallos al cargar: " .. (#GL.erroresCarga > 0 and table.concat(GL.erroresCarga, "; ") or "ninguno"))
  end)
  Bloque(GL.L"Memoria", function()
    local actualizar = UpdateAddOnMemoryUsage or (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage)
    local leer = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
    local propia = ""
    if actualizar and leer then
      actualizar()
      propia = GL.L", de ellos Guía del Aventurero " .. string.format("%.1f MB", leer("GuiaAventurero") / 1024)
    end
    Linea(GL.L"Memoria de Lua de toda la interfaz: " .. string.format("%.1f MB", collectgarbage("count") / 1024) .. propia)
    local perfil = GL.perfilInicioR12
    if perfil then
      Linea(GL.L"Inicio (tiempo acumulado; memoria Lua de toda la interfaz):")
      for _, fase in ipairs({ {"inicio", "Inicio"}, {"guardados", "Datos guardados"}, {"ruta", "Ruta"}, {"ventana", "Ventana"}, {"modulos", "Módulos"}, {"fin", "Fin"}, {"fallo", "Fallo"} }) do
        local m = perfil[fase[1]]
        if m then
          Linea("  " .. GL.L(fase[2]) .. ": " .. (m.ms and string.format("%.1f ms", m.ms) or "?") .. " / " .. (m.kb and string.format("%.1f MB", m.kb / 1024) or "?"))
        end
      end
    end
  end)
  Linea(GL.L"Avisos de error en el chat: " .. (GL.depurar and GL.L"activados" or GL.L"desactivados") ..
    GL.L" (/ga depurar errores los activa o quita)")
  return table.concat(L, "\n")
end

function Depurar(orden)
  if orden == "errores" then
    GL.depurar = not GL.depurar
    Mensaje(GL.L"avisos de error en el chat " .. (GL.depurar and GL.L"activados" or GL.L"desactivados") .. ".")
    return
  end
  local ok, texto = pcall(InformeDiagnostico)
  if not ok then
    Mensaje(GL.L"no se pudo preparar el informe: " .. tostring(texto))
    return
  end
  local ok2, err = pcall(MostrarInforme, texto)
  if ok2 then
    Mensaje(GL.L"informe abierto: pulsa Ctrl+C para copiarlo.")
  else
    Mensaje(GL.L"no se pudo abrir la ventana del informe (" .. tostring(err) .. GL.L"). Aquí va en el chat:")
    for linea in string.gmatch(texto .. "\n", "(.-)\n") do Mensaje(linea) end
  end
end

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
local FotoPaso, TextoAtascos   -- 10.1.1 (C10): se usan fuera de la sección
do   -- 10.1.1 (C10): ámbito de la sección
-- Pasos que no avanzan (/ga atascado [nota]): guarda una foto del paso actual por personaje
-- (GuiaAventureroDB.atascos, las 30 últimas) para revisarlo después. "ver" las enseña y "borrar" las quita.
------------------------------------------------------------------------
local MAX_ATASCOS = 30

function FotoPaso(nota)
  local db = GuiaAventureroDB
  local s, p = PasoActual()
  local L = {}
  local function Linea(t) table.insert(L, t) end
  local fecha = tostring((date and date("%d-%m-%Y %H:%M")) or "?")
  Linea(fecha .. GL.L" · versión " .. tostring(GL.VERSION or "?") .. GL.L" · ruta " .. tostring(RUTA and RUTA.id) ..
    GL.L" · sección " .. tostring(db.seccion) .. GL.L", paso " .. tostring(db.paso) .. GL.L", destino " .. tostring(db.destino))
  local zona = (GetZoneText and GetZoneText()) or "?"
  local mapa = (C_Map and C_Map.GetBestMapForUnit) and C_Map.GetBestMapForUnit("player") or nil
  Linea(GL.L"Nivel " .. tostring(UnitLevel("player")) .. " · " .. tostring(zona) .. GL.L" (mapa " .. tostring(mapa) .. ")")
  if nota and nota ~= "" then Linea(GL.L"Nota: " .. nota) end
  if s then Linea(GL.L"Sección: " .. GL.TituloTramo(s) .. " (" .. GL.TextoZonas(db.seccion) .. ")") end
  if p then
    local t = tostring(p.t or "")
    if string.len(t) > 160 then t = string.sub(t, 1, 160) .. "..." end
    Linea(GL.L"Paso: " .. t)
    Linea(GL.L"Estado del paso para la guía: " .. tostring(EstadoPaso(p)))
    for i = 1, #(p.wp or {}) do
      local d = p.wp[i]
      local partes = { i .. ". " .. tostring(d.n or "?") }
      if d.q then
        table.insert(partes, (d.a or "?") .. tostring(d.q))
        table.insert(partes, GL.L"hecho " .. tostring(DestinoHecho(d)))
        table.insert(partes, GL.L"en diario " .. SiNo(MisionEnDiario(d.q)))
        table.insert(partes, GL.L"objetivos listos " .. SiNo(ObjetivosListos(d.q)))
        table.insert(partes, GL.L"entregada " .. SiNo(MisionCompletada(d.q)))
      elseif d.npc then
        table.insert(partes, GL.L"PNJ " .. tostring(d.npc))
      end
      Linea("  " .. table.concat(partes, " · "))
    end
    if p.comprobar then
      local c = {}
      for k, v in pairs(p.comprobar) do
        if type(v) == "table" then
          local x = {}
          for j = 1, #v do table.insert(x, tostring(v[j])) end
          v = table.concat(x, ",")
        end
        table.insert(c, tostring(k) .. "=" .. tostring(v))
      end
      table.sort(c)
      Linea(GL.L"  comprobar: " .. table.concat(c, " ") .. " -> " .. tostring(ComprobacionesHechas(p)))
    end
  end
  return table.concat(L, "\n")
end

function TextoAtascos()
  local lista = GuiaAventureroDB.atascos or {}
  if #lista == 0 then return nil end
  local partes = { GL.L"GUÍA DEL AVENTURERO · PASOS QUE NO AVANZARON (" .. #lista .. ")" }
  for i = 1, #lista do table.insert(partes, "\n#" .. i .. "  " .. lista[i]) end
  return table.concat(partes, "\n")
end

local function Atascado(orden)
  local db = GuiaAventureroDB
  db.atascos = db.atascos or {}
  if orden == "borrar" then
    db.atascos = {}
    Mensaje(GL.L"pasos apuntados borrados.")
    return
  end
  if orden == "ver" then
    local texto = TextoAtascos()
    if not texto then Mensaje(GL.L"no hay pasos apuntados. Usa /ga atascado en el paso que no avance.") return end
    local ok = pcall(MostrarInforme, texto)
    if not ok then for linea in string.gmatch(texto .. "\n", "(.-)\n") do Mensaje(linea) end end
    return
  end
  local ok, foto = pcall(FotoPaso, orden)
  if not ok then
    Mensaje(GL.L"no se pudo apuntar el paso: " .. tostring(foto))
    return
  end
  table.insert(db.atascos, foto)
  while #db.atascos > MAX_ATASCOS do table.remove(db.atascos, 1) end
  Mensaje(GL.L"paso apuntado (" .. #db.atascos .. GL.L"). /ga atascado ver los enseña para copiarlos; " ..
    GL.L"/ga atascado borrar los quita.")
  pcall(MostrarInforme, TextoAtascos())
end
GL.comandos = GL.comandos or {}
GL.comandos["atascado"] = Atascado

------------------------------------------------------------------------
end   -- 10.1.1 (C10): fin del ámbito de la sección
-- Comandos
------------------------------------------------------------------------
-- R10: los accesos explícitos a la guía deben cambiar de tamaño, no superponer ventanas.
function GL.MostrarVentanaCompletaR10()
  local db = GuiaAventureroDB
  if not frame or not db then return false end
  if (db.compacto or db.franja) and GL.PonerTamano then
    GL.PonerTamano("completo")
  else
    db.oculto = false
    frame:Show()
  end
  return true
end

SLASH_GUIAAVENTURERO1 = "/ga"
SLASH_GUIAAVENTURERO2 = "/guialeveo"   -- 9.5: el de antes sigue valiendo
SLASH_GUIAAVENTURERO3 = "/gleveo"
SlashCmdList["GUIAAVENTURERO"] = function(msg)
  if GL.GuardadosEsquemaPosterior then Mensaje(GL.avisoEsquema); return end
  msg = string.lower(msg or "")
  -- el diagnóstico va antes de comprobar que la guía cargó: es justo cuando más falta hace
  if msg == "depurar" or string.match(msg, "^depurar%s") then
    Depurar(string.match(msg, "^depurar%s*(.-)%s*$"))
    return
  end
  -- 10.1.0 (incidencias): reportar una incidencia también funciona si la ventana de la guía no cargó
  local primera = string.match(msg, "^(%S+)")
  if primera and GL.COMANDOS_SIN_VENTANA and GL.COMANDOS_SIN_VENTANA[primera] and GL.comandos[primera] then
    GL.comandos[primera](string.match(msg, "^%S+%s*(.-)%s*$"))
    return
  end
  if not frame then
    Mensaje(GL.L"la guía no se ha cargado (¿falta la carpeta Rutas?).")
    return
  end
  local db = GuiaAventureroDB
  local idRuta = string.match(msg, "^ruta%s+(%S+)")
  local palabra, resto = string.match(msg, "^(%S+)%s*(.-)$")
  -- 9.7.6: comandos quitados porque ya tienen su botón o su casilla (o hacían lo mismo que otro): se dice dónde está
  local quitado = palabra and GL.COMANDOS_QUITADOS and GL.COMANDOS_QUITADOS[palabra]
  if quitado then
    Mensaje("/ga " .. palabra .. GL.L" ya no existe" .. (quitado ~= true and (": " .. GL.L(quitado)) or "") .. ".")
  elseif palabra and GL.comandos[palabra] then
    GL.comandos[palabra](resto)
  elseif msg == "rutas" or msg == "ruta" then
    ListarRutas()
  elseif idRuta and not GL.RutaPermitida(idRuta) then
    Mensaje(GL.ingles and "Choose your faction route or a custom route." or "Elige la ruta de tu facción o una ruta propia.")
  elseif idRuta then
    db.rutaElegida = idRuta
    Mensaje(GL.L"ruta '" .. idRuta .. GL.L"' elegida. Escribe /reload para cargarla.")
  elseif msg == "nivel" then
    IrAMiNivel(); GL.MostrarVentanaCompletaR10()
  elseif msg == "sig" then
    Siguiente()
  elseif msg == "ant" then
    Anterior()
  elseif msg == "auto" then
    AlternarAuto()
  elseif msg == "flecha" then
    AlternarFlecha()
  elseif msg == "talentos" then
    GL.MostrarVentanaCompletaR10(); AbrirModo("talentos")
  elseif msg == "oficios" or msg == "profesiones" then
    GL.MostrarVentanaCompletaR10(); AbrirModo("oficios")
  elseif msg == "preparar" then
    ui.prepForzada = true
    GL.MostrarVentanaCompletaR10(); AbrirModo("guia")
  elseif msg == "ignorados" then
    local n = 0
    for _ in pairs(type(db.ignorados) == "table" and db.ignorados or {}) do n = n + 1 end
    db.ignorados, db.pospuestos = nil, nil
    Mensaje(n == 0 and GL.L"no tienes objetivos ignorados." or (n .. GL.L" objetivos ignorados vuelven a contar (y nada queda pospuesto)."))
    ProgramarSync()
  elseif msg == "automatismos" then
    if GL.AbrirAutomatismos then GL.AbrirAutomatismos() end
  elseif msg == "personaje" then
    GL.MostrarVentanaCompletaR10(); AbrirModo("personaje")
  elseif msg == "exploracion" or msg == "exploración" then
    GL.MostrarVentanaCompletaR10(); AbrirModo("exploracion")
  elseif msg:match("^idioma") or msg:match("^language") then   -- 9.3.5
    if GL.ComandoIdioma then GL.ComandoIdioma(msg:match("^%S+%s+(%S+)")) end
  elseif msg == "reset" then
    db.pos = nil; db.posFlecha = nil; db.tam = nil
    frame:ClearAllPoints(); frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    frame:SetWidth(ANCHO); frame:SetHeight(ALTO)
    flecha:ClearAllPoints(); flecha:SetPoint("TOP", UIParent, "TOP", 0, -120)
    for i = 1, #GL.alReiniciar do pcall(GL.alReiniciar[i]) end
    -- Restablecer ventanas no significa reiniciar la ruta ni su paso manual.
    if GL.PonerTamano then GL.PonerTamano("completo")
    else frame:Show(); db.oculto = false end
    if GL.AplicarAjustes then GL.AplicarAjustes() end
    Mensaje(GL.L"ventanas reiniciadas.")
  elseif msg == "ayuda" then
    Mensaje(GL.L"/ga (mostrar/ocultar), nivel, sig, ant, auto, flecha, talentos, oficios, compacto, opciones, " ..
      "hechizos, misiones, instructor, autohechizos, autorecetas, ponertalentos, autotalentos, marca, minimapa, novedades, rutas, depurar, atascado, comprobar, perfil, compatibilidad, tutorial, compartir, memoria, franja, tamano, reset")
  else
    GL.AlternarVentana()
  end
end

-- rc2 (Q32): solo la posición y el tamaño de serie de la ventana principal. No toca la flecha, la ruta, el progreso,
-- los guardados ni el modo (completa, compacta o franja).
function GL.RestablecerVentanaRC2()
  local db = GuiaAventureroDB
  if type(db) ~= "table" or not frame then return false end
  db.pos = nil; db.tam = nil
  frame:ClearAllPoints(); frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
  frame:SetWidth(ANCHO); frame:SetHeight(ALTO)
  return true
end
------------------------------------------------------------------------
do   -- 10.1.1 (C10): ámbito de la sección
-- Lo que usan los demas archivos del addon
------------------------------------------------------------------------
-- Modo discreto: oculta temporalmente la guia y la flecha durante combate.
-- Solo restaura los elementos que estaban visibles antes del combate.
local discretoCombate = { activo = false, ventana = false, flecha = false }
function GL.ModoDiscretoCombate(enCombate)
  local db = GuiaAventureroDB or {}
  if enCombate then
    if db.discretoCombate ~= true then return end
    if discretoCombate.activo then return end
    discretoCombate.activo = true
    discretoCombate.ventana = frame and frame:IsShown() or false
    discretoCombate.flecha = flecha and flecha:IsShown() or false
    if discretoCombate.ventana then frame:Hide() end
    if discretoCombate.flecha then flecha:Hide() end
  else
    if not discretoCombate.activo then return end
    discretoCombate.activo = false
    if discretoCombate.ventana and frame and not db.oculto and not db.compacto and not db.franja then frame:Show() end
    if discretoCombate.flecha and flecha and db.flecha ~= false then flecha:Show() end
    discretoCombate.ventana, discretoCombate.flecha = false, false
  end
end

-- Muestra u oculta la ventana (Opciones.lua la cambia para el modo compacto).
function GL.AlternarVentana()
  if not frame then return end
  local db = GuiaAventureroDB
  if frame:IsShown() or (discretoCombate.activo and discretoCombate.ventana and not db.oculto) then
    frame:Hide(); db.oculto = true
  else
    frame:Show(); db.oculto = false
  end
end

-- 7.9.2: hace que un panel se pueda desplazar cuando no cabe en la ventana.
-- El panel pasa a ser el hijo de un ScrollFrame con sus mismos anclajes; su pantalla dice cuánto alto necesita
-- con :Ajustar(alto). Si cabe, no sale barra; si no, sale una barra fina a la derecha (rueda o arrastrar).
function GL.Desplazable(panel)
  local padre = panel:GetParent()
  local puntos = {}
  for i = 1, (panel:GetNumPoints() or 0) do puntos[i] = { panel:GetPoint(i) } end
  local sf = CreateFrame("ScrollFrame", nil, padre)
  for _, pt in ipairs(puntos) do sf:SetPoint(pt[1], pt[2], pt[3], pt[4], pt[5]) end
  if sf.SetClipsChildren then sf:SetClipsChildren(true) end
  panel:ClearAllPoints()
  panel:SetParent(sf)
  sf:SetScrollChild(panel)
  panel:SetPoint("TOPLEFT", sf, "TOPLEFT", 0, 0)

  local barra = CreateFrame("Frame", nil, padre)
  barra:SetPoint("TOPLEFT", sf, "TOPRIGHT", 2, 0)   -- 10.0.1: con el margen de 8 px no toca el borde
  barra:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", 2, 0)
  barra:SetWidth(4)
  local fondo = barra:CreateTexture(nil, "BACKGROUND")
  fondo:SetAllPoints(barra)
  fondo:SetColorTexture(1, 1, 1, 0.08)
  local pulgar = CreateFrame("Frame", nil, barra)
  pulgar:SetWidth(4)
  local tono = pulgar:CreateTexture(nil, "ARTWORK")
  tono:SetAllPoints(pulgar)
  local a = (GL.COLOR and GL.COLOR.acento) or { 0.4, 0.67, 0.94 }
  tono:SetColorTexture(a[1] or 0.4, a[2] or 0.67, a[3] or 0.94, 0.9)
  barra:Hide()

  local d = { sf = sf, barra = barra, necesario = 0, pos = 0 }
  panel.desp103 = d   -- 10.2.4: la vista nueva mueve el panel entero, con su barra
  local function Rango() return math.max(0, d.necesario - (sf:GetHeight() or 0)) end
  local function Colocar()
    local h, r = sf:GetHeight() or 0, Rango()
    d.pos = math.max(0, math.min(d.pos, r))
    sf:SetVerticalScroll(d.pos)
    if r > 0 and h > 0 and panel:IsShown() then
      local c = (GL.COLOR and GL.COLOR.acento) or a
      tono:SetColorTexture(c[1] or 0.4, c[2] or 0.67, c[3] or 0.94, 0.9)   -- sigue al tema
      local alto = math.max(20, h * h / d.necesario)
      pulgar:SetHeight(alto)
      pulgar:ClearAllPoints()
      pulgar:SetPoint("TOP", barra, "TOP", 0, -((h - alto) * d.pos / r))
      barra:Show()
    else
      barra:Hide()
    end
  end
  function d:Ajustar(necesario)
    d.necesario = math.ceil(necesario or 0)
    panel:SetWidth(math.max(1, sf:GetWidth() or 1))
    panel:SetHeight(math.max(sf:GetHeight() or 1, d.necesario))
    Colocar()
  end
  function d:Arriba() d.pos = 0; Colocar() end
  sf:EnableMouseWheel(true)
  sf:SetScript("OnMouseWheel", function(_, delta) d.pos = d.pos - delta * 40; Colocar() end)
  sf:SetScript("OnSizeChanged", function() d:Ajustar(d.necesario) end)
  pulgar:EnableMouse(true)
  pulgar:SetScript("OnMouseDown", function()
    local _, y0 = GetCursorPosition()
    local escala, p0 = barra:GetEffectiveScale(), d.pos
    pulgar:SetScript("OnUpdate", function()
      if not IsMouseButtonDown("LeftButton") then pulgar:SetScript("OnUpdate", nil); return end
      local _, y = GetCursorPosition()
      local h = sf:GetHeight() or 1
      local libre = math.max(1, h - pulgar:GetHeight())
      d.pos = p0 + (y0 - y) / escala * Rango() / libre
      Colocar()
    end)
  end)
  -- el ScrollFrame se ve y se esconde con su panel, para no quitar la rueda a las otras pantallas
  hooksecurefunc(panel, "Show", function() sf:Show(); Colocar() end)
  hooksecurefunc(panel, "Hide", function() sf:Hide(); barra:Hide() end)
  if not panel:IsShown() then sf:Hide() end
  return d
end

-- 7.9.1: engancha una función al tooltip de objetos sin romper el archivo que la pide.
-- Prueba OnTooltipSetItem y, si el cliente no lo tiene, TooltipDataProcessor. Lo que falle queda en el informe.
GL.erroresCarga = GL.erroresCarga or {}
do
  (function()
  local registrados = setmetatable({}, { __mode = "k" })
  local function Publico(v)
    if type(issecretvalue) ~= "function" then return true end
    local ok, secreto = pcall(issecretvalue, v)
    return ok and not secreto
  end
  -- Comprobar el contenido real, no solo el enlace: el mismo objeto puede
  -- volver a mostrarse en un tooltip reconstruido o limpiado por otro addon.
  local function TieneSeccion(t, cabecera, prefijo)
    if type(cabecera) ~= "string" or not Publico(cabecera) or cabecera == "" then return false end
    if type(t.GetName) ~= "function" or type(t.NumLines) ~= "function" then return false end
    local nombre, n = t:GetName(), t:NumLines()
    if not Publico(nombre) or not Publico(n) or type(nombre) ~= "string" or type(n) ~= "number" or n < 0 or n > 256 then return false end
    for i = 1, n do
      local linea = _G[nombre .. "TextLeft" .. i]
      local texto = linea and linea.GetText and linea:GetText()
      if Publico(texto) and type(texto) == "string" and (texto == cabecera or (prefijo and texto:sub(1, #cabecera + 2) == cabecera .. "  ")) then return true end
    end
    return false
  end
  function GL.EngancharTooltipObjeto(fn, nombre, cabecera, prefijo)
    if type(fn) ~= "function" then return false end
    if registrados[fn] then return true end
    local ocupado = false
    local function Ejecutar(t)
      if ocupado or not t or t ~= GameTooltip then return end
      ocupado = true
      local bien, err = pcall(function()
        local titulo = type(cabecera) == "function" and cabecera() or cabecera
        if not TieneSeccion(t, titulo, prefijo) then fn(t) end
      end)
      ocupado = false
      if not bien and GL.Fallo then pcall(GL.Fallo, nombre or "tooltip", err) end
    end
    local ok, resultado = false, nil
    local t = GameTooltip
    if t and type(t.HasScript) == "function" and type(t.HookScript) == "function" then
      local okH, tiene = pcall(t.HasScript, t, "OnTooltipSetItem")
      if okH and Publico(tiene) and (tiene == true or tiene == 1) then
        ok, resultado = pcall(t.HookScript, t, "OnTooltipSetItem", Ejecutar)
      end
    end
    ok = ok and Publico(resultado) and resultado ~= false
    if not ok and TooltipDataProcessor and type(TooltipDataProcessor.AddTooltipPostCall) == "function" and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item ~= nil then
      ok, resultado = pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, Ejecutar)
      ok = ok and Publico(resultado) and resultado ~= false
    end
    if ok then registrados[fn] = true
    else
      local aviso = (nombre or "tooltip") .. GL.L": el juego no deja ampliar el tooltip de objetos"
      for _, texto in ipairs(GL.erroresCarga) do if texto == aviso then return false end end
      table.insert(GL.erroresCarga, aviso)
    end
    return ok
  end
  end)()
end
GL.MostrarInforme, GL.InformeDiagnostico, GL.TextoAtascos, GL.FotoPaso = MostrarInforme, InformeDiagnostico, TextoAtascos, FotoPaso   -- 9.1
GL.SeccionPorNivel, GL.PuedeSaltar, GL.Sincronizar = SeccionPorNivel, PuedeSaltar, Sincronizar   -- 9.1
GL.Marcar, GL.Marcado = Marcar, Marcado   -- 9.1
GL.colores = { AZUL = AZUL, AMARILLO = AMARILLO, VERDE = VERDE, GRIS = GRIS, BLANCO = BLANCO, FIN = FIN }
GL.COLOR = COLOR
GL.LADO = LADO   -- 9.0: Barra9.lua añade Grupo y Buscar
GL.COLORES_DIST = { cerca = { 0.25, 0.85, 0.35 }, medio = { 1, 0.82, 0.2 }, lejos = { 1, 0.40, 0.33 } }   -- 9.0
GL.PROXIMA = GL.L"|cffff9933Próxima actualización:|r "   -- 7.4: partes aún sin completar (datos pendientes)
GL.TEMAS, GL.BuscarTema = TEMAS, BuscarTema
GL.PorTema = PorTema
-- Opciones cambia el tema al momento: se guarda, se cambian los colores y se repinta todo lo creado.
GL.CambiarTema = function(id)
  local t = AplicarTema(id)
  if type(GuiaAventureroDB) == "table" then GuiaAventureroDB.tema = t.id end
  GL.temaActivo = t.id
  for i = 1, #alCambiarTema do
    local ok, err = pcall(alCambiarTema[i])
    if not ok and GL.Fallo("tema", err) then Mensaje(GL.L"error al repintar el tema: " .. tostring(err)) end
  end
  if frame then Refrescar() end
end
-- 10.0.1 (C6): la Guía clara, la compacta y la franja también siguen el «Tamaño del texto del paso» (del 80 al 150 %);
-- antes solo lo seguía el paso clásico. Al 100 % no se toca ninguna fuente.
function GL.FactorTexto()
  local f = tonumber(GuiaAventureroDB and GuiaAventureroDB.tamTexto) or 1
  if f ~= f or f < 0.8 then f = (f == f and f < 0.8) and 0.8 or 1 elseif f > 1.5 then f = 1.5 end
  return f
end
-- Pone a un texto su tamaño por el factor y devuelve el tamaño que queda (base: el de su plantilla).
function GL.EscalarFuente(fs, base)
  if not (fs and fs.GetFont and fs.SetFont) then return base end
  local f = GL.FactorTexto()
  if f == 1 and not fs._tamGA and not fs._pendienteTamGA then return base end
  local fuente, tam, o = fs:GetFont()
  fs._baseGA = fs._baseGA or tonumber(tam) or base
  local nuevo = math.floor(fs._baseGA * f + 0.5)
  if fs._tamGA ~= nuevo or fs._pendienteTamGA then
    -- R7: pcall exitoso no implica que SetFont haya aceptado el cambio.
    if tonumber(tam) == nuevo then
      fs._tamGA, fs._pendienteTamGA = nuevo, nil
    elseif fuente then
      local ok, puesto = pcall(fs.SetFont, fs, fuente, nuevo, o)
      local _, real = fs:GetFont()
      if ok and puesto ~= false and tonumber(real) == nuevo then
        fs._tamGA, fs._pendienteTamGA = nuevo, nil
      else
        fs._pendienteTamGA = true
      end
    else
      fs._pendienteTamGA = true
    end
  end
  return math.floor((base or fs._baseGA) * f + 0.5)
end
-- Opciones cambia el tamano del texto del paso sin recargar.
GL.AplicarTamTexto = function(fuente, opciones)
  if not ui.pasoTexto then return false end
  if fuente == nil then fuente, opciones = ui.fuentePaso, ui.opcionesPaso end
  if type(fuente) ~= "string" or fuente == "" then return false end
  local ok, puesto = pcall(ui.pasoTexto.SetFont, ui.pasoTexto, fuente, TamTextoPaso(), opciones)
  if not ok or puesto == false then return false end
  ui.fuentePaso, ui.opcionesPaso = fuente, opciones
  if frame then Refrescar() end   -- 10.0.1: también la compacta y la franja (Refrescar ya no repinta la grande cerrada)
  return true
end
GL.ICONO_ACCION, GL.ICONO_HECHO, GL.ICONO_LUGAR, GL.INTERROGANTE = ICONO_ACCION, ICONO_HECHO, ICONO_LUGAR, INTERROGANTE
GL.RUTA_FLECHA, GL.BLANCO8, GL.BORDE_VENTANA, GL.AUTOR = RUTA_FLECHA, BLANCO8, BORDE_VENTANA, AUTOR
GL.MARGEN, GL.ARRIBA, GL.ABAJO, GL.ALTO_SUB = MARGEN, ARRIBA, ABAJO, ALTO_SUB
GL.ANCHO_SERIE, GL.ALTO_SERIE = ANCHO, ALTO   -- 10.0.1
GL.PosicionJugador, GL.Vector = PosicionJugador, Vector
GL.AUTOMATISMOS = AUTOMATISMOS
-- 6.2: desvío (la flecha va a un destino sin cambiar de paso) y saltar al paso de un destino
GL.DesvioActual = function() return destinoExtra end
GL.SeguirDesvio = function(d)
  if d ~= nil and not GL.CoordenadasDestinoR10(d) then return false end
  destinoExtra = d
  if frame then Refrescar() end
  return true
end
GL.AbrirProfesion976 = function(skill)
  if not (RUTA and RUTA.profesiones and GuiaAventureroDB) then return end
  for i,prof in ipairs(RUTA.profesiones) do
    if prof.skill==skill and not prof.vacia then GuiaAventureroDB.profesion=i; GuiaAventureroDB.profesionSkill=skill; AbrirModo("oficios"); return true end
  end
  if GL.MostrarInforme then GL.MostrarInforme(GL.L"Esta profesión no está aprendida por tu personaje. Consulta su guía en Biblioteca.") end
  return false
end
GL.IrAPaso = function(s, p, i)
  local db = GuiaAventureroDB
  db.seccion, db.paso, db.destino = s, p, i or 1
  db.destinoR36=nil
  destinoExtra = nil
  GL.BloqueoPasoR09(PuedeSaltar(s, p) and (s .. ":" .. p) or false)   -- como al ir a mano con Anterior
  if frame then GL.MostrarVentanaCompletaR10(); AbrirModo("guia") end
end
-- 9.1: mover la guía a un paso sin abrir la ventana (Recalcular.lua); la sincronización sigue luego como siempre
GL.SaltarA = function(s, p, i)
  local db = GuiaAventureroDB
  if not (RUTA and RUTA.secciones[s] and RUTA.secciones[s].pasos[p]) then return false end
  db.seccion, db.paso, db.destino = s, p, i or 1
  db.destinoR36=nil
  destinoExtra = nil
  GL.BloqueoPasoR09(false)
  ProgramarSync()
  return true
end
GL.ui = ui
GL.Mensaje, GL.Colorear, GL.Seguro, GL.Mostrar, GL.Rango = Mensaje, Colorear, Seguro, Mostrar, Rango
GL.MaterialesPaso = MaterialesPaso   -- 9.0
GL.Color, GL.Caja, GL.PonerIcono, GL.Texto, GL.UnaLinea, GL.Ayuda = Color, Caja, PonerIcono, Texto, UnaLinea, Ayuda
GL.Sombra, GL.Acento, GL.Marco4 = Sombra, Acento, Marco4
GL.CrearBoton, GL.CrearMarcoIcono, GL.CrearBarra, GL.Alto = CrearBoton, CrearMarcoIcono, CrearBarra, Alto
GL.PasoActual, GL.DestinoActual, GL.DestinoHecho, GL.EstadoPaso = PasoActual, DestinoActual, DestinoHecho, EstadoPaso
GL.ProgresoDestino, GL.MisionEnDiario, GL.MisionCompletada = ProgresoDestino, MisionEnDiario, MisionCompletada
GL.ObjetivosListos = ObjetivosListos   -- 9.7.4: ventana compacta
GL.HechizoConocido, GL.NivelProfesion = HechizoConocido, NivelProfesion
GL.NumSecciones, GL.PosicionEnRuta = NumSecciones, PosicionEnRuta
GL.ClaveDestino, GL.PasoDespues = ClaveDestino, PasoDespues   -- 8.8
GL.Refrescar, GL.ProgramarRefresco, GL.ProgramarSync = Refrescar, ProgramarRefresco, ProgramarSync
GL.Siguiente, GL.Anterior, GL.IrAMiNivel, GL.AbrirModo = Siguiente, Anterior, IrAMiNivel, AbrirModo
function GL.HechosSeccion103(n)   -- pasos hechos y pasos de una sección (lo ya calculado por PasosHechos)
  local ini, h = cachePasos.inicios and cachePasos.inicios[n], cachePasos.prefijoH
  local sec = RUTA.secciones[n]
  if not (ini and h and sec) then return nil end
  local fin = ini + #sec.pasos
  return (h[fin] or 0) - (h[ini] or 0), #sec.pasos
end
GL.PasosHechos = PasosHechos   -- 10.0.1: barra de la ruta de la ventana compacta
GL.AlternarFlecha, GL.AlternarAuto = AlternarFlecha, AlternarAuto

end   -- 10.1.1 (C10): fin del ámbito de la sección
