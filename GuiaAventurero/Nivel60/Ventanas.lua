-- Nivel60/Ventanas.lua (10.1.0 · F02): la Guía, la compacta y la franja al nivel 60.
-- Adaptadores sin tocar los archivos compartidos con el leveo (GuiaAventurero.lua, Opciones.lua, Interfaz.lua):
--   · Guía: una tarjeta más en GL.tarjetasGuia (objetivo activo, progreso, cambiar/quitar, sugerencias, volver a la ruta).
--   · Compacta: una capa encima del contenido del paso (la cabecera y la fila de iconos se quedan) con el objetivo.
--   · Franja: tras su refresco se cambian sus dos líneas; Mayús+clic ya no avanza pasos de la ruta.
-- Solo actúa en el estado "final60"; en "leveo" y "ruta60" todo queda como en la 10.0.1. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N, O = GL.N60, GL.N60.Obj
local V = {}
N.Ventanas = V
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS = "|cff8a8d99"
local COL_TIPO = { reputacion = "|cff4fc3f7", profesion = "|cffffb74d", oro = "|cffffd100", objeto = "|cffc27bff", otro = "|cffb4b4b8" }

local function Etiqueta(o) return (COL_TIPO[o and o.tipo] or GRIS) .. O.Etiqueta(o) .. "|r" end
local function Refrescar() if GL.Refrescar and GL.frame then pcall(GL.Refrescar) end end
local function Boton(padre, texto, f, ancho, alto, ayudaT, ayudaX)
  local b = GL.CrearBoton(padre, texto, f, nil, alto or 18)
  b:SetWidth(ancho or 70)
  if ayudaT and GL.Ayuda then GL.Ayuda(b, ayudaT, ayudaX) end
  return b
end
local function ColorBarra(barra, p)
  if p.estado == "hecho" then barra:SetStatusBarColor(0.12, 0.85, 0.35, 0.95)
  elseif p.estado == "desconocido" then barra:SetStatusBarColor(0.45, 0.45, 0.5, 0.95)
  else barra:SetStatusBarColor(0.25, 0.55, 0.95, 0.95) end
end
-- texto de estado además del color (accesibilidad): «hecho», «desconocido» o el porcentaje
local function TextoBarra(p)
  if p.estado == "hecho" then return L"Hecho" end
  if p.estado == "desconocido" then return L"Desconocido" end
  if p.frac then return math.floor(p.frac * 100) .. " %" end
  return L"Pendiente"
end

------------------------------------------------------------------------
-- N60-04: caché del progreso del objetivo activo. Se recalcula como mucho cada 0,5 s, o al momento si algo lo
-- invalida (cambios a mano: fijar, cambiar, quitar, hecho; eventos del juego que cambian oro, reputación,
-- profesiones, bolsas o equipo). La franja y la compacta pintan desde aquí: nada se consulta en cada fotograma.
------------------------------------------------------------------------
local INTERVALO = 0.5    -- como mucho una consulta cada 0,5 s por eventos del juego
local RESPALDO = 5       -- y una de seguridad cada 5 s por si el cliente no avisa de algún cambio
local cache = { sucio = true, pendiente = false, edad = 0, desde = nil }
local function Reloj() if GetTime then local ok, t = pcall(GetTime); if ok and type(t) == "number" then return t end end end
function V.Invalidar() cache.sucio = true end           -- cambio a mano: al momento
function V.Pendiente() cache.pendiente = true end       -- evento del juego: en cuanto pasen 0,5 s
-- dt: lo que avanzan los OnUpdate cuando el cliente no da GetTime (pruebas); con GetTime se usa el reloj
function V.Envejecer(dt) if type(dt) == "number" and dt > 0 and dt < 10 then cache.edad = cache.edad + dt end end
local function Caducada()
  if cache.sucio then return true end
  local t = Reloj()
  local edad = (t and cache.desde) and (t - cache.desde) or cache.edad
  if cache.pendiente then return edad >= INTERVALO end
  return edad >= RESPALDO
end
-- Devuelve el objetivo activo, su id y su progreso (cacheados)
local function ProgresoActivo(forzar)
  if forzar or Caducada() then
    local o, id = O.Activo()
    cache.o, cache.id = o, id
    cache.p = o and O.Progreso(o) or nil
    cache.titulo = o and O.Titulo(o) or nil
    cache.sucio, cache.pendiente, cache.edad, cache.desde = false, false, 0, Reloj()
    cache.gen = (cache.gen or 0) + 1
  end
  return cache.o, cache.id, cache.p, cache.titulo
end
V.ProgresoActivo = ProgresoActivo
V.Cache = cache

------------------------------------------------------------------------
-- Guía: tarjeta
------------------------------------------------------------------------
local t
local function CrearTarjeta(panel)
  t = CreateFrame("Frame", nil, panel, PLANTILLA)
  t.titulo = GL.Texto(t, "GameFontNormalSmall")
  t.titulo:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -7)
  t.ruta = Boton(t, L"Seguir la ruta", function() N.PonerModo("ruta") end, 100, 18, L"Seguir la ruta de leveo",
    L"Vuelve a la guía de leveo para terminar las misiones que te queden. Tu progreso no cambia. Puedes volver al modo nivel 60 desde esta tarjeta u Opciones.")
  t.ruta:SetPoint("TOPRIGHT", t, "TOPRIGHT", -4, -4)
  t.nombre = GL.Texto(t, "GameFontHighlight")
  t.nombre:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -26)
  if t.nombre.SetWordWrap then t.nombre:SetWordWrap(true) end
  if t.nombre.SetJustifyH then t.nombre:SetJustifyH("LEFT") end
  t.barra = GL.CrearBarra(t, 0.25, 0.55, 0.95)
  t.barra:SetHeight(14)
  t.detalle = GL.Texto(t, "GameFontHighlightSmall")
  if t.detalle.SetJustifyH then t.detalle:SetJustifyH("LEFT") end
  t.cambiar = Boton(t, L"Cambiar", function() O.Cambiar(); Refrescar() end, 70, 18, L"Cambiar", L"Pasa al siguiente objetivo pendiente.")
  t.quitar = Boton(t, L"Quitar", function() O.Quitar(); Refrescar() end, 60, 18, L"Quitar", L"Quita este objetivo de la lista. No cambia nada del juego.")
  t.hecho = Boton(t, L"Hecho", function() O.MarcarHecho(); Refrescar() end, 60, 18, L"Hecho", L"Marca como hecho un objetivo de texto (los demás se comprueban solos con el juego).")
  t.cuenta = GL.Texto(t, "GameFontDisableSmall")
  t.sug = {}
end

local function FilaSugerencia(i)
  local f = t.sug[i]
  if f then return f end
  f = CreateFrame("Frame", nil, t)
  f:SetHeight(20)
  f.texto = GL.Texto(f, "GameFontHighlightSmall")
  f.texto:SetPoint("LEFT", f, "LEFT", 0, 0)
  if f.texto.SetJustifyH then f.texto:SetJustifyH("LEFT") end
  if GL.UnaLinea then GL.UnaLinea(f.texto) end
  f.boton = Boton(f, L"Fijar", function(self) local s = self:GetParent().s; if s then O.Anadir(s.o, true); Refrescar() end end, 50, 18,
    L"Fijar objetivo", L"Lo añade a tus objetivos de nivel 60 y lo deja activo en la Guía, la compacta y la franja.")
  f.boton:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  f.texto:SetPoint("RIGHT", f.boton, "LEFT", -6, 0)
  t.sug[i] = f
  return f
end

local function Tarjeta(panel, y, ancho)
  if t then t:Hide() end
  local estado = N.Estado()
  if estado == "leveo" then return 0 end
  if not t then CrearTarjeta(panel) end
  t:SetParent(panel)
  local a = GL.COLOR.acento
  GL.Caja(t, GL.COLOR.caja, { a[1], a[2], a[3], 0.6 })
  for _, f in ipairs(t.sug) do f:Hide() end
  for _, r in ipairs({ t.nombre, t.barra, t.detalle, t.cambiar, t.quitar, t.hecho, t.cuenta }) do r:Hide() end
  -- R6: reservar espacio para la cabecera y el botón; calcular el alto real.
  local function AltoCabecera(txt)
    t.titulo:SetWidth(math.max(1, ancho - 124))
    t.titulo:SetText(txt)
    return math.max(26, 7 + GL.Alto(t.titulo, txt, 12, math.max(1, ancho - 124)) + 6)
  end
  local h
  if estado == "ruta60" then
    local cab = AltoCabecera(C.AMARILLO .. L"NIVEL 60 · SIGUIENDO LA RUTA" .. C.FIN)
    t.ruta.texto:SetText(L"Modo nivel 60")
    t.ruta.ayudaTitulo, t.ruta.ayudaTexto = L"Modo nivel 60", L"La Guía, la compacta y la franja enseñan tus objetivos de nivel 60. La ruta queda guardada tal cual."
    t.ruta:SetScript("OnClick", function() N.PonerModo("auto") end)
    t.detalle:ClearAllPoints()
    t.detalle:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -cab)
    t.detalle:SetWidth(ancho - 20)
    local txt = GRIS .. L"Sigues la ruta de leveo para terminar las misiones que te quedan. Nada se marca como hecho por estar al 60." .. "|r"
    t.detalle:SetText(txt); t.detalle:Show()
    h = cab + GL.Alto(t.detalle, txt, 12, ancho - 20) + 8
  else
    local cab = AltoCabecera(C.AMARILLO .. L"NIVEL 60 · OBJETIVO" .. C.FIN)
    t.ruta.texto:SetText(L"Seguir la ruta")
    t.ruta.ayudaTitulo = L"Seguir la ruta de leveo"
    t.ruta.ayudaTexto = L"Vuelve a la guía de leveo para terminar las misiones que te queden. Tu progreso no cambia. Puedes volver al modo nivel 60 desde esta tarjeta u Opciones."
    t.ruta:SetScript("OnClick", function() N.PonerModo("ruta") end)
    local o, _, p, titulo = ProgresoActivo()
    local yy = cab
    if o then
      local nombre = Etiqueta(o) .. "  " .. titulo
      t.nombre:ClearAllPoints(); t.nombre:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
      t.nombre:SetWidth(math.max(1, ancho - 20))
      t.nombre:SetText(nombre); t.nombre:Show()
      yy = yy + math.max(18, GL.Alto(t.nombre, nombre, 14, ancho - 20) + 4)
      t.barra:ClearAllPoints()
      t.barra:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
      t.barra:SetPoint("TOPRIGHT", t, "TOPRIGHT", -10, -yy)
      t.barra:SetValue(p.frac or (p.estado == "hecho" and 1) or 0)
      ColorBarra(t.barra, p)
      t.barra.texto:SetText(TextoBarra(p))
      t.barra:Show()
      yy = yy + 18
      t.detalle:ClearAllPoints()
      t.detalle:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
      t.detalle:SetWidth(ancho - 20)
      local txt = p.texto or ""
      t.detalle:SetText(txt); t.detalle:Show()
      yy = yy + math.max(12, GL.Alto(t.detalle, txt, 12, ancho - 20)) + 6
      t.cambiar:ClearAllPoints(); t.cambiar:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy); t.cambiar:Show()
      t.quitar:ClearAllPoints(); t.quitar:SetPoint("LEFT", t.cambiar, "RIGHT", 4, 0); t.quitar:Show()
      if o.tipo == "otro" then t.hecho:ClearAllPoints(); t.hecho:SetPoint("LEFT", t.quitar, "RIGHT", 4, 0); t.hecho:Show() end
      local pend, hechos = #O.Pendientes(), 0
      for _, x in ipairs(O.Todos()) do if x.o.hecho then hechos = hechos + 1 end end
      -- Recuento en su propia fila, sin invadir los tres botones.
      yy = yy + 22
      t.cuenta:ClearAllPoints(); t.cuenta:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
      t.cuenta:SetWidth(math.max(1, ancho - 20))
      local cuenta = pend .. L" pendientes · " .. hechos .. L" hechos"
      t.cuenta:SetText(cuenta); t.cuenta:Show()
      h = yy + math.max(12, GL.Alto(t.cuenta, cuenta, 12, ancho - 20)) + 8
    else
      t.detalle:ClearAllPoints()
      t.detalle:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
      t.detalle:SetWidth(ancho - 20)
      local txt = GRIS .. L"Sin objetivo activo. Elige uno de estos (salen de tu personaje) o escribe /ga objetivo y un texto." .. "|r"
      t.detalle:SetText(txt); t.detalle:Show()
      yy = yy + GL.Alto(t.detalle, txt, 12, ancho - 20) + 6
      local sug = O.Sugerencias(4)
      for i, s in ipairs(sug) do
        local f = FilaSugerencia(i)
        f.s = s
        f.texto:SetText(Etiqueta(s.o) .. "  " .. O.Titulo(s.o))
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
        f:SetPoint("TOPRIGHT", t, "TOPRIGHT", -10, -yy)
        f:Show()
        yy = yy + 22
      end
      if #sug == 0 then
        t.cuenta:ClearAllPoints(); t.cuenta:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -yy)
        t.cuenta:SetText(L"No hay sugerencias con los datos que da el juego ahora."); t.cuenta:Show()
        yy = yy + 16
      end
      h = yy + 6
    end
  end
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  t:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -y)
  t:SetHeight(h)
  t:Show()
  return h
end
table.insert(GL.tarjetasGuia, 1, Tarjeta)
V.Tarjeta = Tarjeta
V.TarjetaFrame = function() return t end

------------------------------------------------------------------------
-- Compacta: capa con el objetivo
------------------------------------------------------------------------
local capa
local ALTO_CAB = 28
local function CrearCapa(c)
  capa = CreateFrame("Frame", nil, c, PLANTILLA)
  capa:SetPoint("TOPLEFT", c, "TOPLEFT", 1, -ALTO_CAB)
  capa:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -1, 1)
  capa:SetFrameLevel((c.GetFrameLevel and c:GetFrameLevel() or 1) + 20)
  capa:EnableMouse(true)   -- lo de debajo (pasos de la ruta) no recibe clics
  capa.fondo = capa:CreateTexture(nil, "BACKGROUND")
  capa.fondo:SetAllPoints()
  -- 10.2.4: el objetivo en una tarjeta con los colores del tema, como en la guía de leveo
  capa.caja = CreateFrame("Frame", nil, capa, PLANTILLA)
  capa.caja:SetFrameLevel(capa:GetFrameLevel())
  capa.caja:SetPoint("TOPLEFT", capa, "TOPLEFT", 5, -1)
  capa.caja:SetPoint("BOTTOMRIGHT", capa, "BOTTOMRIGHT", -5, 31)
  local marca = capa.caja:CreateTexture(nil, "ARTWORK")
  marca:SetWidth(3)
  marca:SetPoint("TOPLEFT", capa.caja, "TOPLEFT", 0, 0)
  marca:SetPoint("BOTTOMLEFT", capa.caja, "BOTTOMLEFT", 0, 0)
  GL.PorTema(function()
    local f = GL.COLOR.fondo
    capa.fondo:SetColorTexture(f[1], f[2], f[3], 1)
    GL.Caja(capa.caja, GL.COLOR.caja, GL.COLOR.cajaBorde)
    marca:SetColorTexture(GL.TonoMarca103())
  end)
  capa.nombre = GL.Texto(capa, "GameFontHighlightSmall")
  capa.nombre:SetPoint("TOPLEFT", capa, "TOPLEFT", 14, -7)
  capa.nombre:SetPoint("RIGHT", capa, "RIGHT", -12, 0)
  if capa.nombre.SetJustifyH then capa.nombre:SetJustifyH("LEFT") end
  if GL.UnaLinea then GL.UnaLinea(capa.nombre) end
  capa.barra = GL.CrearBarra(capa, 0.25, 0.55, 0.95)
  capa.barra:SetHeight(12)
  capa.barra:SetPoint("TOPLEFT", capa, "TOPLEFT", 14, -22)
  capa.barra:SetPoint("TOPRIGHT", capa, "TOPRIGHT", -12, -22)
  capa.detalle = GL.Texto(capa, "GameFontHighlightSmall")
  capa.detalle:SetPoint("TOPLEFT", capa, "TOPLEFT", 14, -40)
  capa.detalle:SetPoint("RIGHT", capa, "RIGHT", -12, 0)
  if capa.detalle.SetJustifyH then capa.detalle:SetJustifyH("LEFT") end
  if capa.detalle.SetMaxLines then pcall(capa.detalle.SetMaxLines, capa.detalle, 2) end
  capa.cambiar = Boton(capa, L"Cambiar", function() O.Cambiar(); V.Aplicar() end, 92, 20, L"Cambiar", L"Pasa al siguiente objetivo pendiente.")
  capa.quitar = Boton(capa, L"Quitar", function() O.Quitar(); V.Aplicar() end, 92, 20, L"Quitar", L"Quita este objetivo de la lista.")
  capa.guia = Boton(capa, L"Elegir", function()
    if GL.PonerTamano then GL.PonerTamano("completo") end
    if GL.AbrirModo then pcall(GL.AbrirModo, "guia") end
  end, 98, 20, L"Elegir objetivo", L"Abre la Guía: allí eliges, cambias o quitas tus objetivos de nivel 60.")
  capa.cambiar:SetPoint("BOTTOMLEFT", capa, "BOTTOMLEFT", 5, 6)
  capa.quitar:SetPoint("LEFT", capa.cambiar, "RIGHT", 3, 0)
  capa.guia:SetPoint("LEFT", capa.quitar, "RIGHT", 3, 0)
  capa:Hide()
end

local ALTO_CAPA = 104
-- Lo de la ruta que queda debajo de la capa se oculta (si no, al encoger la compacta asoma por debajo, sobre la
-- fila de iconos) y se vuelve a enseñar tal cual al salir del modo nivel 60.
local ocultos = {}
local function PiezasRuta(c)
  local l = {}
  for _, b in ipairs(c.pie or {}) do l[#l + 1] = b end
  for _, f in ipairs(c.lineasC or {}) do l[#l + 1] = f end
  for _, k in ipairs({ "tarjeta", "ruta", "rutaTexto", "tiempo" }) do if c[k] then l[#l + 1] = c[k] end end
  return l
end
local function OcultarRuta(c)
  for _, r in ipairs(PiezasRuta(c)) do
    if r.IsShown and r:IsShown() then r:Hide(); ocultos[r] = true end
  end
end
local function DevolverRuta()
  for r in pairs(ocultos) do if r.Show then r:Show() end end
  wipe(ocultos)
end
V.DevolverRuta = DevolverRuta
local function AplicarCompacta()
  local c = _G.GuiaAventureroCompacto
  if not c then return end
  if not N.Activo() then
    if capa and capa:IsShown() then capa:Hide() end
    if next(ocultos) then DevolverRuta() end
    return
  end
  if not capa then CrearCapa(c) end
  OcultarRuta(c)
  if c.titulo then
    local nivel = N.Nivel() or 60
    c.titulo:SetText(C.AMARILLO .. L"Nivel 60" .. C.FIN .. GRIS .. L"  ·  objetivos|r")
    if c.nivel then c.nivel:SetText(tostring(nivel)) end
  end
  local o, _, p, titulo = ProgresoActivo()
  if o then
    capa.nombre:SetText(Etiqueta(o) .. "  " .. titulo)
    capa.barra:SetValue(p.frac or (p.estado == "hecho" and 1) or 0)
    ColorBarra(capa.barra, p)
    capa.barra.texto:SetText(TextoBarra(p))
    capa.barra:Show()
    capa.detalle:ClearAllPoints()
    capa.detalle:SetPoint("TOPLEFT", capa, "TOPLEFT", 14, -40); capa.detalle:SetPoint("RIGHT", capa, "RIGHT", -12, 0)
    capa.detalle:SetText(p.texto or "")
    capa.cambiar:Show(); capa.quitar:Show()
    capa.guia:ClearAllPoints(); capa.guia:SetPoint("LEFT", capa.quitar, "RIGHT", 3, 0)
    capa.guia:SetWidth(98); capa.guia.texto:SetText(L"Guía")
  else
    capa.nombre:SetText(GRIS .. L"Sin objetivo de nivel 60" .. "|r")
    capa.barra:Hide()
    capa.detalle:ClearAllPoints()
    capa.detalle:SetPoint("TOPLEFT", capa, "TOPLEFT", 14, -22); capa.detalle:SetPoint("RIGHT", capa, "RIGHT", -12, 0)
    capa.detalle:SetText(GRIS .. L"Elige uno en la Guía: reputación, profesión, oro, equipo u otro." .. "|r")
    capa.cambiar:Hide(); capa.quitar:Hide()
    capa.guia:ClearAllPoints(); capa.guia:SetPoint("BOTTOMLEFT", capa, "BOTTOMLEFT", 5, 6)
    capa.guia:SetWidth(288); capa.guia.texto:SetText(L"Elegir")
  end
  capa:Show()
  local alto = ALTO_CAB + (o and ALTO_CAPA or 84)
  if c.GetHeight and math.abs((c:GetHeight() or 0) - alto) > 0.5 then c:SetHeight(alto) end
end
V.AplicarCompacta = AplicarCompacta
V.Capa = function() return capa end

------------------------------------------------------------------------
-- Franja
------------------------------------------------------------------------
local franjaLista = false
local textosF = { gen = nil }
local function TextosFranja()
  local o, _, p, titulo = ProgresoActivo()
  if textosF.gen == cache.gen and textosF.ingles == GL.ingles then return textosF[1], textosF[2], textosF[3] end
  local l1 = C.AMARILLO .. L"Nivel 60" .. C.FIN .. GRIS .. L"  ·  objetivo|r"
  local l2, d
  if not o then l2, d = GRIS .. L"Sin objetivo: elige uno en la Guía" .. "|r", ""
  else l2, d = Etiqueta(o) .. "  " .. titulo, (p.estado == "hecho" and "|cff40d959" or "|cff9ec9ff") .. TextoBarra(p) .. "|r" end
  textosF[1], textosF[2], textosF[3], textosF.gen, textosF.ingles = l1, l2, d, cache.gen, GL.ingles
  return l1, l2, d
end
local function AplicarFranja()
  local fr = _G.GuiaAventureroFranja
  if not fr or not fr:IsShown() or not N.Activo() then return end
  local l1, l2, d = TextosFranja()
  if fr.linea1 and fr.linea1:GetText() ~= l1 then fr.linea1:SetText(l1) end
  if fr.linea2 and fr.linea2:GetText() ~= l2 then fr.linea2:SetText(l2) end
  if fr.dist and fr.dist:GetText() ~= d then fr.dist:SetText(d) end
  if fr.nivel then fr.nivel:SetText(tostring(N.Nivel() or 60)) end
  fr.destino = nil   -- sin distancia residual al último paso
end
V.AplicarFranja = AplicarFranja

local function PrepararFranja()
  local fr = _G.GuiaAventureroFranja
  if not fr or franjaLista then return end
  franjaLista = true
  -- cada fotograma solo se vuelven a poner los textos guardados (por si la franja de la ruta los pisa);
  -- el progreso se consulta como mucho cada 0,5 s (ProgresoActivo)
  fr:HookScript("OnUpdate", function(_, dt) V.Envejecer(dt); if N.Activo() then AplicarFranja() end end)
  fr:HookScript("OnShow", function() if N.Activo() then AplicarFranja() end end)
  local clic, entrar = fr:GetScript("OnClick"), fr:GetScript("OnEnter")
  fr:SetScript("OnClick", function(self, ...)
    if N.Activo() then
      -- al 60: el clic abre la ventana completa en la Guía; Mayús+clic ya no avanza pasos de la ruta
      if GL.PonerTamano then GL.PonerTamano("completo") end
      if GL.AbrirModo then pcall(GL.AbrirModo, "guia") end
      return
    end
    if clic then return clic(self, ...) end
  end)
  fr:SetScript("OnEnter", function(self, ...)
    if not N.Activo() then if entrar then return entrar(self, ...) end return end
    if not GameTooltip then return end
    local o, _, p, titulo = ProgresoActivo()
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:SetText(L"Nivel 60 · objetivo", 1, 0.82, 0)
    if o then
      GameTooltip:AddLine(titulo, 1, 1, 1, true)
      if p.texto and p.texto ~= "" then GameTooltip:AddLine(p.texto, 0.8, 0.8, 0.8, true) end
    else
      GameTooltip:AddLine(L"Sin objetivo activo.", 0.8, 0.8, 0.8, true)
    end
    GameTooltip:AddLine(L"Clic: Guía, para elegir o cambiar el objetivo.", 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
end

------------------------------------------------------------------------
-- Conexión
------------------------------------------------------------------------
local compactaLista = false
local function PrepararCompacta()
  local c = _G.GuiaAventureroCompacto
  if not c or compactaLista then return end
  compactaLista = true
  c:HookScript("OnShow", function() pcall(AplicarCompacta) end)
  -- la compacta se repinta en sus propios eventos: se vuelve a poner la capa (como mucho dos veces por segundo)
  local espera = 0
  c:HookScript("OnUpdate", function(_, dt)
    V.Envejecer(dt)
    espera = espera + (dt or 0)
    if espera >= 0.5 then espera = 0; if N.Activo() then pcall(AplicarCompacta) end end
  end)
end

function V.Aplicar()
  PrepararCompacta(); PrepararFranja()
  pcall(AplicarCompacta)
  pcall(AplicarFranja)
end

-- Al salir del modo nivel 60 (subir el nivel no baja, pero sí elegir «Seguir la ruta»): todo vuelve a la 10.0.1
local function AlCambiarEstado(nuevo, anterior)
  if nuevo == "final60" then V.Aplicar(); return end
  if capa then capa:Hide() end
  DevolverRuta()
  local fr = _G.GuiaAventureroFranja
  if anterior == "final60" and fr and fr:IsShown() and fr:GetScript("OnShow") then
    pcall(fr:GetScript("OnShow"), fr)   -- la franja olvida su caché y repinta el paso
  end
  if anterior == "final60" then Refrescar() end
end
table.insert(N.alCambiar, function(...) V.Invalidar(); return AlCambiarEstado(...) end)
-- cambios a mano: al momento, sin esperar al intervalo
table.insert(O.alCambiar, function() V.Invalidar(); V.Aplicar(); Refrescar() end)
-- eventos del juego que cambian el progreso: la próxima vez que se pinte, se recalcula
local evV = CreateFrame("Frame")
for _, e in ipairs({ "UPDATE_FACTION", "PLAYER_MONEY", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "GET_ITEM_INFO_RECEIVED" }) do
  if GL.EventoOpcional then GL.EventoOpcional(evV, e) else pcall(evV.RegisterEvent, evV, e) end
end
evV:SetScript("OnEvent", function() V.Pendiente() end)
table.insert(GL.alIniciar, function() V.Aplicar() end)
table.insert(GL.trasRefrescar, function() V.Aplicar() end)
