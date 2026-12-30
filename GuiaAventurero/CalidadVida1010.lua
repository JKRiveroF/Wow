-- CalidadVida1010.lua (10.1.0-rc2 · mejoras de calidad de vida Q01–Q42): utilidades compartidas, sin ventanas ni atajos.
--   · Enlazar objetos al chat con Mayús + clic (Q03).
--   · Estado de obtención de un objeto (Q04/Q06) a partir de lo que la guía YA guarda: equipo puesto, la mochila y el
--     banco del personaje (GuiaAventureroCuenta.personajes). Si no hay datos fiables, el estado es «desconocido»: nunca
--     se dice que falta un objeto sin una mochila completa y un banco visto.
--   · Preferencias pequeñas (GuiaAventureroDB.prefQoL) y confirmaciones visuales breves y sin repetir (Q38).
--   · Ventana de confirmación (StaticPopup del juego) para borrar o restablecer (Q09/Q10/Q32/Q33).
-- No registra eventos de objetos ni hace consultas al abrir pestañas. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L or function(x) return x end

local Q = {}
GL.QoL = Q

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  for i = 2, #r do if issecretvalue and issecretvalue(r[i]) then r[i] = nil end end
  return unpack(r, 2, 8)
end

------------------------------------------------------------------------
-- Preferencias (Q07/Q19/Q35): una tabla propia en el guardado del personaje; los valores dañados se ignoran
------------------------------------------------------------------------
local function Prefs(crear)
  local db = GuiaAventureroDB
  if type(db) ~= "table" then return nil end
  if type(db.prefQoL) ~= "table" then
    if not crear then return nil end
    db.prefQoL = {}
  end
  return db.prefQoL
end
function Q.Pref(clave, defecto, tipo)
  local p = Prefs(false)
  local v = p and p[clave]
  if v == nil or (tipo and type(v) ~= tipo) then return defecto end
  return v
end
function Q.PonerPref(clave, valor)
  local p = Prefs(valor ~= nil)
  if not p then return false end
  p[clave] = valor
  return true
end
-- Solo lectura: la tabla del grupo si existe, o una vacía que no se guarda (leer no crea nada en el guardado)
local VACIA = setmetatable({}, { __newindex = function() end })
function Q.LeerGrupoPref(grupo)
  local p = Prefs(false)
  if p and type(p[grupo]) == "table" then return p[grupo] end
  return VACIA
end
-- Tabla de preferencias de un grupo para escribir (p. ej. bloques plegados): nunca devuelve una tabla dañada
function Q.GrupoPref(grupo)
  local p = Prefs(true)
  if not p then return {} end
  if type(p[grupo]) ~= "table" then p[grupo] = {} end
  return p[grupo]
end

------------------------------------------------------------------------
-- Q38: confirmaciones visuales breves. Una línea en el chat de la guía, como mucho una vez cada 3 s por clave
-- y nunca la misma dos veces seguidas en ese intervalo.
------------------------------------------------------------------------
local ultimos = {}
Q.INTERVALO_AVISO = 3
function Q.Aviso(texto, clave)
  if type(texto) ~= "string" or texto == "" then return false end
  clave = clave or texto
  local ahora = Seguro(GetTime) or 0
  local u = ultimos[clave]
  if u and ahora - u.t < Q.INTERVALO_AVISO and u.texto == texto then return false end
  ultimos[clave] = { t = ahora, texto = texto }
  -- tope de memoria: como mucho 32 claves recordadas
  local n = 0
  for _ in pairs(ultimos) do n = n + 1 end
  if n > 32 then
    local vieja, tv
    for k, v in pairs(ultimos) do if not tv or v.t < tv then vieja, tv = k, v.t end end
    ultimos[vieja] = nil
  end
  if GL.Mensaje then pcall(GL.Mensaje, texto) end
  return true
end
Q._avisos = ultimos   -- pruebas

------------------------------------------------------------------------
-- Confirmación (StaticPopup del juego, no es una ventana de la guía). Sin el sistema de diálogos no se hace nada.
------------------------------------------------------------------------
local DIALOGO = "GUIAAVENTURERO_CONFIRMAR_QOL"
function Q.Confirmar(texto, alAceptar)
  if type(alAceptar) ~= "function" then return false end
  if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return false end
  if not StaticPopupDialogs[DIALOGO] then
    StaticPopupDialogs[DIALOGO] = {
      text = "%s", button1 = YES or L"Sí", button2 = NO or L"No",
      OnAccept = function(self, data) if type(data) == "function" then pcall(data) end end,
      timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
  end
  local ok = pcall(StaticPopup_Show, DIALOGO, texto, nil, alAceptar)
  return ok
end

------------------------------------------------------------------------
-- Q03: enlazar un objeto en el chat (Mayús + clic). Con un enlace completo, sin consultas. Con solo el número:
-- una lectura de la caché del cliente en el momento del clic (nunca al abrir la pestaña).
------------------------------------------------------------------------
function Q.EnlaceDe(v)
  if type(v) == "string" and v:find("|Hitem:", 1, true) then return v end
  local id = tonumber(v) or (type(v) == "string" and tonumber(v:match("item:(%d+)")))
  if not id then return nil end
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  local _, enlace = Seguro(f, id)
  if type(enlace) == "string" and enlace:find("|Hitem:", 1, true) then return enlace end
  return nil
end
function Q.Enlazar(v)
  local enlace = Q.EnlaceDe(v)
  if not enlace then
    Q.Aviso(L"El objeto aún no está en la caché del cliente: pasa el ratón por encima y vuelve a intentarlo.", "enlazar")
    return false
  end
  local ok, hecho = pcall(ChatEdit_InsertLink, enlace)
  return ok and hecho ~= false
end
-- Para OnMouseUp de las filas: solo actúa con Mayús pulsada
function Q.ClicEnlace(v)
  if not (IsShiftKeyDown and Seguro(IsShiftKeyDown)) then return false end
  if type(ChatEdit_InsertLink) ~= "function" then return false end
  Q.Enlazar(v)
  return true
end

------------------------------------------------------------------------
-- Q04: estado de obtención. Fuentes (sin consultas de objetos):
--   equipado · GetInventoryItemID de las 19 ranuras (se recuerda hasta que cambie el equipo)
--   bolsas   · la mochila que guarda Cuenta.lua del personaje actual, solo si está completa
--   banco    · el banco guardado al abrirlo (con su fecha si la hay), solo si está completo
--   pendiente· mochila completa y banco visto, y el objeto no está en ninguno
--   desconocido · todo lo demás
------------------------------------------------------------------------
local equipados, indice = nil, nil
function Q.InvalidarEquipo() equipados = nil end
function Q.Equipados()
  if equipados then return equipados end
  local r = {}
  for s = 1, 19 do
    local id = Seguro(GetInventoryItemID, "player", s)
    if type(id) == "number" then r[id] = true end
  end
  equipados = r
  return r
end
local function PersonajeActual()
  local c = GuiaAventureroCuenta
  local lista = type(c) == "table" and type(c.personajes) == "table" and c.personajes
  if not lista or not GL.ClavePersonajeCuenta then return nil end
  local ok, clave = pcall(GL.ClavePersonajeCuenta)
  local p = ok and clave and lista[clave]
  return type(p) == "table" and p or nil
end
Q._PersonajeActual = PersonajeActual
local function Completo(lista, usados, huecos)
  return type(lista) == "table" and type(huecos) == "number" and huecos > 0 and type(usados) == "number" and #lista >= usados
end
local function Contar(lista, t)
  if type(lista) ~= "table" then return end
  for _, o in ipairs(lista) do
    local id = type(o) == "table" and type(o.l) == "string" and tonumber(o.l:match("item:(%d+)"))
    if id then t[id] = (t[id] or 0) + (tonumber(o.c) or 1) end
  end
end
function Q.Indice()
  local p = PersonajeActual()
  if not p then return { mochila = {}, banco = {}, mochilaOk = false, bancoOk = false } end
  local firma = tostring(p.usados) .. "|" .. tostring(p.huecos) .. "|" .. tostring(p.bancoUsados) .. "|" .. tostring(p.bancoHuecos) .. "|" .. tostring(p.bancoFecha)
  if indice and indice.p == p and indice.m == p.mochila and indice.b == p.banco and indice.firma == firma then return indice end
  local i = { p = p, m = p.mochila, b = p.banco, firma = firma, mochila = {}, banco = {} }
  i.mochilaOk = Completo(p.mochila, p.usados, p.huecos)
  i.bancoOk = Completo(p.banco, p.bancoUsados, p.bancoHuecos)
  i.bancoFecha = tonumber(p.bancoFecha)
  Contar(p.mochila, i.mochila); Contar(p.banco, i.banco)
  indice = i
  return i
end
function Q.EstadoObtencion(id)
  id = tonumber(id)
  if not id then return "desconocido" end
  if Q.Equipados()[id] then return "equipado" end
  local i = Q.Indice()
  if (i.mochila[id] or 0) > 0 then return "bolsas" end
  if (i.banco[id] or 0) > 0 then return "banco", i.bancoFecha end
  if i.mochilaOk and i.bancoOk then return "pendiente" end
  return "desconocido"
end
Q.TEXTO_OBTENCION = { equipado = "Equipado", bolsas = "En tus bolsas", banco = "En tu banco", pendiente = "Pendiente de conseguir",
  desconocido = "Estado desconocido" }
Q.CORTO_OBTENCION = { equipado = "puesto", bolsas = "en bolsas", banco = "en banco", pendiente = nil, desconocido = nil }
Q.AYUDA_OBTENCION = {
  equipado = "Ya lo llevas puesto.",
  bolsas = "Está en tus bolsas.",
  banco = "Está en tu banco (según la última vez que lo abriste).",
  pendiente = "No está en tu equipo, tus bolsas ni tu banco.",
  desconocido = "Sin datos completos de tus bolsas o de tu banco: abre el banco una vez para saber si ya lo tienes.",
}
Q.COLOR_OBTENCION = { equipado = "|cff40ff40", bolsas = "|cff66ccff", banco = "|cff66ccff", pendiente = "|cffffd100", desconocido = "|cff8a8d99" }
-- Línea para el tooltip
function Q.LineaObtencion(id)
  local st, fecha = Q.EstadoObtencion(id)
  local t = L(Q.TEXTO_OBTENCION[st]) .. ": " .. L(Q.AYUDA_OBTENCION[st])
  if st == "banco" and fecha and Q.Antiguedad then t = t .. " (" .. Q.Antiguedad(fecha) .. ")" end
  return t, st
end
-- Solo cuando ya es tuyo: «Está en tus bolsas.» (nil si no lo tienes o no se sabe). Con la información de objetos puesta,
-- lo de bolsas y banco ya sale en su línea «Tienes:» (InfoContextual.lua), así que aquí solo queda lo que llevas; todo = sin esa línea
function Q.YaLoTienes(id, todo)
  if type(id) ~= "number" then return nil end
  local st = Q.EstadoObtencion(id)
  local linea = not todo and type(GuiaAventureroDB) == "table" and GuiaAventureroDB.infoContextual ~= false
  if st == "equipado" or not linea and (st == "bolsas" or st == "banco") then return L(Q.AYUDA_OBTENCION[st]) end
end
-- Etiqueta corta para la fila (nil si no hace falta)
function Q.EtiquetaObtencion(id)
  local st = Q.EstadoObtencion(id)
  local c = Q.CORTO_OBTENCION[st]
  return c and (Q.COLOR_OBTENCION[st] .. L(c) .. "|r") or nil, st
end

------------------------------------------------------------------------
-- Tiempos (Q13/Q25/Q29)
------------------------------------------------------------------------
function Q.Duracion(seg)
  seg = tonumber(seg)
  if not seg or seg ~= seg or seg < 0 or seg >= math.huge then return nil end
  seg = math.floor(seg + 0.5)
  local d, h, m = math.floor(seg / 86400), math.floor((seg % 86400) / 3600), math.floor((seg % 3600) / 60)
  if d > 0 then return d .. " d " .. h .. " h" end
  if h > 0 then return h .. " h " .. m .. " min" end
  return math.max(1, m) .. " min"
end
-- «hace 3 h», «hace 2 d»; desconocida si no hay fecha o es del futuro
function Q.Antiguedad(fecha, ahora)
  fecha = tonumber(fecha)
  ahora = ahora or (time and Seguro(time))
  if not fecha or not ahora or fecha > ahora + 60 or fecha <= 0 then return L"desconocida" end
  local d = ahora - fecha
  if d < 120 then return L"hace un momento" end
  return (L"hace %s"):format(Q.Duracion(d))
end

------------------------------------------------------------------------
-- Q34: ayuda contextual de serie para botones poco intuitivos que no tenían ninguna. Se pone al crear el botón; si el
-- archivo que lo crea le da su propia ayuda (GL.Ayuda), esa la sustituye. Solo textos: no cambia lo que hace el botón.
------------------------------------------------------------------------
Q.AYUDA_BOTONES = {
  ["Llévame"] = "Pone la flecha de la guía en ese destino.",
  ["Fijar"] = "Fija este objetivo para tenerlo a la vista en la guía.",
  ["Marcar entrada"] = "Pone la marca del mapa en la entrada de la mazmorra.",
  ["Cliente"] = "Cambia entre el mapa del cliente y el dibujo de la guía, si los dos existen.",
  ["Todo el botín"] = "Muestra todo el botín de este jefe.",
  ["Útil para ti"] = "Muestra solo el botín que puede servir a tu clase y especialización.",
  ["Botín útil"] = "Muestra solo el botín que puede servir a tu clase y especialización.",
  ["Mochila"] = "Lo que este personaje llevaba en las bolsas la última vez que se guardó.",
  ["Banco"] = "Lo que este personaje tenía en el banco la última vez que lo abrió.",
  ["Sustituir"] = "Cambia en tus barras los hechizos por su rango nuevo.",
  ["Siempre solo"] = "Cambia los rangos ahora y, a partir de ahora, sin preguntar.",
  ["Cambiar de paso"] = "La guía pasa al paso propuesto.",
  ["Seguir aquí"] = "La guía se queda en el paso actual.",
  ["Otra zona"] = "Pasa a la siguiente zona recomendada para recolectar.",
  ["Seguir la vuelta"] = "La flecha te lleva por los puntos de recolección de la zona. Vuelve a pulsar para parar.",
  ["Todas las zonas"] = "Cambia entre las misiones de tu zona y las de todas las zonas.",
  ["Ver la siguiente"] = "Muestra una vista previa de la siguiente sección sin cambiar de paso.",
}
local Q34_EN = {
  ["Pone la flecha de la guía en ese destino."] = "Points the guide arrow at that destination.",
  ["Fija este objetivo para tenerlo a la vista en la guía."] = "Pins this goal so it stays visible in the guide.",
  ["Pone la marca del mapa en la entrada de la mazmorra."] = "Places the map mark at the dungeon entrance.",
  ["Cambia entre el mapa del cliente y el dibujo de la guía, si los dos existen."] = "Switches between the client map and the guide's drawing, when both exist.",
  ["Muestra todo el botín de este jefe."] = "Shows all of this boss's loot.",
  ["Muestra solo el botín que puede servir a tu clase y especialización."] = "Shows only the loot that may be useful to your class and specialization.",
  ["Lo que este personaje llevaba en las bolsas la última vez que se guardó."] = "What this character had in their bags the last time it was saved.",
  ["Lo que este personaje tenía en el banco la última vez que lo abrió."] = "What this character had in the bank the last time they opened it.",
  ["Cambia en tus barras los hechizos por su rango nuevo."] = "Replaces the spells on your bars with their new rank.",
  ["Cambia los rangos ahora y, a partir de ahora, sin preguntar."] = "Replaces the ranks now and, from now on, without asking.",
  ["La guía pasa al paso propuesto."] = "The guide moves to the proposed step.",
  ["La guía se queda en el paso actual."] = "The guide stays on the current step.",
  ["Pasa a la siguiente zona recomendada para recolectar."] = "Moves to the next recommended gathering zone.",
  ["La flecha te lleva por los puntos de recolección de la zona. Vuelve a pulsar para parar."] = "The arrow takes you through the zone's gathering points. Press again to stop.",
  ["Cambia entre las misiones de tu zona y las de todas las zonas."] = "Switches between the quests in your zone and those in all zones.",
  ["Muestra una vista previa de la siguiente sección sin cambiar de paso."] = "Shows a preview of the next section without changing step.",
}
-- índice por el texto del botón en los dos idiomas (la etiqueta llega ya traducida)
local porEtiqueta = nil
local function Indice()
  if porEtiqueta then return porEtiqueta end
  porEtiqueta = {}
  for es, ayuda in pairs(Q.AYUDA_BOTONES) do
    porEtiqueta[es] = { es, ayuda }
    local en = L(es)
    if type(en) == "string" and en ~= es then porEtiqueta[en] = { es, ayuda } end
  end
  return porEtiqueta
end
function Q.EnvolverBotones()
  if Q._envuelto or type(GL.CrearBoton) ~= "function" or type(GL.Ayuda) ~= "function" then return false end
  local original = GL.CrearBoton
  GL.CrearBoton = function(padre, texto, ...)
    local b = original(padre, texto, ...)
    local e = type(texto) == "string" and Indice()[L(texto)]
    if e and b and not b.ayudaTitulo then pcall(GL.Ayuda, b, L(e[1]), L(e[2])) end
    return b
  end
  Q._envuelto = true
  return true
end
if GL.AnadirIngles then GL.AnadirIngles(Q34_EN) end
Q.EnvolverBotones()

------------------------------------------------------------------------
-- Rutas (rc2)
------------------------------------------------------------------------
-- Q19: clave de preferencia de una píldora de aviso (los reactivos comparten una sola, para no crecer sin límite)
function Q.ClavePildora(clave)
  clave = tostring(clave or "")
  if clave:find("^reactivo") then return "aviso:reactivo" end
  return "aviso:" .. clave
end

-- Q22: aviso visible cuando el diario está lleno (40 en Forever, o el límite que dé el cliente; R19 en RutasFaccion).
-- Solo lee el número de misiones; no cambia el límite ni las protecciones de las recogidas (R55).
-- 10.1.1 (C17 P-02, Alpha 8): las misiones grises del diario. Gris = el umbral del cliente (GetQuestGreenRange o
-- UnitQuestTrivialLevelRange); sin él, no se dice nada. Nunca se sugiere abandonar: se quitan las que hacen falta
-- (las de la ruta activa, las que otra misión de la ruta pide antes, las de una cadena, las opcionales y de
-- mazmorra y las que dan una recompensa de la ruta) y de las demás solo se informa del nivel, porque su relevancia
-- para las reputaciones es desconocida (no hay datos de reputación por misión: E-06). Solo lee el diario cuando
-- el aviso del diario ya va a salir.
local necesarias, necesariasRuta
local function AnadirIds(t, v)
  if type(v) == "number" then t[v] = true elseif type(v) == "table" then for _, x in pairs(v) do if type(x) == "number" then t[x] = true end end end
end
local function Necesarias()
  local R = GL.RUTA
  if necesarias and necesariasRuta == R then return necesarias end
  local t = {}
  for _, sec in ipairs(R and R.secciones or {}) do for _, paso in ipairs(sec.pasos or {}) do for _, w in ipairs(paso.wp or {}) do
    if type(w.q) == "number" then t[w.q] = true end
  end end end
  for _, req in pairs(GL.requisitosRuta or {}) do
    if type(req) == "table" then AnadirIds(t, req.alguna); AnadirIds(t, req.todas); AnadirIds(t, req.desde) end
  end
  local wh = GL.WH or {}
  for _, k in ipairs({ "opcionales", "opcionalesH", "opcionalesNuevas", "opcionalesNuevasH" }) do
    for id in pairs(wh[k] or {}) do if type(id) == "number" then t[id] = true end end
  end
  local ok, datos = pcall(function() return GL.DatosMazmorras and GL.DatosMazmorras() end)
  for _, m in ipairs(ok and type(datos) == "table" and datos or {}) do for _, x in ipairs(m.misiones or {}) do
    if type(x.q) == "number" then t[x.q] = true end
  end end
  necesarias, necesariasRuta = t, R
  return t
end
local function UmbralGris()
  for i = 1, 2 do
    local f = i == 1 and GetQuestGreenRange or UnitQuestTrivialLevelRange
    if type(f) == "function" then
      local ok, v = pcall(f, "player")
      if ok and type(v) == "number" and v == v and v >= 0 and v < 60 then return v end
    end
  end
end
local function Necesaria(q)
  if Necesarias()[q] then return true end
  if GL.EnCadenaP02 and GL.EnCadenaP02(q) then return true end
  local ok, r = pcall(function() local f = GL.PremiosMision or GL.RecompensasMision; return f and f(q) end)
  return not ok or r ~= nil
end
-- Hasta max misiones grises sin uso conocido, de menor a mayor nivel: { {n = título, nivel = nivel, q = id}, ... }.
-- nil si no se puede saber (sin umbral del cliente o sin nivel del personaje).
function GL.MisionesGrisesP02(max)
  local umbral = UmbralGris()
  local okN, nivel = pcall(UnitLevel, "player")
  if not umbral or not okN or type(nivel) ~= "number" or nivel < 1 then return nil end
  local l = {}
  local function Mirar(titulo, nv, cabecera, completa, id)
    if cabecera or completa or type(id) ~= "number" or type(nv) ~= "number" or type(titulo) ~= "string" then return end
    if nivel - nv > umbral and not Necesaria(id) then l[#l + 1] = { n = titulo, nivel = nv, q = id } end
  end
  if C_QuestLog and type(C_QuestLog.GetNumQuestLogEntries) == "function" and type(C_QuestLog.GetInfo) == "function" then
    local ok, n = pcall(C_QuestLog.GetNumQuestLogEntries)
    for i = 1, ok and type(n) == "number" and math.min(n, 100) or 0 do
      local okI, info = pcall(C_QuestLog.GetInfo, i)
      if okI and type(info) == "table" then Mirar(info.title, info.level, info.isHeader, info.isComplete == true or info.isComplete == 1, info.questID) end
    end
  end
  if #l == 0 and type(GetNumQuestLogEntries) == "function" and type(GetQuestLogTitle) == "function" then
    local ok, n = pcall(GetNumQuestLogEntries)
    for i = 1, ok and type(n) == "number" and math.min(n, 100) or 0 do
      local okI, titulo, nv, _, cabecera, _, completa, _, id = pcall(GetQuestLogTitle, i)
      if okI then Mirar(titulo, nv, cabecera, completa == 1 or completa == true, id) end
    end
  end
  table.sort(l, function(a, b) if a.nivel ~= b.nivel then return a.nivel < b.nivel end; return a.q < b.q end)
  while #l > (max or 3) do table.remove(l) end
  return l
end
local function LineaGrises()
  local ok, l = pcall(GL.MisionesGrisesP02, 3)
  if not ok or type(l) ~= "table" or #l == 0 then return "" end
  local t = {}; for i, m in ipairs(l) do t[i] = ("%s (%d)"):format(m.n, m.nivel) end
  return "\n" .. L"Misiones grises en el diario (nivel bajo): " .. table.concat(t, ", ") .. "."
end

GL.avisosExtra = GL.avisosExtra or {}
table.insert(GL.avisosExtra, function()
  if type(GL.HuecosDiarioR18) ~= "function" then return nil end
  local ok, n = pcall(GL.HuecosDiarioR18)
  if not ok or type(n) ~= "number" then return nil end
  if n <= 0 then
    return { { "diario", L"Tu diario de misiones está lleno: no podrás recoger las siguientes. Entrega las misiones listas antes de seguir." .. LineaGrises() } }
  elseif n <= 2 then
    return { { "diariocasi", (n == 1 and L"Te queda 1 hueco en el diario de misiones." or (L"Te quedan %d huecos en el diario de misiones."):format(n)) ..
      " " .. L"Entrega las misiones listas antes de recoger muchas más." .. LineaGrises() } }
  end
end)

-- Q23: materiales del tramo separados en lo que tienes y lo que falta, sin calcular nada nuevo: usa los campos que
-- ya rellena GL.MaterialesRutaR3 (bolsas, banco confirmado en esta visita, faltan). Sin datos fiables = sin confirmar.
function Q.ResumenMateriales(materiales)
  local r = { bolsas = 0, banco = 0, faltan = 0, desconocidos = 0, nombresFaltan = {}, nombresDesconocidos = {} }
  if type(materiales) ~= "table" then return r end
  for _, a in ipairs(materiales) do
    if type(a) == "table" and not a.capitulo and not a.alternativaManualR67 and not a.alternativaCapituloL37 and type(a.total) == "number" and a.total > 0 then
      local bolsas = type(a.bolsas) == "number" and a.bolsas or nil
      if bolsas and bolsas >= a.total then r.bolsas = r.bolsas + 1
      elseif bolsas and a.bancoActual and type(a.faltan) == "number" then
        if a.faltan <= 0 then r.banco = r.banco + 1
        else r.faltan = r.faltan + 1; r.nombresFaltan[#r.nombresFaltan + 1] = tostring(a.nombre) .. " x" .. a.faltan end
      else r.desconocidos = r.desconocidos + 1; r.nombresDesconocidos[#r.nombresDesconocidos + 1] = tostring(a.nombre) end
    end
  end
  return r
end
-- Texto corto para la cabecera plegable y una línea más completa para el bloque abierto
function Q.EtiquetaMateriales(r)
  if type(r) ~= "table" then return "" end
  local p = {}
  if r.faltan > 0 then p[#p + 1] = (L"faltan %d"):format(r.faltan) end
  if r.desconocidos > 0 then p[#p + 1] = (L"%d sin confirmar"):format(r.desconocidos) end
  if #p == 0 and (r.bolsas + r.banco) > 0 then p[#p + 1] = L"todo listo" end
  return #p > 0 and (" (" .. table.concat(p, " · ") .. ")") or ""
end
function Q.LineasMateriales(r)
  if type(r) ~= "table" or (r.bolsas + r.banco + r.faltan + r.desconocidos) == 0 then return nil end
  local l = {}
  l[#l + 1] = (L"Ya tienes: %d en bolsas · %d contando el banco confirmado."):format(r.bolsas, r.banco)
  if r.faltan > 0 then l[#l + 1] = L"Te faltan: " .. table.concat(r.nombresFaltan, ", ") .. "." end
  if r.desconocidos > 0 then l[#l + 1] = L"Sin confirmar (abre el banco o revisa las bolsas): " .. table.concat(r.nombresDesconocidos, ", ") .. "." end
  return table.concat(l, "\n")
end

------------------------------------------------------------------------
-- Eventos: solo invalidan lo recordado (sin consultas)
------------------------------------------------------------------------
if CreateFrame then
  local ev = CreateFrame("Frame")
  if GL.Evento then GL.Evento(ev, "PLAYER_EQUIPMENT_CHANGED") else pcall(ev.RegisterEvent, ev, "PLAYER_EQUIPMENT_CHANGED") end
  ev:SetScript("OnEvent", function() equipados = nil end)
end

if GL.AnadirIngles then
  GL.AnadirIngles({
    ["El objeto aún no está en la caché del cliente: pasa el ratón por encima y vuelve a intentarlo."] =
      "The item is not in the client cache yet: hover over it and try again.",
    ["Equipado"] = "Equipped", ["En tus bolsas"] = "In your bags", ["En tu banco"] = "In your bank",
    ["Pendiente de conseguir"] = "Still to get", ["Estado desconocido"] = "Unknown status",
    ["puesto"] = "worn", ["en bolsas"] = "in bags", ["en banco"] = "in bank",
    ["Ya lo llevas puesto."] = "You are already wearing it.", ["Está en tus bolsas."] = "It is in your bags.",
    ["Está en tu banco (según la última vez que lo abriste)."] = "It is in your bank (as of the last time you opened it).",
    ["No está en tu equipo, tus bolsas ni tu banco."] = "It is not in your gear, your bags or your bank.",
    ["Sin datos completos de tus bolsas o de tu banco: abre el banco una vez para saber si ya lo tienes."] =
      "No complete data for your bags or bank: open your bank once to know whether you already have it.",
    ["desconocida"] = "unknown", ["hace un momento"] = "just now", ["hace %s"] = "%s ago",
    ["Sí"] = "Yes",
    ["Diario lleno"] = "Quest log full", ["Diario casi lleno"] = "Quest log almost full",
    ["Misiones grises en el diario (nivel bajo): "] = "Grey quests in your log (low level): ",
    ["Tu diario de misiones está lleno: no podrás recoger las siguientes. Entrega las misiones listas antes de seguir."] =
      "Your quest log is full: you cannot pick up the next quests. Turn in the ready ones before you go on.",
    ["Te queda 1 hueco en el diario de misiones."] = "You have 1 free quest log slot.",
    ["Te quedan %d huecos en el diario de misiones."] = "You have %d free quest log slots.",
    ["Entrega las misiones listas antes de recoger muchas más."] = "Turn in the ready quests before picking up many more.",
    ["faltan %d"] = "%d missing", ["%d sin confirmar"] = "%d unconfirmed", ["todo listo"] = "all set",
    ["Ya tienes: %d en bolsas · %d contando el banco confirmado."] = "You already have: %d in bags · %d counting the confirmed bank.",
    ["Te faltan: "] = "Still missing: ",
    ["Sin confirmar (abre el banco o revisa las bolsas): "] = "Unconfirmed (open your bank or check your bags): ",
    ["Has pasado de paso a mano. «< Atrás» te devuelve justo donde estabas."] = "You moved on manually. \"< Back\" takes you right back to where you were.",
    ["Avance deshecho: vuelves al paso en el que estabas."] = "Advance undone: you are back on the step you were on.",
    ["Sección "] = "Section ", ["Paso opcional"] = "Optional step", ["(opcional) "] = "(optional) ",
    ["Paso opcional de la ruta: puedes saltarlo. Los pasos sin esta etiqueta son los de la ruta principal."] =
      "Optional route step: you can skip it. Steps without this tag are on the main route.",
  })
end

------------------------------------------------------------------------
-- rc3 (RC2-REAL-003B): tooltips de los objetivos de nivel 60. Solo interfaz: no cambia datos ni cálculos.
--   · Q.TooltipPlan(tt): el tooltip pertenece a una fila de la planificación (los añadidos del comparador del leveo y de
--     «Información» no se ponen: la fila trae su propia sección sin repetir nivel, tipo ni ranura).
--   · Q.AnclarTooltip(tt, fila): abre hacia el lado de la ventana con más pantalla libre, a la altura de la fila; el
--     cliente lo mantiene dentro de la pantalla (SetClampedToScreen).
--   · La comparación con lo equipado solo sale si el jugador la pide (Mayús, el modificador estándar del cliente).
------------------------------------------------------------------------
function Q.TooltipPlan(tt)
  local ok, o = pcall(function() return tt and tt.GetOwner and tt:GetOwner() end)
  return ok and type(o) == "table" and rawget(o, "planRC3") == true or false
end
local function PideComparar()
  local ok, si = pcall(function()
    if IsModifiedClick then return IsModifiedClick("COMPAREITEMS") == true end
    return IsShiftKeyDown and IsShiftKeyDown() == true
  end)
  return ok and si == true
end
Q.PideComparar = PideComparar
local comparacionEnganchada = false
local function EngancharComparacion()
  if comparacionEnganchada then return end
  comparacionEnganchada = true
  for _, n in ipairs({ "ShoppingTooltip1", "ShoppingTooltip2" }) do
    local t = _G[n]
    if t and t.HookScript then
      pcall(t.HookScript, t, "OnShow", function(self)
        if GameTooltip and Q.TooltipPlan(GameTooltip) and not PideComparar() then self:Hide() end
      end)
    end
  end
end
function Q.CerrarComparacion()
  for _, n in ipairs({ "ShoppingTooltip1", "ShoppingTooltip2" }) do
    local t = _G[n]
    if t and t.IsShown and t:IsShown() and not PideComparar() then t:Hide() end
  end
end
function Q.AnclarTooltip(tt, fila)
  EngancharComparacion()
  local frame = GL.frame
  local ok = pcall(function()
    local s = frame:GetEffectiveScale()
    local izq, der = frame:GetLeft() * s, frame:GetRight() * s
    local pantalla = UIParent:GetRight() * UIParent:GetEffectiveScale()
    local fs = fila:GetEffectiveScale()
    tt:SetOwner(fila, "ANCHOR_NONE")
    tt:ClearAllPoints()
    if pantalla - der >= izq then
      tt:SetPoint("TOPLEFT", fila, "TOPLEFT", (der - fila:GetLeft() * fs) / fs + 6, 0)
      Q._ladoTooltip = "derecha"
    else
      tt:SetPoint("TOPRIGHT", fila, "TOPLEFT", -((fila:GetLeft() * fs - izq) / fs) - 6, 0)
      Q._ladoTooltip = "izquierda"
    end
    if tt.SetClampedToScreen then tt:SetClampedToScreen(true) end
  end)
  if not ok then tt:SetOwner(fila, "ANCHOR_LEFT"); Q._ladoTooltip = "cliente" end
end
-- Texto del detalle sin la advertencia repetida (la sección «Estado» ya dice que es provisional y no BiS)
function Q.DetalleSinRepetir(t)
  if type(t) ~= "string" then return nil end
  local r = t
  for _, p in ipairs({ "%s*No es BiS ni mejora confirmada%.", "%s*No es BiS definitivo%.", "%s*No es BiS%.",
      "%s*Not BiS or a confirmed upgrade%.", "%s*Not definitive BiS%.", "%s*Not BiS%." }) do
    r = r:gsub(p, "")
  end
  r = r:gsub("^%s+", ""):gsub("%s+$", "")
  return r ~= "" and r or nil
end
if GL.AnadirIngles then
  GL.AnadirIngles({
    ["Estado: "] = "Status: ", ["Obtención: "] = "Source: ", ["Restricciones: "] = "Restrictions: ",
    ["objetivo provisional, no es BiS certificado"] = "provisional target, not certified BiS",
    ["objetivo verificado"] = "verified target",
    ["sin comprobar (puede que no puedas equiparlo)"] = "unchecked (you may not be able to equip it)",
    ["Alternativa para las dos ranuras: elige uno."] = "Alternative for both slots: pick one.",
    ["Una de varias alternativas, sin orden de mejora."] = "One of several alternatives, not ranked.",
    ["Mayús: comparar con lo equipado · Mayús + clic: enlazar"] = "Shift: compare with equipped · Shift + click: link",
    ["nivel de objeto "] = "item level ", ["Nivel requerido "] = "Required level ",
  })
end
