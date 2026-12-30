-- CampoBatalla103.lua (10.2.4): modo campo de batalla, el gemelo del modo mazmorra.
--  · Al entrar en un campo de batalla, la guía deja sitio a un panel con su mapa, sus objetivos y quién tiene cada uno.
--  · El dibujo del mapa, los objetivos, su sitio, quién los controla y las banderas los da el juego en cada momento: aquí no
--    hay coordenadas escritas. Si el juego no da algo, el panel lo dice y enseña el resto.
--  · «Cómo se gana» sale de lo publicado para WoW Forever (Blizzard, Warcraft Tavern y space4games, diciembre de 2026).
--  · Desde fuera se abre con /ga campo, desde Equipo JcJ o desde el buscador, para mirar cada campo antes de entrar.
-- No escucha el registro de combate ni manda mensajes. Con el panel cerrado no hace nada. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 or not GL.CrearVista103 then return end
local V, C = GL.V103, GL.colores
local T = V.T
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {} end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Num(v) return Publico(v) and type(v) == "number" and v == v and math.abs(v) < math.huge and v or nil end
local function Texto(v) return Publico(v) and type(v) == "string" and v ~= "" and v or nil end
local function Leer(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  for i = 2, 10 do if not Publico(r[i]) then r[i] = nil end end
  return unpack(r, 2, 10)
end
local function Activo() return DB().modoCampo ~= false end
local function Ahora() return (GetTime and GetTime()) or 0 end

------------------------------------------------------------------------
-- Los cuatro campos de WoW Forever
------------------------------------------------------------------------
-- mapa = número del mapa en el cliente clásico; solo se usa si el juego dice que ese mapa se llama así
local CAMPOS = {
  { clave = "garganta", es = "Garganta Grito de Guerra", en = "Warsong Gulch", corto = T("Garganta", "Warsong"), inst = 489, mapa = 1460, icono = "Interface\\Icons\\INV_Misc_Rune_07",
    niveles = T("nivel 10 a 60", "level 10 to 60"), lados = "10 vs 10", gana = T("Gana quien captura 3 banderas.", "First to capture 3 flags wins."),
    claves = { T("Coge la bandera de su base y llévala a la tuya.", "Take the flag from their base and bring it to yours."),
      T("Si tocan la vuestra, matad a quien la lleva y recuperadla.", "If they take yours, kill the carrier and return it."),
      T("Las dos banderas se ven aquí, en el mapa, cuando el juego dice dónde están.", "Both flags show on this map when the game reports where they are.") } },
  { clave = "arathi", es = "Cuenca de Arathi", en = "Arathi Basin", corto = "Arathi", inst = 529, mapa = 1461, icono = "Interface\\Icons\\INV_Jewelry_Amulet_07",
    niveles = T("nivel 20 a 60", "level 20 to 60"), lados = "15 vs 15", gana = T("Gana quien llega antes a 2000 puntos.", "First to 2,000 points wins."),
    claves = { T("Hay 5 bases y cada una da puntos mientras es vuestra.", "There are 5 bases and each one gives points while you hold it."),
      T("Con 3 bases seguras vais por delante.", "Holding 3 bases puts you ahead."),
      T("Deja siempre a alguien en cada base: se pierden en un momento.", "Always leave someone at each base: they are lost in a moment.") } },
  { clave = "alterac", es = "Valle de Alterac", en = "Alterac Valley", corto = "Alterac", inst = 30, mapa = 1459, icono = "Interface\\Icons\\INV_Jewelry_Necklace_21",
    niveles = T("nivel 51 a 60", "level 51 to 60"), lados = "40 vs 40", gana = T("Gana quien mata al general enemigo.", "Killing the enemy general wins."),
    claves = { T("El general empieza con una mejora de 4 cargas durante 20 minutos. Cada objetivo que tomáis le quita una.", "The general starts with a 4-stack buff for 20 minutes. Each objective you take removes one."),
      T("Los cementerios acercan dónde reaparecéis.", "Graveyards move your respawn closer."),
      T("No da puntos de rango.", "It gives no Rank Points.") } },
  { clave = "lanzanegra", es = "Islas Lanza Negra", en = "Darkspear Islands", corto = T("Lanza Negra", "Darkspear"), icono = "Interface\\Icons\\INV_BannerPVP_01",
    niveles = T("nivel 30 a 60", "level 30 to 60"), lados = "15 vs 15", gana = T("Gana quien llega antes a 2000 puntos.", "First to 2,000 points wins."),
    claves = { T("4 bases que dan puntos mientras son vuestras.", "4 bases that give points while you hold them."),
      T("La bandera del centro da puntos de golpe si la llevas a una base vuestra.", "The center flag gives instant points if you carry it to a base you hold.") } },
}
GL.CAMPOS103 = CAMPOS
local function Minus(s) return Texto(s) and s:lower() or "" end
local function PorNombre(n)
  n = Minus(n)
  if n == "" then return nil end
  for _, x in ipairs(CAMPOS) do if Minus(x.es) == n or Minus(x.en) == n then return x end end
end
local function Nombre(x) return x.nombre or (GL.ingles and x.en) or x.es end

------------------------------------------------------------------------
-- El mapa del campo: el del juego
------------------------------------------------------------------------
local indice
local function MapaDe(x)   -- su número de mapa, o nil si este cliente no lo tiene con ese nombre
  if x.uiMapa ~= nil then return x.uiMapa or nil end
  local function Es(id)
    local info = Leer(C_Map and C_Map.GetMapInfo, id)
    return type(info) == "table" and Texto(info.name) and (Minus(info.name) == Minus(x.es) or Minus(info.name) == Minus(x.en))
  end
  if x.mapa and Es(x.mapa) then x.uiMapa = x.mapa; return x.mapa end
  if not indice then   -- una vez por sesión y solo si alguien mira un campo cuyo número no se conoce
    indice = {}
    for id = 1, 2600 do
      local info = Leer(C_Map and C_Map.GetMapInfo, id)
      if type(info) == "table" and Texto(info.name) and not indice[Minus(info.name)] then indice[Minus(info.name)] = id end
    end
  end
  x.uiMapa = indice[Minus(x.es)] or indice[Minus(x.en)] or false
  return x.uiMapa or nil
end
local function Arte(id)
  local capas = id and Leer(C_Map and C_Map.GetMapArtLayers, id)
  local k = type(capas) == "table" and capas[1]
  if type(k) ~= "table" then return nil end
  local w, h, tw, th = Num(k.layerWidth), Num(k.layerHeight), Num(k.tileWidth), Num(k.tileHeight)
  if not (w and h and tw and th) or w <= 0 or h <= 0 or tw <= 0 or th <= 0 then return nil end
  local n = math.ceil(w / tw) * math.ceil(h / th)
  local tex = Leer(C_Map.GetMapArtLayerTextures, id, 1)
  if n > 400 or type(tex) ~= "table" or #tex < n then return nil end
  return { w = w, h = h, tw = tw, th = th, n = n, tex = tex }
end

------------------------------------------------------------------------
-- Los objetivos, en vivo
------------------------------------------------------------------------
local campo, dentro = nil, false   -- el campo que se enseña y si estás en él
local objetivos, desde = {}, {}    -- desde[nombre] = { estado, cuándo cambió, de quién es, de quién era }
local function Bando(d)   -- de quién es, según lo que dice el juego con sus propias palabras
  d = Minus(d)
  if d == "" then return nil end
  local a, h = Minus(FACTION_ALLIANCE or "Alliance"), Minus(FACTION_HORDE or "Horde")
  local conflicto = d:find("onflict", 1, true) ~= nil or d:find("ataque", 1, true) ~= nil or d:find("attack", 1, true) ~= nil
  local si, sh = d:find(a, 1, true), d:find(h, 1, true)
  return (si and not sh and "Alliance") or (sh and not si and "Horde") or nil, conflicto
end
-- Alterac: el juego marca con otro punto cada torre o búnker destruido y cada sitio en disputa. Números de los puntos de
-- Forever tomados de Capping (BigWigsMods), que los usa en este mismo campo; valen para saberlo aunque se entre tarde.
local CAIDAS = { [1352] = "Alliance", [1355] = "Alliance", [1380] = "Alliance", [1389] = "Alliance", [1362] = "Horde", [1377] = "Horde", [1405] = "Horde", [1528] = "Horde" }
local LO_TOMA = {}
for _, id in ipairs({ 1353, 1356, 1381, 1390, 1379, 1407, 1530, 1363, 1396, 1399, 1393, 1388, 1375, 1369, 1373 }) do LO_TOMA[id] = "Alliance" end
for _, id in ipairs({ 1354, 1357, 1382, 1391, 1378, 1406, 1529, 1364, 1397, 1400, 1394, 1387, 1376, 1370, 1372 }) do LO_TOMA[id] = "Horde" end
local function Caida(o)   -- de quién era lo destruido; true si se sabe que cayó pero no de quién era
  if campo.mapa == 1459 and CAIDAS[o.id] then return CAIDAS[o.id] end
  local d = Minus(o.d)
  if d:find("destru", 1, true) or d:find("destroy", 1, true) then
    local n = Minus(o.n)
    return (n:find("búnker", 1, true) or n:find("bunker", 1, true)) and "Alliance" or (n:find("torre", 1, true) or n:find("tower", 1, true)) and "Horde" or true
  end
end
local function LeerObjetivos()
  local id = campo and campo.vivo
  local r = {}
  local ids = id and Leer(C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIForMap, id)
  for _, poi in ipairs(type(ids) == "table" and ids or {}) do
    local i = Num(poi) and Leer(C_AreaPoiInfo.GetAreaPOIInfo, id, poi)
    local n = type(i) == "table" and Texto(i.name)
    if n then
      local o = { id = poi, n = n, d = Texto(i.description), atlas = Texto(i.atlasName), tex = Num(i.textureIndex) }
      if type(i.position) == "table" and i.position.GetXY then
        local x, y = Leer(i.position.GetXY, i.position)
        if Num(x) and Num(y) and x > 0 and y > 0 and x <= 1 and y <= 1 then o.x, o.y = x, y end
      end
      o.bando, o.conflicto = Bando(o.d)
      o.caida = Caida(o)
      if o.caida then o.bando, o.conflicto = nil, nil end
      local estado = (o.d or "") .. "|" .. tostring(o.tex) .. "|" .. tostring(o.atlas)
      local antes = desde[n]
      if not antes then desde[n] = { estado, nil, o.bando }   -- lo primero que se ve no dice cuándo empezó
      elseif antes[1] ~= estado then desde[n] = { estado, Ahora(), o.bando, antes[3] or antes[4] } end
      o.t = desde[n][2]
      o.era = o.conflicto and desde[n][4] or nil   -- de quién era antes de la disputa: solo si se ha visto aquí
      local toma = o.conflicto and campo.mapa == 1459 and LO_TOMA[o.id]
      if toma then o.era = toma == "Alliance" and "Horde" or "Alliance" end
      r[#r + 1] = o
    end
  end
  -- primero lo que está en disputa, luego lo tuyo y lo suyo, y al final lo destruido, por nombre: el orden no baila mientras nada cambia
  local yo = Leer(UnitFactionGroup, "player")
  local function Orden(o) return o.caida and 5 or o.conflicto and 1 or o.bando and (o.bando == yo and 2 or 3) or 4 end
  table.sort(r, function(a, b)
    local x, y = Orden(a), Orden(b)
    if x ~= y then return x < y end
    if a.n ~= b.n then return a.n < b.n end
    return a.id < b.id
  end)
  objetivos = r
end
local function Banderas()
  local id = campo and campo.vivo
  local r = {}
  local n = id and Num(Leer((C_PvP and C_PvP.GetNumBattlefieldFlagPositions) or GetNumBattlefieldFlagPositions)) or 0
  local fn = (C_PvP and C_PvP.GetBattlefieldFlagPosition) or GetBattlefieldFlagPosition
  for i = 1, math.min(n, 4) do
    local x, y, tex = Leer(fn, i, id)
    if Num(x) and Num(y) and (x > 0 or y > 0) and x <= 1 and y <= 1 then r[#r + 1] = { x = x, y = y, tex = Num(tex) or Texto(tex) } end
  end
  return r
end
local function Yo()
  local pos = campo and campo.vivo and Leer(C_Map and C_Map.GetPlayerMapPosition, campo.vivo, "player")
  if type(pos) ~= "table" or not pos.GetXY then return nil end
  local x, y = Leer(pos.GetXY, pos)
  if Num(x) and Num(y) and x >= 0 and x <= 1 and y >= 0 and y <= 1 and (x > 0 or y > 0) then return x, y end
end
local function Tiempo(s) s = math.max(0, math.floor(s)); return math.floor(s / 60) .. ":" .. string.format("%02d", s % 60) end

------------------------------------------------------------------------
-- El dibujo
------------------------------------------------------------------------
local ven, vista, mapa
local AZUL, ROJO, ORO = { 0.25, 0.55, 1 }, { 1, 0.28, 0.24 }, { 1, 0.82, 0.15 }
local function ColorDe(o) return o.conflicto and ORO or o.bando == "Alliance" and AZUL or o.bando == "Horde" and ROJO or { 0.75, 0.75, 0.78 } end
local function Hex(c) return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end
local GRIS = { 0.42, 0.42, 0.46 }
local function Destino(o)
  local d = o.x and dentro and not o.caida and { m = campo.vivo, x = o.x * 100, y = o.y * 100, z = Nombre(campo), n = o.n, campo103 = true } or nil
  return d and V.Valido(d) and d or nil
end
local function PonerCruz(t, o, ancla)   -- lo destruido: el dibujo en gris y una cruz roja encima
  if ancla.SetDesaturated then ancla:SetDesaturated(o.caida and true or false) end
  ancla:SetAlpha(o.caida and 0.6 or 1)
  t:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
  t:ClearAllPoints(); t:SetPoint("TOPLEFT", ancla, "TOPLEFT", 1, -1); t:SetPoint("BOTTOMRIGHT", ancla, "BOTTOMRIGHT", -1, 1)
  GL.Mostrar(t, o.caida and true or false)
end
local function Destruido(o)
  return T("Destruido", "Destroyed") .. (o.caida == "Alliance" and T(" · era de la Alianza", " · was Alliance") or o.caida == "Horde" and T(" · era de la Horda", " · was Horde") or "")
end
local function PonerDibujo(t, o)
  if o.atlas and t.SetAtlas and pcall(t.SetAtlas, t, o.atlas) then return end
  local coords = (C_Minimap and C_Minimap.GetPOITextureCoords) or GetPOITextureCoords
  if o.tex and coords then
    local a, b, c, d = Leer(coords, o.tex)
    if Num(a) and Num(b) and Num(c) and Num(d) then
      t:SetTexture("Interface\\Minimap\\POIIcons"); t:SetTexCoord(a, b, c, d)
      return
    end
  end
  t:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_2"); t:SetTexCoord(0, 1, 0, 1)
end
local function CrearMapa()
  mapa = CreateFrame("Frame", nil, ven)
  mapa.losetas, mapa.marcas, mapa.banderas = {}, {}, {}
  local f = mapa:CreateTexture(nil, "BACKGROUND", nil, -8)
  f:SetAllPoints(); f:SetColorTexture(0.04, 0.05, 0.08, 1)
  mapa.capa = CreateFrame("Frame", nil, mapa)   -- las marcas, por encima del dibujo
  mapa.capa:SetAllPoints()
  mapa.yo = mapa.capa:CreateTexture(nil, "OVERLAY", nil, 3)
  mapa.yo:SetTexture("Interface\\Minimap\\MinimapArrow"); mapa.yo:SetSize(22, 22)
end
local function Marca(i)
  local b = mapa.marcas[i]
  if b then return b end
  b = CreateFrame("Button", nil, mapa.capa)
  b:SetSize(20, 20)
  b.aro = b:CreateTexture(nil, "BACKGROUND")
  b.aro:SetPoint("TOPLEFT", b, "TOPLEFT", -2, 2); b.aro:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -2)
  b.img = b:CreateTexture(nil, "ARTWORK"); b.img:SetAllPoints()
  b.cruz = b:CreateTexture(nil, "OVERLAY")
  b:SetScript("OnClick", function(self) local d = self.o and Destino(self.o); if d then V.Viajar(d); vista.Refrescar() end end)
  b:SetScript("OnEnter", function(self)
    local o = self.o
    if not (o and GameTooltip) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(o.n, 1, 0.82, 0)
    if o.caida then GameTooltip:AddLine(Destruido(o), 1, 0.42, 0.37, true) elseif o.d then GameTooltip:AddLine(o.d, 1, 1, 1, true) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  mapa.marcas[i] = b
  return b
end
local function En(t, x, y) t:ClearAllPoints(); t:SetPoint("CENTER", mapa, "TOPLEFT", x * mapa.w, -y * mapa.h) end
-- Los aros son opcionales. Un cliente sin esas texturas sigue pudiendo pintar la unidad.
local function PrepararAros(f)
  local P = Enum and Enum.PingTextureType
  if not (P and f.SetPlayerPingTexture) then return end
  f:SetPlayerPingTexture(P.Center, "Interface\\Minimap\\UI-Minimap-Ping-Center", 32, 32)
  f:SetPlayerPingTexture(P.Expand, "Interface\\Minimap\\UI-Minimap-Ping-Expand", 32, 32)
  f:SetPlayerPingTexture(P.Rotation, "Interface\\Minimap\\UI-Minimap-Ping-Rotate", 70, 70)
end
local function OcultarJugador()
  if not mapa then return end
  if mapa.juego then mapa.juego:Hide() end
  mapa.yo:Hide()
end
-- Dentro de un campo de batalla el juego no da tu posición a los addons, pero tiene un marco suyo que la pinta sin decirla:
-- el mismo que usa su mapa. Devuelve true si se encarga él; si no existe o falla, queda la flecha de siempre.
local function PintarmeElJuego()
  local id = campo and campo.vivo
  local f = mapa.juego
  if f == false then return false end
  if not id then if f then f:Hide() end; return false end
  local ok = pcall(function()
    if not f then
      f = CreateFrame("UnitPositionFrame", nil, mapa.capa)
      f:SetAllPoints(mapa.capa)
      f:EnableMouse(false)   -- los objetivos de debajo siguen teniendo su ayuda y su clic
      f.conAros = f.StartPlayerPing and pcall(PrepararAros, f)
    end
    f:SetFrameLevel((mapa.capa:GetFrameLevel() or 1) + 8)
    local abre = f.id ~= id or not f:IsShown()
    if abre then f:SetUiMapID(id); f.id = id end
    local lado = math.floor(math.max(36, math.min(52, 36 * math.sqrt(mapa.w / 286))))
    -- El marco nativo sigue al jugador. Reconstruir la unidad solo al abrir o cambiar el tamaño.
    if abre or f.ladoJugador ~= lado then
      f:ClearUnits()
      f:AddUnit("player", "Interface\\Minimap\\MinimapArrow", lado, lado, 1, 1, 1, 1, 7, true)
      f:FinalizeUnits()
      f.ladoJugador = lado
    end
    f:Show()
    if abre and f.conAros then f.conAros = pcall(f.StartPlayerPing, f, 3, 0.25) end
  end)
  if not ok then
    if f then pcall(f.Hide, f) end   -- no se vuelve a probar hasta recargar
    mapa.juego = false
    return false
  end
  mapa.juego = f
  return true
end
-- Lo que se mueve: tú y las banderas. Una vez por segundo y solo con el mapa a la vista.
local function Mover()
  if not (mapa and mapa:IsVisible() and mapa.w) then return end
  local x, y
  if not PintarmeElJuego() then x, y = Yo() end
  if x then
    En(mapa.yo, x, y)
    local g = Num(Leer(GetPlayerFacing))
    if g and mapa.yo.SetRotation then mapa.yo:SetRotation(g) end
  end
  GL.Mostrar(mapa.yo, x ~= nil)
  local l = Banderas()
  for i, b in ipairs(l) do
    local t = mapa.banderas[i]
    if not t then t = mapa.capa:CreateTexture(nil, "OVERLAY", nil, 4); t:SetSize(24, 24); mapa.banderas[i] = t end
    t:SetTexture(b.tex or "Interface\\Icons\\INV_BannerPVP_01"); En(t, b.x, b.y); t:Show()
  end
  for i = #l + 1, #mapa.banderas do mapa.banderas[i]:Hide() end
end
-- Pinta el mapa en «ancho» puntos como mucho, sin pasar de «tope» de alto. Devuelve su alto y su ancho, o nil si el juego no da el dibujo
local function PintarMapa(ancho, tope)
  local id = campo.vivo or MapaDe(campo)
  local a = Arte(id)
  if not a then if mapa then mapa:Hide() end; return nil end
  ancho = math.floor(math.min(ancho, tope * a.w / a.h))
  local lado = math.floor(math.max(18, math.min(34, 20 * math.sqrt(ancho / 286))))   -- las marcas crecen con el mapa, pero menos
  if not mapa then CrearMapa() end
  local e = ancho / a.w
  mapa.w, mapa.h = ancho, math.floor(a.h * e)
  if mapa.id ~= id or mapa.ancho ~= ancho then
    mapa.id, mapa.ancho = id, ancho
    local cols = math.ceil(a.w / a.tw)
    for i = 1, a.n do
      local t = mapa.losetas[i]
      if not t then t = mapa:CreateTexture(nil, "BACKGROUND"); mapa.losetas[i] = t end
      local x, y = ((i - 1) % cols) * a.tw, math.floor((i - 1) / cols) * a.th
      local w, h = math.min(a.tw, a.w - x), math.min(a.th, a.h - y)   -- la última columna y la última fila vienen con relleno
      t:SetTexture(a.tex[i]); t:SetTexCoord(0, w / a.tw, 0, h / a.th)
      t:ClearAllPoints(); t:SetPoint("TOPLEFT", mapa, "TOPLEFT", x * e, -y * e); t:SetSize(w * e, h * e)
      t:Show()
    end
    for i = a.n + 1, #mapa.losetas do mapa.losetas[i]:Hide() end
  end
  local n = 0
  for _, o in ipairs(objetivos) do
    if o.x then
      n = n + 1
      local b = Marca(n)
      b.o = o
      PonerDibujo(b.img, o); PonerCruz(b.cruz, o, b.img)
      local c = ColorDe(o)
      b.aro:SetColorTexture(c[1], c[2], c[3], (o.bando or o.conflicto) and 0.55 or 0)
      b:SetSize(lado, lado); En(b, o.x, o.y); b:Show()
    end
  end
  for i = n + 1, #mapa.marcas do mapa.marcas[i]:Hide() end
  return mapa.h, ancho
end

------------------------------------------------------------------------
-- Tus misiones de este campo: las del diario que el juego agrupa con su nombre
------------------------------------------------------------------------
local function Misiones()
  local r, hay = {}, false
  local nombres = { Minus(campo.es), Minus(campo.en), Minus(campo.nombre) }
  local function Es(t) for _, n in ipairs(nombres) do if n ~= "" and Minus(t) == n then return true end end return false end
  local function Una(titulo, cabecera, id, completa)
    if cabecera then hay = Es(titulo)
    elseif hay and Texto(titulo) then
      local p = {}
      for _, o in ipairs(Num(id) and Leer(C_QuestLog and C_QuestLog.GetQuestObjectives, id) or {}) do
        if type(o) == "table" and Texto(o.text) then p[#p + 1] = o.text end
      end
      r[#r + 1] = { n = titulo, id = id, lista = completa == true or completa == 1, p = p }
    end
  end
  if C_QuestLog and C_QuestLog.GetInfo and C_QuestLog.GetNumQuestLogEntries then
    for i = 1, Num(Leer(C_QuestLog.GetNumQuestLogEntries)) or 0 do
      local q = Leer(C_QuestLog.GetInfo, i)
      if type(q) == "table" then
        local id = Num(q.questID)
        Una(q.title, Publico(q.isHeader) and q.isHeader, id, id and Leer(C_QuestLog.IsComplete, id))
      end
    end
  elseif GetNumQuestLogEntries and GetQuestLogTitle then
    for i = 1, Num(Leer(GetNumQuestLogEntries)) or 0 do
      local t, _, _, cab, _, comp, _, id = Leer(GetQuestLogTitle, i)
      Una(t, cab, id, comp)
    end
  end
  return r
end

------------------------------------------------------------------------
-- La ventana
------------------------------------------------------------------------
local ALTO_CAB = 30
local misiones = {}
local function EnRuta(o) local d = Destino(o); return d and V.EnRuta(d), d end
-- Casillas: icono del juego, nombre corto y color de quien lo tiene. En disputa, además, el tiempo y si lo ganáis o lo perdéis.
-- Cada bando en su lado: lo vuestro a la izquierda y lo suyo a la derecha. Lo que está en disputa o destruido, en el lado de quien lo tenía.
local casillas, medida
local ALTO_DISPUTA, ALTO_CASILLA, ALTO_LETRERO, CENTRO = 36, 24, 20, 6
local function PorLado(ancho) return ancho >= 700 and 2 or 1 end   -- casillas por fila en cada lado
local function Reparto()   -- los puestos de cada objetivo en la lista: los vuestros, los suyos y los de nadie
  local yo = Leer(UnitFactionGroup, "player")
  local mios, suyos, nadie = {}, {}, {}
  for i, o in ipairs(objetivos) do
    local de = o.caida or o.conflicto and o.era or o.bando
    local l = (de == "Alliance" or de == "Horde") and (de == yo and mios or suyos) or nadie
    l[#l + 1] = i
  end
  return mios, suyos, nadie
end
-- Recorre una lista en por columnas y llama a fn(puesto, columna, y, alto); devuelve dónde acaba
local function Apilar(lista, por, y, fn)
  local col, alto = 0, nil
  for _, i in ipairs(lista) do
    local tam = objetivos[i].conflicto and ALTO_DISPUTA or ALTO_CASILLA
    if col >= por or (alto and alto ~= tam) then y, col = y + alto + 3, 0 end
    alto = tam
    if fn then fn(i, col, y, tam) end
    col = col + 1
  end
  return y + (alto and alto + 3 or 0)
end
local function AltoCasillas(ancho, n)   -- sitio para la mitad en cada lado y la mitad de ellos en disputa: así el mapa casi nunca cambia de tamaño a mitad de partida
  local por = PorLado(ancho)
  local m = math.ceil(n / 2)
  local d = math.ceil(m / 2)
  local fijo = math.ceil(d / por) * (ALTO_DISPUTA + 3) + math.ceil((m - d) / por) * (ALTO_CASILLA + 3) + ALTO_LETRERO + 4
  local mios, suyos, nadie = Reparto()
  local y = (#mios + #suyos > 0) and ALTO_LETRERO or 0
  y = math.max(Apilar(mios, por, y), Apilar(suyos, por, y))
  return math.max(fijo, Apilar(nadie, 2, y + 5) + 2)
end
-- De la abreviatura que menos quita a la que más; se para en cuanto cabe
local CORTOS = { { "^Puesto de auxilio de la ", "Auxilio " }, { "^Puesto de auxilio de ", "Auxilio " }, { "^Puesto de auxilio ", "Auxilio " }, { "^Puesto de socorro de la ", "Socorro " }, { "^Puesto de socorro de ", "Socorro " }, { "^Puesto de socorro ", "Socorro " },
  { "^Cementerio de ", "Cem. " }, { "^Cementerio ", "Cem. " }, { "^Búnker ", "Bún. " },
  { " Norte de ", " N. " }, { " Sur de ", " S. " }, { " Norte ", " N. " }, { " Sur ", " S. " }, { " Aid Station$", " Aid" }, { " Relief Hut$", " Hut" }, { " Graveyard$", " GY" }, { " North Bunker$", " N. Bk." }, { " South Bunker$", " S. Bk." }, { " Bunker$", " Bk." },
  -- las dos torres del mismo nombre: el lado va delante, para que no se pierda si aun así no cabe
  { "^Torre (.-) d?e?l? ?[Oo]este$", "Torre O. %1", "^Torre (.-) d?e?l? ?[Ee]ste$", "Torre E. %1" }, { "^Torre ([OE]%.) ", "T. %1 " }, { "^West (.+) Tower$", "W. %1", "^East (.+) Tower$", "E. %1" } }
local function Abreviar(n, nivel)
  for i = 1, nivel do
    local x = CORTOS[i]
    for k = 1, #x, 2 do n = n:gsub(x[k], x[k + 1]) end
  end
  return n
end
-- Cuánto hay que abreviar para que quepan todos: el mismo para todos, que si no unos salen enteros y sus vecinos no
local function Nivel(ancho)
  local nivel = 0
  for _, o in ipairs(objetivos) do
    local hueco, antes = ancho - (o.conflicto and 40 or 34), nil
    for i = 0, #CORTOS do
      local m = Abreviar(o.n, i)
      if m ~= antes then
        antes = m
        medida:SetText(m)
        if V.Ancho(medida) <= hueco then nivel = math.max(nivel, i); break end
      end
    end
  end
  return nivel
end
local function TextoDisputa(o)
  local yo = Leer(UnitFactionGroup, "player")
  local quien = o.era and (o.era == yo and ("|cffff6a5e" .. T("os lo quitan", "losing it")) or (C.VERDE .. T("lo tomáis", "taking it"))) or (C.AMARILLO .. T("en disputa", "contested"))
  return (o.t and ("|cffffffff" .. Tiempo(Ahora() - o.t) .. C.FIN .. "  ") or "") .. quien .. C.FIN
end
local function Casilla(i)
  local b = casillas.lista[i]
  if b then return b end
  b = CreateFrame("Button", nil, casillas)
  b.fondo = V.Tinta(b, "BACKGROUND", 1, 1, 1, 0.1)
  b.luz = V.Tinta(b, "HIGHLIGHT", 1, 1, 1, 0.08)
  b.marca = b:CreateTexture(nil, "BORDER"); b.marca:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0); b.marca:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0); b.marca:SetWidth(3)
  b.img = b:CreateTexture(nil, "ARTWORK")
  b.cruz = b:CreateTexture(nil, "OVERLAY")
  b.nombre, b.dato = V.Linea(b), V.Linea(b)
  b.flecha = V.Linea(b, nil, "RIGHT")
  b:SetScript("OnClick", function(self) local d = self.o and Destino(self.o); if d then V.Viajar(d); vista.Refrescar() end end)
  b:SetScript("OnEnter", function(self)
    if not (self.o and GameTooltip) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.o.n, 1, 0.82, 0)
    if self.o.caida then GameTooltip:AddLine(Destruido(self.o), 1, 0.42, 0.37, true) elseif self.o.d then GameTooltip:AddLine(self.o.d, 1, 1, 1, true) end
    if Destino(self.o) then GameTooltip:AddLine(T("Clic: la flecha te lleva.", "Click: the arrow takes you there."), 0.7, 0.7, 0.75, true) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  casillas.lista[i] = b
  return b
end
local function PintarCasillas(c)
  if not casillas then
    casillas = CreateFrame("Frame", nil, c.cuerpo)
    casillas.lista = {}
    medida = V.Linea(casillas); medida:Hide()
    casillas.letreros = {}
    casillas.raya = casillas:CreateTexture(nil, "ARTWORK")
    for k = 1, 2 do casillas.letreros[k] = { icono = casillas:CreateTexture(nil, "ARTWORK"), texto = V.Linea(casillas), raya = casillas:CreateTexture(nil, "ARTWORK") } end
  end
  local yo = Leer(UnitFactionGroup, "player")
  local por = PorLado(c.ancho)
  local mitad = math.floor((c.ancho - CENTRO) / 2)
  local w = math.floor((mitad - (por - 1) * 3) / por)
  local mios, suyos, nadie = Reparto()
  local nivel = Nivel(w)
  local function Poner(i, xCol, y, tam, w)
    local o = objetivos[i]
    local b, col3, ruta = Casilla(i), o.caida and GRIS or ColorDe(o), EnRuta(o)
    b.o = o
    V.Pos(b, casillas, xCol, y, w, tam)
    local lado = o.conflicto and 24 or 18
    V.Pos(b.img, b, 7, (tam - lado) / 2, lado, lado)
    PonerDibujo(b.img, o); PonerCruz(b.cruz, o, b.img)
    b.fondo:SetColorTexture(col3[1], col3[2], col3[3], ruta and 0.42 or o.conflicto and 0.24 or (o.bando and 0.2 or 0.08))
    local lado3 = o.caida == "Alliance" and AZUL or o.caida == "Horde" and ROJO or col3
    b.marca:SetColorTexture(lado3[1], lado3[2], lado3[3], o.caida and 0.5 or 1)
    local x = 7 + lado + 5
    local dw = w - x - (ruta and 18 or 4)
    b.nombre:SetText((o.conflicto and "|cffffffff" or Hex({ 0.45 + col3[1] * 0.55, 0.45 + col3[2] * 0.55, 0.45 + col3[3] * 0.55 })) .. Abreviar(o.n, nivel) .. C.FIN)
    V.Pos(b.nombre, b, x, o.conflicto and 4 or 0, dw, o.conflicto and 14 or tam)
    GL.Mostrar(b.dato, o.conflicto and true or false)
    if o.conflicto then V.Pos(b.dato, b, x, 19, dw, 13); b.dato:SetText(TextoDisputa(o)) end
    b.flecha:SetText(ruta and GL.Icono("→", 240, 235, 255) or "")
    V.Pos(b.flecha, b, w - 20, 0, 16, tam)
    b:Show()
  end
  -- el letrero de cada lado, con el estandarte y el color de su bando
  local y = 0
  local hay = #mios + #suyos > 0
  for k, t in ipairs(casillas.letreros) do
    local alianza = (yo == "Alliance") == (k == 1)
    local x = (k - 1) * (mitad + CENTRO)
    GL.Mostrar(t.texto, hay); GL.Mostrar(t.icono, hay); GL.Mostrar(t.raya, hay)
    if hay then
      local col = alianza and AZUL or ROJO
      t.icono:SetTexture("Interface\\Icons\\" .. (alianza and "INV_BannerPVP_02" or "INV_BannerPVP_01")); t.icono:SetTexCoord(0.07, 0.93, 0.07, 0.93)
      V.Pos(t.icono, casillas, x + 1, 0, 15, 15)
      t.texto:SetText(Hex({ 0.45 + col[1] * 0.55, 0.45 + col[2] * 0.55, 0.45 + col[3] * 0.55 }) .. (k == 1 and T("Vuestros", "Yours") or T("Suyos", "Theirs")) .. C.FIN)
      V.Pos(t.texto, casillas, x + 21, 0, mitad - 22, 15)
      t.raya:SetColorTexture(col[1], col[2], col[3], 0.7)
      V.Pos(t.raya, casillas, x, 17, mitad, 1)
    end
  end
  if hay then y = ALTO_LETRERO end
  local function En2(x0) return function(i, col, yy, tam) Poner(i, x0 + col * (w + 3), yy, tam, w) end end
  y = math.max(Apilar(mios, por, y, En2(0)), Apilar(suyos, por, y, En2(mitad + CENTRO)))
  -- lo que aún no es de nadie, debajo de una raya; si queda uno suelto, a todo lo ancho, que no parezca de un lado
  GL.Mostrar(casillas.raya, hay and #nadie > 0)
  if hay and #nadie > 0 then casillas.raya:SetColorTexture(0.75, 0.75, 0.78, 0.35); V.Pos(casillas.raya, casillas, 0, y + 1, c.ancho, 1); y = y + 5 end
  local van = 0
  y = Apilar(nadie, 2, y, function(i, col, yy, tam)
    van = van + 1
    local sig = objetivos[nadie[van + 1]]
    local solo = col == 0 and (not sig or (sig.conflicto and true or false) ~= (objetivos[i].conflicto and true or false))
    Poner(i, col * (mitad + CENTRO), yy, tam, solo and mitad * 2 + CENTRO or mitad)
  end)
  for i = #objetivos + 1, #casillas.lista do casillas.lista[i]:Hide() end
  c:Marco(casillas, y, 0, c.ancho)
end
local function PintarCampo(c)
  local bien, h, w = pcall(PintarMapa, c.ancho, math.max(110, (c.alto or 0) - 6 - (#objetivos > 0 and AltoCasillas(c.ancho, #objetivos) or 84)))   -- el mapa deja sitio a todos los objetivos; si el dibujo falla, la lista de objetivos sale igual
  if not bien then GL.Fallo("mapa del campo", h); h = nil; if mapa then mapa:Hide() end end
  if h then c:Marco(mapa, h, math.floor((c.ancho - w) / 2), w); c:Hueco(4); Mover()
  else OcultarJugador(); c:Parrafo(C.GRIS .. T("El juego no da el dibujo de este mapa.", "The game does not provide this map.") .. C.FIN) end
  if #objetivos == 0 then
    c:Parrafo(C.GRIS .. (dentro and T("El juego aún no dice dónde están los objetivos.", "The game does not report the objectives yet.")
      or T("Los objetivos y quién los tiene salen al entrar.", "Objectives and who holds them show once you are inside.")) .. C.FIN)
    if not dentro then
      for _, t in ipairs(campo.claves or {}) do c:Parrafo(t) end
      c:Parrafo(C.GRIS .. campo.lados .. "  ·  " .. campo.niveles .. C.FIN)
    end
    return
  end
  PintarCasillas(c)
end
local function Resumen()
  local mio, suyo, disputa, total = 0, 0, 0, 0
  local yo = Leer(UnitFactionGroup, "player")
  for _, o in ipairs(objetivos) do
    if o.conflicto then disputa = disputa + 1 elseif o.bando then if o.bando == yo then mio = mio + 1 else suyo = suyo + 1 end end
  end
  total = mio + suyo + disputa
  if total == 0 then return nil end
  return C.VERDE .. T("Vuestros ", "Yours ") .. mio .. C.FIN .. "  ·  |cffff6a5e" .. T("suyos ", "theirs ") .. suyo .. C.FIN ..
    (disputa > 0 and ("  ·  " .. C.AMARILLO .. T("en disputa ", "contested ") .. disputa .. C.FIN) or "")
end
local function CrearVista()
  local p = CreateFrame("Frame", nil, ven)
  p:SetPoint("TOPLEFT", ven, "TOPLEFT", 7, -ALTO_CAB)
  p:SetPoint("BOTTOMRIGHT", ven, "BOTTOMRIGHT", -7, 16)
  vista = GL.CrearVista103(p, {
    antes = function()
      local bien, err = pcall(LeerObjetivos)
      if not bien then GL.Fallo("objetivos del campo", err) end
      local ok, l = pcall(Misiones)
      misiones = ok and l or {}
      if mapa then mapa:Hide() end
    end,
    arriba = function(v)   -- fuera de un campo se puede mirar cualquiera
      if dentro then return nil end
      local l = {}
      for _, x in ipairs(CAMPOS) do l[#l + 1] = { x.clave, x.corto, Nombre(x) } end
      return l, campo.clave, function(k) for _, x in ipairs(CAMPOS) do if x.clave == k then campo = x end end; v.s.px = {} end
    end,
    ficha = function()
      return { lado = 38, icono = campo.icono or "Interface\\Icons\\INV_BannerPVP_01", titulo = Nombre(campo),
        info = Resumen() or (campo.gana and (C.AMARILLO .. campo.gana .. C.FIN)) or "", ayudaTexto = campo.gana }
    end,
    tabs = function()
      local t = { { "campo", T("Mapa y objetivos", "Map and objectives") }, { "gana", T("Cómo se gana", "How to win") } }
      if not (campo.gana and dentro) then t[2] = nil end   -- desde fuera ya va debajo del mapa
      if #misiones > 0 then t[#t + 1] = { "misiones", T("Misiones ", "Quests ") .. #misiones, T("Las de este campo que llevas en el diario.", "The ones for this battleground in your log.") } end
      return t
    end,
    cuerpo = function(_, c, tab)
      if tab == "misiones" or tab == "gana" then OcultarJugador() end
      if tab == "misiones" then
        for _, q in ipairs(misiones) do
          c:Fila({ nombre = q.n, sello = q.lista and "hecho" or nil, detalle = q.lista and (C.VERDE .. T("Lista para entregar", "Ready to turn in") .. C.FIN) or (C.GRIS .. (q.p[1] or "") .. C.FIN),
            ayudaTitulo = q.n, ayudaTexto = table.concat(q.p, "\n") })
        end
      elseif tab == "gana" then
        c:Parrafo(C.AMARILLO .. campo.gana .. C.FIN)
        for _, t in ipairs(campo.claves) do c:Parrafo(t) end
        c:Parrafo(C.GRIS .. campo.lados .. "  ·  " .. campo.niveles .. C.FIN)
      else PintarCampo(c) end
    end,
    pie = function()
      local grande = ven:GetWidth() >= 500
      return { { grande and T("Reducir", "Reduce") or T("Ampliar", "Enlarge"), function() DB().tamCampo, DB().campoGrande = nil, not grande or nil; GL.RefrescarModoCampo() end,
          T("También puedes arrastrar la esquina de abajo a la derecha.", "You can also drag the bottom right corner.") },
        { dentro and T("Volver a la guía", "Back to the guide") or T("Cerrar", "Close"), function() GL.SalirModoCampo(true) end } }
    end })
  vista.modo = "modo campo de batalla"
  -- fuera de aquí no se mira nada: cuenta el tiempo solo con la ventana abierta y estando dentro
  local t = 0
  p:SetScript("OnUpdate", function(_, s)
    t = t + (Num(s) or 0)
    if t < 1 or not dentro then return end
    t = 0
    if vista.sucio then vista.sucio = nil; vista.Refrescar(); return end
    Mover()
    if casillas and casillas:IsVisible() then
      for _, b in ipairs(casillas.lista) do if b:IsShown() and b.o and b.o.conflicto then b.dato:SetText(TextoDisputa(b.o)) end end
    end
  end)
  for _, ev in ipairs({ "AREA_POIS_UPDATED", "UPDATE_UI_WIDGET", "BATTLEGROUND_POINTS_UPDATE", "QUEST_LOG_UPDATE" }) do GL.EventoOpcional(p, ev) end
  p:SetScript("OnEvent", function() vista.sucio = true end)
end
local function GuardarSitio(f) local p, _, rp, x, y = f:GetPoint(); DB().posCampo = { p, rp, x, y } end
local function Colocar()
  local pos = DB().posCampo
  ven:ClearAllPoints()
  if type(pos) == "table" and type(pos[1]) == "string" and tonumber(pos[3]) and tonumber(pos[4]) then ven:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  elseif GL.frame then   -- en el sitio de la guía, o a su lado (donde quepa) si está abierta: nunca debajo
    if not GL.frame:IsShown() then ven:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", 0, 0)
    else
      local d, w = Num(Leer(GL.frame.GetRight, GL.frame)), Num(Leer(UIParent.GetWidth, UIParent))
      if d and w and d + ven:GetWidth() + 6 > w then ven:SetPoint("TOPRIGHT", GL.frame, "TOPLEFT", -6, 0)
      else ven:SetPoint("TOPLEFT", GL.frame, "TOPRIGHT", 6, 0) end
    end
  else ven:SetPoint("RIGHT", UIParent, "RIGHT", -60, 60) end
end
local function Crear()
  ven = CreateFrame("Frame", "GuiaAventureroModoCampo", UIParent, PLANTILLA)
  ven:SetSize(310, 440)
  ven:SetFrameStrata("MEDIUM")
  if ven.SetToplevel then ven:SetToplevel(true) end   -- como la guía: al pulsarla sube, y este panel quedaba tapado
  ven:SetMovable(true); ven:EnableMouse(true); ven:SetClampedToScreen(true)
  ven:RegisterForDrag("LeftButton")
  ven:SetScript("OnDragStart", function(self) if not DB().bloqueada then self:StartMoving() end end)
  ven:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); GuardarSitio(self) end)
  GL.PorTema(function() GL.Caja(ven, GL.COLOR.fondo, GL.COLOR.borde) end)
  if GL.Sombra then pcall(GL.Sombra, ven) end
  ven.titulo = GL.Texto(ven, "GameFontNormal")
  ven.titulo:SetPoint("TOPLEFT", ven, "TOPLEFT", 9, -9)
  ven.titulo:SetPoint("RIGHT", ven, "RIGHT", -34, 0)
  GL.UnaLinea(ven.titulo)
  ven.salir = GL.CrearBoton(ven, "X", function() GL.SalirModoCampo(true) end, nil, 20, "cerrar")
  ven.salir:SetWidth(22)
  ven.salir:SetPoint("TOPRIGHT", ven, "TOPRIGHT", -5, -5)
  GL.Ayuda(ven.salir, T("Salir del modo campo de batalla", "Leave battleground mode"), T("Vuelve con el botón que queda en pantalla o con /ga campo.", "Return with the button left on screen or /ga campo."))
  CrearVista()
  Colocar()
  if GL.Pegable then pcall(GL.Pegable, ven, GuardarSitio) end
  ven.agarre = GL.Agarre103(ven, { w0 = 290, h0 = 320, w1 = 1000, h1 = 900, alCambiar = function() vista.Refrescar() end,
    alAcabar = function(w, h) DB().tamCampo = { w, h }; GuardarSitio(ven); vista.Refrescar() end })
  ven:Hide()
  if GL.frame and not GL.frame.conCampo103 then
    GL.frame.conCampo103 = true
    local function Sitio() if ven and ven:IsShown() then Colocar(); if ven.Raise then ven:Raise() end end end
    GL.frame:HookScript("OnShow", Sitio); GL.frame:HookScript("OnHide", Sitio)
  end
end
GL.alReiniciar = GL.alReiniciar or {}
table.insert(GL.alReiniciar, function() DB().posCampo, DB().posVolverCampo, DB().tamCampo, DB().campoGrande = nil, nil, nil, nil; if ven then Colocar(); GL.RefrescarModoCampo() end end)

function GL.RefrescarModoCampo()
  if not (ven and campo) then return end
  ven.titulo:SetText(T("Campo de batalla", "Battleground"))
  local tam = DB().tamCampo   -- el que has elegido arrastrando la esquina
  if type(tam) == "table" and tonumber(tam[1]) and tonumber(tam[2]) then
    ven:SetSize(math.max(290, math.min(1000, tam[1])), math.max(320, math.min(900, tam[2])))
    vista.Refrescar()
    return
  end
  local w = DB().campoGrande and 520 or 310
  ven:SetWidth(w)
  local a = Arte(campo.vivo or MapaDe(campo))
  local alto = a and math.floor((w - 24) * a.h / a.w) + 4 or 40
  pcall(LeerObjetivos)
  -- alto según el mapa y todos los objetivos
  ven:SetHeight(ALTO_CAB + 16 + 57 + 28 + 28 + (dentro and 0 or 31) + alto + math.max(84, #objetivos > 0 and AltoCasillas(w - 19, #objetivos) or 0))
  vista.Refrescar()
end

------------------------------------------------------------------------
-- Entrar, salir y volver
------------------------------------------------------------------------
local avisado
local function Avisar()   -- una vez por sesión; el detalle queda en /ga informe
  if not avisado and GL.Mensaje then avisado = true; GL.Mensaje(T("el modo campo de batalla no se ha podido abrir del todo. Escribe /ga informe y pásaselo al autor.", "battleground mode could not open fully. Type /ga informe and send it to the author.")) end
end
local ventanaAntes, descartado = nil, nil   -- descartado = el campo que cerraste a mano estando dentro
local function Abrir(x, vivo)
  if not ven then Crear() end
  local otro = campo ~= x or dentro ~= (vivo ~= nil)
  local estaba = dentro and ven:IsShown()   -- mirarlo desde fuera no cuenta: la guía sigue abierta y hay que guardarla
  campo, dentro = x, vivo ~= nil
  x.vivo = vivo
  if otro then objetivos, desde = {}, {}; vista.s.tab, vista.s.px = "campo", {} end
  if dentro and not estaba then
    ventanaAntes = GL.frame and GL.frame:IsShown() or false
    if ventanaAntes then GL.frame:Hide() end
    if GL.franja and GL.franja:IsShown() then GL.franja:Hide(); ventanaAntes = "franja" end
    local mini = GuiaAventureroCompacto
    if mini and mini:IsShown() then mini:Hide(); ventanaAntes = "compacto" end
  end
  Colocar()
  ven:Show()
  if ven.Raise then ven:Raise() end
  GL.RefrescarModoCampo()
  GL.PintarVolverCampo()
end
function GL.SalirModoCampo(aMano)
  if aMano and dentro then descartado = campo and { n = Nombre(campo) } or nil end
  OcultarJugador()
  if ven then ven:Hide() end
  if not campo then return end
  local estaba = dentro
  campo.vivo = nil
  campo, dentro, objetivos, desde = nil, false, {}, {}
  if estaba then
    local d = GL.DesvioActual and GL.DesvioActual()
    if type(d) == "table" and d.campo103 then GL.SeguirDesvio(nil) end   -- la flecha no se queda apuntando a una base
    if ventanaAntes == "franja" and GL.PonerTamano then pcall(GL.PonerTamano, "franja")
    elseif ventanaAntes == "compacto" then if GuiaAventureroCompacto then GuiaAventureroCompacto:Show() end
    elseif ventanaAntes and GL.frame then GL.frame:Show() end
  end
  ventanaAntes = nil
  GL.PintarVolverCampo()
end

local volver
local function CrearVolver()
  volver = CreateFrame("Button", "GuiaAventureroVolverCampo", UIParent, PLANTILLA)
  volver:SetHeight(26)
  volver:SetFrameStrata("MEDIUM")
  volver:SetMovable(true); volver:SetClampedToScreen(true)
  volver:RegisterForDrag("LeftButton")
  volver:SetScript("OnDragStart", function(self) if not DB().bloqueada then self:StartMoving() end end)
  volver:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); local p, _, rp, x, y = self:GetPoint(); DB().posVolverCampo = { p, rp, x, y } end)
  GL.PorTema(function() GL.Caja(volver, GL.COLOR.fondo, GL.COLOR.acento) end)
  local luz = volver:CreateTexture(nil, "HIGHLIGHT")
  luz:SetAllPoints(); luz:SetColorTexture(1, 1, 1, 0.08)
  local icono = volver:CreateTexture(nil, "ARTWORK")
  icono:SetSize(18, 18); icono:SetPoint("LEFT", volver, "LEFT", 4, 0)
  GL.PonerIcono(icono, "Interface\\Icons\\INV_BannerPVP_01")
  volver.texto = GL.Texto(volver, "GameFontHighlightSmall")
  volver.texto:SetPoint("LEFT", icono, "RIGHT", 6, 0)
  GL.UnaLinea(volver.texto)
  volver.quitar = GL.CrearBoton(volver, "X", function() if descartado then descartado.sinBoton = true end; volver:Hide() end, nil, 18, "cerrar")
  volver.quitar:SetWidth(20)
  volver.quitar:SetPoint("RIGHT", volver, "RIGHT", -3, 0)
  GL.Ayuda(volver.quitar, T("Quitar este botón", "Remove this button"), T("Puedes volver con /ga campo.", "You can return with /ga campo."))
  volver:SetScript("OnClick", function() GL.VolverModoCampo() end)
  GL.Ayuda(volver, T("Volver al modo campo de batalla", "Back to battleground mode"), T("Su mapa y sus objetivos. Arrástralo para moverlo.", "Its map and objectives. Drag to move it."))
  local pos = DB().posVolverCampo
  if type(pos) == "table" and type(pos[1]) == "string" and tonumber(pos[3]) and tonumber(pos[4]) then volver:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  else volver:SetPoint("TOP", UIParent, "TOP", 0, -96) end
end
function GL.PintarVolverCampo()
  local hay = descartado and not descartado.sinBoton and not campo and Activo()
  if hay then
    if not volver then CrearVolver() end
    volver.texto:SetText(T("Modo campo de batalla", "Battleground mode"))
    volver:SetWidth(V.Ancho(volver.texto, 150) + 60)
    volver:Show()
  elseif volver then volver:Hide() end
end

-- ¿Estás en un campo de batalla? Devuelve el campo y su mapa. Uno que la guía no conozca sale con su nombre y lo que dé el juego.
-- Basta una señal: el tipo de instancia, lo que diga C_PvP, o que la zona o el mapa se llamen como uno de los cuatro (fuera de
-- ellos no hay ningún sitio con esos nombres). Una mazmorra, una banda o una arena nunca lo son.
local function EnCampo()
  local ok, tipo = Leer(IsInInstance)
  local n, tipoInfo, _, _, _, _, _, inst = Leer(GetInstanceInfo)
  for _, t in ipairs({ tipo or "", tipoInfo or "" }) do if t == "party" or t == "raid" or t == "arena" or t == "scenario" then return nil end end
  local x = PorNombre(n) or PorNombre(Leer(GetRealZoneText)) or PorNombre(Leer(GetZoneText))
  if not x then
    local id = Num(Leer(C_Map and C_Map.GetBestMapForUnit, "player"))
    local info = id and Leer(C_Map.GetMapInfo, id)
    x = type(info) == "table" and PorNombre(info.name) or nil
  end
  if not x and tipo ~= "pvp" and tipoInfo ~= "pvp" and Leer(C_PvP and C_PvP.IsBattleground) ~= true then
    if ok == nil and tipo == nil then return nil, nil, true end   -- sin respuesta no se decide nada
    return nil
  end
  for _, y in ipairs(CAMPOS) do if not x and y.inst and y.inst == Num(inst) then x = y end end
  n = Texto(n) or Texto(Leer(GetZoneText))
  if not x and not n then return nil, nil, true end
  x = x or { clave = n, nombre = n, es = n, en = n, otro = true }
  if x.otro or PorNombre(n) == x then x.nombre = n end
  -- el mapa en el que estás si es el del campo; dentro de una mina o una cueva, el del campo entero
  local id = Num(Leer(C_Map and C_Map.GetBestMapForUnit, "player"))
  local info = id and Leer(C_Map.GetMapInfo, id)
  if type(info) == "table" and PorNombre(info.name) == x then return x, id end
  return x, not x.otro and MapaDe(x) or id or false
end
local function Mirar()
  local x, id, espera = EnCampo()
  if espera then return end
  if not x then
    descartado = nil
    if dentro then GL.SalirModoCampo() end
    GL.PintarVolverCampo()
    return
  end
  if not Activo() then if dentro then GL.SalirModoCampo() end; GL.PintarVolverCampo(); return end
  if descartado then
    if descartado.n == Nombre(x) then return end
    descartado = nil
  end
  if dentro and campo and campo.clave == x.clave then
    if campo.vivo ~= id then campo.vivo = id; GL.RefrescarModoCampo() end
    return
  end
  if dentro then GL.SalirModoCampo() end
  local bien, err = pcall(Abrir, x, id)
  if not bien then   -- que un fallo no te deje sin panel y sin guía, ni pase callado
    GL.Fallo("modo campo de batalla", err)
    if ventanaAntes and ven and not vista then
      ven:Hide(); ven = nil
      if ventanaAntes ~= "compacto" and GL.frame then GL.frame:Show() elseif GuiaAventureroCompacto then GuiaAventureroCompacto:Show() end
    end
    if not vista then campo, dentro, ventanaAntes, ven = nil, false, nil, nil end
    Avisar()
    if not vista then return end
  end
  if GL.Mensaje then GL.Mensaje(T("modo campo de batalla: ", "battleground mode: ") .. Nombre(x) .. T(". Al salir vuelve la guía.", ". The guide returns when you leave.")) end
end
function GL.VolverModoCampo()
  descartado = nil
  Mirar()
  GL.PintarVolverCampo()
  return dentro
end
-- Desde fuera: mira el campo que pidas; dentro de uno, siempre el tuyo
function GL.AbrirCampo103(clave)
  if GL.VolverModoCampo() then
    -- ya estaba abierto y has vuelto a sacar la guía: se guarda otra vez y el panel queda a la vista
    if GL.frame and GL.frame:IsShown() then
      if not ventanaAntes then ventanaAntes = true end
      GL.frame:Hide()
    end
    Colocar(); ven:Show()
    if ven.Raise then ven:Raise() end
    return true
  end
  if EnCampo() then
    if GL.Mensaje then GL.Mensaje(T("el modo campo de batalla está apagado en Opciones.", "battleground mode is off in Options.")) end
    return false
  end
  local x
  for _, y in ipairs(CAMPOS) do if y.clave == clave then x = y end end
  local bien, err = pcall(Abrir, x or campo or CAMPOS[1], nil)
  if not bien then
    GL.Fallo("modo campo de batalla", err)
    if ven and not vista then ven:Hide(); ven, campo = nil, nil end
    Avisar()
  end
  return bien
end
if GL.AnadirIngles then GL.AnadirIngles({ ["el mapa y los objetivos de cada campo de batalla"] = "the map and objectives of each battleground" }) end
GL.comandos = GL.comandos or {}
GL.comandos["campo"] = function() GL.AbrirCampo103() end
GL.comandos["battleground"] = GL.comandos["campo"]
GL.COMANDOS_SIN_VENTANA = GL.COMANDOS_SIN_VENTANA or {}
GL.COMANDOS_SIN_VENTANA["campo"], GL.COMANDOS_SIN_VENTANA["battleground"] = true, true
GL._modoCampo = { Mirar = Mirar, Vista = function() return vista end, Ventana = function() return ven end, Mapa = function() return mapa end,
  Casillas = function() return casillas and casillas.lista or {} end, Estado = function() return campo, dentro, objetivos end, Bando = Bando }   -- para las pruebas

GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "modoCampo", T("Modo campo de batalla automático", "Automatic battleground mode"),
  T("Al entrar en un campo de batalla, un panel con su mapa, los objetivos y quién tiene cada uno. Al salir vuelve la guía.",
    "When you enter a battleground, a panel with its map, the objectives and who holds each one. The guide returns when you leave."),
  Activo, function(v) DB().modoCampo = v; pcall(Mirar) end, pestana = "general" })

table.insert(GL.alIniciar, function()
  local f = CreateFrame("Frame")
  for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_BATTLEGROUND", "PLAYER_JOINED_PVP_MATCH", "PVP_MATCH_STATE_CHANGED", "PVP_MATCH_ACTIVE" }) do pcall(f.RegisterEvent, f, ev) end
  local function Otra() local bien, err = pcall(Mirar); if not bien then GL.Fallo("modo campo de batalla", err) end end
  f:SetScript("OnEvent", function()
    Otra()
    -- al cargar, el tipo de instancia, el nombre y el mapa pueden llegar un momento después
    if C_Timer and C_Timer.After then for _, s in ipairs({ 2, 6, 15 }) do C_Timer.After(s, Otra) end end
  end)
  pcall(Mirar)
end)
