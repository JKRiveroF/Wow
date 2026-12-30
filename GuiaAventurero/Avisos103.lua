-- Avisos103.lua (10.2.4): avisos y ventanas sueltas con el diseño nuevo.
--  · Si entra en tus bolsas una pieza mejor que la que llevas, un aviso con cuánto mejora y un botón para equiparla.
--  · Las filas con icono de los paneles del instructor (hechizos y recetas).
-- La comparación es la de siempre (GL.EquipoUtil.CompararEquipo): si faltan datos o hay dudas, no avisa. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local function DB() return GuiaAventureroDB or {} end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Num(v) return Publico(v) and type(v) == "number" and v == v and v or nil end
local function EnCombate() return InCombatLockdown and InCombatLockdown() and true or false end

------------------------------------------------------------------------
-- Filas con icono de los paneles del instructor
------------------------------------------------------------------------
function GL.IconoServicio103(i)
  local ok, tex = pcall(GetTrainerServiceIcon or function() end, i)
  if ok and Publico(tex) and (type(tex) == "number" or type(tex) == "string") and tex ~= "" then return tex end
  return "Interface\\Icons\\INV_Misc_Book_09"
end
-- t: el texto de la línea. Sin y, esconde lo que se le añadió. Devuelve lo que ocupa.
function GL.FilaSuelta103(panel, t, y, texto, icono, ancho)
  if not y then
    if t.fondo103 then t.fondo103:Hide(); t.icono103:Hide() end
    return 0
  end
  if not t.fondo103 then
    t.fondo103 = panel:CreateTexture(nil, "BORDER")
    t.icono103 = panel:CreateTexture(nil, "ARTWORK")
    t.icono103:SetSize(26, 26)
    t.icono103:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  end
  t:SetWidth(ancho - 16 - 44)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", panel, "TOPLEFT", 46, y - 5)
  t:SetText(texto)
  t:Show()
  local alto = math.max(34, GL.Alto(t, texto, 12, ancho - 60) + 10)
  local c = GL.COLOR.caja
  t.fondo103:SetColorTexture(c[1], c[2], c[3], 1)
  t.fondo103:ClearAllPoints()
  t.fondo103:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, y); t.fondo103:SetSize(ancho - 16, alto)
  t.icono103:ClearAllPoints(); t.icono103:SetPoint("TOPLEFT", panel, "TOPLEFT", 13, y - 4)
  t.icono103:SetTexture(icono)
  t.fondo103:Show(); t.icono103:Show()
  return alto + 2
end

------------------------------------------------------------------------
-- Aviso de mejora
------------------------------------------------------------------------
local av, cola, vistos, listo = nil, {}, nil, false
local function Bolsas(fn)
  local num = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local enl = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
  if not num or not enl then return end
  for b = 0, 4 do
    local ok, n = pcall(num, b)
    for s = 1, ok and Num(n) or 0 do
      local ok2, e = pcall(enl, b, s)
      if ok2 and Publico(e) and type(e) == "string" then fn(e) end
    end
  end
end
-- Un enlace cambia con tu nivel y otros datos del final: se compara por objeto, encantamiento y sufijo
local function Clave(e) local id, resto = e:match("item:(%d+):?([%-%d:]*)"); if not id then return nil end; local p = {}; for x in (resto .. ":"):gmatch("([%-%d]*):") do p[#p + 1] = x end; return id .. "|" .. (p[6] or "") end
local function Foto()
  local f = {}
  Bolsas(function(e) local k = Clave(e); if k then f[k] = e end end)
  for r = 1, 19 do
    local ok, e = pcall(GetInventoryItemLink or function() end, "player", r)
    if ok and Publico(e) and type(e) == "string" then local k = Clave(e); if k then f[k] = f[k] or true end end
  end
  return f
end
local function Mejora(e)   -- "mejor", porcentaje | nil si no lo es | "espera" si el juego aún no da los datos
  local u, equipo = GL.EquipoUtil, GL.RUTA and GL.RUTA.equipo
  local nivel = Num(UnitLevel and UnitLevel("player"))
  if not u or not equipo or not nivel then return nil end
  local info = u.InfoObjeto(e)
  if not info then return "espera" end
  if not u.RANURAS[info.ranura] or (Num(u.NivelEquipo(info, equipo)) or 99) > nivel then return nil end
  local c = u.CompararEquipo(info, equipo, nivel)
  if c.aviso == "pendiente" then return "espera" end
  if not c.util or c.aviso or c.requisitos ~= true or not Num(c.dif) or c.dif <= 0 then return nil end
  return "mejor", Num(c.pct), c, info
end
local function Cerrar() if av then av:Hide() end end
local function Crear()
  av = CreateFrame("Button", "GuiaAventureroMejora", UIParent, PLANTILLA)
  av:SetSize(300, 78)
  av:SetPoint("TOP", UIParent, "TOP", 0, -210)
  av:SetFrameStrata("HIGH"); av:SetClampedToScreen(true); av:SetMovable(true); av:EnableMouse(true); av:RegisterForDrag("LeftButton")
  av:SetScript("OnDragStart", av.StartMoving); av:SetScript("OnDragStop", av.StopMovingOrSizing)
  GL.PorTema(function() GL.Caja(av, GL.COLOR.fondo, GL.COLOR.borde) end)
  if GL.Sombra then GL.Sombra(av) end
  if GL.Acento then GL.Acento(av, 2) end
  av.borde = av:CreateTexture(nil, "BORDER"); av.borde:SetSize(46, 46); av.borde:SetPoint("TOPLEFT", av, "TOPLEFT", 10, -16)
  av.icono = av:CreateTexture(nil, "ARTWORK"); av.icono:SetSize(44, 44); av.icono:SetPoint("CENTER", av.borde, "CENTER", 0, 0); av.icono:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  av.sub = GL.Texto(av, "GameFontNormalSmall"); av.sub:SetPoint("TOPLEFT", av.borde, "TOPRIGHT", 10, 4)
  av.nombre = GL.Texto(av, "GameFontHighlight"); av.nombre:SetPoint("TOPLEFT", av.sub, "BOTTOMLEFT", 0, -3); av.nombre:SetWidth(200); GL.UnaLinea(av.nombre)
  av.equipar = GL.CrearBoton(av, T("Equipar", "Equip"), function()
    if EnCombate() then return end
    local f = (C_Item and C_Item.EquipItemByName) or EquipItemByName
    if f and av.enlace then pcall(f, av.enlace) end   -- si se liga al equiparla, el juego pregunta antes
    Cerrar()
  end, nil, 20, "accion")
  av.equipar:SetWidth(96); av.equipar:SetPoint("TOPLEFT", av.nombre, "BOTTOMLEFT", 0, -5)
  av.no = GL.CrearBoton(av, T("Ahora no", "Not now"), Cerrar, nil, 20)
  av.no:SetWidth(84); av.no:SetPoint("LEFT", av.equipar, "RIGHT", 5, 0)
  local function Ayuda(self)
    if not GameTooltip or not av.enlace then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM"); pcall(GameTooltip.SetHyperlink, GameTooltip, av.enlace); GameTooltip:Show()
  end
  av:SetScript("OnEnter", Ayuda); av:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  av:SetScript("OnUpdate", function(self, dt)
    if self:IsMouseOver() then self.t = 0 else self.t = (self.t or 0) + dt end
    if self.t > 14 then self:Hide() end
  end)
  av:SetScript("OnHide", function() if #cola > 0 and not EnCombate() and GL.SiguienteMejora103 then GL.SiguienteMejora103() end end)
  av:Hide()
end
local function Mostrar(e, pct, info)
  if not av then Crear() end
  local q = V.CalidadObjeto(tonumber(e:match("item:(%d+)"))) or 1
  local r = GL.RGBCalidad103(q) or { 1, 1, 1 }
  av.enlace, av.t = e, 0
  av.borde:SetColorTexture(r[1], r[2], r[3], 1)
  av.icono:SetTexture(V.IconoObjeto(tonumber(e:match("item:(%d+)"))) or "Interface\\Icons\\INV_Chest_Cloth_17")
  av.sub:SetText(GL.Icono("▲") .. " " .. C.VERDE .. T("Mejora", "Upgrade") .. ((pct and pct >= 0.5) and ("  +" .. math.floor(pct + 0.5) .. " %") or "") .. C.FIN)
  av.nombre:SetText((GL.ColorCalidad103(q) or "") .. tostring(info.nombre or e:match("%[(.-)%]") or "?") .. C.FIN)
  av:Show()
end
function GL.SiguienteMejora103()
  while #cola > 0 do
    local o = table.remove(cola, 1)
    local ok, r, pct, _, info = pcall(Mejora, o.e)
    if ok and r == "mejor" then Mostrar(o.e, pct, info); return end
    if ok and r == "espera" and o.n < 4 and C_Timer and C_Timer.After then
      o.n = o.n + 1
      C_Timer.After(1.5, function() cola[#cola + 1] = o; if not EnCombate() and not (av and av:IsShown()) then GL.SiguienteMejora103() end end)
    end
  end
end
local function Mirar()
  if not listo or EnCombate() then return end   -- en combate se deja para el final
  local ahora = Foto()
  if vistos and DB().avisoMejora ~= false and DB().comparador ~= false then
    for k, e in pairs(ahora) do if e ~= true and not vistos[k] then cola[#cola + 1] = { e = e, n = 0 } end end
    while #cola > 6 do table.remove(cola, 1) end
  end
  vistos = vistos or {}
  for k in pairs(ahora) do vistos[k] = true end   -- cada pieza avisa una vez por sesión
  if #cola > 0 and not (av and av:IsShown()) then GL.SiguienteMejora103() end
end
GL.Mejoras103 = { Mejora = Mejora, Bolsas = Bolsas, Mirar = Mirar, Mostrar = Mostrar, Listo = function() listo = true end }   -- pruebas
local ev = CreateFrame("Frame")
GL.Evento(ev, "BAG_UPDATE_DELAYED", "BAG_UPDATE")
GL.Evento(ev, "PLAYER_REGEN_ENABLED")
GL.Evento(ev, "PLAYER_ENTERING_WORLD")
local pendiente = false
ev:SetScript("OnEvent", function(_, e)
  if e == "PLAYER_ENTERING_WORLD" then   -- lo que ya tenías al entrar no es nuevo
    listo = false
    if C_Timer and C_Timer.After then C_Timer.After(6, function() if not listo then vistos = vistos or Foto(); listo = true end end) end
    return
  end
  if pendiente or not (C_Timer and C_Timer.After) then return end
  pendiente = true
  C_Timer.After(0.5, function() pendiente = false; local ok, err = pcall(Mirar); if not ok and GL.Fallo then GL.Fallo("aviso de mejora", err) end end)
end)
