-- Botin.lua (7.5.16): lista de botín con «Todo el botín» y «Útil para ti». La usan los jefes de Mazmorras,
-- los raros de la Biblioteca y, cuando exista, el mapa de la mazmorra (GL.VerBotin desde el icono del jefe).
-- Útil para ti: lo que puedes llevar según tu ruta (tipos de armadura y armas); «▲ mejor» si puntúa más que lo puesto.
-- Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L

local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local ALTO = 32   -- 9.8.4 (Quini: «los objetos útiles de las mazmorras se cortan»): dos líneas por objeto
local bloques = setmetatable({}, { __mode = "k" })

local function Publico(v)
  if type(issecretvalue) ~= "function" then return true end
  local ok, secreto = pcall(issecretvalue, v)
  return ok and secreto == false
end

local function TextoSeguro(v)
  if Publico(v) and type(v) == "string" and v ~= "" then return v end
end

local function IdValido(v)
  return Publico(v) and type(v) == "number" and v > 0 and v < math.huge and v % 1 == 0
end

-- Una fila sin ID conserva su nombre, pero nunca se convierte en un enlace inventado.
-- Solo se eliminan duplicados exactos: un mismo objeto con otro origen o tasa sigue siendo otra asociación.
function GL.NormalizarBotin977(objetos)
  local out, grupos = {}, {}
  if type(objetos) ~= "table" then return out end
  for _, o in ipairs(objetos) do
    if type(o) == "table" and (IdValido(o.id) or TextoSeguro(o.n)) then
      local fila = {}
      for k,v in pairs(o) do fila[k] = v end
      if not IdValido(fila.id) then fila.id = nil; fila.pendiente977 = true end
      if not Publico(fila.p) or type(fila.p) ~= "number" or not (fila.p >= 0 and fila.p <= 100) then fila.p = nil end
      local clave = fila.id or fila.n
      local grupo = grupos[clave] or {}; grupos[clave] = grupo
      local repetida = false
      for _, anterior in ipairs(grupo) do
        local igual = true
        for k,v in pairs(fila) do if anterior[k] ~= v then igual = false; break end end
        if igual then for k,v in pairs(anterior) do if fila[k] ~= v then igual = false; break end end end
        if igual then repetida = true; break end
      end
      if not repetida then grupo[#grupo+1] = fila; out[#out+1] = fila end
    end
  end
  return out
end

function GL.BotinesDeJefes977(jefes)
  local out = {}
  for _, j in ipairs(jefes or {}) do
    for _, o in ipairs(GL.NormalizarBotin977(j.botin)) do
      o.origenGrupo977 = j.n
      out[#out+1] = o
    end
  end
  return GL.NormalizarBotin977(out)
end

local function TexturaSegura(v)
  if not Publico(v) then return nil end
  if type(v) == "number" and v > 0 and v < math.huge and v % 1 == 0 then return v end
  return TextoSeguro(v)
end

local function ConsultarInfo(f, id)
  if type(f) ~= "function" then return nil end
  local ok, nombre, enlace, calidad, _, _, _, subtipo, _, ranura, icono = pcall(f, id)
  if not ok then return nil end
  nombre = TextoSeguro(nombre)
  if not nombre then return nil end
  if not Publico(calidad) or type(calidad) ~= "number" or calidad < 0 or calidad >= math.huge or calidad % 1 ~= 0 then calidad = nil end
  return { nombre = nombre, enlace = TextoSeguro(enlace), calidad = calidad, subtipo = TextoSeguro(subtipo), ranura = TextoSeguro(ranura), icono = TexturaSegura(icono) }
end

local function Info(id)
  local moderna = C_Item and C_Item.GetItemInfo
  local info = ConsultarInfo(moderna, id)
  if not info and GetItemInfo ~= moderna then info = ConsultarInfo(GetItemInfo, id) end
  return info
end

-- La etiqueta visible puede usar el catálogo; el enlace y tooltip siguen siendo nativos.
local function NombreBotinR11(o, info)
  local nativo = info and TextoSeguro(info.nombre)
  local base = TextoSeguro(o.nombreOriginal977) or TextoSeguro(o.n)
  if GL.ingles == GL.clienteIngles and nativo then return nativo end
  if base then
    local traducido = L(base)
    if not GL.ingles or traducido ~= base then return traducido end
    if nativo and GL.clienteIngles then return nativo end
    if GL.ingles then return (nativo or base) .. " (" .. L"traducción sin confirmar" .. ")" end
    return base
  end
  if nativo then
    return nativo .. (GL.ingles ~= GL.clienteIngles and (" (" .. L"idioma del cliente" .. ")") or "")
  end
  return L"Objeto " .. tostring(o.id or "?")
end
GL.NombreBotinR11 = NombreBotinR11

local function ConsultarIcono(f, id)
  if type(f) ~= "function" then return nil end
  local ok, t = pcall(f, id)
  if ok then return TexturaSegura(t) end
end

local function Icono(id, info)
  if info and info.icono then return info.icono end
  return ConsultarIcono(C_Item and C_Item.GetItemIconByID, id) or ConsultarIcono(GetItemIcon, id) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function ColorCalidad(q)
  return GL.ColorCalidad103(q)   -- 10.2.4: azul y morado más claros, para leerlos sobre fondo oscuro
end

-- útil (lo puedes llevar) y mejor (puntúa más que lo que llevas en esa ranura)
local function EvaluarBotin(id, infoConsultada)
  if not IdValido(id) then return false, false end
  local u = GL.EquipoUtil
  local equipo = GL.EquipoEnUso and GL.EquipoEnUso() or GL.RUTA and GL.RUTA.equipo   -- 10.2.4: el del módulo de equipo que se está pintando
  if not u or not equipo then return false, false, false, false, "perfil" end
  local i = infoConsultada
  if i == nil then i = Info(id) end
  local enlace = i and i.enlace
  if enlace and tonumber(enlace:match("item:(%d+)")) ~= id then return false, false, false, true end
  local info = enlace and u.InfoObjeto(enlace)
  if not info then return false, false, false, true end
  local nivel = type(UnitLevel) == "function" and UnitLevel("player") or nil
  if not IdValido(nivel) then return false, false, false, false, "nivel" end
  local c = u.CompararEquipo(info, equipo, nivel)
  if not c.util then return false, false end
  local firme = not c.aviso and c.dif ~= nil
  return true, firme and c.dif > 0, firme and c.dif < 0, c.aviso == "pendiente", c.aviso, c
end
local function EsUtil(id, infoConsultada)
  local ok, util, mejor, peor, pendiente, aviso, comparado = pcall(EvaluarBotin, id, infoConsultada)
  if not ok then return false, false, false, false, "comparacion" end
  return util, mejor, peor, pendiente, aviso, comparado
end
-- 9.8.4: lo que cambia respecto a lo que llevas (las estadísticas que más pesan para tu clase)
local function Diferencias984(comparado)
  if not (comparado and GL.DiferenciasStats983) then return {} end
  local ok, difs = pcall(GL.DiferenciasStats983, comparado)
  return ok and type(difs) == "table" and difs or {}
end
local function TextoDiferencia984(d, color)
  local n = (GL.FormatoStat983 and GL.FormatoStat983(math.abs(d.delta))) or tostring(math.abs(d.delta))
  local t = (d.delta > 0 and "+" or "-") .. n .. " " .. d.nombre
  if not color then return t end
  return (d.delta > 0 and C.VERDE or "|cffff7070") .. t .. C.FIN
end
local function AvisoBotin(aviso)
  if aviso == "pendiente" then return L"Cargando datos de equipo…" end
  if aviso == "manos" then return L"Necesitas otra combinación de armas" end
  if aviso == "limite" then return L"Límite de equipo único" end
  if aviso == "requisitos" then return L"Requisitos especiales sin confirmar" end
  if aviso == "parcial" then return L"Estadísticas o efectos sin valorar" end
  if aviso == "nivel" then return L"Nivel del personaje sin confirmar" end
  if aviso == "perfil" then return L"Perfil de equipo no disponible" end
  if aviso == "comparacion" then return L"Comparación de equipo no disponible" end
end
GL.AvisoBotin977 = AvisoBotin
GL.BotinUtil = EsUtil

local function CrearFila(b)
  local f = CreateFrame("Button", nil, b)
  f:SetHeight(ALTO)
  local brillo = f:CreateTexture(nil, "HIGHLIGHT")
  brillo:SetAllPoints()
  brillo:SetColorTexture(1, 1, 1, 0.06)
  f.icono = f:CreateTexture(nil, "ARTWORK")
  f.icono:SetWidth(24); f.icono:SetHeight(24)
  f.icono:SetPoint("LEFT", f, "LEFT", 2, 0)
  f.verde = f:CreateTexture(nil, "BACKGROUND")   -- 10.2.4: lo que mejora lo que llevas, con fondo verde y flecha
  f.verde:SetAllPoints()
  f.verde:SetColorTexture(0.2, 0.8, 0.3, 0.10)
  f.sello = f:CreateTexture(nil, "OVERLAY")
  f.sello:SetSize(12, 12)
  f.sello:SetPoint("BOTTOMRIGHT", f.icono, "BOTTOMRIGHT", 3, -2)
  GL.V103.Sello(f.sello, "mejora")
  f.pct = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")
  f.pct:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -2)
  f.pct:SetWidth(40)
  -- 1.ª línea: el nombre; 2.ª: tipo, si mejora y en qué, y de dónde sale. Todo entero al pasar el ratón.
  f.nombre = GL.Texto(f, "GameFontHighlightSmall")
  f.nombre:SetPoint("TOPLEFT", f.icono, "TOPRIGHT", 5, 1)
  f.nombre:SetPoint("RIGHT", f.pct, "LEFT", -4, 0)
  GL.UnaLinea(f.nombre)
  f.detalle = GL.Texto(f, "GameFontHighlightSmall")
  f.detalle:SetPoint("TOPLEFT", f.nombre, "BOTTOMLEFT", 0, -2)
  f.detalle:SetPoint("RIGHT", f, "RIGHT", -2, 0)
  GL.UnaLinea(f.detalle)
  f:SetScript("OnEnter", function(self)
    if not GameTooltip or not self.objeto then return end
    local o = self.objeto
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if self.id then
      if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) else GameTooltip:SetHyperlink("item:" .. self.id) end
    elseif GameTooltip.SetText then GameTooltip:SetText(NombreBotinR11(o)) end
    -- prueba 07: con el comparador puesto, qué cambia ya sale en la ayuda del objeto
    local compara = self.id and type(GuiaAventureroDB) == "table" and GuiaAventureroDB.comparador ~= false
    if not compara and self.difs and #self.difs > 0 then
      local todas = {}
      for _, d in ipairs(self.difs) do todas[#todas + 1] = TextoDiferencia984(d) end
      GameTooltip:AddLine(L"Cambia respecto a lo que llevas: " .. table.concat(todas, ", ") .. ".", 0.6, 1, 0.6, true)
    end
    if o.origenGrupo977 then GameTooltip:AddLine(L(o.origenGrupo977), 1, 1, 1, true) end
    if o.origen977 then GameTooltip:AddLine(L(o.origen977), 1, 1, 1, true) end
    if self.aviso and not compara then GameTooltip:AddLine(AvisoBotin(self.aviso), 1, 0.8, 0, true) end
    if o.mision977 and not self.id then GameTooltip:AddLine(L"Objeto de misión", 1, 1, 1, true) end
    if not self.id then GameTooltip:AddLine(L"Identificador de objeto sin confirmar.", 1, 0.8, 0, true) end
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  f:SetScript("OnClick", function(self)
    if self.enlace and IsShiftKeyDown and IsShiftKeyDown() and ChatEdit_InsertLink then ChatEdit_InsertLink(self.enlace) end
  end)
  return f
end

-- Bloque de botín dentro de otro marco. b:Mostrar(objetos) devuelve su alto.
GL.CrearBloqueBotin = function(padre, ruedaExterna)
  local b = CreateFrame("Frame", nil, padre, PLANTILLA)
  if GL.Caja then GL.Caja(b, { 0, 0, 0, 0.35 }, { 1, 1, 1, 0.08 }) end
  bloques[b] = true
  b.modo, b.filas, b.objetos = "auto", {}, {}   -- "auto": lo útil para ti si hay algo; si no, todo (10.2.4)
  local function Cambiar(modo)
    b.modo = modo
    if b.alCambiar then b.alCambiar() else b:Mostrar(b.objetos) end
  end
  b.todo = GL.CrearBoton(b, L"Todo el botín", function() Cambiar("todo") end, nil, 18)
  b.todo:SetWidth(112)
  b.util = GL.CrearBoton(b, L"Útil para ti", function() Cambiar("util") end, nil, 18)
  b.util:SetWidth(112)
  b.util:SetPoint("TOPLEFT", b, "TOPLEFT", 6, -5)
  b.todo:SetPoint("LEFT", b.util, "RIGHT", 4, 0)
  b.vacio = GL.Texto(b, "GameFontHighlightSmall")
  b.vacio:SetPoint("TOPLEFT", b, "TOPLEFT", 8, -28)
  b.vacio:SetPoint("RIGHT", b, "RIGHT", -6, 0)
  -- 9.4.2: como mucho MAX_FILAS a la vez; el resto con la rueda (el botín de una banda tiene casi 200 objetos)
  b.desde = 0
  if not ruedaExterna then
    b:EnableMouseWheel(true)
    b:SetScript("OnMouseWheel", function(self, delta)
      self.desde = math.max(0, (self.desde or 0) - delta * 3)
      if self.alCambiar then self.alCambiar() else self:Mostrar(self.objetos) end
    end)
  end
  b.Mostrar = function(self, objetos)
    if objetos ~= self.objetos and objetos ~= self.fuenteObjetos then self.desde = 0 end
    if objetos ~= self.objetos then self.fuenteObjetos = objetos end
    self.objetos = GL.NormalizarBotin977(objetos)
    local lista, utiles, pendientes, sinID, sinComparar = {}, 0, 0, 0, 0
    self.equipoPendiente = {}
    for i = 1, #self.objetos do
      local o = self.objetos[i]
      local util, mejor, peor = false, false, false
      local info, aviso, comparado
      if o.id then
        info = Info(o.id) or false
        local pendiente
        util, mejor, peor, pendiente, aviso, comparado = EsUtil(o.id, info)
        if comparado and comparado.pendientes then
          for id in pairs(comparado.pendientes) do self.equipoPendiente[id] = true end
        end
        if pendiente or not info or not info.enlace then pendientes = pendientes + 1 end
        if aviso and not util then sinComparar = sinComparar + 1 end
      end
      if not o.id then sinID = sinID + 1 end
      if o.mision977 then mejor, peor, comparado = false, false, nil end
      if util then utiles = utiles + 1 end
      do table.insert(lista, { util = util, n = i, o = o, mejor = mejor, peor = peor, info = info, aviso = aviso, comparado = comparado }) end
    end
    local soloUtil = self.modo == "util" or (self.modo == "auto" and utiles > 0)
    if soloUtil then   -- primero lo que mejora
      local t = {}
      for _, e in ipairs(lista) do if e.util then t[#t + 1] = e end end
      table.sort(t, function(a, b) if a.mejor ~= b.mejor then return a.mejor == true end return a.n < b.n end)
      lista = t
    end
    self.todo.texto:SetText(L"Todo el botín (" .. #self.objetos .. ")")
    self.util.texto:SetText(L"Útil para ti (" .. utiles .. ")")
    self.todo:SetActivo(not soloUtil); self.util:SetActivo(soloUtil)
    for i = 1, #self.filas do self.filas[i]:Hide() end
    local y = -27
    -- Ficha C desplaza un jefe completo en el visor exterior, sin una segunda rueda.
    local MAX_FILAS = ruedaExterna and #lista or 16
    self.desde = math.max(0, math.min(self.desde or 0, #lista - MAX_FILAS))
    local completa = lista
    lista = {}
    for i = self.desde + 1, math.min(#completa, self.desde + MAX_FILAS) do table.insert(lista, completa[i]) end
    for i = 1, #lista do
      local f = self.filas[i]
      if not f then f = CrearFila(self); self.filas[i] = f end
      local o = lista[i].o
      local info = lista[i].info
      f.id, f.enlace, f.objeto, f.aviso = o.id, info and info.enlace, o, lista[i].aviso
      f.icono:SetTexture(o.id and Icono(o.id, info) or "Interface\\Icons\\INV_Misc_QuestionMark")
      local tipo = info and ((info.ranura and info.ranura ~= "" and _G[info.ranura]) or info.subtipo) or nil
      local e = lista[i]
      GL.Mostrar(f.verde, e.mejor and true or false); GL.Mostrar(f.sello, e.mejor and true or false)
      f.nombre:SetText((info and (ColorCalidad(info.calidad) .. NombreBotinR11(o, info) .. C.FIN) or (o.n and ("|cffffffff" .. NombreBotinR11(o) .. C.FIN)) or (C.GRIS .. L"Objeto " .. tostring(o.id or "?") .. C.FIN)) ..
        (o.pendiente977 and (C.AMARILLO .. " [?]" .. C.FIN) or ""))
      -- 2.ª línea: lo importante primero (mejora y en qué), luego tipo y origen
      local partes = {}
      f.difs = e.comparado and e.comparado.dif and Diferencias984(e.comparado) or nil
      local provisional = e.comparado and GL.EquipoUtil.TextoProvisional(e.comparado)
      if e.mejor then
        partes[#partes + 1] = C.VERDE .. (L"  ▲ mejor"):gsub("^%s+", "") .. C.FIN
      elseif e.peor then
        partes[#partes + 1] = "|cfff05050" .. (L"  ▼ peor"):gsub("^%s+", "") .. C.FIN
      elseif provisional then
        partes[#partes + 1] = (e.aviso and C.AMARILLO or C.GRIS) .. provisional .. C.FIN
      end
      if f.difs then   -- con aviso también: las estadísticas son las del objeto
        local d = {}
        for k = 1, math.min(2, #f.difs) do d[#d + 1] = TextoDiferencia984(f.difs[k], not e.aviso) end
        if #d > 0 then partes[#partes + 1] = table.concat(d, C.GRIS .. ", " .. C.FIN) end
      end
      if type(tipo) == "string" and tipo ~= "" then partes[#partes + 1] = C.GRIS .. tipo .. C.FIN end
      if e.aviso and not provisional then partes[#partes + 1] = C.AMARILLO .. AvisoBotin(e.aviso) .. C.FIN end   -- con «posible mejora», el porqué al pasar el ratón
      if o.mision977 then partes[#partes + 1] = C.GRIS .. L"Objeto de misión" .. C.FIN end
      if o.origenGrupo977 then partes[#partes + 1] = C.GRIS .. L(o.origenGrupo977) .. C.FIN end
      if o.origen977 then partes[#partes + 1] = C.GRIS .. L(o.origen977) .. C.FIN end
      f.detalle:SetText(table.concat(partes, C.GRIS .. " · " .. C.FIN))
      f.pct:SetText(C.GRIS .. (o.p and (o.p .. " %") or "") .. C.FIN)
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", self, "TOPLEFT", 4, y)
      f:SetPoint("TOPRIGHT", self, "TOPRIGHT", -4, y)
      f:Show()
      y = y - ALTO
    end
    local txt = ""
    if #self.objetos == 0 then txt = C.GRIS .. L"No se conoce botín propio confirmado. El contenido de Forever pendiente de verificar se incorporará en próximas versiones." .. C.FIN
    elseif #lista == 0 and pendientes == 0 and sinID == 0 then txt = C.GRIS .. L"Nada útil para tu clase." .. C.FIN
    elseif #completa > MAX_FILAS then
      txt = C.GRIS .. (self.desde + 1) .. "-" .. (self.desde + #lista) .. L" de " .. #completa .. C.FIN
    end
    if pendientes > 0 then
      txt = txt .. (txt ~= "" and " — " or "") .. C.GRIS .. L"Datos de botín pendientes de cargar." .. C.FIN
    end
    if sinComparar > 0 then
      txt = txt .. (txt ~= "" and " — " or "") .. C.GRIS .. L"Comparación de equipo no disponible" .. C.FIN
    end
    if sinID > 0 then
      txt = txt .. (txt ~= "" and " — " or "") .. C.GRIS .. L"Identificador de objeto sin confirmar." .. C.FIN
    end
    self.vacio:ClearAllPoints()   -- 9.4.2: debajo de las filas (con la rueda, aquí va «1-22 de 192»)
    self.vacio:SetPoint("TOPLEFT", self, "TOPLEFT", 8, y - 1)
    self.vacio:SetPoint("RIGHT", self, "RIGHT", -6, 0)
    self.vacio:SetText(txt)
    if txt ~= "" then y = y - (ruedaExterna and math.max(16, self.vacio:GetStringHeight() + 2) or 16) end
    local alto = -y + 6
    self:SetHeight(alto)
    return alto
  end
  return b
end

-- Ventana suelta (raros de la Biblioteca y, más adelante, el icono del jefe en el mapa de la mazmorra)
local ven = nil
GL.VerBotin = function(titulo, objetos)
  if not ven then
    ven = CreateFrame("Frame", "GuiaAventureroBotin", UIParent, PLANTILLA)
    ven:SetWidth(300); ven:SetHeight(120)
    ven:SetFrameStrata("DIALOG")
    ven:SetMovable(true); ven:EnableMouse(true)
    if ven.SetClampedToScreen then ven:SetClampedToScreen(true) end   -- 9.4
    ven:RegisterForDrag("LeftButton")
    ven:SetScript("OnDragStart", function(self) self:StartMoving() end)
    ven:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    if UISpecialFrames then GL.RegistrarCierreEscapeR13("GuiaAventureroBotin") end   -- 9.7.6: Esc la cierra
    GL.PorTema(function() GL.Caja(ven, GL.COLOR.fondo, GL.COLOR.borde) end)
    if GL.Acento then GL.Acento(ven, 2) end
    ven.titulo = GL.Texto(ven, "GameFontNormal")
    ven.titulo:SetPoint("TOPLEFT", ven, "TOPLEFT", 10, -9)
    GL.Cabecera103(ven, { icono = "Interface\\Icons\\INV_Misc_Bag_10", titulo = ven.titulo, alto = 30, margen = 26 })
    ven.cerrar = GL.CrearBoton(ven, "x", function() ven:Hide() end, nil, 18, "cerrar")
    ven.cerrar:SetWidth(18)
    ven.cerrar:SetPoint("TOPRIGHT", ven, "TOPRIGHT", -4, -4)
    ven.bloque = GL.CrearBloqueBotin(ven)
    ven.bloque:SetPoint("TOPLEFT", ven, "TOPLEFT", 8, -34)
    ven.bloque:SetPoint("TOPRIGHT", ven, "TOPRIGHT", -8, -34)
    ven.bloque.alCambiar = function() ven:SetHeight(42 + ven.bloque:Mostrar(ven.bloque.objetos)) end
  end
  ven.titulo:SetText(titulo or L"Botín")
  ven:ClearAllPoints()
  local grande = GL._mapaMazmorra and GL._mapaMazmorra()   -- 9.4: con el mapa grande abierto, a su derecha
  if grande and grande.grande and grande:IsShown() then ven:SetPoint("TOPLEFT", grande, "TOPRIGHT", 8, 0)
  elseif GL.frame and GL.frame:IsShown() then ven:SetPoint("TOPLEFT", GL.frame, "TOPRIGHT", 8, -60)
  else ven:SetPoint("CENTER", UIParent, "CENTER", 0, 60) end
  ven:SetHeight(42 + ven.bloque:Mostrar(objetos))
  ven:Show()
  return ven
end

-- 9.4.2: el juego carga los objetos poco a poco; cuando llegan, la ventana se vuelve a pintar con sus nombres
local evBotin = CreateFrame("Frame")
local pendienteBotin = false
local bloquesPendientes = {}
if GL.Evento then GL.Evento(evBotin, "GET_ITEM_INFO_RECEIVED") else pcall(evBotin.RegisterEvent, evBotin, "GET_ITEM_INFO_RECEIVED") end
for _, evento in ipairs({"PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP", "SPELLS_CHANGED", "PLAYER_TALENT_UPDATE", "UPDATE_FACTION", "SKILL_LINES_CHANGED"}) do
  if GL.Evento then GL.Evento(evBotin, evento) else pcall(evBotin.RegisterEvent, evBotin, evento) end
end
local function AlCambiarBotin(_, evento, id, exito)
  if evento ~= "GET_ITEM_INFO_RECEIVED" then id, exito = nil, nil end
  -- Un evento de otro objeto no necesita repintar los paneles de botín.
  if not Publico(id) then id = nil end
  if not Publico(exito) then exito = nil end
  if exito == false then return end
  local filtrar = type(id) == "number" and id > 0 and id < math.huge and id % 1 == 0
  local visible = false
  for b in pairs(bloques) do
    if b:IsVisible() then
      local afectado = not filtrar or (b.equipoPendiente and b.equipoPendiente[id])
      if filtrar and not afectado then
        for _, o in ipairs(b.objetos or {}) do
          if o.id == id then afectado = true; break end
        end
      end
      if afectado then bloquesPendientes[b] = true; visible = true end
    end
  end
  if not visible or pendienteBotin then return end
  pendienteBotin = true
  local function Pintar()
    pendienteBotin = false
    local afectados = bloquesPendientes
    bloquesPendientes = {}
    for b in pairs(afectados) do
      if b:IsVisible() then
        if b.alCambiar then pcall(b.alCambiar) else pcall(b.Mostrar, b, b.objetos) end
      end
    end
  end
  if C_Timer and type(C_Timer.After) == "function" then
    if pcall(C_Timer.After, 0.5, Pintar) then return end
  end
  Pintar()
end
evBotin:SetScript("OnEvent", AlCambiarBotin)
function GL.ActualizarBotinEquipo()
  AlCambiarBotin(nil, "ESPECIALIZACION")
end
