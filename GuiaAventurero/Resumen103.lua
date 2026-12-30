-- Resumen103.lua (10.2.4): lo que ha dado una visita a una mazmorra o banda.
--  · Mientras estás dentro apunta los jefes que caen y lo que había al entrar: bolsas, dinero, nivel y misiones.
--  · Al salir compara y lo enseña en Guía › Ahora: jefes, misiones por entregar, botín y lo que quedó a medias.
--  · Si mueres y sales como fantasma, la visita sigue abierta: el resumen espera a que salgas con vida.
-- El botín sale de comparar tus bolsas y lo que llevas puesto, no del chat ni del registro de combate. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 then return end
local V, C = GL.V103, GL.colores
local T = V.T
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {} end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Num(v) return Publico(v) and type(v) == "number" and v == v and v or nil end
local function Leer(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if not ok then return nil end
  if not Publico(a) then a = nil end   -- un «false» del juego se queda en false
  if not Publico(b) then b = nil end
  if not Publico(c) then c = nil end
  return a, b, c
end
local function Ahora() return time and time() or 0 end
local function Fantasma() return Leer(UnitIsDeadOrGhost, "player") == true end
local VUELTA = 3600   -- volver a la misma antes de una hora sigue la misma visita

------------------------------------------------------------------------
-- Lo que llevas encima
------------------------------------------------------------------------
-- { [enlace corto] = { n = cuántos, id, enlace } } o nil si las bolsas aún no se pueden leer
local function Inventario()
  local num = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local enl = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
  local inf = C_Container and C_Container.GetContainerItemInfo
  if not num or not enl then return nil end
  local r, huecos = {}, 0
  local function Meter(e, n)
    local id, resto = e:match("item:(%d+):?([%-%d:]*)")
    if not id then return end
    -- el sufijo distingue dos piezas con el mismo nombre base; el resto del enlace cambia solo
    local campo, sufijo = 0, ""
    for x in (resto .. ":"):gmatch("([%-%d]*):") do campo = campo + 1; if campo == 6 then sufijo = x end end
    local k = id .. ":" .. sufijo
    local o = r[k] or { n = 0, id = tonumber(id), enlace = e }
    o.n = o.n + n
    r[k] = o
  end
  for b = 0, 4 do
    local n = Num(Leer(num, b)) or 0
    huecos = huecos + n
    for s = 1, n do
      local e = Leer(enl, b, s)
      if type(e) == "string" then
        local i = Leer(inf, b, s)
        Meter(e, type(i) == "table" and Num(i.stackCount) or 1)
      end
    end
  end
  if huecos == 0 then return nil end
  for i = 1, 19 do local e = Leer(GetInventoryItemLink, "player", i); if type(e) == "string" then Meter(e, 1) end end
  return r
end
local function Cuentas(inv) if not inv then return nil end; local r = {}; for k, o in pairs(inv) do r[k] = o.n end; return r end
-- Lo que merece salir: de calidad verde en adelante, recetas, llaves y tus favoritos
local function Interesa(id)
  if GL.EsFavorito103("obj", id) then return true end
  local q = V.CalidadObjeto(id)
  if q and q >= 2 then return true end
  local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  local ok, _, _, _, _, _, clase = pcall(f or function() end, id)
  return ok and (Num(clase) == 9 or Num(clase) == 13)
end

------------------------------------------------------------------------
-- La visita: db.visita103
------------------------------------------------------------------------
local function Mazmorra(clave, banda)
  local lista = banda and (GL.D94 and GL.D94.bandas) or (GL.TodasMazmorras103 and GL.TodasMazmorras103())
  for _, m in ipairs(lista or {}) do if (m.clave or m.n) == clave then return m end end
end
local function Lista(q) return GL.ObjetivosListos and Leer(GL.ObjetivosListos, q) == true end
local function EnDiario(q) return GL.MisionEnDiario and Leer(GL.MisionEnDiario, q) == true end
local function Misiones(m, fn)
  local vistas = {}
  for _, x in ipairs(m and m.misiones or {}) do
    local q = tonumber(x.q)
    if q and not vistas[q] then vistas[q] = true; fn(q, x.n) end
  end
end
local function Actual()   -- la mazmorra en la que estás; false si estás fuera; nil si no se sabe
  local dentro, tipo = Leer(IsInInstance)
  if type(dentro) ~= "boolean" then return nil end
  if not dentro or (tipo ~= "party" and tipo ~= "raid") then return false end
  local nombre = Leer(GetInstanceInfo)
  local B = GL._modoMazmorra and GL._modoMazmorra.Buscar
  if type(nombre) ~= "string" or nombre == "" or not B then return nil end
  return B[tipo](nombre) or nil, tipo == "raid"
end
local function Base(p)
  p.bolsas0, p.dinero0 = Cuentas(Inventario()), Num(Leer(GetMoney))
end
local function Empezar(m, banda)
  local p = DB().visita103
  local clave = m.clave or m.n
  if type(p) == "table" and p.clave == clave and not p.reiniciada and p.fin and Ahora() - p.fin < VUELTA then
    p.abierta, p.ini, p.fin = true, Ahora(), nil
    Base(p)
    return p
  end
  p = { clave = clave, n = m.n, banda = banda or nil, abierta = true, ini = Ahora(), dur = 0, nivel0 = Num(Leer(UnitLevel, "player")),
    dinero = 0, jefes = {}, hechas = {}, botin = {} }
  Misiones(m, function(q) if GL.EstadoMision1022(q) == "hecha" then p.hechas[q] = true end end)
  Base(p)
  DB().visita103 = p
  return p
end
-- Los jefes que haya apuntado el modo mazmorra en esta misma visita
local function Sumar(p)
  local x = DB().mazMuertos
  if type(x) == "table" and x.clave == p.clave and type(x.jefes) == "table" and x.activa == true then
    for k, si in pairs(x.jefes) do if si == true then p.jefes[k] = true end end
  end
end
local function Cerrar(p)
  p.abierta, p.fin = false, Ahora()
  p.dur = (p.dur or 0) + math.max(0, p.fin - (p.ini or p.fin))
  p.nivel1 = Num(Leer(UnitLevel, "player"))
  local inv = p.bolsas0 and Inventario()
  if inv then
    p.leido = true
    for k, o in pairs(inv) do
      local mas = o.n - (p.bolsas0[k] or 0)
      if mas > 0 and Interesa(o.id) then
        local ya
        for _, b in ipairs(p.botin) do if b.k == k then ya = b end end
        if ya then ya.n = ya.n + mas else p.botin[#p.botin + 1] = { k = k, id = o.id, n = mas, enlace = o.enlace } end
      end
    end
  end
  local d = Num(Leer(GetMoney))
  if d and p.dinero0 then p.dinero = (p.dinero or 0) + d - p.dinero0 end
  p.bolsas0, p.dinero0 = nil, nil
  local m = Mazmorra(p.clave, p.banda)
  p.entregadas = 0
  local listas = 0
  Misiones(m, function(q)
    if not p.hechas[q] and GL.EstadoMision1022(q) == "hecha" then p.entregadas = p.entregadas + 1 end
    if EnDiario(q) and Lista(q) then listas = listas + 1 end
  end)
  -- Entrar y salir sin hacer nada no deja resumen
  if not next(p.jefes) and #p.botin == 0 and p.entregadas == 0 and (p.dur < 300 or listas == 0) then
    DB().visita103 = nil
    return
  end
  GL.resumenNuevo103 = true
  if GL.Mensaje then GL.Mensaje(T("tienes el resumen de ", "your summary of ") .. p.n .. T(" en Guía › Ahora.", " is in Guide › Now.")) end
  if GL.Refrescar then GL.Refrescar() end
end
local function Revisar()
  local m, banda = Actual()
  if m == nil then return end
  local p = DB().visita103
  local abierta = type(p) == "table" and p.abierta and p or nil
  if m then
    if abierta and abierta.clave ~= (m.clave or m.n) then Cerrar(abierta); abierta = nil end
    p = abierta or Empezar(m, banda)
    if not p.bolsas0 then Base(p) end   -- las bolsas no estaban listas al entrar
    Sumar(p)
  elseif abierta and not Fantasma() then Cerrar(abierta) end
end
GL.Visita103 = { Revisar = Revisar }

-- El modo mazmorra avisa de cada jefe que apunta
function GL.alMatarJefe103(k)
  local p = DB().visita103
  if type(p) == "table" and p.abierta and k then p.jefes[k] = true end
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_UNGHOST", "PLAYER_ALIVE", "ENCOUNTER_END", "BOSS_KILL", "CHAT_MSG_SYSTEM" }) do
  GL.EventoOpcional(ev, e)
end
local espera = false
ev:SetScript("OnEvent", function(_, e, a1, a2, _, _, a5, a6)
  local p = DB().visita103
  p = type(p) == "table" and p or nil
  if e == "ENCOUNTER_END" or e == "BOSS_KILL" then   -- también cuenta con el modo mazmorra apagado o cerrado con «Salir»
    if not (p and p.abierta) or (e == "ENCOUNTER_END" and not (Publico(a5) and (a5 == 1 or a5 == true))) then return end
    local m = Mazmorra(p.clave, p.banda)
    local caidos = e == "ENCOUNTER_END" and GL.CaidosEncuentro103(a6) or {}
    caidos[#caidos + 1] = { n = Publico(a2) and a2 or nil, encuentro = Publico(a1) and type(a1) == "number" and a1 or nil }
    for _, x in ipairs(m and caidos or {}) do
      for _, j in ipairs(GL.JefesMuertos103(p.clave, x.n, x.npc, x.encuentro)) do p.jefes[j.nombreOriginal977 or j.ing or j.n] = true end
    end
    return
  elseif e == "CHAT_MSG_SYSTEM" then   -- «X se ha reiniciado»: la próxima vez es otra visita
    if p and not p.abierta and Publico(a1) and type(a1) == "string" and type(INSTANCE_RESET) == "string" then
      for _, n in pairs({ p.n, p.clave, GL.EnIngles and GL.EnIngles(p.clave) }) do
        local ok, t = pcall(string.format, INSTANCE_RESET, n)
        if ok and t == a1 then p.reiniciada = true end
      end
    end
    return
  end
  if espera or not (C_Timer and C_Timer.After) then return end
  espera = true
  -- al cargar una zona, las bolsas y las misiones tardan un momento
  C_Timer.After(e == "PLAYER_ENTERING_WORLD" and (a1 == true or a2 == true) and 8 or 2.5, function()
    espera = false
    if GL._modoMazmorra then pcall(GL._modoMazmorra.Mirar) end
    local ok, err = pcall(Revisar)
    if not ok then GL.Fallo("resumen", err) end
  end)
end)

------------------------------------------------------------------------
-- Cómo se ve: arriba del todo en Guía › Ahora
------------------------------------------------------------------------
local ENTREGA = "Interface\\GossipFrame\\ActiveQuestIcon"
local function Tiempo(s)
  local min = math.floor((s or 0) / 60)
  if min < 1 then return nil end
  if min < 60 then return min .. " min" end
  return math.floor(min / 60) .. " h " .. min % 60 .. " min"
end
-- La última visita terminada, o nil
function GL.UltimaVisita103()
  local p = DB().visita103
  return type(p) == "table" and not p.abierta and p.fin and p or nil
end
-- Misiones de esa mazmorra: listas para entregar y a medias. Se miran ahora, así que la lista baja al entregarlas.
function GL.PorEntregar103(m)
  local listas, medias = {}, {}
  Misiones(m, function(q, n)
    if not EnDiario(q) then return end
    n = GL.NombreMision1022(q) or n or "?"
    if Lista(q) then listas[#listas + 1] = { q = q, n = n } else medias[#medias + 1] = n end
  end)
  return listas, medias
end
function GL.FilaEntrega103(c, x)
  local d = GL.EntregaRuta103(x.q)
  local quien = GL.EntregaMision1022(x.q)
  c:Fila({ icono = ENTREGA, coords = { 0, 1, 0, 1 }, ladoIcono = 20, nombre = x.n, detalle = quien and (T("Entrega a ", "Turn in to ") .. quien) or T("Lista para entregar", "Ready to turn in"),
    destino = d, hueco = true, ayudaTitulo = x.n, ayudaTexto = quien, enlace = function() if GL.EnlazarMision then GL.EnlazarMision({ q = x.q, n = x.n }) end end })
end
function GL.PintarResumen103(c)
  local p = GL.UltimaVisita103()
  if not p then return false end
  local m = Mazmorra(p.clave, p.banda)
  if not m then return false end
  local plegado = p.plegado
  c:Grupo(C.VERDE .. T("Acabas de salir de ", "You just left ") .. p.n .. C.FIN, (Tiempo(p.dur) or "") .. C.GRIS .. (plegado and "  +" or "  –") .. C.FIN,
    function() p.plegado = not plegado or nil; c.repintar() end, nil, nil, nil, GL.IconoInstancia103(m, p.banda))
  if plegado then return true end
  -- jefes
  local caidos, faltan = 0, {}
  for _, j in ipairs(GL.JefesVisibles976(p.clave)) do
    if GL.EsJefe103(j) then
      local raro = GL.EsRaro103(j)   -- los raros no siempre están: no cuentan como pendientes
      if p.jefes[j.nombreOriginal977 or j.ing or j.n] then caidos = caidos + 1 elseif not raro then faltan[#faltan + 1] = GL.NombreJefe103(j) end
    end
  end
  local partes = { C.AMARILLO .. caidos .. T(" de ", " of ") .. caidos + #faltan .. T(" jefes", " bosses") .. C.FIN }
  if (p.entregadas or 0) > 0 then partes[#partes + 1] = p.entregadas .. T(p.entregadas == 1 and " misión entregada" or " misiones entregadas", p.entregadas == 1 and " quest turned in" or " quests turned in") end
  if (p.dinero or 0) > 0 then partes[#partes + 1] = "+" .. (GL.Dinero and GL.Dinero(p.dinero) or p.dinero) end
  if p.nivel0 and p.nivel1 and p.nivel1 > p.nivel0 then partes[#partes + 1] = C.VERDE .. T("subiste al nivel ", "you reached level ") .. p.nivel1 .. C.FIN end
  c:Parrafo(table.concat(partes, C.GRIS .. "  ·  " .. C.FIN) ..
    ((caidos > 0 and #faltan > 0) and ("\n" .. C.GRIS .. T("Quedaron: ", "Left: ") .. table.concat(faltan, ", ", 1, math.min(#faltan, 6)) .. (#faltan > 6 and "…" or "") .. C.FIN) or ""))
  -- misiones
  local listas, medias = GL.PorEntregar103(m)
  for _, x in ipairs(listas) do GL.FilaEntrega103(c, x) end
  if #medias > 0 then c:Parrafo(C.GRIS .. T("Misiones a medias: ", "Unfinished quests: ") .. table.concat(medias, ", ") .. C.FIN) end
  -- botín
  if #p.botin > 0 then
    local celdas = {}
    for _, b in ipairs(p.botin) do
      local q = V.CalidadObjeto(b.id)
      local mejora = GL.Mejoras103 and GL.Mejoras103.Mejora and Leer(GL.Mejoras103.Mejora, b.enlace) == "mejor"
      celdas[#celdas + 1] = { icono = V.IconoObjeto(b.id) or "Interface\\Icons\\INV_Misc_QuestionMark", borde = q and GL.RGBCalidad103(q), objeto = b.id, q = q or 0, i = #celdas,
        texto = b.n > 1 and tostring(b.n) or nil, sello = mejora and "mejora" or nil, ayudaTexto = mejora and T("Mejora lo que llevas.", "Better than what you wear.") or nil,
        ayudaTitulo = b.enlace and b.enlace:match("%[(.-)%]") }
    end
    table.sort(celdas, function(a, b) if a.q ~= b.q then return a.q > b.q end return a.i < b.i end)
    c:Parrafo(T("Botín que te llevas", "Loot you brought out"))
    c:Rejilla(celdas, 30, 5)
  elseif p.leido then
    c:Parrafo(C.GRIS .. T("No has sacado ningún objeto verde o mejor.", "You did not get any green or better item.") .. C.FIN)
  end
  c:Hueco(2)
  c:Botones({ { T("Ver la mazmorra", "View dungeon"), function()
      if p.banda then DB().pestanaMaz = "bandas" else DB().pestanaMaz = "mazmorras" end
      GL.peticionFichaC = { clave = p.clave, tab = "jefes" }; GL.AbrirModo("mazmorras")
    end },
    { T("Quitar resumen", "Dismiss"), function() DB().visita103 = nil; c.repintar() end } })
  c:Hueco(6)
  return true
end
