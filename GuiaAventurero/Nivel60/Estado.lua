-- Nivel60/Estado.lua (10.1.0 · F01): estado del personaje para el contenido de nivel máximo.
-- Módulo aislado: no lee ni escribe el progreso de la ruta (seccion, paso, destino, marcas) ni toca el motor de leveo.
-- Tres estados:
--   "leveo"  nivel 1-59: la guía de siempre.
--   "ruta60" nivel 60 que ha elegido seguir la ruta de leveo (misiones que le quedan).
--   "final60" nivel 60 en modo contenido final (por defecto al 60).
-- Lo que se guarda va en GuiaAventureroDB.n60 (por personaje). Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L

local N = GL.N60 or {}
GL.N60 = N
N.VERSION = GL.VERSION
N.NIVEL_MAX = 60              -- WoW Forever: tope 60. No se toma de GetMaxPlayerLevel (solo se anota en el diagnóstico).
N.ESQUEMA = 1
N.alCambiar = N.alCambiar or {}   -- funciones (nuevo, anterior) al cambiar de estado

local MODOS = { auto = true, ruta = true, final = true }
local ORIGENES = { subida = true, instalacion = true, migracion = true }

local function Num(v)
  if GL.Seguro then v = GL.Seguro(v) end
  if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
  return v
end

function N.Nivel()
  local ok, n = pcall(UnitLevel or function() return nil end, "player")
  n = ok and Num(n)
  if not n or n < 1 or n % 1 ~= 0 then return nil end
  return n
end

-- N60-03: identificador válido de objetivo: número finito, entero y entre 1 y 2^31-1 (nada de NaN, infinitos,
-- negativos, decimales ni textos)
function N.IdValido(v)
  return type(v) == "number" and v == v and v >= 1 and v <= 2147483647 and v % 1 == 0
end

-- Tabla guardada del personaje; se repara sin perder nada que sea válido. Devuelve nil si aún no hay guardados.
function N.Datos()
  local db = GuiaAventureroDB
  if type(db) ~= "table" or GL.GuardadosEsquemaPosterior or GL.EsquemaFuturo(db) then return nil end
  local t = db.n60
  if type(t) ~= "table" then
    if t ~= nil then db.n60Reparado = tostring(t) end
    t = {}
    db.n60 = t
  end
  if t.esquema ~= N.ESQUEMA then t.esquema = N.ESQUEMA end
  if not MODOS[t.modo] then t.modo = "auto" end
  if t.origen ~= nil and not ORIGENES[t.origen] then t.origen = nil end
  if type(t.objetivos) ~= "table" then t.objetivos = {} end
  if t.activo ~= nil and not N.IdValido(t.activo) then t.activo = nil end
  if not N.IdValido(t.sigId) then t.sigId = 1 end   -- N60-01/03: el contador se ajusta luego a los objetivos que haya
  return t
end

-- Estado calculado (no se guarda: siempre sale del nivel real y de la preferencia).
function N.Estado()
  local n = N.Nivel()
  if not n or n < N.NIVEL_MAX then return "leveo" end
  local t = N.Datos()
  if t and t.modo == "ruta" then return "ruta60" end
  return "final60"
end
function N.Activo() return N.Estado() == "final60" end
function N.AlMaximo() local n = N.Nivel(); return n ~= nil and n >= N.NIVEL_MAX end

local ultimo
local function Avisar(motivo)
  local nuevo = N.Estado()
  if nuevo == ultimo then return end
  local anterior = ultimo
  ultimo = nuevo
  for i = 1, #N.alCambiar do
    local ok, e = pcall(N.alCambiar[i], nuevo, anterior, motivo)
    if not ok and GL.Fallo then GL.Fallo("N60 alCambiar", e) end
  end
  if anterior ~= nil and GL.Refrescar and GL.frame then pcall(GL.Refrescar) end
end
N.Recalcular = Avisar

-- Preferencia del jugador: "auto" (al 60, contenido final), "ruta" (sigue la ruta) o "final".
function N.PonerModo(m)
  if not MODOS[m] then return false end
  local t = N.Datos()
  if not t then return false end
  t.modo = m
  Avisar("modo")
  return true
end
function N.Modo() local t = N.Datos(); return t and t.modo or "auto" end

-- Origen del nivel 60 (solo informativo, para el diagnóstico y los textos de bienvenida).
local habiaGuardados      -- lo que había en GuiaAventureroDB antes de que el addon lo prepare
local function FijarOrigen(origen)
  local t = N.Datos()
  if not t or t.origen then return end
  t.origen = origen
  t.llegada = (time and time()) or nil
end

local function AlEntrar()
  local t = N.Datos()
  if not t then return end
  local n = N.Nivel()
  if n and n < N.NIVEL_MAX then
    t.vistoLeveo = true
  elseif n then
    if t.vistoLeveo then FijarOrigen("subida")
    elseif habiaGuardados then FijarOrigen("migracion")
    else FijarOrigen("instalacion") end
  end
  if GetMaxPlayerLevel then
    local ok, m = pcall(GetMaxPlayerLevel)
    N.maxCliente = ok and Num(m) or nil
  end
  Avisar("entrar")
end

local function AlSubir(nuevoNivel)
  local n = math.max(Num(nuevoNivel) or 0, N.Nivel() or 0)
  local t = N.Datos()
  if not t then return end
  if n >= N.NIVEL_MAX then
    FijarOrigen("subida")
    if not t.bienvenida and GL.Mensaje then
      t.bienvenida = true
      GL.Mensaje(L"nivel 60: la Guía pasa al modo de contenido final. Tu ruta de leveo se conserva tal cual y puedes seguirla cuando quieras (Opciones o la tarjeta de la Guía).")
    end
  else
    t.vistoLeveo = true
  end
  Avisar("subida")
end

local f = GL.MarcoInicio(CreateFrame("Frame"))
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:SetScript("OnEvent", function(_, ev, a)
  if ev == "ADDON_LOADED" then
    if a == "GuiaAventurero" then
      -- antes de PLAYER_LOGIN (cuando el addon prepara sus guardados): ¿venía de una versión anterior?
      local db = GuiaAventureroDB
      habiaGuardados = type(db) == "table" and (type(db.ruta) == "string" or db.seccion ~= nil)
    end
  elseif ev == "PLAYER_LOGIN" then
    if C_Timer and C_Timer.After then C_Timer.After(0, function() pcall(AlEntrar) end) else pcall(AlEntrar) end
  elseif ev == "PLAYER_LEVEL_UP" then
    -- UnitLevel puede ir un instante por detrás del evento: se usa el mayor de los dos y se repite al momento
    pcall(AlSubir, a)
    if C_Timer and C_Timer.After then C_Timer.After(1, function() pcall(Avisar, "subida") end) end
  end
end)

-- Ajuste en Opciones › General (sin ventanas ni atajos nuevos)
GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "modo60", "Al llegar al 60",
  "Contenido final: la Guía, la compacta y la franja enseñan tus objetivos de nivel 60. Seguir la ruta: la guía de leveo de siempre, para terminar las misiones que te queden. No cambia tu progreso.",
  function() return N.Modo() == "ruta" and "ruta" or "auto" end,
  function(v) N.PonerModo(v == "ruta" and "ruta" or "auto") end,
  pestana = "general", opciones = { { "auto", "Nivel 60" }, { "ruta", "Ruta" } } })

-- F08: tarjetas de la Guía que se pueden ocultar (por personaje, en n60.ocultas). El objetivo siempre se ve.
N.TARJETAS = { { "personaje", "Nivel 60: tarjeta de personaje", "Equipo de antes de banda, rangos, talentos y misiones de clase." },
  { "mazmorras", "Nivel 60: tarjeta de mazmorras y bandas", "Mazmorras y bandas de nivel 60 con filtros de equipo útil, misiones y acceso." },
  { "profesiones", "Nivel 60: tarjeta de profesiones", "Tus profesiones al máximo o por subir, recolección, especialización y recetas leídas." },
  { "reputaciones", "Nivel 60: tarjeta de reputaciones", "Las reputaciones por subir, con los puntos que faltan y las recompensas de la guía." },
  { "oro", "Nivel 60: tarjeta de oro, cuenta y colección", "Saldo y sesión, personajes registrados y colección." } }
function N.Oculta(k)
  local d = N.Datos()
  return d ~= nil and type(d.ocultas) == "table" and d.ocultas[k] == true
end
function N.PonerOculta(k, v)
  local d = N.Datos(); if not d then return end
  if type(d.ocultas) ~= "table" then d.ocultas = {} end
  d.ocultas[k] = v and true or nil
  if GL.Refrescar then pcall(GL.Refrescar) end
end
-- se ve solo en modo nivel 60 y si no está oculta
function N.TarjetaVisible(k) return N.Activo() and not N.Oculta(k) end
for _, x in ipairs(N.TARJETAS) do
  local k = x[1]
  table.insert(GL.ajustesInterfaz, { "n60_" .. k, x[2], x[3],
    function() return not N.Oculta(k) end, function(v) N.PonerOculta(k, not v) end, pestana = "general" })
end

-- Diagnóstico: /ga nivel60
GL.comandos = GL.comandos or {}
GL.comandos["nivel60"] = function()
  local t = N.Datos() or {}
  if not GL.Mensaje then return end
  local nObj = 0
  for _ in pairs(t.objetivos or {}) do nObj = nObj + 1 end
  GL.Mensaje(L"nivel 60: " .. N.Estado() .. " · " .. L"modo " .. tostring(t.modo) .. " · " .. L"origen " .. tostring(t.origen or "-") ..
    " · " .. L"objetivos " .. nObj .. (N.maxCliente and (" · max " .. N.maxCliente) or ""))
end
