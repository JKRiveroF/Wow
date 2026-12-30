-- Mazmorras9.lua (9.0): modo mazmorra automático. Al entrar en una mazmorra que conoce la guía, la ventana
-- deja sitio a un panel compacto con los jefes en orden (los muertos tachados y el siguiente marcado), cuántos
-- objetos útiles tiene cada uno y las misiones de esa mazmorra. Clic en un jefe: su botín con «Todo el botín» y
-- «Útil para ti», como en la pestaña Mazmorras. Al salir de la mazmorra vuelve sola la guía. Se puede apagar.
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local function DB() return GuiaAventureroDB or {} end
local function Si(k) return DB()[k] ~= false end
local function Minus(s)
  if issecretvalue and issecretvalue(s) then return "" end
  return (type(s) == "string") and s:lower() or ""
end
local function Ahora() return (time and time()) or 0 end
local function Consulta(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, g, h, i = pcall(f, ...)
  if not ok then return nil end
  local function Seguro(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
  end
  return Seguro(a), Seguro(b), Seguro(c), Seguro(d), Seguro(e), Seguro(g), Seguro(h), Seguro(i)
end

-- cuántos objetos de un jefe te sirven (los puedes llevar según tu ruta); el juego tiene que conocer el objeto
function GL.UtilesDeJefe(j)
  if not (j and j.botin and GL.BotinUtil) then return 0, 0 end
  local n, mejor, vistos, mejoras = 0, 0, {}, {}
  for _, o in ipairs(GL.NormalizarBotin977 and GL.NormalizarBotin977(j.botin) or j.botin) do
    if o.id then
      local ok, util, mej, _, _, aviso = pcall(GL.BotinUtil, o.id)
      if ok and util then
        if not vistos[o.id] then n = n + 1; vistos[o.id] = true end
        if mej and not aviso and not o.mision977 and not mejoras[o.id] then mejor = mejor + 1; mejoras[o.id] = true end
      end
    end
  end
  return n, mejor
end

local function NombreJefe(j) return ((j.n or "?"):gsub("^[^:]+: ", "")) end

local function NombreVisibleR11(j)
  return GL.NombreJefeVista103(j)   -- 10.2.4: el nombre y, si es raro, su etiqueta
end

local function BuscarMazmorra(nombre)
  local fn = GL.TodasMazmorras103 or GL.DatosMazmorras   -- 10.2.4: también las de la otra facción, si estás dentro
  if not fn or Minus(nombre) == "" then return nil, false end
  local ok, datos = pcall(fn)
  if not ok or type(datos) ~= "table" or #datos == 0 then return nil, false end
  local b, encontrada = Minus(nombre), nil
  for _, m in ipairs(datos) do
    local es = m.clave or m.n
    local en = GL.EnIngles and GL.EnIngles(es) or es
    if Minus(es) == b or Minus(en) == b or Minus(m.n) == b or Minus(m.ing) == b then
      if encontrada and (encontrada.clave or encontrada.n) ~= es then return nil, true end
      encontrada = m
    end
  end
  return encontrada, true
end

-- Una banda del catálogo con la forma de una mazmorra para el panel existente.
local function BuscarBanda(nombre)
  if Minus(nombre) == "" or not (GL.D94 and type(GL.D94.bandas) == "table" and #GL.D94.bandas > 0) then return nil, false end
  local b, encontrada = Minus(nombre), nil
  for _, r in ipairs(GL.D94.bandas) do
    local es = r.clave or r.n
    if Minus(es) == b or Minus(r.ing) == b or Minus(r.n) == b then
      if encontrada and encontrada.clave ~= es then return nil, true end
      encontrada = { n = r.n, clave = es, banda = true, jugadores = r.jugadores, min = r.nivel, max = r.nivel, misiones = {},
        mapaNombre = (GL.clienteIngles and r.ing) or es }
    end
  end
  return encontrada, true
end
GL._buscarMazmorra = BuscarMazmorra
GL._buscarBanda = BuscarBanda   -- para las pruebas

local actual   -- la mazmorra en la que estás (tabla de Mazmorras.lua)
local ven, contexto
local function Muertos()
  local db = DB()
  local p = db.mazMuertos
  if type(p) ~= "table" or type(p.jefes) ~= "table" or p.activa ~= true then return {} end
  return p.jefes
end

-- 9.7.6: el jefe bajo el ratón en el mapa (resaltado) o elegido con clic, marcado en la lista
local resaltado, elegido = nil, nil
local function Clave(j) return GL.ClaveJefe and j and GL.ClaveJefe(j.n) or nil end
local function IdentidadJefe(j)
  return type(j) == "table" and (j.nombreOriginal977 or j.ing or j.n) or nil
end
local vista   -- 10.2.4: la ficha, las pestañas y las filas de siempre (Vista103.lua)
local function T(es, en) return GL.ingles and en or es end
local function MarcarFilas()
  if not vista then return end
  for _, f in ipairs(vista.c.pozos.fila or {}) do
    local k = f:IsShown() and f.def and f.def.jefe and Clave(f.def.jefe)
    if k and not f.def.activa then
      if k == resaltado then f.fondo:SetColorTexture(GL.TonoElegido103()) else f.fondo:SetColorTexture(0.21, 0.23, 0.30, 0.30) end
    end
  end
end
function GL.ResaltarJefePanel(k) resaltado = k; MarcarFilas() end
-- Cambiar o cerrar el botín pliega las mecánicas. Un refresco de objetos conserva la lectura.
local function SeleccionarBotin(id)
  if vista.abierto ~= id then vista.mecanicas = nil end
  vista.abierto, vista.traer = id, id
end
function GL.ElegirJefePanel(k)   -- clic en el mapa: abrir en la lista el primero con esa marca
  elegido = k
  if vista and actual then
    local id
    for _, j in ipairs((GL.JefesVisibles976 and GL.JefesVisibles976(actual.clave or actual.n)) or {}) do
      if k and Clave(j) == k then id = IdentidadJefe(j); break end
    end
    SeleccionarBotin(id)
  end
  if vista and vista.s.tab == "jefes" and vista.panel:IsVisible() then GL.RefrescarModoMazmorra() end
end

-- Lo que no es un jefe de verdad (los bichos, el botín sin jefe, el nombre de una sala con varios) sale en la lista pero no cuenta.
local function CuentaComoJefe(j, jefes)
  local n = j.n or ""
  if j.comun977 or n:find(L"otín sin jefe") or n:find(L"^Bichos") then return false end
  if not j.npc and tostring(Clave(j)):find("^grupo:") then
    for _, x in ipairs(jefes) do if x ~= j and Clave(x) == Clave(j) then return false end end
  end
  return true
end
local function JefesActual()
  local clave = actual.clave or actual.n
  return (GL.JefesVisibles976 and GL.JefesVisibles976(clave)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[clave]) or {}
end
local function ConMapa() return GL.MAPAS_MAZMORRAS and GL.MapaModoMazmorra and DB().mapaModoMazmorra ~= false end
local function PonerIzquierda(b) if b and ven then b:ClearAllPoints(); b:SetPoint("TOPLEFT", ven, "TOPRIGHT", 8, 0) end end

-- Clic en un jefe: se abre su botín debajo de su fila. Clic derecho: marcarlo como muerto.
local function PulsarJefe(j, boton)
  if not actual then return end
  if boton == "RightButton" then
    local m, k = Muertos(), IdentidadJefe(j)
    if k then
      m[k] = m[k] ~= true or nil
      if m[k] and type(DB().mazMuertos) == "table" then DB().mazMuertos.ultimo = k end
    end
    GL.RefrescarModoMazmorra()
    return
  end
  local id = IdentidadJefe(j)
  SeleccionarBotin(vista.abierto ~= id and id or nil)
  elegido = vista.abierto and Clave(j) or nil
  if GL.MapaModoMazmorra then GL.MapaModoMazmorra.Elegir(elegido, j.n) end
  GL.RefrescarModoMazmorra()
end

local function PintarJefes(c, d)
  if #d.jefes == 0 then c:Parrafo(C.GRIS .. T("Aún no se conocen sus jefes.", "Its bosses are not known yet.") .. C.FIN) end
  for _, j in ipairs(d.jefes) do
    local k = Clave(j)
    local id = IdentidadJefe(j)
    local muerto, abierto = d.muertos[id] == true, id ~= nil and id == vista.abierto
    local util, mejor = GL.UtilesDeJefe(j)
    local nombre, raro = NombreVisibleR11(j)
    local ubicacion = GL.UbicacionJefe977 and GL.UbicacionJefe977(j)
    c:Fila({ jefe = j, nombre = (muerto and (C.GRIS .. nombre .. C.FIN) or j == d.siguiente and (C.AMARILLO .. nombre .. C.FIN) or nombre) .. (raro or ""),
      icono = muerto and "Interface\\RaidFrame\\ReadyCheck-Ready" or GL.CALAVERA103, coords = GL.TODA103, ladoIcono = 16, activa = abierto, ver = id ~= nil and vista.traer == id, verMas = 150, alto = 26,
      dato = (util > 0 and (C.VERDE .. util .. T(util == 1 and " útil" or " útiles", " useful") .. C.FIN .. (mejor > 0 and (" " .. GL.Icono("▲")) or "")) or
        (C.GRIS .. T("Botín", "Loot") .. C.FIN)) .. C.GRIS .. (abierto and "  –" or "  +") .. C.FIN,
      ayudaTitulo = nombre, ayudaTexto = GL.AyudaRaro103(j) .. T("Clic: su botín. Clic derecho: marcarlo como muerto o vivo.", "Click: its loot. Right-click: mark it dead or alive.") ..
        (mejor > 0 and ("\n" .. T("La flecha verde avisa de que algo mejora lo que llevas.", "The green arrow means something upgrades what you wear.")) or "") ..
        (ubicacion and ("\n" .. ubicacion) or ""),
      alPulsar = function(_, boton) PulsarJefe(j, boton) end,
      alEntrar = function() resaltado = k; MarcarFilas(); if GL.MapaModoMazmorra then GL.MapaModoMazmorra.Resaltar(k) end end,
      alSalir = function() resaltado = nil; MarcarFilas(); if GL.MapaModoMazmorra then GL.MapaModoMazmorra.Resaltar(nil) end end })
    if abierto and GL.CrearBloqueBotin then
      if not vista.botin then
        vista.botin = GL.CrearBloqueBotin(c.cuerpo, true)
        vista.botin.alCambiar = function() if vista.panel:IsVisible() and vista.s.tab == "jefes" then vista.Refrescar() end end
      end
      vista.botin:SetWidth(c.ancho - 10)
      local alto = vista.botin:Mostrar(j.botin or {}) + 4
      c:Marco(vista.botin, alto, 5, c.ancho - 10)
      local mecanicas = GL.MecanicasJefe102 and GL.MecanicasJefe102(j)
      c:Mecanicas(mecanicas, vista.mecanicas == id, function()
        vista.mecanicas = vista.mecanicas ~= id and id or nil
        GL.RefrescarModoMazmorra()
      end)
    end
  end
  vista.traer = nil
end

local function PintarMisiones(c)
  local lista = GL.OrdenVisita1022 and GL.OrdenVisita1022(actual.misiones) or {}
  for _, x in ipairs(lista) do
    local q, abierta = x.q, vista.mision == x.i
    local prog
    if x.estado == "diario" and GL.ProgresoDestino then
      local ok, p = pcall(GL.ProgresoDestino, { q = q.q, a = "C" }, false)
      if ok and type(p) == "string" and p ~= "" then prog = p end
    end
    local dibujo, gris = GL.IconoMision103(x.estado)
    local detalle = (q.d or "") .. (q.q and GL.ExtraMision1022(q.q, x.estado, x.dato) or "")
    c:Fila({ nombre = (x.estado == "hecha" and C.GRIS or x.estado == "diario" and C.AMARILLO or "") .. q.n .. ((x.estado == "hecha" or x.estado == "diario") and C.FIN or ""),
      icono = dibujo, coords = GL.TODA103, ladoIcono = 16, gris = gris, dato = prog or GL.EstadoMision103(x), alto = 26, activa = abierta, ayudaTitulo = q.n, ayudaTexto = detalle,
      alPulsar = function() vista.mision = not abierta and x.i or nil; vista.Refrescar() end })
    if abierta then c:Parrafo(detalle) end
  end
end

local ALTO_CAB, ALTO_CUERPO_MAX = 30, 312
local function CrearVista()
  local p = CreateFrame("Frame", nil, ven)
  p:SetPoint("TOPLEFT", ven, "TOPLEFT", 7, -ALTO_CAB)
  p:SetPoint("BOTTOMRIGHT", ven, "BOTTOMRIGHT", -7, 16)
  local d = {}   -- lo que se está pintando
  local tabAntes
  vista = GL.CrearVista103(p, {
    antes = function(v)
      d.jefes, d.muertos, d.siguiente, d.hechos = JefesActual(), Muertos(), nil, 0
      d.total = 0
      for _, j in ipairs(d.jefes) do if CuentaComoJefe(j, d.jefes) and (d.muertos[IdentidadJefe(j)] == true or not GL.EsRaro103(j)) then   -- un raro que no está no queda pendiente
        d.total = d.total + 1
        if d.muertos[IdentidadJefe(j)] == true then d.hechos = d.hechos + 1 elseif not d.siguiente then d.siguiente = j end
      end end
      -- 10.2.4: si la mazmorra tiene alas («Oeste: …»), el siguiente es de la del último jefe que ha caído
      local ultimo = type(DB().mazMuertos) == "table" and DB().mazMuertos.ultimo
      local ala
      for _, j in ipairs(d.jefes) do if ultimo and IdentidadJefe(j) == ultimo and d.muertos[ultimo] then ala = (j.n or ""):match("^([^:]+): ") end end
      for _, j in ipairs(ala and d.jefes or {}) do
        if (j.n or ""):match("^([^:]+): ") == ala and CuentaComoJefe(j, d.jefes) and not GL.EsRaro103(j) and d.muertos[IdentidadJefe(j)] ~= true then d.siguiente = j; break end
      end
      -- el mapa solo se ve en su pestaña; ampliado sale a la derecha y se queda
      local MM = GL.MapaModoMazmorra
      local mf = MM and MM.Frame()
      if v.s.tab == "mapa" then
        if tabAntes ~= "mapa" then
          v.sinMapa = not MM.Abrir(actual)
          if elegido then MM.Elegir(elegido) end
        elseif mf and mf.modo and not mf:IsShown() then v.s.tab = "jefes" end   -- lo han cerrado con la X
      elseif mf and mf.modo == "dentro" and mf:IsShown() then mf:Hide() end
      tabAntes = v.s.tab
      if v.botin then v.botin:Hide() end
    end,
    ficha = function()
      local mapa = GL._mapasAddon and GL._mapasAddon[actual.clave or actual.n]
      local planta = mapa and mapa.plantas and mapa.plantas[1]
      local s, n = d.siguiente, d.total
      local utiles, mejores = 0, 0
      if s then utiles, mejores = GL.UtilesDeJefe(s) end
      return { lado = 62, titulo = s and GL.NombreJefe103(s) or (n > 0 and (C.VERDE .. T("Mazmorra terminada", "Dungeon cleared") .. C.FIN) or actual.n),
        info = s and (C.AMARILLO .. T("Siguiente jefe", "Next boss") .. C.FIN .. "  ·  " .. d.hechos .. "/" .. n) or (n > 0 and (d.hechos .. "/" .. n .. T(" jefes", " bosses")) or ""),
        icono = "Interface\\Icons\\INV_Misc_Bone_ElfSkull_01",
        pintarImagen = planta and planta.f and GL.ImagenMapa103 and function(t) GL.ImagenMapa103(t, planta) end or nil,
        ayudaTitulo = actual.n, ayudaTexto = ConMapa() and T("Clic: su mapa.", "Click: its map.") or nil,
        alPulsar = function() if ConMapa() then vista.Ir("mapa") end end,
        boton = s and { T("Ver su botín", "See its loot") .. (utiles > 0 and (" · " .. utiles .. T(utiles == 1 and " útil" or " útiles", " useful")) or ""), function()
          elegido = Clave(s); SeleccionarBotin(IdentidadJefe(s)); vista.s.tab = "jefes"
          if GL.MapaModoMazmorra then GL.MapaModoMazmorra.Elegir(elegido, s.n) end
        end, mejores > 0 and T("Algo mejora lo que llevas.", "Something upgrades what you wear.") or nil } or nil,
        barra = n > 0 and { d.hechos, n, GL.COLOR.verde } or nil }
    end,
    tabs = function()
      local t = { { "jefes", T("Jefes ", "Bosses ") .. d.hechos .. "/" .. d.total, T("Los jefes de esta visita y lo que sueltan.", "The bosses of this visit and their loot.") } }
      if #(actual.misiones or {}) > 0 then
        local h, total = GL.HechasDe103(actual.misiones)
        t[#t + 1] = { "misiones", T("Misiones ", "Quests ") .. (h and (h .. "/" .. total) or #actual.misiones),
          T("Hechas y totales, sin contar las de otra clase.", "Done and total, without other classes' quests.") }
      end
      if ConMapa() then t[#t + 1] = { "mapa", T("Mapa", "Map") } end
      return t
    end,
    cuerpo = function(v, c, tab)
      if tab == "misiones" then PintarMisiones(c)
      elseif tab == "mapa" then
        local mf = GL.MapaModoMazmorra.Frame()
        if v.sinMapa then c:Parrafo(C.GRIS .. T("No hay mapa de este sitio.", "There is no map for this place.") .. C.FIN)
        elseif mf and mf.modo == "lado" then c:Parrafo(C.GRIS .. T("El mapa está ampliado a la derecha. «Reducir» lo trae aquí.", "The map is enlarged on the right. \"Reduce\" brings it back.") .. C.FIN) end
      else PintarJefes(c, d) end
    end,
    pie = function()
      return { { T("Todo el botín útil", "All useful loot"), function()
        local b = GL.VerBotin and GL.VerBotin(actual.n .. L" · todo el botín", GL.BotinesDeJefes977(d.jefes))
        PonerIzquierda(b)
      end, T("El botín de todos los jefes, en una ventana al lado.", "Loot from every boss, in a window next to this one.") },
        { T("Volver a la guía", "Back to the guide"), function() GL.SalirModoMazmorra(true) end,
          T("Vuelve la ventana de la guía. El botón «Modo mazmorra» te trae otra vez aquí.", "Brings the guide back. The \"Dungeon mode\" button returns here.") } }
    end })
  vista.modo = "modo mazmorra"
  vista.s.tab = "jefes"
end

local function Crear()
  ven = CreateFrame("Frame", "GuiaAventureroModoMazmorra", UIParent, PLANTILLA)
  ven:SetWidth(310); ven:SetHeight(400)
  ven:SetFrameStrata("MEDIUM")
  ven:SetMovable(true); ven:EnableMouse(true); ven:SetClampedToScreen(true)
  ven:RegisterForDrag("LeftButton")
  ven:SetScript("OnDragStart", function(self) if not DB().bloqueada then self:StartMoving() end end)
  ven:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    DB().posMazmorra = { p, rp, x, y }
  end)
  GL.PorTema(function() GL.Caja(ven, GL.COLOR.fondo, GL.COLOR.borde) end)
  if GL.Sombra then pcall(GL.Sombra, ven) end
  ven.titulo = GL.Texto(ven, "GameFontNormal")
  ven.titulo:SetPoint("TOPLEFT", ven, "TOPLEFT", 9, -9)
  ven.titulo:SetPoint("RIGHT", ven, "RIGHT", -34, 0)
  GL.UnaLinea(ven.titulo)
  ven.salir = GL.CrearBoton(ven, "X", function() GL.SalirModoMazmorra(true) end, nil, 20, "cerrar")
  ven.salir:SetWidth(22)
  ven.salir:SetPoint("TOPRIGHT", ven, "TOPRIGHT", -5, -5)
  if GL.Ayuda then GL.Ayuda(ven.salir, L"Salir del modo mazmorra", T("Vuelve la guía. Para verlo otra vez: el botón «Modo mazmorra» que queda en pantalla, o /ga mazmorra.",
    "Brings the guide back. To see it again: the \"Dungeon mode\" button left on screen, or /ga mazmorra.")) end
  CrearVista()
  local pos = DB().posMazmorra
  if type(pos) == "table" and pos[1] then ven:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  elseif GL.frame then ven:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", 0, 0)
  else ven:SetPoint("RIGHT", UIParent, "RIGHT", -60, 60) end
  if GL.Pegable then pcall(GL.Pegable, ven, function(f) local p, _, rp, x, y = f:GetPoint(); DB().posMazmorra = { p, rp, x, y } end) end
  -- 10.2.4: se agranda por la esquina, como la guía. El alto y el ancho elegidos valen para todas las mazmorras
  ven.agarre = GL.Agarre103(ven, { w0 = 290, h0 = 340, w1 = 900, h1 = 900, alCambiar = function(w, h) DB().tamMazmorra = { w, h }; GL.RefrescarModoMazmorra() end,
    alAcabar = function() local p, _, rp, x, y = ven:GetPoint(); DB().posMazmorra = { p, rp, x, y }; GL.RefrescarModoMazmorra() end })
  if GL.ConstruirBarraXP then   -- la barra de XP también en el modo mazmorra
    ven.barraXP = GL.ConstruirBarraXP(ven, 14)
    ven.barraXP:SetPoint("BOTTOMLEFT", ven, "TOPLEFT", 0, 4)
    ven.barraXP:SetPoint("BOTTOMRIGHT", ven, "TOPRIGHT", 0, 4)
    ven.barraXP:SetHeight(14)
  end
  ven:Hide()
end

-- No cambiar el estado de la visita al restablecer sus coordenadas.
GL.alReiniciar = GL.alReiniciar or {}
table.insert(GL.alReiniciar, function()
  DB().posMazmorra, DB().tamMazmorra = nil, nil
  if ven then
    ven:SetWidth(310); pcall(GL.RefrescarModoMazmorra)
    ven:ClearAllPoints()
    if GL.frame then ven:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", 0, 0)
    else ven:SetPoint("RIGHT", UIParent, "RIGHT", -60, 60) end
  end
end)

function GL.RefrescarModoMazmorra()
  if not ven or not actual then return end
  ven.titulo:SetText("|cffffffff" .. actual.n .. "|r  " .. C.AMARILLO .. (actual.banda and (actual.jugadores and (actual.jugadores .. L" jugadores") or "")
    or (tostring(actual.min) .. "–" .. tostring(actual.max))) .. C.FIN)
  -- alto fijo según los jefes, para que la ventana no salte al cambiar de pestaña; lo que no cabe se baja con la rueda
  local jefes = JefesActual()
  local MM = GL.MapaModoMazmorra
  local cuerpo = math.max(182, math.min(ALTO_CUERPO_MAX, #jefes * 26))
  if vista.s.tab == "mapa" and MM then cuerpo = MM.ALTO end
  local tam = DB().tamMazmorra
  if type(tam) == "table" and tonumber(tam[1]) and tonumber(tam[2]) then
    ven:SetSize(math.max(290, math.min(900, tam[1])), math.max(340, math.min(900, tam[2])))
  else ven:SetHeight(ALTO_CAB + 86 + 28 + cuerpo + 30 + 16) end
  vista.Refrescar()
  local mf = MM and MM.Frame()
  if vista.s.tab == "mapa" and mf and mf.modo == "dentro" and mf:IsShown() then
    mf:ClearAllPoints()
    mf:SetPoint("TOPLEFT", vista.c.visor, "TOPLEFT", 0, 0)
    mf:SetSize(vista.w or 296, math.max(150, vista.c.alto or MM.ALTO))
    MM.Repintar()
  end
  MarcarFilas()
end

local ventanaAntes, descartada = nil, nil
-- Identidad del catálogo independiente del idioma, con datos de instancia reales si existen.
-- Un mapID de instancia no es un ID de mapa de interfaz ni una identificación de lockout.
local function EnteroPositivo(v)
  if not (issecretvalue and issecretvalue(v)) and type(v) == "number" and v > 0 and v < math.huge and v == math.floor(v) then return v end
end
local function Contexto(m, id, dificultad)
  return { clave = m.clave or m.n, banda = m.banda == true, id = EnteroPositivo(id), dificultad = EnteroPositivo(dificultad) }
end
local function Mismo(a, b)
  return a and b and a.clave == b.clave and a.banda == b.banda
    and (not a.id or not b.id or a.id == b.id)
    and (not a.dificultad or not b.dificultad or a.dificultad == b.dificultad)
end
local function Completar(a,b)
  a.id = a.id or b.id; a.dificultad = a.dificultad or b.dificultad
end
-- El ID de GetInstanceInfo identifica el tipo de mapa, no el bloqueo individual.
-- Tras una salida confirmada no reutilizar las muertes como si fueran de la nueva visita.
local function CerrarProgreso()
  local p = DB().mazMuertos
  if type(p) == "table" and p.activa == true then p.activa = false end
end
local function SincronizarProgreso(m, nuevo)
  local db = DB()
  local p = db.mazMuertos
  if type(p) == "table" and p.activa == true and Mismo(p, nuevo) and type(p.jefes) == "table" then
    Completar(p, nuevo)
    return
  end
  -- Conservar el registro legado sin atribuirlo a una visita nueva.
  local legado = type(p) == "table" and p.legado or nil
  if type(p) == "table" and p.clave == nil and type(p.jefes) == "table" then
    legado = { n = p.n, t = p.t, jefes = p.jefes }
  end
  local anterior
  if type(p) == "table" and p.clave and type(p.jefes) == "table" then
    anterior = { n = p.n, clave = p.clave, banda = p.banda, id = p.id, dificultad = p.dificultad, t = p.t, jefes = p.jefes }
  end
  db.mazMuertos = { n = m.n, clave = nuevo.clave, banda = nuevo.banda, id = nuevo.id,
    dificultad = nuevo.dificultad, activa = true, t = Ahora(), jefes = {}, legado = legado, anterior = anterior }
end
local function Entrar(m, nuevo)
  nuevo = nuevo or Contexto(m)
  if not ven then Crear() end
  if not Mismo(contexto, nuevo) then
    resaltado, elegido = nil, nil
    if actual and GL.MapaModoMazmorra then pcall(GL.MapaModoMazmorra.Cerrar) end
    if vista then
      SeleccionarBotin(nil)
      vista.s.tab, vista.mision, vista.s.px = "jefes", nil, {}
    end
  end
  contexto = nuevo
  SincronizarProgreso(m, nuevo)
  local cambiando = actual ~= nil
  actual = m
  -- Al entrar en la instancia buscada ya no se necesita su entrada exterior.
  local desvio = GL.DesvioActual and GL.DesvioActual()
  if type(desvio) == "table" and desvio.mazmorraEntrada and GL.SeguirDesvio
      and (Minus(desvio.mazmorraEntrada) == Minus(m.clave or m.n)
        or Minus(desvio.mazmorraEntrada) == Minus(m.n)) then
    GL.SeguirDesvio(nil)
  end
  if not cambiando and GL.frame then
    ventanaAntes = GL.frame:IsShown()
    if ventanaAntes then GL.frame:Hide() end
  end
  if not cambiando and GL.franja and GL.franja:IsShown() then GL.franja:Hide(); ventanaAntes = "franja" end
  ven:Show()
  GL.RefrescarModoMazmorra()
  GL.PintarVolverMazmorra103()
  if GL.Mensaje then GL.Mensaje((m.banda and L"modo banda: " or L"modo mazmorra: ") .. m.n .. L". Al salir vuelve la guía.") end
end

function GL.SalirModoMazmorra(aMano)
  if aMano and actual then descartada = contexto or Contexto(actual); descartada.nombre = actual.n end
  if ven then ven:Hide() end
  if GL.MapaModoMazmorra then pcall(GL.MapaModoMazmorra.Cerrar) end   -- 9.7.6
  if not actual then return end
  actual, contexto = nil, nil
  if ventanaAntes == "franja" and GL.PonerTamano then pcall(GL.PonerTamano, "franja")
  elseif ventanaAntes and GL.frame then GL.frame:Show() end
  ventanaAntes = nil
  GL.PintarVolverMazmorra103()
  if GL.Refrescar then GL.Refrescar() end
end

-- 10.2.4: volver al modo mazmorra después de «Salir», sin recargar. Mientras sigas dentro queda un botón pequeño en
-- pantalla (se puede mover y quitar) y otro en la cabecera de la ventana, junto a la flecha. También /ga mazmorra.
local volver
local function CrearVolver()
  volver = CreateFrame("Button", "GuiaAventureroVolverMazmorra", UIParent, PLANTILLA)
  volver:SetHeight(26)
  volver:SetFrameStrata("MEDIUM")
  volver:SetMovable(true); volver:SetClampedToScreen(true)
  volver:RegisterForDrag("LeftButton")
  volver:SetScript("OnDragStart", function(self) if not DB().bloqueada then self:StartMoving() end end)
  volver:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    DB().posVolverMazmorra = { p, rp, x, y }
  end)
  GL.PorTema(function() GL.Caja(volver, GL.COLOR.fondo, GL.COLOR.acento) end)
  local luz = volver:CreateTexture(nil, "HIGHLIGHT")
  luz:SetAllPoints(); luz:SetColorTexture(1, 1, 1, 0.08)
  local icono = volver:CreateTexture(nil, "ARTWORK")
  icono:SetSize(18, 18); icono:SetPoint("LEFT", volver, "LEFT", 4, 0)
  GL.PonerIcono(icono, "Interface\\Icons\\INV_Misc_Key_14")
  volver.texto = GL.Texto(volver, "GameFontHighlightSmall")
  volver.texto:SetPoint("LEFT", icono, "RIGHT", 6, 0)
  GL.UnaLinea(volver.texto)
  volver.quitar = GL.CrearBoton(volver, "X", function() if descartada then descartada.sinBoton = true end; volver:Hide() end, nil, 18, "cerrar")
  volver.quitar:SetWidth(20)
  volver.quitar:SetPoint("RIGHT", volver, "RIGHT", -3, 0)
  GL.Ayuda(volver.quitar, T("Quitar este botón", "Remove this button"), T("Puedes volver con /ga mazmorra o con el botón de la ventana, junto a la flecha.",
    "You can return with /ga mazmorra or the window button next to the arrow."))
  volver:SetScript("OnClick", function() GL.VolverModoMazmorra() end)
  GL.Ayuda(volver, T("Volver al modo mazmorra", "Back to dungeon mode"), T("Los jefes, sus misiones y el mapa. Arrástralo para moverlo.", "Bosses, quests and map. Drag to move it."))
  local pos = DB().posVolverMazmorra
  if type(pos) == "table" and pos[1] then volver:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  else volver:SetPoint("TOP", UIParent, "TOP", 0, -96) end
end
function GL.PintarVolverMazmorra103()
  local hay = descartada ~= nil and actual == nil and Si("modoMazmorra")
  local ui = GL.ui
  if ui and ui.botonFlecha and not ui.volverMazmorra and hay then
    local b = GL.CrearBoton(GL.frame, "", function() GL.VolverModoMazmorra() end, nil, 22)
    b:SetWidth(22)
    b:SetPoint("RIGHT", ui.botonFlecha, "LEFT", -4, 0)
    local t = b:CreateTexture(nil, "ARTWORK")
    t:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2); t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
    GL.PonerIcono(t, "Interface\\Icons\\INV_Misc_Key_14")
    GL.Ayuda(b, T("Volver al modo mazmorra", "Back to dungeon mode"))
    ui.volverMazmorra = b
  end
  if ui and ui.volverMazmorra then GL.Mostrar(ui.volverMazmorra, hay) end
  if hay and not descartada.sinBoton then
    if not volver then CrearVolver() end
    volver.texto:SetText(T("Modo mazmorra", "Dungeon mode") .. C.GRIS .. "  ·  " .. C.FIN .. (descartada.nombre or descartada.clave or ""))
    volver:SetWidth(GL.V103.Ancho(volver.texto, 150) + 60)
    volver:Show()
  elseif volver then volver:Hide() end
end

local function Mirar()
  local habilitado = Si("modoMazmorra")
  if not habilitado and actual then GL.SalirModoMazmorra() end
  local dentro, tipo = Consulta(IsInInstance)
  -- Una consulta fallida no equivale a abandonar la instancia.
  if type(dentro) ~= "boolean" or (dentro and type(tipo) ~= "string") then return end
  if dentro and (tipo == "party" or tipo == "raid") then
    local buscar = tipo == "party" and BuscarMazmorra or BuscarBanda
    local nombre, tipoInfo, dificultad, _, _, _, _, id = Consulta(GetInstanceInfo)
    if type(tipoInfo) == "string" and tipoInfo ~= "" and tipoInfo ~= tipo then return end
    local nombreReal = Minus(nombre) ~= ""
    if not nombreReal then nombre = Consulta(GetZoneText) end
    if Minus(nombre) == "" then return end
    local m, catalogo = buscar(nombre)
    if not catalogo then return end
    if not m then
      -- Zona de respaldo desconocida puede ser una sala de la instancia actual.
      if not nombreReal then return end
      descartada = nil
      CerrarProgreso()
      if actual then GL.SalirModoMazmorra() end
      GL.PintarVolverMazmorra103()
      return
    end
    local nuevo = Contexto(m, id, dificultad)
    -- Una sala con nombre de otra instancia no basta para cambiar de contexto.
    local guardado = DB().mazMuertos
    if not nombreReal and ((contexto and not Mismo(contexto, nuevo)) or (descartada and not Mismo(descartada, nuevo))
        or (type(guardado) == "table" and guardado.activa == true and not Mismo(guardado, nuevo))) then return end
    if habilitado or (type(DB().mazMuertos) == "table" and DB().mazMuertos.activa == true) then SincronizarProgreso(m, nuevo) end
    if not habilitado then return end
    if descartada then
      if Mismo(descartada, nuevo) then
        Completar(descartada, nuevo)
        if actual then GL.SalirModoMazmorra() end
        return
      end
      descartada = nil
    end
    if not actual or not Mismo(contexto, nuevo) then Entrar(m, nuevo)
    else Completar(contexto, nuevo) end
  else
    descartada = nil
    -- 10.2.4: salir como fantasma no es irse; al volver a por el cuerpo, los jefes muertos siguen apuntados
    if Consulta(UnitIsDeadOrGhost, "player") ~= true then CerrarProgreso() end
    if actual then GL.SalirModoMazmorra() end
    GL.PintarVolverMazmorra103()
  end
end
function GL.VolverModoMazmorra()
  if actual then ven:Show(); GL.RefrescarModoMazmorra(); return true end
  descartada = nil
  Mirar()
  GL.PintarVolverMazmorra103()
  if not actual and GL.Mensaje then
    GL.Mensaje(not Si("modoMazmorra") and T("el modo mazmorra está apagado en Opciones.", "dungeon mode is off in Options.")
      or T("el modo mazmorra sale dentro de una mazmorra o banda de la guía.", "dungeon mode only opens inside a dungeon or raid of the guide."))
  end
  return actual ~= nil
end
GL.comandos = GL.comandos or {}
GL.comandos["mazmorra"] = function() GL.VolverModoMazmorra() end
GL.comandos["dungeon"] = GL.comandos["mazmorra"]
GL.COMANDOS_SIN_VENTANA = GL.COMANDOS_SIN_VENTANA or {}
GL.COMANDOS_SIN_VENTANA["mazmorra"], GL.COMANDOS_SIN_VENTANA["dungeon"] = true, true
GL._vistaModo = function() return vista end   -- para las pruebas
GL._modoMazmorra = { Entrar = Entrar, Mirar = Mirar, Buscar = { party = BuscarMazmorra, raid = BuscarBanda }, Vista = function() return vista end, Actual = function() return actual end }

-- 10.2.4: a quién se ha matado. El nombre que da el juego no siempre es el de la guía («Tendris Alabeo» no se apuntaba), así
-- que mandan el número de la criatura y el del encuentro (DatosEncuentros103.lua); el nombre solo decide si no hay otra cosa.
local TILDES = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
  ["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "n", ["’"] = "'" }
local function Llano(s)   -- sin el ala («Oeste: »), lo de entre paréntesis, tildes ni mayúsculas
  if Minus(s) == "" then return "" end
  return (Minus((s:gsub("^[^:]+: ", ""):gsub(" %(.*%)$", ""):gsub("[\194-\244][\128-\191]+", TILDES))))
end
local function SeLlama(j, nombre)
  if nombre == "" then return false end
  for _, a in pairs({ j.n, j.ing, j.nombreOriginal977 }) do
    if Llano(a) == nombre or (GL.EnIngles and Llano(GL.EnIngles(a)) == nombre) then return true end
  end
  return false
end
-- Los jefes de esa mazmorra que han muerto: por criatura, por encuentro o por nombre. Vacía si hay duda.
function GL.JefesMuertos103(clave, nombre, npc, encuentro)
  local jefes = (GL.JefesVisibles976 and GL.JefesVisibles976(clave)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[clave]) or {}
  nombre = Llano(nombre)
  if encuentro then
    for _, j in ipairs(jefes) do
      if j.soloEncuentro == encuentro then return { j } end
    end
  end
  for _, id in ipairs({ npc or 0, encuentro and GL.ENCUENTROS103 and GL.ENCUENTROS103[encuentro] or 0 }) do
    local candidato, exacto, varios, repetido
    for _, j in ipairs(jefes) do
      if id > 0 and j.npc == id and not j.soloEncuentro then
        if candidato then varios = true end
        candidato = j
        if SeLlama(j, nombre) then
          if exacto then repetido = true end
          exacto = j
        end
      end
    end
    if exacto and not repetido then return { exacto } end
    if candidato and not varios then return { candidato } end
  end
  local hallado
  for _, j in ipairs(jefes) do
    if not j.soloEncuentro and SeLlama(j, nombre) and (not npc or not EnteroPositivo(j.npc)) then
      if hallado and hallado ~= j then return {} end
      hallado = j
    end
  end
  return { hallado }
end
-- Las criaturas del encuentro que han caído: el juego da su número y la vida que les quedaba.
function GL.CaidosEncuentro103(unidades)
  local r = {}
  if (issecretvalue and issecretvalue(unidades)) or type(unidades) ~= "table" then return r end
  for _, u in ipairs(unidades) do
    if type(u) == "table" then
      local vida = u.remainingHealthPercent
      if EnteroPositivo(u.creatureID) and not (issecretvalue and issecretvalue(vida)) and vida == 0 then
        r[#r + 1] = { npc = u.creatureID, n = Minus(u.creatureName) ~= "" and u.creatureName or nil }
      end
    end
  end
  return r
end

local function Matar(nombre, dificultad, npc, encuentro)
  if not actual or (Minus(nombre) == "" and not npc and not encuentro) then return end
  local anterior = contexto
  -- Revalidar la instancia antes de aceptar un evento retrasado de otra zona.
  local dentro, tipo = Consulta(IsInInstance)
  if dentro ~= true or tipo ~= (actual.banda and "raid" or "party") then return end
  local nom, tipoInfo, dif, _, _, _, _, id = Consulta(GetInstanceInfo)
  if tipoInfo and tipoInfo ~= tipo then return end
  if Minus(nom) == "" then nom = Consulta(GetZoneText) end
  local buscar = tipo == "raid" and BuscarBanda or BuscarMazmorra
  local m = buscar(nom)
  if not m or not Mismo(anterior, Contexto(m, id, dif)) then return end
  if issecretvalue and (issecretvalue(dificultad) or issecretvalue(encuentro)) then return end
  if dificultad ~= nil and not EnteroPositivo(dificultad) then return end
  if encuentro ~= nil and not EnteroPositivo(encuentro) then return end
  local difEvento, difActual = EnteroPositivo(dificultad), EnteroPositivo(dif) or anterior.dificultad
  if difEvento and difActual and difEvento ~= difActual then return end
  local hallados = GL.JefesMuertos103(actual.clave or actual.n, nombre, npc, encuentro)
  local k = IdentidadJefe(hallados[1])
  if not k then return end
  local p = DB().mazMuertos
  -- Un encuentro que solo se conoce por su nombre queda unido a su jefe: ni otro jefe ni otro encuentro después.
  if encuentro and not (GL.ENCUENTROS103 and GL.ENCUENTROS103[encuentro]) then
    if type(p) ~= "table" or p.activa ~= true then return end
    if type(p.encuentros977) ~= "table" then p.encuentros977 = {} end
    local e = p.encuentros977
    if e[encuentro] and e[encuentro] ~= k then return end
    for idEvento, jefe in pairs(e) do if jefe == k and idEvento ~= encuentro then return end end
    e[encuentro] = k
  end
  local muertos, nuevo = Muertos(), false
  for _, j in ipairs(hallados) do
    k = IdentidadJefe(j)
    if k and muertos[k] ~= true then
      muertos[k], nuevo = true, true
      if type(p) == "table" then p.ultimo = k end
      if GL.alMatarJefe103 then GL.alMatarJefe103(k) end   -- 10.2.4: el resumen de la visita
    end
  end
  if nuevo then GL.RefrescarModoMazmorra() end
end
-- La criatura de un identificador, o nil si no lo es o el juego lo esconde
local function Criatura(guid)
  if (issecretvalue and issecretvalue(guid)) or type(guid) ~= "string" then return nil end
  local clase, npc = guid:match("^(%a+)%-[^-]+%-[^-]+%-[^-]+%-[^-]+%-(%d+)%-[^-]+$")
  return (clase == "Creature" or clase == "Vehicle") and EnteroPositivo(tonumber(npc)) or nil
end
-- Estos «jefes» son varios a la vez: ver caer a uno no basta, tiene que acabar el encuentro.
local VARIOS = { [15543] = true, [15275] = true, [253218] = true }
local function VerMuerto(unidad)
  if not actual or Consulta(UnitExists, unidad) ~= true or Consulta(UnitIsDead, unidad) ~= true then return end
  local npc = Criatura(Consulta(UnitGUID, unidad))
  if not npc or VARIOS[npc] or Consulta(UnitIsPlayer, unidad) ~= false or Consulta(UnitIsFriend, "player", unidad) ~= false then return end
  Matar(Consulta(UnitName, unidad), nil, npc)
end
-- Lo que se está saqueando: el cadáver del jefe, o un objeto raro que en esta mazmorra solo suelta él.
-- Es lo que queda para los que no tienen encuentro en el juego, como Tsu'zee y los demás raros.
local function VerBotin()
  if not actual then return end
  local jefes = JefesActual()
  for i = 1, Consulta(GetNumLootItems) or 0 do
    local npc = Criatura(Consulta(GetLootSourceInfo, i))
    if npc then
      if not VARIOS[npc] then Matar(nil, nil, npc) end
    else
      local enlace = Consulta(GetLootSlotLink, i)
      local id = type(enlace) == "string" and tonumber(enlace:match("item:(%d+)"))
      local de, varios
      for _, j in ipairs(id and (GL.V103.CalidadObjeto(id) or 0) >= 3 and jefes or {}) do
        for _, o in ipairs(j.botin or {}) do if o.id == id then varios = de ~= nil and de ~= j; de = de or j; break end end
        if varios then break end
      end
      if de and not de.soloEncuentro and not varios and EnteroPositivo(de.npc) then Matar(nil, nil, de.npc) end
    end
  end
end


local function ReinicioConfirmado(mensaje)
  local p = DB().mazMuertos
  if type(p) ~= "table" or p.activa ~= true or Minus(mensaje) == "" or type(INSTANCE_RESET) ~= "string" then return end
  for _, nombre in pairs({p.n, p.clave, GL.EnIngles and GL.EnIngles(p.clave)}) do
    if type(nombre) == "string" and nombre ~= "" then
      local ok, texto = pcall(string.format, INSTANCE_RESET, nombre)
      if ok and texto == mensaje then
        CerrarProgreso()
        if actual and contexto then SincronizarProgreso(actual, contexto); GL.RefrescarModoMazmorra() end
        return
      end
    end
  end
end

GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "modoMazmorra", "Modo mazmorra automático",
  "Al entrar en una mazmorra o banda, un panel con sus jefes en orden, el botín útil y sus misiones. Al salir vuelve la guía.",
  function() return Si("modoMazmorra") end, function(v) DB().modoMazmorra = v; pcall(Mirar) end, pestana = "general" })
-- 9.7.6: el mapa dentro del panel al entrar
table.insert(GL.ajustesInterfaz, { "mapaModoMazmorra", "Mapa en el modo mazmorra",
  "El panel de la mazmorra o banda lleva una pestaña con su mapa. «Ampliar» lo pone más grande a su derecha.",
  function() return Si("mapaModoMazmorra") end, function(v)
    DB().mapaModoMazmorra = v
    if not GL.MapaModoMazmorra then return end
    if not v then pcall(GL.MapaModoMazmorra.Cerrar) end
    pcall(GL.RefrescarModoMazmorra)
  end, pestana = "general" })

table.insert(GL.alIniciar, function()
  local f = CreateFrame("Frame")
  pcall(f.RegisterEvent, f, "PLAYER_ENTERING_WORLD")
  pcall(f.RegisterEvent, f, "ZONE_CHANGED_NEW_AREA")
  pcall(f.RegisterEvent, f, "QUEST_LOG_UPDATE")
  pcall(f.RegisterEvent, f, "PLAYER_DIFFICULTY_CHANGED")
  pcall(f.RegisterEvent, f, "UPDATE_INSTANCE_INFO")
  pcall(f.RegisterEvent, f, "ENCOUNTER_END")
  pcall(f.RegisterEvent, f, "BOSS_KILL")
  pcall(f.RegisterEvent, f, "CHAT_MSG_SYSTEM")
  -- 9.7.4: en WoW Forever un addon no puede escuchar el registro de combate (COMBAT_LOG_EVENT_UNFILTERED):
  -- el juego lo bloquea y sale ADDON_ACTION_FORBIDDEN. Además del fin de encuentro, se mira si tu objetivo muere.
  pcall(f.RegisterEvent, f, "PLAYER_TARGET_CHANGED")
  if f.RegisterUnitEvent then pcall(f.RegisterUnitEvent, f, "UNIT_HEALTH", "target") end
  -- 10.2.4: también las muertes que ve el juego, el cadáver bajo el ratón y lo que se saquea
  for _, e in ipairs({ "UNIT_DIED", "UPDATE_MOUSEOVER_UNIT", "LOOT_OPENED" }) do pcall(f.RegisterEvent, f, e) end
  local eventosEquipo = { PLAYER_EQUIPMENT_CHANGED=true, PLAYER_LEVEL_UP=true, SPELLS_CHANGED=true, PLAYER_TALENT_UPDATE=true, UPDATE_FACTION=true, SKILL_LINES_CHANGED=true, GET_ITEM_INFO_RECEIVED=true }
  for e in pairs(eventosEquipo) do pcall(f.RegisterEvent, f, e) end
  local pendienteEquipo = false
  local function RefrescarEquipo(id)
    if not actual then return end
    if id then
      local relevante = false
      local clave = actual.clave or actual.n
      local jefes = (GL.JefesVisibles976 and GL.JefesVisibles976(clave)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[clave]) or {}
      for _, j in ipairs(jefes) do
        for _, o in ipairs(j.botin or {}) do if o.id == id then relevante = true; break end end
        if relevante then break end
      end
      if not relevante then return end
    end
    if pendienteEquipo then return end
    pendienteEquipo = true
    local function Pintar()
      pendienteEquipo = false
      if actual then pcall(GL.RefrescarModoMazmorra) end
    end
    if C_Timer and type(C_Timer.After) == "function" and pcall(C_Timer.After, 0.5, Pintar) then return end
    Pintar()
  end
  f:SetScript("OnEvent", function(_, evento, a1, a2, a3, _, a5, a6)
    if eventosEquipo[evento] then
      if evento == "GET_ITEM_INFO_RECEIVED" then
        if EnteroPositivo(a1) and not (issecretvalue and issecretvalue(a2)) and a2 ~= false then RefrescarEquipo(a1) end
      else RefrescarEquipo() end
    elseif evento == "UNIT_HEALTH" or evento == "PLAYER_TARGET_CHANGED" then
      pcall(VerMuerto, "target")
    elseif evento == "UPDATE_MOUSEOVER_UNIT" then
      pcall(VerMuerto, "mouseover")
    elseif evento == "UNIT_DIED" then
      local npc = actual and Criatura(a1)
      if npc and not VARIOS[npc] then pcall(Matar, nil, nil, npc) end
    elseif evento == "LOOT_OPENED" then
      if (issecretvalue and issecretvalue(a2)) or a2 ~= true then pcall(VerBotin) end
    elseif evento == "ENCOUNTER_END" then
      if not (issecretvalue and issecretvalue(a5)) and (a5 == 1 or a5 == true) and EnteroPositivo(a1) then
        pcall(Matar, a2, a3, nil, a1)
        for _, u in ipairs(GL.CaidosEncuentro103(a6)) do pcall(Matar, u.n, a3, u.npc) end
      end
    elseif evento == "BOSS_KILL" then
      if EnteroPositivo(a1) then pcall(Matar, a2, nil, nil, a1) end
    elseif evento == "CHAT_MSG_SYSTEM" then
      pcall(ReinicioConfirmado, a1)
    elseif evento == "QUEST_LOG_UPDATE" then
      if actual then pcall(GL.RefrescarModoMazmorra) end
    else
      pcall(Mirar)
    end
  end)
  pcall(Mirar)
end)
