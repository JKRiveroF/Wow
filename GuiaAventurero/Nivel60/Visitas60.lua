-- Nivel60/Visitas60.lua (10.1.0 · Alpha 11, A02): visitas a mazmorras y bandas al nivel 60, por personaje.
-- Registro propio, separado del progreso de Mazmorras9.lua (que al salir cierra su estado, A02-059 → P-13):
--   · Al entrar en una instancia (GetInstanceInfo: tipo "party" o "raid") se abre una visita con su fecha; al salir
--     se cierra. Si el cliente no responde, no se registra nada (ni entrada ni salida inventadas).
--   · Se guardan como mucho 40 visitas en GuiaAventureroDB.n60.visitas (lista circular, ~3 KB).
--   · «Esta semana» solo se calcula si el cliente da la cuenta atrás del reinicio semanal
--     (C_DateAndTime.GetSecondsUntilWeeklyReset); no se suponen horarios por región (A02 R9 §3).
--   · Las victorias semanales salen del servidor (Bloqueos60.lua); el reinicio no borra visitas, accesos,
--     objetivos ni equipo (A02-062).
-- Solo se registra con el personaje al nivel máximo. No toca la ruta ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local L = GL.L
local N = GL.N60
local V = {}
N.Visitas = V
local MAX = 40

local function Ahora() return (time and time()) or nil end
local function Num(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
local function Norma(s)
  if type(s) ~= "string" then return nil end
  s = s:lower():gsub("[%s%p]", "")
  return s ~= "" and s or nil
end
V.Norma = Norma

local function Lista()
  local d = N.Datos and N.Datos()
  if not d then return nil end
  if type(d.visitas) ~= "table" then d.visitas = {} end
  -- saneado: solo registros con nombre y fecha de entrada
  local l = d.visitas
  for i = #l, 1, -1 do
    local v = l[i]
    if type(v) ~= "table" or type(v.nombre) ~= "string" or not Num(v.entrada) then table.remove(l, i) end
  end
  return l
end
V.Lista = Lista

-- Instancia actual: tabla o false (fuera de instancia) o nil (el cliente no lo dice)
function V.Actual()
  if type(GetInstanceInfo) ~= "function" then return nil end
  local r = { pcall(GetInstanceInfo) }
  if not r[1] then return nil end
  local nombre, tipo, _, _, _, _, _, id = r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]
  if tipo == "none" or tipo == "pvp" or tipo == "arena" or tipo == "scenario" then return false end
  if tipo ~= "party" and tipo ~= "raid" then return nil end
  if type(nombre) ~= "string" or nombre == "" then return nil end
  return { nombre = nombre, tipo = tipo, id = Num(id) and id or nil }
end

function V.Mirar()
  if not N.AlMaximo or not N.AlMaximo() then return end
  local l = Lista()
  if not l then return end
  local a = V.Actual()
  if a == nil then return end           -- sin dato: no se abre ni se cierra nada
  local t = Ahora()
  if not t then return end
  local ultima = l[#l]
  local abierta = ultima and not ultima.salida and ultima or nil
  if a == false then
    if abierta then abierta.salida = t end
    return
  end
  if abierta and abierta.nombre == a.nombre and abierta.id == a.id then return end
  if abierta then abierta.salida = t end
  l[#l + 1] = { nombre = a.nombre, tipo = a.tipo, id = a.id, entrada = t }
  while #l > MAX do table.remove(l, 1) end
end

-- Inicio de la semana según el servidor (nil si el cliente no lo da)
function V.InicioSemana()
  local f = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset
  if type(f) ~= "function" then return nil end
  local ok, s = pcall(f)
  local t = Ahora()
  if not ok or not Num(s) or s < 0 or s > 7 * 86400 or not t then return nil end
  return t + s - 7 * 86400
end

-- Visitas de una entrada de Mazmorras60 (e.nombre, e.ing, e.clave): última y cuántas esta semana (o nil)
function V.De(e)
  if type(e) ~= "table" then return nil end
  local l = Lista()
  if not l or #l == 0 then return nil end
  local claves = {}
  for _, k in ipairs({ "nombre", "ing", "clave" }) do local n = Norma(e[k]); if n then claves[n] = true end end
  local inicio = V.InicioSemana()
  local r
  for i = #l, 1, -1 do
    local v = l[i]
    if claves[Norma(v.nombre) or ""] then
      r = r or { ultima = v, semana = inicio and 0 or nil }
      if inicio and v.entrada >= inicio then r.semana = r.semana + 1 end
    end
  end
  return r
end

function V.Hace(t)
  local ahora = Ahora()
  if not Num(t) or not ahora then return nil end
  local s = math.max(0, ahora - t)
  if s < 3600 then return math.floor(s / 60) .. L" min" end
  if s < 48 * 3600 then return math.floor(s / 3600) .. " h" end
  return math.floor(s / 86400) .. L" d"
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
ev:SetScript("OnEvent", function() pcall(V.Mirar) end)
