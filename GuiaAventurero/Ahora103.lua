-- Ahora103.lua (10.2.4): la pestaña «Ahora» de la Guía.
--  · El resumen de la última mazmorra (Resumen103.lua).
--  · «¿Qué me conviene ahora?»: tres sugerencias como mucho, cada una con su motivo, de distinto tipo.
--  · Tus favoritos: objetos, recetas y mazmorras marcados con la estrella.
-- Las mejoras son las del comparador de Equipo: si faltan datos o hay dudas, no se sugieren. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {} end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Leer(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b = pcall(fn, ...)
  if not ok then return nil end
  return Publico(a) and a or nil, Publico(b) and b or nil
end
local function Nivel() return (GL.NivelJugadorR14 and GL.NivelJugadorR14()) or Leer(UnitLevel, "player") or 60 end
local INTERROGACION = "Interface\\Icons\\INV_Misc_QuestionMark"
local PUERTA = "Interface\\Icons\\INV_Misc_Key_03"
local function Plural(n, uno, varios) return n .. (n == 1 and uno or varios) end
local function Vale(e) return e.r and not e.futura and not e.requisitosSinConfirmar and not e.parcial end
local function NombreEnlace(e) return GL.AclararCalidad103((tostring(e or "?"):gsub("|H.-|h%[?(.-)%]?|h", "%1"))) end
local function Entrada(m)
  local e = m.e
  if type(e) ~= "table" or not e.m then return nil end
  local d = { m = e.m, x = e.x, y = e.y, z = m.z, n = L"Entrada de " .. m.n, mazmorraEntrada = m.clave or m.n }
  return V.Valido(d) and d or nil
end
local function AbrirMaz(m, tab)
  DB().pestanaMaz = "mazmorras"
  GL.peticionFichaC = { clave = m.clave or m.n, tab = tab or "jefes" }
  GL.AbrirModo("mazmorras")
end
-- «+12 Intelecto, +5 Aguante»
local function Cambios(e, max)
  local r = {}
  for i, d in ipairs(GL.DiferenciasStats983(e)) do
    if i > max then break end
    r[i] = (d.delta > 0 and C.VERDE .. "+" or "|cffff7070-") .. GL.FormatoStat983(math.abs(d.delta)) .. " " .. d.nombre .. C.FIN
  end
  return table.concat(r, C.GRIS .. ", " .. C.FIN)
end

------------------------------------------------------------------------
-- Sugerencias: cada función devuelve { p = peso, y los campos de su fila } o nil
------------------------------------------------------------------------
local mejoras, buscando = {}, false

local function EnBolsas()   -- una pieza mejor que ya tienes
  local M = GL.Mejoras103
  if not (M and M.Bolsas and M.Mejora) then return nil end
  local mejor, pct, info
  M.Bolsas(function(e)
    local ok, r, p, _, i = pcall(M.Mejora, e)
    if ok and r == "mejor" and (not mejor or (p or 0) > (pct or 0)) then mejor, pct, info = e, p, i end
  end)
  if not mejor then return nil end
  local id = tonumber(mejor:match("item:(%d+)"))
  local q = V.CalidadObjeto(id)
  return { p = 95, icono = V.IconoObjeto(id) or INTERROGACION, objeto = id, borde = q and GL.RGBCalidad103(q), sello = "mejora",
    nombre = T("Ponte ", "Equip ") .. NombreEnlace(mejor), detalle = T("Está en tus bolsas y es mejor", "In your bags and better") .. ((pct and pct >= 0.5) and (" (+" .. math.floor(pct + 0.5) .. " %)") or ""),
    etiqueta = T("Equipar", "Equip"), accion = function()
      if InCombatLockdown and InCombatLockdown() then return end
      local f = (C_Item and C_Item.EquipItemByName) or EquipItemByName
      if f then pcall(f, mejor) end
    end, alPulsar = function() GL.AbrirEquipo103("personaje") end }
end
local function Gastado()
  local E = GL.Equipo103
  local peor, ranura
  for _, r in ipairs(E and E.ORDEN or {}) do local d = E.Durabilidad(r); if d and (not peor or d < peor) then peor, ranura = d, r end end
  if not peor or peor >= 0.3 then return nil end
  return { p = peor < 0.1 and 98 or 84, icono = "Interface\\Icons\\Trade_BlackSmithing", nombre = T("Repara tu equipo", "Repair your gear"),
    detalle = E.Hueco(ranura) .. T(" está al ", " is at ") .. math.floor(peor * 100 + 0.5) .. T(" %. A 0 % deja de contar.", "%. At 0% it stops working."), hueco = true, alPulsar = function() GL.AbrirEquipo103("personaje") end }
end
local function FaltaNivel()
  if not (GL._farmeo and GL._farmeo.Corto()) then return nil end
  local tramo = GL.TramoActual()
  local falta = tramo and tramo.min and tramo.min - Nivel() or 0
  if falta <= 0 then return nil end
  return { p = 82, icono = "Interface\\Icons\\INV_Sword_04", nombre = T("Sube ", "Gain ") .. Plural(falta, T(" nivel", " level"), T(" niveles", " levels")),
    detalle = T("Tu ruta sigue al nivel ", "Your route continues at level ") .. tramo.min, etiqueta = T("Dónde", "Where"),
    accion = function() GL.AbrirFarmeo() end, alPulsar = function() GL.AbrirFarmeo() end }
end
local function Talentos()
  local n = GL.PuntosTalentoLibres and Leer(GL.PuntosTalentoLibres)
  if type(n) ~= "number" or n < 1 then return nil end
  return { p = 90, icono = "Interface\\Icons\\Ability_Marksmanship", nombre = T("Gasta ", "Spend ") .. Plural(n, T(" punto de talento", " talent point"), T(" puntos de talento", " talent points")),
    detalle = T("Los tienes libres; la guía te dice cuál toca", "They are free; the guide shows which comes next"), etiqueta = T("Ver", "View"),
    accion = function() GL.AbrirModo("talentos") end, alPulsar = function() GL.AbrirModo("talentos") end }
end
local function Hechizos()
  local H = GL.Hechizos103
  if not H then return nil end
  local n, coste, nombres = 0, 0, {}
  for _, e in ipairs((H.Lista(H.Filtro()))) do
    if e.estado == "disponible" and not (e.consejo and e.consejo.c ~= "comprar") then
      local mio = 0
      for i, f in ipairs(e.g.rangos) do if e.est[i] == "disponible" and f.origen == "instructor" then mio = mio + (f.coste or 0); n = n + 1 end end
      if mio > 0 then coste = coste + mio; nombres[#nombres + 1] = e.nombre end
    end
  end
  if n == 0 then return nil end
  local dinero = Leer(GetMoney)
  local corto = type(dinero) == "number" and dinero < coste
  local d = GL.DestinoInstructor and Leer(GL.DestinoInstructor)
  return { p = corto and 50 or 78, icono = GL.ICONO_HECHIZOS or "Interface\\Icons\\INV_Misc_Book_09", nombre = T("Visita a tu instructor", "Visit your trainer"),
    detalle = Plural(n, T(" rango por aprender", " rank to learn"), T(" rangos por aprender", " ranks to learn")) .. (coste > 0 and ("  ·  " .. (corto and "|cffff7070" or C.BLANCO) .. (GL.Dinero and GL.Dinero(coste) or "") .. C.FIN) or ""),
    destino = V.Valido(d) and d or nil, hueco = true, alPulsar = function() GL.AbrirModo("hechizos") end, ayudaTexto = #nombres > 0 and table.concat(nombres, ", ") or nil }
end
local function Bolsas()
  local n = GL.HuecosGenerales976 and Leer(GL.HuecosGenerales976)
  if type(n) ~= "number" or n > 3 then return nil end
  local total = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local hay = 0
  for b = 0, 4 do hay = hay + (Leer(total, b) or 0) end
  if hay == 0 then return nil end   -- las bolsas aún no se han cargado
  return { p = 76, icono = "Interface\\Icons\\INV_Misc_Bag_08", nombre = T("Vacía las bolsas", "Empty your bags"),
    detalle = n == 0 and T("No te queda ningún hueco", "You have no free slots") or (Plural(n, T(" hueco libre", " free slot"), T(" huecos libres", " free slots"))), etiqueta = T("Qué vender", "What to sell"),
    accion = function() GL.AbrirModo("oro") end, alPulsar = function() GL.AbrirModo("oro") end }
end
-- Misiones de mazmorra hechas y sin entregar (la ruta ya se ocupa de las suyas)
local function Entregas()
  local n, primera, donde = 0, nil, nil
  local salida = GL.UltimaVisita103 and GL.UltimaVisita103()
  for _, m in ipairs(GL.TodasMazmorras103 and GL.TodasMazmorras103() or {}) do
    if not (salida and not salida.plegado and salida.clave == (m.clave or m.n)) then   -- esas ya salen en el resumen de arriba
      for _, x in ipairs((GL.PorEntregar103(m))) do n = n + 1; if not primera then primera, donde = x, m end end
    end
  end
  if n == 0 then return nil end
  local quien = GL.EntregaMision1022(primera.q)
  return { p = 86, icono = "Interface\\GossipFrame\\ActiveQuestIcon", coords = { 0, 1, 0, 1 }, ladoIcono = 24, nombre = n == 1 and (T("Entrega ", "Turn in ") .. primera.n) or (T("Entrega ", "Turn in ") .. n .. T(" misiones de mazmorra", " dungeon quests")),
    detalle = quien and ((n > 1 and (primera.n .. ": ") or T("A ", "To ")) .. quien) or T("Ya las tienes hechas", "They are done"), destino = GL.EntregaRuta103(primera.q), hueco = true,
    alPulsar = function() AbrirMaz(donde, "misiones") end }
end
-- La mazmorra de tu nivel que más te da, con el mismo criterio que «Recomendadas»
local function Mazmorra()
  local nivel, por = Nivel(), {}
  for _, e in ipairs(mejoras) do
    if Vale(e) and not e.mision and not e.via and e.m then local k = e.m.clave or e.m.n; por[k] = (por[k] or 0) + 1 end
  end
  local salida = GL.UltimaVisita103 and GL.UltimaVisita103()
  local recien = salida and time and time() - salida.fin < 1800 and salida.clave or nil   -- acabas de salir de ella
  local mejor, puntos, razones = nil, 1, nil
  for _, m in ipairs(GL.TodasMazmorras103 and GL.TodasMazmorras103() or {}) do
    local k = m.clave or m.n
    if not m.ajena and k ~= recien and nivel >= m.min - 1 and nivel <= m.max then
      local q = GL.CuentaMisiones1022(m.misiones or {})
      q.diario = q.diario - #(GL.PorEntregar103(m))   -- las que ya están hechas no te dan motivo para ir
      local n, fav = por[k] or 0, #GL.FavoritosDe103(m)
      local p = math.min(n, 6) * 3 + fav * 5 + q.diario * 2 + q.coger + (GL.EsFavorito103("maz", k) and 5 or 0)
      if p > puntos then
        local r = {}
        if n > 0 then r[#r + 1] = C.VERDE .. Plural(n, T(" pieza te mejora", " upgrade"), T(" piezas te mejoran", " upgrades")) .. C.FIN end
        if fav > 0 then r[#r + 1] = C.AMARILLO .. Plural(fav, T(" favorito", " favorite"), T(" favoritos", " favorites")) .. C.FIN end
        if q.diario > 0 then r[#r + 1] = Plural(q.diario, T(" misión en tu diario", " quest in your log"), T(" misiones en tu diario", " quests in your log")) end
        if q.coger > 0 and #r < 3 then r[#r + 1] = Plural(q.coger, T(" misión por coger", " quest to pick up"), T(" misiones por coger", " quests to pick up")) end
        mejor, puntos, razones = m, p, r
      end
    end
  end
  if not mejor then return nil end
  return { p = 60 + math.min(puntos, 14), icono = PUERTA, nombre = T("Haz ", "Run ") .. mejor.n, dato = GL.ColorNivel103(mejor.min, mejor.max, nivel) .. mejor.min .. "–" .. mejor.max .. C.FIN, arribaDato = true, detalleAncho = true,
    detalle = #razones > 0 and table.concat(razones, C.GRIS .. "  ·  " .. C.FIN) or T("La tienes en favoritos", "It is in your favorites"), destino = Entrada(mejor), hueco = true,
    alPulsar = function() AbrirMaz(mejor, "acceso") end }
end
local function Pieza()   -- la mejor pieza que no sale de una mazmorra
  for _, e in ipairs(mejoras) do
    if Vale(e) and (e.mision or e.via) then
      local q, d = V.CalidadObjeto(e.id), V.Valido(e.destino) and e.destino or nil
      local de = tostring(e.m and e.m.n or "")
      return { p = 58 + (d and 6 or 0), icono = V.IconoObjeto(e.id) or INTERROGACION, objeto = e.id, borde = q and GL.RGBCalidad103(q), sello = "mejora", nombre = NombreEnlace(e.enlace), dato = C.GRIS .. de .. C.FIN,
        arribaDato = true, detalleAncho = true, detalle = Cambios(e, 3), destino = d, hueco = true, alPulsar = function() if GL.AbrirEquipo103("personaje") then GL.alPulsarRanura103(e.r) end end,
        ayudaTexto = T("De: ", "From: ") .. de .. " (" .. tostring(e.jefe) .. ")" }
    end
  end
end
local function Profesion()   -- una profesión parada en su tope, si tu nivel deja aprender el rango siguiente
  local pide = { [75] = 10, [150] = 20, [225] = 35 }
  for _, p in ipairs(GL.RUTA and GL.RUTA.profesiones or {}) do
    local n, tope = Leer(GL.NivelProfesion, p)
    if type(n) == "number" and type(tope) == "number" and n >= tope and pide[tope] and Nivel() >= pide[tope] then
      return { p = 66, icono = p.icono or "Interface\\Icons\\Trade_Engineering", nombre = T("Aprende el siguiente rango: ", "Learn the next rank: ") .. (p.nombre or "?"), detalle = T("Está en ", "It is at ") .. n .. " / " .. tope .. T(" y ya no sube", " and no longer goes up"),
        etiqueta = T("Ver", "View"), accion = function() if GL.AbrirProfesion976 then GL.AbrirProfesion976(p.skill) else GL.AbrirModo("oficios") end end,
        alPulsar = function() if GL.AbrirProfesion976 then GL.AbrirProfesion976(p.skill) else GL.AbrirModo("oficios") end end }
    end
  end
end
local function Ruta()   -- si no hay nada mejor: tu siguiente paso
  local N = GL.N60
  if N and N.Estado and N.Estado() ~= "leveo" and N.Estado() ~= "ruta60" then return nil end
  local _, paso = GL.PasoActual()
  local d = paso and GL.DestinoActual and GL.DestinoActual()
  if not d or not V.Valido(d) then return nil end
  return { p = 40, icono = "Interface\\Icons\\INV_Misc_Map_01", nombre = T("Sigue tu ruta", "Follow your route"), detalle = V.Limpio(tostring(d.n or "")), hueco = true,
    alPulsar = function() local g = GL.Vista103("guia"); if g then g.Ir("pasos") end end, etiqueta = T("Pasos", "Steps"), accion = function() local g = GL.Vista103("guia"); if g then g.Ir("pasos") end end }
end
local FUENTES = { EnBolsas, Gastado, FaltaNivel, Talentos, Hechizos, Bolsas, Entregas, Mazmorra, Pieza, Profesion, Ruta }

local guardadas, hasta = nil, 0
local fallos = {}
function GL.Sugerencias103()
  local E = GL.Equipo103
  mejoras, buscando = {}, false
  if E then local l, b = Leer(E.Mejoras); mejoras, buscando = l or {}, b or false end
  local r = {}
  for i, fn in ipairs(FUENTES) do
    local ok, s = pcall(fn)
    if ok and s then s.orden = i; r[#r + 1] = s
    elseif not ok and not fallos[i] then fallos[i] = true; GL.Fallo("sugerencia " .. i, s) end
  end
  table.sort(r, function(a, b) if a.p ~= b.p then return a.p > b.p end return a.orden < b.orden end)
  for i = #r, 4, -1 do r[i] = nil end
  return r, buscando
end
-- La ventana puede repintarse varias veces seguidas: se recalcula como mucho cada dos segundos
function GL.OlvidarSugerencias103() guardadas = nil end
local function Sugerencias()
  local t = GetTime and GetTime() or 0
  if not guardadas or t >= hasta or t < hasta - 2 then guardadas, hasta = { GL.Sugerencias103() }, t + 2 end
  return guardadas[1], guardadas[2]
end

------------------------------------------------------------------------
-- Favoritos
------------------------------------------------------------------------
local function Quitar(c, f, tipo, clave)
  f.etiqueta2 = "×"
  f.accion2 = function() GL.CambiarFavorito103(tipo, clave); guardadas = nil; c.repintar() end
  return f
end
local function PintarFavoritos(c)
  local filas = {}
  local nivel = Nivel()
  for _, m in ipairs(GL.TodasMazmorras103 and GL.TodasMazmorras103() or {}) do
    local k = m.clave or m.n
    if GL.EsFavorito103("maz", k) then
      filas[#filas + 1] = Quitar(c, { icono = PUERTA, nombre = m.n, detalle = T("Mazmorra", "Dungeon"), dato = GL.ColorNivel103(m.min, m.max, nivel) .. m.min .. "–" .. m.max .. C.FIN,
        destino = Entrada(m), hueco = true, alPulsar = function() AbrirMaz(m) end }, "maz", k)
    end
  end
  local objetos = {}
  for id, n in pairs(GL.Favoritos103("obj")) do objetos[#objetos + 1] = { id = id, n = type(n) == "string" and n ~= "" and n or ("#" .. tostring(id)) } end
  table.sort(objetos, function(a, b) return a.n < b.n end)
  local cuenta = (C_Item and C_Item.GetItemCount) or GetItemCount
  for _, o in ipairs(objetos) do
    local f = GL.FuenteObjeto103(o.id)
    local q = V.CalidadObjeto(o.id)
    local tengo = (Leer(cuenta, o.id, true) or 0) > 0
    local via = not f and GL.EnlaceVia103(o.id)
    filas[#filas + 1] = Quitar(c, { icono = V.IconoObjeto(o.id) or INTERROGACION, objeto = o.id, borde = q and GL.RGBCalidad103(q), sello = tengo and "hecho" or nil,
      nombre = (q and GL.ColorCalidad103(q) or C.BLANCO) .. o.n .. C.FIN, detalle = tengo and (C.VERDE .. T("Ya lo tienes", "You have it") .. C.FIN) or f and (GL.NombreJefe103(f.jefe) .. ", " .. f.m.n) or via and via[1] or T("Objeto", "Item"),
      destino = f and GL.EntradaFuente103(f) or nil, hueco = true, alPulsar = f and function() GL.AbrirFuente103(f) end or via and via[2] or nil }, "obj", o.id)
  end
  local recetas = {}
  for k, x in pairs(GL.Favoritos103("rec")) do if type(x) == "table" then recetas[#recetas + 1] = { k = k, x = x } end end
  table.sort(recetas, function(a, b) return tostring(a.x.n) < tostring(b.x.n) end)
  for _, r in ipairs(recetas) do
    local prof
    for _, p in ipairs(GL.RUTA and GL.RUTA.profesiones or {}) do if p.skill == r.x.skill then prof = p end end
    local n = prof and Leer(GL.NivelProfesion, prof)
    local q = r.x.id and V.CalidadObjeto(r.x.id)
    filas[#filas + 1] = Quitar(c, { icono = r.x.id and V.IconoObjeto(r.x.id) or prof and prof.icono or "Interface\\Icons\\INV_Scroll_04", objeto = r.x.id, borde = q and GL.RGBCalidad103(q), nombre = tostring(r.x.n or "?"),
      detalle = (prof and prof.nombre or T("Receta", "Recipe")) .. (r.x.d and (T("  ·  desde ", "  ·  from ") .. r.x.d) or ""), hueco = true,
      dato = (n and r.x.d) and ((n >= r.x.d and C.VERDE or C.GRIS) .. n .. C.FIN) or nil, alPulsar = function() if GL.AbrirProfesion976 then GL.AbrirProfesion976(r.x.skill) end end }, "rec", r.k)
  end
  local plegado = DB().favPlegados
  c:Grupo(V.ESTRELLA .. " " .. C.AMARILLO .. T("Tus favoritos", "Your favorites") .. C.FIN, #filas > 0 and (#filas .. C.GRIS .. (plegado and "  +" or "  –") .. C.FIN) or nil,
    #filas > 0 and function() DB().favPlegados = not plegado or nil; c.repintar() end or nil)
  if #filas == 0 then
    c:Parrafo(C.GRIS .. T("Marca con la estrella los objetos, recetas y mazmorras que quieras tener a mano: están en Equipo, Profesiones y Mazmorras.",
      "Star the items, recipes and dungeons you want at hand: look in Gear, Professions and Dungeons.") .. C.FIN)
  elseif not plegado then for _, f in ipairs(filas) do c:Fila(f) end end
end

------------------------------------------------------------------------
function GL.PintarAhora103(c)
  if GL.PintarResumen103 then
    local ok, err = pcall(GL.PintarResumen103, c)
    if not ok then GL.Fallo("resumen", err) end
  end
  c:Grupo(T("¿Qué me conviene ahora?", "What should I do now?"))
  local l, b = Sugerencias()
  if #l == 0 and not b then c:Parrafo(C.GRIS .. T("Nada urgente: sigue con lo que estés haciendo.", "Nothing urgent: carry on with what you are doing.") .. C.FIN) end
  for _, s in ipairs(l) do s.alto = 40; c:Fila(s) end
  if b then c:Parrafo(C.GRIS .. T("Buscando mejoras de equipo…", "Looking for upgrades…") .. C.FIN) end
  c:Hueco(6)
  PintarFavoritos(c)
end
-- Cuando el comparador termina, la lista se rehace (VistaEquipo103 ya usa este aviso)
local antes = GL.alMejoras103
GL.alMejoras103 = function()
  if antes then antes() end
  guardadas = nil
  local g = GL.Vista103 and GL.Vista103("guia")
  if g and g.s.tab == "ahora" and g.panel:IsVisible() then g.Programar() end
end
