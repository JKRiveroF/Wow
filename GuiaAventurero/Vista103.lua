-- Vista103.lua (10.2.4): las piezas comunes de todas las pestañas, sacadas de la ficha de Mazmorras y bandas.
--  · GL.CrearCuerpo103(padre): zona que se baja con la rueda, con filas, grupos, párrafos, botones y cuadrículas.
--  · GL.CrearVista103(padre, def): ficha fija arriba, pestañas debajo y el cuerpo.
--  · GL.PonerVista103(modo, def): la vista nueva de una sección. El panel de siempre no se borra: se puede enseñar en
--    una de sus pestañas (def.antiguo) y vuelve solo si la vista nueva falla.
-- Todos los colores salen del tema elegido (GL.COLOR). Sin sondeos: solo repinta con el refresco de la ventana y con
-- los eventos que pida cada vista, agrupados. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local C = GL.colores
local COLOR = GL.COLOR
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local BLANCO8 = "Interface\\Buttons\\WHITE8X8"
local V = {}
GL.V103 = V

-- Nombre de la sección en la cabecera (10.2.4). Con la barra de XP puesta va debajo, en pequeño.
local NOMBRES = {
  guia = { "Guía", "Guide" }, personaje = { "Personaje", "Character" }, oficios = { "Profesiones", "Professions" },
  exploracion = { "Exploración", "Exploration" }, mazmorras = { "Mazmorras y bandas", "Dungeons and raids", "Mazmorras", "Dungeons" },
  reputacion = { "Reputación", "Reputation" }, biblioteca = { "Biblioteca", "Library" }, cuenta = { "Cuenta", "Account" },
  coleccion = { "Colección", "Collection" }, mascotas = { "Mascotas", "Pets" }, oro = { "Oro", "Gold" },
  grupo = { "Grupo", "Group" }, buscar = { "Buscar", "Search" }, opciones = { "Opciones", "Options" },
  estadisticas = { "Estadísticas", "Statistics" },
  equipojce = { "Equipo JcE", "PvE Gear" }, equipojcj = { "Equipo JcJ", "PvP Gear" },
}
function GL.PintarSeccion103(modo, grupo)
  local ui = GL.ui
  local t = ui and ui.seccion
  if not t or not GL.frame then return end
  local n = NOMBRES[grupo] or NOMBRES[modo] or ((modo == "automatismos" or modo == "novedades") and NOMBRES.opciones) or NOMBRES.personaje
  local xp = _G.GuiaAventureroBarraXP
  local conXP = xp and xp:IsShown()
  t:ClearAllPoints()
  local x = GL.PintarAtras103 and GL.PintarAtras103(conXP and true or false) or 0
  t:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", GL.IZQ + x, conXP and -26 or -13)
  t:SetPoint("RIGHT", GL.frame, "RIGHT", conXP and -200 or -66, 0)
  t:SetText(n and (GL.colores.AMARILLO .. (x > 0 and conXP and n[3] and (GL.ingles and n[4] or n[3]) or GL.ingles and n[2] or n[1]) .. GL.colores.FIN) or "")
  if GL.AjustarPieXP103 then GL.AjustarPieXP103() end
end

local function T(es, en) return GL.ingles and en or es end
V.T = T
local PERSONAJE = { talentos = { "Talentos", "Talents" }, hechizos = { "Hechizos", "Spells" }, clase = { "Clase", "Class" },
  automatismos = { "Automatismos", "Automation" }, novedades = { "Novedades", "What's new" } }
function GL.NombreSeccion103(modo) local n = NOMBRES[modo] or PERSONAJE[modo]; return n and T(n[1], n[2]) or tostring(modo) end

------------------------------------------------------------------------
-- Colores del tema
------------------------------------------------------------------------
local function Aclarar(c, f) return 1 - (1 - c) * f end
-- Fondo de la fila elegida, marca de su izquierda y barra de desplazamiento
function GL.TonoElegido103()
  local a = COLOR.acento
  local luz = 0.3 * a[1] + 0.59 * a[2] + 0.11 * a[3]
  return a[1] * 0.82, a[2] * 0.74, a[3] * 0.64, luz > 0.55 and 0.36 or 0.55
end
function GL.TonoMarca103()
  local a = COLOR.acento
  return Aclarar(a[1], 0.55), Aclarar(a[2], 0.55), Aclarar(a[3], 0.55), 1
end
function GL.TonoTexto103()   -- el acento, aclarado para leerlo sobre fondo oscuro
  local r, g, b = GL.TonoMarca103()
  return string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

-- Calidad de los objetos: el azul y el morado del juego se leen mal en letra pequeña sobre fondo oscuro.
local CALIDAD = { [0] = "|cff9d9d9d", [1] = "|cffffffff", [2] = "|cff1eff00", [3] = "|cff4aa3ff", [4] = "|cffc27bff", [5] = "|cffff8000" }
local CALIDAD_RGB = { [0] = { 0.62, 0.62, 0.62 }, { 0.85, 0.85, 0.88 }, { 0.12, 1, 0 }, { 0.29, 0.64, 1 }, { 0.76, 0.48, 1 }, { 1, 0.50, 0 } }
function GL.ColorCalidad103(q) return CALIDAD[q] or CALIDAD[1] end
function GL.RGBCalidad103(q) return CALIDAD_RGB[q] or CALIDAD_RGB[1] end
function GL.AclararCalidad103(texto)
  if type(texto) ~= "string" or (issecretvalue and issecretvalue(texto)) then return texto end
  return (texto:gsub("|c[fF][fF]0070[dD][dD]", CALIDAD[3]):gsub("|c[fF][fF][aA]335[eE][eE]", CALIDAD[4]))
end

-- Nivel de una zona, misión o enemigo frente al tuyo: gris, verde, amarillo o rojo.
function GL.ColorNivel103(minimo, maximo, nivel)
  nivel = nivel or (GL.NivelJugadorR14 and GL.NivelJugadorR14()) or (UnitLevel and UnitLevel("player"))
  if type(nivel) ~= "number" or type(minimo) ~= "number" then return C.AMARILLO end
  maximo = type(maximo) == "number" and maximo or minimo
  if nivel < minimo - 4 then return "|cffff5b4d" end
  if nivel < minimo then return "|cffff9a3c" end
  if nivel <= maximo then return "|cffffd100" end
  if nivel <= maximo + 5 then return "|cff40d959" end
  return "|cff8a8d99"
end

------------------------------------------------------------------------
-- Piezas pequeñas
------------------------------------------------------------------------
local function Pos(f, padre, x, y, w, h)
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", padre, "TOPLEFT", x, -y)
  if w then f:SetSize(math.max(1, w), math.max(1, h)) end
end
local function Tinta(f, capa, ...)
  local t = f:CreateTexture(nil, capa)
  t:SetAllPoints()
  t:SetColorTexture(...)
  return t
end
local function Linea(f, fuente, alineacion)
  local t = GL.Texto(f, fuente, alineacion)
  GL.UnaLinea(t)
  t:SetJustifyV("MIDDLE")
  return t
end
-- Ancho real de un texto: GetStringWidth puede dar el ancho ya recortado
local function Ancho(t, si)
  local fn = t.GetUnboundedStringWidth or t.GetStringWidth
  return math.ceil((fn and tonumber(fn(t))) or si or 0)
end
V.Ancho = Ancho
-- Deja el texto en una línea o, si no cabe, en dos (o en las que diga max). Lo que ni en dos cabe se corta al final de una frase
-- (el texto entero sigue en la ayuda). Devuelve cuántas líneas ocupa.
local function DosLineas(t, texto, ancho, max)
  max = max or 2
  if t.dos103 then t:SetWordWrap(false); if t.SetMaxLines then t:SetMaxLines(1) end; t.dos103 = nil end
  t:SetText(texto)
  if ancho < 40 or Ancho(t) <= ancho or not t.SetWordWrap then return 1 end
  local tope = ancho * (max - 0.2)   -- al partir por palabras siempre se pierde algo
  if Ancho(t) > tope then
    local corte, desde = nil, 1
    while true do
      local p = texto:find("[%.;] ", desde)
      if not p then break end
      t:SetText(texto:sub(1, p - 1) .. "." .. C.FIN)
      if Ancho(t) > tope then break end
      corte, desde = p, p + 1
    end
    texto = corte and (texto:sub(1, corte - 1) .. "." .. C.FIN) or texto
    t:SetText(texto)
    if Ancho(t) <= ancho then return 1 end
  end
  local n = 2
  while n < max and Ancho(t) > ancho * (n - 0.2) do n = n + 1 end
  t:SetWordWrap(true); if t.SetMaxLines then t:SetMaxLines(n) end
  t.dos103 = true
  return n
end
local function Boton(f, fn, estilo)
  local b = GL.CrearBoton(f, "", fn, nil, 22, estilo)
  b.texto:SetJustifyH("CENTER")
  GL.Ayuda(b)
  return b
end
local function Habilitar(b, si)
  if si then b:Enable(); b:SetAlpha(1) else b:Disable(); b:SetAlpha(0.5) end
end
local function Icono(tex, ruta, gris)
  if GL.PonerIcono then GL.PonerIcono(tex, ruta) else tex:SetTexture(ruta); tex:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
  if tex.SetDesaturated then tex:SetDesaturated(gris and true or false) end
end
-- Marca pequeña en la esquina de un icono: «hecho» o la flecha verde de mejora
function V.Sello(t, cual)
  if cual == "hecho" then t:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready"); t:SetVertexColor(1, 1, 1)
  else t:SetTexture("Interface\\AddOns\\GuiaAventurero\\Iconos\\arriba"); t:SetVertexColor(0.25, 0.95, 0.35) end
end
-- El dibujo de lo que toca hacer: coger (!), hacer (espada), entregar (?), ir (mapa) o lo que viene luego (reloj)
local TIPOS = { A = "Interface\\GossipFrame\\AvailableQuestIcon", T = "Interface\\GossipFrame\\ActiveQuestIcon", C = "Interface\\Icons\\INV_Sword_04", LUEGO = "Interface\\Icons\\INV_Misc_PocketWatch_01",
  IR = "Interface\\Icons\\INV_Misc_Map_01" }
function GL.PonerTipo103(t, tipo)
  tipo = TIPOS[tipo] and tipo or "IR"
  if tipo == "A" or tipo == "T" then t:SetTexture(TIPOS[tipo]); t:SetTexCoord(0, 1, 0, 1); if t.SetDesaturated then t:SetDesaturated(false) end
  else Icono(t, TIPOS[tipo], tipo == "LUEGO") end
end
local function Limpio(t) return (tostring(t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
V.Pos, V.Tinta, V.Linea, V.Boton, V.Habilitar, V.Icono, V.Limpio = Pos, Tinta, Linea, Boton, Habilitar, Icono, Limpio

-- Las listas de jefes traen también el botín que no es de un jefe: no se cuenta como tal
function GL.EsJefe103(j)
  local n = tostring(j.nombreOriginal977 or j.n or "")
  return not (j.comun977 or n:find("otín sin jefe") or n:find("^Bichos"))
end
-- Jefes raros: no salen siempre. Van con su etiqueta junto al nombre, en todas las listas. Los demás ya lo dicen en su nombre
-- («(raro)»). Fuentes: guías de Forever de Warcraft Tavern y Method, Warcraft Wiki, ForeverDB.net y Dungeon Codex.
local RAROS = {}
for npc in ("4842 6488 6489 6490 7354 10082 12237 11467 10809 264172 264177 260468 261993"):gmatch("%d+") do RAROS[tonumber(npc)] = true end
local RAROS_SIN_PNJ = { ["Kroog"] = true }
function GL.EsRaro103(j)
  if type(j) ~= "table" then return false end
  local n = tostring(j.nombreOriginal977 or j.n or "")
  return RAROS[tonumber(j.npc) or 0] == true or RAROS_SIN_PNJ[n] == true or n:find("(raro", 1, true) ~= nil
end
local COLOR_RARO = "|cff9fd0ff"
-- El nombre que se ve: con su ala si conAla, sin el «(raro)» de los datos. Solo para enseñar:
-- la identidad del jefe sigue siendo j.n. Devuelve también la etiqueta, aparte, para poder pintar el nombre de otro color.
function GL.NombreJefeVista103(j, conAla)
  local n = GL.NombreJefeGuiaR11 and GL.NombreJefeGuiaR11(j) or j.n or "?"
  if not conAla then n = n:gsub("^[^:]+: ", "") end
  n = n:gsub("%s*%(rar[oe][^)]*%)", "")
  if not GL.EsRaro103(j) then return n end
  return n, "  " .. COLOR_RARO .. (GL.Icono and GL.Icono("★", 159, 208, 255) or "") .. " " .. (GL.ingles and "Rare" or "Raro") .. "|r"
end
function GL.AyudaRaro103(j) return GL.EsRaro103(j) and ((GL.ingles and "Rare: it is not always there." or "Raro: no está siempre.") .. "\n") or "" end

function GL.NumJefes103(lista)
  local n = 0
  for _, j in ipairs(lista or {}) do if GL.EsJefe103(j) then n = n + 1 end end
  return n
end

-- Icono y calidad de un objeto según el juego (nil si aún no los da)
function V.IconoObjeto(id)
  if not id then return nil end
  for _, f in ipairs({ C_Item and C_Item.GetItemIconByID or false, GetItemIcon or false }) do
    if f then
      local ok, t = pcall(f, id)
      if ok and t and not (issecretvalue and issecretvalue(t)) then return t end
    end
  end
end
function V.IconoHechizo(sp)
  local f = C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
  if not (f and sp) then return nil end
  local ok, t = pcall(f, sp)
  if ok and t and not (issecretvalue and issecretvalue(t)) then return t end
end
function V.CalidadObjeto(id)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if not (f and id) then return nil end
  local ok, _, _, q = pcall(f, id)
  if ok and type(q) == "number" and not (issecretvalue and issecretvalue(q)) then return q end
end

local function EnRuta(d)
  local a = d and GL.DesvioActual and GL.DesvioActual()
  if not a then return false end
  return a == d or (a.m == d.m and a.x == d.x and a.y == d.y and a.n == d.n)
end
V.EnRuta = EnRuta
local function Valido(d) return d and (not GL.CoordenadasDestinoR10 or GL.CoordenadasDestinoR10(d)) and true or false end
V.Valido = Valido
-- Pone la flecha en un destino; si ya estaba en él, vuelve al paso.
function V.Viajar(d)
  if not (Valido(d) and GL.SeguirDesvio) then return end
  if EnRuta(d) then GL.SeguirDesvio(nil) else GL.SeguirDesvio(d) end
end

-- Ayuda de una fila: la del objeto del juego si lo hay; si no, su título y su texto.
local function EntrarFila(self)
  if self.def and self.def.alEntrar then self.def.alEntrar(self.def) end
  if not GameTooltip then return end
  if self.def and self.def.ayuda then self.def.ayuda(self, self.def); return end   -- la fila trae su propia ayuda
  if self.objeto then
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local ok = pcall(function()
      if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.objeto) else GameTooltip:SetHyperlink("item:" .. self.objeto) end
    end)
    if ok then
      if self.ayudaTexto then GameTooltip:AddLine(self.ayudaTexto, 1, 1, 1, true) end
      GameTooltip:Show()
      return
    end
  end
  if self.hechizo and GameTooltip.SetSpellByID then
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if pcall(GameTooltip.SetSpellByID, GameTooltip, self.hechizo) then
      if self.ayudaTexto then GameTooltip:AddLine(self.ayudaTexto, 1, 1, 1, true) end
      GameTooltip:Show()
      return
    end
  end
  if not self.ayudaTitulo then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(self.ayudaTitulo, 1, 0.82, 0)
  if self.ayudaTexto and self.ayudaTexto ~= "" then GameTooltip:AddLine(self.ayudaTexto, 1, 1, 1, true) end
  GameTooltip:Show()
end
local function SalirFila(self)
  if self.def and self.def.alSalir then self.def.alSalir(self.def) end
  if GameTooltip then GameTooltip:Hide() end
end
-- Estado de una misión de mazmorra (GL.OrdenVisita1022) en una palabra, con su color
local ESTADO = { diario = { "En diario", "In log" }, coger = { "Por coger", "Not taken" }, hecha = { "Hecha", "Done" },
  repetible = { "Repetible", "Repeatable" }, previa = { "Pide otra antes", "Needs another" }, nivel = { "Pide nivel", "Needs level" },
  otra = { "Incompatible", "Incompatible" }, clase = { "Otra clase", "Other class" } }
function GL.EstadoMision103(x)
  local e = x.q and x.q.q and ESTADO[x.estado]
  if not e then return C.GRIS .. T("Sin ID", "No ID") .. C.FIN end
  local color = x.estado == "hecha" and C.VERDE or x.estado == "diario" and C.AMARILLO or x.estado == "coger" and "|cffffffff" or C.GRIS
  return color .. T(e[1], e[2]) .. C.FIN
end
-- Su dibujo, el mismo que pone el juego: «!» por coger, «?» en tu diario, visto si está hecha y cruz si no es para ti. Devuelve también si va en gris
GL.TODA103 = { 0, 1, 0, 1 }
GL.CALAVERA103 = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"
function GL.IconoMision103(estado)
  if estado == "hecha" then return "Interface\\RaidFrame\\ReadyCheck-Ready", false end
  if estado == "clase" or estado == "otra" then return "Interface\\RaidFrame\\ReadyCheck-NotReady", false end
  if estado == "diario" then return "Interface\\GossipFrame\\ActiveQuestIcon", false end
  return "Interface\\GossipFrame\\AvailableQuestIcon", estado ~= "coger"
end
-- «4/7» con color: verde si están todas. Solo cuenta las que puede hacer tu clase. nil si no hay ninguna.
function GL.HechasDe103(misiones)
  if not GL.CuentaMisiones1022 then return nil end
  local r = GL.CuentaMisiones1022(misiones)
  if r.total == 0 then return nil end
  return r.hecha, r.total, (r.hecha >= r.total and C.VERDE or r.hecha > 0 and C.AMARILLO or "|cffd0d2dc") .. r.hecha .. "/" .. r.total .. C.FIN, r
end

------------------------------------------------------------------------
-- Barra fina de desplazamiento para las listas que ya van por filas (desde / caben / total)
------------------------------------------------------------------------
function GL.BarraFina103(padre, ancla)
  local b = padre:CreateTexture(nil, "OVERLAY")
  b:SetWidth(3)
  b:Hide()
  -- arriba y alto: el hueco de la lista medido desde arriba del ancla
  function b:Poner(desde, caben, total, arriba, alto)
    if not (total and caben and total > caben and alto and alto > 20) then self:Hide(); return end
    local r, g, a = GL.TonoMarca103()
    self:SetColorTexture(r, g, a, 0.85)
    local tam = math.max(16, math.floor(alto * caben / total))
    self:ClearAllPoints()
    self:SetPoint("TOPRIGHT", ancla or padre, "TOPRIGHT", 0, -(arriba + (alto - tam) * math.min(1, desde / math.max(1, total - caben))))
    self:SetSize(3, tam)
    self:Show()
  end
  return b
end

-- El dibujo de las cabeceras que no traen el suyo, para reconocer cada parte de un vistazo
local ICONOS_GRUPO = {}
for es, x in pairs({
  ["Jefes"] = { "Bosses", "INV_Misc_Head_Dragon_01" },
  ["Para saber más"] = { "Learn more", "INV_Misc_Book_09" },
  ["Conviene llevar"] = { "Worth bringing", "INV_Potion_54" },
  ["¿Qué me conviene ahora?"] = { "What should I do now?", "INV_Misc_Map_01" },
  ["Día a día"] = { "Day by day", "INV_Misc_PocketWatch_01" },
  ["Por personaje"] = { "By character", "INV_Misc_GroupLooking" },
  ["Oro de toda la cuenta"] = { "Gold on the whole account", "INV_Misc_Coin_02" },
  ["Por dónde va cada uno"] = { "Where everyone is", "INV_Misc_Map_01" },
  ["Misiones que compartís"] = { "Quests you share", "INV_Misc_Note_01" },
  ["Puedes compartir"] = { "You can share", "INV_Letter_15" },
  ["Qué puedes buscar"] = { "What you can search", "INV_Misc_Spyglass_03" },
  ["Lo que llevas"] = { "What you wear", "INV_Chest_Chain" },
  ["Filtros"] = { "Filters", "INV_Misc_Spyglass_03" },
  ["Armadura"] = { "Armor", "INV_Chest_Chain" },
  ["Joyas"] = { "Jewelry", "INV_Jewelry_Ring_03" },
  ["Armas"] = { "Weapons", "INV_Sword_27" },
  ["Cómo llegar"] = { "How to get there", "Ability_Rogue_Sprint" },
  ["Además"] = { "Also", "INV_Misc_Note_02" },
  ["Sigue tu ruta"] = { "Next on your route", "INV_Misc_Map_01" },
  ["Opcionales cerca de ti"] = { "Optional quests near you", "INV_Misc_Note_02" },
  ["Enemigos de tu nivel"] = { "Enemies of your level", "Ability_DualWield" },
  ["Tus objetivos"] = { "Your goals", "INV_Misc_Note_01" },
  ["Puedes empezar"] = { "You could start", "INV_Misc_Map_01" },
  ["Te faltan"] = { "Still to do", "INV_Misc_Note_01" },
  ["Hechas"] = { "Done", "Interface\\RaidFrame\\ReadyCheck-Ready" },
  ["No son para ti"] = { "Not for you", "Interface\\RaidFrame\\ReadyCheck-NotReady" },
  ["Esta semana"] = { "This week", "INV_Misc_PocketWatch_01" },
  ["¿Qué gano aquí?"] = { "What do I gain here?", "INV_Misc_Bag_10" },
  ["Antes de entrar"] = { "Before you go in", "INV_Misc_Bag_08" },
  ["Cómo se entra"] = { "How to get in", "INV_Misc_Key_03" },
  ["Pasos para entrar"] = { "Steps to get in", "INV_Misc_Note_01" },
  ["Materiales"] = { "Materials", "INV_Misc_Bag_08" },
  ["Tramo de ahora"] = { "Current stretch", "INV_Misc_Map_01" },
  ["Después"] = { "Then", "INV_Misc_PocketWatch_01" },
  ["Peces que te faltan"] = { "Fish you still need", "INV_Misc_Fish_02" },
  ["En tu diario"] = { "In your log", "INV_Misc_Book_09" },
  ["Por coger"] = { "To pick up", "INV_Misc_Note_01" },
  ["Piedra de hogar"] = { "Hearthstone", "INV_Misc_Rune_01" },
  ["Puntos de vuelo"] = { "Flight points", "Ability_Hunter_EagleEye" },
  ["Lo más nuevo"] = { "What's new", "INV_Misc_Gift_01" },
  ["Versiones anteriores"] = { "Previous versions", "INV_Misc_Book_09" },
  ["Tu plan"] = { "Your plan", "Ability_Marksmanship" },
  ["Próximos puntos"] = { "Next points", "INV_Misc_PocketWatch_01" },
  ["Elige una"] = { "Pick one", "INV_Misc_QuestionMark" },
  ["En resumen"] = { "In short", "INV_Misc_Note_01" },
  ["Te falta"] = { "Missing", "Interface\\RaidFrame\\ReadyCheck-Waiting" },
  ["Te sobra"] = { "Extra", "Interface\\RaidFrame\\ReadyCheck-NotReady" },
  ["Opcional"] = { "Optional", "INV_Misc_Note_02" },
  ["Recompensas"] = { "Rewards", "INV_Misc_Bag_10" },
  ["Paso a paso"] = { "Step by step", "INV_Misc_Note_01" },
  ["Para tu nivel"] = { "For your level", "Ability_DualWield" },
  ["Recomendadas para ti"] = { "Recommended for you", "Interface\\RaidFrame\\ReadyCheck-Ready" },
  ["Otras de tu nivel"] = { "Others at your level", "Ability_DualWield" },
  ["De niveles superiores"] = { "Above your level", "INV_Misc_Head_Dragon_01" },
  ["De niveles anteriores"] = { "Below your level", "INV_Misc_PocketWatch_01" },
  ["Misiones de tu ruta que la suben"] = { "Route quests that raise it", "INV_Misc_Note_01" },
  ["Otros niveles"] = { "Other levels", "INV_Misc_Map_01" },
}) do
  local ruta = x[2]:find("\\", 1, true) and x[2] or "Interface\\Icons\\" .. x[2]
  ICONOS_GRUPO[es], ICONOS_GRUPO[x[1]] = ruta, ruta
end
local function IconoGrupo(texto)
  return type(texto) == "string" and ICONOS_GRUPO[(texto:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))] or nil
end

------------------------------------------------------------------------
-- El cuerpo: filas, grupos, párrafos, botones y cuadrículas que se bajan con la rueda
------------------------------------------------------------------------
function GL.CrearCuerpo103(padre)
  local c = { pozos = {}, usados = {}, y = 0, px = 0 }
  local visor = CreateFrame("ScrollFrame", nil, padre)
  local cuerpo = CreateFrame("Frame", nil, visor)
  cuerpo:SetSize(1, 1)
  visor:SetScrollChild(cuerpo)
  c.visor, c.cuerpo = visor, cuerpo
  local barra = visor:CreateTexture(nil, "OVERLAY")
  c.barra = barra

  local function Pieza(tipo, crear)
    local pozo = c.pozos[tipo]
    if not pozo then pozo = {}; c.pozos[tipo] = pozo end
    local n = (c.usados[tipo] or 0) + 1
    c.usados[tipo] = n
    local f = pozo[n]
    if not f then f = crear(); pozo[n] = f end
    f:Show()
    return f
  end

  function c:Mover(px)
    local limite = math.max(0, self.y - self.alto)
    self.px = math.max(0, math.min(limite, px or 0))
    visor:SetVerticalScroll(self.px)
    -- lejos del principio, un botón para volver de un clic
    local lejos = limite > 0 and self.px > self.alto * 0.75
    if lejos and not self.subir then
      self.subir = Boton(visor, function() c:Mover(0); if c.alMover then c.alMover(0) end end)
      self.subir.texto:SetText(GL.Icono("↑", 240, 235, 255) .. "  " .. T("Volver arriba", "Back to top"))
      self.subir.ayudaTitulo = T("Volver arriba", "Back to top")
    end
    if self.subir then
      if lejos then
        local ancho = math.max(110, Ancho(self.subir.texto, 90) + 20)
        Pos(self.subir, visor, math.floor((self.w - ancho) / 2), self.alto - 25, ancho, 22)
        self.subir:SetFrameLevel(visor:GetFrameLevel() + 30)   -- por encima de las filas
        self.subir:SetActivo(false)
      end
      GL.Mostrar(self.subir, lejos)
    end
    if limite <= 0 then barra:Hide(); return end
    local tam = math.max(16, math.floor(self.alto * self.alto / self.y))
    local r, g, b = GL.TonoMarca103()
    barra:SetColorTexture(r, g, b, 0.85)
    Pos(barra, visor, self.w - 3, (self.alto - tam) * self.px / limite, 3, tam)
    barra:Show()
  end
  visor:EnableMouseWheel(true)
  visor:SetScript("OnMouseWheel", function(_, delta)
    if c.alto then c:Mover(c.px - 60 * delta); if c.alMover then c.alMover(c.px) end end
  end)

  -- w y alto del hueco; se llama antes de pintar
  function c:Empezar(w, alto, px)
    self.w, self.alto, self.ancho = w, alto, w - 5
    self.y, self.px, self.n, self.verY = 0, px or self.px, 0, nil
    for k in pairs(self.usados) do self.usados[k] = 0 end
    cuerpo:SetWidth(self.ancho)
  end
  function c:Terminar()
    for tipo, pozo in pairs(self.pozos) do
      for i = (self.usados[tipo] or 0) + 1, #pozo do pozo[i]:Hide() end
    end
    if self.marcos then for f in pairs(self.marcos) do if not self.marcos[f].usado then f:Hide() end; self.marcos[f].usado = nil end end
    if self.y > self.alto * 1.75 then self.y = self.y + 28 end   -- sitio al final para «Volver arriba»: que no tape la última fila
    cuerpo:SetHeight(math.max(self.y, self.alto))
    if visor.UpdateScrollChildRect then visor:UpdateScrollChildRect() end
    if self.verY then   -- traer a la vista la fila pedida
      if self.verY < self.px then self.px = self.verY
      elseif self.verY + self.verAlto > self.px + self.alto then self.px = self.verY + self.verAlto - self.alto end
    end
    self:Mover(self.px)
  end
  function c:Hueco(n) self.y = self.y + n end

  local function CrearFila()
    local f = CreateFrame("Button", nil, cuerpo)
    f.fondo = Tinta(f, "BACKGROUND", 0.21, 0.23, 0.30, 0.35)
    f.marca = f:CreateTexture(nil, "ARTWORK")
    Tinta(f, "HIGHLIGHT", 1, 1, 1, 0.07)
    f.icono = f:CreateTexture(nil, "ARTWORK")
    f.borde = f:CreateTexture(nil, "BORDER")
    f.sello = f:CreateTexture(nil, "OVERLAY")
    f.nombre, f.detalle, f.dato = Linea(f), Linea(f), Linea(f, nil, "RIGHT")
    f.barraF = f:CreateTexture(nil, "ARTWORK")
    f.barraF:SetColorTexture(0, 0, 0, 0.55)
    f.barraV = f:CreateTexture(nil, "OVERLAY")
    f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    f:SetScript("OnClick", function(self, boton)
      local d = self.def
      if not d then return end
      if d.enlace and IsShiftKeyDown and IsShiftKeyDown() then d.enlace(d); return end
      if d.alPulsar then d.alPulsar(d, boton) end
    end)
    f:SetScript("OnEnter", EntrarFila)
    f:SetScript("OnLeave", SalirFila)
    f.ir = Boton(cuerpo, function(b)
      local d = b.def
      if not d then return end
      if d.accion then d.accion(d) elseif d.destino then V.Viajar(d.destino); if c.repintar then c.repintar() end end
    end)
    f.ir.marcaTema = true
    f.ir2 = Boton(cuerpo, function(b) local d = b.def; if d and d.accion2 then d.accion2(d) end end)
    f:HookScript("OnHide", function(self) self.ir:Hide(); self.ir2:Hide() end)
    return f
  end

  -- d = { nombre, detalle, dato, icono, gris, borde = {r,g,b}, sello = "mejora"|"hecho", barra = { valor, max, {r,g,b} },
  --   destino, accion, etiqueta (texto del botón; sin él, la flecha), accion2, etiqueta2, activa, alPulsar, enlace,
  --   objeto, hechizo, ayudaTitulo, ayudaTexto, alto, interruptor = true|false, sinFlecha, ver }
  function c:Fila(d)
    self.n = self.n + 1
    local f = Pieza("fila", CrearFila)
    local dos = d.detalle and d.detalle ~= ""
    local tam = d.alto or (dos and (d.abajo and 53 or 38) or 28)   -- abajo: una tercera línea (el precio de una pieza)
    local ancho, y = self.ancho, self.y
    -- botón de la derecha: la flecha (28 px) o un texto corto
    local conBoton = (d.destino or d.accion) and true or false
    local tamB = 0
    if d.etiqueta then
      f.ir.texto:SetText(d.etiqueta)
      local m = Ancho(f.ir.texto) or 40
      tamB = math.max(46, math.ceil(m) + 14)
    elseif conBoton or d.hueco then tamB = 28 end
    local tamB2 = 0
    if d.accion2 then
      f.ir2.texto:SetText(d.etiqueta2 or "")
      local m = Ancho(f.ir2.texto) or 30
      tamB2 = math.max(28, math.ceil(m) + 12)
    end
    local anchoFila = ancho - (tamB > 0 and tamB + 2 or 0) - (tamB2 > 0 and tamB2 + 2 or 0)
    Pos(f, cuerpo, 0, y, anchoFila, tam - 1)
    f.def = d
    f.objeto, f.hechizo = d.objeto, d.hechizo
    f.ayudaTitulo = d.ayudaTitulo or (d.nombre and Limpio(d.nombre)) or nil
    f.ayudaTexto = d.ayudaTexto or (dos and d.detalle) or nil
    -- dato de la derecha: lo que ocupa
    local anchoDato = 0
    f.dato:SetText(d.dato or "")
    if d.dato and d.dato ~= "" then
      local m = Ancho(f.dato) or 60
      anchoDato = math.min(math.floor(anchoFila * 0.62), math.ceil(m) + 4)
    end
    if d.barra then anchoDato = math.max(anchoDato, math.min(84, math.floor(anchoFila * 0.32))) end
    local derecha = d.interruptor ~= nil and 44 or 7
    -- los textos que no caben en una línea ocupan dos y la fila crece (10.2.4: antes salían cortados)
    local lado = math.min(d.ladoIcono or 32, tam - 6)
    local xTexto = (d.sangria or 8) + (d.icono and lado + 6 or d.sello == "hecho" and 14 or 0)
    local libre = anchoFila - xTexto - derecha - (anchoDato > 0 and anchoDato + 8 or 0)
    local libreDetalle = d.detalleAncho and (anchoFila - xTexto - derecha) or libre
    local masN = (DosLineas(f.nombre, GL.AclararCalidad103(d.nombre or ""), libre, 3) - 1) * 13
    local masD = dos and (DosLineas(f.detalle, d.detalle:find("^|c") and GL.AclararCalidad103(d.detalle) or (C.GRIS .. d.detalle .. C.FIN), libreDetalle) - 1) * 13 or 0
    if masN + masD > 0 then tam = tam + masN + masD; Pos(f, cuerpo, 0, y, anchoFila, tam - 1) end
    -- icono
    local x = d.sangria or 8
    if d.icono then
      Icono(f.icono, d.icono, d.gris)
      if d.coords then f.icono:SetTexCoord(d.coords[1], d.coords[2], d.coords[3], d.coords[4]) end
      Pos(f.icono, f, x - 2, (tam - 1 - lado) / 2, lado, lado)
      if d.retrato and SetPortraitTexture then pcall(SetPortraitTexture, f.icono, d.retrato); f.icono:SetTexCoord(0, 1, 0, 1) end   -- la cara de un compañero
      f.icono:SetAlpha(d.gris and 0.55 or 1)
      f.icono:Show()
      if d.borde then
        f.borde:SetColorTexture(d.borde[1], d.borde[2], d.borde[3], 1)
        Pos(f.borde, f, x - 3, (tam - 1 - lado) / 2 - 1, lado + 2, lado + 2)
        f.borde:Show()
      else f.borde:Hide() end
      if d.sello then
        V.Sello(f.sello, d.sello)
        Pos(f.sello, f, x - 2 + lado - 9, (tam - 1 - lado) / 2 + lado - 9, 12, 12)
        f.sello:Show()
      else f.sello:Hide() end
      x = x + lado + 6
    else
      f.icono:Hide(); f.borde:Hide()
      if d.sello == "hecho" then
        f.sello:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        Pos(f.sello, f, x - 3, (tam - 13) / 2, 12, 12)
        f.sello:Show()
        x = x + 14
      else f.sello:Hide() end
    end
    -- interruptor (Automatismos): el texto de la derecha lo pinta quien llama con la ficha de encendido
    if d.interruptor ~= nil then
      if not f.inter then
        f.inter = CreateFrame("Frame", nil, f, PLANTILLA)
        f.inter:SetSize(30, 15)
        f.inter.bola = f.inter:CreateTexture(nil, "OVERLAY")
        f.inter.bola:SetColorTexture(1, 1, 1, 1)
        f.inter.bola:SetSize(11, 11)
      end
      f.inter:ClearAllPoints(); f.inter:SetPoint("RIGHT", f, "RIGHT", -8, 0)
      f.inter.bola:ClearAllPoints()
      if d.interruptor then
        GL.Caja(f.inter, COLOR.accion, COLOR.accionBorde); f.inter.bola:SetPoint("RIGHT", f.inter, "RIGHT", -2, 0); f.inter.bola:SetAlpha(1)
      else
        GL.Caja(f.inter, { 0.06, 0.065, 0.09, 1 }, COLOR.cajaBorde); f.inter.bola:SetPoint("LEFT", f.inter, "LEFT", 2, 0); f.inter.bola:SetAlpha(0.45)
      end
      f.inter:Show()
    elseif f.inter then f.inter:Hide() end
    -- dato de la derecha y su barra
    if d.barra and d.barra[2] and d.barra[2] > 0 then
      local col = d.barra[3] or COLOR.verde
      local parte = math.max(0, math.min(1, d.barra[1] / d.barra[2]))
      Pos(f.dato, f, anchoFila - derecha - anchoDato, 3, anchoDato, tam - 12)
      Pos(f.barraF, f, anchoFila - derecha - anchoDato, tam - 9, anchoDato, 4)
      Pos(f.barraV, f, anchoFila - derecha - anchoDato, tam - 9, math.max(1, anchoDato * parte), 4)
      f.barraV:SetColorTexture(col[1], col[2], col[3], 1)
      f.barraF:Show(); GL.Mostrar(f.barraV, parte > 0)
    else
      if d.arribaDato and dos then Pos(f.dato, f, anchoFila - derecha - anchoDato, 3, math.max(1, anchoDato), 16)
      else Pos(f.dato, f, anchoFila - derecha - anchoDato, 0, math.max(1, anchoDato), tam - 1) end
      f.barraF:Hide(); f.barraV:Hide()
    end
    -- nombre y segunda línea
    if dos then
      Pos(f.nombre, f, x, 3, libre, 16 + masN)
      Pos(f.detalle, f, x, 19 + masN, libreDetalle, 14 + masD)
      f.detalle:Show()
    else
      Pos(f.nombre, f, x, 0, libre, tam - 1)
      f.detalle:Hide()
    end
    if dos and d.abajo then
      if not f.abajo then f.abajo = Linea(f) end
      f.abajo:SetText(d.abajo)
      Pos(f.abajo, f, x, 34 + masN + masD, anchoFila - x - derecha, 14)
      f.abajo:Show()
    elseif f.abajo then f.abajo:Hide() end
    -- fondo
    Pos(f.marca, f, 0, 0, 3, tam - 1)
    if d.activa then
      f.fondo:SetColorTexture(GL.TonoElegido103()); f.marca:SetColorTexture(GL.TonoMarca103()); f.marca:Show()
    else
      f.fondo:SetColorTexture(0.21, 0.23, 0.30, self.n % 2 == 0 and 0.35 or 0.23); f.marca:Hide()
    end
    f:EnableMouse(true)
    -- botones
    if tamB > 0 then
      local b = f.ir
      b.def = d
      Pos(b, cuerpo, ancho - tamB, y, tamB, tam - 1)
      local enRuta = not d.accion and EnRuta(d.destino)
      if not d.etiqueta then b.texto:SetText(conBoton and (enRuta and "×" or GL.Icono("→", 240, 235, 255)) or "–") end
      b:SetActivo((d.activa and conBoton) or enRuta)
      b.ayudaTitulo = d.ayudaBoton or (enRuta and T("Volver a mi paso", "Resume guide")) or (conBoton and T("Llévame", "Take me")) or T("Sin sitio conocido", "No known place")
      b.ayudaTexto = d.ayudaBotonTexto or (d.destino and d.destino.n) or nil
      Habilitar(b, conBoton and (d.accion or Valido(d.destino)))
      b:Show()
    else f.ir:Hide() end
    if tamB2 > 0 then
      f.ir2.def = d
      Pos(f.ir2, cuerpo, ancho - (tamB > 0 and tamB + 2 or 0) - tamB2, y, tamB2, tam - 1)
      f.ir2.ayudaTitulo, f.ir2.ayudaTexto = d.ayuda2 or d.etiqueta2, d.ayuda2Texto
      f.ir2:SetActivo(false)
      f.ir2:Show()
    else f.ir2:Hide() end
    if d.ver then self.verY, self.verAlto = y, tam + (d.verMas or 0) end
    self.y = y + tam
    return f
  end

  -- Cabecera de grupo: texto amarillo a la izquierda y un dato a la derecha
  -- boton = { texto, función, ayuda }: un botón pequeño a la derecha, para cuando el clic en el nombre ya pliega
  -- icono: uno pequeño delante del nombre
  function c:Grupo(texto, dato, alPulsar, ayudaTitulo, ayudaTexto, boton, icono, gris)
    icono = icono or IconoGrupo(texto)
    local f = Pieza("grupo", function()
      local g = CreateFrame("Button", nil, cuerpo)
      g.fondo = Tinta(g, "BACKGROUND", 0.06, 0.065, 0.09, 0.6)
      g.luz = Tinta(g, "HIGHLIGHT", 1, 1, 1, 0.05)
      g.nombre, g.dato = Linea(g), Linea(g, nil, "RIGHT")
      g:SetScript("OnClick", function(self) if self.fn then self.fn() end end)
      g:SetScript("OnEnter", EntrarFila)
      g:SetScript("OnLeave", SalirFila)
      return g
    end)
    local tamB = 0
    if boton then
      if not f.ver then f.ver = Boton(f, function(b) if b.fn then b.fn() end end) end
      f.ver.texto:SetText(boton[1])
      f.ver.fn, f.ver.ayudaTitulo, f.ver.ayudaTexto = boton[2], boton[1], boton[3]
      tamB = math.max(34, Ancho(f.ver.texto, 24) + 14)
      Pos(f.ver, f, self.ancho - tamB - 2, icono and 4 or 2, tamB, 18)
      f.ver:Show()
      tamB = tamB + 2
    elseif f.ver then f.ver:Hide() end
    local altoG = icono and 27 or 22   -- con icono, más alta: el icono es lo que se reconoce
    Pos(f, cuerpo, 0, self.y, self.ancho, altoG)
    f.fn = alPulsar
    f.ayudaTitulo, f.ayudaTexto = ayudaTitulo, ayudaTexto
    f.dato:SetText(dato or "")
    local m = (dato and dato ~= "" and Ancho(f.dato)) or 0
    m = math.min(math.ceil(m) + 4, math.floor(self.ancho * 0.6))
    Pos(f.dato, f, self.ancho - 7 - tamB - m, 0, m, altoG)
    f.nombre:SetText((texto and texto:find("^|c")) and texto or (C.AMARILLO .. (texto or "") .. C.FIN))
    local x = 7
    if icono then
      if not f.icono then f.icono = f:CreateTexture(nil, "ARTWORK") end
      Icono(f.icono, icono, gris)
      f.icono:SetAlpha(gris and 0.6 or 1)
      Pos(f.icono, f, 4, 3, 21, 21)
      f.icono:Show()
      x = 32
    elseif f.icono then f.icono:Hide() end
    Pos(f.nombre, f, x, 0, self.ancho - 13 - x - tamB - m, altoG)
    f:EnableMouse(alPulsar ~= nil or ayudaTitulo ~= nil)
    self.y = self.y + altoG + 1
    self.n = 0
    return f
  end

  -- Las mecánicas de un jefe, plegadas: el botín se ve antes y el texto solo sale si lo pides.
  -- Devuelve false si no hay nada que plegar.
  function c:Mecanicas(texto, abierto, alPulsar)
    if not texto or texto == "" then return false end
    local titulo = T("Mecánicas", "Mechanics")
    local arriba = self.y
    local function Pulsar()
      self.traerMecanicas = not abierto or nil
      alPulsar()
    end
    self:Grupo(titulo, C.AMARILLO .. (abierto and "–" or "+") .. C.FIN, Pulsar, titulo,
      abierto and T("Clic: ocultarlas.", "Click: hide them.") or T("Clic: verlas.", "Click: show them."), nil, "Interface\\Icons\\INV_Misc_Book_09")
    if abierto then
      if texto:sub(1, #titulo + 1) == titulo .. "\n" then texto = texto:sub(#titulo + 2) end   -- el título ya está en la cabecera
      self:Parrafo(texto)
      if self.traerMecanicas then   -- al abrirlas, baja lo justo para que se lean, sin perder la cabecera
        self.verY, self.verAlto, self.traerMecanicas = arriba, math.min(self.y - arriba + 26, self.alto), nil   -- 26: que «Volver arriba» no tape el final
      end
    end
    return true
  end

  function c:Parrafo(texto, margen)
    if not texto or texto == "" then return end
    local t = Pieza("texto", function()
      local t = GL.Texto(cuerpo)
      if t.SetSpacing then t:SetSpacing(2) end
      return t
    end)
    margen = margen or 8
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", cuerpo, "TOPLEFT", margen, -self.y - 5)
    t:SetWidth(self.ancho - margen * 2)
    t:SetText(texto)
    self.y = self.y + math.ceil(tonumber(t:GetStringHeight()) or 14) + 11
    return t
  end

  -- lista = { { texto, funcion, activo, ayuda, estilo, desactivado }, ... } en una fila, del mismo ancho
  function c:Botones(lista, tam)
    local n = #lista
    if n == 0 then return end
    tam = tam or 25
    -- mismo ancho si caben; si no, cada uno según su texto; y si ni así, en dos filas
    local hueco = self.ancho - (n - 1) * 3
    local w, falta, caben, anchos = math.floor(hueco / n), 0, true, {}
    self.medida = self.medida or Linea(cuerpo, "GameFontNormalSmall")
    self.medida:Hide()
    for i, d in ipairs(lista) do
      self.medida:SetText(d[1] or "")
      anchos[i] = Ancho(self.medida) + 10
      falta = falta + anchos[i]
      if anchos[i] > w then caben = false end
    end
    if falta > hueco and n > 2 then
      local a, b, mitad = {}, {}, math.ceil(n / 2)
      for i, d in ipairs(lista) do table.insert(i <= mitad and a or b, d) end
      self:Botones(a, tam); self.y = self.y - 2; self:Botones(b, tam)
      return
    end
    local x = 0
    for i, d in ipairs(lista) do
      local suyo = i == n and self.ancho - x or caben and w or math.floor(anchos[i] + (hueco - falta) / n)
      local accion = d[5] == "accion"
      local b = Pieza(accion and "accion" or "boton", function()
        return Boton(cuerpo, function(self) if self.fn then self.fn() end end, accion and "accion" or nil)
      end)
      b.fn = d[2]
      b.marcaTema = d.marcaTema or false
      b.texto:SetText(d[1])
      b:SetActivo(d[3] and true or false)
      b.ayudaTitulo, b.ayudaTexto = Limpio(d[1]), d[4]
      Habilitar(b, not d[6])
      Pos(b, cuerpo, x, self.y + 2, suyo, tam)
      x = x + suyo + 3
    end
    self.y = self.y + tam + 5
  end

  -- Fichas para elegir: icono y nombre, varias por fila. lista = { { id, texto, icono, ayuda, dato }, ... }
  function c:Fichas(lista, elegida, alElegir, porFila)
    local n = #lista
    porFila = porFila or 4
    self.medida = self.medida or Linea(cuerpo, "GameFontNormalSmall")
    self.medida:Hide()
    local mayor = 0
    for _, d in ipairs(lista) do self.medida:SetText(d[2]); mayor = math.max(mayor, Ancho(self.medida)) end
    while porFila > 2 and mayor + 31 > (self.ancho - (porFila - 1) * 3) / porFila do porFila = porFila - 1 end
    local w = math.floor((self.ancho - (porFila - 1) * 3) / porFila)
    for i, d in ipairs(lista) do
      local b = Pieza("ficha", function()
        local b = Boton(cuerpo, function(self) if self.fn then self.fn(self.id) end end)
        b.ico = b:CreateTexture(nil, "ARTWORK")
        b.texto:ClearAllPoints()
        b.texto:SetPoint("LEFT", b, "LEFT", 27, 0); b.texto:SetPoint("RIGHT", b, "RIGHT", -2, 0)
        b.texto:SetJustifyH("LEFT")
        return b
      end)
      b.id, b.fn = d[1], alElegir
      b.texto:SetText(d[2])
      Icono(b.ico, d[3])
      Pos(b.ico, b, 4, 3, 20, 20)
      b.ayudaTitulo, b.ayudaTexto = Limpio(d[2]), d[4]
      b.marcaTema = true
      b:SetActivo(d[1] == elegida)
      b.ico:SetAlpha(d[1] == elegida and 1 or 0.75)
      local col, fil = (i - 1) % porFila, math.floor((i - 1) / porFila)
      Pos(b, cuerpo, col * (w + 3), self.y + fil * 29, col == porFila - 1 and self.ancho - col * (w + 3) or w, 26)
    end
    self.y = self.y + math.ceil(n / porFila) * 29 + 2
  end

  -- Cuadrícula de iconos. celdas = { { icono, gris, borde, texto, activa, sello, objeto, hechizo, ayudaTitulo, ayudaTexto, alPulsar }, ... }
  function c:Rejilla(celdas, lado, hueco)
    if #celdas == 0 then return end
    lado, hueco = lado or 34, hueco or 6
    local por = math.max(1, math.floor((self.ancho + hueco) / (lado + hueco)))
    local extra = (#celdas >= por and por > 1) and (self.ancho - por * lado) / (por - 1) or hueco
    if extra > hueco + 8 then extra = hueco + 8 end
    self.y = self.y + 4
    for i, d in ipairs(celdas) do
      local f = Pieza("celda", function()
        local f = CreateFrame("Button", nil, cuerpo)
        f.borde = Tinta(f, "BACKGROUND", 0.3, 0.3, 0.36, 1)
        f.icono = f:CreateTexture(nil, "ARTWORK")
        f.icono:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
        f.icono:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
        Tinta(f, "HIGHLIGHT", 1, 1, 1, 0.18)
        f.sello = f:CreateTexture(nil, "OVERLAY")
        f.sello:SetSize(13, 13)
        f.sello:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 3, -3)
        f.sombra = f:CreateTexture(nil, "ARTWORK", nil, 1)
        f.sombra:SetColorTexture(0, 0, 0, 0.72)
        f.texto = Linea(f, "GameFontHighlightSmall", "RIGHT")
        f.texto:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 1)
        f.sombra:SetPoint("TOPLEFT", f.texto, "TOPLEFT", -2, 0)
        f.sombra:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
        f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        f:SetScript("OnClick", function(self, b) if self.def and self.def.alPulsar then self.def.alPulsar(self.def, b) end end)
        f:SetScript("OnEnter", EntrarFila)
        f:SetScript("OnLeave", SalirFila)
        return f
      end)
      f.def = d
      local col, fil = (i - 1) % por, math.floor((i - 1) / por)
      Pos(f, cuerpo, math.floor(col * (lado + extra)), self.y + fil * (lado + hueco), lado, lado)
      Icono(f.icono, d.icono, d.gris)
      f.icono:SetAlpha(d.gris and 0.5 or 1)
      local b = d.borde
      if d.activa then f.borde:SetColorTexture(GL.TonoMarca103())
      elseif b then f.borde:SetColorTexture(b[1], b[2], b[3], 1)
      else f.borde:SetColorTexture(0.24, 0.26, 0.33, 1) end
      if d.sello then
        V.Sello(f.sello, d.sello)
        f.sello:Show()
      else f.sello:Hide() end
      f.texto:SetText(d.texto or "")
      GL.Mostrar(f.sombra, d.texto and d.texto ~= "")
      f.objeto, f.hechizo = d.objeto, d.hechizo
      f.ayudaTitulo, f.ayudaTexto = d.ayudaTitulo, d.ayudaTexto
      if d.ver then self.verY, self.verAlto = self.y + fil * (lado + hueco), lado end
    end
    self.y = self.y + math.ceil(#celdas / por) * (lado + hueco) + 2
  end

  -- Un marco propio de la vista (campo de búsqueda, modelo, bloque de botín...)
  function c:Marco(f, tam, x, w)
    self.marcos = self.marcos or {}
    self.marcos[f] = self.marcos[f] or {}
    self.marcos[f].usado = true
    if f:GetParent() ~= cuerpo then f:SetParent(cuerpo) end
    Pos(f, cuerpo, x or 0, self.y, w or (self.ancho - (x or 0)), tam)
    f:Show()
    self.y = self.y + tam
  end
  return c
end

------------------------------------------------------------------------
-- La vista: ficha fija, pestañas y cuerpo
------------------------------------------------------------------------
-- def = {
--   arriba = function(v) return { {id, texto, ayuda}, ... }, elegida, function(id) end end   (opcional: selector de 27 px)
--   ficha = function(v) return { icono, objeto, titulo, info, gris, boton = { texto, fn, ayuda, activo, desactivado },
--           boton2, barra = { valor, max, {r,g,b} }, alPulsar, ayudaTitulo, ayudaTexto, borde } or nil end
--   tabs = function(v) return { { id, texto, ayuda }, ... } end
--   cuerpo = function(v, c, tab) end        pinta la pestaña elegida
--   fijo = function(v, c, tab) end          (opcional) lo que se queda quieto encima del cuerpo al bajar
--   eventos = { ... }, antiguo = "id de la pestaña que enseña el panel de siempre", pie = function(v) return botones end }
function GL.CrearVista103(panel, def)
  local v = { panel = panel, def = def, s = { px = {} }, tabs = {}, sup = {}, pies = {} }
  local s = v.s
  local c = GL.CrearCuerpo103(panel)
  v.c = c
  -- Dos secciones con la misma vista (Equipo JcE y Equipo JcJ): cada una trae su estado (pestaña, alturas, lo elegido)
  function v.PonerEstado(nuevo) s = nuevo; v.s = nuevo end
  c.alMover = function(px) s.px[s.tab or "_"] = px end

  local ficha = CreateFrame("Frame", nil, panel, PLANTILLA)
  GL.Caja(ficha, COLOR.caja, COLOR.cajaBorde)
  v.ficha = ficha
  local mini = CreateFrame("Button", nil, ficha)
  mini.borde = Tinta(mini, "BACKGROUND", 0.035, 0.045, 0.065, 1)
  mini.img = mini:CreateTexture(nil, "ARTWORK")
  mini.img:SetPoint("TOPLEFT", mini, "TOPLEFT", 1, -1)
  mini.img:SetPoint("BOTTOMRIGHT", mini, "BOTTOMRIGHT", -1, 1)
  mini.sombra = mini:CreateTexture(nil, "OVERLAY")
  mini.sombra:SetColorTexture(0, 0, 0, 0.72)
  mini.signo = Linea(mini, "GameFontHighlightSmall", "RIGHT")
  mini.signo:SetPoint("BOTTOMRIGHT", mini, "BOTTOMRIGHT", -3, 2)
  mini.sombra:SetPoint("TOPLEFT", mini.signo, "TOPLEFT", -3, 1)
  mini.sombra:SetPoint("BOTTOMRIGHT", mini, "BOTTOMRIGHT", -1, 1)
  Tinta(mini, "HIGHLIGHT", 1, 1, 1, 0.10)
  mini:SetScript("OnEnter", EntrarFila)
  mini:SetScript("OnLeave", SalirFila)
  mini:SetScript("OnClick", function() if v.f and v.f.alPulsar then v.f.alPulsar() end end)
  mini:RegisterForDrag("LeftButton")
  local datos = CreateFrame("Button", nil, ficha)
  datos:SetScript("OnEnter", EntrarFila)
  datos:SetScript("OnLeave", SalirFila)
  datos:SetScript("OnClick", function() if v.f and v.f.alPulsar then v.f.alPulsar() end end)
  local nombre, info, gris = Linea(datos, "GameFontHighlight"), Linea(datos), Linea(datos)
  local estrella = CreateFrame("Button", nil, ficha)   -- favorito: f.estrella = { activa, fn, título, ayuda }
  estrella.icono = estrella:CreateTexture(nil, "ARTWORK")
  estrella.icono:SetTexture("Interface\\AddOns\\GuiaAventurero\\Iconos\\estrella")
  estrella.icono:SetPoint("TOPLEFT", estrella, "TOPLEFT", 2, -2)
  estrella.icono:SetPoint("BOTTOMRIGHT", estrella, "BOTTOMRIGHT", -2, 2)
  Tinta(estrella, "HIGHLIGHT", 1, 1, 1, 0.12)
  estrella:SetScript("OnEnter", EntrarFila)
  estrella:SetScript("OnLeave", SalirFila)
  estrella:SetScript("OnClick", function() local e = v.f and v.f.estrella; if e and e[2] then e[2](); v.Refrescar() end end)
  local ruta = Boton(ficha, function() local b = v.f and v.f.boton; if b and b[2] then b[2](); v.Refrescar() end end, "accion")
  local ruta2 = Boton(ficha, function() local b = v.f and v.f.boton2; if b and b[2] then b[2](); v.Refrescar() end end)
  local barraF = ficha:CreateTexture(nil, "ARTWORK")
  barraF:SetColorTexture(0, 0, 0, 0.55)
  local barraV = ficha:CreateTexture(nil, "OVERLAY")
  v.mini, v.boton, v.boton2 = mini, ruta, ruta2

  local function Tira(lista, pool, elegida, y, w, alto, alElegir)
    local n = #lista
    local falta, textos = 0, {}
    for i, t in ipairs(lista) do
      local b = pool[i]
      if not b then
        b = Boton(panel, function(self) self.alElegir(self.id) end, "pestana")
        pool[i] = b
      end
      b.id, b.alElegir = t[1], alElegir
      b.texto:SetText(t[2])
      local m = Ancho(b.texto) or 0
      textos[i] = math.ceil(m) + 12
      falta = falta + textos[i]
      b.ayudaTitulo, b.ayudaTexto = Limpio(t[2]), t[3]
      b:SetActivo(t[1] == elegida)
      b:Show()
    end
    -- mismo ancho si caben; si no, cada una según su texto
    local igual = math.floor(w / math.max(1, n))
    local caben = true
    for i = 1, n do if textos[i] > igual then caben = false end end
    local x = 0
    for i = 1, n do
      local tam = caben and igual or math.floor(textos[i] + (w - falta) / n)
      if i == n then tam = w - x end
      Pos(pool[i], panel, x, y, tam - (i == n and 0 or 1), alto)
      x = x + tam
    end
    for i = n + 1, #pool do pool[i]:Hide() end
  end

  function v.Ir(tab, conservar)   -- cambia de pestaña
    s.tab = tab
    if not conservar then s.px[tab] = nil end
    if def.alIr then def.alIr(v, tab) end
    v.Refrescar()
  end

  local function PintarFicha(f, y, w)
    v.f = f
    if not f then ficha:Hide(); return y end
    local lado = f.lado or 74
    local altoF = lado + 14 + (f.barra and 5 or 0)
    Pos(ficha, panel, 0, y, w, altoF)
    ficha:Show()
    local x = 10
    if f.icono or f.pintarImagen then
      Pos(mini, ficha, 7, 7, lado, lado)
      if f.pintarImagen then f.pintarImagen(mini.img) else Icono(mini.img, f.icono, f.apagado) end
      if f.coords then mini.img:SetTexCoord(f.coords[1], f.coords[2], f.coords[3], f.coords[4]) end
      mini.signo:SetText(f.signo or ""); GL.Mostrar(mini.sombra, f.signo ~= nil)
      local b = f.borde or { 0.24, 0.26, 0.33 }
      mini.borde:SetColorTexture(b[1], b[2], b[3], 1)
      mini.objeto, mini.hechizo = f.objeto, f.hechizo
      mini.ayudaTitulo, mini.ayudaTexto = f.ayudaTitulo or Limpio(f.titulo), f.ayudaTexto
      mini:Show()
      x = lado + 16
    else mini:Hide() end
    local dw = w - x - 9
    local conBoton = f.boton or f.boton2
    Pos(datos, ficha, x, 5, dw, conBoton and lado - 24 or lado)
    datos.objeto, datos.hechizo = f.objeto, f.hechizo
    datos.ayudaTitulo, datos.ayudaTexto = f.ayudaTitulo or Limpio(f.titulo), f.ayudaTexto
    nombre:SetText(GL.AclararCalidad103(f.titulo or ""))
    local varias = not conBoton and f.gris   -- sin botón, la línea gris puede ocupar dos
    local masI, masG = (DosLineas(info, f.info or "", dw) - 1) * 13, 0
    if varias then DosLineas(gris, C.GRIS .. f.gris .. C.FIN, dw, 3)   -- lo largo, hasta el final de una frase; entero, en la ayuda
    else masG = (DosLineas(gris, f.gris and (C.GRIS .. f.gris .. C.FIN) or "", dw) - 1) * 13 end   -- con botones, la ficha crece
    if masI + masG > 0 then
      altoF = altoF + masI + masG
      Pos(ficha, panel, 0, y, w, altoF)
      datos:SetHeight((conBoton and lado - 24 or lado) + masI + masG)
    end
    gris:SetJustifyV(varias and "TOP" or "MIDDLE")
    Pos(nombre, datos, 0, 0, dw - (f.estrella and 20 or 0), 18)
    if f.estrella then
      Pos(estrella, ficha, x + dw - 17, 5, 18, 18)
      estrella:SetFrameLevel(datos:GetFrameLevel() + 2)
      if f.estrella[1] then estrella.icono:SetVertexColor(1, 0.82, 0.15, 1) else estrella.icono:SetVertexColor(0.55, 0.58, 0.68, 0.6) end
      estrella.ayudaTitulo, estrella.ayudaTexto = f.estrella[3], f.estrella[4]
      estrella:Show()
    else estrella:Hide() end
    Pos(info, datos, 0, 19, dw, 15 + masI)
    Pos(gris, datos, 0, (varias and 37 or 34) + masI, dw, varias and lado - 34 or 15 + masG)
    local by = 7 + lado - 24 + masI + masG
    local function Pon(b, def, bx, bw)
      if not def then b:Hide(); return end
      b.texto:SetText(def[1])
      b.ayudaTitulo, b.ayudaTexto = Limpio(def[1]):gsub("|T.-|t%s*", ""), def[3]
      Pos(b, ficha, bx, by, bw, 24)
      if b == ruta then b:SetActivo(false) else b:SetActivo(def[4] and true or false) end
      Habilitar(b, not def[5])
      b:Show()
    end
    if f.boton and f.boton2 then
      local m2 = math.floor(dw * (f.reparto or 0.36))
      Pon(ruta, f.boton, x, dw - m2 - 3)
      Pon(ruta2, f.boton2, x + dw - m2, m2)
    else Pon(ruta, f.boton, x, dw); Pon(ruta2, f.boton2, x, dw) end
    if f.barra and f.barra[2] and f.barra[2] > 0 then
      local parte = math.max(0, math.min(1, f.barra[1] / f.barra[2]))
      local col = f.barra[3] or COLOR.acento
      Pos(barraF, ficha, 1, altoF - 5, w - 2, 4)
      Pos(barraV, ficha, 1, altoF - 5, (w - 2) * parte, 4)
      barraV:SetColorTexture(col[1], col[2], col[3], 1)
      barraF:Show(); GL.Mostrar(barraV, parte > 0)
    else barraF:Hide(); barraV:Hide() end
    return y + altoF + 5
  end

  local function Pintar()
    local w, h = math.floor(tonumber(panel:GetWidth()) or 0), math.floor(tonumber(panel:GetHeight()) or 0)
    if w < 200 or h < 150 then return end
    v.w, v.h = w, h
    if def.antes then def.antes(v) end
    local y = 0
    if def.arriba then
      local lista, elegida, alElegir = def.arriba(v)
      if lista and #lista > 0 then
        Tira(lista, v.sup, elegida, y, w, 26, function(id) alElegir(id); v.Refrescar() end)
        y = y + 31
      else for _, b in ipairs(v.sup) do b:Hide() end end
    end
    local tabs = def.tabs and def.tabs(v) or {}
    local hay = false
    for _, t in ipairs(tabs) do if t[1] == s.tab then hay = true end end
    if not hay then s.tab = tabs[1] and tabs[1][1] or nil end
    local antiguo = def.antiguo and s.tab == def.antiguo
    if antiguo then ficha:Hide() else y = PintarFicha(def.ficha and def.ficha(v) or nil, y, w) end
    if #tabs > 1 then
      Tira(tabs, v.tabs, s.tab, y, w, 24, function(id) v.Ir(id) end)
      y = y + 28
    else for _, b in ipairs(v.tabs) do b:Hide() end end
    -- pie fijo con botones
    local pie = not antiguo and def.pie and def.pie(v) or nil
    local abajo = 0
    if pie and #pie > 0 then
      abajo = 28
      local fijos, libres = 0, 0   -- { texto, fn, ayuda, desactivado, ancho fijo, principal }
      for _, d in ipairs(pie) do if d[5] then fijos = fijos + d[5] else libres = libres + 1 end end
      local wb, x = math.floor((w - fijos - (#pie - 1) * 4) / math.max(1, libres)), 0
      for i, d in ipairs(pie) do
        local b = v.pies[i]
        if not b then b = Boton(panel, function(self) if self.fn then self.fn(); v.Refrescar() end end, d[6] and "accion" or nil); v.pies[i] = b end
        b.fn = d[2]; b.texto:SetText(d[1])
        b.ayudaTitulo, b.ayudaTexto = d[7] or Limpio(d[1]), d[3]
        local tam = d[5] or wb
        if i == #pie then tam = w - x end
        Pos(b, panel, x, h - 24, tam, 24)
        x = x + tam + 4
        Habilitar(b, not d[4]); b:Show()
      end
    end
    for i = (pie and #pie or 0) + 1, #v.pies do v.pies[i]:Hide() end
    -- cuerpo
    if v.viejo and v.viejo:IsShown() ~= (antiguo and true or false) then GL.Mostrar(v.viejo, antiguo and true or false) end
    GL.Mostrar(c.visor, not antiguo)
    if v.fijo then GL.Mostrar(v.fijo.visor, not antiguo) end
    if antiguo then
      if v.viejo then
        local m = v.viejo.desp103 and v.viejo.desp103.sf or v.viejo
        m:ClearAllPoints()
        m:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
        m:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", v.viejo.desp103 and -7 or 0, 0)
        if v.refrescarViejo then v.refrescarViejo() end
      end
      return
    end
    if def.fijo then
      local q = v.fijo
      if not q then q = GL.CrearCuerpo103(panel); v.fijo = q end
      q:Empezar(w, h, 0)
      def.fijo(v, q, s.tab)
      q.alto = q.y
      q:Terminar()
      Pos(q.visor, panel, 0, y, w, math.max(1, q.y))
      GL.Mostrar(q.visor, q.y > 0)
      y = y + q.y
    end
    -- escala: agranda o encoge el cuerpo entero (letra, iconos y filas) sin tocar la ficha ni las pestañas
    local k = def.escala and tonumber(def.escala(v)) or 1
    if k < 0.8 or k > 1.5 then k = 1 end
    if c.visor.escala103 ~= k then c.visor.escala103 = k; c.visor:SetScale(k) end
    local wk, hk = math.floor(w / k), math.floor((h - y - abajo) / k)
    Pos(c.visor, panel, 0, y / k, wk, hk)
    c:Empezar(wk, hk, s.px[s.tab or "_"] or 0)
    def.cuerpo(v, c, s.tab)
    c:Terminar()
    if not v.provisional then s.px[s.tab or "_"] = c.px end   -- con la lista a medio cargar, la altura guardada se respeta
  end

  function v.Refrescar()
    if v.pintando or not panel:IsShown() then return end
    v.pintando = true
    local ok, err = pcall(Pintar)
    v.pintando = nil
    if not ok then error(err, 0) end
  end
  c.repintar = v.Refrescar
  local function Pendiente()
    v.pendiente = nil
    if panel:IsVisible() then
      local ok, err = pcall(v.Refrescar)
      if not ok then GL.Fallo("vista " .. tostring(v.modo), err) end
    end
  end
  function v.Programar()
    if v.pendiente or not panel:IsVisible() then return end
    v.pendiente = true
    if C_Timer and C_Timer.After then C_Timer.After(0.15, Pendiente) else Pendiente() end
  end
  if def.eventos then
    for _, ev in ipairs(def.eventos) do GL.EventoOpcional(panel, ev) end
    panel:SetScript("OnEvent", function(_, ev) if def.alEvento then def.alEvento(v, ev) end; v.Programar() end)
  end
  return v
end

-- Caja para escribir una cifra o un nombre. d = { alCambiar, alAceptar, letras, moneda (dibuja la moneda de oro a la derecha) }
function V.Campo(padre, d)
  local e = CreateFrame("EditBox", nil, padre, BackdropTemplateMixin and "BackdropTemplate" or nil)
  e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  e:SetTextInsets(7, d.moneda and 22 or 7, 0, 0)
  if d.letras and e.SetMaxLetters then e:SetMaxLetters(d.letras) end
  if d.moneda then
    e:SetJustifyH("RIGHT")
    local m = e:CreateTexture(nil, "ARTWORK")
    m:SetSize(13, 13); m:SetPoint("RIGHT", e, "RIGHT", -5, 0); m:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
  end
  local function Pintar(foco) GL.Caja(e, { 0, 0, 0, 0.4 }, foco and GL.COLOR.acento or GL.COLOR.botonBorde) end
  GL.PorTema(function() Pintar(e:HasFocus()) end)
  e:SetScript("OnEditFocusGained", function() Pintar(true) end)
  e:SetScript("OnEditFocusLost", function() Pintar(false) end)
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEnterPressed", function(self) if d.alAceptar then d.alAceptar(self) else self:ClearFocus() end end)
  if d.alCambiar then e:SetScript("OnTextChanged", function(self) d.alCambiar(self:GetText() or "") end) end
  return e
end

------------------------------------------------------------------------
-- La esquina para agrandar una ventana suelta, igual que la de la guía
------------------------------------------------------------------------
-- d = { w0, h0, w1, h1 (mínimos y máximos), alCambiar = function(w, h) end, alAcabar = function(w, h) end }
function GL.Agarre103(f, d)
  local b = CreateFrame("Button", nil, f)
  b:SetSize(18, 18)
  b:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  b:SetFrameLevel(f:GetFrameLevel() + 20)
  local puntos = {}
  for fila = 0, 2 do for col = 0, 2 - fila do
    local p = b:CreateTexture(nil, "OVERLAY")
    p:SetSize(2, 2); p:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2 - col * 4, 2 + fila * 4)
    puntos[#puntos + 1] = p
  end end
  local function Tono(r, g, a, al) for _, p in ipairs(puntos) do p:SetColorTexture(r, g, a, al) end end
  Tono(1, 1, 1, 0.45)
  local a
  local function Fin()
    local x = a
    a = nil
    b:SetScript("OnUpdate", nil)
    if x and x.movido then d.alAcabar(f:GetWidth(), f:GetHeight()) end
  end
  local function Mover()
    if not a then return end
    if GuiaAventureroDB.bloqueada or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then Fin(); return end
    local x, y = GetCursorPosition()
    local dx, dy = (x - a.x) / a.e, (a.y - y) / a.e
    if not a.movido then
      if dx * dx + dy * dy < 16 then return end
      a.movido = true
      f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", a.izq, a.arriba)
    end
    local w = math.floor(math.max(d.w0, math.min(d.w1, a.w + dx)))
    local h = math.floor(math.max(d.h0, math.min(d.h1, a.h + dy)))
    if w ~= a.uw or h ~= a.uh then a.uw, a.uh = w, h; f:SetSize(w, h); d.alCambiar(w, h) end
  end
  b:SetScript("OnMouseDown", function(_, boton)
    if boton ~= "LeftButton" or GuiaAventureroDB.bloqueada then return end
    local x, y = GetCursorPosition()
    local e, izq, arriba = f:GetEffectiveScale(), f:GetLeft(), f:GetTop()
    if not (e and e > 0 and izq and arriba) then return end
    a = { x = x, y = y, e = e, izq = izq, arriba = arriba, w = f:GetWidth(), h = f:GetHeight() }
    b:SetScript("OnUpdate", Mover)
  end)
  b:SetScript("OnMouseUp", function(_, boton) if boton == "LeftButton" then Fin() end end)
  b:SetScript("OnHide", Fin)
  GL.Ayuda(b, GL.L"Tamaño", GL.L"Arrastra para cambiar el tamaño de la ventana.")
  b:HookScript("OnEnter", function() Tono(GL.COLOR.acento[1], GL.COLOR.acento[2], GL.COLOR.acento[3], 1) end)
  b:HookScript("OnLeave", function() Tono(1, 1, 1, 0.45) end)
  return b
end

------------------------------------------------------------------------
-- Poner la vista nueva en una sección
------------------------------------------------------------------------
local defs, vistas, fallidas = {}, {}, {}
V.vistas = vistas
-- Cabecera de las ventanas sueltas: una banda con el icono de lo que es, su título y, si lo lleva, una línea debajo.
-- d = { icono, titulo = texto ya creado, sub = el de debajo, alto = 40, margen = 34 (lo que ocupa el botón de cerrar) }
function GL.Cabecera103(f, d)
  local alto = d.alto or 40
  local h = f.cab103
  if not h then
    h = CreateFrame("Frame", nil, f)
    h:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1); h:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    h.fondo = Tinta(h, "BACKGROUND", 1, 1, 1, 0.045); h.fondo:SetAllPoints()
    h.raya = h:CreateTexture(nil, "BORDER")
    h.raya:SetPoint("BOTTOMLEFT", h, "BOTTOMLEFT", 0, 0); h.raya:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", 0, 0); h.raya:SetHeight(1)
    GL.PorTema(function() local a = GL.COLOR.acento; h.raya:SetColorTexture(a[1], a[2], a[3], 0.55) end)
    h.ico = h:CreateTexture(nil, "ARTWORK")
    f.cab103 = h
  end
  h:SetHeight(alto)
  local lado = alto - 12
  h.ico:ClearAllPoints(); h.ico:SetPoint("LEFT", h, "LEFT", 7, 0); h.ico:SetSize(lado, lado)
  Icono(h.ico, d.icono)
  for i, t in ipairs({ d.titulo, d.sub }) do
    t:SetParent(h)   -- si no, la banda taparía el texto
    t:ClearAllPoints()
    t:SetPoint("LEFT", h, "LEFT", lado + 15, d.sub and (i == 1 and 7 or -8) or 0)
    t:SetPoint("RIGHT", h, "RIGHT", -(d.margen or 34), 0)
    if t.SetJustifyH then t:SetJustifyH("LEFT") end
    if GL.UnaLinea then GL.UnaLinea(t) end
  end
  return h
end

function GL.PonerVista103(modo, def) defs[modo] = def end
function GL.Vista103(modo) return vistas[modo] end

local base = GL.PanelModoR10
local function Crear(modo, viejo, refrescarViejo)
  local def = defs[modo]
  local p = CreateFrame("Frame", nil, GL.frame)
  local sub = GL.ui and GL.ui.subs and (modo == "talentos" or modo == "hechizos" or modo == "clase"
    or modo == "opciones" or modo == "automatismos" or modo == "novedades") and GL.ALTO_SUB or 0
  p:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", GL.IZQ, -(GL.ARRIBA + sub))
  p:SetPoint("BOTTOMRIGHT", GL.frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  p:Hide()
  local v = GL.CrearVista103(p, def)
  v.modo, v.panelViejo, v.refrescarBase = modo, viejo, refrescarViejo
  if def.antiguo then
    v.viejo, v.refrescarViejo = viejo, refrescarViejo
    viejo.incrustado103 = true
    viejo:Hide()
    if viejo.desp103 then viejo.desp103.sf:SetParent(p); viejo.desp103.barra:SetParent(p) else viejo:SetParent(p) end
  end
  if def.crear then def.crear(v) end
  GL.modos["v103_" .. modo] = { panel = p, refrescar = v.Refrescar }
  return v
end
function GL.PanelModoR10(modo)
  local viejo, refrescar = base(modo)
  if not viejo or not defs[modo] or fallidas[modo] or GL.SinVistas103 then return viejo, refrescar end
  local v = vistas[modo]
  if not v then   -- dos secciones con la misma definición comparten panel: una sola vista, creada una vez
    for m, x in pairs(vistas) do if x.def == defs[modo] then v = x; vistas[modo] = x; GL.modos["v103_" .. modo] = GL.modos["v103_" .. m]; break end end
  end
  if not v then
    if GL._iniciandoPanelesR10 or not GL.frame then return viejo, refrescar end
    local ok, r = pcall(Crear, modo, viejo, refrescar)
    if not ok then
      fallidas[modo] = true
      GL.Fallo("vista " .. modo, r)
      viejo.incrustado103 = nil
      return viejo, refrescar
    end
    v = r
    vistas[modo] = v
  end
  if v.def.alEnsenar then return v.panel, function() v.def.alEnsenar(v, modo); v.Refrescar() end end
  return v.panel, v.Refrescar
end
