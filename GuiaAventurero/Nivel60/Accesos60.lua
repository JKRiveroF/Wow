-- Nivel60/Accesos60.lua (10.1.0 · Alpha 14, A03): accesos a bandas al nivel 60, con el contrato A03 R4.
-- Separa lo que antes iba junto:
--   · cadena (completa / incompleta / desconocida): la cuenta Mazmorras60 con los pasos de Datos94; aquí se
--     añaden las alternativas OR (Onyxia, Alianza: 6403 o 99435 cuentan como un solo paso) y el inicio de la
--     cadena de la Horda en Forever (98325), sin tocar Datos94.
--   · posesión utilizable (sí / no / desconocida): la llave en las bolsas o equipada. El banco nunca cuenta.
--     Completar una cadena no acredita la llave, y la llave no se da por perdida si no se puede leer.
--   · desbloqueo interior de Cavernas del Túmulo (A03 R2): fragmentos 0–5/5 → gema → 96265 → 96266 (materiales
--     con cantidades reales) → Broche de los Celadores. Una etapa superada no vuelve a contarse (0/5 tras
--     combinar no es un retroceso). La entrada general no necesita el broche.
--   · reservas por cantidad (A03-R4-T11): mientras 96266 no esté hecha se reservan 2 Lingotes de arcanita y
--     1 Esencia eterna superior (solo lo necesario; el excedente no se protege). GL.CantidadReservada60(id) queda
--     conectada a la selección de descartes y a las dos lecturas de la venta en Mejoras.lua.
-- IDs tomados de A03 R4 (CSV de misiones y objetos, con sus fuentes); siguen sin verificar en Forever y la
-- interfaz lo dice. Sin ventanas nuevas ni atajos. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local L = GL.L
local N = GL.N60
local A = {}
N.Accesos = A
local GRIS, VERDE, AMARILLO = "|cff8a8d99", "|cff40d060", "|cffffd200"

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if r[1] then return unpack(r, 2, 6) end
end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Entero(v) return Publico(v) and type(v) == "number" and v == v and v >= 0 and v < 2^31 and v % 1 == 0 end

------------------------------------------------------------------------
-- Datos A03 R4 (sin verificar en Forever)
------------------------------------------------------------------------
A.ALTERNATIVAS = { [6403] = { 99435 } }                -- «La gran farsa»: OR exclusivo, no exigir ambas
A.INICIO = { ["Guarida de Onyxia"] = { H = { { q = 98325, n = "Sangre y truenos", ing = "Blood and Thunder", nivel = 60 } } } }   -- inicio Horda en Forever
A.LLAVES = {
  ["Guarida de Onyxia"] = { id = 16309, nombre = "Amuleto del Fuego de Dragón", ranura = 2 },
  ["Cavernas del Túmulo"] = { id = 277136, nombre = "Broche de los Celadores", interior = true },
}
A.FRAGMENTOS = { 277172, 277175, 277174, 277178, 277179 }
A.GEMA = 277154
A.MISION_GEMA, A.MISION_BROCHE, A.MISION_ESTATUILLA = 96265, 96266, 97267
A.MATERIALES = { { id = 12360, n = 2, nombre = "Lingote de arcanita" }, { id = 16203, n = 1, nombre = "Esencia eterna superior" }, { id = 277153, n = 1, nombre = "Filigrana intrincada" } }
A.ESTATUILLA = 275985
A.RESERVABLES = { [12360] = true, [16203] = true }   -- materiales comunes: por cantidad; la filigrana ya está protegida

------------------------------------------------------------------------
-- Lecturas
------------------------------------------------------------------------
local function Bolsas(id)
  local fn = GetItemCount or (C_Item and C_Item.GetItemCount)
  local n = Seguro(fn, id)          -- sin includeBank: el banco no es posesión utilizable
  if Entero(n) then return n end
end
A.Bolsas = Bolsas
-- Ranura legible: (true, id o nil si está vacía); ilegible: false
local function Ranura(ranura)
  if type(GetInventoryItemID) ~= "function" then return false end
  local ok, id = pcall(GetInventoryItemID, "player", ranura)
  if not ok or not Publico(id) then return false end
  if id ~= nil and not Entero(id) then return false end
  return true, id
end
-- "si" / "no" / "desconocida"
function A.Posesion(llave)
  if type(llave) ~= "table" or not Entero(llave.id) then return "desconocida" end
  local b = Bolsas(llave.id)
  if b and b > 0 then return "si" end
  local legible, eq = true, nil
  if llave.ranura then legible, eq = Ranura(llave.ranura) end
  if legible and eq == llave.id then return "si" end
  if b == 0 and legible then return "no" end
  return "desconocida"
end

local function Estado(q)
  local M = N.Mazmorras
  if not M or type(M.EstadoMision) ~= "function" then return "desconocida" end
  local ok, e = pcall(M.EstadoMision, q)
  return ok and e or "desconocida"
end
A.Estado = Estado

-- Estado de un paso con alternativas OR: hecha si lo está cualquiera; después entrega, activa, desconocida, pendiente.
local ORDEN = { hecha = 5, entrega = 4, activa = 3, desconocida = 2, pendiente = 1 }
function A.EstadoPaso(q, estadoFn)
  estadoFn = estadoFn or Estado
  local mejor = estadoFn(q)
  for _, alt in ipairs(A.ALTERNATIVAS[q] or {}) do
    local e = estadoFn(alt)
    if (ORDEN[e] or 0) > (ORDEN[mejor] or 0) then mejor = e end
  end
  return mejor
end

-- Pasos de una banda para un lado: el inicio de Forever (si lo hay) delante de los de Datos94 (sin copiarlos).
function A.Pasos(clave, lado, pasos)
  local extra = A.INICIO[clave] and lado and A.INICIO[clave][lado]
  if type(pasos) ~= "table" or not extra then return pasos end
  local r = {}
  local presentes = {}
  for _, p in ipairs(pasos) do if p.q then presentes[p.q] = true end end
  for _, p in ipairs(extra) do if not presentes[p.q] then r[#r + 1] = p end end
  for _, p in ipairs(pasos) do r[#r + 1] = p end
  return r
end

------------------------------------------------------------------------
-- P-16. Muestras de la patrulla del PNJ 10182 en QuestieDB Forever 1fe38c7.
-- Los puntos se eligen al abrir la lista. No hay telemetría de la posición actual.
local patrulla = {
  [1444] = { "Feralas", {46.39,18.25}, {46.46,15.61}, {45.98,12.82}, {45.85,10.83}, {44.91,8.8}, {44.98,6.9}, {45.86,4.86}, {45.54,3.04} },
  [1443] = { "Desolace", {42.44,97.05}, {41.84,85.5}, {43.4,76.61}, {51.52,72.62}, {48.34,58.28}, {50.88,41.38}, {61.15,35.23}, {61.75,18.44}, {53.6,7.68} },
  [1442] = { "Sierra Espolón", {29.72,77.99}, {30.2,76.88}, {30.22,75.1} },
}
local rexxar = { [6567] = { T=true }, [6568] = { A=true }, [6601] = { T=true }, [6602] = { A=true, T=true } }
function A.Destino(q, accion)
  if q == 98325 then
    return { a = accion, q = q, m = 1418, x = 5.81, y = 47.52, z = L"Tierras Inhóspitas", n = L"Señor de la guerra Dientegore" }
  end
  if q == 99435 and accion == "T" then
    return { a = accion, q = q, m = 1453, x = 80.21, y = 38.35, z = L"Ciudad de Ventormenta", n = L"Alto Señor Bolvar Fordragon" }
  end
  if not (rexxar[q] and rexxar[q][accion]) then return end
  local mapa, punto = 1443, patrulla[1443][6]
  if type(GL.PosicionJugador) == "function" then
    local ok, m, x, y = pcall(GL.PosicionJugador)
    if ok and Publico(m) and Publico(x) and Publico(y) and patrulla[m] and type(x) == "number" and type(y) == "number" then
      local mejor = math.huge
      for i = 2, #patrulla[m] do
        local p = patrulla[m][i]
        local d = (x*100-p[1])^2 + ((y*100-p[2])*2/3)^2
        if d < mejor then mejor, punto, mapa = d, p, m end
      end
    end
  end
  return { a = accion, q = q, m = mapa, x = punto[1], y = punto[2], z = L(patrulla[mapa][1]),
    patrulla = true, n = L"Patrulla de Rexxar entre Feralas, Desolace y Sierra Espolón. El punto es orientativo." }
end

-- Cavernas del Túmulo: desbloqueo interior por etapas
------------------------------------------------------------------------
function A.Tumulo()
  local r = { etapa = nil, fragmentos = 0, fragmentosLeidos = true, materiales = {} }
  local m96265, m96266 = Estado(A.MISION_GEMA), Estado(A.MISION_BROCHE)
  r.m96265, r.m96266 = m96265, m96266
  r.broche = A.Posesion(A.LLAVES["Cavernas del Túmulo"])
  local gema = Bolsas(A.GEMA)
  r.gema = gema
  for _, id in ipairs(A.FRAGMENTOS) do
    local n = Bolsas(id)
    if n == nil then r.fragmentosLeidos = false elseif n > 0 then r.fragmentos = r.fragmentos + 1 end
  end
  for _, m in ipairs(A.MATERIALES) do
    r.materiales[#r.materiales + 1] = { id = m.id, n = m.n, nombre = m.nombre, tienes = Bolsas(m.id) }
  end
  local est = Bolsas(A.ESTATUILLA)
  r.estatuilla = est and est > 0 or nil
  -- etapa vigente: la más avanzada acreditada (nunca se retrocede por haber consumido objetos)
  if r.broche == "si" then r.etapa = "broche"
  elseif m96266 == "hecha" then r.etapa = "sin_broche"            -- hecha, pero sin broche detectado: no se acredita
  elseif m96265 == "hecha" then r.etapa = "materiales"
  elseif gema and gema > 0 or m96265 == "activa" or m96265 == "entrega" then r.etapa = "gema"
  elseif m96265 == "desconocida" or not r.fragmentosLeidos then r.etapa = "desconocida"
  else r.etapa = "fragmentos" end
  return r
end

-- Cantidad reservada de un material (solo la necesaria para 96266 mientras no esté hecha). nil = no se sabe.
function A.Reserva(id)
  if not A.RESERVABLES[id] then return 0 end
  local m = Estado(A.MISION_BROCHE)
  if m == "hecha" then return 0 end
  if m == "desconocida" then return nil end
  for _, x in ipairs(A.MATERIALES) do
    if x.id == id then
      local b = Bolsas(id)
      if b == nil then return nil end
      return math.min(b, x.n)
    end
  end
  return 0
end
GL.CantidadReservada60 = function(id) if N.AlMaximo and N.AlMaximo() then return A.Reserva(id) end return 0 end

local function Nombre(id, porDefecto)
  local n = Seguro(GL.NombreObjetoCliente or GetItemInfo, id)   -- 10.2.4 (EQ-REAL-001)
  if type(n) == "string" and n ~= "" and Publico(n) then return n end
  return L(porDefecto)
end

------------------------------------------------------------------------
-- Líneas para la fila de la banda (Mazmorras60.Detalle)
------------------------------------------------------------------------
function A.Lineas(e)
  if type(e) ~= "table" or e.tipo ~= "banda" then return nil end
  local p = {}
  local llave = A.LLAVES[e.clave]
  if e.clave == "Cavernas del Túmulo" then
    local t = A.Tumulo()
    if t.etapa == "broche" then
      p[#p + 1] = VERDE .. L"Broche de los Celadores en tus bolsas" .. "|r"
    elseif t.etapa == "sin_broche" then
      p[#p + 1] = AMARILLO .. L"96266 hecha, pero no veo el broche en tus bolsas: acceso interior sin acreditar" .. "|r"
    elseif t.etapa == "materiales" then
      local partes = {}
      for _, m in ipairs(t.materiales) do
        partes[#partes + 1] = (m.tienes and math.min(m.tienes, m.n) or "?") .. "/" .. m.n .. " " .. Nombre(m.id, m.nombre)
      end
      p[#p + 1] = AMARILLO .. L"Puerta interior (96266): " .. table.concat(partes, ", ") .. "|r"
      local fil = t.materiales[3]
      if fil and fil.tienes == 0 then p[#p + 1] = GRIS .. L"Filigrana: Nelanna Keeneye (Honorable); tu reputación y el precio, sin confirmar" .. "|r" end
    elseif t.etapa == "gema" then
      p[#p + 1] = AMARILLO .. L"Puerta interior: entrega la gema corrupta (96265)" .. "|r"
    elseif t.etapa == "fragmentos" then
      p[#p + 1] = AMARILLO .. L"Puerta interior: fragmentos " .. t.fragmentos .. "/5" .. "|r"
        .. (t.fragmentos == 5 and (GRIS .. " · " .. L"listos para combinar" .. "|r") or "")
    else
      p[#p + 1] = GRIS .. L"Puerta interior: estado sin confirmar" .. "|r"
    end
    if t.etapa ~= "broche" then p[#p + 1] = GRIS .. L"La entrada general no necesita el broche" .. "|r" end
    if t.estatuilla then p[#p + 1] = GRIS .. L"Estatuilla de búho: opción de reputación (97267), no obligatoria" .. "|r" end
  elseif llave then
    local pos = A.Posesion(llave)
    local a = e.acceso or {}
    local completa = a.total and a.hechas >= a.total
    if pos == "si" then
      p[#p + 1] = VERDE .. Nombre(llave.id, llave.nombre) .. L": lo llevas" .. "|r"
    elseif pos == "no" and completa then
      p[#p + 1] = AMARILLO .. L"Cadena completa, pero no llevas " .. Nombre(llave.id, llave.nombre) .. L" (el banco no cuenta)" .. "|r"
    elseif pos == "no" then
      p[#p + 1] = GRIS .. L"Llave: " .. Nombre(llave.id, llave.nombre) .. L", no la llevas" .. "|r"
    else
      p[#p + 1] = GRIS .. L"Llave: " .. Nombre(llave.id, llave.nombre) .. L", sin confirmar" .. "|r"
    end
  else
    return nil
  end
  p[#p + 1] = GRIS .. L"(datos de Forever sin verificar)" .. "|r"
  return table.concat(p, GRIS .. " · |r")
end
