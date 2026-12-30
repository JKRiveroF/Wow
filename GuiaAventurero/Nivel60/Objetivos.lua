-- Nivel60/Objetivos.lua (10.1.0 · F02): objetivos de nivel 60 (equipo, reputación, profesión, oro u otro).
-- Cada objetivo lee su progreso del cliente; si el cliente no da el dato, el estado es «desconocido» (nunca «hecho»).
-- Guardado por personaje en GuiaAventureroDB.n60.objetivos. No usa ni modifica la ruta de leveo. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local L = GL.L
local N = GL.N60
local O = {}
N.Obj = O
O.MAX = 20
O.alCambiar = {}

local TIPOS = { reputacion = true, profesion = true, oro = true, objeto = true, otro = true }
-- Umbrales clásicos de reputación (valor absoluto donde empieza cada rango 1-8). Son los del juego base 1.x;
-- Forever no ha anunciado cambios. Solo se usan para sumar los puntos de varios rangos.
local UMBRAL = { [1] = -42000, [2] = -6000, [3] = -3000, [4] = 0, [5] = 3000, [6] = 9000, [7] = 21000, [8] = 42000 }

local function Num(v)
  if GL.Seguro then v = GL.Seguro(v) end
  if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
  return v
end
local function Entero(v, a, b) v = Num(v); return v and v % 1 == 0 and v >= a and v <= b and v or nil end
local function Ahora() return (time and time()) or 0 end
-- N60-01/02/03: antes de usar los objetivos guardados se revisan: claves que no son un identificador válido o
-- registros que no pasan O.Validar se apartan (copia de diagnóstico en n60.descartados), el contador sigId queda
-- siempre por encima del identificador más alto y el activo debe existir y estar pendiente.
local Sanear
local function Lista()
  local t = N.Datos()
  if not t then return {}, nil end
  Sanear(t)
  return t.objetivos, t
end

local function Clave(o)
  if o.tipo == "reputacion" then return "rep:" .. tostring(o.id) .. ":" .. tostring(o.meta) end
  if o.tipo == "profesion" then return "prof:" .. tostring(o.skill or o.nombre) .. ":" .. tostring(o.meta) end
  if o.tipo == "oro" then return "oro:" .. tostring(o.meta) end
  if o.tipo == "objeto" then return "obj:" .. tostring(o.id) end
  return "otro:" .. tostring(o.texto)
end
O.Clave = Clave

-- Valida un objetivo leído de los guardados o recibido de fuera. Devuelve una copia limpia o nil.
function O.Validar(o)
  if type(o) ~= "table" or not TIPOS[o.tipo] then return nil end
  local c = { tipo = o.tipo, id = nil, creado = Entero(o.creado, 0, 2^31) or Ahora(), hecho = Entero(o.hecho, 0, 2^31),
    nombre = type(o.nombre) == "string" and GL.Cortar(o.nombre, 120) or nil, nota = type(o.nota) == "string" and GL.Cortar(o.nota, 200) or nil }
  if o.tipo == "reputacion" then
    c.id = Entero(o.id, 1, 2^31); c.meta = Entero(o.meta, 2, 8)
    if not c.id or not c.meta then return nil end
  elseif o.tipo == "profesion" then
    c.skill = Entero(o.skill, 1, 2^31); c.meta = Entero(o.meta, 1, 300)
    if (not c.skill and not c.nombre) or not c.meta then return nil end
  elseif o.tipo == "oro" then
    c.meta = Entero(o.meta, 1, 2^31)   -- en cobre
    if not c.meta then return nil end
  elseif o.tipo == "objeto" then
    c.id = Entero(o.id, 1, 2^31)
    if not c.id then return nil end
  else
    c.texto = type(o.texto) == "string" and GL.Cortar(o.texto:gsub("^%s+", ""):gsub("%s+$", ""), 120) or nil
    if not c.texto or c.texto == "" then return nil end
  end
  return c
end

local function Descartar(t, k, o)
  local d = t.descartados
  if type(d) ~= "table" then d = {}; t.descartados = d end
  if #d < 20 then
    local resumen = type(o) == "table" and (tostring(o.tipo) .. ":" .. tostring(o.texto or o.id or o.meta)) or tostring(o)
    d[#d + 1] = { clave = tostring(k), dato = GL.Cortar(resumen, 120) }
  end
end
local function Normal(o, c)
  -- un registro guardado se conserva tal cual si ya es igual a su versión validada en lo que importa
  return Clave(o) == Clave(c) and (o.nombre == nil or type(o.nombre) == "string") and (o.nota == nil or type(o.nota) == "string")
    and (o.hecho == nil or o.hecho == c.hecho) and (o.creado == nil or o.creado == c.creado)
end
Sanear = function(t)
  local lista = t.objetivos
  local maxId = 0
  local malas = nil
  for k, o in pairs(lista) do
    local c = N.IdValido(k) and O.Validar(o) or nil
    if not c then
      malas = malas or {}
      malas[#malas + 1] = k
      Descartar(t, k, o)
    else
      if not Normal(o, c) then lista[k] = c end   -- reasignar una clave existente durante pairs es válido
      if k > maxId then maxId = k end
    end
  end
  for _, k in ipairs(malas or {}) do lista[k] = nil end
  if maxId == 2147483647 then
    -- ID agotado en el extremo: buscar un hueco válido sin perder objetivos.
    if not N.IdValido(t.sigId) or lista[t.sigId] ~= nil then
      t.sigId = 1
      while lista[t.sigId] ~= nil do t.sigId = t.sigId + 1 end
    end
  elseif not N.IdValido(t.sigId) or t.sigId <= maxId then t.sigId = maxId + 1 end
  if t.activo ~= nil and (not N.IdValido(t.activo) or type(lista[t.activo]) ~= "table" or lista[t.activo].hecho) then t.activo = nil end
end
O.Sanear = function() local t = N.Datos(); if t then Sanear(t) end end

------------------------------------------------------------------------
-- Progreso: { estado = "hecho" | "pendiente" | "desconocido", frac = 0..1 | nil, texto = "..." }
------------------------------------------------------------------------
local function Moneda(c)
  if GetCoinTextureString then local ok, t = pcall(GetCoinTextureString, c); if ok and type(t) == "string" then return t end end
  local o = math.floor(c / 10000)
  return (GL.FormatoMiles and GL.FormatoMiles(o) or tostring(o)) .. " o"
end
O.Moneda = Moneda
local function Miles(n) return GL.FormatoMiles and GL.FormatoMiles(n) or tostring(n) end
local function Rango(r)
  local e = GL._reputacion977 and GL._reputacion977.Etiqueta
  if e then local ok, t = pcall(e, r); if ok and type(t) == "string" then return t end end
  return tostring(r)
end
O.Rango = Rango

local function ProgresoRep(o)
  local f = GL.ReputacionPorID977 and select(2, pcall(GL.ReputacionPorID977, o.id))
  if type(f) ~= "table" or not Num(f.rango) then return { estado = "desconocido", texto = L"El juego no da esta reputación ahora." } end
  o.nombre = f.nombre or o.nombre
  if f.rango >= o.meta then return { estado = "hecho", frac = 1, texto = Rango(f.rango) } end
  local valor = Num(f.valor)
  local objetivo = UMBRAL[o.meta]
  if not valor or not objetivo then
    return { estado = "pendiente", texto = Rango(f.rango) .. " → " .. Rango(o.meta) }
  end
  local falta = math.max(0, objetivo - valor)
  local desde = UMBRAL[f.rango] or valor
  local frac = (objetivo - desde) > 0 and math.max(0, math.min(1, (valor - desde) / (objetivo - desde))) or nil
  return { estado = "pendiente", frac = frac, falta = falta,
    texto = Rango(f.rango) .. " → " .. Rango(o.meta) .. " · " .. Miles(falta) .. L" puntos por conseguir" }
end

local function ProgresoProf(o)
  if not GL.NivelProfesion then return { estado = "desconocido", texto = L"No puedo leer las profesiones." } end
  local ok, r, tope = pcall(GL.NivelProfesion, { skill = o.skill, nombre = o.nombre or "" })
  r = ok and Num(r)
  if not r or r < 0 or r % 1 ~= 0 then return { estado = "desconocido", texto = L"No tienes esta profesión o el juego no la da ahora." } end
  if r >= o.meta then return { estado = "hecho", frac = 1, texto = r .. "/" .. o.meta } end
  return { estado = "pendiente", frac = r / o.meta, falta = o.meta - r,
    texto = r .. "/" .. o.meta .. ((Num(tope) and tope < o.meta) and (L" · tope actual " .. tope .. L": busca el siguiente instructor") or "") }
end

local function ProgresoOro(o)
  local ok, m = pcall(GetMoney or function() return nil end)
  m = ok and Num(m)
  if not m or m < 0 or m % 1 ~= 0 then return { estado = "desconocido", texto = L"No puedo leer tu oro." } end
  if m >= o.meta then return { estado = "hecho", frac = 1, texto = Moneda(m) } end
  return { estado = "pendiente", frac = m / o.meta, falta = o.meta - m,
    texto = Moneda(m) .. " / " .. Moneda(o.meta) .. L" (saldo, no beneficio)" }
end

local function ProgresoObjeto(o)
  local GetItemInfo = GL.NombreObjetoCliente or GetItemInfo   -- 10.2.4 (EQ-REAL-001)
  if GetItemInfo and not o.nombre then
    local ok, n = pcall(GetItemInfo, o.id)
    if ok and type(n) == "string" then o.nombre = n end
  end
  local IsEquippedItem = IsEquippedItem or C_Item and C_Item.IsEquippedItem   -- 10.2.4 (EQ-REAL-001)
  local equipado = IsEquippedItem and select(2, pcall(IsEquippedItem, o.id))
  if equipado == true then return { estado = "hecho", frac = 1, texto = L"Equipado" } end
  local fn = GetItemCount or (C_Item and C_Item.GetItemCount)
  if not fn then return { estado = "desconocido", texto = L"No puedo leer tus bolsas." } end
  local ok, n = pcall(fn, o.id, true)
  n = ok and Num(n)
  if not n or n < 0 or n % 1 ~= 0 then return { estado = "desconocido", texto = L"No puedo leer tus bolsas." } end
  if n > 0 then return { estado = "hecho", frac = 1, texto = L"En tus bolsas o banco" } end
  -- 0 en bolsas: solo dice que no lo llevas encima ni en el banco registrado
  return { estado = "pendiente", frac = 0, texto = L"Aún no lo tienes (bolsas, banco visitado y equipo)" }
end

function O.Progreso(o)
  if type(o) ~= "table" then return { estado = "desconocido", texto = "" } end
  if o.tipo == "otro" then
    return o.hecho and { estado = "hecho", frac = 1, texto = L"Hecho" } or { estado = "pendiente", texto = L"Lo marcas tú cuando esté hecho" }
  end
  local f = (o.tipo == "reputacion" and ProgresoRep) or (o.tipo == "profesion" and ProgresoProf)
    or (o.tipo == "oro" and ProgresoOro) or ProgresoObjeto
  local ok, p = pcall(f, o)
  if ok and type(p) == "table" then return p end
  if GL.Fallo then GL.Fallo("N60 progreso " .. tostring(o.tipo), p) end
  return { estado = "desconocido", texto = L"No se pudo comprobar." }
end

function O.Titulo(o)
  if type(o) ~= "table" then return "" end
  if o.tipo == "reputacion" then return (o.nombre or (L"Facción " .. tostring(o.id))) .. ": " .. Rango(o.meta) end
  if o.tipo == "profesion" then return (o.nombre or (L"Profesión " .. tostring(o.skill))) .. " " .. o.meta end
  if o.tipo == "oro" then return L"Ahorrar " .. Moneda(o.meta) .. (o.nota and (" · " .. o.nota) or "") end
  if o.tipo == "objeto" then return o.nombre or (L"Objeto " .. tostring(o.id)) end
  return o.texto or ""
end
local ETIQUETA = { reputacion = "REPUTACIÓN", profesion = "PROFESIÓN", oro = "ORO", objeto = "EQUIPO", otro = "OBJETIVO" }
function O.Etiqueta(o) return L(ETIQUETA[o and o.tipo] or "OBJETIVO") end

------------------------------------------------------------------------
-- Operaciones
------------------------------------------------------------------------
local function Avisar(motivo, id)
  for i = 1, #O.alCambiar do
    local ok, e = pcall(O.alCambiar[i], motivo, id)
    if not ok and GL.Fallo then GL.Fallo("N60 objetivos", e) end
  end
end

function O.Todos()
  local lista = Lista()
  local l = {}
  for id, o in pairs(lista) do if type(o) == "table" then l[#l + 1] = { id = id, o = o } end end
  table.sort(l, function(a, b) return a.id < b.id end)
  return l
end
function O.Pendientes()
  local l = {}
  for _, x in ipairs(O.Todos()) do if not x.o.hecho then l[#l + 1] = x end end
  return l
end
function O.Activo()
  local lista, t = Lista()
  if not t or not t.activo then return nil end
  local o = lista[t.activo]
  if type(o) ~= "table" then t.activo = nil; return nil end
  return o, t.activo
end

-- Añade (o reutiliza si ya existe) y, si se pide o no hay ninguno activo, lo deja activo. Devuelve el id o nil y motivo.
function O.Anadir(o, activar)
  local c = O.Validar(o)
  if not c then return nil, "invalido" end
  local lista, t = Lista()
  if not t then return nil, "singuardados" end
  local k = Clave(c)
  for id, x in pairs(lista) do
    if type(x) == "table" and Clave(x) == k then
      if x.hecho == nil and (activar or not t.activo) then t.activo = id end
      Avisar("anadir", id)
      return id, "existia"
    end
  end
  local n = 0
  for _ in pairs(lista) do n = n + 1 end
  if n >= O.MAX then
    -- se hace sitio quitando el hecho más antiguo; si no hay ninguno hecho, no se añade
    local viejo
    for id, x in pairs(lista) do if type(x) == "table" and x.hecho and (not viejo or x.hecho < lista[viejo].hecho) then viejo = id end end
    if not viejo then return nil, "lleno" end
    lista[viejo] = nil
  end
  local id = t.sigId
  while N.IdValido(id) and lista[id] ~= nil do id = id + 1 end   -- N60-01: nunca sobrescribir un objetivo guardado
  if not N.IdValido(id) then
    id = 1
    while lista[id] ~= nil do id = id + 1 end
  end
  t.sigId = id < 2147483647 and id + 1 or 1
  lista[id] = c
  if activar or not t.activo then t.activo = id end
  Avisar("anadir", id)
  return id
end

function O.Fijar(id)
  local lista, t = Lista()
  if not t or type(lista[id]) ~= "table" or lista[id].hecho then return false end
  t.activo = id
  Avisar("fijar", id)
  return true
end

function O.Quitar(id)
  local lista, t = Lista()
  if not t then return false end
  id = id or t.activo
  if not id or lista[id] == nil then return false end
  lista[id] = nil
  if t.activo == id then t.activo = nil end
  Avisar("quitar", id)
  return true
end

-- Pasa al siguiente objetivo pendiente (en orden de creación, dando la vuelta)
function O.Cambiar()
  local _, t = Lista()
  if not t then return nil end
  local p = O.Pendientes()
  if #p == 0 then t.activo = nil; Avisar("cambiar"); return nil end
  local sig = p[1].id
  for i, x in ipairs(p) do if x.id == t.activo then sig = p[i % #p + 1].id end end
  t.activo = sig
  Avisar("cambiar", sig)
  return sig
end

-- Marca a mano (solo los de tipo «otro»: los demás se comprueban con el juego)
function O.MarcarHecho(id)
  local lista, t = Lista()
  id = id or (t and t.activo)
  local o = id and lista[id]
  if type(o) ~= "table" or o.tipo ~= "otro" then return false end
  o.hecho = Ahora()
  if t.activo == id then t.activo = nil end
  Avisar("hecho", id)
  return true
end

-- Revisa los pendientes con el juego. Un objetivo pasa a hecho solo con el dato del cliente (nunca por desconocido).
-- Si el activo se cumple, se avisa una vez y el siguiente pendiente pasa a activo. Devuelve cuántos se cumplieron.
function O.Revisar()
  local lista, t = Lista()
  if not t then return 0 end
  local n = 0
  for id, o in pairs(lista) do
    if type(o) == "table" and not o.hecho and o.tipo ~= "otro" then
      local p = O.Progreso(o)
      if p.estado == "hecho" then
        o.hecho = Ahora(); n = n + 1
        if GL.Mensaje then GL.Mensaje(L"objetivo cumplido: " .. O.Titulo(o)) end
        if t.activo == id then t.activo = nil end
      end
    end
  end
  if n > 0 then
    if not t.activo then local p = O.Pendientes(); t.activo = p[1] and p[1].id or nil end
    Avisar("revisar")
  end
  return n
end

------------------------------------------------------------------------
-- Sugerencias a partir de lo que el juego dice del personaje (no se añaden solas)
------------------------------------------------------------------------
function O.Sugerencias(maxPedido)
  maxPedido = maxPedido or 6
  local max = 12
  local l, porTipo = {}, {}
  local TOPE = { profesion = 2, reputacion = 3, oro = 1 }   -- variedad: no llenar la lista con un solo tipo
  local function Poner(o, por)
    if #l >= max or (porTipo[o.tipo] or 0) >= (TOPE[o.tipo] or max) then return end
    local c = O.Validar(o)
    if not c then return end
    local k = Clave(c)
    for _, x in ipairs(O.Todos()) do if Clave(x.o) == k then return end end
    l[#l + 1] = { o = c, por = por }
    porTipo[c.tipo] = (porTipo[c.tipo] or 0) + 1
  end
  -- profesiones de la ruta que aún no están en 300
  local R = GL.RUTA
  for _, p in ipairs((R and R.profesiones) or {}) do
    if GL.NivelProfesion and not p.vacia then
      local ok, n = pcall(GL.NivelProfesion, p)
      n = ok and Num(n)
      if n and n < 300 then Poner({ tipo = "profesion", skill = p.skill, nombre = p.nombre, meta = 300 }, L"Profesión: " .. n .. "/300") end
    end
  end
  -- reputaciones con ficha en la guía, de tu facción, que aún no están en exaltado (meta: el rango siguiente)
  if GL.DatosReputacion and GL.LeerReputaciones977 then
    local ok, fichas = pcall(GL.DatosReputacion)
    local okR, lista = pcall(GL.LeerReputaciones977)
    if ok and type(fichas) == "table" and okR and type(lista) == "table" then
      local cand = {}
      for _, f in ipairs(lista) do
        local ficha = f.id and fichas[f.id]
        if Num(f.rango) and f.rango >= 4 and f.rango < 8 and ficha and not ficha.pendiente
          and not (GL.AvisoFaccion977 and GL.AvisoFaccion977(ficha, f.id)) then
          cand[#cand + 1] = f
        end
      end
      -- primero las más cerca del rango siguiente
      table.sort(cand, function(a, b)
        local fa = (Num(a.max) and Num(a.min) and a.max > a.min) and ((a.valor or 0) - a.min) / (a.max - a.min) or 0
        local fb = (Num(b.max) and Num(b.min) and b.max > b.min) and ((b.valor or 0) - b.min) / (b.max - b.min) or 0
        return fa > fb
      end)
      for _, f in ipairs(cand) do
        Poner({ tipo = "reputacion", id = f.id, meta = f.rango + 1, nombre = f.nombre }, L"Reputación: " .. Rango(f.rango))
      end
    end
  end
  -- oro: el siguiente escalón redondo por encima de tu saldo
  local ok, m = pcall(GetMoney or function() return nil end)
  m = ok and Num(m)
  if m then
    for _, oro in ipairs({ 100, 250, 500, 1000, 2500, 5000 }) do
      if m < oro * 10000 then Poner({ tipo = "oro", meta = oro * 10000 }, L"Oro: siguiente escalón"); break end
    end
  end
  -- intercaladas por tipo (profesión, reputación, oro, ...) y recortadas a lo pedido
  local grupos, orden = {}, {}
  for _, x in ipairs(l) do
    if not grupos[x.o.tipo] then grupos[x.o.tipo] = {}; orden[#orden + 1] = x.o.tipo end
    table.insert(grupos[x.o.tipo], x)
  end
  local r, i = {}, 1
  while #r < maxPedido do
    local alguno = false
    for _, tp in ipairs(orden) do
      local x = grupos[tp][i]
      if x and #r < maxPedido then r[#r + 1] = x; alguno = true end
    end
    if not alguno then break end
    i = i + 1
  end
  return r
end

-- /ga objetivo [quitar | cambiar | hecho | oro <n> | <enlace de objeto> | <texto>]
GL.comandos = GL.comandos or {}
GL.comandos["objetivo"] = function(resto)
  resto = type(resto) == "string" and resto:gsub("^%s+", ""):gsub("%s+$", "") or ""
  local M = GL.Mensaje or print
  if resto == "" then
    local a = O.Activo()
    M(a and (L"objetivo: " .. O.Titulo(a) .. " · " .. (O.Progreso(a).texto or "")) or L"no tienes objetivo de nivel 60. Elige uno en la Guía.")
    return
  end
  if resto == "quitar" or resto == "remove" then M(O.Quitar() and L"objetivo quitado." or L"no hay objetivo activo."); return end
  if resto == "cambiar" or resto == "next" then local id = O.Cambiar(); M(id and (L"objetivo: " .. O.Titulo(O.Activo())) or L"no hay objetivos pendientes."); return end
  if resto == "hecho" or resto == "done" then M(O.MarcarHecho() and L"objetivo marcado como hecho." or L"solo se marcan a mano los objetivos de texto."); return end
  local oro = resto:match("^oro%s+(%d+)$") or resto:match("^gold%s+(%d+)$")
  if oro then local id = O.Anadir({ tipo = "oro", meta = tonumber(oro) * 10000 }, true); M(id and (L"objetivo: " .. O.Titulo(O.Activo())) or L"no se pudo añadir."); return end
  -- /ga pasa el texto a minúsculas: el enlace llega como |hitem:...; el nombre se lee luego del juego
  local item = resto:match("[Hh]item:(%d+)") or resto:match("^item:(%d+)$")
  if item then
    local id = O.Anadir({ tipo = "objeto", id = tonumber(item) }, true)
    M(id and (L"objetivo: " .. O.Titulo(O.Activo())) or L"no se pudo añadir."); return
  end
  local id = O.Anadir({ tipo = "otro", texto = resto }, true)
  M(id and (L"objetivo: " .. O.Titulo(O.Activo())) or L"no se pudo añadir.")
end

-- Revisión por eventos (sin refrescos continuos); se agrupan en una sola revisión por segundo
local espera = false
local function Programar()
  if espera or not N.AlMaximo() then return end
  espera = true
  local function Hacer() espera = false; pcall(O.Revisar) end
  if C_Timer and C_Timer.After then C_Timer.After(1, Hacer) else Hacer() end
end
local ev = CreateFrame("Frame")
for _, e in ipairs({ "UPDATE_FACTION", "PLAYER_MONEY", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "PLAYER_ENTERING_WORLD" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
ev:SetScript("OnEvent", Programar)
O.Programar = Programar
