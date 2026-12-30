-- VistaEquipo103.lua (10.2.4): Equipo JcE y Equipo JcJ, dos secciones de la barra lateral.
-- Las dos usan esta vista, el mismo panel, el mismo comparador y el mismo motor; lo que cambia es el contexto: la modalidad
-- (Nivel60/EquipoModalidad.lua, «Los dos módulos») y el estado de más abajo (pestaña, altura, lo elegido, los filtros a la
-- vista y los sitios plegados). La sección que no se ve no calcula ni se repinta.
--  · Equipo actual: primero el muñeco. Las ranuras con flecha verde tienen una mejora a tu alcance; al pulsar una, la ficha de
--    arriba dice qué pieza es, qué ganas y dónde está, y debajo lo que llevas.
--  · Mejoras: todas, agrupadas por sitio, para saber dónde ir una vez y volver con varias.
--  · Nivel 60: los objetivos por ranura, con de dónde sale cada uno; pulsar una pieza la enseña arriba.
--  · Los encantamientos de cada pieza los pone VistaEncantos103.lua.
-- Los datos y la comparación son los de Equipo.lua; aquí no se calcula nada nuevo. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not (GL.PonerVista103 and GL.Equipo103) then return end
local V, E, C = GL.V103, GL.Equipo103, GL.colores
local T, Leer = V.T, E.Leer

local function Enlace(r) local e = Leer(GetInventoryItemLink, "player", r); return type(e) == "string" and e or nil end
local function IdPuesto(r) local e = Enlace(r); return e and tonumber(e:match("item:(%d+)")) end
local function NombreDe(enlace)
  local color, nombre = (enlace or ""):match("|c(%x+).-%[(.-)%]")
  if not nombre then return enlace or "?" end
  return "|c" .. color .. nombre .. "|r"
end
local function Vale(e) return e.r and not e.futura and not e.requisitosSinConfirmar and not e.parcial end
-- «+12 Intelecto, +5 Aguante»: lo que cambia, primero lo que más pesa para tu clase
local function Cambios(e, max)
  local partes = {}
  for i, d in ipairs(GL.DiferenciasStats983(e)) do
    if i > max then break end
    partes[i] = (d.delta > 0 and C.VERDE .. "+" or "|cffff7070-") .. GL.FormatoStat983(math.abs(d.delta)) .. " " .. d.nombre .. C.FIN
  end
  if #partes == 0 then return C.VERDE .. "+" .. E.Formato(e.gana) .. T(" según la guía", " by the guide's score") .. C.FIN end
  return table.concat(partes, C.GRIS .. ", " .. C.FIN)
end
local function EsMazmorra(e) return not e.mision and not e.via end
local function Sitio(e) return tostring(e.m and e.m.n or "?") end
local function Ver(e) if EsMazmorra(e) and GL.AbrirMazmorra then GL.AbrirMazmorra(e.m.clave or e.m.n, e.jefe) end end
-- Debajo de la ayuda del objeto: su precio si es de JcJ; si no, de dónde sale. Qué cambia y si es mejor ya lo dice el comparador.
local function Ayuda(e)
  local l = GL.JcJ103 and GL.JcJ103.Lineas(e.id)
  if not l then
    l = { T("De: ", "From: ") .. Sitio(e) .. " (" .. tostring(e.jefe) .. ")" }
    if e.faltaRep then l[#l + 1] = T("Aún te falta reputación.", "You still need more reputation.") end
    if e.faltaRango then l[#l + 1] = T("Aún te falta rango.", "You still need a higher rank.") end
    for _, a in ipairs(e.notas or {}) do l[#l + 1] = a end
  end
  local tuya = GL.QoL and GL.QoL.YaLoTienes and GL.QoL.YaLoTienes(e.id)
  if tuya then l[#l + 1] = tuya end
  return table.concat(l, "\n")
end

local R, S = GL.EquipoRecomendaciones, GL.EquipoSelector
local v
local lista, buscando = {}, false
-- s de la vista, una por sección: { px, tab, elegida = ranura, elegido60 = id del objetivo, filtros60 = si se ven los filtros }
local MODULO = { equipojce = "pve", equipojcj = "pvp" }
local ICONO = { equipojce = "Interface\\Icons\\INV_Chest_Plate03", equipojcj = "Interface\\Icons\\Ability_DualWield" }
local estados = {}
local function Estado(m)
  if not estados[m] then
    local x = R and R.Extra and R.Extra(m)
    local g = x and type(x.vista) == "table" and x.vista or {}   -- cómo lo dejaste al salir del juego
    local e = { px = {}, tab = (g.tab == "mejoras" or g.tab == "plan") and g.tab or "personaje" }
    if type(g.px) == "table" then for k, n in pairs(g.px) do if type(k) == "string" and type(n) == "number" and n >= 0 and n < 1e5 then e.px[k] = n end end end
    e.elegida = type(g.r) == "number" and g.r or nil
    e.elegido60 = type(g.p) == "number" and g.p or nil
    e.filtros60 = g.f == true
    estados[m] = e
  end
  return estados[m]
end
local function JcJ() return R and R.Modalidad() == "pvp" end
local J = GL.JcJ103
-- Lo que cuesta una pieza de honor o de reputación, en una línea; nil si no es de esas
local function Precio(id) if not (J and id) then return nil end local t, p = J.Corto(id); if t then return C.AMARILLO .. t .. C.FIN, p end end
local function MejoraDe(r)
  local otra
  if v.s.pieza then   -- la que has pulsado en Mejoras, aunque en esa ranura haya otra mejor
    for _, e in ipairs(lista) do if e.r == r and e.id == v.s.pieza then return e end end
  end
  for _, e in ipairs(lista) do if e.r == r then if Vale(e) then return e end; otra = otra or e end end
  return otra
end

local function FichaPieza(e)
  local q = V.CalidadObjeto(e.id)
  local lejos = not Vale(e)
  local boton
  if e.destino then
    boton = { V.EnRuta(e.destino) and T("Volver a mi paso", "Resume guide") or (GL.Icono("→", 240, 235, 255) .. "  " .. T("Llévame", "Take me")), function() V.Viajar(e.destino) end, e.destino.n }
  end
  return { icono = V.IconoObjeto(e.id) or "Interface\\Icons\\INV_Misc_QuestionMark", objeto = e.id, borde = q and GL.RGBCalidad103(q),
    titulo = NombreDe(e.enlace), info = Cambios(e, 3), gris = e.jcj and ((Precio(e.id) or "") .. C.GRIS .. "  ·  " .. E.Hueco(e.r) .. C.FIN) or E.Hueco(e.r) .. "  ·  " .. (lejos and e.nivelReq and (Leer(UnitLevel, "player") or 60) < e.nivelReq and
      (T("nivel ", "level ") .. e.nivelReq .. "  ·  ") or "") .. Sitio(e) .. ((boton or EsMazmorra(e)) and "" or ("\n" .. tostring(e.jefe))), ayudaTitulo = NombreDe(e.enlace), ayudaTexto = Ayuda(e),
    estrella = e.id and V.Estrella("obj", e.id, V.Limpio((e.enlace or ""):match("%[(.-)%]") or "")) or nil,
    boton = boton or (EsMazmorra(e) and { T("Ver la mazmorra", "View dungeon"), function() Ver(e) end } or nil),
    boton2 = boton and EsMazmorra(e) and { T("Ver botín", "View loot"), function() Ver(e) end, T("Abre su ficha en Mazmorras, con ese jefe.", "Opens its card in Dungeons, on that boss.") } or nil }
end
local function Ficha()
  local e = v.s.elegida and MejoraDe(v.s.elegida)
  if not v.s.elegida then
    for _, x in ipairs(lista) do if Vale(x) then e = x; break end end
    e = e or lista[1]
  end
  if e then return FichaPieza(e) end
  if v.s.elegida then
    local id, enlace = IdPuesto(v.s.elegida), Enlace(v.s.elegida)
    local q = id and V.CalidadObjeto(id)
    return { icono = id and V.IconoObjeto(id) or "Interface\\PaperDoll\\UI-Backpack-EmptySlot", objeto = id, borde = q and GL.RGBCalidad103(q), lado = 60,
      titulo = enlace and NombreDe(enlace) or T("Vacía", "Empty"), info = E.Hueco(v.s.elegida),
      gris = buscando and T("Buscando mejoras de equipo…", "Looking for upgrades…") or T("Nada mejor a tu alcance ahora mismo.", "Nothing better within reach right now.") }
  end
  return { icono = ICONO[v.modo], lado = 60, titulo = T("Tu equipo", "Your gear"),
    info = buscando and T("Buscando mejoras de equipo…", "Looking for upgrades…") or T("Nada te mejora a tu nivel", "Nothing upgrades you at your level"),
    gris = buscando and (JcJ() and T("Mira lo que se compra con honor y reputación.", "Checking what honor and reputation can buy.") or T("Mira el botín de las mazmorras y las misiones de tu nivel.", "Checking dungeon loot and quests at your level.")) or T("O el juego aún está cargando los objetos.", "Or the game is still loading the items.") }
end

local function FilaPuesta(c, r, sangria)
  local id, enlace = IdPuesto(r), Enlace(r)
  local q = id and V.CalidadObjeto(id)
  local nivel
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if f and enlace then local ok, _, _, _, ni = pcall(f, enlace); if ok and type(ni) == "number" and not (issecretvalue and issecretvalue(ni)) then nivel = ni end end
  local dur = E.Durabilidad(r)
  local pct = dur and math.floor(dur * 100 + 0.5)
  local col = pct and (pct < 30 and GL.COLOR.rojo or pct < 70 and { 1, 0.82, 0.2 } or GL.COLOR.verde) or nil
  c:Fila({ icono = id and V.IconoObjeto(id) or "Interface\\PaperDoll\\UI-Backpack-EmptySlot", gris = not id, borde = q and GL.RGBCalidad103(q), objeto = id,
    nombre = enlace and NombreDe(enlace) or (C.GRIS .. T("Vacía", "Empty") .. C.FIN), detalle = E.Hueco(r) .. (nivel and (T("  ·  nivel de objeto ", "  ·  item level ") .. nivel) or ""),
    dato = pct and (C.GRIS .. pct .. " %" .. C.FIN) or nil, barra = pct and { pct, 100, col } or nil, activa = r == v.s.elegida, alto = 36,
    ayudaTexto = pct and (T("Durabilidad: ", "Durability: ") .. pct .. " %") or nil, alPulsar = function() v.s.elegida, v.s.pieza = r, nil; v.Refrescar() end })
end

local muneco
local function Encantos(c) if GL.Encantos103 then GL.Encantos103.Grupo(c, v, JcJ()) end end
local function Personaje(c)
  local db = GuiaAventureroDB
  if db.muneco == false then   -- ajuste «Equipo con muñeco» apagado: la lista, lo más gastado primero
    local filas = {}
    for _, r in ipairs(E.ORDEN) do filas[#filas + 1] = { r = r, d = Enlace(r) and (E.Durabilidad(r) or 2) or 3 } end
    table.sort(filas, function(a, b) if a.d ~= b.d then return a.d < b.d end return a.r < b.r end)
    c:Grupo(T("Lo que llevas", "What you wear"), (E.Reparar():gsub("^.-·%s*", "")))
    for _, f in ipairs(filas) do FilaPuesta(c, f.r) end
    Encantos(c)
    return
  end
  if not muneco then
    muneco = E.CrearMuneco(c.cuerpo)
    muneco.marca = {}
  end
  muneco:SetWidth(c.ancho)
  c:Marco(muneco, E.ALTO_MUNECO, 0, c.ancho)
  GL.PonerMuneco103(muneco, lista)
  if GL.Encantos103 then GL.Encantos103.Muneco(muneco, JcJ()) end
  E.Modelo(muneco)
  local r0 = v.s.elegida
  if not r0 then for _, x in ipairs(lista) do if Vale(x) then r0 = x.r; break end end end
  if not muneco.aro then
    local aro = CreateFrame("Frame", nil, muneco)
    aro.t = {}
    for i, d in ipairs({ { "TOPLEFT", "TOPRIGHT", "SetHeight" }, { "BOTTOMLEFT", "BOTTOMRIGHT", "SetHeight" }, { "TOPLEFT", "BOTTOMLEFT", "SetWidth" }, { "TOPRIGHT", "BOTTOMRIGHT", "SetWidth" } }) do
      local x = aro:CreateTexture(nil, "OVERLAY")
      x:SetPoint(d[1]); x:SetPoint(d[2]); x[d[3]](x, 2)
      aro.t[i] = x
    end
    muneco.aro = aro
  end
  local b = r0 and muneco.ranuras[r0]
  if b then
    muneco.aro:ClearAllPoints()
    muneco.aro:SetPoint("TOPLEFT", b, "TOPLEFT", -1, 1); muneco.aro:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, -1)
    muneco.aro:SetFrameLevel(b:GetFrameLevel() + 3)
    for _, x in ipairs(muneco.aro.t) do x:SetColorTexture(GL.TonoMarca103()) end
  end
  GL.Mostrar(muneco.aro, b ~= nil)
  if r0 then FilaPuesta(c, r0) end
  local rep = E.Reparar()
  if rep ~= "" then c:Parrafo(C.GRIS .. (rep:gsub("^.-·%s*", "")) .. C.FIN) end
  Encantos(c)
end

-- La especialización con la que valora esta sección. Solo la cambia aquí: ni la guía ni la otra sección se enteran.
local function FilaEsp(c)
  if not (R and R.ElegirEspPlan) then return end
  local l, actual, guia = {}, (R.EspPlan()), (GuiaAventureroDB or {}).especializacion
  for _, e in ipairs(R.EspecializacionesClase()) do
    l[#l + 1] = { (GL.ingles and e.nombreEN) or GL.L(e.rama), function() R.ElegirEspPlan(e.rama) end, e.rama == actual,
      (e.rama == guia and T("La que lleva tu guía. ", "The one your guide uses. ") or "") .. (JcJ() and T("Solo cambia Equipo JcJ.", "Only changes PvP Gear.") or T("Solo cambia Equipo JcE.", "Only changes PvE Gear.")) }
  end
  if #l > 1 then c:Botones(l, 23) end
end
-- Las piezas de una lista, agrupadas por sitio. Cada sitio se pliega con un clic en su nombre y se recuerda entre sesiones.
local ORDEN_JCJ = { honor = 1, rango = 2, reputacion = 3 }
local function PorSitio(c, lista)
  local grupos, por = {}, {}
  for _, e in ipairs(lista) do
    local k = Sitio(e)
    if not por[k] then por[k] = { n = k, gana = 0, ahora = 0 }; grupos[#grupos + 1] = por[k] end
    local g = por[k]
    g[#g + 1] = e
    g.jcj = e.jcj
    g.gana = g.gana + (e.gana or 0)
    if Vale(e) then g.ahora = g.ahora + 1 end
    g.mazmorra = g.mazmorra or (EsMazmorra(e) and e)
  end
  table.sort(grupos, function(a, b)
    if a.jcj or b.jcj then return (ORDEN_JCJ[a.jcj] or 9) < (ORDEN_JCJ[b.jcj] or 9) end
    if a.ahora ~= b.ahora then return a.ahora > b.ahora end
    if a.gana ~= b.gana then return a.gana > b.gana end
    return a.n < b.n
  end)
  local nivel = Leer(UnitLevel, "player") or 60
  local db = R and R.Caja and R.Caja() or GuiaAventureroDB
  if type(db.mejPlegados) ~= "table" then db.mejPlegados = {} end
  local plegados, abiertos = db.mejPlegados, 0
  for _, g in ipairs(grupos) do if not plegados[g.n] then abiertos = abiertos + 1 end end
  if #grupos > 2 then
    c:Botones({ { abiertos > 0 and T("Recoger todo", "Collapse all") or T("Desplegar todo", "Expand all"), function()
      for _, g in ipairs(grupos) do plegados[g.n] = abiertos > 0 or nil end
      v.Refrescar()
    end } }, 20)
  end
  for _, g in ipairs(grupos) do
    local cerrado = plegados[g.n]
    c:Grupo(g.n, #g .. T(#g == 1 and " pieza" or " piezas", #g == 1 and " item" or " items") .. C.GRIS .. (cerrado and "  +" or "  –") .. C.FIN,
      function() plegados[g.n] = not cerrado or nil; v.Refrescar() end, g.n, cerrado and T("Clic: ver sus piezas.", "Click: show its items.") or T("Clic: recoger sus piezas.", "Click: hide its items."),
      g.mazmorra and { T("Ver", "View"), function() Ver(g.mazmorra) end, T("Abre su ficha en Mazmorras.", "Opens its card in Dungeons.") } or nil,
      g.mazmorra and not g.jcj and GL.IconoInstancia103(g.mazmorra.m, g.mazmorra.banda) or
        "Interface\\Icons\\" .. (g.jcj == "rango" and "INV_BannerPVP_02" or g.jcj == "reputacion" and "INV_Misc_Key_03" or g.jcj and "INV_Misc_Coin_01" or g[1].mision and "INV_Misc_Note_01" or "INV_Misc_Bag_10"))
    for _, e in ipairs(cerrado and {} or g) do
      local q = V.CalidadObjeto(e.id)
      local futuro = e.nivelReq and e.nivelReq > nivel
      c:Fila({ icono = V.IconoObjeto(e.id) or "Interface\\Icons\\INV_Misc_QuestionMark", objeto = e.id, borde = q and GL.RGBCalidad103(q), sello = Vale(e) and "mejora" or nil,
        abajo = e.jcj and Precio(e.id) or nil,
        nombre = NombreDe(e.enlace), dato = C.GRIS .. E.Hueco(e.r) .. C.FIN .. ((e.requisitosSinConfirmar or e.parcial) and (C.AMARILLO .. " ?" .. C.FIN) or ""), arribaDato = true, detalleAncho = true,   -- «?»: algo sin confirmar, lo dice su ayuda
        detalle = (futuro and ("|cffff7070" .. T("nivel ", "level ") .. e.nivelReq .. C.FIN .. "  ") or "") .. Cambios(e, 3), ayudaTexto = Ayuda(e),
        destino = e.destino, hueco = not e.destino, alPulsar = function() v.s.elegida, v.s.pieza = e.r, e.id; v.Ir("personaje") end,
        enlace = function() if GL.EnlazarObjeto then GL.EnlazarObjeto(e.enlace) elseif ChatEdit_InsertLink then ChatEdit_InsertLink(e.enlace) end end })
    end
  end
end
local function Mejoras(c)
  FilaEsp(c)
  c:Parrafo(C.GRIS .. T("Tu clase busca: ", "Your class wants: ") .. C.FIN .. E.Prioridad())
  if JcJ() then c:Parrafo(C.GRIS .. T("Pesos de JcJ sin acreditar: usa los de tu especialización.", "PvP weights not confirmed: uses your specialization's.") .. C.FIN) end
  if #lista == 0 then
    local nivel = Leer(UnitLevel, "player") or 60
    c:Parrafo(buscando and T("Buscando mejoras de equipo…", "Looking for upgrades…") or
      JcJ() and J and nivel + 2 < J.PRIMER_NIVEL and T("El equipo de honor y de campos de batalla empieza al nivel ", "Honor and battleground gear starts at level ") .. J.PRIMER_NIVEL .. "." or
      JcJ() and T("Nada de lo que se compra con honor o reputación mejora lo que llevas a tu nivel.", "Nothing honor or reputation can buy at your level upgrades what you wear.") or
      T("Nada mejora lo que llevas con lo que hay a tu nivel. Vuelve a mirar cuando subas un nivel o cambies de pieza.", "Nothing at your level upgrades what you wear. Check again after levelling up or changing gear."))
  end
  PorSitio(c, lista)
  local cand = type(lista.candidatos) == "table" and lista.candidatos or {}
  local faltan = {}
  for _, f in ipairs({ { "anillo", 11, 12, T("anillos", "rings") }, { "abalorio", 13, 14, T("abalorios", "trinkets") } }) do
    if not buscando and not MejoraDe(f[2]) and not MejoraDe(f[3]) then
      faltan[#faltan + 1] = (cand[f[1]] or 0) > 0 and T("Ningún otro de los " .. f[4] .. " a tu alcance te mejora.", "None of the " .. f[4] .. " within reach is an upgrade.") or
        T("No hay " .. f[4] .. " a tu alcance ahora mismo.", "There are no " .. f[4] .. " within reach right now.")
    end
  end
  if #faltan > 0 then c:Parrafo(C.GRIS .. table.concat(faltan, "\n") .. C.FIN) end
end

------------------------------------------------------------------------
-- Nivel 60: la lista de objetivos de Nivel60/EquipoModalidad.lua (S.Modelo103) con las piezas comunes
------------------------------------------------------------------------
local plan = nil     -- el modelo pintado
local GRUPO60 = { cuello = 2, anillo = 2, abalorio = 2, principal = 3, secundaria = 3, distancia = 3, reliquia = 3 }
local TITULO60 = { T("Armadura", "Armor"), T("Joyas", "Jewelry"), T("Armas", "Weapons") }
local HUECO60 = { cabeza = "Head", cuello = "Neck", hombros = "Shoulder", espalda = "Chest", pecho = "Chest", munecas = "Wrists", manos = "Hands", cintura = "Waist",
  piernas = "Legs", pies = "Feet", anillo = "Finger", abalorio = "Trinket", principal = "MainHand", secundaria = "SecondaryHand", distancia = "Ranged", reliquia = "Relic" }
local TENGO60 = { equipado = T("Lo llevas puesto", "You are wearing it"), bolsas = T("En tus bolsas", "In your bags"), banco = T("En tu banco", "In your bank") }
local function Nivel60() return (Leer(UnitLevel, "player") or 60) >= 60 end
-- «Jefe: Barón Osahendido (Stratholme, mazmorra).» → lo primero que dice la guía de dónde sale
local function Donde60(x)
  local O = GL.N60 and GL.N60.TextosObtencion
  if not (O and x.e and type(x.e.id) == "number") then return nil end
  local ok, l = pcall(O.Lineas, x.e.id, plan and plan.ctx.faccion)
  return ok and l and l[1] and (l[1]:gsub("%.$", "")) or nil
end
local function Elegido60()
  if not (plan and v.s.elegido60) then return nil end
  for _, x in ipairs(plan.vista) do if x.e and x.e.id == v.s.elegido60 then return x end end
end
local function NombreFase()
  return R.Fase() == "bis" and T("Banda", "Raid") or T("Pre-banda", "Pre-Raid")
end
local function Ficha60()
  plan = S.Modelo103()
  local x = Elegido60()
  if x then
    local q = V.CalidadObjeto(x.e.id)
    local f = GL.FuenteObjeto103(x.e.id)
    local precio, p = Precio(x.e.id)
    local d = GL.EntradaFuente103(f) or p and J.Destino(p) or nil
    local nivel = Leer(UnitLevel, "player") or 60
    local ver = f and { T("Ver el jefe", "View boss"), function() GL.AbrirFuente103(f) end, GL.NombreJefe103(f.jefe) .. " · " .. f.m.n } or nil
    local ir = d and { V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or (GL.Icono("→", 240, 235, 255) .. "  " .. T("Llévame", "Take me")), function() V.Viajar(d) end, d.n } or nil
    return { icono = x.icono, borde = q and GL.RGBCalidad103(q), objeto = x.e.id, titulo = x.nombre, reparto = 0.42,
      info = (JcJ() and "" or x.obj .. C.GRIS .. "  ·  ") .. C.GRIS .. x.corta .. (x.nivel and x.nivel > nivel and (C.FIN .. "|cffff7070" .. T("  ·  nivel ", "  ·  level ") .. x.nivel) or "") .. C.FIN,
      gris = x.tengo and TENGO60[x.tengo] or precio or Donde60(x) or T("Las fuentes aún no dicen de dónde sale.", "The sources do not say yet where it comes from."),
      ayudaTexto = p and table.concat(J.Lineas(x.e.id), "\n") or Donde60(x), estrella = V.Estrella("obj", x.e.id, V.Limpio(x.nombre)), boton = ir or ver or GL.EnlaceVia103(x.e.id, plan.ctx.faccion), boton2 = ir and ver or nil }
  end
  local _, esp = (plan and plan.planificando and R.EspPlan or R.Especializacion)()
  local dato = ICONO[v.modo]
  if not plan then return { icono = dato, titulo = T("Nivel 60", "Level 60") } end
  local tengo = plan.total > 0 and (T("tienes ", "you have ") .. plan.tengo .. T(" de ", " of ") .. plan.total) or T("mira la nota de abajo", "see the note below")
  return { icono = dato, lado = 38, titulo = JcJ() and T("Objetivos de JcJ, nivel 60", "PvP targets, level 60") or T("Objetivos de JcE, nivel 60", "PvE targets, level 60"),
    info = C.AMARILLO .. (esp or T("Sin especialización", "No specialization")) .. C.FIN .. (JcJ() and "" or "  ·  " .. NombreFase()) .. C.GRIS .. "  ·  " .. tengo .. C.FIN,
    barra = plan.total > 0 and { plan.tengo, plan.total, GL.COLOR.verde } or nil,
    ayudaTexto = T("Pulsa una pieza de la lista para ver de dónde sale.", "Click a piece in the list to see where it comes from.") }
end
local function Filtros60(c)
  local fr = R.FiltroRanura()
  local activos = (fr and 1 or 0) + (R.SoloPendientes() and 1 or 0)
  c:Grupo(T("Filtros", "Filters"), (fr and R.EtiquetaMenuRanura(fr) or T("Todas las ranuras", "All slots")) .. (R.SoloPendientes() and T(" · te faltan", " · missing") or "") ..
    C.GRIS .. (v.s.filtros60 and "  –" or "  +") .. C.FIN, function() v.s.filtros60 = not v.s.filtros60; v.Refrescar() end, T("Filtros", "Filters"),
    activos > 0 and T("Con filtros puestos la lista no enseña todo.", "With filters on, the list does not show everything.") or nil)
  if not v.s.filtros60 then return end
  c:Botones({ { T("Solo lo que me falta", "Missing only"), function() R.CambiarSoloPendientes(not R.SoloPendientes()) end, R.SoloPendientes(),
      GL.L"Oculta lo que ya llevas puesto o guardas en bolsas o banco. Lo que no se puede comprobar (estado desconocido) sigue a la vista. Se recuerda tu elección." },
    { T("Ranuras sin objetivo", "Slots without target"), function() R.CambiarRanurasVacias(not R.RanurasVacias()) end, R.RanurasVacias(),
      GL.L"Muestra también las ranuras de tu clase para las que el catálogo aún no tiene objetivos. Se recuerda tu elección." } }, 23)
  local celdas = { { "", T("Todas", "All") } }
  for _, k in ipairs(plan and plan.opciones or {}) do celdas[#celdas + 1] = { k, R.EtiquetaMenuRanura(k) } end
  local por = c.ancho < 330 and 2 or 3
  for i = 1, #celdas, por do
    local fila = {}
    for j = i, i + por - 1 do
      local x = celdas[j]
      fila[#fila + 1] = x and { x[2], function() R.CambiarFiltroRanura(x[1] ~= "" and x[1] or nil) end, (fr or "") == x[1] } or nil
    end
    c:Botones(fila, 21)
  end
end
local function Plan60(c)
  if Nivel60() then   -- antes del 60 solo tiene sentido el plan
    c:Botones({ { T("Para mejorar ya", "Upgrades now"), function() R.CambiarPlan(false) end, not R.PlanActivo(), GL.L"Recomendaciones para el equipo que llevas ahora." },
      { T("Plan completo", "Full plan"), function() R.CambiarPlan(true) end, R.PlanActivo(),
        T("Todos tus objetivos de nivel 60, ranura a ranura.", "All your level 60 targets, slot by slot.") } }, 23)
  end
  if not JcJ() then
    local f = R.Fase()
    c:Botones({ { T("Pre-banda", "Pre-Raid"), function() R.Cambiar("pve", "prebanda") end, f == "prebanda", GL.L"Lo que conviene tener antes de la primera banda." },
      { T("Banda", "Raid"), function() R.Cambiar("pve", "bis") end, f == "bis",
        GL.L"Objetivos de equipo de banda. Mientras no estén verificados en Forever se muestran como provisionales: no es una lista BiS." } }, 23)
  end
  FilaEsp(c)
  if not plan then return end
  if plan.res.estado == "especializacion" then
    c:Parrafo(plan.avisos[1])
    c:Botones({ { T("Elegir especialización", "Choose specialization"), function() if GL.AbrirEspecializacion then GL.AbrirEspecializacion() end end, nil, nil, "accion" } })
    return
  end
  Filtros60(c)
  local grupo
  for _, g in ipairs({ 1, 2, 3 }) do
    grupo = nil
    for _, x in ipairs(plan.vista) do
      if (GRUPO60[x.ranura] or 1) == g then
        if not grupo then grupo = true; c:Grupo(TITULO60[g]) end
        if x.vacia then
          c:Fila({ icono = "Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. (HUECO60[x.ranura] or "Head"), gris = true, alto = 32, ladoIcono = 24, nombre = C.GRIS .. x.corta .. C.FIN,
            dato = C.GRIS .. x.texto .. C.FIN, ayuda = function(marco) S.Ayuda103(marco, x) end })
        else
          local q = V.CalidadObjeto(x.e.id)
          local f60 = GL.FuenteObjeto103(x.e.id)
          local precio, p = Precio(x.e.id)
          local lugar = x.sinNombre and x.marca or not precio and Donde60(x)
          c:Fila({ icono = x.icono, borde = q and GL.RGBCalidad103(q), sello = x.tengo and "hecho" or nil, nombre = x.nombre, dato = not JcJ() and x.obj or nil, arribaDato = true, detalleAncho = true,
            detalle = x.corta .. (x.tipo and (" (" .. x.tipo .. ")") or "") .. (x.tengo and ("  ·  " .. C.FIN .. C.VERDE .. TENGO60[x.tengo] .. C.FIN) or lugar and ("  ·  " .. lugar) or ""),
            abajo = not x.tengo and precio or nil,
            activa = x.e.id == v.s.elegido60, hueco = true, destino = GL.EntradaFuente103(f60) or p and J.Destino(p) or nil, ayuda = function(marco) S.Ayuda103(marco, x) end,
            alPulsar = function() v.s.elegido60 = v.s.elegido60 ~= x.e.id and x.e.id or nil; v.Refrescar() end,
            enlace = function() if GL.QoL then GL.QoL.ClicEnlace(x.enlace or x.e.enlace or x.e.id) end end })
        end
        if GL.Encantos103 then GL.Encantos103.DePieza(c, v, x, JcJ()) end
      end
    end
  end
  for _, t in ipairs(plan.avisos) do c:Parrafo(C.GRIS .. t .. C.FIN) end
end

GL.alPulsarRanura103 = function(r)
  if not v or not v.panel:IsVisible() then return end
  v.s.elegida, v.s.pieza = r, nil
  if v.s.tab == "plan" then v.s.tab = "personaje" end   -- llegando desde la Guía, la ficha de esa ranura
  v.Refrescar()
end
-- Abre una de las dos secciones en una pestaña: GL.AbrirEquipo103("mejoras"), o con "pvp" la de JcJ. Sin decir cuál, JcE.
function GL.AbrirEquipo103(tab, m)
  local modo = m == "pvp" and "equipojcj" or "equipojce"
  if not GL.AbrirModo(modo) then return false end
  if v and tab and v.s.tab ~= tab then v.Ir(tab, true) end
  return true
end
local alMejorasAntes = GL.alMejoras103   -- la pestaña «Ahora» de la Guía también lo escucha
GL.alMejoras103 = function() if alMejorasAntes then alMejorasAntes() end; if v then v.Programar() end end

-- Los dos botones de la barra lateral (los pone GuiaAventurero.lua después de Personaje)
-- La cuenta puede cargarse después del TOC. Resolver los textos al crear la barra,
-- una vez que ya se conoce el idioma del addon. El buscador comparte estas entradas.
function GL.CrearLateralEquipo103()
  GL.LATERAL_EQUIPO103 = {
    { "equipojce", T("Equipo JcE", "PvE Gear"), ICONO.equipojce, T("Lo que llevas, tus mejoras y el equipo de nivel 60 para mazmorras y bandas.", "What you wear, your upgrades and level 60 gear for dungeons and raids.") },
    { "equipojcj", T("Equipo JcJ", "PvP Gear"), ICONO.equipojcj,
      T("Lo que llevas, tus mejoras y el equipo de nivel 60 para jugador contra jugador.", "What you wear, your upgrades and level 60 gear for player versus player.") },
  }
  return GL.LATERAL_EQUIPO103
end
-- Mejoras a tu alcance de una sección, de lo último que se calculó: no lanza ninguna búsqueda. nil si aún no se sabe.
function GL.MejorasEquipo103(modo)
  local m = MODULO[modo]
  if not (m and R and R.EspModulo) then return nil end
  local l = E.Conocidas(R.EspModulo(m), m == "pvp" and J)
  if not l then return nil end
  local n = 0
  for _, e in ipairs(l) do if Vale(e) then n = n + 1 end end
  return n, R.EspModulo(m)
end

local def = {
  antiguo = not (R and S and S.Modelo103) and "plan" or nil,
  crear = function(x)
    v = x
    -- todo lo que se pinta o se busca aquí se valora con la especialización de la sección
    local pintar = v.Refrescar
    v.Refrescar = function() return GL.ConJcJ103(v.modo == "equipojcj" and J, GL.ConEspEquipo, R and R.EspModulo and R.EspModulo(), pintar) end
    v.c.repintar = v.Refrescar
    v.panel:SetScript("OnUpdate", function()   -- sin búsqueda en marcha no hace nada
      local si, jcj = E.Buscando()   -- avanza la que esté en marcha, con su propio contexto (la barra y «Ahora» también piden la de JcE)
      if si then GL.ConJcJ103(v.modo == "equipojcj" and jcj, GL.ConEspEquipo, R and R.EspModulo and R.EspModulo(), GL.AvanzarMejoras103) end
    end)
  end,
  -- la llama la ventana al enseñar una de las dos: pone su contexto y su estado, y luego pinta
  alEnsenar = function(x, modo)
    local m = MODULO[modo]
    if R and R.ActivarModulo then R.ActivarModulo(m) end
    if x.s ~= Estado(m) then x.PonerEstado(Estado(m)) end
    x.modo = modo
  end,
  memoria = function(m) if m then v.s.elegida, v.s.elegido60 = m.r, m.p else return { r = v.s.elegida, p = v.s.elegido60 } end end,
  antes = function() lista, buscando = E.MejorasVista() end,
  ficha = function() if v.s.tab == "plan" and S and S.Modelo103 then return Ficha60() end; return Ficha() end,
  tabs = function()
    local n = 0
    for _, e in ipairs(lista) do if Vale(e) then n = n + 1 end end
    return { { "personaje", T("Equipo actual", "Current gear"), T("Lo que llevas puesto.", "What you are wearing.") },
      { "mejoras", T("Mejoras", "Upgrades") .. (buscando and #lista == 0 and " …" or (" " .. n)), JcJ() and T("Lo que se compra con honor, marcas y reputación, con su precio.", "What honor, marks and reputation can buy, with prices.") or T("Agrupadas por sitio.", "Grouped by place.") },
      { "plan", T("Nivel 60", "Level 60"), T("Equipo recomendado y planificación, con sus filtros.", "Recommended gear and planning, with filters.") } }
  end,
  cuerpo = function(_, c, tab)
    v.provisional = buscando and #lista == 0 or tab == "plan" and plan and plan.fria or nil   -- lista a medias: no perder la altura
    if tab == "mejoras" then Mejoras(c) elseif tab == "plan" then Plan60(c) else Personaje(c) end
  end,
  -- JcJ lleva también a los campos de batalla: su mapa y cómo se gana cada uno
  pie = function() return v.modo == "equipojcj" and GL.AbrirCampo103 and { { T("Campos de batalla", "Battlegrounds"), function() GL.AbrirCampo103() end,
    T("El mapa de cada uno, sus objetivos y cómo se gana.", "The map of each one, its objectives and how to win.") } } or nil end,
  eventos = { "GET_ITEM_INFO_RECEIVED" },
}
GL.PonerVista103("equipojce", def)
GL.PonerVista103("equipojcj", def)

-- Al salir del juego, cada sección apunta dónde la dejaste
local ev = CreateFrame("Frame")
GL.Evento(ev, "PLAYER_LOGOUT")
ev:SetScript("OnEvent", function()
  for m, e in pairs(estados) do
    local x = R and R.Extra and R.Extra(m)
    if x then
      local px = {}
      for k, n in pairs(e.px) do if type(n) == "number" and n > 0 then px[k] = math.floor(n) end end
      x.vista = { tab = e.tab, px = px, r = e.elegida, p = e.elegido60, f = e.filtros60 or nil }
    end
  end
end)
