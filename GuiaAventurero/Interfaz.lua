-- Interfaz.lua (9.0): estilo moderno. Barra de experiencia siempre visible arriba (con lo que darán las misiones
-- completadas sin entregar y la descansada), nivel en el retrato y la barra que se queda en pantalla durante el
-- combate cuando la ventana se oculta. La barra lateral de iconos la crea GuiaAventurero.lua (GL.BotonLateral).
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local BLANCO8 = "Interface\\Buttons\\WHITE8X8"

local function DB() return GuiaAventureroDB or {} end
local function Si(k) return DB()[k] ~= false end
local function Num(v) return type(v) == "number" and v or nil end
local function Probar(fn, nombre, ...)
  local ok, err = pcall(fn, ...)
  if not ok and GL.Fallo(nombre, err) and GL.Mensaje then GL.Mensaje(L"error en " .. nombre .. ": " .. tostring(err)) end
end
local function Miles(n)
  return GL.FormatoMiles(n)
end
local function Porcentaje(v)
  if v >= 10 or v == 0 then return tostring(math.floor(v + 0.5)) end
  return GL.FormatoDecimal(string.format("%.1f", v))
end

local NIVEL_MAX = 60
-- colores de la barra (9.0): morado la XP, naranja lo de las misiones completadas, azul la descansada
local COL = {
  xp = { 0.64, 0.30, 0.88 }, xp2 = { 0.42, 0.13, 0.62 },
  mision = { 1, 0.60, 0.18 }, misionTexto = "|cffff9a2e",
  descansada = { 0.29, 0.55, 1 }, descansadaTexto = "|cff5ea2ff",
}
GL.COLORES_XP = COL   -- el modo daltónico los cambia

------------------------------------------------------------------------
-- XP de las misiones del diario que ya están completas (listas para entregar)
------------------------------------------------------------------------
local function Completa(q, indice)
  if C_QuestLog and C_QuestLog.IsComplete then
    local ok, r = pcall(C_QuestLog.IsComplete, q)
    if ok and r ~= nil then return r and true or false end
  end
  if indice and GetQuestLogTitle then
    local ok, _, _, _, _, _, completa = pcall(GetQuestLogTitle, indice)
    if ok then return completa == 1 or completa == true end
  end
  return false
end

local function XPDeMision(q, indice)
  if not GetQuestLogRewardXP then return 0 end
  local ok, v = pcall(GetQuestLogRewardXP, q)
  if ok and Num(v) and v > 0 then return v end
  -- clientes antiguos: la recompensa es de la misión elegida en el diario
  if indice and SelectQuestLogEntry then
    local antes = GetQuestLogSelection and GetQuestLogSelection()
    pcall(SelectQuestLogEntry, indice)
    local ok2, v2 = pcall(GetQuestLogRewardXP)
    if antes then pcall(SelectQuestLogEntry, antes) end
    if ok2 and Num(v2) then return v2 end
  end
  return 0
end

local function XPCompletadas()
  local total, cuantas = 0, 0
  if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
    local n = Num(C_QuestLog.GetNumQuestLogEntries()) or 0
    for i = 1, n do
      local info = C_QuestLog.GetInfo(i)
      if type(info) == "table" and not info.isHeader and info.questID and Completa(info.questID, i) then
        total = total + XPDeMision(info.questID, i); cuantas = cuantas + 1
      end
    end
  elseif GetNumQuestLogEntries and GetQuestLogTitle then
    local n = GetNumQuestLogEntries() or 0
    for i = 1, n do
      local _, _, _, cabecera, _, _, completa, id = GetQuestLogTitle(i)
      if not cabecera and id and (completa == 1 or completa == true) then
        total = total + XPDeMision(id, i); cuantas = cuantas + 1
      end
    end
  end
  return total, cuantas
end
GL.XPCompletadas, GL.XPDeMision = XPCompletadas, XPDeMision

------------------------------------------------------------------------
-- La barra
------------------------------------------------------------------------
local function NumeroVisual(v)
  if issecretvalue and issecretvalue(v) then return nil end
  if type(v) == "number" and v == v and v >= 0 and v < math.huge then return v end
end
local function LeerVisual(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, v = pcall(fn, ...)
  if ok then return NumeroVisual(v) end
end
local function TooltipPropio(f)
  if not GameTooltip then return false end
  if GameTooltip.IsOwned then return GameTooltip:IsOwned(f) end
  return GameTooltip.GetOwner and GameTooltip:GetOwner() == f
end
local function CerrarTooltip(f)
  if TooltipPropio(f) then GameTooltip:Hide() end
end
local function TooltipXP(f)
  local d = f.datos
  if not GameTooltip or not d then CerrarTooltip(f); return end
  GameTooltip:SetOwner(f, "ANCHOR_BOTTOM")
  GameTooltip:SetText(L"Experiencia · nivel " .. d.nivel, 1, 0.82, 0)
  GameTooltip:AddLine(Miles(d.actual) .. L" de " .. Miles(d.maximo) .. L"  (te faltan " .. Miles(d.maximo - d.actual) .. ")", 1, 1, 1)
  GameTooltip:AddLine(COL.misionTexto .. L"Misiones completadas sin entregar: " .. d.cuantas .. " · +" .. Miles(d.mision) .. L" XP|r", 1, 1, 1)
  GameTooltip:AddLine(COL.descansadaTexto .. L"Descansada: " .. Miles(d.desc) .. L" XP|r", 1, 1, 1)
  if d.subira then GameTooltip:AddLine(L"|cff40d959Al entregarlas subes al nivel " .. (d.nivel + 1) .. "|r", 1, 1, 1) end
  GameTooltip:Show()
end
local function QuitarBrillo(f)
  f.brillo:Hide()
  f.brilloT = nil
  f:SetScript("OnUpdate", nil)
end
local barra
local mini = {}   -- barras pequeñas (ventana compacta y franja)
local function Capa(padre, nivel, r, g, b, a)
  local t = padre:CreateTexture(nil, "ARTWORK", nil, nivel)
  t:SetTexture(BLANCO8)
  t:SetVertexColor(r, g, b, a or 1)
  t:SetPoint("TOP", padre, "TOP", 0, -1)
  t:SetPoint("BOTTOM", padre, "BOTTOM", 0, 1)
  return t
end

local function Construir(padre, nombre, alto)
  local barra = CreateFrame("Frame", nombre, padre, PLANTILLA)
  barra:SetHeight(alto or 34)
  barra.fondo = CreateFrame("Frame", nil, barra, PLANTILLA)   -- el fondo que se ve solo en combate
  barra.fondo:SetPoint("TOPLEFT", barra, "TOPLEFT", -6, 5)
  barra.fondo:SetPoint("BOTTOMRIGHT", barra, "BOTTOMRIGHT", 6, -3)
  GL.Caja(barra.fondo, { 0.082, 0.090, 0.122, 0.82 }, { 0.165, 0.176, 0.227, 1 })
  barra.fondo:SetFrameLevel(math.max(0, barra:GetFrameLevel() - 1))
  barra.fondo:Hide()

  local b = CreateFrame("Frame", nil, barra, PLANTILLA)
  b:SetPoint("TOPLEFT", barra, "TOPLEFT", 0, 0)
  b:SetPoint("TOPRIGHT", barra, "TOPRIGHT", 0, 0)
  b:SetHeight(math.min(16, alto or 16))
  GL.Caja(b, { 0.04, 0.045, 0.06, 0.95 }, { 0.165, 0.176, 0.227, 1 })
  barra.b = b
  barra.xp = Capa(b, 1, COL.xp[1], COL.xp[2], COL.xp[3])
  barra.xp:SetPoint("LEFT", b, "LEFT", 1, 0)
  if barra.xp.SetGradient and CreateColor then
    pcall(barra.xp.SetGradient, barra.xp, "VERTICAL", CreateColor(COL.xp2[1], COL.xp2[2], COL.xp2[3], 1), CreateColor(COL.xp[1], COL.xp[2], COL.xp[3], 1))
  end
  barra.mision = Capa(b, 2, COL.mision[1], COL.mision[2], COL.mision[3], 0.85)
  -- rayas finas sobre lo de las misiones, como en la maqueta
  barra.rayas = {}
  barra.descansada = Capa(b, 0, COL.descansada[1], COL.descansada[2], COL.descansada[3], 0.40)
  barra.brillo = Capa(b, 4, 1, 1, 1, 0.85)   -- 9.0: el trozo nuevo brilla al ganar XP
  barra.brillo:Hide()
  barra.marcas = {}
  for i = 1, 9 do
    local m = b:CreateTexture(nil, "ARTWORK", nil, 3)
    m:SetColorTexture(1, 1, 1, 0.12)
    m:SetWidth(1)
    m:SetPoint("TOP", b, "TOP", 0, -1)
    m:SetPoint("BOTTOM", b, "BOTTOM", 0, 1)
    barra.marcas[i] = m
  end
  local function T(alin)
    local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t:SetJustifyH(alin)
    t:SetShadowOffset(1, -1)
    t:SetShadowColor(0, 0, 0, 1)
    if t.SetWordWrap then t:SetWordWrap(false) end
    return t
  end
  barra.izq = T("LEFT"); barra.izq:SetPoint("LEFT", b, "LEFT", 6, 0)
  barra.centro = T("CENTER"); barra.centro:SetPoint("CENTER", b, "CENTER", 0, 0)
  barra.der = T("RIGHT"); barra.der:SetPoint("RIGHT", b, "RIGHT", -6, 0)
  barra.pie = barra:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  barra.pie:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -3)
  barra.pie:SetJustifyH("RIGHT")
  barra.combate = barra:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  barra.combate:SetPoint("BOTTOMRIGHT", b, "TOPRIGHT", 0, 3)
  barra.combate:SetText(L"|cffff5050COMBATE|r")
  barra.combate:Hide()
  barra:EnableMouse(true)
  barra:SetScript("OnEnter", TooltipXP)
  barra:SetScript("OnLeave", CerrarTooltip)
  barra:SetScript("OnHide", function(self) CerrarTooltip(self); QuitarBrillo(self) end)
  return barra
end
GL.ConstruirBarraXP = function(padre, alto)
  local b = Construir(padre, nil, alto or 16)
  b.pie:Hide(); b.combate:Hide()
  table.insert(mini, b)
  return b
end

local function CrearBarraXP()
  local f = GL.frame
  if barra or not f then return end
  barra = Construir(f, "GuiaAventureroBarraXP", 34)
  barra.Colocar = function()
    barra:SetParent(GL.frame)
    barra:ClearAllPoints()
    barra:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", GL.IZQ, -8)
    barra:SetPoint("TOPRIGHT", GL.frame, "TOPRIGHT", -64, -8)
    barra:SetFrameStrata(GL.frame:GetFrameStrata() or "MEDIUM")
  end
  barra.Colocar()
end

-- 10.2.4: el nombre de la sección va en la misma línea que el pie; si no caben los dos, se acorta el pie
function GL.AjustarPieXP103()
  local t = GL.ui and GL.ui.seccion
  local ancho = barra and barra.pies and NumeroVisual(barra.b:GetWidth()) or 0
  if ancho <= 0 or not t then return end
  local function Mide(f) local fn = f.GetUnboundedStringWidth or f.GetStringWidth; return fn and NumeroVisual(fn(f)) or 0 end
  local libre = ancho - Mide(t) - (GL.HayAtras103 and GL.HayAtras103() and 25 or 0) - 12
  for i, p in ipairs(barra.pies) do
    barra.pie:SetText(p)
    if i == #barra.pies or Mide(barra.pie) <= libre then break end
  end
end

local ultimaXP
local function Pintar(barra, d, brillar)
  local ancho = (NumeroVisual(barra.b:GetWidth()) or 0) - 2
  local actual, maximo, mision, desc = d.actual, d.maximo, d.mision, d.desc
  local f1 = math.min(1, actual / maximo)
  local f2 = math.min(1, (actual + mision) / maximo)
  local f3 = math.min(1, (actual + mision + desc) / maximo)
  local function Tramo(t, desde, hasta)
    t:ClearAllPoints()
    t:SetPoint("TOP", barra.b, "TOP", 0, -1); t:SetPoint("BOTTOM", barra.b, "BOTTOM", 0, 1)
    t:SetPoint("LEFT", barra.b, "LEFT", 1 + ancho * desde, 0)
    t:SetWidth(math.max(1, ancho * (hasta - desde)))
  end
  if ancho > 0 then
    barra.xp:SetWidth(math.max(1, ancho * f1))
    GL.Mostrar(barra.xp, f1 > 0)
    barra.xp:SetVertexColor(COL.xp[1], COL.xp[2], COL.xp[3], 1)
    Tramo(barra.mision, f1, f2); GL.Mostrar(barra.mision, f2 > f1)
    barra.mision:SetVertexColor(COL.mision[1], COL.mision[2], COL.mision[3], 0.85)
    Tramo(barra.descansada, f2, f3); GL.Mostrar(barra.descansada, f3 > f2)
    barra.descansada:SetVertexColor(COL.descansada[1], COL.descansada[2], COL.descansada[3], 0.40)
    for i = 1, 9 do
      barra.marcas[i]:ClearAllPoints()
      barra.marcas[i]:SetPoint("TOP", barra.b, "TOP", 0, -1); barra.marcas[i]:SetPoint("BOTTOM", barra.b, "BOTTOM", 0, 1)
      barra.marcas[i]:SetPoint("LEFT", barra.b, "LEFT", 1 + ancho * i / 10, 0)
    end
    -- 9.0: el trozo recién ganado brilla y se apaga (Ajustes › Efectos › Brillo en la barra)
    if brillar and Si("brilloBarra") and (not barra.IsVisible or barra:IsVisible()) then
      local d0 = math.min(f1, brillar / maximo)
      Tramo(barra.brillo, d0, f1)
      barra.brillo:SetAlpha(0.85); barra.brillo:Show()
      barra.brilloT = 0
      barra:SetScript("OnUpdate", function(self, dt)
        self.brilloT = (self.brilloT or 0) + dt
        local a = 0.85 * (1 - self.brilloT / 0.9)
        if a <= 0 then QuitarBrillo(self) else self.brillo:SetAlpha(a) end
      end)
    end
  end
  local p1, p2 = actual / maximo * 100, math.min(100, (actual + mision) / maximo * 100)
  barra.izq:SetText(C.BLANCO .. L"Nivel " .. d.nivel .. C.FIN)
  barra.centro:SetText(Miles(actual) .. " / " .. Miles(maximo) .. C.GRIS .. " (" .. Miles(maximo - actual) .. ")" .. C.FIN)
  barra.der:SetText(Porcentaje(p1) .. " %" .. (mision > 0 and (C.GRIS .. " (" .. Porcentaje(p2) .. " %)" .. C.FIN) or ""))
  -- Medir los textos reales (también en otros idiomas y escalas de fuente).
  local fina = (NumeroVisual(barra.b:GetHeight()) or 0) < 10
  local w = math.max(0, ancho - 10)
  local function Medida(t)
    return t.GetStringWidth and NumeroVisual(t:GetStringWidth()) or nil
  end
  local izq, centro, der = Medida(barra.izq), Medida(barra.centro), Medida(barra.der)
  local verDer = not fina and (der or 85) <= w
  local verIzq = not fina and (izq or 70) + (verDer and ((der or 85) + 8) or 0) <= w
  local verCentro = verIzq and verDer and (centro or 200) + 2 * (math.max(izq or 70, der or 85) + 8) <= w
  GL.Mostrar(barra.centro, verCentro)
  GL.Mostrar(barra.izq, verIzq); GL.Mostrar(barra.der, verDer)
  local a, b = COL.misionTexto .. Porcentaje(mision / maximo * 100) .. " %|r", COL.descansadaTexto .. Porcentaje(desc / maximo * 100) .. " %|r"
  -- 10.2.4: de más largo a más corto; se pone el primero que no pise el nombre de la sección
  barra.pies = { C.GRIS .. L"Completadas " .. C.FIN .. a .. C.GRIS .. L"  ·  Descansada " .. C.FIN .. b,
    C.GRIS .. (GL.ingles and "Done " or "Hechas ") .. C.FIN .. a .. C.GRIS .. (GL.ingles and "  ·  Rest " or "  ·  Desc. ") .. C.FIN .. b, a .. C.GRIS .. "  ·  " .. C.FIN .. b }
  barra.pie:SetText(barra.pies[1])
  if barra == _G.GuiaAventureroBarraXP then GL.AjustarPieXP103() end
  barra.datos = d
  if TooltipPropio(barra) and GameTooltip:IsShown() then TooltipXP(barra) end
end

local function RefrescarBarraXP()
  if not barra then return end
  local nivel = LeerVisual(UnitLevel, "player")
  local actual, maximo = LeerVisual(UnitXP, "player"), LeerVisual(UnitXPMax, "player")
  local todas = { barra }
  for i = 1, #mini do todas[#todas + 1] = mini[i] end
  if not Si("barraXP") or not nivel or nivel < 1 or nivel % 1 ~= 0 or not actual or not maximo or maximo <= 0 or actual > maximo or nivel >= NIVEL_MAX then
    ultimaXP = nil
    for i = 1, #todas do
      todas[i].datos = nil; CerrarTooltip(todas[i]); QuitarBrillo(todas[i]); todas[i]:Hide()
    end
    return
  end
  local mision, cuantas = 0, 0
  local okM, m, c = pcall(XPCompletadas)
  if okM then mision, cuantas = NumeroVisual(m) or 0, NumeroVisual(c) or 0 end
  local desc = LeerVisual(GetXPExhaustion) or 0
  local d = { nivel = nivel, actual = actual, maximo = maximo, mision = mision, cuantas = cuantas, desc = desc,
    subira = actual + mision >= maximo }
  local brillar = (ultimaXP and ultimaXP.nivel == nivel and actual > ultimaXP.actual) and ultimaXP.actual or nil
  ultimaXP = { nivel = nivel, actual = actual }
  for i = 1, #todas do
    if not todas[i].datos or todas[i].datos.nivel ~= nivel or actual < todas[i].datos.actual or not Si("brilloBarra") then QuitarBrillo(todas[i]) end
    todas[i]:Show()
    Pintar(todas[i], d, brillar)
  end
end
GL.RefrescarBarraXP = function() Probar(RefrescarBarraXP, L"barra de XP") end

------------------------------------------------------------------------
-- Durante el combate: si el modo discreto oculta la ventana, la barra se queda sola en el mismo sitio
------------------------------------------------------------------------
local enCombate = false
local function BarraACombate(si)
  if not barra then return end
  if si then
    if enCombate or not barra:IsShown() then return end
    local izq, arriba = barra:GetLeft(), barra:GetTop()
    local ancho = barra:GetWidth()
    local function finito(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
    if not (finito(izq) and finito(arriba) and finito(ancho) and ancho > 0) then return end
    local a, b = barra:GetEffectiveScale(), UIParent:GetEffectiveScale()
    if not (type(a) == "number" and a > 0 and a < math.huge and type(b) == "number" and b > 0 and b < math.huge) then return end
    local escala = a / b
    if not (escala > 0 and escala < math.huge) then return end
    enCombate = true
    barra:SetParent(UIParent)
    barra:SetScale(escala)
    barra:ClearAllPoints()
    -- Las coordenadas y el ancho ya están expresados en unidades de la barra.
    barra:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", izq, arriba)
    barra:SetWidth(ancho)
    barra:SetFrameStrata("MEDIUM")
    barra.fondo:Show()
    barra.combate:Show()
    barra:EnableMouse(false)
    barra:Show()
  else
    if not enCombate then return end
    enCombate = false
    barra.fondo:Hide()
    barra.combate:Hide()
    barra:SetScale(1)
    barra:EnableMouse(true)
    barra.Colocar()
    RefrescarBarraXP()
  end
end

local original = GL.ModoDiscretoCombate
GL.ModoDiscretoCombate = function(entra)
  local estabaVisible = GL.frame and (not GL.frame.IsVisible or GL.frame:IsVisible()) and GL.frame:IsShown()
  if entra and estabaVisible and Si("xpEnCombate") and (DB().discretoCombate == true) then Probar(BarraACombate, L"barra en combate", true) end
  if original then original(entra) end
  if not entra then Probar(BarraACombate, L"barra en combate", false) end
end


------------------------------------------------------------------------
-- 9.0: tres tamaños de ventana. Completa, compacta (barra de XP y el paso) y franja (una línea con el paso y
-- la distancia). El botón de tamaño de la barra lateral y el doble clic en el retrato van pasando de uno a otro.
------------------------------------------------------------------------
local franja
local function Distancia(d)
  if not d or not GL.Vector then return nil end
  local ok, _, _, dist = pcall(GL.Vector, d)
  if ok and Num(dist) then return dist end
  return nil
end
local function TextoDistancia(yd)
  if not yd then return "" end
  local m = yd * 0.9144
  if m >= 1000 then return GL.FormatoDecimal(string.format(L"%.1f km", m / 1000)) end
  return math.floor(m + 0.5) .. " m"
end

-- 10.0.1 (C5): la franja con el estilo de la compacta: cabecera con el icono de la ruta y el nivel, la zona y el paso;
-- debajo, la misma tarjeta que la compacta (COGER, HACER, ENTREGAR o IR, el nombre y la distancia) y la barrita de XP.
-- El texto solo se recalcula cuando cambia el paso, el destino, el diario o el idioma; la distancia, cada 0,5 s.
local ANCHO_F, ALTO_F = 300, 38
local GRIS_F = "|cff8a8d99"
local claveF = {}
local function RefrescarFranja()
  if not franja or not franja:IsShown() or not GL.RUTA then return end
  local db = DB()
  local s = GL.RUTA.secciones[db.seccion]
  if not s then return end
  local d = GL.DestinoActual and GL.DestinoActual()
  local k = claveF
  local nuevo = not (k[1] == GL.RUTA and k[2] == db.seccion and k[3] == db.paso and k[4] == d and k[5] == GL._genEstados
    and k[6] == GL.ingles and k[7] == db.destino and k[8] == db.tamTexto)
  if nuevo then
    k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8] = GL.RUTA, db.seccion, db.paso, d, GL._genEstados, GL.ingles, db.destino, db.tamTexto
    -- la franja no crece: el tramo, el contador y solo la zona del paso
    local tramo, n = GL.TramoActual()
    local zonas, zona = GL.ZonasTramo(n)
    franja.linea1:SetText((C.AMARILLO or "") .. GL.TituloTramo(tramo or s) .. (C.FIN or "") .. GRIS_F .. "  ·  " .. GL.TextoContador() ..
      (zona and ("  ·  " .. zonas[zona]) or "") .. "|r")
    local nivel = Num(UnitLevel and GL.Seguro and GL.Seguro(UnitLevel("player")))
    franja.nivel:SetText(nivel and tostring(nivel) or "")
    local tarjeta = GL.TarjetaCompacta and GL.TarjetaCompacta()
    local p = s.pasos[db.paso]
    if GL.PasoDisponible then p = GL.PasoDisponible(p) end
    local instruccion = p and GL.TextoConAviso(p) or ""
    local texto
    if tarjeta and GL.EtiquetaCompacta then
      local nombre = tostring(tarjeta.nombre or "")
      if not nombre:find("^|c") then nombre = "|cffffe3a0" .. nombre .. "|r" end   -- el nombre de misión, en dorado como en la compacta
      texto = nombre   -- 10.2.4: qué toca lo dice el dibujo de su izquierda
      franja.tipo = tarjeta.tipo
      franja.destino = tarjeta.d or d
      franja.ayudaTitulo = tarjeta.ayudaT or GL.TituloTramo(s)
      -- R7: conservar las instrucciones completas además de la ubicación.
      local ayuda = tarjeta.ayudaX
      if type(ayuda) ~= "string" or ayuda == "" then ayuda = instruccion end
      local donde = tarjeta.donde and tostring(tarjeta.donde) or ""
      if donde ~= "" and donde ~= ayuda then
        ayuda = ayuda ~= "" and (ayuda .. "\n" .. donde) or donde
      end
      franja.ayudaTexto = ayuda ~= "" and ayuda or nil
    else
      -- sin misiones en el paso: el texto de siempre (Ahora: ...) o el del paso
      if d and GL.TextoAhora then
        local ok, t = pcall(GL.TextoAhora, d)
        if ok and t then texto = t:gsub(L"^|cff%x%x%x%x%x%xAhora: |r", ""):gsub("|cff%x%x%x%x%x%x  ·  |r.*$", "") end
      end
      if not texto then
        texto = instruccion
      end
      franja.destino = d
      franja.tipo = d and d.a or "IR"
      franja.ayudaTitulo = GL.TituloTramo(s)
      franja.ayudaTexto = instruccion ~= "" and instruccion or (texto ~= "" and texto or nil)
    end
    franja.linea2:SetText(texto)
    GL.PonerTipo103(franja.dibujo, franja.tipo)
  end
  -- R7: reintentar fuentes rechazadas incluso sin cambio de paso o de diario.
  if nuevo or franja.linea2._pendienteTamGA or franja.dist._pendienteTamGA then
    -- 10.0.1 (C6): con el texto más grande, la franja crece lo justo
    local tam = GL.EscalarFuente and GL.EscalarFuente(franja.linea2, 10) or 10
    if GL.EscalarFuente then GL.EscalarFuente(franja.dist, 10) end
    franja:SetHeight(ALTO_F + math.max(0, tam - 10))
  end
  local yd = Distancia(franja.destino)
  franja.dist:SetText(yd and ("|cff40d959" .. TextoDistancia(yd) .. "|r") or "")
end

local function CrearFranja()
  if franja then return end
  local db = DB()
  franja = CreateFrame("Button", "GuiaAventureroFranja", UIParent, PLANTILLA)
  franja:SetWidth(ANCHO_F); franja:SetHeight(ALTO_F)   -- 10.0.1: 340 x 42 -> 300 x 38, el ancho de la compacta
  franja:SetFrameStrata("MEDIUM")
  franja:SetClampedToScreen(true)
  franja:SetMovable(true)
  franja:RegisterForDrag("LeftButton")
  franja:SetScript("OnDragStart", function(self) if not DB().bloqueada then self:StartMoving() end end)
  franja:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    DB().posFranja = { p, rp, x, y }
  end)
  GL.PorTema(function() GL.Caja(franja, GL.COLOR.fondo, GL.COLOR.borde) end)
  if GL.Sombra then pcall(GL.Sombra, franja) end
  if type(db.posFranja) == "table" then
    franja:SetPoint(db.posFranja[1], UIParent, db.posFranja[2], db.posFranja[3], db.posFranja[4])
  else
    franja:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -200)
  end
  -- cabecera como la de la compacta: fondo algo más claro, icono de la ruta con el nivel, zona y paso
  local cab = franja:CreateTexture(nil, "BORDER")
  cab:SetPoint("TOPLEFT", franja, "TOPLEFT", 1, -1)
  cab:SetPoint("TOPRIGHT", franja, "TOPRIGHT", -1, -1)
  cab:SetHeight(18)
  cab:SetColorTexture(1, 1, 1, 0.04)
  local marco = GL.CrearMarcoIcono(franja, 15)
  marco:SetPoint("TOPLEFT", franja, "TOPLEFT", 4, -2)
  GL.PorTema(function() GL.Caja(marco, GL.COLOR.icono, GL.COLOR.acento) end)
  GL.PonerIcono(marco.icono, GL.RUTA and GL.RUTA.icono)
  franja.marco = marco
  franja.nivel = marco:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  franja.nivel:SetPoint("BOTTOMRIGHT", marco, "BOTTOMRIGHT", 4, -3)
  do local f, _, o = franja.nivel:GetFont(); if f then pcall(franja.nivel.SetFont, franja.nivel, f, 8, o) end end
  franja.nivel:SetShadowOffset(1, -1)
  franja.nivel:SetShadowColor(0, 0, 0, 1)
  -- abrir la ventana completa: las tres rayas de la compacta (antes «+»)
  local abrir = GL.CrearBoton(franja, "", function() GL.PonerTamano("completo") end, nil, 14)
  abrir:SetWidth(16)
  abrir:SetPoint("TOPRIGHT", franja, "TOPRIGHT", -4, -3)
  for i = 1, 3 do
    local r = abrir:CreateTexture(nil, "OVERLAY")
    r:SetHeight(2); r:SetWidth(9)
    r:SetPoint("CENTER", abrir, "CENTER", 0, 3 - (i - 1) * 3)
    r:SetColorTexture(0.82, 0.83, 0.88, 1)
  end
  GL.Ayuda(abrir, L"Ventana completa", L"Vuelve a la ventana grande. Clic en la franja: paso siguiente con Mayúsculas.")
  franja.abrir = abrir
  franja.linea1 = franja:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  franja.linea1:SetPoint("LEFT", marco, "RIGHT", 6, 0)
  franja.linea1:SetPoint("RIGHT", abrir, "LEFT", -4, 0)
  franja.linea1:SetJustifyH("LEFT")
  -- la tarjeta: etiqueta de color, nombre y distancia (10.2.4: con el fondo y la marca de la ficha)
  local caja = franja:CreateTexture(nil, "BORDER")
  caja:SetPoint("TOPLEFT", franja, "TOPLEFT", 1, -19)
  caja:SetPoint("BOTTOMRIGHT", franja, "BOTTOMRIGHT", -1, 1)
  local marca = franja:CreateTexture(nil, "ARTWORK")
  marca:SetWidth(3)
  marca:SetPoint("TOPLEFT", caja, "TOPLEFT", 0, 0)
  marca:SetPoint("BOTTOMLEFT", caja, "BOTTOMLEFT", 0, 0)
  GL.PorTema(function() local c = GL.COLOR.caja; caja:SetColorTexture(c[1], c[2], c[3], c[4] or 1); marca:SetColorTexture(GL.TonoMarca103()) end)
  franja.dist = franja:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  franja.dist:SetPoint("TOPRIGHT", franja, "TOPRIGHT", -7, -22)
  franja.dist:SetJustifyH("RIGHT")
  franja.linea2 = franja:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  franja.dibujo = franja:CreateTexture(nil, "ARTWORK")
  franja.dibujo:SetSize(14, 14)
  franja.dibujo:SetPoint("TOPLEFT", franja, "TOPLEFT", 8, -20)
  franja.linea2:SetPoint("TOPLEFT", franja, "TOPLEFT", 27, -22)
  franja.linea2:SetPoint("RIGHT", franja.dist, "LEFT", -6, 0)
  franja.linea2:SetJustifyH("LEFT")
  if franja.linea1.SetWordWrap then franja.linea1:SetWordWrap(false); franja.linea2:SetWordWrap(false) end
  franja:SetScript("OnClick", function()
    if IsShiftKeyDown and IsShiftKeyDown() then GL.Siguiente() else GL.PonerTamano("completo") end
  end)
  -- al pasar el ratón, la misión y dónde está (el nombre largo se corta en la franja)
  franja:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:SetText(GL.Colorear and GL.Colorear(tostring(self.ayudaTitulo or "")) or tostring(self.ayudaTitulo or ""), 1, 0.82, 0)
    if self.ayudaTexto then GameTooltip:AddLine(self.ayudaTexto, 1, 1, 1, true) end
    GameTooltip:AddLine(L"Clic: ventana completa. Mayús+clic: paso siguiente.", 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
  franja:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  franja:SetScript("OnShow", function() wipe(claveF); Probar(RefrescarFranja, "franja") end)
  franja.t = 0
  franja:SetScript("OnUpdate", function(self, dt)
    self.t = self.t + dt
    if self.t > 0.5 then self.t = 0; Probar(RefrescarFranja, "franja") end
  end)
  -- barrita de XP abajo, sin textos (los datos salen al pasar el ratón)
  if GL.ConstruirBarraXP then
    local bx = GL.ConstruirBarraXP(franja, 3)
    bx:SetPoint("BOTTOMLEFT", franja, "BOTTOMLEFT", 1, 1)
    bx:SetPoint("BOTTOMRIGHT", franja, "BOTTOMRIGHT", -1, 1)
    bx:SetHeight(3)
    bx:EnableMouse(false)
  end
  GL.EscalaVisibleR10(franja, db.escala or 1)
  franja:Hide()
end

function GL.PonerTamano(t, restaurar)
  if t ~= "compacto" and t ~= "franja" and t ~= "completo" then return end
  local db = DB()
  db.volverCompacto = nil   -- 9.7.9.8: cambiar de tamaño a mano olvida el «Volver a compacta»
  if GL.ActualizarVolverCompacta then GL.ActualizarVolverCompacta() end
  CrearFranja()
  if t == "compacto" then
    if franja then franja:Hide() end
    db.franja = false
    if GL.EntrarCompacto then GL.EntrarCompacto() end
  elseif t == "franja" then
    if db.compacto and GL.SalirCompacto then GL.SalirCompacto(true) end
    if GL.frame then GL.frame:Hide() end
    db.franja = true
    if not restaurar then db.ocultoFranja = false end
    if db.ocultoFranja == true then franja:Hide() else
      franja:Show(); Probar(RefrescarFranja, "franja")
    end
  else
    db.franja = false
    if franja then franja:Hide() end
    if db.compacto and GL.SalirCompacto then GL.SalirCompacto() end
    db.oculto = false
    if GL.frame then GL.frame:Show() end
  end
  db.tamano = t
end
function GL.SiguienteTamano()
  local db = DB()
  local actual = db.franja and "franja" or (db.compacto and "compacto") or "completo"
  GL.PonerTamano(actual == "completo" and "compacto" or (actual == "compacto" and "franja") or "completo")
end
local alternarAntes = GL.AlternarVentana
function GL.AlternarVentana()
  if DB().franja and franja then
    if franja:IsShown() then franja:Hide(); DB().ocultoFranja = true
    else franja:Show(); DB().ocultoFranja = false; Probar(RefrescarFranja, "franja") end
    return
  end
  if alternarAntes then alternarAntes() end
end
GL.comandos = GL.comandos or {}
GL.comandos["franja"] = function() GL.PonerTamano(DB().franja and "completo" or "franja") end
GL.comandos["tamano"] = function() GL.SiguienteTamano() end


------------------------------------------------------------------------
-- 9.0: la ventana se pega a los bordes de la pantalla y debajo del minimapa al soltarla cerca (16 píxeles)
------------------------------------------------------------------------
local IMAN = 16
local function Imanes(f)
  local ui = UIParent
  local function finito(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
  local a, b = f:GetEffectiveScale(), ui:GetEffectiveScale()
  if not (finito(a) and a > 0 and finito(b) and b > 0) then return nil end
  local escala = a / b
  if not finito(escala) or escala <= 0 then return nil end
  local izq, der, arriba, abajo = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
  if not (finito(izq) and finito(der) and finito(arriba) and finito(abajo)) or der <= izq or arriba <= abajo then return nil end
  izq, der, arriba, abajo = izq * escala, der * escala, arriba * escala, abajo * escala
  local W, H = ui:GetWidth(), ui:GetHeight()
  if not (finito(W) and W > 0 and finito(H) and H > 0 and finito(izq) and finito(der) and finito(arriba) and finito(abajo)) then return nil end
  local x, y, que = nil, nil, nil
  if math.abs(izq) <= IMAN then x = 0; que = "borde" elseif math.abs(W - der) <= IMAN then x = W - (der - izq); que = "borde" end
  if math.abs(H - arriba) <= IMAN then y = H; que = "borde" elseif math.abs(abajo) <= IMAN then y = arriba - abajo; que = "borde" end
  local mm = Minimap and Minimap.GetBottom and Minimap.GetLeft and Minimap.GetRight and Minimap.GetEffectiveScale and Minimap:IsShown() and Minimap
  if mm then
    local me, mAbajo, mIzq, mDer = mm:GetEffectiveScale(), mm:GetBottom(), mm:GetLeft(), mm:GetRight()
    if finito(me) and me > 0 and finito(mAbajo) and finito(mIzq) and finito(mDer) then
      me = me / b
      mAbajo, mIzq, mDer = mAbajo * me, mIzq * me, mDer * me
      local bajo = mAbajo - 30   -- deja sitio para el texto de la zona del minimapa
      if finito(bajo) and finito(mIzq) and finito(mDer) and bajo >= arriba - abajo and math.abs(arriba - bajo) <= IMAN * 2 and der > mIzq - IMAN and izq < mDer + IMAN then
        y = bajo; x = x or (W - (der - izq) - 4); que = "minimapa"
      end
    end
  end
  if not que then return nil end
  return (x or izq) / escala, (y or arriba) / escala, que
end

local guia
local function MostrarGuia(f, si)
  if not guia and not si then return end
  if not guia then
    guia = CreateFrame("Frame", nil, UIParent, PLANTILLA)
    guia:SetFrameStrata("HIGH")
    GL.PorTema(function() GL.Caja(guia, { 0, 0, 0, 0 }, GL.COLOR.acento) end)
    guia.texto = guia:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    guia.texto:SetPoint("TOPRIGHT", guia, "BOTTOMRIGHT", 0, -3)
  end
  if not si then guia:Hide(); return end
  guia:ClearAllPoints()
  guia:SetAllPoints(f)
  guia:Show()
end

local function Pegable(f, guardar)
  if not f or rawget(f, "gIman") then return end
  f.gIman = true
  local anterior, seguimiento
  local function Terminar(self)
    if not seguimiento then return false end
    if self:GetScript("OnUpdate") == seguimiento then self:SetScript("OnUpdate", anterior) end
    anterior, seguimiento = nil, nil
    MostrarGuia(self, false)
    return true
  end
  f:HookScript("OnDragStart", function(self)
    if DB().imanes == false or DB().bloqueada or seguimiento then return end
    self.gT = 0
    anterior = self:GetScript("OnUpdate")
    seguimiento = function(me, dt)
      if anterior then anterior(me, dt) end
      if not seguimiento then return end
      if DB().imanes == false or DB().bloqueada then Terminar(me); return end
      me.gT = me.gT + dt
      if me.gT < 0.05 then return end
      me.gT = 0
      local _, _, que = Imanes(me)
      MostrarGuia(me, que ~= nil)
      if guia and que then guia.texto:SetText(que == "minimapa" and L"Se pega bajo el minimapa" or L"Se pega al borde") end
    end
    self:SetScript("OnUpdate", seguimiento)
  end)
  f:HookScript("OnHide", Terminar)
  f:HookScript("OnDragStop", function(self)
    if not Terminar(self) or DB().imanes == false or DB().bloqueada then return end
    local x, y = Imanes(self)
    if x and y then
      self:ClearAllPoints()
      self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
      if guardar then guardar(self) end
    end
  end)
end

------------------------------------------------------------------------
-- Retrato: nivel en la esquina
------------------------------------------------------------------------
local function RefrescarRetrato()
  local ui = GL.ui
  if not ui or not ui.icono or not ui.icono.nivel then return end
  ui.icono.nivel:SetText(tostring(Num(UnitLevel and UnitLevel("player")) or ""))
end

------------------------------------------------------------------------
-- Inicio, eventos y ajustes
------------------------------------------------------------------------
local function Todo()
  Probar(RefrescarBarraXP, L"barra de XP")
  Probar(RefrescarRetrato, "retrato")
  Probar(RefrescarFranja, "franja")
end

table.insert(GL.alIniciar, function()
  CrearBarraXP()
  CrearFranja()
  if DB().franja then GL.PonerTamano("franja", true) end
  GL.Pegable = Pegable   -- 9.0: también el modo mazmorra
  GL.franja = franja
  Pegable(GL.frame, function(f) local p, _, rp, x, y = f:GetPoint(); DB().pos = { p, rp, x, y } end)
  Pegable(franja, function(f) local p, _, rp, x, y = f:GetPoint(); DB().posFranja = { p, rp, x, y } end)
  Pegable(_G.GuiaAventureroCompacto, function(f) local p, _, rp, x, y = f:GetPoint(); DB().posCompacto = { p, rp, x, y } end)
  -- el botón de la barra lateral que era «modo compacto» ahora va pasando por los tres tamaños
  local ui = GL.ui
  if ui and ui.botonCompacto then
    ui.botonCompacto:SetScript("OnClick", function() GL.SiguienteTamano() end)
    ui.botonCompacto.ayudaTitulo = L"Tamaño de la ventana"
    ui.botonCompacto.ayudaTexto = L"Completa, compacta (barra de XP y el paso) o franja (una línea). También con doble clic en el retrato."
  end
  if ui and ui.icono and ui.icono.SetScript then
    ui.icono:SetScript("OnMouseUp", function(self)
      local t = GetTime and GetTime() or 0
      if self.ultimoClic and t - self.ultimoClic < 0.35 then GL.SiguienteTamano(); self.ultimoClic = nil else self.ultimoClic = t end
    end)
  end
  if GL.frame then GL.frame:HookScript("OnSizeChanged", function() Probar(RefrescarBarraXP, L"barra de XP") end) end
  Todo()
end)
table.insert(GL.trasRefrescar, Todo)

-- El reset de ventanas incluye la franja, aunque esté oculta.
table.insert(GL.alReiniciar, function()
  local db = DB()
  db.posFranja = nil
  if franja then
    franja:ClearAllPoints()
    franja:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -200)
  end
end)

local ev = CreateFrame("Frame")
GL.Evento(ev, "PLAYER_XP_UPDATE")
GL.Evento(ev, "UPDATE_EXHAUSTION")
GL.Evento(ev, "PLAYER_LEVEL_UP")
GL.Evento(ev, "QUEST_LOG_UPDATE")
GL.Evento(ev, "PLAYER_UPDATE_RESTING")
ev:SetScript("OnEvent", function(_, evento)
  if not barra then return end
  -- La sincronización principal del diario llama a Todo desde trasRefrescar.
  -- No duplicar la franja/XP por cada evento del diario, incluso si llega antes
  -- que el manejador principal. Mantener el comportamiento sin ruta activa.
  if evento == "QUEST_LOG_UPDATE" and GL.RUTA and GL.frame and GL.ProgramarRefrescoDatosR32 then
    GL.ProgramarRefrescoDatosR32()
  else Todo() end
end)

-- ajustes nuevos (los pinta Opciones.lua si sabe; si no, se quedan con su valor por defecto)
GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "xpEnCombate", "Barra de XP visible en combate",
  "Con «Modo discreto durante el combate», la barra de XP se queda en pantalla aunque la ventana se oculte.",
  function() return Si("xpEnCombate") end, function(v) DB().xpEnCombate = v end, pestana = "general" })
table.insert(GL.ajustesInterfaz, { "imanes", "Pegar la ventana a los bordes",
  "Al soltar la ventana cerca de un borde de la pantalla o bajo el minimapa, se queda pegada y alineada.",
  function() return Si("imanes") end, function(v) DB().imanes = v end, pestana = "general" })

-- 9.0: el tamaño de la ventana, en Ajustes › General (sustituye a la casilla «Modo compacto»)
table.insert(GL.ajustesInterfaz, { "tamano", "Tamaño de la ventana",
  "Completa: todo. Compacta: la XP y el paso. Franja: una línea con el paso y la distancia. También con el botón de abajo de la barra o doble clic en el retrato.",
  function() return DB().tamano or "completo" end, function(v) if GL.PonerTamano then GL.PonerTamano(v) end end,
  pestana = "general", opciones = { { "completo", "Completa" }, { "compacto", "Compacta" }, { "franja", "Franja" } } })
-- 9.0: un solo ajuste para los efectos al cambiar de paso (destello, entrada de la caja y fundido de pestaña)
table.insert(GL.ajustesInterfaz, { "animaciones", "Animaciones",
  "Ninguna: sin efectos. Suaves: la caja entra deslizándose y las pestañas aparecen con un fundido. Todas: además, el destello de la caja al cambiar de paso.",
  function()
    local d = DB()
    local de, tr, fu = d.destello ~= false, d.transicion ~= false, d.fundido ~= false
    if not de and not tr and not fu then return "ninguna" end
    if de and tr and fu then return "todas" end
    return "suaves"
  end,
  function(v)
    local d = DB()
    d.destello = (v == "todas")
    d.transicion = (v ~= "ninguna")
    d.fundido = (v ~= "ninguna")
  end,
  pestana = "efectos", opciones = { { "ninguna", "Ninguna" }, { "suaves", "Suaves" }, { "todas", "Todas" } } })
