-- Opciones.lua: panel de opciones, modo compacto y botón del minimapa. Creado por JKRiveroF.
-- Usa lo que exporta GuiaAventurero.lua en la tabla del addon (GL).

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local ICONO_OPCIONES = "Interface\\Icons\\INV_Misc_Gear_01"
local ICONO_COMPACTO = "Interface\\Icons\\INV_Misc_Note_02"

local compacto, boton                 -- ventana compacta y botón del minimapa
local controles = {}                  -- deslizadores y casillas del panel de opciones
local scrollOp, hijoOp, barraOp       -- las opciones bajan con la rueda si la ventana es pequeña
local altoOpciones = 0

local function DB() return GuiaAventureroDB end

------------------------------------------------------------------------
-- Aplicar escala, transparencia y bloqueo
------------------------------------------------------------------------
local function AplicarFondo(f)
  if f and f.SetBackdropColor then
    local c = GL.COLOR.fondo
    f:SetBackdropColor(c[1], c[2], c[3], c[4])   -- 9.0: la transparencia de toda la ventana sustituye a la opacidad del fondo
  end
end

local function Aplicar()
  local db = DB()
  if GL.frame then
    GL.EscalaVisibleR10(GL.frame, db.escala or 1)
    AplicarFondo(GL.frame)
  end
  if compacto then
    GL.EscalaVisibleR10(compacto, db.escala or 1)
    AplicarFondo(compacto)
  end
  if GL.franja then GL.EscalaVisibleR10(GL.franja, db.escala or 1) end
  if GL.flecha then GL.EscalaVisibleR10(GL.flecha, db.escalaFlecha or 1); if GL.FlechaAlPixel then GL.FlechaAlPixel() end end
  if GL.AplicarTransparencia then GL.AplicarTransparencia() end
end
GL.AplicarAjustes = Aplicar
-- No modificar preferencias al cambiar la resolución o la escala global.
local eventosEscala = CreateFrame("Frame")
GL.Evento(eventosEscala, "DISPLAY_SIZE_CHANGED")
GL.Evento(eventosEscala, "UI_SCALE_CHANGED")
eventosEscala:SetScript("OnEvent", function()
  if type(DB()) == "table" and GL.frame then Aplicar() end
end)

-- 9.0: transparencia de toda la ventana (texto y cajas incluidos) para ver el juego que hay detrás.
-- Con «opaca al pasar el ratón», se ve entera mientras el ratón está encima.
function GL.AplicarTransparencia()
  local db = DB()
  if type(db) ~= "table" then return end
  local a = tonumber(db.alphaVentana) or 1
  for _, f in pairs({ GL.frame, compacto, GL.franja, _G.GuiaAventureroModoMazmorra }) do
    if f and f.SetAlpha then
      local encima = a < 1 and db.alphaRaton ~= false and f:IsShown() and MouseIsOver and MouseIsOver(f)
      f:SetAlpha(encima and 1 or a)
    end
  end
end
local relojAlpha, esperaAlpha = GL.MarcoInicio(CreateFrame("Frame")), 0
relojAlpha:SetScript("OnUpdate", function(_, dt)   -- mira si el ratón entra o sale de la ventana
  esperaAlpha = esperaAlpha + (dt or 0)
  if esperaAlpha < 0.15 then return end
  esperaAlpha = 0
  if type(DB()) == "table" and (tonumber(DB().alphaVentana) or 1) < 1 then GL.AplicarTransparencia() end
end)   -- 7.1: el tema Pergamino repinta el fondo con la opacidad elegida

------------------------------------------------------------------------
-- Modo compacto: una ventana pequeña con el paso actual y lo que viene
-- 10.0.1 (Quini): rediseño con estilo propio (10.0.1/propuesta/guia-leveo-10.0.1-v2.png).
--  · Cabecera: nivel, zona, niveles y paso; Abrir (ventana completa) y Franja.
--  · Barrita de XP de 4 px (los datos salen al pasar el ratón).
--  · Línea de tiempo: lo entregado del paso (verde), la tarjeta dorada del destino de la flecha (con una
--    barra por objetivo y la distancia) y debajo el resto del paso y «Luego» con los pasos siguientes.
--  · Abajo: Atrás · Mi nivel · Siguiente · ? y la barra de la ruta.
-- Es la misma ventana de siempre (GuiaAventureroCompacto): no cambian la posición guardada ni los datos.
------------------------------------------------------------------------
local ANCHO_C = 300
local MAX_LINEAS_C = 7          -- líneas de la lista, sin contar la tarjeta
local MAX_HECHAS_C = 2          -- entregadas que se ven arriba
local MAX_OBJ_C = 3             -- objetivos con barra en la tarjeta
local BLANCO8 = "Interface\\Buttons\\WHITE8X8"
local MARCA_OK = "Interface\\RaidFrame\\ReadyCheck-Ready"
local ETQ = { A = "COGER", C = "HACER", T = "ENTREGAR", IR = "IR", ENTREGADA = "ENTREGADA", LUEGO = "LUEGO" }
local COLC = { A = "|cffffd100", C = "|cff5ab4ff", T = "|cff4ade80", IR = "|cffa48cff", ENTREGADA = "|cff4a9a4a",
  LUEGO = "|cff8a8d99", nombre = "|cffffe3a0", gris = "|cff8a8d99", claro = "|cffd0d2dc", dist = "|cff40d959" }

local function Fuente(fs, tam)
  if not (fs and fs.GetFont) then return end
  local f, _, o = fs:GetFont()
  if f then pcall(fs.SetFont, fs, f, tam, o) end
end

local function SinColor(t)
  t = tostring(t or "")
  return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("\n", " "))
end

-- Primera frase del paso, corta («Luego»)
local function Corto(p, max)
  local t = SinColor(p and p.t)
  t = t:gsub("%[(.-)%]", "%1"):gsub("<(.-)>", "%1")
  local frase = t:match("^(.-[%.:;])%s") or t
  frase = frase:gsub("[%.:;]$", "")
  max = max or 70
  if #frase > max then frase = (frase:sub(1, max):match("^(.*)%s") or GL.Cortar(frase, max)) .. "..." end
  return frase
end

-- Objetivos de una misión según el registro de misiones: { texto, hechos, total }
local function ObjetivosAPI(q)
  if not (q and C_QuestLog and C_QuestLog.GetQuestObjectives) then return nil end
  local ok, lista = pcall(C_QuestLog.GetQuestObjectives, q)
  if not ok then return nil end
  if GL.Seguro then lista = GL.Seguro(lista) end
  if type(lista) ~= "table" then return nil end
  local res = {}
  for _, o in ipairs(lista) do
    if GL.Seguro then o = GL.Seguro(o) end
    if type(o) == "table" then
      local h, n, tx = o.numFulfilled, o.numRequired, o.text
      if GL.Seguro then h, n, tx = GL.Seguro(h), GL.Seguro(n), GL.Seguro(tx) end
      h, n = tonumber(h), tonumber(n)
      if h and n and h == h and n == n and h >= 0 and n > 0 and h < math.huge and n < math.huge then
        tx = type(tx) == "string" and tx or ""
        tx = tx:gsub("^%s*%d+%s*/%s*%d+%s*", ""):gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", "")
        table.insert(res, { t = tx, h = math.min(h, n), n = n })
      end
    end
  end
  return #res > 0 and res or nil
end

local function AyudaLinea(self)
  if not (GameTooltip and self.ayudaT) then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(self.ayudaT, 1, 0.82, 0)
  if self.ayudaX and self.ayudaX ~= "" then GameTooltip:AddLine(self.ayudaX, 1, 1, 1, true) end
  if self.fila and self.fila.d then
    GameTooltip:AddLine(L"Clic en una fila: la flecha va allí. Mayús+clic: enlazar la misión en el chat.", 0.6, 0.6, 0.65, true)
  end
  GameTooltip:Show()
end
local function CerrarAyuda() if GameTooltip then GameTooltip:Hide() end end

local function PulsarLinea(self)
  local r = self.fila
  if not (r and r.d) then return end
  if IsShiftKeyDown and IsShiftKeyDown() and r.d.q and GL.EnlazarMision and GL.EnlazarMision(r.d) then return end
  if GL._LlevarFila then GL._LlevarFila(r) end
end

-- Una línea de la lista (se crean al necesitarlas y se reutilizan)
local function LineaC(i)
  local f = compacto.lineasC[i]
  if f then return f end
  f = CreateFrame("Button", nil, compacto)
  f:SetHeight(18)
  local fondo = f:CreateTexture(nil, "BACKGROUND")   -- 10.2.4: filas como las de la ventana grande
  fondo:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  fondo:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 1)
  fondo:SetColorTexture(0.21, 0.23, 0.30, i % 2 == 0 and 0.35 or 0.23)
  local brillo = f:CreateTexture(nil, "HIGHLIGHT")
  brillo:SetAllPoints()
  brillo:SetColorTexture(1, 1, 1, 0.06)
  f.punto = f:CreateTexture(nil, "ARTWORK")
  f.punto:SetWidth(5); f.punto:SetHeight(5)
  f.punto:SetPoint("LEFT", f, "LEFT", 7, 0)
  f.punto:SetTexture(BLANCO8)
  f.punto:SetAlpha(0)   -- 10.2.4: en su sitio, el dibujo de lo que toca
  f.dibujo = f:CreateTexture(nil, "ARTWORK")
  f.dibujo:SetSize(13, 13)
  f.dibujo:SetPoint("LEFT", f, "LEFT", 3, 0)
  f.ok = f:CreateTexture(nil, "OVERLAY")
  f.ok:SetWidth(11); f.ok:SetHeight(11)
  f.ok:SetPoint("CENTER", f.punto, "CENTER", 0, 0)
  f.ok:SetTexture(MARCA_OK)
  f.etq = GL.Texto(f, "GameFontNormalSmall")
  f.etq:SetPoint("LEFT", f, "LEFT", 18, 0)
  f.etq:SetWidth(56)
  GL.UnaLinea(f.etq)
  Fuente(f.etq, 9)
  f.texto = GL.Texto(f, "GameFontHighlightSmall")
  f.etq:Hide()   -- 10.2.4: lo dice el dibujo
  f.texto:SetPoint("LEFT", f, "LEFT", 22, 0)
  f.texto:SetPoint("RIGHT", f, "RIGHT", -2, 0)
  GL.UnaLinea(f.texto)
  f.texto.icono = f.punto
  f:SetScript("OnClick", PulsarLinea)
  f:SetScript("OnEnter", AyudaLinea)
  f:SetScript("OnLeave", CerrarAyuda)
  compacto.lineasC[i] = f
  return f
end

local function PintarLinea(i, y, tipo, texto, fila, ayudaT, ayudaX)
  local f = LineaC(i)
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", compacto, "TOPLEFT", 6, -y)
  f:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -6, -y)
  local hecha = tipo == "ENTREGADA"
  if hecha then
    f.punto:SetVertexColor(0, 0, 0, 0); f.ok:Show()
  else
    if tipo == "LUEGO" then f.punto:SetVertexColor(0.35, 0.39, 0.50, 1) else f.punto:SetVertexColor(GL.TonoMarca103()) end
    f.ok:Hide()
  end
  GL.Mostrar(f.dibujo, not hecha)
  if not hecha then GL.PonerTipo103(f.dibujo, tipo) end
  f.etq:SetText((COLC[tipo] or COLC.gris) .. L(ETQ[tipo] or "IR") .. C.FIN)
  local tam = GL.EscalarFuente and GL.EscalarFuente(f.texto, 10) or 10   -- 10.0.1 (C6): tamaño del texto
  local alto = math.max(18, tam + 8)
  f:SetHeight(alto)
  f.texto:SetText(texto or "")
  f.texto:Show()
  f.tipo, f.fila, f.ayudaT, f.ayudaX = tipo, fila, ayudaT, ayudaX
  f:Show()
  return alto
end

-- La tarjeta del destino de la flecha
local function CrearTarjetaC()
  local t = CreateFrame("Button", nil, compacto, PLANTILLA)
  t.raya = t:CreateTexture(nil, "ARTWORK")
  t.raya:SetWidth(3)
  t.raya:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0)
  t.raya:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
  t.punto = t:CreateTexture(nil, "ARTWORK")
  t.punto:SetWidth(9); t.punto:SetHeight(9)
  t.punto:SetPoint("TOPLEFT", t, "TOPLEFT", -14, -6)
  t.punto:Hide()
  local brillo = t:CreateTexture(nil, "HIGHLIGHT")
  brillo:SetAllPoints()
  brillo:SetColorTexture(1, 1, 1, 0.05)
  -- 10.2.4: la tarjeta con los colores del tema, como la ficha de la ventana grande
  GL.PorTema(function() GL.Caja(t, GL.COLOR.caja, GL.COLOR.cajaBorde); t.raya:SetColorTexture(GL.TonoMarca103()) end)
  t.etq = GL.Texto(t, "GameFontNormalSmall")
  t.dibujo = t:CreateTexture(nil, "ARTWORK")   -- 10.2.4: qué toca, de un vistazo
  t.dibujo:SetSize(24, 24)
  t.dibujo:SetPoint("TOPLEFT", t, "TOPLEFT", 8, -6)
  t.etq:SetPoint("TOPLEFT", t, "TOPLEFT", 38, -5)
  GL.UnaLinea(t.etq)
  Fuente(t.etq, 9)
  t.dist = GL.Texto(t, "GameFontHighlightSmall", "RIGHT")
  t.dist:SetPoint("TOPRIGHT", t, "TOPRIGHT", -6, -4)
  GL.UnaLinea(t.dist)
  t.nombre = GL.Texto(t, "GameFontNormal")
  t.nombre:SetPoint("TOPLEFT", t, "TOPLEFT", 38, -16)
  t.nombre:SetPoint("RIGHT", t, "RIGHT", -6, 0)
  GL.UnaLinea(t.nombre)
  t.obj = {}
  for i = 1, MAX_OBJ_C do
    local o = {}
    o.texto = GL.Texto(t, "GameFontHighlightSmall")
    GL.UnaLinea(o.texto)
    o.cuenta = GL.Texto(t, "GameFontHighlightSmall", "RIGHT")
    o.cuenta:SetWidth(30)
    o.fondo = t:CreateTexture(nil, "ARTWORK")
    o.fondo:SetHeight(5); o.fondo:SetWidth(56)
    o.fondo:SetColorTexture(0.16, 0.18, 0.24, 1)
    o.barra = t:CreateTexture(nil, "OVERLAY")
    o.barra:SetHeight(5)
    o.barra:SetPoint("LEFT", o.fondo, "LEFT", 0, 0)
    t.obj[i] = o
  end
  t.donde = GL.Texto(t, "GameFontHighlightSmall")
  t:SetScript("OnClick", PulsarLinea)
  t:SetScript("OnEnter", AyudaLinea)
  t:SetScript("OnLeave", CerrarAyuda)
  return t
end

local function PintarObjetivos(t, lista, y, ancho)
  local n = 0
  local paso = 13
  for i = 1, MAX_OBJ_C do
    local o, dato = t.obj[i], lista and lista[i]
    if dato then
      n = n + 1
      o.cuenta:ClearAllPoints(); o.cuenta:SetPoint("TOPRIGHT", t, "TOPRIGHT", -6, -y)
      o.fondo:ClearAllPoints(); o.fondo:SetPoint("TOPRIGHT", t, "TOPRIGHT", -40, -(y + 4))
      o.texto:ClearAllPoints(); o.texto:SetPoint("TOPLEFT", t, "TOPLEFT", 9, -y)
      o.texto:SetWidth(math.max(40, ancho - 9 - 104))
      if GL.EscalarFuente then   -- 10.0.1 (C6)
        paso = math.max(13, GL.EscalarFuente(o.texto, 10) + 3)
        GL.EscalarFuente(o.cuenta, 10)
      end
      local lista2 = dato.h >= dato.n
      o.texto:SetText((lista2 and COLC.gris or C.BLANCO) .. (dato.t ~= "" and dato.t or L"Objetivo") .. C.FIN)
      o.cuenta:SetText((lista2 and COLC.T or "|cffff8a6b") .. dato.h .. "/" .. dato.n .. C.FIN)
      o.barra:SetWidth(math.max(1, 56 * dato.h / dato.n))
      if lista2 then o.barra:SetColorTexture(0.25, 0.85, 0.35, 1) else o.barra:SetColorTexture(0.35, 0.69, 1, 1) end
      GL.Mostrar(o.barra, dato.h > 0)
      o.texto:Show(); o.cuenta:Show(); o.fondo:Show()
      y = y + paso
    else
      o.texto:Hide(); o.cuenta:Hide(); o.fondo:Hide(); o.barra:Hide()
    end
  end
  return y, n
end

-- Pinta la tarjeta y devuelve su alto
local function PintarTarjetaC(y, ancho, datos)
  local t = compacto.tarjeta
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", compacto, "TOPLEFT", 6, -y)
  t:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -6, -y)
  local w = ancho - 12
  GL.PonerTipo103(t.dibujo, datos.tipo)
  t.etq:SetText((COLC[datos.tipo] or COLC.IR) .. L(ETQ[datos.tipo] or "IR") .. C.FIN)
  t.dist:SetText(datos.dist and (COLC.dist .. datos.dist .. C.FIN) or "")
  local tamN = GL.EscalarFuente and GL.EscalarFuente(t.nombre, 12) or 12   -- 10.0.1 (C6)
  t.nombre:SetText(datos.nombre or "")
  local h = 34 + math.max(0, tamN - 12)
  local tamT = GL.EscalarFuente and GL.EscalarFuente(compacto.texto, 10) or 10
  if GL.EscalarFuente then GL.EscalarFuente(t.donde, 10) end
  local lineaT = math.floor(12 * tamT / 10 + 0.5)
  local nObj
  h, nObj = PintarObjetivos(t, datos.objetivos, h, w)
  -- texto del paso (pasos sin misión) o dónde
  local texto = compacto.texto
  texto:ClearAllPoints()
  if datos.texto and datos.texto ~= "" then
    texto:SetPoint("TOPLEFT", t, "TOPLEFT", 9, -h)
    texto:SetWidth(w - 15)
    texto:SetText(datos.texto)
    texto:Show()
    h = h + GL.Alto(texto, datos.texto, lineaT, w - 15) + 2
  else
    texto:SetText(""); texto:Hide()
  end
  if datos.donde then datos.donde = SinColor(datos.donde):gsub("^[%s·]+", "") end
  if datos.donde and datos.donde ~= "" then
    t.donde:ClearAllPoints()
    t.donde:SetPoint("TOPLEFT", t, "TOPLEFT", 9, -h)
    t.donde:SetWidth(w - 15)
    t.donde:SetText(COLC.gris .. SinColor(datos.donde) .. C.FIN)
    t.donde:Show()
    h = h + GL.Alto(t.donde, datos.donde, lineaT, w - 15) + 1
  else
    t.donde:SetText(""); t.donde:Hide()
  end
  h = h + 5
  t:SetHeight(h)
  t.fila, t.ayudaT, t.ayudaX = datos.fila, datos.ayudaT, datos.ayudaX
  t:Show()
  return h
end

-- Qué sale en la compacta: entregadas, tarjeta, resto del paso y «Luego»
local function DatosCompacto(s, p, solo)
  local db = DB()
  local d = GL.DestinoActual and GL.DestinoActual()
  local lista, sueltos = {}, {}
  if GL.TarjetasDelPaso then
    local ok, l, su = pcall(GL.TarjetasDelPaso, p)
    if ok then lista, sueltos = l or {}, su or {} end
  elseif GL.MisionesDelPaso then
    lista = GL.MisionesDelPaso(p) or {}
  end
  local hechas, resto, tarjeta = {}, {}, nil
  local textoPaso = GL.Colorear(p.t or "")
  -- lo que toca de cada misión
  local mis = {}
  for _, t in ipairs(lista) do
    local tipo, r, sub
    if GL._LoQueToca then
      local ok, a, b, c = pcall(GL._LoQueToca, t, p)
      if ok then tipo, r, sub = a, b, c end
    end
    table.insert(mis, { t = t, tipo = tipo or "C", r = r, sub = sub })
  end
  -- la de la tarjeta: la de la flecha; si ya está entregada (o la flecha va a otro sitio del paso que no es
  -- misión), la primera que falta
  local elegida
  for _, m in ipairs(mis) do
    if d and d.q and tonumber(d.q) == tonumber(m.t.q) and m.tipo ~= "ENTREGADA" then elegida = m end
  end
  local flechaSuelta = false
  for _, e in ipairs(sueltos) do if d and e.d == d then flechaSuelta = true end end
  if not elegida and not flechaSuelta then
    for _, m in ipairs(mis) do if m.tipo ~= "ENTREGADA" and not elegida then elegida = m end end
  end
  for _, m in ipairs(mis) do
    local t, tipo, r, sub = m.t, m.tipo, m.r, m.sub
    if m == elegida then
      local deLaFlecha = d and d.q and tonumber(d.q) == tonumber(t.q)
      local dd = deLaFlecha and d or (r and r.d)
      local tt = (deLaFlecha and (d.a == "A" or d.a == "C" or d.a == "T")) and d.a or tipo
      local objetivos = (tt == "C") and ObjetivosAPI(t.q) or nil
      local donde
      if tt == "C" and not objetivos then donde = sub
      elseif tt ~= "C" and dd then
        local pnj
        if GL.PartirNombre then _, pnj = GL.PartirNombre(dd.n) end
        donde = (pnj and (pnj .. " ") or "") .. ((GL.DondeDestino and GL.DondeDestino(dd)) or "")
      elseif dd then
        donde = GL.DondeDestino and GL.DondeDestino(dd)
      end
      if type(donde) == "string" then donde = donde:gsub("^%s*·%s*", "") end
      tarjeta = { tipo = tt, nombre = t.nombre or L"Misión", objetivos = objetivos, donde = donde, d = dd,
        dist = (dd and GL.MetrosDestino) and GL.MetrosDestino(dd) or nil,
        fila = deLaFlecha and { d = d, i = db.destino } or r,
        ayudaT = t.nombre, ayudaX = textoPaso }
    elseif tipo == "ENTREGADA" then
      table.insert(hechas, { tipo = "ENTREGADA", texto = COLC.ENTREGADA .. (t.nombre or "") .. C.FIN, ayudaT = t.nombre })
    else
      local extra = (tipo == "C") and SinColor(sub) or ""
      local lejos = (GL.MetrosDestino and r and r.d) and GL.MetrosDestino(r.d)
      local texto = COLC.nombre .. (t.nombre or L"Misión") .. C.FIN ..
        ((extra ~= "") and (COLC.gris .. " · " .. C.FIN .. C.BLANCO .. extra .. C.FIN) or "") ..
        (lejos and (COLC.gris .. " · " .. lejos .. C.FIN) or "")
      table.insert(resto, { tipo = tipo, texto = texto, fila = r, ayudaT = t.nombre, ayudaX = SinColor(sub), mision = true, listo = tipo == "T", q = t.q })
    end
  end
  for _, e in ipairs(sueltos) do
    local esFlecha = d and e.d == d
    if esFlecha and not tarjeta then
      local tipo = "IR"
      tarjeta = { tipo = tipo, nombre = C.BLANCO .. tostring(e.d.n or "") .. C.FIN, texto = (#lista == 0) and textoPaso or nil, d = e.d,
        donde = GL.DondeDestino and GL.DondeDestino(e.d), dist = GL.MetrosDestino and GL.MetrosDestino(e.d),
        fila = { d = e.d, i = e.i }, ayudaT = GL.TituloTramo(s), ayudaX = textoPaso }
    elseif not (GL.DestinoHecho and GL.DestinoHecho(e.d)) then
      table.insert(resto, { tipo = "IR", texto = C.BLANCO .. tostring(e.d.n or "") .. C.FIN, fila = { d = e.d, i = e.i }, ayudaT = e.d.n, ayudaX = textoPaso })
    end
  end
  if not tarjeta then
    -- sin destino para la flecha (o la flecha va a otro sitio): el texto del paso en la tarjeta
    local tipo, nombre = "IR", GL.TituloTramo(s)
    if GL.TipoPaso then
      local okT, _, ti = pcall(GL.TipoPaso, p)
      if okT and type(ti) == "table" and ti.n then nombre = ti.n end
    end
    tarjeta = { tipo = tipo, nombre = COLC.nombre .. tostring(nombre or "") .. C.FIN, texto = textoPaso,
      donde = (not d) and L"Este paso no tiene destino para la flecha." or nil,
      dist = d and GL.MetrosDestino and GL.MetrosDestino(d), ayudaT = GL.TituloTramo(s), ayudaX = textoPaso,
      fila = d and { d = d, i = db.destino } or nil }
  end
  -- QA-10: en la vista de paso actual se conserva la tarjeta y el resto de este paso.
  -- No se leen pasos futuros; el tooltip conserva todos los objetivos, incluso los que no caben.
  if solo then
    if not tarjeta.texto or tarjeta.texto == "" then tarjeta.texto = textoPaso end
    if tarjeta.objetivos and #tarjeta.objetivos > 0 then
      local lineas = { tarjeta.ayudaX or textoPaso }
      for _, o in ipairs(tarjeta.objetivos) do
        lineas[#lineas+1] = (o.t ~= "" and o.t or L"Objetivo") .. ": " .. o.h .. "/" .. o.n
      end
      tarjeta.ayudaX = table.concat(lineas, "\n")
    end
    return hechas, tarjeta, resto, {}
  end
  -- «Luego»: los pasos que vienen después
  local luego = {}
  for _, proximo in ipairs(GL.ProximosPasos and GL.ProximosPasos(3) or {}) do
    local sec, sig = GL.RUTA.secciones[proximo.s], proximo.paso
    table.insert(luego, { tipo = "LUEGO", texto = ((#luego == 0) and C.BLANCO or COLC.gris) .. Corto(sig, 70) .. C.FIN,
      ayudaT = L"Luego: " .. GL.TituloTramo(sec), ayudaX = GL.Colorear(sig.t or "") })
  end
  return hechas, tarjeta, resto, luego
end

-- 10.0.1 (C5): la franja enseña la misma tarjeta que la compacta (misión, etiqueta y colores)
function GL.TarjetaCompacta()
  local s, p = GL.PasoActual()
  if not s or not p then return nil end
  local ok, _, tarjeta = pcall(DatosCompacto, s, p)
  if ok then return tarjeta end
  return nil
end
function GL.EtiquetaCompacta(tipo)
  return (COLC[tipo] or COLC.IR) .. L(ETQ[tipo] or "IR") .. C.FIN
end

-- Progreso de destinos del paso (no confundir con misiones entregadas ni XP).
local function ProgresoPasoQA(p)
  local hechos, total, desconocidos = 0, 0, 0
  for _, d in ipairs((p and p.wp) or {}) do
    total = total + 1
    local ok, estado = pcall(GL.DestinoHecho, d)
    if ok and GL.EstadoMisionR14 then estado = GL.EstadoMisionR14(estado) end
    if ok and estado == true then hechos = hechos + 1
    elseif not ok or estado ~= false then desconocidos = desconocidos + 1 end
  end
  return hechos, total, desconocidos
end

local function RefrescarCompacto()
  if not compacto or not compacto:IsShown() then return end
  local db = DB()
  local s, p = GL.PasoActual()
  if not s or not p then return end
  local ancho = ANCHO_C
  compacto:SetWidth(ancho)
  -- cabecera
  local tramo, numTramo = GL.TramoActual()
  compacto.titulo:SetText(C.AMARILLO .. GL.TituloTramo(tramo or s) .. C.FIN .. COLC.gris .. "  ·  " .. GL.TextoContador() .. C.FIN)
  -- debajo, las zonas del tramo en una línea; la lista entera, al pasar el ratón
  local tamZ = GL.EscalarFuente and GL.EscalarFuente(compacto.zonas, 10) or 10
  local yLinea = 30
  if GL.PintarZonas(compacto.zonas, numTramo, ancho - 78, 1) > 0 then yLinea = 43 + math.max(0, tamZ - 10) end
  local nivel = UnitLevel and GL.Seguro and GL.Seguro(UnitLevel("player"))
  compacto.nivel:SetText(tonumber(nivel) and tostring(nivel) or "")
  local solo = db.soloPasoCompactoQA == true and not (GL.N60 and GL.N60.Activo and GL.N60.Activo())
  local hechas, tarjeta, resto, luego = DatosCompacto(s, p, solo)
  if compacto.soloPaso then
    compacto.soloPaso.texto:SetText(solo and L"Vista normal" or L"Solo paso")
    compacto.soloPaso:SetActivo(solo)
  end
  local y = yLinea
  local usadas = 0
  compacto.misiones = {}
  -- entregadas (arriba, en verde)
  for i = 1, math.min(#hechas, MAX_HECHAS_C) do
    local e = hechas[i]
    usadas = usadas + 1
    if i == MAX_HECHAS_C and #hechas > MAX_HECHAS_C then
      e = { tipo = "ENTREGADA", texto = COLC.ENTREGADA .. (#hechas - MAX_HECHAS_C + 1) .. L" entregadas" .. C.FIN }
    end
    y = y + PintarLinea(usadas, y, e.tipo, e.texto, nil, e.ayudaT, e.ayudaX)
  end
  -- la tarjeta
  y = y + 2
  local yTarjeta = y
  y = y + PintarTarjetaC(y, ancho, tarjeta) + 3
  -- el resto del paso y «Luego»
  local libres = MAX_LINEAS_C - usadas
  local nLuego = math.min(#luego, math.max(1, libres - #resto))
  local nResto = math.min(#resto, libres - nLuego)
  for i = 1, nResto do
    local e = resto[i]
    usadas = usadas + 1
    y = y + PintarLinea(usadas, y, e.tipo, e.texto, e.fila, e.ayudaT, e.ayudaX)
    if e.mision then
      local fs = compacto.lineasC[usadas].texto
      fs._listo = e.listo
      table.insert(compacto.misiones, fs)
    end
  end
  for i = 1, nLuego do
    local e = luego[i]
    usadas = usadas + 1
    y = y + PintarLinea(usadas, y, e.tipo, e.texto, nil, e.ayudaT, e.ayudaX)
  end
  for i = usadas + 1, #compacto.lineasC do compacto.lineasC[i]:Hide() end
  -- destino (lo leen otras partes y las pruebas): el nombre de la tarjeta
  compacto.destino = compacto.tarjeta.nombre
  -- pie: botones y ruta
  y = y + 4
  for _, b in ipairs(compacto.pie) do
    b:ClearAllPoints()
  end
  compacto.pie[1]:SetPoint("TOPLEFT", compacto, "TOPLEFT", 6, -y)
  for i = 2, #compacto.pie do compacto.pie[i]:SetPoint("LEFT", compacto.pie[i - 1], "RIGHT", 3, 0) end
  local hechos, total
  if solo then
    local desconocidos
    hechos, total, desconocidos = ProgresoPasoQA(p)
    compacto.rutaTexto:SetText(COLC.gris .. (total > 0 and (L"Paso " .. hechos .. "/" .. total .. (desconocidos > 0 and " · ?" or "")) or L"Paso sin destinos") .. C.FIN)
    compacto.ruta.ayudaT = L"Destinos resueltos del paso" .. ": " .. hechos .. "/" .. total
    compacto.ruta.ayudaX = desconocidos > 0 and (L"Sin comprobar: " .. desconocidos) or L"No equivale a misiones entregadas."
    if total > 0 and desconocidos == 0 and hechos > 0 then
      compacto.rutaBarra:SetWidth(math.max(1, (ancho - 2) * hechos / total)); compacto.rutaBarra:Show()
    else compacto.rutaBarra:Hide() end
  elseif GL.PasosHechos then hechos, total = GL.PasosHechos() end
  if solo then
    -- ya se ha pintado el progreso del paso
  elseif hechos and total and total > 0 then
    local pct = math.floor(hechos * 100 / total)
    compacto.rutaTexto:SetText(COLC.gris .. L"Ruta " .. pct .. " %" .. C.FIN)
    compacto.rutaBarra:SetWidth(math.max(1, (ancho - 2) * hechos / total))
    compacto.rutaBarra:Show()
    local estim = GL.TextoTiempoSeccion and GL.TextoTiempoSeccion()
    compacto.ruta.ayudaT = L"Ruta " .. hechos .. "/" .. total .. " · " .. pct .. " %"
    compacto.ruta.ayudaX = estim
  else
    compacto.rutaTexto:SetText(""); compacto.rutaBarra:Hide()
  end
  y = y + 20 + 9
  compacto:SetHeight(y)
  GL.EscalaVisibleR10(compacto, DB().escala or 1)
end

local function GuardarPosicionCompacto()
  local p, _, rp, x, y = compacto:GetPoint()
  DB().posCompacto = { p, rp, x, y }
end

local function CrearCompacto()
  local db = DB()
  compacto = CreateFrame("Frame", "GuiaAventureroCompacto", UIParent, PLANTILLA)
  compacto.v2 = true   -- 10.0.1: Detalles.lua no pone su barrita del destino (ya va en la tarjeta)
  compacto:SetWidth(ANCHO_C)
  compacto:SetHeight(160)
  compacto:SetFrameStrata("MEDIUM")
  compacto:SetClampedToScreen(true)
  compacto:SetMovable(true)
  compacto:EnableMouse(true)
  compacto:RegisterForDrag("LeftButton")
  compacto:SetScript("OnDragStart", function(self)
    if not DB().bloqueada then self:StartMoving() end
  end)
  compacto:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    GuardarPosicionCompacto()
  end)
  GL.PorTema(function() GL.Caja(compacto, GL.COLOR.fondo, GL.COLOR.borde) end)
  GL.Sombra(compacto)
  AplicarFondo(compacto)
  if db.posCompacto then
    compacto:SetPoint(db.posCompacto[1], UIParent, db.posCompacto[2], db.posCompacto[3], db.posCompacto[4])
  else
    compacto:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -200)
  end
  compacto.lineasC = {}
  compacto.misiones = {}

  -- cabecera: fondo algo más claro, icono con el nivel, zona y botones
  local cab = compacto:CreateTexture(nil, "BORDER")
  cab:SetPoint("TOPLEFT", compacto, "TOPLEFT", 1, -1)
  cab:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -1, -1)
  cab:SetHeight(22)
  cab:SetColorTexture(1, 1, 1, 0.04)
  local marco = GL.CrearMarcoIcono(compacto, 18)
  marco:SetPoint("TOPLEFT", compacto, "TOPLEFT", 5, -3)
  GL.PorTema(function() GL.Caja(marco, GL.COLOR.icono, GL.COLOR.acento) end)
  GL.PonerIcono(marco.icono, GL.RUTA.icono)
  compacto.nivel = marco:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  compacto.nivel:SetPoint("BOTTOMRIGHT", marco, "BOTTOMRIGHT", 4, -3)
  Fuente(compacto.nivel, 9)
  compacto.nivel:SetShadowOffset(1, -1)
  compacto.nivel:SetShadowColor(0, 0, 0, 1)

  local plegar = GL.CrearBoton(compacto, "_", function() if GL.PonerTamano then GL.PonerTamano("franja") end end, nil, 16)
  plegar:SetWidth(18)
  plegar:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -5, -4)
  GL.Ayuda(plegar, L"Franja", L"Deja solo una franja con el paso y la distancia.")
  -- Abrir: tres rayas (menú) que abren la ventana completa con la barra lateral
  local abrir = GL.CrearBoton(compacto, "", function() GL.SalirCompacto() end, nil, 16)
  abrir:SetWidth(18)
  abrir:SetPoint("RIGHT", plegar, "LEFT", -3, 0)
  for i = 1, 3 do
    local r = abrir:CreateTexture(nil, "OVERLAY")
    r:SetHeight(2); r:SetWidth(10)
    r:SetPoint("CENTER", abrir, "CENTER", 0, 4 - (i - 1) * 4)
    r:SetColorTexture(0.82, 0.83, 0.88, 1)
  end
  GL.Ayuda(abrir, L"Ventana completa", L"Vuelve a la ventana grande de la guía.")
  compacto.abrir, compacto.plegar = abrir, plegar

  compacto.titulo = GL.Texto(compacto, "GameFontNormal")
  compacto.titulo:SetPoint("LEFT", marco, "RIGHT", 7, 0)
  compacto.titulo:SetPoint("RIGHT", abrir, "LEFT", -4, 0)
  GL.UnaLinea(compacto.titulo)
  compacto.zonas = GL.Texto(compacto, "GameFontHighlightSmall")
  compacto.zonas:SetPoint("TOPLEFT", compacto, "TOPLEFT", 8, -29)
  compacto.zonas:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -70, -29)
  GL.UnaLinea(compacto.zonas)
  compacto.zonasAyuda = GL.AyudaTramo(compacto, compacto.zonas)

  -- 9.0: la barra de XP (ahora una barrita de 4 px bajo la cabecera; los datos, al pasar el ratón)
  if GL.ConstruirBarraXP then
    compacto.barraXP = GL.ConstruirBarraXP(compacto, 4)
    compacto.barraXP:SetPoint("TOPLEFT", compacto, "TOPLEFT", 1, -23)
    compacto.barraXP:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -1, -23)
    compacto.barraXP:SetHeight(4)
  end

  compacto.tarjeta = CrearTarjetaC()
  compacto.texto = GL.Texto(compacto.tarjeta, "GameFontHighlightSmall")
  if compacto.texto.SetMaxLines then pcall(compacto.texto.SetMaxLines, compacto.texto, 4) end
  compacto.destino = compacto.tarjeta.nombre
  -- se conservan para quien los use (ya no se ven: el icono va en la tarjeta)
  compacto.icono = compacto:CreateTexture(nil, "ARTWORK")
  compacto.icono:Hide()

  -- pie: Atrás · Mi nivel · Siguiente · ? y la ruta
  local function Boton(texto, ancho, funcion, estilo, titulo, ayuda)
    local b = GL.CrearBoton(compacto, texto, funcion, nil, 20, estilo)
    b:SetWidth(ancho)
    if b.texto then b.texto:SetJustifyH("CENTER") end
    if b.texto then Fuente(b.texto, 10) end
    GL.Ayuda(b, titulo, ayuda)
    return b
  end
  compacto.pie = {
    Boton(L"Atrás", 50, function() GL.Anterior() end, nil, L"Atrás", L"Vuelve al paso anterior."),
    Boton(L"Mi nivel", 56, function() if GL.IrAMiNivel then GL.IrAMiNivel() end end, nil, L"Mi nivel",
      L"Si te pierdes: la guía vuelve a la sección de tu nivel y al primer paso que te falta."),
    Boton(L"Siguiente", 72, function() GL.Siguiente() end, "accion", L"Siguiente", L"Pasa al paso siguiente aunque este no esté hecho."),
    Boton("?", 22, function() if GL.comandos and GL.comandos["comprobar"] then GL.comandos["comprobar"]() end end, nil,
      L"¿Atascado? Comprobar paso", L"Comprueba qué misiones están en el diario y cuáles están entregadas; no altera tu progreso."),
  }
  compacto.soloPaso = Boton(L"Solo paso", 76, function()
    DB().soloPasoCompactoQA = not (DB().soloPasoCompactoQA == true)
    if GL.PintarIconosCompacta then GL.PintarIconosCompacta() end
    RefrescarCompacto()
  end, nil, L"Solo paso actual", L"Muestra únicamente el paso actual y su progreso. Pulsa de nuevo para volver a la vista normal.")
  table.insert(compacto.pie, compacto.soloPaso)
  compacto.ruta = CreateFrame("Frame", nil, compacto)
  compacto.ruta:SetPoint("BOTTOMLEFT", compacto, "BOTTOMLEFT", 1, 1)
  compacto.ruta:SetPoint("BOTTOMRIGHT", compacto, "BOTTOMRIGHT", -1, 1)
  compacto.ruta:SetHeight(24)
  compacto.ruta:EnableMouse(false)
  compacto.rutaFondo = compacto.ruta:CreateTexture(nil, "BORDER")
  compacto.rutaFondo:SetPoint("BOTTOMLEFT", compacto.ruta, "BOTTOMLEFT", 0, 0)
  compacto.rutaFondo:SetPoint("BOTTOMRIGHT", compacto.ruta, "BOTTOMRIGHT", 0, 0)
  compacto.rutaFondo:SetHeight(3)
  compacto.rutaFondo:SetColorTexture(0.08, 0.10, 0.16, 1)
  compacto.rutaBarra = compacto.ruta:CreateTexture(nil, "ARTWORK")
  compacto.rutaBarra:SetPoint("BOTTOMLEFT", compacto.ruta, "BOTTOMLEFT", 0, 0)
  compacto.rutaBarra:SetHeight(3)
  GL.PorTema(function() local a = GL.COLOR.acento; compacto.rutaBarra:SetColorTexture(a[1], a[2], a[3], 1) end)
  compacto.rutaTexto = GL.Texto(compacto, "GameFontHighlightSmall", "RIGHT")
  compacto.rutaTexto:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -8, -29)   -- 10.2.4: arriba, para que no lo tape «Solo paso»
  Fuente(compacto.rutaTexto, 9)
  -- la ayuda de la ruta sale al pasar el ratón por el porcentaje
  local zonaRuta = CreateFrame("Frame", nil, compacto)
  zonaRuta:SetPoint("TOPRIGHT", compacto, "TOPRIGHT", -4, -26)
  zonaRuta:SetWidth(60); zonaRuta:SetHeight(18)
  zonaRuta:EnableMouse(true)
  zonaRuta:SetScript("OnEnter", function(self)
    if not GameTooltip or not compacto.ruta.ayudaT then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(compacto.ruta.ayudaT, 1, 0.82, 0)
    if compacto.ruta.ayudaX then GameTooltip:AddLine(compacto.ruta.ayudaX, 1, 1, 1, true) end
    GameTooltip:Show()
  end)
  zonaRuta:SetScript("OnLeave", CerrarAyuda)

  -- 9.7.9.8: fila con los iconos de la barra lateral debajo de la compacta; cada uno abre la ventana grande
  -- en esa pestaña, con «Volver a compacta» para regresar tal como estabas.
  compacto.iconos = CreateFrame("Frame", nil, compacto, PLANTILLA)
  compacto.iconos:SetPoint("TOPLEFT", compacto, "BOTTOMLEFT", 0, 1)
  compacto.iconos:SetHeight(28)
  compacto.iconos:SetWidth(40)
  GL.PorTema(function() GL.Caja(compacto.iconos, GL.COLOR.fondo, GL.COLOR.borde) end)
  compacto.iconos.botones = {}

  GL.EscalaVisibleR10(compacto, db.escala or 1)
  compacto:SetScript("OnShow", function() GL.PintarIconosCompacta(); RefrescarCompacto() end)
  compacto:Hide()
end

-- los botones de la barra grande que salen en la fila (el de tamaño no: la compacta ya tiene los suyos)
local function LateralesCompacta()
  local l = {}
  for _, b in ipairs(GL.botonesLaterales or {}) do
    if b ~= GL.ui.botonCompacto and b.IsShown and b:IsShown() then table.insert(l, b) end
  end
  return l
end

function GL.AbrirDesdeCompacto(b)
  if not b then return end
  GL._desdeCompacto = true
  if GL.PonerTamano then GL.PonerTamano("completo") else GL.SalirCompacto() end
  local f = b.GetScript and b:GetScript("OnClick")
  if f then pcall(f, b, "LeftButton") end
  GL._desdeCompacto = nil
  DB().volverCompacto = true
  GL.ActualizarVolverCompacta()
end

function GL.VolverACompacta()
  local db = DB()
  db.volverCompacto = nil
  local guia = db.modoGuia or "guia"
  if db.modo ~= guia and GL.AbrirModo then pcall(GL.AbrirModo, guia) end
  if GL.PonerTamano then GL.PonerTamano("compacto") else GL.EntrarCompacto() end
  GL.ActualizarVolverCompacta()
end

-- Guía en la barra grande, abierta desde la compacta: vuelve a la compacta
function GL.AntesLateral(b)
  if GL._desdeCompacto or not DB().volverCompacto or not b or b.clave ~= "guia" then return false end
  GL.VolverACompacta()
  return true
end

function GL.ActualizarVolverCompacta()
  local v = GL.ui and GL.ui.volverCompacta
  if v then GL.Mostrar(v, DB().volverCompacto == true) end
end

function GL.PintarIconosCompacta()
  local fila = compacto and compacto.iconos
  if not fila then return end
  if DB().soloPasoCompactoQA == true and not (GL.N60 and GL.N60.Activo and GL.N60.Activo()) then fila:Hide(); return end
  local lista = LateralesCompacta()
  -- 10.2.4: con más secciones los iconos se juntan para no salirse por el lado de la ventana
  local ancho = compacto:GetWidth() or 0
  local paso = (#lista > 0 and ancho > 100) and math.max(18, math.min(24, math.floor((ancho - 8) / #lista))) or 24
  local lado = math.min(20, paso - 1)
  for k, b in ipairs(lista) do
    local i = fila.botones[k]
    if not i then
      i = CreateFrame("Button", nil, fila)
      i:SetSize(20, 20)
      i.tex = i:CreateTexture(nil, "ARTWORK")
      i.tex:SetPoint("TOPLEFT", i, "TOPLEFT", 1, -1)
      i.tex:SetPoint("BOTTOMRIGHT", i, "BOTTOMRIGHT", -1, 1)
      local brillo = i:CreateTexture(nil, "HIGHLIGHT")
      brillo:SetAllPoints()
      brillo:SetColorTexture(1, 1, 1, 0.15)
      i:SetScript("OnClick", function(self) GL.AbrirDesdeCompacto(self.lateral) end)
      fila.botones[k] = i
    end
    i:ClearAllPoints()
    i:SetSize(lado, lado)
    i:SetPoint("LEFT", fila, "LEFT", 6 + (k - 1) * paso, 0)
    i.lateral = b
    local tx = b.icono and b.icono.GetTexture and b.icono:GetTexture()
    if tx then
      i.tex:SetTexture(tx)
      if b.icono.GetTexCoord then
        local c = { b.icono:GetTexCoord() }
        if #c >= 4 then pcall(i.tex.SetTexCoord, i.tex, unpack(c)) end
      end
    elseif b.iconoRuta then
      GL.PonerIcono(i.tex, b.iconoRuta)
    end
    local nombre = (b == GL.ui.botonOpciones) and L"Ajustes" or b.etiqueta or ""
    i.nombre = nombre
    GL.Ayuda(i, nombre, L"Abre la ventana grande en esta pestaña. Con «Volver a compacta» regresas tal como estabas.")
    i:Show()
  end
  for k = #lista + 1, #fila.botones do fila.botones[k]:Hide() end
  fila:SetWidth(12 + #lista * paso - (paso - lado))
  GL.Mostrar(fila, #lista > 0)
end

function GL.EntrarCompacto()
  local db = DB()
  if db.franja and GL.PonerTamano then GL.PonerTamano("compacto"); return end
  db.compacto = true
  db.franja = false
  db.tamano = "compacto"
  db.ocultoCompacto = false
  if GL.frame then GL.frame:Hide() end
  compacto:Show()
  RefrescarCompacto()
  if controles.compacto then controles.compacto.Actualizar() end
end

function GL.SalirCompacto(sinMostrar)
  local db = DB()
  db.compacto = false
  if not sinMostrar then db.tamano = "completo" end
  db.oculto = false
  compacto:Hide()
  if GL.frame and not sinMostrar then GL.frame:Show() end
  if controles.compacto then controles.compacto.Actualizar() end
end

-- /ga sin nada y el botón del minimapa: muestran u ocultan la ventana que toque.
local alternarNormal = GL.AlternarVentana
function GL.AlternarVentana()
  local db = DB()
  if db.compacto and compacto then
    if compacto:IsShown() then
      compacto:Hide(); db.ocultoCompacto = true
    else
      compacto:Show(); db.ocultoCompacto = false
    end
  else
    alternarNormal()
  end
end

------------------------------------------------------------------------
-- Panel de opciones (dentro de la ventana, como una pestaña más)
------------------------------------------------------------------------
local function NumeroControl(v)
  return not (issecretvalue and issecretvalue(v)) and type(v) == "number" and v == v and math.abs(v) < math.huge
end
local function Redondear(v, paso)
  return math.floor(v / paso + 0.5) * paso
end

local function CrearDeslizador(padre, etiqueta, minimo, maximo, paso, leer, escribir, formato)
  local cont = CreateFrame("Frame", nil, padre)
  cont:SetHeight(30)
  cont.texto = GL.Texto(cont, "GameFontHighlightSmall")
  cont.texto:SetPoint("TOPLEFT", cont, "TOPLEFT", 0, 0)
  cont.texto:SetText(etiqueta)
  local s = CreateFrame("Slider", nil, cont)
  s:SetOrientation("HORIZONTAL")
  s:SetHeight(14)
  s:SetPoint("TOPLEFT", cont, "TOPLEFT", 4, -14)
  s:SetPoint("TOPRIGHT", cont, "TOPRIGHT", -54, -14)
  s:SetMinMaxValues(minimo, maximo)
  s:SetValueStep(paso)
  if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
  s:EnableMouse(true)
  local pista = s:CreateTexture(nil, "BACKGROUND")
  pista:SetPoint("LEFT", s, "LEFT", 0, 0)
  pista:SetPoint("RIGHT", s, "RIGHT", 0, 0)
  pista:SetHeight(4)
  pista:SetColorTexture(1, 1, 1, 0.18)
  s:SetThumbTexture(GL.BLANCO8)
  local pulgar = s:GetThumbTexture()
  if pulgar then
    pulgar:SetWidth(10)
    pulgar:SetHeight(18)
    GL.PorTema(function()
      local a = GL.COLOR.acento
      pulgar:SetVertexColor(a[1], a[2], a[3], 1)
    end)
  end
  cont.valor = GL.Texto(cont, "GameFontHighlightSmall", "RIGHT")
  cont.valor:SetPoint("LEFT", s, "RIGHT", 10, 0)
  local cargando = false
  local function Pintar(v)
    local t = C.AMARILLO .. (formato and formato(v) or (math.floor(v * 100 + 0.5) .. "%")) .. C.FIN
    cont.valor:SetText(t)
    if cont.alPintar103 then cont.alPintar103(t) end   -- 10.2.4: la fila de Ajustes que lo lleva dentro
  end
  s:SetScript("OnValueChanged", function(self, v)
    if cargando or not NumeroControl(v) then return end
    v = math.max(minimo, math.min(maximo, Redondear(v, paso)))
    escribir(v)
    cont.Actualizar()
  end)
  cont.Actualizar = function()
    if cargando then return end
    local v = leer()
    if not NumeroControl(v) then
      cont.valor:SetText("—")
      return
    end
    cargando = true
    s:SetValue(math.max(minimo, math.min(maximo, v)))
    Pintar(v) -- no reescribir precios antiguos que superen el rango del control
    cargando = false
  end
  cont.deslizador, cont.etiqueta = s, etiqueta
  cont.leerRC2, cont.escribirRC2 = leer, escribir   -- rc2 (Q33)
  return cont
end

-- 9.0: las casillas pasan a interruptores (pista con el color del acento y una bolita que se mueve)
local function CrearCasilla(padre, etiqueta, ayuda, leer, escribir)
  local c = CreateFrame("CheckButton", nil, padre, PLANTILLA)
  c:SetWidth(30)
  c:SetHeight(16)
  local apagado = { 0.06, 0.06, 0.09, 1 }
  c.bola = c:CreateTexture(nil, "OVERLAY")
  c.bola:SetTexture(GL.BLANCO8)
  c.bola:SetSize(10, 10)
  local function Pintar(encima)
    local si = c:GetChecked() and true or false
    local a = GL.COLOR.acento
    if si then GL.Caja(c, { a[1], a[2], a[3], 0.85 }, encima and GL.COLOR.activoBorde or { a[1], a[2], a[3], 1 })
    else GL.Caja(c, apagado, encima and GL.COLOR.activoBorde or GL.COLOR.botonBorde) end
    c.bola:ClearAllPoints()
    c.bola:SetPoint(si and "RIGHT" or "LEFT", c, si and "RIGHT" or "LEFT", si and -3 or 3, 0)
    c.bola:SetVertexColor(si and 1 or 0.55, si and 1 or 0.56, si and 1 or 0.62, 1)
  end
  GL.PorTema(function() Pintar(false) end)
  c.texto = GL.Texto(c, "GameFontHighlightSmall")
  c.texto:SetPoint("LEFT", c, "RIGHT", 6, 0)
  c.texto:SetText(etiqueta)
  c.etiqueta, c.ayuda103 = etiqueta, ayuda
  c:SetScript("OnClick", function(self)
    escribir(self:GetChecked() and true or false)
    Pintar(true)
  end)
  GL.Ayuda(c, etiqueta, ayuda)
  c:HookScript("OnEnter", function() Pintar(true) end)
  c:HookScript("OnLeave", function() Pintar(false) end)
  c.Actualizar = function() c:SetChecked(leer() and true or false); Pintar(false) end
  c.leerRC2, c.escribirRC2 = leer, escribir   -- rc2 (Q33): para restablecer la pestaña
  return c
end
GL.CrearCasilla = CrearCasilla   -- también la usa Exploracion.lua

local function AjustarScroll()
  if not scrollOp then return end
  local ancho = scrollOp:GetWidth() or 0
  if ancho <= 0 and GL.frame then ancho = (GL.frame:GetWidth() or 0) - GL.IZQ - GL.MARGEN - 16 end
  if ancho > 0 then hijoOp:SetWidth(ancho) end
  hijoOp:SetHeight(math.max(1, altoOpciones))
  local maximo = math.max(0, math.floor(altoOpciones - (scrollOp:GetHeight() or 0) + 0.5))
  barraOp:SetMinMaxValues(0, maximo)
  GL.Mostrar(barraOp, maximo > 0)
  local actual = barraOp:GetValue() or 0
  if actual > maximo then actual = maximo end
  barraOp:SetValue(actual)
  scrollOp:SetVerticalScroll(actual)
end

-- 7.5.4: copiar los ajustes de otro personaje de la cuenta (los guarda Cuenta.lua al conectar con cada uno)
local function OtrosPersonajes()
  local r = {}
  local yo = GL.ClavePersonajeCuenta and GL.ClavePersonajeCuenta()
  local lista = type(GuiaAventureroCuenta) == "table" and GuiaAventureroCuenta.personajes
  if type(lista) ~= "table" then lista = {} end
  if not yo then return r end
  for k, p in pairs(lista) do
    if type(k) == "string" and type(p) == "table" and type(p.ajustes) == "table"
        and k ~= yo and not (GL.EsPersonajeActualCuenta and GL.EsPersonajeActualCuenta(k, p)) then
      table.insert(r, { k = k, p = p })
    end
  end
  table.sort(r, function(a, b) return a.k < b.k end)
  return r
end

local function CrearCopiar(padre)
  local cont = CreateFrame("Frame", nil, padre)
  cont:SetHeight(46)
  cont.altoFila = 50
  cont.texto = GL.Texto(cont, "GameFontHighlightSmall")
  cont.texto:SetPoint("TOPLEFT", cont, "TOPLEFT", 0, 0)
  cont.texto:SetText(L"Copiar ajustes de otro personaje")
  cont.quien = GL.CrearBoton(cont, "", function()
    local l = OtrosPersonajes()
    local i = 0
    for j, e in ipairs(l) do if e.k == cont.clave and e.p == cont.registro and e.p.guid == cont.guid then i = j; break end end
    local e = #l > 0 and l[i % #l + 1] or nil
    cont.clave, cont.registro, cont.guid = e and e.k, e and e.p, e and e.p.guid
    cont.Actualizar()
  end, nil, 22)
  cont.quien:SetPoint("TOPLEFT", cont, "TOPLEFT", 0, -16)
  cont.quien:SetPoint("TOPRIGHT", cont, "TOPRIGHT", -84, -16)
  GL.Ayuda(cont.quien, L"Personaje", L"Clic: pasa al siguiente personaje de la cuenta.")
  cont.copiar = GL.CrearBoton(cont, L"Copiar", function()
    local e
    for _, candidato in ipairs(OtrosPersonajes()) do
      if candidato.k == cont.clave and candidato.p == cont.registro and candidato.p.guid == cont.guid then e = candidato; break end
    end
    if not e then cont.Actualizar(); return end
    for _, k in ipairs(GL.AJUSTES_COPIABLES or {}) do
      -- Los automatismos son individuales: no activar ni desactivar acciones al copiar el aspecto.
      if k ~= "rangosBarras" and k ~= "rangosAuto" and k ~= "modoPesca" and k ~= "autoSeguimiento"
          and GL.AjusteCopiableValidoR09(k, e.p.ajustes[k]) then DB()[k] = e.p.ajustes[k] end
    end
    if GL.CambiarTema and DB().tema then GL.CambiarTema(DB().tema) end
    Aplicar()
    if GL.AplicarTamTexto then GL.AplicarTamTexto() end
    if GL.AplicarGraficos then pcall(GL.AplicarGraficos) end   -- 8.8
    if GL.Mensaje then GL.Mensaje(L"ajustes copiados de " .. (e.p.n or e.k) .. ".") end
    for _, ctl in pairs(controles) do if ctl.Actualizar then ctl.Actualizar() end end
    if GL.Refrescar then GL.Refrescar() end
  end, nil, 22, "accion")
  cont.copiar:SetWidth(80)
  cont.copiar:SetPoint("TOPRIGHT", cont, "TOPRIGHT", 0, -16)
  GL.Ayuda(cont.copiar, L"Copiar", L"Copia tema, tamaños, opacidad y casillas de Ajustes. No toca automatismos ni el progreso de la ruta.")
  cont.Actualizar = function()
    local l = OtrosPersonajes()
    local e
    for _, candidato in ipairs(l) do
      if candidato.k == cont.clave and candidato.p == cont.registro and candidato.p.guid == cont.guid then e = candidato; break end
    end
    e = e or l[1]
    cont.clave, cont.registro, cont.guid = e and e.k, e and e.p, e and e.p.guid
    cont.quien.texto:SetText(e and (e.k .. " " .. GL.Icono("▾")) or L"Ningún otro personaje guardado")
    if cont.quien.SetEnabled then cont.quien:SetEnabled(e ~= nil) end
    GL.Mostrar(cont.copiar, e ~= nil)
  end
  return cont
end

-- Fila de temas: un botón por color. El cambio se ve al momento.
local function CrearTemas(padre)
  local cont = CreateFrame("Frame", nil, padre)
  local porFila = 5   -- 8.9.1: con diez temas van en dos filas de cinco
  local visibles = {}   -- 9.2: el tema del estilo Clásico Blizzard no sale aquí (va en el selector de estilo)
  for _, t in ipairs(GL.TEMAS) do if not t.oculto then table.insert(visibles, t) end end
  local filas = math.ceil(#visibles / porFila)
  -- 10.2.4: cada tema es una ventana pequeña con sus colores, para verlo antes de elegirlo
  local ALTO_T = 48
  cont:SetHeight(18 + filas * ALTO_T)
  cont.altoFila = 22 + filas * ALTO_T
  cont.texto = GL.Texto(cont, "GameFontHighlightSmall")
  cont.texto:SetPoint("TOPLEFT", cont, "TOPLEFT", 0, 0)
  cont.texto:SetText(L"Tema")
  cont.botones = {}
  local x = 0
  for i = 1, #visibles do
    local t = visibles[i]
    local b = GL.CrearBoton(cont, t.nombre, function()
      GL.CambiarTema(t.id)
      cont.Actualizar()
    end, nil, ALTO_T - 4)
    b:SetWidth(60)
    b:SetPoint("TOPLEFT", cont, "TOPLEFT", ((i - 1) % porFila) * 63, -16 - math.floor((i - 1) / porFila) * ALTO_T)
    b.texto:ClearAllPoints()
    b.texto:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 1, 2); b.texto:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 2); b.texto:SetHeight(13)
    local function Trozo(capa, x, y, w, h, r, g, bl, a)
      local tx = b:CreateTexture(nil, capa)
      tx:SetPoint("TOPLEFT", b, "TOPLEFT", x, -y); tx:SetSize(w, h); tx:SetColorTexture(r, g, bl, a or 1)
      return tx
    end
    local fo, bo = t.fondo or { 0.082, 0.090, 0.122 }, t.borde or { 0.165, 0.176, 0.227 }
    Trozo("BORDER", 4, 4, 52, 25, bo[1], bo[2], bo[3])
    Trozo("ARTWORK", 5, 5, 50, 23, fo[1], fo[2], fo[3])
    local mr, mg, mb = t.acento[1], t.acento[2], t.acento[3]
    if t.clase and GL.ColorDeClase then   -- 8.8: el tema Clase se muestra con el color de tu clase
      local okC, r, g, b = pcall(GL.ColorDeClase)
      if okC and r then mr, mg, mb = r, g, b end
    end
    Trozo("OVERLAY", 5, 5, 50, 4, mr, mg, mb)                 -- cabecera
    Trozo("OVERLAY", 8, 12, 24, 2, 0.75, 0.75, 0.8)           -- texto
    Trozo("OVERLAY", 8, 16, 32, 2, 0.45, 0.45, 0.5)
    Trozo("OVERLAY", 8, 21, 18, 5, mr, mg, mb)                -- botón
    b.tema = t.id
    table.insert(cont.botones, b)
  end
  cont.Actualizar = function()
    local elegido = GL.BuscarTema(DB().tema).id
    for _, b in ipairs(cont.botones) do b:SetActivo(b.tema == elegido) end
  end
  return cont
end

-- 8.8: fila de botones para elegir una opción (estilo de flecha, marco, fuente). opciones = { { id, nombre }, ... }
local function CrearSelector(padre, etiqueta, opciones, leer, escribir)
  local cont = CreateFrame("Frame", nil, padre)
  cont:SetHeight(46)
  cont.altoFila = 48
  cont.texto = GL.Texto(cont, "GameFontHighlightSmall")
  cont.texto:SetPoint("TOPLEFT", cont, "TOPLEFT", 0, 0)
  cont.texto:SetText(L(etiqueta))   -- 9.4.2: traducido al pintarlo (ver CrearBoton)
  cont.botones = {}
  local ancho = (#opciones >= 5) and 60 or 76
  local x = 0
  for i = 1, #opciones do
    local o = opciones[i]
    local b = GL.CrearBoton(cont, o[2], function()
      escribir(o[1])
      cont.Actualizar()
    end, nil, 22)
    b:SetWidth(ancho)
    b:SetPoint("TOPLEFT", cont, "TOPLEFT", x, -16)
    b.valor = o[1]
    table.insert(cont.botones, b)
    x = x + ancho + 3
  end
  cont.Actualizar = function()
    local elegido = leer()
    for _, b in ipairs(cont.botones) do b:SetActivo(b.valor == elegido) end
  end
  cont.leerRC2, cont.escribirRC2 = leer, escribir   -- rc2 (Q33)
  cont.opciones103, cont.etiqueta = opciones, L(etiqueta)
  return cont
end
GL.CrearSelector = CrearSelector

-- 8.9.5: Ajustes por pestañas, según para qué sirve cada opción. Cada lista va en el orden en que se ve.
-- 9.0: cada pestaña empieza por lo básico (las "basicas" primeras claves); el resto sale con "Ver más ajustes".
local PESTANAS_AJUSTES = {
  { id = "general", nombre = "General", desc = "Ventana, combate, minimapa, sonido y bienvenida.", basicas = 10,
    claves = { "idioma", "escala", "alphaVentana", "alphaRaton", "tamano", "bloqueada", "discretoCombate", "minimapa", "sonidos", "bienvenida",
      "xpEnCombate", "imanes", "rangosBarras", "rangosAuto" } },   -- 9.8.6: sin modo pesca
  { id = "aspecto", nombre = "Aspecto", desc = "Colores, marcos, fuentes y cabecera.", basicas = 4,
    claves = { "tema", "marco", "fuentePaso", "barraXP", "fuenteContorno", "degradado", "separadores", "retratoCabecera", "fondoZona",
      "escudo", "insignias", "ayudasEstilo", "compactoEstilo" } },
  { id = "paso", nombre = "Paso", desc = "Lo que ves en la caja del paso y en Siguiente.", basicas = 5,
    claves = { "guiaClara", "tamTexto", "estiloRuta", "lineaAhora", "chips", "resaltarPaso", "casillas", "distanciaColor", "segmentos", "barritas",
      "iconosTipo", "hitos", "calidad", "recompensasPaso", "recompensa", "retrato", "autoSeguimiento" } },
  { id = "flecha", nombre = "Flecha", desc = "Cómo te guía la flecha y qué sale en los mapas.", basicas = 5,
    claves = { "flecha", "verFlecha", "estiloFlecha", "pines", "rutaMapa", "flechaColor", "anillo", "flechaCrece", "alturaFlecha",
      "brilloFlecha", "marca", "marcaPantalla", "minimapaDestinos" } },
  { id = "avisos", nombre = "Avisos", desc = "Avisos de la pestaña Guía y ayudas en tooltips y vendedores.", basicas = 5,
    claves = { "avisos", "instructor", "comparador", "avisoMejora", "autoReparar", "ahorro", "avisosPlegables", "barraBuffs", "grupo", "infoContextual" } },
  { id = "efectos", nombre = "Efectos", desc = "Animaciones y celebraciones.", basicas = 3,
    claves = { "animaciones", "celebracion", "confeti", "brilloBarra", "atenuar", "tarjetaSeccion", "xpFlotante" } },
  { id = "datos", nombre = "Datos", desc = "Precios del ahorro, copiar y pasar datos, tutorial y carga.", basicas = 99,
    claves = { "pEquitacion", "pMontura", "pDoble", "copiar", "traspaso", "editor", "respaldo", "tutorial", "cargarAlAbrir", "auditoria" } },
}
GL.PESTANAS_AJUSTES = PESTANAS_AJUSTES
-- 9.4.2: «Básico» con lo que necesita casi todo el mundo; las 7 pestañas de antes quedan en «Avanzado».
-- Va aparte de PESTANAS_AJUSTES para que el buscador no saque cada ajuste dos veces.
local BASICO = { id = "basico", nombre = "Básico", desc = "Lo que más se usa. Todo lo demás está en Avanzado.",
  claves = { "idioma", "escala", "alphaVentana", "tamTexto", "verFlecha", "marcaPantalla", "avisos", "comparador", "instructor", "minimapa", "sonidos" } }
local listaOpciones, botonesAjustes, descAjustes = {}, {}, nil
local botonesNivel = {}   -- 9.4.2: Básico y Avanzado

local function PestanaAjustes()
  local id = DB().pestanaAjustes
  if id == nil or id == "basico" then return BASICO end
  for _, t in ipairs(PESTANAS_AJUSTES) do if t.id == id then return t end end
  return PESTANAS_AJUSTES[1]
end

-- Coloca solo los controles de la pestaña elegida (los demás se ocultan). Lo que no tenga pestaña va a General.
-- 9.0: ajustes quitados porque otra cosa de la 9.0 hace lo mismo (siguen guardados, pero no se ven)
local QUITADOS = { compacto = true, opacidad = true, avisosPlegables = true, fondoZona = true, destello = true, transicion = true, fundido = true,
  -- 10.2.4: solo cambiaban la caja del paso antigua; la Guía nueva ya lleva todo esto siempre
  guiaClara = true, lineaAhora = true, chips = true, casillas = true, distanciaColor = true, segmentos = true, barritas = true, iconosTipo = true,
  hitos = true, recompensasPaso = true, retrato = true, fuentePaso = true, fuenteContorno = true, separadores = true, pasosLinea = true, llegada60 = true }
GL.AJUSTES_QUITADOS = QUITADOS
local RepartirPestanas   -- 9.4.2: se usa en ColocarOpciones, se define debajo
local verMas, botonVerMas = {}, nil   -- verMas[pestaña] = true: se ven también los ajustes avanzados
local controlesPestana = {}   -- rc2 (Q33): todos los controles de la pestaña abierta (también los avanzados ocultos)
local botonRestablecer, botonVentana = nil, nil

-- rc2 (Q33): restablecer los ajustes de UNA pestaña. Solo los controles cuyo valor depende de una única clave de
-- GuiaAventureroDB (se averigua leyendo el control con una tabla espía, sin escribir nada). El valor de serie es el
-- que el propio control da cuando esa clave no existe, y se aplica con su función de siempre (mismos efectos).
-- Nunca: idioma, tutorial, copiar/pasar datos, editor, copia de seguridad, carga ni precios (otra cuenta).
local NO_RESTABLECER = { auditoria = true, idioma = true, tutorial = true, copiar = true, traspaso = true, editor = true, respaldo = true, cargarAlAbrir = true,
  pEquitacion = true, pMontura = true, pDoble = true }
local function Leer(leer, nulas)
  local real = GuiaAventureroDB
  if type(real) ~= "table" then return false end
  local leidas, vistas = {}, {}
  local espia = setmetatable({}, {
    __index = function(_, k) if not vistas[k] then vistas[k] = true; leidas[#leidas + 1] = k end; if nulas and nulas[k] then return nil end; return real[k] end,
    __newindex = function() error("solo lectura") end,
  })
  GuiaAventureroDB = espia
  local ok, v = pcall(leer)
  GuiaAventureroDB = real
  return ok, v, leidas
end
-- A11-D16: ajustes que dependen de varias claves, de una tabla o de la propia flecha. No se pueden averiguar con la tabla
-- espía y el botón los dejaba como estaban sin decirlo; su valor de serie va aquí. (La bienvenida es de toda la cuenta: no.)
local SERIE = { animaciones = "todas", avisoObjetivoTam = "grande", rangosAuto = false, verFlecha = true, modo60 = "auto" }
local function RestablecerControles(lista)
  local n = 0
  for _, ctl in ipairs(lista) do
    local k = rawget(ctl, "claveOpcion")
    local leer, escribir = rawget(ctl, "leerRC2"), rawget(ctl, "escribirRC2")
    local serieFija = SERIE[k]
    if k and serieFija == nil and k:find("^n60_") then serieFija = true end
    if serieFija ~= nil and type(leer) == "function" and type(escribir) == "function" then
      local ok, actual = pcall(leer)
      if type(serieFija) == "boolean" then actual = actual and true or false end
      if ok and actual ~= serieFija and pcall(escribir, serieFija) then n = n + 1 end
    elseif k and not NO_RESTABLECER[k] and type(leer) == "function" and type(escribir) == "function" then
      local ok, actual, leidas = Leer(leer)
      if ok and #leidas == 1 then
        local ok2, serie = Leer(leer, { [leidas[1]] = true })
        if ok2 and serie == nil and rawget(ctl, "bola") then serie = false end   -- casilla: sin valor = apagada
        if ok2 and actual == nil and rawget(ctl, "bola") then actual = false end
        if ok2 and serie ~= nil and serie ~= actual then
          if pcall(escribir, serie) then n = n + 1 end
        end
      end
    end
  end
  return n
end
GL._restablecerControlesRC2 = RestablecerControles   -- pruebas
-- 10.2.4: lo que necesita la vista nueva de Ajustes (VistaOpciones103.lua)
GL.Ajustes103 = { PESTANAS = PESTANAS_AJUSTES, BASICO = BASICO, QUITADOS = QUITADOS, Elegida = PestanaAjustes, Controles = function() return listaOpciones, controles end,
  Restablecer = function(t, lista) botonRestablecer.pestana = t; controlesPestana = lista; botonRestablecer:GetScript("OnClick")(botonRestablecer) end, Ventana = function() botonVentana:GetScript("OnClick")(botonVentana) end }   -- directo: no depende de que el botón viejo se vea
GL._opcionesRC2 = function() return { restablecer = botonRestablecer, ventana = botonVentana, lista = controlesPestana, controles = controles } end   -- pruebas
local function FilaAuditoria()
  if controles.auditoria or not GL.CrearFilaAuditoria then return end
  local fila = GL.CrearFilaAuditoria(hijoOp)
  fila.claveOpcion = "auditoria"
  controles.auditoria = fila
  listaOpciones[#listaOpciones+1] = fila
end
GL.Ajustes103.Auditoria = FilaAuditoria
local function ColocarOpciones()
  if not hijoOp then return end
  local t = PestanaAjustes()
  -- La fila se crea al abrir Datos. El motor solo se construye al pulsar Iniciar.
  if t.id == "datos" then FilaAuditoria() end
  local enPestana, orden = {}, {}
  for _, p in ipairs(PESTANAS_AJUSTES) do for i, k in ipairs(p.claves) do enPestana[k] = p.id; orden[k] = i end end
  if t == BASICO then   -- 9.4.2: en Básico manda su propia lista, sin «Ver más ajustes»
    enPestana, orden = {}, {}
    for i, k in ipairs(BASICO.claves) do enPestana[k] = "basico"; orden[k] = i end
  end
  -- desde el buscador: si el ajuste buscado es avanzado, la pestaña se abre entera
  local buscado = DB().ajusteBuscado
  if buscado then
    if enPestana[buscado] == t.id and (orden[buscado] or 0) > (t.basicas or 99) then verMas[t.id] = true end
    DB().ajusteBuscado = nil
  end
  local mostrar, avanzados = {}, 0
  controlesPestana = {}
  for i, ctl in ipairs(listaOpciones) do
    local k = rawget(ctl, "claveOpcion")
    local pest = (k and enPestana[k]) or (t == BASICO and "-" or "general")
    if pest == t.id and not (k and QUITADOS[k]) then controlesPestana[#controlesPestana + 1] = ctl end
    if rawget(ctl, "oculto") or (k and QUITADOS[k]) then ctl:Hide()
    elseif pest == t.id then
      local o = (k and orden[k]) or (100 + i)
      if o > (t.basicas or 99) and not verMas[t.id] then avanzados = avanzados + 1; ctl:Hide()
      else
        if o > (t.basicas or 99) then avanzados = avanzados + 1 end
        table.insert(mostrar, { ctl = ctl, o = o })
      end
    else ctl:Hide() end
  end
  table.sort(mostrar, function(a, b) return a.o < b.o end)
  local y = 0
  for _, e in ipairs(mostrar) do
    local ctl = e.ctl
    ctl:ClearAllPoints()
    if type(rawget(ctl, "altoFila")) == "number" then
      ctl:SetPoint("TOPLEFT", hijoOp, "TOPLEFT", 0, y)
      ctl:SetPoint("TOPRIGHT", hijoOp, "TOPRIGHT", 0, y)
      y = y - ctl.altoFila
    elseif rawget(ctl, "deslizador") then
      ctl:SetPoint("TOPLEFT", hijoOp, "TOPLEFT", 0, y)
      ctl:SetPoint("TOPRIGHT", hijoOp, "TOPRIGHT", 0, y)
      y = y - 32
    else
      ctl:SetPoint("TOPLEFT", hijoOp, "TOPLEFT", 0, y - 2)
      y = y - 21
    end
    ctl:Show()
  end
  if botonVerMas then
    if avanzados > 0 then
      botonVerMas:ClearAllPoints()
      botonVerMas:SetPoint("TOPLEFT", hijoOp, "TOPLEFT", 0, y - 6)
      botonVerMas.texto:SetText(verMas[t.id] and L"Ver menos" or (L"Ver más ajustes (" .. avanzados .. ")"))
      botonVerMas:Show()
      y = y - 6 - 20
    else
      botonVerMas:Hide()
    end
  end
  -- rc2 (Q33/Q32): restablecer esta pestaña; en General y Básico, también la ventana
  if botonRestablecer then
    botonRestablecer:ClearAllPoints()
    botonRestablecer:SetPoint("TOPLEFT", hijoOp, "TOPLEFT", 0, y - 8)
    botonRestablecer.texto:SetText(L"Restablecer esta pestaña")
    botonRestablecer.pestana = t
    botonRestablecer:Show()
    y = y - 8 - 20
    local conVentana = t == BASICO or t.id == "general"
    if botonVentana then
      GL.Mostrar(botonVentana, conVentana)
      if conVentana then
        botonVentana:ClearAllPoints()
        botonVentana:SetPoint("TOPLEFT", hijoOp, "TOPLEFT", 0, y - 4)
        y = y - 4 - 20
      end
    end
  end
  altoOpciones = -y + 4
  if descAjustes then descAjustes:SetText(GL.colores.GRIS .. L(t.desc) .. GL.colores.FIN) end
  for _, b in ipairs(botonesAjustes) do b:SetActivo(b.pestana == t.id) end
  if botonesNivel[1] then
    botonesNivel[1]:SetActivo(t == BASICO); botonesNivel[2]:SetActivo(t ~= BASICO)
    if GL.panelOpciones then RepartirPestanas(GL.panelOpciones) end
  end
end

-- Los botones de las pestañas reparten el ancho del panel (también al cambiar el tamaño de la ventana).
RepartirPestanas = function(p)
  local n = #botonesAjustes
  if n == 0 then return end
  local ancho = (p and p:GetWidth()) or 0
  if type(ancho) ~= "number" or ancho <= 0 then ancho = ((GL.frame and GL.frame:GetWidth()) or 430) - GL.IZQ - GL.MARGEN end
  -- 9.4.2: arriba Básico y Avanzado; las 7 pestañas, en una segunda fila solo en Avanzado
  local avanzado = PestanaAjustes() ~= BASICO
  local y = 0
  if botonesNivel[1] then
    local wn = math.floor((ancho - 3) / 2)
    for i, b in ipairs(botonesNivel) do
      b:SetWidth(math.max(30, wn))
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", p, "TOPLEFT", (i - 1) * (wn + 3), 0)
    end
    y = -23
  end
  -- 9.4.2: con Básico/Avanzado arriba, las 7 pestañas van en dos filas (4 y 3): en una no cabían los nombres
  local porFila = botonesNivel[1] and 4 or n
  local filas = math.ceil(n / porFila)
  for i, b in ipairs(botonesAjustes) do
    local fila = math.floor((i - 1) / porFila)
    local enFila = math.min(porFila, n - fila * porFila)
    local w = math.floor((ancho - 3 * (enFila - 1)) / enFila)
    local col = (i - 1) % porFila
    b:SetWidth(math.max(30, w))
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", p, "TOPLEFT", col * (w + 3), y - fila * 23)
    GL.Mostrar(b, avanzado)
  end
  local extra = avanzado and (y - (filas - 1) * 23) or 0
  if descAjustes then descAjustes:ClearAllPoints(); descAjustes:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -26 + extra) end
  if scrollOp then
    scrollOp:ClearAllPoints()
    scrollOp:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -44 + extra)
    scrollOp:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -16, 0)
  end
  if barraOp then
    barraOp:ClearAllPoints()
    barraOp:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -44 + extra)
    barraOp:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 0, 0)
  end
end

local function RefrescarOpciones()
  for _, ctl in pairs(controles) do ctl.Actualizar() end
  if GL.panelOpciones then RepartirPestanas(GL.panelOpciones) end
  ColocarOpciones()
  AjustarScroll()
end

local function CrearScroll(p)
  scrollOp = CreateFrame("ScrollFrame", nil, p)
  scrollOp:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -44)   -- 8.9.5: encima van las pestañas de Ajustes
  scrollOp:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -16, 0)
  hijoOp = CreateFrame("Frame", nil, scrollOp)
  hijoOp:SetWidth(math.max(1, (GL.frame and GL.frame:GetWidth() or 430) - GL.IZQ - GL.MARGEN - 16))
  hijoOp:SetHeight(1)
  scrollOp:SetScrollChild(hijoOp)
  barraOp = CreateFrame("Slider", nil, p)
  barraOp:SetOrientation("VERTICAL")
  barraOp:SetWidth(10)
  barraOp:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -44)
  barraOp:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 0, 0)
  local pista = barraOp:CreateTexture(nil, "BACKGROUND")
  pista:SetPoint("TOP", barraOp, "TOP", 0, 0)
  pista:SetPoint("BOTTOM", barraOp, "BOTTOM", 0, 0)
  pista:SetWidth(4)
  pista:SetColorTexture(1, 1, 1, 0.12)
  local pulgar = barraOp:CreateTexture(nil, "OVERLAY")
  pulgar:SetWidth(8)
  pulgar:SetHeight(28)
  GL.PorTema(function() local a = GL.COLOR.acento; pulgar:SetColorTexture(a[1], a[2], a[3], 0.85) end)   -- 10.2.4: con el color del tema
  barraOp:SetThumbTexture(pulgar)
  barraOp:SetMinMaxValues(0, 0)
  barraOp:SetValueStep(1)
  barraOp:SetValue(0)
  barraOp:EnableMouse(true)
  barraOp:SetScript("OnValueChanged", function(self, v) scrollOp:SetVerticalScroll(v) end)
  scrollOp:EnableMouseWheel(true)
  scrollOp:SetScript("OnMouseWheel", function(self, delta)
    local minimo, maximo = barraOp:GetMinMaxValues()
    local v = (barraOp:GetValue() or 0) - delta * 36
    if v < minimo then v = minimo end
    if v > maximo then v = maximo end
    barraOp:SetValue(v)
  end)
  GL.Mostrar(barraOp, false)
  return hijoOp
end

local function CrearPanelOpciones()
  local frame = GL.frame
  local p = CreateFrame("Frame", nil, frame)
  -- 6.0.1: sin título ni botón Novedades; las subpestañas Ajustes y Novedades van encima
  p:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -(GL.ARRIBA + GL.ALTO_SUB))
  p:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  p:Hide()

  local db = DB()
  local lista = {}
  local h = CrearScroll(p)
  -- 8.9.5: fila de pestañas y una línea que dice qué hay en la elegida
  botonesNivel = {}
  for i, n in ipairs({ { "basico", L"Básico" }, { "avanzado", L"Avanzado" } }) do
    local b = GL.CrearBoton(p, n[2], function()
      if n[1] == "basico" then DB().pestanaAjustes = "basico"
      elseif PestanaAjustes() == BASICO then DB().pestanaAjustes = "general" end
      if barraOp then barraOp:SetValue(0) end
      ColocarOpciones(); AjustarScroll()
    end, nil, 20)
    if GL.Ayuda then GL.Ayuda(b, n[2], i == 1 and L(BASICO.desc) or L"Todos los ajustes, por temas.") end
    botonesNivel[i] = b
  end
  botonesAjustes = {}
  for _, t in ipairs(PESTANAS_AJUSTES) do
    local b = GL.CrearBoton(p, t.nombre, function()
      DB().pestanaAjustes = t.id
      if barraOp then barraOp:SetValue(0) end
      ColocarOpciones(); AjustarScroll()
    end, nil, 20)
    b.pestana = t.id
    if GL.Ayuda then GL.Ayuda(b, L(t.nombre), L(t.desc)) end
    table.insert(botonesAjustes, b)
  end
  RepartirPestanas(p)
  botonVerMas = GL.CrearBoton(h, L"Ver más ajustes", function()
    local id = PestanaAjustes().id
    verMas[id] = not verMas[id]
    ColocarOpciones(); AjustarScroll()
  end, nil, 20)
  botonVerMas:SetWidth(170)
  botonRestablecer = GL.CrearBoton(h, L"Restablecer esta pestaña", function(self)
    local t = self.pestana or PestanaAjustes()
    if InCombatLockdown and InCombatLockdown() then
      if GL.QoL then GL.QoL.Aviso(L"No se pueden restablecer ajustes en combate.", "ajustes") end
      return
    end
    local lista = {}
    for _, c in ipairs(controlesPestana) do lista[#lista + 1] = c end
    local function Hacer()
      local n = RestablecerControles(lista)
      Aplicar()
      if GL.AplicarAjustes then pcall(GL.AplicarAjustes) end
      if GL.Refrescar then pcall(GL.Refrescar) end
      if GL.Vista103 and GL.Vista103("opciones") then GL.Vista103("opciones").Refrescar() else RefrescarOpciones() end
      if GL.QoL then GL.QoL.Aviso((L"Pestaña «%s» restablecida: %d ajustes."):format(L(t.nombre), n), "ajustes") end
    end
    if not (GL.QoL and GL.QoL.Confirmar((L"¿Restablecer los ajustes de la pestaña «%s»? No borra tu progreso, tus guardados ni los ajustes de otras pestañas."):format(L(t.nombre)), Hacer)) then
      if GL.QoL then GL.QoL.Aviso(L"No se pudo pedir confirmación: no se ha restablecido nada.", "ajustes") end
    end
  end, nil, 20)
  botonRestablecer:SetWidth(190)
  if GL.Ayuda then GL.Ayuda(botonRestablecer, L"Restablecer esta pestaña", L"Vuelve a los valores de serie solo los ajustes de esta pestaña. Pide confirmación. No toca el idioma, los datos copiados, el editor ni las copias de seguridad.") end
  botonVentana = GL.CrearBoton(h, L"Restablecer posición y tamaño de la ventana", function()
    local function Hacer()
      if GL.RestablecerVentanaRC2 and GL.RestablecerVentanaRC2() and GL.QoL then GL.QoL.Aviso(L"Ventana en su posición y tamaño de serie.", "ventana") end
    end
    if not (GL.QoL and GL.QoL.Confirmar(L"¿Volver a la posición y el tamaño de serie de la ventana? No cambia nada más.", Hacer)) then
      if GL.QoL then GL.QoL.Aviso(L"No se pudo pedir confirmación: no se ha restablecido nada.", "ventana") end
    end
  end, nil, 20)
  botonVentana:SetWidth(260)
  if GL.Ayuda then GL.Ayuda(botonVentana, L"Restablecer posición y tamaño de la ventana", L"Solo la ventana principal: no borra datos, progreso ni ajustes. La flecha y la ventana compacta no se mueven.") end
  if GL.Ayuda then GL.Ayuda(botonVerMas, L"Ver más ajustes", L"Arriba van los ajustes que más se usan. Aquí salen los demás de esta pestaña.") end
  descAjustes = GL.Texto(p, "GameFontHighlightSmall")
  descAjustes:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -26)
  controles.escala = CrearDeslizador(h, L"Tamaño de la ventana", 0.6, 1.5, 0.05,
    function() return DB().escala or 1 end,
    function(v) DB().escala = v; Aplicar() end)
  controles.opacidad = CrearDeslizador(h, L"Opacidad del fondo", 0.2, 1, 0.05,
    function() return DB().opacidad or GL.COLOR.fondo[4] end,
    function(v) DB().opacidad = v; Aplicar() end)
  controles.alphaVentana = CrearDeslizador(h, L"Transparencia de la ventana", 0.3, 1, 0.05,   -- 9.0
    function() return DB().alphaVentana or 1 end,
    function(v) DB().alphaVentana = v; if GL.AplicarTransparencia then GL.AplicarTransparencia() end end,
    function(v) return math.floor(v * 100 + 0.5) .. " %" end)
  table.insert(lista, controles.alphaVentana)
  controles.flecha = CrearDeslizador(h, L"Tamaño de la flecha", 0.6, 2, 0.1,
    function() return DB().escalaFlecha or 1 end,
    function(v) DB().escalaFlecha = v; Aplicar() end)
  controles.tamTexto = CrearDeslizador(h, L"Tamaño del texto del paso", 0.8, 1.5, 0.05,
    function() return DB().tamTexto or 1 end,
    function(v) DB().tamTexto = v; if GL.AplicarTamTexto then GL.AplicarTamTexto() end end)
  -- A12-05: terminar el tutorial lo desactiva solo para este personaje.
  controles.tutorial = CrearCasilla(h, L"Mostrar el tutorial al conectar (este personaje)",
    L"Quita la marca para no verlo más con este personaje. Con /ga tutorial se puede ver igual.",
    function() return GL.TutorialPendienteR12 and GL.TutorialPendienteR12() or false end,
    function(v) DB().tutorialR12 = v == true end)
  table.insert(lista, controles.tutorial)
  controles.tema = CrearTemas(h)
  table.insert(lista, controles.tema)
  controles.copiar = CrearCopiar(h)   -- 7.5.4
  table.insert(lista, controles.copiar)
  if GL.CrearTraspaso then   -- 7.5.13
    controles.traspaso = GL.CrearTraspaso(h)
    table.insert(lista, controles.traspaso)
  end
  if GL.CrearFilaEditor then   -- 9.1: Editor de rutas
    controles.editor = GL.CrearFilaEditor(h)
    table.insert(lista, controles.editor)
  end
  if GL.CrearFilaRespaldo then   -- 9.1: copia de seguridad
    controles.respaldo = GL.CrearFilaRespaldo(h)
    table.insert(lista, controles.respaldo)
  end
  if GL.CrearEstiloRuta then   -- 7.6
    controles.estiloRuta = GL.CrearEstiloRuta(h)
    table.insert(lista, controles.estiloRuta)
  end
  if GL.OpcionesGraficos then   -- 8.8: Aspecto (Graficos.lua)
    local okG, extra = pcall(GL.OpcionesGraficos, h, CrearCasilla, CrearSelector)
    if okG and type(extra) == "table" then
      for i, ctl in ipairs(extra) do
        controles["grafico" .. i] = ctl
        table.insert(lista, ctl)
      end
    elseif not okG and GL.erroresCarga then
      table.insert(GL.erroresCarga, L"opciones de aspecto: " .. tostring(extra))
    end
  end
  table.insert(lista, controles.escala)
  table.insert(lista, controles.opacidad)
  table.insert(lista, controles.flecha)
  table.insert(lista, controles.tamTexto)
  -- 7.5.1: precios del ahorro (para toda la cuenta). 7.9.3: Equitación 100 o en Forever, con la primera montura (montura 0).
  local function Precio(k, def)
    return function() local c = GL.PreciosAhorro and GL.PreciosAhorro(); return (type(c) == "table" and c[k]) or def end,
      function(v) if type(GuiaAventureroCuenta) ~= "table" then GuiaAventureroCuenta = {} end
        if type(GuiaAventureroCuenta.precios) ~= "table" then GuiaAventureroCuenta.precios = {} end; GuiaAventureroCuenta.precios[k] = v
        if GL.Refrescar then GL.Refrescar() end end
  end
  local function Oro(v) return math.floor(v + 0.5) .. L" o" end
  local l1, e1 = Precio("equitacion", 100)
  controles.pEquitacion = CrearDeslizador(h, L"Ahorro: precio de la equitación", 0, 200, 1, l1, e1, Oro)
  local l2, e2 = Precio("montura", 0)
  controles.pMontura = CrearDeslizador(h, L"Ahorro: precio de la montura", 0, 200, 1, l2, e2, Oro)
  local l3, e3 = Precio("doble", 50)   -- B2-DAT-001
  controles.pDoble = CrearDeslizador(h, L"Ahorro: precio de la doble especialización", 0, 100, 1, l3, e3, Oro)
  table.insert(lista, controles.pEquitacion)
  table.insert(lista, controles.pMontura)
  table.insert(lista, controles.pDoble)

  local casillas = {
    { "alphaRaton", L"Ventana opaca al pasar el ratón", L"Con la ventana transparente, se ve entera mientras tienes el ratón encima.",
      function() return DB().alphaRaton ~= false end, function(v) DB().alphaRaton = v; if GL.AplicarTransparencia then GL.AplicarTransparencia() end end },
    { "bloqueada", L"Bloquear ventanas y flecha", L"No se mueven ni cambian de tamaño al arrastrarlas.",
      function() return DB().bloqueada end, function(v) DB().bloqueada = v end },
    { "verFlecha", L"Mostrar la flecha", L"La flecha que te lleva al destino del paso.",
      function() return GL.flecha and GL.flecha:IsShown() end,
      function(v) if (GL.flecha:IsShown() and true or false) ~= v then GL.AlternarFlecha() end end },
    { "recompensa", L"Recomendar la recompensa", L"Marca la recompensa que mejora tu equipo o la que más vale.",
      function() return DB().recompensa ~= false end, function(v) DB().recompensa = v end },
    { "instructor", L"Ayuda en los instructores",
      L"En el de clase, qué hechizos comprar por orden de prioridad y cuáles saltarte; en el de profesión, las recetas que usa la guía.",
      function() return DB().instructor ~= false end, function(v) DB().instructor = v end },
    { "marca", L"Punto de ruta del juego en el destino",
      L"Pone la marca del juego (mapa, minimapa y en pantalla) en el destino de la flecha.",
      function() return DB().marcaMapa ~= false end,
      function(v) DB().marcaMapa = v; if GL.ActualizarMarca then GL.ActualizarMarca(true) end end },
    { "marcaPantalla", L"Marcador en pantalla (como en retail)",
      L"Un rombo sobre el mundo con la distancia al destino de la flecha. Usa el punto de ruta del juego.",
      function() return DB().marcaPantalla ~= false end,
      function(v) DB().marcaPantalla = v; if v then DB().marcaMapa = true end
        if GL.AplicarMarcaPantalla then GL.AplicarMarcaPantalla(true) end
        if GL.ActualizarMarca then GL.ActualizarMarca(true) end end },
    { "rangosBarras", L"Rangos nuevos en las barras",
      L"Al aprender un rango nuevo de un hechizo que tienes en las barras, te pregunta si cambias los botones por el nuevo. /ga rangos lo busca cuando quieras.",
      function() return DB().rangosBarras ~= false end,
      function(v) DB().rangosBarras = v; if not v then DB().rangosAuto = false end
        if GL.ActualizarRangosBarras then GL.ActualizarRangosBarras(true) end end },
    { "rangosAuto", L"Poner los rangos nuevos sin preguntar",
      L"Cambia solo los botones de las barras al rango nuevo, sin el aviso (fuera de combate).",
      function() return DB().rangosBarras ~= false and DB().rangosAuto == true end,
      function(v) DB().rangosAuto = v; if v then DB().rangosBarras = true end
        if GL.ActualizarRangosBarras then GL.ActualizarRangosBarras(true) end end },
    { "guiaClara", L"Guía clara (Coger, Hacer, Entregar)",
      L"Cada misión del paso en una tarjeta con lo que hay que coger, hacer y entregar. Apagado: la caja del paso de antes, con Siguiente, Cerca de ti y Después.",
      function() return DB().guiaClara ~= false end,
      function(v) DB().guiaClara = v; if GL.Refrescar then GL.Refrescar() end end },
    { "pines", L"Destinos del paso en el mapa del mundo", L"Iconos de recoger, objetivo y entregar en el mapa.",
      function() return DB().pinesMapa ~= false end,
      function(v) DB().pinesMapa = v; if GL.ActualizarPines then GL.ActualizarPines() end end },
    { "minimapa", L"Botón en el minimapa", L"Clic: mostrar u ocultar la guía. Clic derecho: opciones.",
      function() return DB().minimapa ~= false end,
      function(v) DB().minimapa = v; if boton then GL.Mostrar(boton, v) end end },
    { "destello", L"Destello al cambiar de paso", L"La caja del paso brilla un momento cuando pasas a otro paso.",
      function() return DB().destello ~= false end, function(v) DB().destello = v end },
    { "compacto", L"Modo compacto", L"Una ventana pequeña con el paso actual y el destino.",
      function() return DB().compacto end,
      function(v) if v then GL.EntrarCompacto() else GL.SalirCompacto() end end },
    { "discretoCombate", L"Modo discreto durante el combate", L"Oculta la ventana principal y la flecha mientras estás en combate. Al terminar, restaura solo lo que estaba visible. No modifica la ruta ni el progreso.",
      function() return DB().discretoCombate == true end,
      function(v) DB().discretoCombate = v; if GL.ModoDiscretoCombate then
        if not v then GL.ModoDiscretoCombate(false)
        elseif InCombatLockdown and InCombatLockdown() then GL.ModoDiscretoCombate(true) end end end },
    { "comparador", L"Comparador de equipo en los tooltips", L"En las piezas que puedes equiparte: diferencia de estadísticas con lo que llevas en esa ranura y si es mejor o peor según lo que busca la guía para tu clase.",
      function() return DB().comparador ~= false end, function(v) DB().comparador = v end },
    { "avisoMejora", GL.V103.T("Aviso al conseguir una mejora", "Alert when you get an upgrade"), GL.V103.T("Cuando entra en tus bolsas una pieza mejor que la que llevas, sale un aviso con un botón para equiparla.", "When a piece better than the one you wear reaches your bags, an alert shows with a button to equip it."),
      function() return DB().avisoMejora ~= false end, function(v) DB().avisoMejora = v end },
    { "autoReparar", L"Reparar automáticamente con mi oro", L"Al abrir un vendedor que repara, solicita reparar todo con tu oro si hay saldo suficiente, respetando la reserva si está activada. Mayús al abrirlo: no repara.",
      function() return DB().autoReparar == true end, function(v) DB().autoReparar = v end },
    { "avisos", L"Avisos de equipo, bolsas y comida", L"En la pestaña Guía: pieza a punto de romperse, pocos huecos en las bolsas (con qué tirar), objetos de misión que ya no usas y poca comida o agua.",
      function() return DB().avisos ~= false end, function(v) DB().avisos = v; if GL.Refrescar then GL.Refrescar() end end },
    { "grupo", L"Compartir tu paso con el grupo", L"Con compañeros de grupo que lleven la guía: ves en qué paso va cada uno y qué misiones podéis compartir.",
      function() return DB().grupo ~= false end, function(v) DB().grupo = v; if GL.Refrescar then GL.Refrescar() end end },
    { "retrato", L"Retrato del PNJ en el paso", L"El PNJ al que vas, en la caja del paso. Clic en el retrato: lo selecciona si está cerca.",
      function() return DB().retrato ~= false end, function(v) DB().retrato = v; if GL.Refrescar then GL.Refrescar() end end },
    { "celebracion", L"Celebración al subir de nivel", L"Al subir de nivel o acabar una sección: un resumen y los hechizos nuevos con su icono y su precio.",
      function() return DB().celebracion ~= false end, function(v) DB().celebracion = v end },
    { "minimapaDestinos", L"Destinos del paso en el minimapa", L"Los iconos de recoger, objetivo y entregar también en el minimapa.",
      function() return DB().minimapaDestinos ~= false end, function(v) DB().minimapaDestinos = v end },
    { "bienvenida", L"Bienvenida al conectar", L"La ventana con dónde lo dejaste y cuánto te falta para el siguiente nivel. Vale para todos tus personajes (también se quita con «No volver a mostrar» en la propia ventana).",
      function() return DB().bienvenida ~= false and not (type(GuiaAventureroCuenta) == "table" and GuiaAventureroCuenta.bienvenida == false) end,
      function(v)
        if type(GuiaAventureroCuenta) ~= "table" then GuiaAventureroCuenta = {} end
        GuiaAventureroCuenta.bienvenida = v; DB().bienvenida = v
      end },
    { "flechaColor", L"Flecha de colores según la distancia", L"Verde cerca, amarilla a media distancia y roja lejos. Apagado: siempre del mismo color.",
      function() return DB().flechaColor ~= false end, function(v) DB().flechaColor = v end },
    { "autoSeguimiento", L"Seguir las misiones del paso", L"Pone en el seguimiento de misiones las del paso actual y quita las que puso el addon al cambiar de paso.",
      function() return DB().autoSeguimiento ~= false end, function(v) DB().autoSeguimiento = v; if GL.ActualizarSeguimiento976 then pcall(GL.ActualizarSeguimiento976) end end },
    { "sonidos", L"Sonidos", L"Suena al llegar a un destino, al completar los objetivos de una misión y al pasar de paso.",
      function() return DB().sonidos == true end, function(v) DB().sonidos = v end },
    { "barraBuffs", L"Buffs y mascota en pantalla", L"Iconos debajo de la flecha con los buffs que te faltan (en grupo, cuántos lo tienen) y el estado de tu mascota o demonio.",
      function() return DB().barraBuffs ~= false end, function(v) DB().barraBuffs = v end },
    { "ahorro", L"Ahorro para el nivel 40", L"Desde el nivel 1, en Guía > Avisos: el oro para equitación (con la primera montura) y doble especialización.",
      function() return DB().ahorro ~= false end, function(v) DB().ahorro = v; if GL.Refrescar then GL.Refrescar() end end },
    { "infoContextual", L"Información contextual en objetos", L"Añade al tooltip de los objetos su nivel, nivel requerido, tipo y valor de venta cuando el cliente proporciona esos datos. Solo informa: no vende ni modifica objetos.",
      function() return DB().infoContextual ~= false end, function(v) DB().infoContextual = v end },
  }
  -- 9.0: ajustes que añaden otros archivos (Interfaz.lua y demás), cada uno en su pestaña
  for _, c in ipairs(GL.ajustesInterfaz or {}) do
    table.insert(casillas, c)
    local dentro = false
    for _, t in ipairs(PESTANAS_AJUSTES) do for _, k in ipairs(t.claves) do if k == c[1] then dentro = true end end end
    if not dentro and c.pestana then
      for _, t in ipairs(PESTANAS_AJUSTES) do if t.id == c.pestana then table.insert(t.claves, c[1]) end end
    end
  end
  for i = 1, #casillas do
    local c = casillas[i]
    if c.opciones then   -- 9.0: ajuste de elegir entre varios valores
      controles[c[1]] = CrearSelector(h, c[2], c.opciones, c[4], c[5])
    else
      controles[c[1]] = CrearCasilla(h, L(c[2]), L(c[3]), c[4], c[5])
    end
    table.insert(lista, controles[c[1]])
  end

  -- 8.9.5: cada control sabe su clave para ir a su pestaña
  local claves = { escala = controles.escala, opacidad = controles.opacidad, alphaVentana = controles.alphaVentana, flecha = controles.flecha, tamTexto = controles.tamTexto,
    tutorial = controles.tutorial, tema = controles.tema, copiar = controles.copiar, traspaso = controles.traspaso, editor = controles.editor, respaldo = controles.respaldo,
    estiloRuta = controles.estiloRuta, pEquitacion = controles.pEquitacion, pMontura = controles.pMontura, pDoble = controles.pDoble }
  for i = 1, #casillas do claves[casillas[i][1]] = controles[casillas[i][1]] end
  for k, ctl in pairs(claves) do if type(ctl) == "table" then ctl.claveOpcion = k end end
  listaOpciones = lista
  if p.HookScript then p:HookScript("OnSizeChanged", function() RepartirPestanas(p) end) end
  ColocarOpciones()
  GL.modos.opciones = { panel = p, refrescar = RefrescarOpciones }
  GL.EtiquetaAjuste = function(k)   -- 9.0: el buscador
    local c = controles[k]
    if type(c) ~= "table" then return nil end
    if rawget(c, "etiqueta") then return c.etiqueta end
    local t = rawget(c, "texto")
    if t and t.GetText then local ok, x = pcall(t.GetText, t); if ok and type(x) == "string" and x ~= "" then return x end end
    return nil
  end
  GL.panelOpciones = p
end

------------------------------------------------------------------------
-- Automatismos (6.0.2): lo que la guía hace sola, cada uno con su descripción a la vista y su estado
------------------------------------------------------------------------
local AUTOS = {
  { "Pasos", {
    { "auto", "Avance automático de pasos", "Pasa solo los pasos cuyas misiones ya tienes hechas." },
    { "autoDestino", "Siguiente destino al llegar", "Al llegar a un destino del paso, la flecha pasa sola al siguiente." },
  } },
  { "Misiones", {
    { "autoMisiones", "Aceptar y entregar las misiones de la guía", "En las rutas de facción del 1 al 59, recoge y entrega siempre a mano. En el resto, Mayús permite hacerlo a mano." },
  } },
  { "Instructores", {
    { "autoHechizos", "Aprender los hechizos recomendados", "Compra los marcados con Compra, lo más importante primero. Mayús al abrirlo para no hacerlo." },
    { "autoRecetas", "Aprender las recetas de la guía", "En el instructor de profesión: el rango nuevo y las recetas que usa la guía." },
  } },
  { "Vendedor", {
    { "autoReparar", "Reparar automáticamente con mi oro", "Al abrir un vendedor que repara, solicita reparar todo con tu oro si hay saldo suficiente, respetando la reserva si está activada. Mayús al abrirlo: no repara." },
    { "autoVender", "Vender lo gris", "Al abrir un vendedor, solicita la venta de basura gris confirmada y muestra su valor estimado. Conserva equipo, materiales y objetos de misión. Mayús al abrirlo para no hacerlo." },
  } },
  { "Talentos", {
    { "autoTalentos", "Poner los talentos de la guía al subir de nivel", "Sigue el plan de Personaje > Talentos. Nunca quita puntos." },
  } },
}

local filasAuto, cuentaAuto, modoAuto = {}, nil, nil

local function Encendido(k)
  -- Venta y reparación requieren permiso explícito, igual que en Mejoras.lua.
  if k == "autoVender" or k == "autoReparar" then return DB()[k] == true end
  return DB()[k] ~= false
end

local function PonerAuto(k, v)
  if k == "auto" then
    if Encendido("auto") ~= v then GL.AlternarAuto() end   -- avisa en el chat y sincroniza como /ga auto
  else
    DB()[k] = v
    if GL.NotificarAutomatismo then GL.NotificarAutomatismo(k, v) end
  end
end

local function RefrescarAutomatismos()
  local n = 0
  for i = 1, #filasAuto do
    local f = filasAuto[i]
    local on = Encendido(f.clave)
    if on then n = n + 1 end
    f.estado.texto:SetText(on and L"Encendido" or L"Apagado")
    f.estado:SetActivo(on)
    if not on then f.estado.texto:SetTextColor(GL.COLOR.gris[1], GL.COLOR.gris[2], GL.COLOR.gris[3]) end
  end
  cuentaAuto:SetText(L"Encendidos: " .. GL.colores.AMARILLO .. n .. L" de " .. #filasAuto .. GL.colores.FIN)
  -- 9.6: el interruptor de arriba, como en el tutorial
  if modoAuto then
    local a, b, c = Encendido("auto"), Encendido("autoDestino"), Encendido("autoTalentos")
    local todo, nada = a and b and c, not a and not b and not c
    modoAuto.auto:SetActivo(todo); modoAuto.mano:SetActivo(nada)
    modoAuto.texto:SetText(todo and L"La guía avanza sola, mueve la flecha al llegar y pone tus talentos al subir de nivel."
      or nada and L"Tú pulsas «Siguiente», eliges adónde va la flecha y pones los talentos."
      or L"A tu medida: tienes unos encendidos y otros no. Cámbialos uno a uno aquí debajo.")
  end
end

GL.Auto103 = { AUTOS = AUTOS, Encendido = Encendido, Poner = PonerAuto }   -- 10.2.4: para VistaOpciones103.lua

local function CrearPanelAutomatismos()
  local frame = GL.frame
  local p = CreateFrame("Frame", nil, frame)
  p:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -(GL.ARRIBA + GL.ALTO_SUB))
  p:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  p:Hide()
  if p.SetClipsChildren then p:SetClipsChildren(true) end   -- con la ventana muy baja, no se sale por el pie
  -- 9.6: arriba, Automático o Lo hago yo (lo mismo que se elige en el tutorial)
  local function Modo(v)
    for _, k in ipairs({ "auto", "autoDestino", "autoTalentos" }) do PonerAuto(k, v) end
    if GL.ProgramarSync then GL.ProgramarSync() end
    RefrescarAutomatismos()
  end
  modoAuto = {}
  modoAuto.auto = GL.CrearBoton(p, L"Automático", function() Modo(true) end, nil, 22)
  modoAuto.mano = GL.CrearBoton(p, L"Lo hago yo", function() Modo(false) end, nil, 22)
  modoAuto.auto:SetWidth(120); modoAuto.mano:SetWidth(120)
  modoAuto.auto:SetPoint("TOPLEFT", p, "TOPLEFT", 0, 0)
  modoAuto.mano:SetPoint("LEFT", modoAuto.auto, "RIGHT", 6, 0)
  GL.Ayuda(modoAuto.auto, L"Automático", L"La guía avanza y pone los talentos")
  GL.Ayuda(modoAuto.mano, L"Lo hago yo", L"Tú avanzas y pones los talentos")
  modoAuto.texto = GL.Texto(p, "GameFontDisableSmall")
  modoAuto.texto:SetPoint("TOPLEFT", modoAuto.auto, "BOTTOMLEFT", 0, -5)
  modoAuto.texto:SetPoint("RIGHT", p, "RIGHT", 0, 0)
  cuentaAuto = GL.Texto(p, "GameFontHighlightSmall")
  cuentaAuto:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -56)
  cuentaAuto:SetPoint("RIGHT", p, "RIGHT", -104, 0); GL.UnaLinea(cuentaAuto)   -- 7.6.1: dentro del marco
  local apagar = GL.CrearBoton(p, L"Apagar todos", function()
    for i = 1, #filasAuto do PonerAuto(filasAuto[i].clave, false) end
    RefrescarAutomatismos()
  end, nil, 20)
  apagar:SetWidth(96)
  apagar:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -52)
  GL.Ayuda(apagar, L"Apagar todos", L"Apaga los automatismos de esta lista. Los de Ajustes se configuran por separado.")

  local y = -80
  for _, grupo in ipairs(AUTOS) do
    local t = GL.Texto(p, "GameFontNormal")
    t:SetPoint("TOPLEFT", p, "TOPLEFT", 0, y)
    t:SetText(L(grupo[1]))
    local linea = p:CreateTexture(nil, "ARTWORK")
    linea:SetHeight(1)
    linea:SetColorTexture(1, 1, 1, 0.08)
    linea:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -3)
    linea:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    y = y - 20
    for _, a in ipairs(grupo[2]) do
      local f = { clave = a[1] }
      f.estado = GL.CrearBoton(p, "", function()
        PonerAuto(f.clave, not Encendido(f.clave))
        RefrescarAutomatismos()
      end, nil, 18)
      f.estado:SetWidth(64)   -- 10.0.1: 74 -> 64 (Encendido / Apagado caben)
      f.estado:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, y)
      GL.Ayuda(f.estado, L(a[2]), L(a[3]))
      f.nombre = GL.Texto(p, "GameFontHighlight")
      f.nombre:SetPoint("TOPLEFT", p, "TOPLEFT", 0, y - 1)
      f.nombre:SetPoint("RIGHT", f.estado, "LEFT", -8, 0)
      -- 10.0.1 (C3): con la ventana de 400 px un nombre largo pasa a dos líneas en vez de cortarse
      local _, letras = string.gsub(L(a[2]), "[^\128-\191]", "")
      local lineasN = (letras > 38) and 2 or 1   -- también con el ancho mínimo (380)
      if lineasN == 1 then GL.UnaLinea(f.nombre) end
      f.nombre:SetText(L(a[2]))
      f.desc = GL.Texto(p, "GameFontDisableSmall")
      f.desc:SetPoint("TOPLEFT", f.nombre, "BOTTOMLEFT", 0, -2)
      f.desc:SetPoint("RIGHT", f.estado, "LEFT", -8, 0)
      f.desc:SetText(L(a[3]))
      local lineas = math.max(1, math.ceil(string.len(L(a[3])) / 58))   -- estimado: el alto real no se sabe hasta mostrarlo
      y = y - 4 - lineasN * 14 - lineas * 12 - 6
      table.insert(filasAuto, f)
    end
  end
  GL.modos.automatismos = { panel = p, refrescar = RefrescarAutomatismos }
end

function GL.AbrirAutomatismos()
  local db = DB()
  if db.franja and GL.PonerTamano then GL.PonerTamano("completo")
  elseif db.compacto then GL.SalirCompacto() end
  if GL.frame then GL.frame:Show(); db.oculto = false end
  GL.AbrirModo("automatismos")
end

function GL.AbrirOpciones()
  local db = DB()
  if db.franja and GL.PonerTamano then GL.PonerTamano("completo")
  elseif db.compacto then GL.SalirCompacto() end
  if GL.frame then GL.frame:Show(); db.oculto = false end
  GL.AbrirModo("opciones")
end

-- 7.3: abre Ajustes y resalta una opción (marco del color del aviso que parpadea unos segundos)
local resalte = nil
function GL.ResaltarAjuste(clave)
  if GL.Vista103 and GL.PanelModoR10 and not GL.SinVistas103 and GL.Ajustes103.Buscar then   -- 10.2.4: la vista nueva abre su categoría y la marca
    GL.Ajustes103.Buscar(clave)
    GL.AbrirOpciones()
    return
  end
  GL.AbrirOpciones()
  local c = controles[clave]
  if not c then return end
  if scrollOp then scrollOp:SetVerticalScroll(0); if barraOp then barraOp:SetValue(0) end end
  if not resalte then
    resalte = CreateFrame("Frame", nil, hijoOp, PLANTILLA)
    GL.Caja(resalte, { 1, 0.82, 0, 0.12 }, { 1, 0.82, 0, 1 })
    resalte:SetScript("OnUpdate", function(self, dt)
      self.t = (self.t or 0) + dt
      if self.t > 5 then self:Hide(); return end
      self:SetAlpha(0.55 + 0.45 * math.abs(math.cos(self.t * 3)))
    end)
  end
  resalte:ClearAllPoints()
  resalte:SetPoint("TOPLEFT", c, "TOPLEFT", -4, 4)
  resalte:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", -4, -4)
  resalte:SetPoint("RIGHT", hijoOp, "RIGHT", 0, 0)
  resalte:SetFrameLevel(math.max(0, (c:GetFrameLevel() or 1) - 1))
  resalte.t = 0
  resalte:SetAlpha(1)
  resalte:Show()
end

------------------------------------------------------------------------
-- Botones de la cabecera: modo compacto y opciones (junto al de la flecha)
------------------------------------------------------------------------
local function BotonCabecera(icono, x, funcion, titulo, ayuda)
  -- 9.0: van abajo en la barra lateral (x: -70 el de tamaño, -100 el de opciones)
  if GL.BotonLateral then
    local b = GL.BotonLateral(nil, titulo, icono, ayuda, funcion)
    b:SetPoint("BOTTOMLEFT", GL.frame, "BOTTOMLEFT", GL.LAT_X or (GL.RAIL - 36) / 2, x == -100 and 6 or 6 + (GL.LAT_PASO or 34))   -- 10.0.1: 8/42 -> 6/32
    return b
  end
  local b = GL.CrearBoton(GL.frame, "", funcion, nil, 26)
  b:SetWidth(26)
  b:SetPoint("TOPRIGHT", GL.frame, "TOPRIGHT", x, -12)
  local t = b:CreateTexture(nil, "ARTWORK")
  t:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -3)
  t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -3, 3)
  GL.PonerIcono(t, icono)
  GL.Ayuda(b, titulo, ayuda)
  return b
end

------------------------------------------------------------------------
-- Botón del minimapa
------------------------------------------------------------------------
local function ColocarBoton()
  local angulo = math.rad(DB().anguloMinimapa or 200)
  local radio = (Minimap:GetWidth() or 140) / 2 + 8
  boton:ClearAllPoints()
  boton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angulo) * radio, math.sin(angulo) * radio)
end

local function CrearBotonMinimapa()
  if not Minimap then return end
  boton = CreateFrame("Button", "GuiaAventureroBotonMinimapa", Minimap)
  boton:SetWidth(31)
  boton:SetHeight(31)
  boton:SetFrameStrata("MEDIUM")
  boton:SetFrameLevel(8)
  boton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  boton:RegisterForDrag("LeftButton")
  boton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  local fondo = boton:CreateTexture(nil, "BACKGROUND")
  fondo:SetWidth(20)
  fondo:SetHeight(20)
  fondo:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  fondo:SetPoint("TOPLEFT", boton, "TOPLEFT", 7, -5)
  local icono = boton:CreateTexture(nil, "ARTWORK")
  icono:SetWidth(18)
  icono:SetHeight(18)
  icono:SetPoint("TOPLEFT", boton, "TOPLEFT", 7, -6)
  GL.PonerIcono(icono, GL.RUTA.icono)
  local borde = boton:CreateTexture(nil, "OVERLAY")
  borde:SetWidth(53)
  borde:SetHeight(53)
  borde:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  borde:SetPoint("TOPLEFT", boton, "TOPLEFT", 0, 0)

  boton:SetScript("OnClick", function(self, raton)
    if raton == "RightButton" then GL.AbrirOpciones() else GL.AlternarVentana() end
  end)
  boton:SetScript("OnDragStart", function(self)
    if DB().bloqueada then return end
    self:SetScript("OnUpdate", function()
      if DB().bloqueada then self:SetScript("OnUpdate", nil); return end
      local mx, my = Minimap:GetCenter()
      local px, py = GetCursorPosition()
      local escala = Minimap:GetEffectiveScale()
      if not NumeroControl(mx) or not NumeroControl(my) or not NumeroControl(px) or not NumeroControl(py)
          or not NumeroControl(escala) or escala <= 0 then return end
      px, py = px / escala, py / escala
      if not NumeroControl(px) or not NumeroControl(py) or (px == mx and py == my) then return end
      DB().anguloMinimapa = math.deg(math.atan2(py - my, px - mx)) % 360
      ColocarBoton()
    end)
  end)
  boton:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  boton:HookScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
  boton:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L"Guía del Aventurero", 1, 0.82, 0)
    local s = GL.PasoActual()
    if s then
      local tramo, n = GL.TramoActual()
      GameTooltip:AddLine(GL.TituloTramo(tramo or s) .. " · " .. GL.TextoContador(), 1, 1, 1)
      GameTooltip:AddLine(GL.TextoZonas(n, true), 0.75, 0.75, 0.8, true)
    end
    GameTooltip:AddLine(L"Clic: mostrar u ocultar la guía", 0.62, 0.62, 0.62)
    GameTooltip:AddLine(L"Clic derecho: opciones", 0.62, 0.62, 0.62)
    GameTooltip:AddLine(L"Arrastra para moverlo alrededor del minimapa", 0.62, 0.62, 0.62)
    GameTooltip:Show()
  end)
  boton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  ColocarBoton()
  GL.Mostrar(boton, DB().minimapa ~= false)
end

-- Botón de la lista de addons del minimapa (cliente moderno): lo pide el .toc con AddonCompartmentFunc.
function GuiaAventurero_Compartimento(_, raton)
  if not GL.frame then return end
  if raton == "RightButton" then GL.AbrirOpciones() else GL.AlternarVentana() end
end

-- Entrada en Opciones > AddOns del juego, que explica dónde están las opciones.
local function RegistrarEnAjustes()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local panel = CreateFrame("Frame")
  local t = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  t:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -16)
  t:SetText(L"Guía del Aventurero")
  local d = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -10)
  d:SetWidth(520)
  d:SetJustifyH("LEFT")
  d:SetText(L"Las opciones están en la propia ventana de la guía: botón de la rueda dentada, clic derecho en el " ..
    L"botón del minimapa.\n\n" .. GL.AUTOR)
  local ok, abrir = pcall(CreateFrame, "Button", nil, panel, "UIPanelButtonTemplate")
  if ok and abrir then
    abrir:SetWidth(200)
    abrir:SetHeight(24)
    abrir:SetPoint("TOPLEFT", d, "BOTTOMLEFT", 0, -16)
    abrir:SetText(L"Abrir las opciones de la guía")
    abrir:SetScript("OnClick", function()
      if SettingsPanel and HideUIPanel then pcall(HideUIPanel, SettingsPanel) end
      GL.AbrirOpciones()
    end)
  end
  local ok2, categoria = pcall(Settings.RegisterCanvasLayoutCategory, panel, L"Guía del Aventurero")
  if ok2 and categoria then pcall(Settings.RegisterAddOnCategory, categoria) end
end

------------------------------------------------------------------------
-- Inicio, refresco y comandos
------------------------------------------------------------------------
table.insert(GL.alIniciar, function()
  local db = DB()
  CrearCompacto()
  CrearPanelOpciones()
  CrearPanelAutomatismos()
  GL.ui.botonCompacto = BotonCabecera(ICONO_COMPACTO, -70, function() GL.EntrarCompacto() end,
    L"Modo compacto", L"Una ventana pequeña con el paso actual y el destino.")
  -- 9.7.9.8: «‹ Volver a compacta», encima de la ventana grande, solo cuando la abriste desde la compacta
  if GL.frame then
    local v = GL.CrearBoton(GL.frame, L"‹ Volver a compacta", function() GL.VolverACompacta() end, nil, 20, "accion")
    v:SetWidth(140)
    v:SetPoint("BOTTOMRIGHT", GL.frame, "TOPRIGHT", 0, 2)
    GL.Ayuda(v, L"Volver a compacta", L"Vuelve a la ventana compacta, con el paso y la flecha como estaban.")
    GL.ui.volverCompacta = v
    GL.ActualizarVolverCompacta()
  end
  if C_Timer and C_Timer.After then C_Timer.After(2, function() pcall(GL.PintarIconosCompacta) end) end   -- Oro, Buscar... se crean después
  GL.ui.botonOpciones = BotonCabecera(ICONO_OPCIONES, -100, function()
    if db.modo == "opciones" or db.modo == "automatismos" or db.modo == "novedades" then GL.AbrirModo("guia") else GL.AbrirModo("opciones") end
  end, L"Opciones", L"Tamaño, transparencia, misiones automáticas, mapa y más.")
  CrearBotonMinimapa()
  pcall(RegistrarEnAjustes)
  Aplicar()
  if db.compacto then
    GL.frame:Hide()
    if not db.ocultoCompacto then compacto:Show() end
  end
end)

table.insert(GL.trasRefrescar, function()
  RefrescarCompacto()
  if GL.ui.botonOpciones then GL.ui.botonOpciones:SetActivo(DB().modo == "opciones") end
end)

table.insert(GL.alReiniciar, function()
  local db = DB()
  db.escala, db.opacidad, db.escalaFlecha, db.posCompacto, db.anguloMinimapa = nil, nil, nil, nil, nil
  db.alphaVentana, db.alphaRaton = nil, nil
  db.tamTexto, db.soloPasoCompactoQA = nil, nil
  if GL.AplicarTamTexto then GL.AplicarTamTexto() end
  if db.compacto then GL.SalirCompacto() end
  if compacto then
    compacto:ClearAllPoints()
    compacto:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -200)
  end
  if boton then ColocarBoton() end
  Aplicar()
end)

GL.comandos["opciones"] = function() GL.AbrirOpciones() end
GL.comandos["compacto"] = function()
  if DB().compacto then GL.SalirCompacto() else GL.EntrarCompacto() end
end
GL.comandos["minimapa"] = function()
  local db = DB()
  db.minimapa = (db.minimapa == false)
  if boton then GL.Mostrar(boton, db.minimapa) end
  GL.Mensaje(L"botón del minimapa " .. (db.minimapa and L"visible." or L"oculto."))
end

-- rc2: textos nuevos (Q32/Q33)
if GL.AnadirIngles then GL.AnadirIngles({
  ["Reparar automáticamente con mi oro"] = "Automatically repair with my gold",
  ["Restablecer esta pestaña"] = "Reset this tab",
  ["No se pueden restablecer ajustes en combate."] = "Settings cannot be reset in combat.",
  ["Pestaña «%s» restablecida: %d ajustes."] = "Tab “%s” reset: %d settings.",
  ["¿Restablecer los ajustes de la pestaña «%s»? No borra tu progreso, tus guardados ni los ajustes de otras pestañas."] =
    "Reset the settings of the “%s” tab? It does not erase your progress, your saved data or the settings of other tabs.",
  ["No se pudo pedir confirmación: no se ha restablecido nada."] = "Confirmation could not be requested: nothing was reset.",
  ["Vuelve a los valores de serie solo los ajustes de esta pestaña. Pide confirmación. No toca el idioma, los datos copiados, el editor ni las copias de seguridad."] =
    "Restores the default values of this tab's settings only. Asks for confirmation. It does not touch the language, copied data, the editor or backups.",
  ["Restablecer posición y tamaño de la ventana"] = "Reset window position and size",
  ["Ventana en su posición y tamaño de serie."] = "Window back to its default position and size.",
  ["¿Volver a la posición y el tamaño de serie de la ventana? No cambia nada más."] = "Return the window to its default position and size? Nothing else changes.",
  ["Solo la ventana principal: no borra datos, progreso ni ajustes. La flecha y la ventana compacta no se mueven."] =
    "Main window only: it does not erase data, progress or settings. The arrow and the compact window do not move.",
}) end
