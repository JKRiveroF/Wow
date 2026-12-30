-- VistaSaber103.lua (10.2.4): Reputación, Biblioteca y Oro con la ficha de Mazmorras y bandas.
--  · Reputación: la barra con el color de tu rango, lo que te falta para el siguiente, cómo subirla y qué da.
--  · Biblioteca: las nueve categorías con icono, el buscador y la lista con todo el sitio; los detalles se abren en la fila.
--  · Oro: lo que tienes y cada meta con su barra; dónde farmear con lo que sueltan y si es de tu nivel.
-- Los datos son los de Reputacion.lua, Biblioteca.lua y Oro.lua. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local FLECHA = GL.Icono("→", 240, 235, 255) .. "  "
local function DB() return GuiaAventureroDB or {} end
local function Ic(n) return "Interface\\Icons\\" .. n end
local function BotonIr(d, texto)
  if not V.Valido(d) then return nil end
  return { V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or FLECHA .. (texto or T("Llévame", "Take me")), function() V.Viajar(d) end, d.n }
end
-- los colores de rango del juego (verde oscuro, rojo) se leen mal en letra pequeña: se aclaran un poco
local function Vivo(r, g, b)
  local m = math.max(r, g, b, 0.01)
  local k = 0.95 / m
  return math.min(1, r * k * 0.72 + 0.27), math.min(1, g * k * 0.72 + 0.27), math.min(1, b * k * 0.72 + 0.27)
end
local function Hex(r, g, b) r, g, b = Vivo(r, g, b); return string.format("|cff%02x%02x%02x", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)) end

------------------------------------------------------------------------
-- Reputación
------------------------------------------------------------------------
local R = GL.Rep103
local EMBLEMA = { [72] = "INV_BannerPVP_02", [47] = "INV_Hammer_20", [54] = "INV_Gizmo_02", [69] = "INV_Staff_09", [76] = "INV_BannerPVP_01", [530] = "INV_Spear_02", [81] = "INV_Misc_Head_Tauren_01", [68] = "INV_Misc_Bone_HumanSkull_01",
  [529] = "INV_Jewelry_Talisman_07", [576] = "INV_Misc_Horn_01", [609] = "Spell_Nature_ProtectionformNature", [59] = "INV_Ingot_Mithril", [270] = "INV_Misc_Coin_08", [749] = "Spell_Frost_SummonWaterElemental", [910] = "INV_Misc_Head_Dragon_Bronze",
  [92] = "INV_Misc_Head_Centaur_01", [93] = "INV_Misc_Head_Centaur_01", [87] = "INV_Sword_27", [349] = "INV_ThrowingKnife_04", [70] = "INV_ThrowingKnife_02", [909] = "INV_Misc_Ticket_Tarot_Stack_01", [21] = "INV_Misc_Coin_01", [369] = "INV_Misc_Coin_01",
  [470] = "INV_Misc_Coin_01", [577] = "INV_Misc_Coin_01", [169] = "INV_Misc_Coin_02", [471] = "INV_Hammer_05", [589] = "Ability_Mount_WhiteTiger", [730] = "INV_BannerPVP_02", [890] = "INV_BannerPVP_02", [509] = "INV_BannerPVP_02", [729] = "INV_BannerPVP_01",
  [889] = "INV_BannerPVP_01", [510] = "INV_BannerPVP_01" }
local rep, facciones, grupos, elegida, hayLectura = nil, {}, nil, nil, false
local function FichaDe(f) return f and f.id and R.Fichas()[f.id] or nil end
local function Emblema(f)
  if f.id and EMBLEMA[f.id] then return Ic(EMBLEMA[f.id]) end
  local d = FichaDe(f)
  return Ic(d and d.lado == "A" and "INV_BannerPVP_02" or d and d.lado == "H" and "INV_BannerPVP_01" or "INV_Misc_Note_02")
end
local function Falta(f)   -- «Te faltan 900 para Amistoso»
  local _, actual, total = R.Progreso(f)
  if not (total and total > 0) or not f.rango or f.rango >= 8 then return nil end
  local r, g, b = R.Color(f.rango + 1)
  return T("Te faltan ", "") .. C.BLANCO .. (total - actual) .. C.FIN .. T(" para ", " to go to ") .. Hex(r, g, b) .. R.Etiqueta(f.rango + 1) .. C.FIN
end
local function Premio(f)   -- la recompensa del rango que viene; si no, la primera
  local d = FichaDe(f)
  local objetos = GL.ObjetosReputacion103 and GL.ObjetosReputacion103(f.id) or {}
  if #objetos > 0 then   -- con los objetos a la vista sobra el texto: cuántos abre el rango que viene
    local n, sig = 0, nil
    for _, o in ipairs(objetos) do if not f.rango or o.rango > f.rango then sig = sig or o.rango; if o.rango == sig then n = n + 1 end end end
    if not sig then return T("Ya puedes comprarlo todo.", "You can already buy everything.") end
    return n .. (n == 1 and T(" objeto con ", " item at ") or T(" objetos con ", " items at ")) .. R.Etiqueta(sig) .. T(", de ", ", of ") .. #objetos .. T(" que tiene.", " in total.")
  end
  local l = d and d.recompensas
  if not l or #l == 0 then return nil end
  local sig = f.rango and f.rango < 8 and R.Etiqueta(f.rango + 1)
  for _, x in ipairs(l) do if sig and x:lower():find(sig:lower(), 1, true) then return x end end
  return l[1]
end
-- Lo que abre cada rango: los objetos de DatosReputacion103.lua con su dibujo, su precio y quién los vende
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local pedidos = {}
local function Nombre(id)   -- el que da el juego. Se le pide tres veces como mucho: si no conoce el objeto, no se insiste
  local g = C_Item and C_Item.GetItemNameByID
  local ok, n
  if g then ok, n = pcall(g, id); if ok and Publico(n) and type(n) == "string" and n ~= "" then return n end end
  if (pedidos[id] or 0) >= 3 then return nil end
  ok, n = pcall(C_Item and C_Item.GetItemInfo or GetItemInfo or function() end, id)
  if ok and Publico(n) and type(n) == "string" and n ~= "" then return n end
  pedidos[id] = (pedidos[id] or 0) + 1
end
local PUESTA = { MAGE = 1, PRIEST = 1, WARLOCK = 1, ROGUE = 2, DRUID = 2, HUNTER = 3, SHAMAN = 3, WARRIOR = 4, PALADIN = 4 }
local ESCUDO = { WARRIOR = true, PALADIN = true, SHAMAN = true }
local ARMAS = { WARRIOR = "0 1 2 3 4 5 6 7 8 10 13 15 16 18", PALADIN = "0 1 4 5 6 7 8", HUNTER = "0 1 2 3 6 7 8 10 13 15 18", ROGUE = "2 3 4 7 13 15 16 18", PRIEST = "4 10 15 19",
  SHAMAN = "0 1 4 5 10 13 15", MAGE = "7 10 15 19", WARLOCK = "7 10 15 19", DRUID = "4 5 10 13 15" }
local RECETA = { [1] = 165, [2] = 197, [3] = 202, [4] = 164, [5] = 185, [6] = 171, [7] = 129, [8] = 333, [9] = 356 }
local function Sirve(o, clase, nivel)   -- si es para tu clase: el tipo de armadura que llevas, las armas que aprendes y las recetas de tus profesiones
  local f = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  local ok, _, _, _, ranura, _, cl, sub = pcall(f or function() end, o.id)
  if not ok or not Publico(cl) or not Publico(sub) or not Publico(ranura) or type(cl) ~= "number" then return true end   -- sin saberlo no se esconde
  if cl == 4 then
    if sub == 6 then return ESCUDO[clase] == true end
    if sub == 0 or ranura == "INVTYPE_CLOAK" or ranura == "INVTYPE_TABARD" or ranura == "INVTYPE_BODY" then return true end
    if type(sub) == "number" and sub >= 7 then return sub == 7 and clase == "PALADIN" or sub == 8 and clase == "DRUID" or sub == 9 and clase == "SHAMAN" end
    local mia = PUESTA[clase]
    if not mia then return true end
    if mia >= 3 and (o.nivel > 0 and o.nivel or nivel) < 40 then mia = mia - 1 end
    return sub == mia
  elseif cl == 2 then return not ARMAS[clase] or (" " .. ARMAS[clase] .. " "):find(" " .. sub .. " ", 1, true) ~= nil
  elseif cl == 9 then
    local prof = RECETA[sub]
    if not prof or not GL.NivelProfesion then return true end
    local bien, n = pcall(GL.NivelProfesion, { skill = prof })
    return not bien or (tonumber(n) or 0) > 0
  end
  return true
end
local function Utiles(l)   -- lo tuyo; de lo que se hace para varios niveles, solo la pieza que te toca ahora
  local clase = UnitClass and select(2, UnitClass("player"))
  local nivel = GL.NivelJugadorR14 and GL.NivelJugadorR14() or 60
  local r, mejor = {}, {}
  for _, o in ipairs(l) do
    if Sirve(o, clase, nivel) and not (o.familia and mejor[o.familia] and o.nivel > nivel) then
      if o.familia and mejor[o.familia] then r[mejor[o.familia]] = o
      else r[#r + 1] = o; if o.familia then mejor[o.familia] = #r end end
    end
  end
  return r
end
local repTodo = false
local function DestinoVende(x)
  if not x or not x[2] then return nil end
  local info = C_Map and C_Map.GetMapInfo and select(2, pcall(C_Map.GetMapInfo, x[2]))
  local z = type(info) == "table" and Publico(info.name) and info.name or nil
  local d = { m = x[2], x = x[3], y = x[4], n = x[1], z = z }
  return V.Valido(d) and d or nil, z
end
local function PintarPremios(v, c, f, d)
  local todos = GL.ObjetosReputacion103 and GL.ObjetosReputacion103(f.id) or {}
  -- quién lo vende, con la flecha
  local venden, yo = GL.VendenReputacion103 and GL.VendenReputacion103(f.id) or {}, UnitFactionGroup and UnitFactionGroup("player")
  local n = 0
  if #venden == 0 and todos[1] and todos[1].venden and not todos[1].montura then venden = todos[1].venden end
  local function Vendedores()
    for _, x in ipairs(venden) do
      local dest, zona = DestinoVende(x)
      c:Fila({ icono = Ic("INV_Misc_Bag_10"), ladoIcono = 26, nombre = x[1], detalle = (zona or "") .. (x[6] and T(" · sin ver aún en Forever", " · not seen in Forever yet") or ""), destino = dest, ayudaTexto = zona })
    end
  end
  for _, x in ipairs(venden) do if x[5] == "" or not yo or (x[5] == "A") == (yo == "Alliance") then n = n + 1 end end
  if n == 1 then Vendedores() end   -- si son varios van al final: lo primero es lo que da
  if n == 0 and d and d.intendente then c:Fila({ icono = Ic("INV_Misc_Bag_10"), ladoIcono = 26, nombre = d.intendente, destino = R.Destino(d, f.id), alto = 32 }) end
  if #todos == 0 then
    if d and d.recompensas and #d.recompensas > 0 then
      c:Grupo(L"Recompensas")
      for _, x in ipairs(d.recompensas) do c:Parrafo(GL.Icono("▶", 240, 200, 80) .. "  " .. x) end
    else c:Parrafo(C.GRIS .. T("No tengo recompensas apuntadas para esta facción.", "I have no rewards listed for this faction.") .. C.FIN) end
    if d and d.pendiente then c:Parrafo(C.GRIS .. L"Datos parciales: comprobar en Forever." .. C.FIN) end
    return
  end
  local utiles = Utiles(todos)
  local l = (repTodo or #utiles == 0) and todos or utiles
  if #utiles > 0 and #utiles < #todos then
    local _, clase = UnitClass("player")
    c:Fichas({ { "mio", T("Para ti  ", "For you  ") .. #utiles, "Interface\\Icons\\ClassIcon_" .. tostring(clase):sub(1, 1) .. tostring(clase):sub(2):lower(), T("Lo que puede llevar tu clase y las recetas de tus profesiones.", "What your class can use and recipes for your professions.") },
      { "todo", T("Todo  ", "All  ") .. #todos, Ic("INV_Misc_Bag_08"), T("Todos los objetos de esta facción.", "Every item from this faction.") } }, repTodo and "todo" or "mio",
      function(k) repTodo = k == "todo"; v.s.px[v.s.tab] = nil; v.Refrescar() end, 2)
  end
  local varios = #venden > 1
  local raza = UnitRace and select(2, UnitRace("player"))
  local rango, dudas = nil, false
  for _, o in ipairs(l) do
    local ya = f.rango and f.rango >= o.rango
    if o.rango ~= rango then
      rango = o.rango
      local r, g, b = R.Color(rango)
      local cuantos = 0
      for _, x in ipairs(l) do if x.rango == rango then cuantos = cuantos + 1 end end
      local _, actual, total = R.Progreso(f)
      c:Grupo(Hex(r, g, b) .. R.Etiqueta(rango) .. C.FIN, ya and (C.VERDE .. T("ya lo tienes", "reached") .. C.FIN) or (f.rango == rango - 1 and total and total > 0 and (C.AMARILLO .. T("te faltan ", "") .. (total - actual) .. T("", " to go") .. C.FIN)) or tostring(cuantos),
        nil, nil, nil, nil, ya and "Interface\\RaidFrame\\ReadyCheck-Ready" or Ic("INV_Misc_Key_03"), false)
    end
    local nombre = Nombre(o.id)
    local q = nombre and V.CalidadObjeto(o.id)
    local det = {}
    if o.montura and o.montura.razaMontura977 and o.montura.razaMontura977 == raza then ya = true; det[1] = C.VERDE .. T("De tu raza: sin reputación", "Your race: no reputation needed") .. C.FIN end
    if o.nivel > 0 then det[#det + 1] = GL.ColorNivel103(o.nivel, o.nivel) .. T("nivel ", "level ") .. o.nivel .. C.FIN end
    if o.favor then det[#det + 1] = T("se paga con Favor del comerciante", "costs Merchant's Favor")
    elseif o.cobre then det[#det + 1] = GL.Dinero(o.cobre >= 10000 and math.floor(o.cobre / 100) * 100 or o.cobre) .. (o.unidades > 1 and (T(" por ", " for ") .. o.unidades) or "")
    elseif o.fuente == "q" then det[#det + 1] = T("premio de misión", "quest reward")
    elseif not o.fuente then dudas = true; det[#det + 1] = T("por confirmar quién lo da", "source not confirmed yet") end
    if varios and o.venden and #o.venden == 1 then det[#det + 1] = o.venden[1][1] end
    c:Fila({ icono = V.IconoObjeto(o.id) or Ic("INV_Misc_QuestionMark"), ladoIcono = 28, objeto = o.id, borde = q and GL.RGBCalidad103(q) or nil, gris = not ya,
      nombre = (q and GL.ColorCalidad103(q) or C.BLANCO) .. (nombre or T("Objeto ", "Item ") .. o.id) .. C.FIN, detalle = #det > 0 and table.concat(det, "  ·  ") or nil,
      destino = (varios or o.montura) and o.venden and #o.venden == 1 and DestinoVende(o.venden[1]) or nil })
  end
  if n > 1 then c:Grupo(T("Quién lo vende", "Who sells it"), tostring(n), nil, nil, nil, nil, Ic("INV_Misc_Bag_10")); Vendedores() end
  if f.id == 2586 or f.id == 2587 then for _, x in ipairs(d and d.recompensas or {}) do c:Parrafo(GL.Icono("▶", 240, 200, 80) .. "  " .. x) end end
end
if R then GL.PonerVista103("reputacion", {
  crear = function(v)
    rep = v
    v.s.tab = "lista"
    GL.AbrirReputacion103 = function(id) if GL.AbrirFaccion then GL.AbrirFaccion(id); v.Ir("lista") end end
  end,
  memoria = function(m) if m then R.Elegida(m.id) else return { id = R.Elegida() } end end,
  antes = function()
    facciones, hayLectura = R.Leer()
    facciones = facciones or {}
    local ok, g = pcall(R.Grupos, facciones)
    grupos = ok and g or nil
    local sel = R.Elegida()
    elegida = nil
    for _, f in ipairs(facciones) do if sel and (f.id or f.nombre) == sel then elegida = f end end
    if not elegida and type(sel) == "number" then
      elegida = R.PorID(sel)
      if not elegida and R.Fichas()[sel] then elegida = { id = sel, nombre = R.Fichas()[sel].n, catalogo = true } end
    end
    elegida = elegida or facciones[1]
  end,
  ficha = function()
    local f = elegida
    if not f then return { icono = Ic("INV_BannerPVP_02"), titulo = T("Reputación", "Reputation"), info = hayLectura and L"El juego aún no muestra ninguna reputación." or L"Reputaciones: lectura no disponible." } end
    local r, g, b = R.Color(f.rango)
    local _, actual, total = R.Progreso(f)
    local premio = Premio(f)
    local d = R.Destino(FichaDe(f), f.id)
    return { icono = Emblema(f), titulo = R.Nombre(f), info = f.catalogo and T("Aún no la conoces", "Not met yet") or (Hex(r, g, b) .. R.Etiqueta(f.rango) .. C.FIN .. (total and total > 0 and (C.GRIS .. "  " .. actual .. " / " .. total .. C.FIN) or "")),
      gris = Falta(f) or premio, barra = total and total > 0 and { actual, total, { r, g, b } } or nil, ayudaTitulo = R.Nombre(f), ayudaTexto = (Falta(f) and (Falta(f) .. "\n") or "") .. (premio or ""),
      boton = d and BotonIr(d, T("Intendente", "Quartermaster")) or nil }
  end,
  tabs = function() return { { "lista", T("Facciones ", "Factions ") .. #facciones }, { "subir", L"Cómo subirla" }, { "da", T("Qué da", "Rewards") .. (elegida and elegida.id and GL.ObjetosReputacion103 and #GL.ObjetosReputacion103(elegida.id) > 0 and (" " .. #GL.ObjetosReputacion103(elegida.id)) or "") } } end,
  cuerpo = function(v, c, tab)
    local f = elegida
    local d = FichaDe(f)
    if tab == "subir" and f then
      if d and GL.AvisoFaccion977 then local aviso = GL.AvisoFaccion977(d, f.id); if aviso then c:Parrafo(C.AMARILLO .. aviso .. C.FIN) end end
      if d and d.subir and #d.subir > 0 then
        c:Grupo(T("Paso a paso", "Step by step"))
        for i, x in ipairs(d.subir) do c:Parrafo(C.AMARILLO .. i .. ".  " .. C.FIN .. x) end
      else c:Parrafo(C.GRIS .. L"Aún no hay ficha para esta facción." .. C.FIN) end
      -- misiones de tu ruta que la suben
      local pend, suma, total = {}, 0, 0
      for _, m in ipairs(f.id and GL.MisionesRepRutaP05 and GL.MisionesRepRutaP05() or {}) do
        local n = m.rep[f.id]
        if n and n > 0 then
          total = total + 1
          if not (GL.HistorialRequisitoR37 and GL.HistorialRequisitoR37(m.q) == true) then suma = suma + n; pend[#pend + 1] = m end
        end
      end
      if total > 0 then
        c:Grupo(L"Misiones de tu ruta que la suben", #pend > 0 and ("+" .. math.floor(suma + 0.5)) or T("todas hechas", "all done"))
        for i = 1, math.min(12, #pend) do
          local m = pend[i]
          c:Fila({ icono = "Interface\\GossipFrame\\AvailableQuestIcon", coords = { 0, 1, 0, 1 }, ladoIcono = 16, nombre = tostring(L(m.n or "?")):gsub("^[^:]+:%s*", ""):gsub("%s*%b()%s*$", ""), dato = C.VERDE .. "+" .. math.floor(m.rep[f.id] + 0.5) .. C.FIN, alto = 26,
            ayudaTexto = GL.IrAPaso and T("Clic: la guía salta a su paso.", "Click: the guide jumps to its step.") or nil, alPulsar = GL.IrAPaso and function() GL.IrAPaso(m.s, m.p, 1) end or nil })
        end
        if #pend > 12 then c:Parrafo(C.GRIS .. T("Y ", "And ") .. (#pend - 12) .. T(" más.", " more.") .. C.FIN) end
      end
      return
    elseif tab == "da" and f then
      if f.id then PintarPremios(v, c, f, d) end
      return
    end
    local function Una(x)
      local r, g, b = R.Color(x.rango)
      local _, actual, total = R.Progreso(x)
      c:Fila({ icono = Emblema(x), nombre = R.Nombre(x), detalle = Falta(x) or (x.rango == 8 and (C.GRIS .. T("Al máximo", "Maxed out") .. C.FIN)) or nil, dato = Hex(r, g, b) .. R.Etiqueta(x.rango) .. C.FIN, arribaDato = true,
        barra = total and total > 0 and { actual, total, { r, g, b } } or { 1, 1, { r, g, b } }, activa = x == elegida, alto = 36, ayudaTexto = Premio(x),
        alPulsar = function() R.Elegida(x.id or x.nombre); v.Refrescar() end })
    end
    if grupos then   -- como en la ventana del juego: sus mismos grupos, que se pliegan con un clic
      local plegados = DB().repPlegados
      if type(plegados) ~= "table" then plegados = {}; DB().repPlegados = plegados end
      for _, g in ipairs(grupos) do
        local cerrado = g.n and plegados[g.n]
        if cerrado == nil then cerrado = g.plegado end   -- mientras no lo toques aquí, como lo tengas en el juego
        if g.n and (#g > 0 or g.plegado) then
          c:Grupo(g.n, #g .. C.GRIS .. (cerrado and "  +" or "  –") .. C.FIN, function() plegados[g.n] = not cerrado; v.Refrescar() end, g.n,
            cerrado and T("Clic: ver sus facciones.", "Click: show its factions.") or T("Clic: recoger el grupo.", "Click: fold the group."), nil, g[1] and Emblema(g[1]) or Ic("INV_Misc_Note_02"))
        end
        if not cerrado then
          for _, x in ipairs(g) do Una(x) end
          if #g == 0 and g.plegado then c:Parrafo(C.GRIS .. T("Tienes este grupo plegado en la ventana del juego. Ábrelo allí una vez y saldrá aquí.", "This group is folded in the game's window. Open it there once and it will show here.") .. C.FIN) end
        end
      end
    else for _, x in ipairs(facciones) do Una(x) end end
    if #facciones == 0 then c:Parrafo(hayLectura and L"El juego aún no muestra ninguna reputación." or L"Reputaciones: lectura no disponible.") end
  end,
  eventos = { "UPDATE_FACTION", "GET_ITEM_INFO_RECEIVED" },
}) end

------------------------------------------------------------------------
-- Biblioteca
------------------------------------------------------------------------
local B = GL.Biblio103
local ICAT = { zonas = "INV_Misc_Map_01", facciones = "INV_BannerPVP_02", mazmorras = "INV_Misc_Key_10", razas = "INV_Misc_Book_11", profesiones = "Trade_BlackSmithing", raros = "INV_Misc_Head_Dragon_01", vendedores = "INV_Misc_Bag_10",
  bolsas = "INV_Misc_Bag_08", entrenadores = "INV_Sword_27" }
local bib, listaB, categoria, busca, selB, caja = nil, {}, "zonas", "", nil, nil
local function NombreCat(k) for _, x in ipairs(B.Categorias) do if x[1] == k then return x[2] end end return "?" end
local function CatDe(e)
  if busca == "" then return categoria end
  if not e.cat103 then for _, x in ipairs(B.Categorias) do local ok, l = pcall(function() local a, b = B.Estado(); B.Estado(x[1], ""); local r = B.Lista(); B.Estado(a, b); return r end); if ok then for _, y in ipairs(l) do y.cat103 = x[1] end end end end
  return e.cat103 or categoria
end
local function IconoB(e)
  local r = e.rel and e.rel[1]
  if e.prof and e.prof.icono then return e.prof.icono end
  if r and r.t == "faccion" and CatDe(e) == "facciones" and EMBLEMA[r.id] then return Ic(EMBLEMA[r.id]) end
  return Ic(ICAT[CatDe(e)] or "INV_Misc_Book_09")
end
local function NivelesB(e) return e.min and (GL.ColorNivel103(e.min, e.max or e.min) .. e.min .. (e.max and e.max ~= e.min and ("–" .. e.max) or "") .. C.FIN) or nil end
local function DestinoB(e) for _, r in ipairs(e.rel or {}) do if r.t == "destino" and r.d then return r.d end end end
local function CajaBuscar(padre)
  local marco = CreateFrame("Frame", nil, padre)
  local e = CreateFrame("EditBox", nil, marco, BackdropTemplateMixin and "BackdropTemplate" or nil)
  e:SetPoint("TOPLEFT", marco, "TOPLEFT", 0, 0); e:SetPoint("BOTTOMRIGHT", marco, "BOTTOMRIGHT", 0, 6)
  e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlightSmall); e:SetTextInsets(24, 8, 0, 0)
  if GL.PorTema then GL.PorTema(function() GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end) else GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end
  local lupa = e:CreateTexture(nil, "ARTWORK"); lupa:SetSize(14, 14); lupa:SetPoint("LEFT", e, "LEFT", 6, 0); lupa:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
  local pista = GL.Texto(e, "GameFontDisableSmall"); pista:SetPoint("LEFT", e, "LEFT", 25, 0); pista:SetText(L"Buscar en la biblioteca...")
  e:SetScript("OnTextChanged", function(self)
    local t = (self:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    GL.Mostrar(pista, t == "" and not self:HasFocus())
    if t == busca then return end
    B.Estado(nil, t, false); selB = nil
    bib.s.px = {}
    bib.Refrescar()
  end)
  e:SetScript("OnEditFocusGained", function() pista:Hide() end)
  e:SetScript("OnEditFocusLost", function(self) GL.Mostrar(pista, (self:GetText() or "") == "") end)
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  marco.e = e
  return marco
end
if B then GL.PonerVista103("biblioteca", {
  crear = function(v) bib = v end,
  memoria = function(m)
    if not m then local cat, q, s = B.Estado(); return { cat = cat, q = q, n = type(s) == "table" and s.n or nil } end
    B.Estado(m.cat, m.q or "", false)
    if m.n then for _, e in ipairs(B.Lista()) do if e.n == m.n then B.Estado(nil, nil, e); break end end end
  end,
  antes = function()
    local s
    categoria, busca, s = B.Estado()
    listaB = B.Lista()
    selB = nil
    for _, e in ipairs(listaB) do if e == s then selB = e end end
    if selB and selB.dinamico then pcall(selB.dinamico, selB) end
  end,
  cuerpo = function(v, c)
    if not caja then caja = CajaBuscar(c.cuerpo) end
    c:Marco(caja, 28, 0, c.ancho)
    if caja.e:GetText() ~= busca and not caja.e:HasFocus() then caja.e:SetText(busca) end
    local celdas = {}
    for _, x in ipairs(B.Categorias) do
      celdas[#celdas + 1] = { icono = Ic(ICAT[x[1]] or "INV_Misc_Book_09"), activa = busca == "" and x[1] == categoria, gris = busca == "" and x[1] ~= categoria, ayudaTitulo = x[2],
        alPulsar = function() caja.e:SetText(""); caja.e:ClearFocus(); B.Estado(x[1], "", false); v.s.px = {}; v.Refrescar() end }
    end
    c:Rejilla(celdas, math.max(26, math.min(44, math.floor((c.ancho - 40) / 9))), 5)
    c:Grupo(busca ~= "" and (L"Resultados de «" .. busca .. "»") or NombreCat(categoria), tostring(#listaB), nil, nil, nil, nil, busca ~= "" and Ic("INV_Misc_Spyglass_03") or Ic("INV_Misc_Book_09"))
    for i = 1, math.min(#listaB, 400) do
      local e = listaB[i]
      if e.dinamico and e ~= selB then pcall(e.dinamico, e) end
      local abierta = e == selB
      local d = DestinoB(e)
      local sub = e.region or (busca ~= "" and NombreCat(CatDe(e))) or (e.lado ~= "" and e.lado) or nil
      c:Fila({ icono = IconoB(e), nombre = e.n, detalle = sub, dato = NivelesB(e), activa = abierta, destino = d, alto = sub and 34 or 28, ayudaTexto = e.desc, ver = nil,
        alPulsar = function() B.Estado(nil, nil, not abierta and e or false); v.Refrescar() end })
      if abierta then
        local cab = {}
        if e.lado and e.lado ~= sub then cab[#cab + 1] = e.lado end
        if e.desc then cab[#cab + 1] = e.desc end
        if #cab > 0 then c:Parrafo(table.concat(cab, "  ·  ")) end
        for _, p in ipairs(e.puntos or {}) do c:Parrafo((p:find("^%s") or p:find("^|c") or p:find("^%d")) and p or (GL.Icono("▶", 150, 150, 170) .. " " .. p), 1) end
        local b = {}
        for _, r in ipairs(e.rel or {}) do if r.t ~= "destino" and #b < 3 then b[#b + 1] = { r.texto or r.n, function() B.Relacionado(r) end } end end
        if #b > 0 then c:Hueco(3); c:Botones(b, 23) end
        if e.fuente then c:Parrafo(C.GRIS .. L"Fuente: " .. e.fuente .. (e.comprobado and L" · comprobado con QuestieDB" or "") .. C.FIN) end
      end
    end
    if #listaB == 0 then c:Parrafo(busca ~= "" and (L"No hay nada con ese nombre." .. " " .. T("Prueba con menos letras, o con la lupa de la barra lateral, que busca en toda la guía.", "Try fewer letters, or the magnifier on the side bar, which searches the whole guide.")) or L"No hay nada en esta categoría.") end
  end,
}) end

------------------------------------------------------------------------
-- Oro
------------------------------------------------------------------------
local O = GL.Oro103
local MONEDA = Ic("INV_Misc_Coin_01")
local IMETA = { equitacion = "Ability_Mount_RidingHorse", montura = "Ability_Mount_RidingHorse", dual = "Spell_Nature_Invisibilty", doble = "Spell_Nature_Invisibilty" }
local BOTIN = { { "cuero", "leather", "INV_Misc_LeatherScrap_08" }, { "fuego", "fire", "Spell_Fire_Fire" }, { "tierra", "earth", "Spell_Nature_StrengthOfEarthTotem02" }, { "agua", "water", "Spell_Nature_Acid_01" }, { "aire", "air", "Spell_Nature_EarthBind" },
  { "vida", "life", "Spell_Nature_AbolishMagic" }, { "rúnic", "rune", "INV_Fabric_PurpleFire_01" }, { "vil", "fel", "INV_Fabric_FelRag" }, { "mágic", "mage", "INV_Fabric_Mageweave_01" }, { "seda", "silk", "INV_Fabric_Silk_01" }, { "lana", "wool", "INV_Fabric_Wool_01" },
  { "lino", "linen", "INV_Fabric_Linen_01" } }
-- Icono de cada tramo de «Qué vender», en el orden de PROF (Oro.lua)
local VENDER = { [186] = { "INV_Ore_Copper_01", "INV_Ore_Tin_01", "INV_Ore_Iron_01", "INV_Ore_Mithril_02", "INV_Ore_Thorium_02" },
  [182] = { "INV_Misc_Flower_02", "INV_Misc_Root_01", "INV_Misc_Herb_03", "INV_Misc_Herb_SansamRoot" },
  [393] = { "INV_Misc_LeatherScrap_03", "INV_Misc_LeatherScrap_05", "INV_Misc_LeatherScrap_07", "INV_Misc_LeatherScrap_08" },
  [197] = { "INV_Misc_Bag_10", "INV_Fabric_Mageweave_01", "INV_Fabric_MoonRag_01", "INV_Misc_Bag_EnchantedRunecloth" },
  [164] = { "INV_Stone_SharpeningStone_01", "INV_Stone_SharpeningStone_05", "INV_Ingot_07" }, [171] = { "INV_Potion_51", "INV_Potion_76", "INV_Misc_StoneTablet_05" },
  [333] = { "INV_Enchant_DustStrange", "Spell_Holy_GreaterHeal", "INV_Enchant_ShardBrilliantLarge" }, [202] = { "INV_Ammo_Bullet_02", "INV_Misc_Bomb_08", "INV_Misc_Spyglass_02" },
  [165] = { "INV_Misc_ArmorKit_17", "INV_Misc_ArmorKit_18", "INV_Misc_Dust_02", "INV_Misc_MonsterScales_08" }, [185] = { "INV_Misc_Food_15", "INV_Misc_Fish_01" },
  [356] = { "INV_Misc_Fish_02", "INV_Misc_Fish_13" } }
local vor, metas, meta, faltaO, dinero, vieja = nil, {}, nil, nil, nil, nil
local function OroTexto(o) return (o == math.floor(o) and o or string.format("%.1f", o)) .. T(" o", " g") end
local function LeerMetas()
  local l, falta = {}, nil
  if dinero and GL.MetasAhorro then
    local ok, m, f = pcall(GL.MetasAhorro, true)
    if ok and type(m) == "table" then
      falta = tonumber(f)
      for _, x in ipairs(m) do if type(x) == "table" and tonumber(x.o) and x.o >= 0 and x.o < 1e9 then l[#l + 1] = x end end
    end
  end
  local MP = GL.MetasPropias
  local propias = MP and MP.Leer(DB().metasPropias) or {}
  local libre
  if dinero and falta then
    libre = dinero / 10000
    for _, m in ipairs(l) do if not m.hecho then libre = libre - (tonumber(m.tengo) or 0) end end
  end
  local mas
  if MP then propias, mas = MP.Calcular(propias, libre) end
  for i, m in ipairs(propias or {}) do m.propia = i; l[#l + 1] = m end
  if falta and mas then falta = falta + mas end
  return l, falta
end
-- Editar una meta sin salir de la lista: se abre debajo de la que pulsas.
-- edita = { meta = la meta, nueva = true, personal = clave }, err = lo que falla
local edita, errMeta, campoN, campoO, filaEdita = nil, nil, nil, nil, nil
local IPERS = { equipo = "INV_Chest_Plate04", consumibles = "INV_Potion_54", otra = "INV_Misc_Gift_02" }
local function CerrarEdicion()
  edita, errMeta = nil, nil
  if campoN then campoN:ClearFocus(); campoO:ClearFocus() end
end
local function GuardarMeta()
  local MP, ok, err = GL.MetasPropias, nil, nil
  local n, o = campoN:GetText(), campoO:GetText()
  if edita.personal then   -- se guardan en cobre, como siempre; aquí se escriben en oro
    local v = (o:match("^%s*$") and 0) or O.Precio(o)
    if v then
      local datos = O.LeerPersonales(DB().metasPersonalesA08) or {}
      datos[edita.personal] = math.floor(v * 10000 + 0.5)
      ok = GL.GuardarMetasPersonalesA08(DB(), datos)
    end
    if not ok then err = L"Oro: de 0 a 999999, hasta cuatro decimales (punto o coma)." end
  elseif edita.nueva then ok, err = MP.Anadir(DB(), n, o)
  elseif edita.meta.propia then ok, err = MP.Editar(DB(), edita.meta.propia, n, o, edita.meta)
  else ok, err = O.EditarSerie(edita.meta.k, n, o, edita.meta) end
  if ok then CerrarEdicion(); if GL.Refrescar then pcall(GL.Refrescar) end else errMeta = err end
  vor.Refrescar()
end
local function Editar(d, nombre, oro)
  CerrarEdicion()
  edita = d
  if not campoN then
    filaEdita = CreateFrame("Frame", nil, vor.c.cuerpo)
    campoN = V.Campo(filaEdita, { letras = 32, alAceptar = function() campoO:SetFocus() end })
    campoO = V.Campo(filaEdita, { letras = 11, moneda = true, alAceptar = GuardarMeta })
    campoN:SetScript("OnTabPressed", function() campoO:SetFocus() end)
    campoO:SetScript("OnTabPressed", function() campoN:SetFocus() end)
    campoO:SetPoint("TOPRIGHT", filaEdita, "TOPRIGHT", 0, -3); campoO:SetSize(96, 24)
    campoN:SetPoint("TOPLEFT", filaEdita, "TOPLEFT", 0, -3); campoN:SetPoint("RIGHT", campoO, "LEFT", -5, 0); campoN:SetHeight(24)
  end
  campoN:SetText(nombre or ""); campoO:SetText(oro and tostring(oro) or "")
  if campoN.SetEnabled then campoN:SetEnabled(not d.personal) end
  campoN:SetAlpha(d.personal and 0.55 or 1)
  vor.Refrescar()
  if d.nueva then campoN:SetFocus() else campoO:SetFocus() end
end
local function PintarEdicion(c)
  local MP, m = GL.MetasPropias, edita.meta
  c:Marco(filaEdita, 30, 0, c.ancho)
  if errMeta then c:Parrafo("|cffff7070" .. errMeta .. C.FIN) end
  local b = { { T("Guardar", "Save"), GuardarMeta, true }, { L"Cancelar", function() CerrarEdicion(); vor.Refrescar() end } }
  if m and m.propia then
    b[3] = { T("Quitar", "Remove"), function() MP.Quitar(DB(), m.propia); CerrarEdicion(); vor.Refrescar() end }
    if m.propia > 1 then b[4] = { T("Subir", "Move up"), function() if MP.Mover(DB(), m.propia, -1) then CerrarEdicion() end; vor.Refrescar() end } end
  end
  c:Botones(b, 24)
  if m and m.k then c:Parrafo(C.GRIS .. T("El precio vale para todos tus personajes.", "The price applies to all your characters.") .. C.FIN) end
  c:Hueco(4)
end

-- Subastas: cinco cifras en oro y, abajo, lo que ganas o pierdes con ese lote
local ventas, cifras = nil, {}
local ISUB = { venta = "INV_Hammer_15", materiales = "INV_Misc_Bag_10", otros = "INV_Misc_Coin_04", comision = "INV_Letter_15", depositos = "INV_Box_01" }
local ASUB = { venta = T("Por cuánto lo vendes", "What you sell it for"), materiales = T("Lo que has gastado en él", "What it cost you"),
  otros = T("Portes y demás", "Postage and so on"), comision = T("Lo que se queda la subasta", "The auction house cut"), depositos = T("Los que no te devuelven", "Those you do not get back") }
local function PintarSubastas(v, c)
  if not ventas then
    ventas = {}
    for _, campo in ipairs(O.CamposSubasta) do
      local k = campo[1]
      ventas[k] = V.Campo(c.cuerpo, { letras = 11, moneda = true, alCambiar = function(t) if (cifras[k] or "") ~= t then cifras[k] = t; v.Programar() end end })
    end
    for i, campo in ipairs(O.CamposSubasta) do   -- Tab e Intro pasan a la siguiente
      local sig = O.CamposSubasta[i + 1] or O.CamposSubasta[1]
      local function Pasar() ventas[sig[1]]:SetFocus() end
      ventas[campo[1]]:SetScript("OnTabPressed", Pasar); ventas[campo[1]]:SetScript("OnEnterPressed", Pasar)
    end
  end
  local datos, mal = {}, nil
  c:Grupo(T("¿Te sale a cuenta?", "Is it worth it?"), nil, nil, nil, nil, nil, Ic("INV_Misc_Coin_01"))
  for _, campo in ipairs(O.CamposSubasta) do
    local k = campo[1]
    local y = c.y
    c:Fila({ icono = Ic(ISUB[k]), ladoIcono = 26, nombre = campo[2], detalle = C.GRIS .. ASUB[k] .. C.FIN, alto = 38, dato = " ", ayudaTexto = T("En oro. Con decimales: 1,25 es 1 de oro y 25 de plata.", "In gold. Decimals allowed: 1.25 is 1 gold 25 silver.") })
    c.y = y
    c:Marco(ventas[k], 24, c.ancho - 112, 104)
    ventas[k]:ClearAllPoints(); ventas[k]:SetPoint("TOPLEFT", c.cuerpo, "TOPLEFT", c.ancho - 110, -(y + 7)); ventas[k]:SetSize(104, 24)
    ventas[k]:SetFrameLevel(c.cuerpo:GetFrameLevel() + 8)
    c.y = y + 40
    local t = cifras[k] or ""
    local n = t:match("^%s*$") and 0 or O.Precio(t)
    if n then datos[k] = math.floor(n * 10000 + 0.5) else mal = true end
  end
  c:Hueco(4)
  local r = not mal and datos.venta > 0 and GL.CalcularSubastaA08(datos)
  if mal then c:Parrafo("|cffff7070" .. T("Escribe solo cifras, en oro. Por ejemplo 12 o 1,25.", "Numbers only, in gold. For example 12 or 1.25.") .. C.FIN)
  elseif not r then c:Parrafo(C.GRIS .. T("Pon por cuánto lo vendes y lo que te cuesta.", "Enter what you sell it for and what it costs you.") .. C.FIN)
  else
    local gana = r.neto > 0
    c:Fila({ icono = Ic(gana and "INV_Misc_Coin_01" or "INV_Misc_Coin_05"), sello = gana and "hecho" or nil, activa = true, alto = 44,
      nombre = gana and (C.VERDE .. T("Ganas", "You gain") .. C.FIN) or r.neto < 0 and ("|cffff7070" .. T("Pierdes", "You lose") .. C.FIN) or T("Ni ganas ni pierdes", "You break even"),
      detalle = C.GRIS .. T("Gastos ", "Costs ") .. C.FIN .. GL.Dinero(r.costes), dato = GL.Dinero(math.abs(r.neto)) })
  end
end

if O then GL.PonerVista103("oro", {
  crear = function(v)
    vor = v
    local p = DB().pestanaOro
    v.s.tab = (p == "farmear" and "farmear") or (p == "profesiones" and "vender") or (p == "subastas" and "subastas") or "metas"
    local espera = 0
    v.panel:SetScript("OnUpdate", function(_, dt) espera = espera + dt; if espera >= 3 then espera = 0; if not (InCombatLockdown and InCombatLockdown()) then v.Refrescar() end end end)
    v.panel:HookScript("OnHide", CerrarEdicion)
  end,
  antes = function()
    dinero = O.Cobre((function() local ok, m = pcall(GetMoney); return ok and m or nil end)())
    if dinero == false then dinero = nil end
    metas, faltaO = LeerMetas()
    meta = nil
    local MP = GL.MetasPropias
    for _, m in ipairs(metas) do if not meta and not select(4, MP.Progreso(m)) then meta = m end end
  end,
  ficha = function()
    local MP = GL.MetasPropias
    local ses = GL.SesionActual and select(2, pcall(GL.SesionActual))
    local delta = type(ses) == "table" and tonumber(ses.oro)
    local ritmo = MP and MP.Ritmo and MP.Ritmo()
    local f = { icono = MONEDA, titulo = dinero and GL.Dinero(dinero) or L"No disponible" }
    f.info = delta and (T("Esta sesión ", "This session ") .. (delta >= 0 and C.VERDE .. "+" or "|cffff7070-") .. GL.Dinero(math.abs(delta)) .. C.FIN .. (ritmo and (C.GRIS .. "  ·  " .. (ritmo < 0 and "-" or "") .. GL.Dinero(math.floor(math.abs(ritmo))) .. L" por hora" .. C.FIN) or "")) or nil
    if meta then
      local _, resto = MP.Progreso(meta)
      f.gris = tostring(meta.n) .. ": " .. T("te faltan ", "") .. C.AMARILLO .. OroTexto(math.ceil(resto)) .. C.FIN .. T("", " to go")
      f.barra = { tonumber(meta.tengo) or 0, meta.o, { 1, 0.82, 0.2 } }
    elseif #metas > 0 then f.gris = C.VERDE .. L"Tienes lo que necesitas" .. C.FIN end
    return f
  end,
  tabs = function() return { { "metas", T("Metas", "Goals") }, { "farmear", T("Dónde farmear", "Where to farm") }, { "vender", T("Qué vender", "What to sell") }, { "subastas", L"Subastas", T("Calcula si te sale a cuenta vender algo.", "Work out whether selling something pays off.") } } end,
  alIr = function(_, tab) DB().pestanaOro = ({ farmear = "farmear", vender = "profesiones", subastas = "subastas" })[tab] or "ahorro"; CerrarEdicion() end,
  cuerpo = function(v, c, tab)
    if tab == "subastas" then PintarSubastas(v, c); return end
    if tab == "farmear" then
      local nv = O.Nivel()
      local suyos, resto = {}, {}
      local filas = O.Farmear()
      for _, f in ipairs(filas) do local l = f.titulo and suyos or resto; l[#l + 1] = f end
      local function Poner(l)
        for _, f in ipairs(l) do
          local nombre = f.texto:gsub("%s*|c%x+%s*%(.-%)|r", "")
          local a, b = f.texto:match("%((%d+)%-(%d+)%)")
          local que = (f.detalle or ""):lower():gsub("%s·%s.*$", "")
          local icono = "INV_Misc_Coin_02"
          for _, x in ipairs(BOTIN) do if que:find(x[1], 1, true) or que:find(x[2], 1, true) then icono = x[3]; break end end
          c:Fila({ icono = Ic(icono), nombre = nombre, detalle = f.detalle, dato = a and (GL.ColorNivel103(tonumber(a), tonumber(b), nv or nil) .. a .. "–" .. b .. C.FIN) or nil, arribaDato = true, detalleAncho = true, destino = f.destino, hueco = not f.destino,
            ayudaTitulo = f.ayudaTitulo, ayudaTexto = f.ayudaTexto })
        end
      end
      if #suyos > 0 then c:Grupo(T("Para tu nivel", "For your level"), tostring(#suyos)); Poner(suyos) end
      if #resto > 0 then c:Grupo(T("Otros niveles", "Other levels"), tostring(#resto)); Poner(resto) end
      c:Parrafo(C.GRIS .. T("Los puntos son orientativos: mira antes el precio en la subasta.", "Spots are approximate: check auction prices first.") .. C.FIN)
      return
    elseif tab == "vender" then
      local mias = O.Mias()
      local function Poner(p, rango)
        -- se pliega con un clic y se recuerda; las que no tienes empiezan plegadas
        local db = DB()
        if type(db.venPlegados) ~= "table" then db.venPlegados = {} end
        local cerrado = db.venPlegados[p.id]
        if cerrado == nil then cerrado = not rango end
        c:Grupo((rango and C.AMARILLO or C.GRIS) .. L(p.n) .. C.FIN, (rango and (C.AMARILLO .. (L"tienes " .. rango) .. C.FIN) or (C.GRIS .. T("no la tienes", "not learned") .. C.FIN)) .. C.GRIS .. (cerrado and "  +" or "  –") .. C.FIN,
          function() db.venPlegados[p.id] = not cerrado; v.Refrescar() end, L(p.n), cerrado and T("Clic: ver qué vender.", "Click: show what to sell.") or T("Clic: recoger.", "Click: collapse."),
          rango and GL.AbrirProfesion976 and { T("Plan", "Plan"), function() GL.AbrirProfesion976(p.id) end, T("Abre tu plan de esta profesión.", "Opens your plan for this profession.") } or nil,
          GL.IconoProfesion103(p.id), not rango)
        for i, t in ipairs(cerrado and {} or p.tramos) do
          local sig = p.tramos[i + 1]
          local ahora = rango and rango >= t[1] and (not sig or rango < sig[1])
          local futuro = not rango or rango < t[1]
          local clave = p.id .. ":" .. i
          local abierto = v.s.tramo == clave or (v.s.tramo == nil and ahora)
          -- «Paño lunar: Sastrería 230, 2 telas viles…»: lo que vendes, y debajo lo que conviene saber
          local que, resto = t[2]:match("^([^:%(]+)%s*[:%(]%s*(.+)$")
          c:Fila({ icono = Ic((VENDER[p.id] or {})[i] or "INV_Misc_Coin_02"), gris = futuro, ladoIcono = 26, nombre = (ahora and C.BLANCO or C.GRIS) .. (que or t[2]):gsub("[%.%s]+$", "") .. C.FIN,
            detalle = ahora and (C.VERDE .. T("Lo que te toca ahora", "Right for your skill now") .. C.FIN) or futuro and (L"Desde " .. t[1]) or T("También puedes", "You can do this too"), detalleAncho = true,
            dato = ahora and (C.AMARILLO .. t[1] .. (sig and ("–" .. sig[1]) or "+") .. C.FIN) or (C.GRIS .. t[1] .. (sig and ("–" .. sig[1]) or "+") .. C.FIN), arribaDato = true,
            activa = ahora, alto = 36, ayudaTexto = t[2], alPulsar = function() v.s.tramo = abierto and "" or clave; v.Refrescar() end })
          if abierto and (resto or #t[2] > 46) then c:Parrafo((resto and (resto:gsub("^%l", string.upper)) or t[2]):gsub("^([^%(]*)%)", "%1") .. "", 12) end
        end
      end
      local hay = false
      for _, p in ipairs(O.Prof) do if mias[p.id] then hay = true; Poner(p, mias[p.id]) end end
      if hay and not v.s.otras then
        c:Hueco(4); c:Botones({ { T("Ver las demás profesiones", "Show the other professions"), function() v.s.otras = true; v.Refrescar() end } }, 23)
      else for _, p in ipairs(O.Prof) do if not mias[p.id] then Poner(p, nil) end end end
      return
    end
    local MP = GL.MetasPropias
    local ritmo = MP.Ritmo and MP.Ritmo() or nil
    c:Grupo(T("Lo que quieres comprar", "What you want to buy"), faltaO and (faltaO > 0 and (T("faltan ", "") .. C.AMARILLO .. OroTexto(math.ceil(faltaO)) .. C.FIN .. T("", " to go")) or (C.VERDE .. T("todo listo", "all set") .. C.FIN)) or nil,
      nil, nil, nil, nil, Ic("INV_Misc_Bag_10"))
    local QoL = GL.QoL
    local ocultar = QoL and QoL.Pref("ocultarMetasHechas", false, "boolean") == true
    local ocultas = 0
    for _, m in ipairs(metas) do
      local pct, resto, eta, hecho = MP.Progreso(m, ritmo)
      if hecho and ocultar then ocultas = ocultas + 1
      else
        local e = edita and edita.meta
        local esta = e and (e.propia or e.k) == (m.propia or m.k) and (m.propia or m.k) ~= nil
        c:Fila({ icono = Ic(IMETA[m.k or ""] or "INV_Misc_Bag_10_Blue"), sello = hecho and "hecho" or nil, nombre = m.n, dato = hecho and (C.VERDE .. OroTexto(m.o) .. C.FIN) or (C.BLANCO .. pct .. " %" .. C.FIN), arribaDato = true, activa = m == meta, alto = 40, detalleAncho = false,
          detalle = hecho and (C.GRIS .. T("Conseguida", "Reached") .. C.FIN) or (T("Te faltan ", "") .. C.AMARILLO .. OroTexto(math.ceil(resto)) .. C.FIN .. T("", " to go") .. (eta and eta < 360000 and (C.GRIS .. "  ·  " .. T("a este ritmo, ", "at this rate, ") .. (eta >= 3600 and string.format("%.1f h", eta / 3600) or math.ceil(eta / 60) .. " min") .. C.FIN) or "")),
          barra = { hecho and 1 or (tonumber(m.tengo) or 0), hecho and 1 or math.max(0.01, m.o), hecho and GL.COLOR.verde or { 1, 0.82, 0.2 } },
          ayudaTexto = OroTexto(m.o) .. (m.propia and ("  ·  " .. T("meta tuya", "your own goal")) or "") .. "\n" .. T("Clic: cambiarla.", "Click: change it."),
          alPulsar = function() if esta then CerrarEdicion(); v.Refrescar() elseif m.propia or m.k then Editar({ meta = m }, m.n, m.o) end end })
        if esta then PintarEdicion(c) end
      end
    end
    if #metas == 0 then c:Parrafo(T("No hay metas apuntadas. Añade la primera.", "No goals yet. Add the first one.")) end
    if edita and edita.nueva then PintarEdicion(c)
    elseif #(MP.Leer(DB().metasPropias)) < MP.MAX then
      c:Fila({ icono = Ic("INV_Misc_Note_05"), ladoIcono = 24, nombre = T("Añadir otra meta", "Add another goal"), alto = 32, ayudaTexto = T("Pon un nombre y cuánto oro quieres reunir.", "Give it a name and how much gold you want to save."),
        alPulsar = function() Editar({ nueva = true }) end })
    end
    -- las tres de siempre para el 60: sin cifra, invitan a ponerla
    local pers = O.LeerPersonales(DB().metasPersonalesA08) or {}
    local suma = 0
    for _, x in pairs(pers) do suma = suma + x end
    c:Grupo(T("Para el nivel 60", "For level 60"), suma > 0 and GL.Dinero(suma) or nil, nil, nil, nil, nil, Ic("INV_Misc_Head_Dragon_01"))
    for _, x in ipairs(O.Personales) do
      local k, o = x[1], pers[x[1]]
      local esta = edita and edita.personal == k
      local parte = o and dinero and math.min(1, dinero / o) or 0
      c:Fila({ icono = Ic(IPERS[k]), gris = not o, ladoIcono = o and 30 or 24, nombre = x[2], alto = o and 40 or 32, activa = esta, sello = o and parte >= 1 and "hecho" or nil,
        detalle = o and (parte >= 1 and (C.GRIS .. T("Ya lo tienes", "You have it") .. C.FIN) or (T("Te faltan ", "") .. C.AMARILLO .. OroTexto(math.ceil((o - (dinero or 0)) / 10000)) .. C.FIN .. T("", " to go"))) or nil,
        dato = o and (C.BLANCO .. OroTexto(o / 10000) .. C.FIN) or (C.GRIS .. T("poner cifra", "set amount") .. C.FIN), arribaDato = o and true or nil, barra = o and { parte, 1, parte >= 1 and GL.COLOR.verde or { 1, 0.82, 0.2 } } or nil,
        ayudaTexto = T("Clic: cuánto quieres reunir. Es solo para planificar: no aparta oro.", "Click: how much you want to save. For planning only: it does not set gold aside."),
        alPulsar = function() if esta then CerrarEdicion(); v.Refrescar() else Editar({ personal = k }, x[2], o and o / 10000 or nil) end end })
      if esta then PintarEdicion(c) end
    end
    c:Hueco(5)
    local b = {}
    if QoL and (ocultas > 0 or ocultar) then b[1] = { T("Enseñar conseguidas", "Show reached"), function() QoL.PonerPref("ocultarMetasHechas", nil); v.Refrescar() end }
    elseif QoL then b[1] = { T("Ocultar conseguidas", "Hide reached"), function() QoL.PonerPref("ocultarMetasHechas", true); v.Refrescar() end } end
    if MP.SeriePersonalizada and MP.SeriePersonalizada() then
      b[#b + 1] = { T("Precios del juego", "Default prices"), function()
        if QoL then QoL.Confirmar(L"¿Restablecer el nombre y el precio de serie de Equitación, Montura y Doble especialización? Tus metas propias no cambian.", function() MP.RestablecerSerie(); CerrarEdicion(); if GL.Refrescar then pcall(GL.Refrescar) end; v.Refrescar() end) end
      end }
    end
    c:Botones(b, 24)
    -- la reserva, en una línea y solo si está puesta
    if DB().reservaOro == true and GL.ReservaOro then
      local ok, r = pcall(GL.ReservaOro, true)
      if ok and type(r) == "number" and dinero then c:Parrafo(C.GRIS .. L"Reservado: " .. C.FIN .. GL.Dinero(math.min(dinero, r)) .. C.GRIS .. "  ·  " .. L"Disponible: " .. C.FIN .. GL.Dinero(math.max(0, dinero - r))) end
    end
  end,
  eventos = { "PLAYER_MONEY" },
}) end
