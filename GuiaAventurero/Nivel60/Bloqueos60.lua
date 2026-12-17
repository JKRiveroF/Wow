-- Nivel60/Bloqueos60.lua (10.1.0 · Alpha 8, A02-060/061/062): bloqueo semanal de bandas, solo lectura.
-- Pide la lista al servidor (RequestRaidInfo, como mucho cada 5 minutos y solo en modo contenido final) y la lee
-- cuando llega UPDATE_INSTANCE_INFO con GetNumSavedInstances/GetSavedInstanceInfo, si el cliente las tiene.
-- Tres estados por banda, nunca inventados:
--   · «bloqueada»: el servidor la lista con bloqueo vigente (jefes derrotados y reinicio según el servidor).
--   · «libre»: hubo una respuesta completa (todas las filas legibles) a una petición propia que no falló,
--     y la banda no aparece. Una respuesta completa sustituye los bloqueos guardados (Alpha 9, N60-17…20).
--   · nil (desconocido): sin API, sin respuesta, lectura con errores o nombre que no se puede emparejar.
-- No usa el registro de combate ni el ID de GetInstanceInfo (identifica el tipo de instancia, no el bloqueo).
-- El último dato confirmado se guarda por personaje con su fecha (GuiaAventureroDB.n60.bloqueos); un fallo de
-- lectura no lo borra ni se toma como reinicio. No toca el progreso de Mazmorras9.lua. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local N = GL.N60
local B = {}
N.Bloqueos = B
local PEDIR_CADA = 300

local function Ahora() return (time and time()) or nil end
local function Num(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
local function Norma(s)
  if type(s) ~= "string" then return nil end
  s = s:lower():gsub("[%s%p]", "")
  return s ~= "" and s or nil
end

local ultimaPeticion, respuesta, pedida = nil, nil, false
-- respuesta = { t = tiempo, lista = { [nombreNormalizado] = { nombre, jefes, total, finaliza } } }

local function Guardadas()
  local d = N.Datos and N.Datos()
  if not d then return nil end
  if type(d.bloqueos) ~= "table" then d.bloqueos = {} end
  return d.bloqueos
end

-- Alpha 11 (A02): jefes de un bloqueo con GetSavedInstanceEncounterInfo si existe. muerto = true / false / nil.
-- Como mucho 20 jefes por banda; un error deja ese jefe «sin confirmar».
function B.Encuentros(i, total)
  if type(GetSavedInstanceEncounterInfo) ~= "function" or not Num(total) or total < 1 then return nil end
  local l = {}
  for j = 1, math.min(total, 20) do
    local ok, nombre, _, muerto = pcall(GetSavedInstanceEncounterInfo, i, j)
    l[j] = { n = (ok and type(nombre) == "string" and nombre ~= "") and nombre or nil,
      muerto = (ok and (muerto == true or muerto == false)) and muerto or nil }
  end
  return l
end

-- Lee todos los bloqueos. nil si la API falla; si alguna fila no se puede interpretar, completa = false
-- (una respuesta parcial no sirve para decir «libre», N60-17). Una fila de mazmorra confirmada (esBanda false)
-- no se aplica; una fila con nombre vacío, estado de bloqueo dudoso o reinicio ilegible deja la lectura parcial.
function B.Leer()
  if type(GetNumSavedInstances) ~= "function" or type(GetSavedInstanceInfo) ~= "function" then return nil end
  local ok, n = pcall(GetNumSavedInstances)
  if not ok or not Num(n) or n < 0 or n % 1 ~= 0 or n > 200 then return nil end
  local lista, t, completa = {}, Ahora(), true
  for i = 1, n do
    local r = { pcall(GetSavedInstanceInfo, i) }
    if not r[1] then return nil end
    local nombre, _, reinicio, _, bloqueada, extendida, _, esBanda, _, _, total, jefes = unpack(r, 2, 13)
    local k = Norma(nombre)
    if esBanda == false then
      -- mazmorra confirmada: no es un bloqueo de banda
    elseif not k or esBanda ~= true then
      completa = false
    elseif bloqueada == true or extendida == true then
      if Num(reinicio) and reinicio > 0 and t then
        lista[k] = { nombre = nombre, jefes = Num(jefes) and jefes or nil, total = Num(total) and total or nil,
          finaliza = t + reinicio, encuentros = B.Encuentros(i, total) }
      else
        completa = false
      end
    elseif bloqueada ~= false or type(extendida) ~= "boolean" then
      completa = false             -- estado de bloqueo o de extensión desconocido (A9 seguimiento N60-17)
    end
  end
  return { t = t, lista = lista, completa = completa }
end

-- Intento limitado a uno cada 5 minutos; solo una petición que no falla acredita la respuesta siguiente (N60-18).
function B.Pedir(forzar)
  if not N.Activo or not N.Activo() then return end
  if type(RequestRaidInfo) ~= "function" then return end
  local t = Ahora()
  if not forzar and ultimaPeticion and t and t - ultimaPeticion < PEDIR_CADA then return end
  ultimaPeticion = t
  local ok = pcall(RequestRaidInfo)
  pedida = ok and true or false
  -- Alpha 10 (seguimiento N60-18): una consulta fallida deja de acreditar «libre»; los bloqueos guardados siguen.
  if not ok then respuesta = nil end
end

-- Al llegar la respuesta: solo se acepta tras una petición nuestra válida.
local function Recibir()
  local r = B.Leer()
  if not r then return end            -- fallo de lectura: se conserva lo anterior
  if not pedida then return end       -- sin petición válida no sabemos si la lista está completa
  pedida = false
  respuesta = r
  local g = Guardadas()
  if g then
    if r.completa then
      -- N60-20: una respuesta completa y válida sustituye lo guardado (los bloqueos ausentes ya no existen)
      for k in pairs(g) do g[k] = nil end
    end
    for k, v in pairs(r.lista) do g[k] = { nombre = v.nombre, jefes = v.jefes, total = v.total, finaliza = v.finaliza, visto = r.t, encuentros = v.encuentros } end
  end
  if N.Activo() and GL.Refrescar and GL.frame and GL.frame.IsShown and GL.frame:IsShown() then pcall(GL.Refrescar) end
end
B._Recibir = Recibir

-- Claves de una banda: nombre traducido, nombre inglés y clave, sin depender de huecos (N60-19).
local function Claves(e)
  local claves, vistas = {}, {}
  for _, s in ipairs({ "nombre", "ing", "clave" }) do
    local k = Norma(e[s])
    if k and not vistas[k] then vistas[k] = true; claves[#claves + 1] = k end
  end
  return claves
end

-- Claves de todas las bandas del catálogo de la guía (para saber si una fila bloqueada se ha identificado).
local function Conocidas(e)
  local k = {}
  local datos = GL.D94 and GL.D94.bandas
  if type(datos) == "table" then
    for _, b in ipairs(datos) do
      if type(b) == "table" then
        for _, v in ipairs(Claves({ nombre = b.n, ing = b.ing, clave = b.clave })) do k[v] = true end
        if GL.L and b.n then local ok, tr = pcall(GL.L, b.n); if ok then local v = Norma(tr); if v then k[v] = true end end end
      end
    end
  end
  for _, v in ipairs(Claves(e)) do k[v] = true end
  return k
end
-- «Libre» caduca a los 15 minutos de la respuesta, aunque no haya otra consulta.
local CADUCA_LIBRE = 900

-- Estado de una banda de la lista de Mazmorras60 (e.nombre traducido, e.ing, e.clave).
-- Devuelve "bloqueada", info | "libre" | nil
function B.Estado(e)
  if type(e) ~= "table" then return nil end
  local claves = Claves(e)
  if #claves == 0 then return nil end
  local t = Ahora()
  local function Vigente(v) return type(v) == "table" and not (v.finaliza and t and t >= v.finaliza) and v end
  if respuesta then
    for _, k in ipairs(claves) do
      local v = respuesta.lista[k]
      if v then
        if not Vigente(v) then return nil end   -- ya ha pasado el reinicio: pedir otra vez
        return "bloqueada", v
      end
    end
    if respuesta.completa and respuesta.t and t and t - respuesta.t < CADUCA_LIBRE then
      -- Alpha 10 (seguimiento N60-19): una fila bloqueada que no corresponde a ninguna banda conocida
      -- podría ser esta con otro nombre; entonces no se afirma «libre».
      local conocidas = Conocidas(e)
      for k in pairs(respuesta.lista) do if not conocidas[k] then return nil end end
      return "libre"
    end
  end
  -- sin respuesta completa: último dato confirmado si su reinicio aún no ha pasado
  local g = Guardadas()
  if g and t then
    for _, k in ipairs(claves) do
      local v = g[k]
      if type(v) == "table" and Num(v.finaliza) and t < v.finaliza then return "bloqueada", v end
    end
  end
  return nil
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "UPDATE_INSTANCE_INFO", "PLAYER_ENTERING_WORLD" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
ev:SetScript("OnEvent", function(_, e)
  if e == "UPDATE_INSTANCE_INFO" then Recibir() else B.Pedir() end
end)
if GL.trasRefrescar then table.insert(GL.trasRefrescar, function() B.Pedir() end) end
