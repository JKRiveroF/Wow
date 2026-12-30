-- Zonas.lua (9.1): zona de misión sombreada en el mapa del mundo y en el minimapa para cada objetivo del paso.
-- Las rutas no traen el contorno de cada zona: se calcula con los puntos de objetivo (C) de cada misión del paso.
-- Con un punto, un círculo alrededor; con varios, el círculo que los cubre a todos con un margen.
-- Cada misión lleva su color (el del acento la del destino de la flecha). Se apaga en Ajustes › Flecha.
-- También dibuja en el mapa la ruta de recolección que sigas (Recoleccion.lua).
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L

local CIRCULO = "Interface\\CharacterFrame\\TempPortraitAlphaMask"   -- círculo blanco con el borde suave
local RADIO_MIN, MARGEN = 3.5, 2.0   -- en % del mapa
local COLORES = { { 1, 0.82, 0.2 }, { 0.41, 0.80, 0.94 }, { 0.25, 0.85, 0.35 }, { 1, 0.45, 0.35 }, { 0.80, 0.55, 1 } }

local function DB() return GuiaAventureroDB or {} end
local function Activo() return DB().zonasMision ~= false end

-- R33: conservar el estado visual de nuestras propias texturas. No se toca
-- ninguna textura de otros addons. Posición y color se comparan por separado.
local suspendidoZonasR33 = false
local function ZonasVisiblesR33()
  return Activo() and not (GL.QuestieConvivencia976 and GL.QuestieConvivencia976())
end
local function OcultarR33(t, invalidar)
  local k = t._zonaR33
  if invalidar or not k or k.visible then t:Hide() end
  if invalidar then t._zonaR33 = nil
  elseif k then k.visible = false end
end
local function TexturaR33(t, padre, ancla, x, y, lado, r, g, b, a)
  local k = t._zonaR33
  if not k then k = {}; t._zonaR33 = k end
  if k.padre ~= padre or k.ancla ~= ancla or k.x ~= x or k.y ~= y then
    t:ClearAllPoints(); t:SetPoint("CENTER", padre, ancla, x, y)
    k.padre, k.ancla, k.x, k.y = padre, ancla, x, y
  end
  if k.lado ~= lado then t:SetSize(lado, lado); k.lado = lado end
  if k.r ~= r or k.g ~= g or k.b ~= b or k.a ~= a then
    t:SetVertexColor(r, g, b, a); k.r, k.g, k.b, k.a = r, g, b, a
  end
  if not k.visible then t:Show(); k.visible = true end
end
local function Finito(v)
  return not (issecretvalue and issecretvalue(v)) and type(v) == "number" and v == v and math.abs(v) < math.huge
end

-- Zonas del paso: { m, x, y, r (en %), q, n, actual }
local function ZonasDelPaso()
  local res = {}
  if not GL.PasoActual then return res end
  local _, p = GL.PasoActual(true)
  if not p or not p.wp then return res end
  local actual = GL.DestinoActual and GL.DestinoActual()
  local por = {}
  for _, d in ipairs(p.wp) do
    if d.a == "C" and d.m and d.x and d.y and GL.DestinoHecho(d) ~= true then
      local clave = tostring(d.q or d.n) .. "@" .. d.m
      local g = por[clave]
      if not g then g = { m = d.m, q = d.q, n = d.n, puntos = {} }; por[clave] = g; table.insert(res, g) end
      table.insert(g.puntos, d)
      if d == actual then g.actual = true end
    end
  end
  for _, g in ipairs(res) do
    local sx, sy = 0, 0
    for _, d in ipairs(g.puntos) do sx, sy = sx + d.x, sy + d.y end
    g.x, g.y = sx / #g.puntos, sy / #g.puntos
    local r = 0
    for _, d in ipairs(g.puntos) do r = math.max(r, math.sqrt((d.x - g.x) ^ 2 + (d.y - g.y) ^ 2)) end
    g.r = math.max(RADIO_MIN, r + MARGEN)
    g.puntos = nil
  end
  return res
end
GL.ZonasDelPaso = ZonasDelPaso

local function ColorDe(i, g)
  if g.actual then local a = GL.COLOR.acento; return a[1], a[2], a[3] end
  local c = COLORES[(i - 1) % #COLORES + 1]
  return c[1], c[2], c[3]
end

------------------------------------------------------------------------
-- Mapa del mundo
------------------------------------------------------------------------
local capa, manchas, puntosRec = nil, {}, {}
local nivelCapa, capaVisible
local function Mancha(i)
  local t = manchas[i]
  if t then return t end
  t = { fondo = capa:CreateTexture(nil, "BACKGROUND"), borde = capa:CreateTexture(nil, "BORDER") }
  t.fondo:SetTexture(CIRCULO); t.borde:SetTexture(CIRCULO)
  if t.fondo.SetBlendMode then t.fondo:SetBlendMode("BLEND"); t.borde:SetBlendMode("ADD") end
  manchas[i] = t
  return t
end

local function OcultarMapaR33(invalidar)
  for _, t in ipairs(manchas) do OcultarR33(t.fondo, invalidar); OcultarR33(t.borde, invalidar) end
  for _, t in ipairs(puntosRec) do OcultarR33(t, invalidar) end
  if capa and (capaVisible or invalidar) then capa:Hide(); capaVisible = false end
  if invalidar then nivelCapa = nil end
end
local function PintarMapa()
  local mapa = WorldMapFrame
  if suspendidoZonasR33 or not mapa or not mapa.IsShown or not mapa:IsShown() or not (mapa.GetMapID and mapa.GetCanvas) then OcultarMapaR33(); return end
  local idMapa, lienzo = mapa:GetMapID(), mapa:GetCanvas()
  if not idMapa or not lienzo then OcultarMapaR33(); return end
  local ancho, alto = lienzo:GetWidth(), lienzo:GetHeight()
  if not Finito(ancho) or not Finito(alto) or ancho <= 0 or alto <= 0 then OcultarMapaR33(); return end
  if not capa then
    capa = CreateFrame("Frame", nil, lienzo); capa:SetAllPoints(lienzo)
  elseif capa:GetParent() ~= lienzo then
    OcultarMapaR33(); capa:SetParent(lienzo); capa:ClearAllPoints(); capa:SetAllPoints(lienzo); nivelCapa = nil
  end
  local nivel = (lienzo:GetFrameLevel() or 1) + 1500
  if nivelCapa ~= nivel then capa:SetFrameLevel(nivel); nivelCapa = nivel end
  if not capaVisible then capa:Show(); capaVisible = true end
  local n = 0
  if ZonasVisiblesR33() then
    for i, g in ipairs(ZonasDelPaso()) do
      if g.m == idMapa then
        n = n + 1
        local t = Mancha(n)
        local r, gr, b = ColorDe(i, g)
        local w = g.r / 100 * ancho * 2
        local x, y = g.x / 100 * ancho, -g.y / 100 * alto
        TexturaR33(t.fondo, lienzo, "TOPLEFT", x, y, w, r, gr, b, g.actual and 0.30 or 0.20)
        TexturaR33(t.borde, lienzo, "TOPLEFT", x, y, w * 0.55, r, gr, b, 0.10)
      end
    end
  end
  for i = n + 1, #manchas do OcultarR33(manchas[i].fondo); OcultarR33(manchas[i].borde) end
  -- ruta de recolección: un punto en cada parada, unidas en círculo
  local rec = GL.RutaRecoleccion and GL.RutaRecoleccion()
  local usados = 0
  if rec and rec.m == idMapa and rec.puntos then
    local escala = lienzo:GetScale() or 1
    if not Finito(escala) or escala <= 0 then escala = 1 end
    local col = rec.color or { 0.25, 0.85, 0.35 }
    local np = #rec.puntos
    for i = 1, np do
      local a, b = rec.puntos[i], rec.puntos[i % np + 1]
      local x1, y1, x2, y2 = a[1] / 100 * ancho, -a[2] / 100 * alto, b[1] / 100 * ancho, -b[2] / 100 * alto
      local largo = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) * escala
      local cuantos = math.max(1, math.floor(largo / 10))
      for k = 0, cuantos - 1 do
        if usados >= 600 then break end
        usados = usados + 1
        local t = puntosRec[usados]
        if not t then t = capa:CreateTexture(nil, "OVERLAY"); t:SetTexture("Interface\\Buttons\\WHITE8X8"); puntosRec[usados] = t end
        local grande = (k == 0)
        local lado = (grande and 8 or 3) / escala
        local f = k / cuantos
        TexturaR33(t, lienzo, "TOPLEFT", x1 + (x2 - x1) * f, y1 + (y2 - y1) * f, lado, col[1], col[2], col[3], grande and 1 or 0.8)
      end
    end
  end
  for i = usados + 1, #puntosRec do OcultarR33(puntosRec[i]) end
end
local function PintarMapaSeguroR33()
  local ok, err = pcall(PintarMapa)
  if not ok then
    OcultarMapaR33(true)
    if GL.Fallo then GL.Fallo(L"zonas en el mapa", err) end
  end
end
GL.PintarZonasMapa = PintarMapaSeguroR33

-- Se pinta a la vez que los iconos de los destinos (Mapa.lua llama siempre a GL.ActualizarPines)
if GL.ActualizarPines then
  local original = GL.ActualizarPines
  GL.ActualizarPines = function(...)
    original(...)
    PintarMapaSeguroR33()
  end
end

------------------------------------------------------------------------
-- Minimapa
------------------------------------------------------------------------
local DIAMETRO = { [false] = { 466.67, 400, 333.33, 266.67, 200, 133.33 }, [true] = { 300, 240, 180, 120, 80, 50 } }
local mini, mascara = {}, nil
local function OcultarMiniR33(invalidar)
  for _, t in ipairs(mini) do OcultarR33(t, invalidar) end
end
local function AnchoZona(m)
  if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
  local _, a = C_Map.GetWorldPosFromMapPos(m, CreateVector2D(0, 0.5))
  local _, b = C_Map.GetWorldPosFromMapPos(m, CreateVector2D(0.5, 0.5))
  if not a or not b then return nil end
  local x1, y1 = a:GetXY(); local x2, y2 = b:GetXY()
  if not (Finito(x1) and Finito(y1) and Finito(x2) and Finito(y2)) then return nil end
  local ancho = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) * 2
  return Finito(ancho) and ancho > 0 and ancho or nil
end
local anchos = {}

-- Reintentar una máscara no disponible, sin repetir la creación cada fotograma.
local intentosMascara = 0
local function PrepararMascara()
  if mascara or not Minimap.CreateMaskTexture then return end
  if intentosMascara > 0 then intentosMascara = intentosMascara - 1; return end
  intentosMascara = 24 -- aproximadamente cinco segundos entre intentos
  local ok, m = pcall(Minimap.CreateMaskTexture, Minimap)
  if not ok or not m then return end
  local lista = pcall(function()
    m:SetTexture(CIRCULO, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(Minimap)
  end)
  if not lista then return end
  mascara = m
  for _, t in ipairs(mini) do
    if t.AddMaskTexture then pcall(t.AddMaskTexture, t, mascara) end
  end
end

local function Mini(i)
  local t = mini[i]
  if t then return t end
  t = Minimap:CreateTexture(nil, "ARTWORK")
  t:SetTexture(CIRCULO)
  if mascara and t.AddMaskTexture then pcall(t.AddMaskTexture, t, mascara) end
  mini[i] = t
  return t
end

-- 10.0.1 (C4): el minimapa se repinta 5 veces por segundo; las zonas del paso solo cambian al cambiar el paso, el
-- destino o el diario. Se guardan hasta el siguiente cambio (eventos del diario o cualquier refresco de la guía).
local zonasGen, zonasCache, zonasClave = 0, nil, {}
local function ZonasMinimapa()
  local db = DB()
  local actual = GL.DestinoActual and GL.DestinoActual()
  local k = zonasClave
  if zonasCache and k[1] == zonasGen and k[2] == GL.RUTA and k[3] == db.seccion and k[4] == db.paso and k[5] == actual then
    return zonasCache
  end
  zonasCache = ZonasDelPaso()
  k[1], k[2], k[3], k[4], k[5] = zonasGen, GL.RUTA, db.seccion, db.paso, actual
  return zonasCache
end
local function OlvidarZonas() zonasGen = zonasGen + 1; zonasCache = nil end
do
  local cambios = CreateFrame("Frame")
  for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "UNIT_QUEST_LOG_CHANGED", "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD" }) do
    pcall(cambios.RegisterEvent, cambios, e)
  end
  -- Las llaves y otros objetivos individuales pueden cambiar solo con las bolsas.
  if GL.Evento then GL.Evento(cambios, "BAG_UPDATE_DELAYED", "BAG_UPDATE") end
  cambios:SetScript("OnEvent", function(_, e)
    OlvidarZonas()
    if e == "PLAYER_LEAVING_WORLD" then
      suspendidoZonasR33 = true; OcultarMapaR33(); OcultarMiniR33()
    elseif e == "PLAYER_ENTERING_WORLD" then
      suspendidoZonasR33 = false
      if GL.PintarZonasMapa then GL.PintarZonasMapa() end
    end
  end)
  GL.trasRefrescar = GL.trasRefrescar or {}
  table.insert(GL.trasRefrescar, OlvidarZonas)
end

local function PintarMinimapa()
  if suspendidoZonasR33 or not ZonasVisiblesR33() or not Minimap or not GL.Vector or DB().minimapaDestinos == false or (Minimap.IsShown and not Minimap:IsShown()) then OcultarMiniR33(); return end
  local dentro = IsIndoors and IsIndoors() and true or false
  local zoom = (Minimap.GetZoom and Minimap:GetZoom()) or 0
  if not Finito(zoom) then OcultarMiniR33(); return end
  local diam = DIAMETRO[dentro][zoom + 1] or 466.67
  local ancho = Minimap:GetWidth()
  if not Finito(ancho) or ancho <= 0 then OcultarMiniR33(); return end
  local radio = ancho / 2
  local girar = GetCVar and GetCVar("rotateMinimap") == "1"
  local cara = 0
  if girar then
    if not GetPlayerFacing then OcultarMiniR33(); return end
    cara = GetPlayerFacing()
    if not Finito(cara) then OcultarMiniR33(); return end
  end
  PrepararMascara()
  local n = 0
  for i, g in ipairs(ZonasMinimapa()) do
    local este, sur = GL.Vector(g)   -- 10.0.1: g ya tiene m, x e y; sin tabla nueva en cada repintado
    if Finito(este) and Finito(sur) then
      if anchos[g.m] == nil then
        local ok, anchoZona = pcall(AnchoZona, g.m)
        if ok and anchoZona then anchos[g.m] = anchoZona end
      end
      local yardas = (anchos[g.m] or 1500) * g.r / 100
      local x, y = este, -sur
      if girar and cara then
        local c, s = math.cos(cara), math.sin(cara)
        x, y = x * c + y * s, -x * s + y * c
      end
      local escala = radio / (diam / 2)
      local px, py, pr = x * escala, y * escala, yardas * escala
      local dist = math.sqrt(px * px + py * py)
      -- sin máscara, solo se pinta si la zona cabe dentro del minimapa
      if dist - pr < radio and (mascara or dist + pr <= radio) then
        n = n + 1
        local t = Mini(n)
        local r, gr, b = ColorDe(i, g)
        TexturaR33(t, Minimap, "CENTER", px, py, pr * 2, r, gr, b, g.actual and 0.32 or 0.22)
      end
    end
  end
  for i = n + 1, #mini do OcultarR33(mini[i]) end
end
local function PintarMiniSeguroR33()
  local ok, err = pcall(PintarMinimapa)
  if not ok then
    OcultarMiniR33(true)
    if GL.Fallo then GL.Fallo(L"zonas en el minimapa", err) end
  end
end
GL.PintarZonasMinimapaR33 = PintarMiniSeguroR33

local reloj = 0
local ev = GL.MarcoInicio(CreateFrame("Frame"))
ev:SetScript("OnUpdate", function(_, dt)
  reloj = reloj + (dt or 0)
  if reloj < 0.2 then return end
  reloj = 0
  if GL.EnRelojA04 then   -- 10.1.1 A-04: caché del paso en este fotograma; los errores siguen saliendo igual
    local ok, e = GL.EnRelojA04(PintarMiniSeguroR33)
    if not ok then error(e, 0) end
  else PintarMiniSeguroR33() end
end)

GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "zonasMision", "Zonas de misión sombreadas",
  "En el mapa del mundo y en el minimapa, un círculo de color donde están los objetivos de cada misión del paso. El del destino de la flecha, en el color del acento.",
  function() return Activo() end, function(v) DB().zonasMision = v; if GL.ActualizarPines then pcall(GL.ActualizarPines) end; PintarMiniSeguroR33() end, pestana = "flecha" })

GL._zonas = { Zonas = ZonasDelPaso, Mapa = PintarMapaSeguroR33, Minimapa = PintarMiniSeguroR33 }
