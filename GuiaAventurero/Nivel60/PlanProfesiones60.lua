-- Nivel60/PlanProfesiones60.lua (10.1.0 · Alpha 13, A05): planificador de profesiones al nivel 60.
-- Contrato A05 R6 en funciones puras más un adaptador a lo que el cliente da en la ventana de la profesión:
--   · Plan(objetivos, estado): objetivos en orden de prioridad; reserva materiales sin duplicarlos entre
--     objetivos ni con reservas previas; herramientas reutilizables (no se consumen); grupos de reutilización
--     (p. ej. transmutaciones) con usos disponibles conocidos; inventario incompleto ≠ 0; precio desconocido ≠ 0
--     (coste parcial nunca se presenta como total). No fabrica, no compra ni expande subrecetas.
--   · Libranza(completada, nivel, rango, faccion): estado tri-estado de las libranzas de oficio (nunca confunde
--     «no leído» con «no completada»). Sin ids de misión de Forever: no se enseña en la interfaz (pendiente G0).
--   · Seleccion(): la receta seleccionada en la ventana de la profesión (materiales con id, rendimiento,
--     herramientas con su «la tienes» del cliente). Solo con datos leídos; si falta algo, receta incompleta.
--   · Linea(skill): una línea para la fila de esa profesión en la tarjeta: materiales listos / qué falta.
-- Sin datos nuevos de Forever, sin ventanas nuevas, sin atajos. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local L = GL.L
local N = GL.N60
local M = {}
N.PlanProf = M
local GRIS = "|cff8a8d99"

local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Entero(x, min) return Publico(x) and type(x) == "number" and x == math.floor(x) and x >= min and x <= 1000000000 end
local function Mapa(t)
  if type(t) ~= "table" then return false end
  for k, v in pairs(t) do if not Entero(k, 1) or not Entero(v, 1) then return false end end
  return true
end
local function Cantidad(t, id, completo)
  if type(t) ~= "table" then return nil end
  local v = t[id]
  if v == nil and completo then return 0 end
  if Entero(v, 0) then return v end
end
local function Sumar(t, id, n) t[id] = (t[id] or 0) + n end
local function Precio(t, id) local v = (t or {})[id]; if Entero(v, 0) then return v end end

------------------------------------------------------------------------
-- Plan (contrato A05 R6)
------------------------------------------------------------------------
function M.Plan(objetivos, estado)
  estado = type(estado) == "table" and estado or {}
  local reservado, herramientas, faltan, usos, vistos = {}, {}, {}, {}, {}
  local salida = { objetivos = {}, reservado = reservado, herramientas = herramientas, faltan = faltan, coste_cobre = 0, coste_completo = true }
  local prev = type(estado.reservado) == "table" and estado.reservado or {}
  for _, o in ipairs(type(objetivos) == "table" and objetivos or {}) do
    local r = { id = type(o) == "table" and o.id or nil, estado = "pendiente" }
    salida.objetivos[#salida.objetivos + 1] = r
    local function Evaluar()
      if type(o) ~= "table" or not Entero(o.id, 1) then return "id_invalido" end
      if vistos[o.id] then return "objetivo_duplicado" end
      vistos[o.id] = true
      if o.activo ~= true then return "inactivo" end
      if o.receta_completa ~= true or not Mapa(o.materiales) or not Mapa(o.herramientas or {}) or not Entero(o.rendimiento, 1) or not Entero(o.cantidad, 1) then
        return "receta_o_cantidad_desconocida"
      end
      if o.aprendida ~= true then return o.aprendida == false and "no_aprendida" or "aprendizaje_desconocido" end
      if o.requisitos ~= true then return o.requisitos == false and "requisitos_insuficientes" or "requisitos_desconocidos" end
      local n = math.ceil(o.cantidad / o.rendimiento)
      r.fabricaciones = n; r.resultado = n * o.rendimiento
      local grupo = o.grupo_reutilizacion
      if grupo then
        local limite = (type(estado.usos_disponibles) == "table" and estado.usos_disponibles or {})[grupo]
        if not Entero(limite, 0) then return "reutilizacion_desconocida" end
        if n > limite - (usos[grupo] or 0) then return "reutilizacion_insuficiente" end
      end
      local function Disponible(id)
        local inv = Cantidad(estado.inventario, id, estado.inventario_completo == true)
        local anterior = prev[id] or 0
        if inv == nil or not Entero(anterior, 0) then return nil end
        return math.max(0, inv - anterior - (reservado[id] or 0))
      end
      local nuevas = {}
      for id, q in pairs(o.herramientas or {}) do
        local stock = Disponible(id)
        if stock == nil then return "inventario_desconocido" end
        if stock < q then return "herramienta_ausente" end
        nuevas[id] = math.max(herramientas[id] or 0, q)
      end
      local asignados, deficit, coste, completo = {}, {}, 0, true
      for id, q in pairs(o.materiales) do
        local total = q * n
        if not Entero(total, 1) then return "cantidad_excesiva" end
        local stock = Disponible(id)
        if stock == nil then return "inventario_desconocido" end
        stock = math.max(0, stock - (nuevas[id] or herramientas[id] or 0))
        local usado = math.min(total, stock)
        local falta = total - usado
        asignados[id] = usado
        if falta > 0 then
          deficit[id] = falta
          local p = Precio(estado.precios_cobre, id)
          if p == nil then completo = false else coste = coste + falta * p end
        end
      end
      for id, q in pairs(nuevas) do herramientas[id] = q end
      for id, q in pairs(asignados) do if q > 0 then Sumar(reservado, id, q) end end
      for id, q in pairs(deficit) do Sumar(faltan, id, q) end
      if grupo then Sumar(usos, grupo, n) end
      r.reservado = asignados; r.faltan = deficit
      r.coste_cobre = completo and coste or nil; r.coste_parcial_cobre = coste
      salida.coste_cobre = salida.coste_cobre + coste
      salida.coste_completo = salida.coste_completo and completo
      return next(deficit) == nil and "materiales_listos" or "faltan_materiales"
    end
    r.estado = Evaluar()
    if r.estado ~= "materiales_listos" and r.estado ~= "faltan_materiales" and r.estado ~= "inactivo" then salida.coste_completo = false end
  end
  salida.coste_parcial_cobre = salida.coste_cobre
  if not salida.coste_completo then salida.coste_cobre = nil end
  return salida
end

------------------------------------------------------------------------
-- Libranzas de oficio (contrato A05 R6; nivel mínimo, puntos de habilidad, recompensa en cobre).
-- P-15. QuestieDB Forever 1fe38c7, generado por herramientas/libranzas.py.
-- Misión → documento abierto, producto, tramo. El diario acredita la aceptación.
M.POR_MISION = {
  [94004] = { 264011, 3391, "oficial" },
  [94212] = { 264012, 3383, "oficial" },
  [94213] = { 264013, 3385, "oficial" },
  [94214] = { 264014, 6048, "oficial" },
  [94215] = { 264015, 5634, "oficial" },
  [94216] = { 264016, 3390, "oficial" },
  [94217] = { 264017, 3388, "oficial" },
  [94218] = { 264018, 8951, "oficial" },
  [94219] = { 264019, 5996, "oficial" },
  [94220] = { 264020, 5540, "oficial" },
  [94221] = { 264021, 11128, "oficial" },
  [94222] = { 264022, 5541, "oficial" },
  [94223] = { 264023, 15869, "oficial" },
  [94224] = { 264024, 3491, "oficial" },
  [94225] = { 264025, 2865, "oficial" },
  [94226] = { 264026, 3485, "oficial" },
  [94227] = { 264027, 3848, "oficial" },
  [94228] = { 264028, 3484, "oficial" },
  [94229] = { 264029, 5507, "oficial" },
  [94230] = { 264030, 4384, "oficial" },
  [94231] = { 264031, 4383, "oficial" },
  [94232] = { 264032, 4381, "oficial" },
  [94233] = { 264033, 6712, "oficial" },
  [94234] = { 264034, 4373, "oficial" },
  [94235] = { 264035, 7506, "oficial" },
  [94236] = { 264036, 4380, "oficial" },
  [94237] = { 264037, 8069, "oficial" },
  [94238] = { 264038, 18662, "oficial" },
  [94239] = { 264039, 5958, "oficial" },
  [94240] = { 264040, 7349, "oficial" },
  [94241] = { 264041, 2317, "oficial" },
  [94242] = { 264042, 7358, "oficial" },
  [94243] = { 264043, 7371, "oficial" },
  [94244] = { 264044, 4252, "oficial" },
  [94245] = { 264045, 4254, "oficial" },
  [94246] = { 264046, 7284, "oficial" },
  [94247] = { 264047, 5766, "oficial" },
  [94248] = { 264048, 6263, "oficial" },
  [94249] = { 264049, 7048, "oficial" },
  [94250] = { 264050, 4245, "oficial" },
  [94251] = { 264051, 4317, "oficial" },
  [94252] = { 264052, 4313, "oficial" },
  [94253] = { 264053, 10048, "oficial" },
  [94254] = { 264054, 6264, "oficial" },
  [94255] = { 264055, 4321, "oficial" },
  [94256] = { 264056, 6050, "experto" },
  [94257] = { 264057, 3823, "experto" },
  [94258] = { 264058, 4623, "experto" },
  [94259] = { 264059, 6052, "experto" },
  [94260] = { 264060, 10592, "experto" },
  [94261] = { 264061, 5633, "experto" },
  [94262] = { 264062, 3827, "experto" },
  [94263] = { 264063, 6049, "experto" },
  [94264] = { 264064, 3824, "experto" },
  [94265] = { 264065, 9061, "experto" },
  [94266] = { 264066, 8949, "experto" },
  [94267] = { 264067, 9144, "experto" },
  [94268] = { 264068, 7922, "experto" },
  [94269] = { 264069, 9060, "experto" },
  [94270] = { 264070, 6041, "experto" },
  [94271] = { 264071, 7928, "experto" },
  [94272] = { 264072, 7942, "experto" },
  [94273] = { 264073, 3853, "experto" },
  [94274] = { 264074, 3837, "experto" },
  [94275] = { 264075, 7964, "experto" },
  [94276] = { 264076, 7943, "experto" },
  [94277] = { 264077, 11144, "experto" },
  [94278] = { 264078, 9366, "experto" },
  [94279] = { 264079, 7941, "experto" },
  [94280] = { 264080, 4396, "experto" },
  [94281] = { 264081, 4392, "experto" },
  [94282] = { 264082, 4393, "experto" },
  [94283] = { 264083, 4395, "experto" },
  [94284] = { 264084, 10501, "experto" },
  [94285] = { 264085, 10560, "experto" },
  [94286] = { 264086, 4852, "experto" },
  [94287] = { 264087, 10500, "experto" },
  [94288] = { 264088, 10514, "experto" },
  [94289] = { 264089, 10498, "experto" },
  [94290] = { 264090, 11590, "experto" },
  [94291] = { 264091, 16005, "experto" },
  [94292] = { 264092, 8174, "experto" },
  [94293] = { 264093, 5965, "experto" },
  [94294] = { 264094, 7378, "experto" },
  [94295] = { 264095, 8214, "experto" },
  [94296] = { 264096, 8210, "experto" },
  [94297] = { 264097, 8217, "experto" },
  [94298] = { 264098, 7391, "experto" },
  [94299] = { 264099, 8192, "experto" },
  [94300] = { 264100, 8201, "experto" },
  [94301] = { 264101, 8200, "experto" },
  [94302] = { 264102, 8189, "experto" },
  [94303] = { 264103, 8218, "experto" },
  [94304] = { 264104, 10050, "experto" },
  [94305] = { 264105, 10023, "experto" },
  [94306] = { 264106, 7063, "experto" },
  [94307] = { 264107, 10004, "experto" },
  [94308] = { 264108, 22246, "experto" },
  [94309] = { 264109, 4329, "experto" },
  [94310] = { 264110, 9998, "experto" },
  [94311] = { 264111, 10009, "experto" },
  [94312] = { 264112, 10052, "experto" },
  [94313] = { 264113, 10008, "experto" },
  [94314] = { 264114, 10042, "experto" },
  [94315] = { 264115, 7061, "experto" },
  [94316] = { 264116, 9224, "artesano" },
  [94317] = { 264117, 12190, "artesano" },
  [94318] = { 264118, 13457, "artesano" },
  [94319] = { 264119, 9233, "artesano" },
  [94320] = { 264120, 9088, "artesano" },
  [94321] = { 264121, 13513, "artesano" },
  [94322] = { 264122, 3387, "artesano" },
  [94323] = { 264123, 18253, "artesano" },
  [94324] = { 264124, 246948, "artesano" },
  [94325] = { 264125, 12417, "artesano" },
  [94326] = { 264126, 12416, "artesano" },
  [94327] = { 264127, 7929, "artesano" },
  [94328] = { 264128, 7969, "artesano" },
  [94329] = { 264129, 12422, "artesano" },
  [94330] = { 264130, 20549, "artesano" },
  [94331] = { 264131, 12775, "artesano" },
  [94332] = { 264132, 15872, "artesano" },
  [94333] = { 264133, 7947, "artesano" },
  [94334] = { 264134, 16023, "artesano" },
  [94335] = { 264135, 10504, "artesano" },
  [94336] = { 264136, 15996, "artesano" },
  [94337] = { 264137, 18645, "artesano" },
  [94338] = { 264138, 18587, "artesano" },
  [94339] = { 264139, 18232, "artesano" },
  [94340] = { 264140, 18631, "artesano" },
  [94341] = { 264141, 10548, "artesano" },
  [94342] = { 264142, 21277, "artesano" },
  [94343] = { 264143, 15087, "artesano" },
  [94344] = { 264144, 18258, "artesano" },
  [94345] = { 264145, 15053, "artesano" },
  [94346] = { 264146, 15094, "artesano" },
  [94347] = { 264147, 15084, "artesano" },
  [94348] = { 264148, 15075, "artesano" },
  [94349] = { 264149, 15080, "artesano" },
  [94350] = { 264150, 15092, "artesano" },
  [94351] = { 264151, 15071, "artesano" },
  [94352] = { 264152, 14130, "artesano" },
  [94353] = { 264153, 14046, "artesano" },
  [94354] = { 264154, 13864, "artesano" },
  [94355] = { 264155, 10036, "artesano" },
  [94356] = { 264156, 14108, "artesano" },
  [94357] = { 264157, 22251, "artesano" },
  [94358] = { 264158, 10025, "artesano" },
  [94359] = { 264159, 14141, "artesano" },
  [94360] = { 264160, 21340, "artesano" },
}

function M.LibranzasActivas()
  local modernas = C_QuestLog and type(C_QuestLog.GetNumQuestLogEntries) == "function" and
    type(C_QuestLog.GetInfo) == "function"
  local contar = modernas and C_QuestLog.GetNumQuestLogEntries or GetNumQuestLogEntries
  local leer = modernas and C_QuestLog.GetInfo or GetQuestLogTitle
  local filas, vistas = {}, {}
  if type(contar) ~= "function" or type(leer) ~= "function" then return filas end
  local ok, n = pcall(contar)
  if not ok or not Entero(n, 0) or n > 1000 then return filas end
  for i = 1, n do
    local valido, info, _, _, cabecera, _, _, _, q = pcall(leer, i)
    if valido and Publico(info) then
      if modernas then
        if type(info) == "table" then q, cabecera = info.questID, info.isHeader else q = nil end
      end
      if Publico(cabecera) and cabecera ~= true and cabecera ~= 1 and Entero(q, 1) and not vistas[q] then
        local v = M.POR_MISION[q]
        if v then
          filas[#filas+1] = { q = q, objeto = v[1], producto = v[2], rango = v[3] }
          vistas[q] = true
        end
      end
    end
  end
  return filas
end

------------------------------------------------------------------------
M.LIBRANZAS = { oficial = { 10, 175, 10000 }, experto = { 20, 225, 25000 }, artesano = { 35, 300, 60000 } }
function M.Libranza(completada, nivel, rango, faccion_valida)
  local r = M.LIBRANZAS[rango]
  if not r then return "rango_desconocido" end
  if faccion_valida ~= true then return faccion_valida == false and "faccion_incorrecta" or "faccion_desconocida" end
  if completada == true then return "completada" end
  if completada ~= false then return "estado_desconocido" end
  if not Entero(nivel, 1) then return "nivel_desconocido" end
  if nivel < r[1] then return "nivel_insuficiente" end
  return "pendiente", r[2], r[3]
end

------------------------------------------------------------------------
-- Receta seleccionada en la ventana de la profesión (TradeSkill o Craft)
------------------------------------------------------------------------
local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  return unpack(r, 2)
end
local function Texto(v) return Publico(v) and type(v) == "string" and v ~= "" end
local function IdDeEnlace(e)
  if not Texto(e) then return nil end
  local id = tonumber(e:match("item:(%d+)"))
  return Entero(id, 1) and id or nil
end

-- api: funciones del cliente para una de las dos ventanas
local API = {
  {
    linea = function() return GetTradeSkillLine and GetTradeSkillLine() end,
    sel = function() return GetTradeSkillSelectionIndex and GetTradeSkillSelectionIndex() end,
    info = function(i) local a, b = GetTradeSkillInfo(i); return a, b end,
    nreag = function(i) return GetTradeSkillNumReagents(i) end,
    reag = function(i, j) return GetTradeSkillReagentInfo(i, j) end,
    enlace = function(i, j) return GetTradeSkillReagentItemLink(i, j) end,
    hecho = function(i) return GetTradeSkillNumMade(i) end,
    tieneHerr = function() return type(GetTradeSkillTools) == "function" end,
    herr = function(i) return GetTradeSkillTools(i) end,
    item = function(i) return GetTradeSkillItemLink and GetTradeSkillItemLink(i) end,
  },
  {
    linea = function() return GetCraftDisplaySkillLine and GetCraftDisplaySkillLine() end,
    sel = function() return GetCraftSelectionIndex and GetCraftSelectionIndex() end,
    info = function(i) local a, _, c = GetCraftInfo(i); return a, c end,
    nreag = function(i) return GetCraftNumReagents(i) end,
    reag = function(i, j) return GetCraftReagentInfo(i, j) end,
    enlace = function(i, j) return GetCraftReagentItemLink(i, j) end,
    hecho = function() return 1, 1 end,   -- encantamientos: no fabrican objetos apilables
    tieneHerr = function() return type(GetCraftSpellFocus) == "function" end,
    herr = function(i) return GetCraftSpellFocus(i) end,
    item = function(i) return GetCraftItemLink and GetCraftItemLink(i) end,
  },
}

local function LeerCon(api)
  local P = N.Profesiones
  if not P or type(P.SkillDeNombre) ~= "function" then return nil end
  local skill = P.SkillDeNombre(Seguro(api.linea))
  if not skill then return nil end
  local i = Seguro(api.sel)
  if not Entero(i, 1) then return nil end
  local nombre, tipo = Seguro(api.info, i)
  if not Texto(nombre) or tipo == "header" or tipo == "subheader" then return nil end
  local r = { skill = skill, nombre = nombre, materiales = {}, nombres = {}, completa = true }
  local n = Seguro(api.nreag, i)
  if not Entero(n, 0) or n > 12 then r.completa = false; n = 0 end
  for j = 1, n do
    local nom, _, q = Seguro(api.reag, i, j)
    local id = IdDeEnlace(Seguro(api.enlace, i, j))
    if id and Entero(q, 1) then
      r.materiales[id] = (r.materiales[id] or 0) + q
      if Texto(nom) then r.nombres[id] = nom end
    else
      r.completa = false   -- material sin enlace (caché vacía): receta incompleta, nunca «sin materiales»
    end
  end
  if n == 0 then r.completa = false end
  local mn, mx = Seguro(api.hecho, i)
  if Entero(mn, 1) then r.rendimiento = mn; r.variable = Entero(mx, 1) and mx > mn or nil else r.completa = false end
  -- Herramientas / lugar: pares nombre, «lo tienes» (TradeSkill) o solo nombres (Craft, sin estado → desconocido)
  local h = api.tieneHerr() and { pcall(api.herr, i) } or nil
  if h and h[1] then table.remove(h, 1) else h = nil end
  if not h then
    r.requisitos = nil   -- sin lector de herramientas: sin confirmar
  elseif #h == 0 then
    r.requisitos = true
  elseif api == API[1] then
    -- true/1 = la tienes; false/0 = te falta; nil = el cliente no lo dice (sin confirmar, nunca «no»)
    local todos = true
    for k = 1, #h, 2 do
      local tiene = h[k + 1]
      if tiene == false or tiene == 0 then todos = false; break
      elseif tiene ~= true and tiene ~= 1 then todos = nil end
    end
    r.requisitos = todos
  else
    r.requisitos = nil
  end
  r.item = IdDeEnlace(Seguro(api.item, i))
  r.cuando = time and time() or nil
  return r
end

function M.LeerSeleccion()
  local d = N.Datos(); if not d then return nil end
  for _, api in ipairs(API) do
    local ok, r = pcall(LeerCon, api)
    if ok and r then d.planprof = r; return r end
  end
end

-- La receta guardada, saneada (datos guardados de versiones o manos ajenas)
function M.Seleccion()
  local d = N.Datos()
  local r = d and d.planprof
  if type(r) ~= "table" or not Entero(r.skill, 1) or not Texto(r.nombre) then return nil end
  if not Mapa(r.materiales) then return nil end
  if type(r.nombres) ~= "table" then r.nombres = {} end
  return r
end

local function Bolsas(id)
  local fn = GetItemCount or (C_Item and C_Item.GetItemCount)
  if type(fn) ~= "function" then return nil end
  local ok, n = pcall(fn, id)   -- solo bolsas, como el resto del contenido final
  if ok and Entero(n, 0) then return n end
end

-- Plan de una fabricación de la receta seleccionada
function M.PlanSeleccion(skill)
  local s = M.Seleccion()
  if not s or (skill and s.skill ~= skill) then return nil end
  local inv = {}
  for id in pairs(s.materiales) do inv[id] = Bolsas(id) end
  local o = {
    id = s.item or 1, activo = true, receta_completa = s.completa == true, aprendida = true,
    requisitos = s.requisitos, materiales = s.materiales, rendimiento = s.rendimiento, cantidad = s.rendimiento or 1,
  }
  return M.Plan({ o }, { inventario = inv, inventario_completo = false }), s
end

function M.Linea(skill)
  local p, s = M.PlanSeleccion(skill)
  if not p then return nil end
  local r = p.objetivos[1]
  local cab = L"Receta seleccionada: " .. s.nombre .. " · "
  if r.estado == "materiales_listos" then
    return cab .. "|cff40d060" .. L"materiales en tus bolsas" .. "|r"
  elseif r.estado == "faltan_materiales" then
    local partes = {}
    for id, q in pairs(r.faltan) do partes[#partes + 1] = q .. "× " .. (s.nombres[id] or ("#" .. id)) end
    table.sort(partes)
    return cab .. "|cffffd200" .. L"faltan: " .. table.concat(partes, ", ") .. "|r"
  elseif r.estado == "requisitos_insuficientes" then
    return cab .. "|cffffd200" .. L"te falta la herramienta o el lugar de trabajo" .. "|r"
  elseif r.estado == "requisitos_desconocidos" then
    return cab .. GRIS .. L"herramienta o lugar sin confirmar" .. "|r"
  elseif r.estado == "inventario_desconocido" then
    return cab .. GRIS .. L"no puedo leer tus bolsas ahora" .. "|r"
  end
  return cab .. GRIS .. L"receta sin leer del todo: vuelve a seleccionarla con la ventana abierta" .. "|r"
end

-- Selección en la ventana: se lee al cambiarla (sin tocar la ventana) y en los eventos de la profesión.
local function Enganchar(nombre)
  if type(hooksecurefunc) == "function" and type(_G[nombre]) == "function" then
    pcall(hooksecurefunc, nombre, function() pcall(M.LeerSeleccion) end)
    return true
  end
end
local enganchado = { TradeSkillFrame_SetSelection = false, CraftFrame_SetSelection = false }
function M.Enganchar()
  for k, v in pairs(enganchado) do if not v then enganchado[k] = Enganchar(k) or false end end
end
local ev = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "CRAFT_SHOW", "CRAFT_UPDATE" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
ev:SetScript("OnEvent", function() M.Enganchar(); pcall(M.LeerSeleccion) end)

-- P-R48.5: consulta explicita, sin modificar el plan base.
function M.ContextoComplementario(...)
  local p = GL.Profesiones102
  if type(p) ~= "table" or type(p.Consultar) ~= "function" then return nil end
  local ok, contexto = pcall(p.Consultar, ...)
  if ok then return contexto end
end
