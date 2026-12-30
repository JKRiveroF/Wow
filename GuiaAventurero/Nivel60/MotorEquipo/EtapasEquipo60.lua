-- Nivel60/MotorEquipo/EtapasEquipo60.lua (10.2.1): en qué etapa de la progresión cae un objeto y cuánto cuesta llegar a
-- él, por un lado, y qué papel tiene entre varios candidatos, por otro. Rendimiento y facilidad van SIEMPRE por separado:
-- que algo sea fácil no lo hace mejor, y el mejor no deja de serlo por ser difícil.
-- La dificultad cuenta requisitos escritos en las vías de RutasEquipo60. No es una probabilidad de botín ni un tiempo:
-- ninguna fuente los da para Forever y aquí no se inventan.
-- Módulo puro: no consulta al cliente, no guarda nada y no puntúa. Sin medidas, dice que falta valorar.
-- Creado por JKRiveroF.
local M = {}
local BASE = { vendedor = 0, mision = 0, fabricar = 0, botin = 1, jcj = 1, mejorar = 1, canje = 2 }

-- Etapa y dificultad de una vía. Devuelve también los motivos, en el orden en que suman.
function M.Via(o)
  if type(o) ~= "table" or not BASE[o.via] then return nil end
  local n, m = BASE[o.via], {}
  if n > 0 then m[1] = o.via end
  local function suma(k, x) n = n + x; m[#m + 1] = k end
  if o.banda and o.via ~= "canje" then suma("banda", 2) end
  if o.via == "fabricar" and o.ligado then suma("profesion", 1); if o.especialidad then suma("especialidad", 1) end end
  if o.moneda then suma("moneda", 1) end
  if o.previas then suma("previa", 1) end
  if o.faccion then suma("reputacion", o.rango >= 6 and 2 or 1) end
  if o.rangoJcJ then suma("rango", o.rangoJcJ >= 8 and 2 or 1) end
  return { etapa = (o.banda or o.via == "canje") and "banda" or o.via == "jcj" and "jcj" or "prebanda",
    dificultad = n == 0 and "facil" or n == 1 and "media" or "dificil", requisitos = n, motivos = m }
end

-- Lo más fácil que tiene abierto este personaje para conseguir el objeto. rutas = RutasEquipo60.
-- Sin vías conocidas, o todas cerradas, lo dice: nunca se supone una dificultad.
function M.Objeto(id, rutas, p)
  if type(rutas) ~= "table" or type(rutas.Leer) ~= "function" then return { estado = "desconocida" } end
  local r, cerrada
  for _, o in ipairs(rutas.Leer(id) or {}) do
    local v = M.Via(o)
    if v then
      v.estado, v.falta = rutas.Evaluar(o, p); v.ruta = o
      if v.estado == "bloqueada" then cerrada = cerrada or v
      elseif not r or v.requisitos < r.requisitos then r = v end
    end
  end
  return r or cerrada or { estado = "desconocida" }
end

-- ¿a supera a b sin que lo explique el error de las dos medidas?
local function supera(a, b) return a.delta - b.delta > 2 * math.sqrt(a.error * a.error + b.error * b.error) end
local function medido(v) return type(v) == "table" and type(v.delta) == "number" and v.delta == v.delta and type(v.error) == "number" and v.error >= 0 and type(v.fuente) == "string" end

-- Mejor de un grupo: { estado = "mejor", c }, { estado = "no_concluyente", empate = {…} } o { estado = "sin_valorar" }.
local function mejor(lista)
  local t = {}
  for _, c in ipairs(lista) do if medido(c.valor) then t[#t + 1] = c end end
  if #t == 0 then return { estado = "sin_valorar" } end
  table.sort(t, function(a, b) if a.valor.delta ~= b.valor.delta then return a.valor.delta > b.valor.delta end return a.id < b.id end)
  local empate = {}
  for i = 2, #t do if not supera(t[1].valor, t[i].valor) then empate[#empate + 1] = t[i] end end
  local r = { candidato = t[1], parcial = #t < #lista or nil }     -- parcial: queda alguno sin medir, así que puede haber otro mejor
  if #empate > 0 then table.insert(empate, 1, t[1]); r.estado, r.empate = "no_concluyente", empate else r.estado = "mejor" end
  return r
end

-- Papeles de varios candidatos a un mismo puesto. lista = { { id, acceso = M.Objeto(…), valor = { delta, error, fuente } | nil } }
-- «delta» es la ganancia medida sobre lo que lleva el personaje, siempre con el mismo contexto en toda la lista.
function M.Papeles(lista)
  local abiertos, disponibles, facil = {}, {}, nil
  for _, c in ipairs(type(lista) == "table" and lista or {}) do
    local a = c.acceso or {}
    if a.estado ~= "bloqueada" then abiertos[#abiertos + 1] = c end
    if a.estado == "disponible" then disponibles[#disponibles + 1] = c end
    if a.requisitos and a.estado ~= "bloqueada" and (not facil or a.requisitos < facil.acceso.requisitos) then facil = c end
  end
  local r = { teorica = mejor(lista or {}), alcanzable = mejor(abiertos), accesible = mejor(disponibles), facil = facil }
  -- Alternativa temporal: algo disponible hoy que mejora lo que llevas, mientras llega la mejor opción.
  local ac, te = r.accesible.candidato, r.teorica.candidato
  if ac and te and ac ~= te and ac.valor.delta > 2 * ac.valor.error and supera(te.valor, ac.valor) then r.temporal = ac end
  return r
end

local _, GL = ...
if type(GL) == "table" and type(GL.N60) == "table" then
  GL.N60.MotoresEquipo = GL.N60.MotoresEquipo or {}
  GL.N60.MotoresEquipo.EtapasEquipo60 = M
end
return M
