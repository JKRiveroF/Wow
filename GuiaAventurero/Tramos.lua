-- Tramos.lua: el nombre de cada tramo («Nivel 54–56») y las zonas que recorre, en orden, con la del paso actual marcada.
-- Las zonas salen de los pasos de la ruta base en su orden de visita, sin repetir. Si el itinerario te lleva a otra zona por
-- misiones opcionales, esa zona se añade al llegar, detrás de la que dejas. El campo titulo de las secciones no cambia.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L
local C = GL.colores
local SEP = " · "

local function DB() return GuiaAventureroDB or {} end
local function Num(v) v = (GL.Seguro and GL.Seguro(v)) or v; return type(v) == "number" and v or nil end

-- «Nivel 54–56»; las rutas propias (Editor.lua) conservan el nombre que les puso el jugador.
function GL.TituloTramo(s)
  if type(s) ~= "table" then return "" end
  if (GL.RUTA and GL.RUTA.propia) or not s.min or not s.max then return tostring(s.titulo or "") end
  return L"Nivel " .. s.min .. "–" .. s.max
end

------------------------------------------------------------------------
-- Zonas de un tramo: una vez por ruta y sección. La clave es el nombre original, igual en los dos idiomas.
------------------------------------------------------------------------
local cache = {}
GL._tramosCalculados = 0   -- pruebas
local function ClaveZona(w)
  local z = type(w) == "table" and (w.zonaOriginalR11 or w.z)
  return type(z) == "string" and z ~= "" and z or nil
end
local function Nombre(clave) return GL.ZonaDestinoGuiaR11 and GL.ZonaDestinoGuiaR11({ z = clave }) or clave end
local function ZonasBase(n)
  local r = GL.RUTA
  if cache.ruta ~= r or cache.secciones ~= (r and r.secciones) then cache = { ruta = r, secciones = r and r.secciones } end
  local pasos = r and r.secciones and r.secciones[n] and r.secciones[n].pasos
  if not pasos then return {}, {} end
  local e = cache[n]
  if not e or r.propia then   -- una ruta propia se puede editar
    e = { lista = {}, vistas = {} }
    for _, i in ipairs(GL.PasosDeSeccion(n)) do
      for _, w in ipairs((pasos[i] and pasos[i].wp) or {}) do
        local k = ClaveZona(w)
        if k and not e.vistas[k] then e.vistas[k] = true; e.lista[#e.lista + 1] = k end
      end
    end
    cache[n] = e
    GL._tramosCalculados = GL._tramosCalculados + 1
  end
  return e.lista, e.vistas
end

-- El tramo en el que vas: en una misión opcional, el de la ruta base al que vuelves.
local function Tramo() return (GL.SeccionTramo and GL.SeccionTramo()) or DB().seccion end
function GL.TramoActual()
  local n = Tramo()
  return GL.RUTA and GL.RUTA.secciones and GL.RUTA.secciones[n], n
end
-- Puesto de un paso en el orden de visita de su sección; nil si es opcional.
function GL.PuestoDe(s, p)
  if not (GL.RUTA and GL.RUTA.secciones and GL.RUTA.secciones[s]) then return nil end
  for k, i in ipairs(GL.PasosDeSeccion(s)) do if i == p then return k end end
end
-- Cuántos pasos te lleva un compañero (negativo si va por detrás); nil si uno de los dos está en una opcional.
function GL.DistanciaPasos(s, p)
  if s == DB().seccion and p == DB().paso then return 0 end
  local suyo, mio = GL.PuestoDe(s, p), GL.PuestoDe(DB().seccion, DB().paso)
  return s == DB().seccion and suyo and mio and suyo - mio or nil
end
-- Sección y puesto en su orden de visita: por dónde vas del tramo (en una opcional, el paso base al que vuelves).
function GL.PuestoTramo()
  local n, s, i = Tramo(), DB().seccion, DB().paso or 1
  if s ~= n or (GL.RUTA.secciones[s].pasos[i] or {}).extra then s, i = GL.BaseDespues(s, i) end
  if s ~= n then return n, 1 end
  for k, j in ipairs(GL.PasosDeSeccion(n)) do if j == i then return n, k end end
  return n, 1
end
local function ZonaActual()
  local d = GL.DestinoActual and GL.DestinoActual()
  local k = ClaveZona(d)
  if k then return k end
  local _, p = GL.PasoActual()
  for _, w in ipairs((p and p.wp) or {}) do k = k or ClaveZona(w) end
  return k
end

-- Nombres de las zonas del tramo n, en orden, y la posición de la actual (solo en el tramo en el que vas).
function GL.ZonasTramo(n)
  local lista, vistas = ZonasBase(n)
  local claves, actual = lista, nil
  if n == Tramo() then
    actual = ZonaActual()
    local st = GL.ItinerarioActivo and GL.ItinerarioActivo() and DB().itinerario
    if type(st) == "table" then
      if st.desviosTramo ~= n or type(st.desvios) ~= "table" then st.desviosTramo, st.desvios, st.zonaTramo = n, {}, nil end
      -- desvios: zona añadida y zona tras la que va, de dos en dos. Solo se recuerdan los de misiones; el sitio donde
      -- subir de nivel mientras esperas se enseña y ya está.
      local desvios, nueva = st.desvios, actual and not vistas[actual]
      for i = 1, #desvios, 2 do if desvios[i] == actual then nueva = false end end
      if nueva then
        if not st.extra then desvios = { unpack(desvios) } end
        desvios[#desvios + 1] = actual; desvios[#desvios + 1] = st.zonaTramo or ""
      else st.zonaTramo = actual or st.zonaTramo end
      if nueva and st.extra then st.zonaTramo = actual end
      actual = actual or st.zonaTramo
      if #desvios > 0 then
        claves = { unpack(lista) }
        for i = 1, #desvios, 2 do
          local tras = 0
          for j, k in ipairs(claves) do if k == desvios[i + 1] then tras = j end end
          table.insert(claves, tras + 1, desvios[i])
        end
      end
    end
  end
  local nombres, k = {}, nil
  for i, z in ipairs(claves) do nombres[i] = Nombre(z); if z == actual then k = i end end
  return nombres, k
end

-- Todas las zonas en una línea de texto, para ayudas y resúmenes.
function GL.TextoZonas(n, marcar)
  local l, k = GL.ZonasTramo(n)
  if marcar and k then l[k] = C.AMARILLO .. "> " .. l[k] .. C.FIN end
  return table.concat(l, SEP)
end

------------------------------------------------------------------------
-- Pintar las zonas en el hueco que hay
------------------------------------------------------------------------
local function Medir(fs, t)
  fs:SetText(t)
  local f = fs.GetUnboundedStringWidth or fs.GetStringWidth
  return Num(f and f(fs)) or 0
end
-- Reparte los trozos en líneas de hasta ancho; nil si hacen falta más de maximo.
local function Lineas(trozos, sep, ancho, maximo)
  local lineas, usado = { {} }, 0
  for _, t in ipairs(trozos) do
    local l = lineas[#lineas]
    local w = t.w + (#l > 0 and sep or 0)
    if #l > 0 and usado + w > ancho then
      if #lineas == maximo then return nil end
      l = {}; lineas[#lineas + 1] = l
      usado, w = 0, t.w
    end
    l[#l + 1] = t.t
    usado = usado + w
    if usado > ancho and #trozos > 1 then return nil end
  end
  for i, l in ipairs(lineas) do lineas[i] = table.concat(l, C.GRIS .. SEP .. C.FIN) end
  return lineas
end
-- Escribe en fs las zonas del tramo n sin pasar de maximo líneas. Si no caben, se quitan las más alejadas de la actual y se
-- dice cuántas faltan (+2). Solo mide cuando cambia algo; devuelve el número de líneas.
function GL.PintarZonas(fs, n, ancho, maximo)
  local l, k = GL.ZonasTramo(n)
  local _, tam = fs:GetFont()
  local clave = table.concat(l, "|") .. "#" .. (k or 0) .. "#" .. math.floor(ancho) .. "#" .. tostring(tam)
  if fs._zonasGA == clave then return fs._lineasGA end
  fs._pintadasGA = (fs._pintadasGA or 0) + 1   -- pruebas
  local sep = Medir(fs, "a" .. SEP .. "a") - Medir(fs, "aa")
  local trozos = {}
  for i, z in ipairs(l) do
    local t = i == k and "> " .. z or z
    trozos[i] = { t = (i == k and C.AMARILLO or C.GRIS) .. t .. C.FIN, w = Medir(fs, t) }
  end
  local a, b, centro = 1, #l, k or 1
  local lineas
  while true do
    local v = {}
    if a > 1 then local t = "+" .. (a - 1); v[1] = { t = C.GRIS .. t .. C.FIN, w = Medir(fs, t) } end
    for i = a, b do v[#v + 1] = trozos[i] end
    if b < #l then local t = "+" .. (#l - b); v[#v + 1] = { t = C.GRIS .. t .. C.FIN, w = Medir(fs, t) } end
    lineas = Lineas(v, sep, ancho, maximo)
    if lineas or a >= b then lineas = lineas or { trozos[a] and trozos[a].t or "" }; break end
    if centro - a >= b - centro then a = a + 1 else b = b - 1 end
  end
  if #l == 0 then lineas = {} end
  fs:SetText(table.concat(lineas, "\n"))
  fs._zonasGA, fs._lineasGA = clave, #lineas
  return #lineas
end

-- Ayuda al pasar el ratón, sin quitar el clic ni el arrastre a la ventana de debajo.
function GL.AyudaTramo(padre, fs)
  local f = CreateFrame("Frame", nil, padre)
  f:SetPoint("TOPLEFT", fs, "TOPLEFT", 0, 0)
  f:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", 0, 0)
  if not (f.SetMouseMotionEnabled and f.SetMouseClickEnabled) then return f end
  f:SetMouseClickEnabled(false)
  f:SetMouseMotionEnabled(true)
  f:SetScript("OnEnter", function(self)
    local s, n = GL.TramoActual()
    if not s or not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetText(GL.TituloTramo(s), 1, 0.82, 0)
    local l, k = GL.ZonasTramo(n)
    for i, z in ipairs(l) do
      if i == k then GameTooltip:AddLine("> " .. z, 1, 0.82, 0) else GameTooltip:AddLine(z, 0.75, 0.75, 0.8) end
    end
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  return f
end

-- Ventana principal: hasta dos líneas bajo el título. Lo que va debajo baja lo justo. Devuelve el alto que ocupan.
local ALTO_LINEA = 13
function GL.CabeceraTramo(ui, ancho)
  local s, n = GL.TramoActual()
  local panel = ui.panelGuia
  if not s or not panel then return 0 end
  ui.zona:SetText(GL.TituloTramo(s))
  if not ui.zonasTramo then
    ui.zonasTramo = GL.Texto(panel, "GameFontHighlightSmall")
    ui.zonasTramo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -20)
    ui.zonasTramo:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -58, -20)
    if ui.zonasTramo.SetWordWrap then ui.zonasTramo:SetWordWrap(true) end
    ui.zonasAyuda = GL.AyudaTramo(panel, ui.zonasTramo)
  end
  local tam = GL.EscalarFuente and GL.EscalarFuente(ui.zonasTramo, 10) or 10
  local lineas = GL.PintarZonas(ui.zonasTramo, n, math.max(60, ancho - 60), 2)
  GL.Mostrar(ui.zonasTramo, lineas > 0)
  local alto = lineas == 0 and 0 or lineas * (ALTO_LINEA + math.max(0, (Num(tam) or 10) - 10)) + 2
  if ui.altoZonas ~= alto then
    ui.altoZonas = alto
    ui.niveles:ClearAllPoints()
    ui.niveles:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -20 - alto)
    ui.niveles:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -58, -20 - alto)
    ui.progreso:ClearAllPoints()
    ui.progreso:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -36 - alto)
    ui.progreso:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -36 - alto)
    ui.nav[1]:ClearAllPoints()
    ui.nav[1]:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -55 - alto)
  end
  return alto
end
