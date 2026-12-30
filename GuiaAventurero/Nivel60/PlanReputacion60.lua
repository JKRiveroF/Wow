-- Nivel60/PlanReputacion60.lua (10.1.0 · Alpha 12, A04): planificador de reputaciones al nivel 60.
-- Contrato A04 R5 (A04-029…032), en funciones puras más un adaptador a los datos que la guía ya tiene:
--   · Deficit(f, objetivo): puntos hasta el rango objetivo solo con los límites estándar que da el cliente
--     (-42000, -6000, -3000, 0, 3000, 9000, 21000, 42000) y facción normal; si no, «desconocido» (nunca 0).
--   · Entregas(f, objetivo, metodo, inventario): un único método con ganancia efectiva conocida, disponible,
--     periodicidad (repetible, única o semanal), rangos y costes. Inventario desconocido ≠ 0. No se proyecta
--     por encima del tope de rango del método. No optimiza cadenas ni promete rutas.
--   · Plan(e): para una fila de Reputacion60, usa la entrega repetible que la guía ya tiene (R.Metodo) y las
--     bolsas (GetItemCount). La entrega solo cuenta como disponible si la misión está en tu diario; si no,
--     el plan dice «disponibilidad sin confirmar» y no inventa nada.
-- Sin datos nuevos de Forever, sin ventanas nuevas. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local N = GL.N60
local M = {}
N.PlanRep = M

local LIMITES = { -42000, -6000, -3000, 0, 3000, 9000, 21000, 42000 }
M.LIMITES = LIMITES
local function Entero(x) return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge and x % 1 == 0 end
local function Natural(x) return Entero(x) and x >= 0 end
local function Rango(x) return Entero(x) and x >= 1 and x <= 8 end

function M.Deficit(f, objetivo)
  if type(f) ~= "table" or not Rango(objetivo) or not Rango(f.rango) then return nil, "desconocido" end
  if f.rango >= objetivo then return 0, "alcanzado" end
  if f.normal ~= true or not Entero(f.min) or not Entero(f.max) or not Entero(f.valor) then return nil, "desconocido" end
  if f.min ~= LIMITES[f.rango] or f.max ~= LIMITES[f.rango + 1] or f.valor < f.min or f.valor > f.max then
    return nil, "umbrales_no_confirmados"
  end
  return math.max(0, LIMITES[objetivo] - f.valor), "pendiente"
end

function M.Entregas(f, objetivo, m, inventario)
  local d, e = M.Deficit(f, objetivo)
  if d == nil then return nil, e end
  if d == 0 then return { faltante = 0, necesarias = 0, posibles = 0, restante = 0, costes = {} }, "alcanzado" end
  if type(m) ~= "table" or not Natural(m.ganancia) or m.ganancia == 0 or m.disponible ~= true then
    return nil, "metodo_desconocido_o_no_disponible"
  end
  if (m.rangoMin ~= nil and not Rango(m.rangoMin)) or (m.rangoMax ~= nil and not Rango(m.rangoMax)) then return nil, "rango_invalido" end
  if (m.rangoMin and f.rango < m.rangoMin) or (m.rangoMax and f.rango > m.rangoMax) then return nil, "fuera_de_rango" end
  if m.periodicidad ~= "repetible" and m.periodicidad ~= "unica" and m.periodicidad ~= "semanal" then return nil, "periodicidad_desconocida" end
  local necesarias = math.ceil(d / m.ganancia)
  local limite = necesarias
  if m.periodicidad == "unica" then
    if m.completada == nil then return nil, "estado_desconocido" end
    limite = m.completada and 0 or math.min(limite, 1)
  elseif m.periodicidad == "semanal" then
    if not Natural(m.restantes) then return nil, "bloqueo_desconocido" end
    limite = math.min(limite, m.restantes)
  end
  -- tope del método: se permite la entrega que cruza el umbral, no más
  if m.rangoMax and m.rangoMax < 8 then
    limite = math.min(limite, math.ceil(math.max(0, LIMITES[m.rangoMax + 1] - f.valor) / m.ganancia))
  end
  if type(m.costes) ~= "table" then return nil, "costes_desconocidos" end
  local r = { faltante = d, necesarias = necesarias, limite_metodo = limite, costes = {}, posibles = limite }
  for recurso, cantidad in pairs(m.costes) do
    if (type(recurso) ~= "string" and not Natural(recurso)) or not Natural(cantidad) or cantidad == 0 then return nil, "coste_invalido" end
    r.costes[recurso] = cantidad * necesarias
    local saldo = type(inventario) == "table" and inventario[recurso]
    if not Natural(saldo) then r.posibles = nil
    elseif r.posibles ~= nil then r.posibles = math.min(r.posibles, math.floor(saldo / cantidad)) end
  end
  if r.posibles ~= nil then r.restante = math.max(0, d - r.posibles * m.ganancia) end
  return r, "estimacion_metodo_unico"
end

-- Adaptador para una fila de Reputacion60: { f = lectura del cliente, rango, id, ... }
local function Contar(id)
  local GetItemCount = GetItemCount or C_Item and C_Item.GetItemCount   -- A11-D22
  if type(GetItemCount) ~= "function" then return nil end
  local ok, n = pcall(GetItemCount, id)   -- solo bolsas: el banco no es material utilizable
  if ok and Natural(n) then return n end
end
function M.Plan(e, objetivo)
  objetivo = objetivo or 8
  if type(e) ~= "table" or type(e.f) ~= "table" then return nil, "desconocido" end
  local f = e.f
  -- «normal» solo si los límites que da el cliente son los estándar de su rango
  local normal = Rango(f.rango) and f.min == LIMITES[f.rango] and f.max == LIMITES[f.rango + 1] or false
  local lectura = { rango = f.rango, valor = f.valor, min = f.min, max = f.max, normal = normal }
  local d, est = M.Deficit(lectura, objetivo)
  if d == nil then return { deficit = nil, estado = est } end
  local R = N.Reputacion
  local m = R and R.Metodo and R.Metodo(e)
  if not m then return { deficit = d, estado = d == 0 and "alcanzado" or "sin_metodo" } end
  local inv = {}
  for recurso in pairs(m.costes or {}) do inv[recurso] = Contar(recurso) end
  local r, e2 = M.Entregas(lectura, objetivo, m, inv)
  return { deficit = d, estado = e2, plan = r, metodo = m }
end
