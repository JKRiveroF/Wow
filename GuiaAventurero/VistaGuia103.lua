-- VistaGuia103.lua (10.2.4): la pestaña Guía con la ficha de Mazmorras y bandas.
--  · Arriba, solo lo que toca ahora, con Llévame y el avance de la ruta.
--  · Pasos: coger, hacer y entregar en filas con su flecha. Después: lo que viene y las opcionales cercanas.
--  · Subir de nivel: solo si te falta nivel para seguir. Al 60, los objetivos con su barra.
--  · Más: antes de salir de la zona, la parada del poblado, los materiales y todas las secciones de la ruta. Al 60, cómo va tu personaje.
-- No cambia la ruta, los pasos ni lo guardado: solo cómo se ven. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 then return end
local C, L = GL.colores, GL.L
local V = GL.V103
local T = V.T
local function DB() return GuiaAventureroDB or {} end
local function I(n) return "Interface\\Icons\\" .. n end
local FLECHA = GL.Icono("→", 240, 235, 255) .. "  "
local ICONO = { A = "Interface\\GossipFrame\\AvailableQuestIcon", C = "Interface\\Icons\\INV_Sword_04",
  T = "Interface\\GossipFrame\\ActiveQuestIcon", IR = "Interface\\Icons\\INV_Misc_Map_01" }
local GRANDE = { A = "Interface\\Icons\\INV_Letter_15", C = "Interface\\Icons\\INV_Sword_04",
  T = "Interface\\Icons\\INV_Letter_16", IR = "Interface\\Icons\\INV_Misc_Map_01" }
local ENTERO = { 0, 1, 0, 1 }
local QUE = { A = T("Coger", "Accept"), C = T("Hacer", "Do"), T = T("Entregar", "Turn in"), IR = T("Ir", "Go") }
local COLQ = { A = "|cffffd100", C = "|cff5ab4ff", T = "|cff4ade80", IR = "|cffd0d2dc" }

local function Zona(d)
  if not d then return nil end
  local z = d.z and (GL.ZonaDestinoGuiaR11 and GL.ZonaDestinoGuiaR11(d) or d.z) or ""
  if d.x and d.y then z = z .. string.format(" %.1f, %.1f", d.x, d.y) end
  return z ~= "" and z or nil
end
local function Metros(d) return d and GL.MetrosDestino and GL.MetrosDestino(d) or nil end
local function Porcentaje()
  local ok, h, n = pcall(GL.PasosHechos)
  if ok and type(h) == "number" and type(n) == "number" and n > 0 then return h, n end
end
local function N60() local N = GL.N60; return N and N.Estado and N.Estado() ~= "leveo" and N or nil end
local function PanelN60() local N = N60(); return N and N.Estado() ~= "ruta60" and N or nil end
local function FaltaNivel() return GL._farmeo and GL._farmeo.Corto() and true or false end
local pedirNivel = false

-- La misión del destino de la flecha; si no hay, la primera que falte
local function Actual(paso)
  local lista, sueltos = GL.TarjetasDelPaso(paso)
  local d = GL.DestinoActual and GL.DestinoActual()
  local elegida
  for _, t in ipairs(lista) do
    if d and d.q and tonumber(d.q) == tonumber(t.q) and GL._LoQueToca(t, paso) ~= "ENTREGADA" then elegida = t end
  end
  local suelto
  for _, e in ipairs(sueltos) do if d and e.d == d then suelto = e end end
  if not elegida and not suelto then
    for _, t in ipairs(lista) do if not elegida and GL._LoQueToca(t, paso) ~= "ENTREGADA" then elegida = t end end
  end
  return lista, sueltos, elegida, suelto or (not elegida and sueltos[1]) or nil, d
end

local function Seguir(r)   -- como pulsar la fila de siempre
  if GL._LlevarFila then GL._LlevarFila(r) end
end
local function PonerFlecha()
  if DB().flecha == false and GL.ui.botonFlecha then GL.ui.botonFlecha:Click() end
end

------------------------------------------------------------------------
-- Ficha
------------------------------------------------------------------------
local ICONO60 = { reputacion = "Interface\\Icons\\INV_BannerPVP_02", oro = "Interface\\Icons\\INV_Misc_Coin_02",
  objeto = "Interface\\Icons\\INV_Chest_Cloth_17", profesion = "Interface\\Icons\\Trade_Engineering", otro = "Interface\\Icons\\INV_Misc_Note_01" }
local TIPO60 = { reputacion = T("Reputación", "Reputation"), oro = T("Oro", "Gold"), objeto = T("Equipo", "Gear"),
  profesion = T("Profesión", "Profession"), otro = T("Objetivo", "Goal") }
local function Icono60(o)
  if o.tipo == "profesion" then
    for _, p in ipairs((GL.RUTA and GL.RUTA.profesiones) or {}) do if p.skill == o.skill and p.icono then return p.icono end end
  elseif o.tipo == "objeto" and o.id then
    local f = GetItemIcon or (C_Item and C_Item.GetItemIconByID)
    local ok, i = pcall(f or function() end, o.id)
    if ok and i then return i end
  end
  return ICONO60[o.tipo] or ICONO60.otro
end
local function Abrir60(o)
  if o.tipo == "reputacion" then
    if GL.AbrirReputacion103 then GL.AbrirReputacion103(o.id) else GL.AbrirModo("reputacion") end
  elseif o.tipo == "profesion" then
    if not (GL.AbrirProfesion976 and o.skill and GL.AbrirProfesion976(o.skill)) then GL.AbrirModo("oficios") end
  elseif o.tipo == "oro" then GL.AbrirModo("oro")
  elseif o.tipo == "objeto" then GL.AbrirEquipo103("plan") end
end

local function Ficha(v)
  local N = PanelN60()
  if N then
    local O = N.Obj
    local o = O and O.Activo()
    if not o then
      return { icono = "Interface\\Icons\\INV_Misc_Map_01", titulo = T("Nivel 60", "Level 60"), info = T("Elige un objetivo de la lista", "Pick a goal from the list"),
        gris = T("Salen de tu personaje: reputaciones, profesiones y oro.", "They come from your character: reputations, professions and gold.") }
    end
    local p = O.Progreso(o)
    local f = { icono = Icono60(o), titulo = O.Titulo(o), info = C.AMARILLO .. TIPO60[o.tipo] .. C.FIN, gris = p.texto, objeto = o.tipo == "objeto" and o.id or nil,
      barra = p.frac and { p.frac, 1, GL.COLOR.verde } or nil }
    if o.tipo == "otro" then f.boton = { T("Marcar como hecho", "Mark as done"), function() O.MarcarHecho() end }
    else f.boton = { FLECHA .. T("Ver cómo", "Show me how"), function() Abrir60(o) end } end
    f.boton2 = { T("Quitar", "Remove"), function() O.Quitar() end, T("Quita este objetivo de la lista. No cambia nada del juego.", "Removes this goal from the list. Nothing in the game changes.") }
    f.reparto = 0.3
    return f
  end
  local s, paso = GL.PasoActual()
  if not paso then return nil end
  local _, _, t, suelto, d = Actual(paso)
  local h, n = Porcentaje()
  local tramo = GL.TramoActual()
  local niveles = GL.TituloTramo(tramo or s) or ""
  local avance = (GL.TextoContador and GL.TextoContador() or ""):gsub("^%l", string.upper) .. (h and ("  ·  " .. math.floor(h * 100 / n) .. T(" % de la ruta", "% of the route")) or "")
  local tipo, sitio, titulo = "IR", d, nil
  if t then
    local que, r = GL._LoQueToca(t, paso)
    tipo = que == "ENTREGADA" and "T" or que
    sitio = (r and r.d) or d
    titulo = t.nombre
  elseif suelto then sitio, titulo = suelto.d, suelto.d.n end
  if not titulo then
    local ok, _, ti = pcall(GL.TipoPaso, paso)
    titulo = ok and ti and ti.n or niveles
  end
  local desvio = GL.DesvioActual and GL.DesvioActual()
  local lejos = Metros(sitio)
  local nivelNum = niveles:match("%d+.-%d+")
  local icono = GRANDE[tipo]
  if tipo == "IR" then local ok, _, ti = pcall(GL.TipoPaso, paso); if ok and ti and ti.icono and ti.icono:find("Icons") then icono = ti.icono end end
  return { icono = icono, titulo = titulo,
    info = C.AMARILLO .. (nivelNum or niveles) .. C.FIN .. "  ·  " .. ((sitio and (Zona(sitio) or "")) or ""),
    gris = desvio and (T("La flecha va a: ", "The arrow points to: ") .. tostring(desvio.n)) or avance,
    ayudaTitulo = titulo, ayudaTexto = GL.TextoConAviso and V.Limpio(GL.TextoConAviso(paso)) or nil,
    boton = sitio and { FLECHA .. (desvio and T("Volver a mi paso", "Resume guide") or T("Llévame", "Take me")) .. (lejos and ("  ·  " .. lejos) or ""),
      function()
        PonerFlecha()
        if desvio then GL.SeguirDesvio(nil)
        elseif t then local _, r = GL._LoQueToca(t, paso); if r then Seguir(r) end
        elseif suelto then Seguir(suelto) end
      end } or { T("Sin destino en este paso", "No destination in this step"), function() end, nil, nil, true },
    barra = h and { h, n } or nil }
end

------------------------------------------------------------------------
-- Pestañas
------------------------------------------------------------------------
local function Aviso(v, c)   -- te has desviado / otro continente: lo mismo que dice la Guía de siempre
  local a = GL.ui and GL.ui.aviso
  if not (a and a:IsShown()) then return end
  local texto = a.texto:GetText()
  if not texto or texto == "" then return end
  c:Hueco(4)
  c:Grupo(T("Cómo llegar", "How to get there"))
  c:Parrafo(texto)
  if a.btnRetomar and a.btnRetomar:IsShown() then
    c:Botones({ { FLECHA .. T("Retomar aquí", "Resume here"), function() a.btnRetomar:Click() end, nil, nil, "accion" },
      { T("Seguir con mi paso", "Keep my step"), function() GL.ui.zonaDescartada = GL.ZonaTextoR14 and GL.ZonaTextoR14(GetZoneText) or nil; v.Refrescar() end } })
  end
end

local function Enlazar(r) return r and r.d and r.d.q and function() if GL.EnlazarMision then GL.EnlazarMision(r.d) end end or nil end
local function FilaPaso(c, r, destino)
  local sitio = r.d or r.sitio
  local lejos = not r.hecho and Metros(r.d)
  local activa = not r.hecho and destino ~= nil and r.d == destino
  c:Fila({ icono = ICONO[r.k], coords = r.k ~= "C" and r.k ~= "IR" and ENTERO or nil, ladoIcono = 22, gris = r.hecho, sello = r.hecho and "hecho" or nil,
    nombre = (r.hecho and C.GRIS or COLQ[r.k]) .. QUE[r.k] .. C.FIN .. " " .. (r.hecho and C.GRIS or C.BLANCO) .. V.Limpio(r.que or "") .. C.FIN,
    detalle = (Zona(sitio) or "") .. ((r.mas and r.mas > 0) and ("  (+" .. r.mas .. T(" sitios)", " places)")) or "") .. (r.despues and T("  ·  más adelante", "  ·  later on") or ""),
    dato = lejos and (C.GRIS .. lejos .. C.FIN) or nil, activa = activa, hueco = true, ver = activa,
    accion = r.d and not r.hecho and function() PonerFlecha(); Seguir(r); end or nil, enlace = Enlazar(r),
    alPulsar = function() if r.d and not r.hecho then PonerFlecha(); Seguir(r) end end,
    ayudaTitulo = QUE[r.k] .. ": " .. V.Limpio(r.que or ""),
    ayudaTexto = (Zona(sitio) or "") .. T("\nPulsa para que la flecha vaya allí. Mayús+clic: enlazar la misión en el chat.", "\nClick to point the arrow there. Shift+click: link the quest in chat.") })
end
local function Objetivos(c, q)
  if not (q and C_QuestLog and C_QuestLog.GetQuestObjectives and GL.MisionEnDiario and GL.MisionEnDiario(q)) then return end
  local ok, lista = pcall(C_QuestLog.GetQuestObjectives, q)
  if not ok or type(lista) ~= "table" then return end
  for _, o in ipairs(lista) do
    local texto, h, n = GL.Seguro(o.text), tonumber(GL.Seguro(o.numFulfilled)), tonumber(GL.Seguro(o.numRequired))
    if type(texto) == "string" and texto ~= "" and h and n and n > 0 then
      texto = texto:gsub("^%s*%d+%s*/%s*%d+%s*", ""):gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", "")
      c:Fila({ nombre = (h >= n and C.GRIS or C.BLANCO) .. texto .. C.FIN, sangria = 34, alto = 24, hueco = true,
        dato = (h >= n and C.VERDE or C.AMARILLO) .. h .. " / " .. n .. C.FIN, barra = { h, n, h >= n and GL.COLOR.verde or GL.COLOR.acento } })
    end
  end
end

local Recalcular
local function Pasos(v, c)
  Recalcular(v, c)
  local _, paso = GL.PasoActual()
  if not paso then return end
  local lista, sueltos, actual, _, destino = Actual(paso)
  if paso.avisoItinerario or paso.espera or paso.noAplicableR5 then end   -- el aviso va en el texto del paso
  for _, t in ipairs(lista) do
    local filas = GL.FilasMision103(t, paso.t)
    local hechos = 0
    for _, r in ipairs(filas) do if r.hecho then hechos = hechos + 1 end end
    local abierta = #lista == 1 or v.s.abierta == t.q or (v.s.abierta == nil and t == actual)
    if #lista > 1 then
      local tipo = GL._LoQueToca(t, paso)
      local etiqueta = GL.EtiquetaMision and tipo ~= "ENTREGADA" and GL.EtiquetaMision(t.q) or ""
      c:Grupo((tipo == "ENTREGADA" and C.VERDE or C.AMARILLO) .. (t.nombre or T("Misión", "Quest")) .. C.FIN .. etiqueta,
        tipo == "ENTREGADA" and (C.VERDE .. T("Entregada", "Done") .. C.FIN) or (C.GRIS .. hechos .. "/3  " .. (abierta and "–" or "+") .. C.FIN),
        function() v.s.abierta = abierta and 0 or t.q; v.Refrescar() end, nil, nil, nil, tipo == "ENTREGADA" and "Interface\\RaidFrame\\ReadyCheck-Ready" or I("INV_Misc_Note_01"))
    end
    if abierta then
      for _, r in ipairs(filas) do
        FilaPaso(c, r, destino)
        if r.k == "C" and not r.hecho and filas[1].hecho then Objetivos(c, t.q) end
      end
    end
  end
  if #sueltos > 0 then
    if #lista > 0 then c:Grupo(T("Además", "Also")) end
    for _, e in ipairs(sueltos) do
      local hecho = GL.DestinoHecho(e.d) == true
      FilaPaso(c, { k = "IR", d = e.d, i = e.i, hecho = hecho, que = tostring(e.d.n or "") }, destino)
    end
  end
  Aviso(v, c)
  local texto = GL.TextoConAviso and GL.TextoConAviso(paso)
  if texto and texto ~= "" then
    c:Hueco(4)
    c:Grupo(T("Qué hacer", "What to do"), nil, nil, nil, nil, nil, I("INV_Misc_Note_01"))
    texto = GL.Colorear(texto)
    if GL.Resaltar then local ok, r = pcall(GL.Resaltar, texto, paso); if ok and type(r) == "string" then texto = r end end   -- PNJ, lugares y acciones con color
    c:Parrafo(texto)
  end
  local nota = DB().notas and DB().notas[tostring(DB().seccion) .. ":" .. tostring(DB().paso)]
  if nota and nota ~= "" then c:Parrafo(C.AMARILLO .. T("Tu nota: ", "Your note: ") .. C.FIN .. nota) end
end

local function Opcionales()
  if DB().estiloRuta == "rapida" or (GL.ProteccionUrgenteR51 and GL.ProteccionUrgenteR51()) then return {} end
  local ok, l = pcall(GL._opcionales)
  return ok and type(l) == "table" and l or {}
end
local function Despues(v, c)
  local prox = v.proximos or {}
  c:Grupo(T("Sigue tu ruta", "Next on your route"))
  if #prox == 0 then c:Parrafo(C.GRIS .. T("No queda nada más en la ruta.", "Nothing else left on the route.") .. C.FIN) end
  for i, x in ipairs(prox) do
    local tipo, ti = GL.TipoPaso(x.paso)
    local d = x.paso.wp and x.paso.wp[1]
    local entero = ti.icono:find("GossipFrame") and ENTERO or nil
    c:Fila({ icono = ti.icono, coords = entero, ladoIcono = 22, nombre = GL.CortoPaso103(x.paso, 90), detalle = Zona(d) or ti.n,
      destino = d and d.m and d or nil, hueco = true, ayudaTitulo = ti.n, ayudaTexto = V.Limpio(x.paso.t), dato = nil })
  end
  local op = v.opcionales or {}
  if #op > 0 then
    c:Hueco(4)
    c:Grupo(T("Opcionales cerca de ti", "Optional quests near you"), C.GRIS .. #op .. C.FIN)
    for i = 1, math.min(#op, 12) do
      local o = op[i]
      local nombre = o.mazmorra and o.mq.n or o.o.n
      local nivel = o.mazmorra and (o.mazmorra.min .. "-" .. o.mazmorra.max) or tostring(o.o.nivel or "?")
      local lo, hi = tonumber((nivel:match("^%d+"))), tonumber((nivel:match("%d+$")))
      local pnj = not o.mazmorra and GL._PartirDestino and select(2, GL._PartirDestino(o.w.n))
      c:Fila({ icono = o.w and ICONO[o.w.a] or ICONO.A, coords = o.w and o.w.a == "C" and nil or ENTERO, ladoIcono = 20, nombre = nombre .. (GL.EtiquetaMision and GL.EtiquetaMision(o.q) or ""),
        detalle = o.mazmorra and o.mazmorra.n or ((pnj and (pnj .. "  ·  ") or "") .. (o.w.z or "") .. ((o.dist and ("  ·  " .. (Metros(o.w) or ""))) or "")),
        dato = GL.ColorNivel103(lo, hi) .. nivel .. C.FIN,
        accion = function() if o.mazmorra then GL.AbrirMazmorra(o.mazmorra.n) else PonerFlecha(); GL.SeguirDesvio(o.w) end end,
        alPulsar = function(_, boton)
          if boton == "RightButton" then
            local db = DB(); db.opcNo = type(db.opcNo) == "table" and db.opcNo or {}; db.opcNo[o.q] = true
            if type(db.opcAnadidas) == "table" then db.opcAnadidas[o.q] = nil end
            GL.Refrescar(); return
          end
          if o.mazmorra then GL.AbrirMazmorra(o.mazmorra.n) else PonerFlecha(); GL.SeguirDesvio(o.w) end
        end,
        ayudaTitulo = nombre, ayudaTexto = T("Clic: la flecha te lleva allí sin cambiar de paso. Clic derecho: no volver a enseñarla.", "Click: the arrow takes you there without changing step. Right-click: never show it again.") })
    end
  end
end

local function Nivel(v, c)
  local sitios = GL.SitiosFarmeo and GL.SitiosFarmeo(8) or {}
  local tramo = GL.TramoActual()
  local nivel = GL.NivelJugadorR14 and GL.NivelJugadorR14() or UnitLevel("player")
  local falta = tramo and tramo.min and tramo.min - (nivel or 0) or 0
  if falta > 0 then
    c:Grupo(falta == 1 and T("Te falta 1 nivel para seguir la ruta", "1 level to go before the route continues")
      or (T("Te faltan ", "") .. falta .. T(" niveles para seguir la ruta", " levels to go before the route continues")), T("Nivel ", "Level ") .. tostring(nivel), nil, nil, nil, nil, I("Ability_DualWield"))
  else c:Grupo(T("Enemigos de tu nivel", "Enemies of your level"), T("Nivel ", "Level ") .. tostring(nivel)) end
  if #sitios == 0 then c:Parrafo(C.GRIS .. T("No hay sitios apuntados para tu nivel.", "No spots listed for your level.") .. C.FIN) end
  for _, x in ipairs(sitios) do
    c:Fila({ icono = "Interface\\Icons\\INV_Sword_04", ladoIcono = 24, nombre = x.s[7], detalle = Zona(x.d), destino = x.d,
      dato = GL.ColorNivel103(x.s[1], x.s[2]) .. x.s[1] .. "-" .. x.s[2] .. C.FIN,
      alPulsar = function() PonerFlecha(); V.Viajar(x.d) end })
  end
  c:Parrafo(C.GRIS .. T("También valen las misiones opcionales y las mazmorras de tu nivel.", "Optional quests and dungeons of your level also help.") .. C.FIN)
  c:Botones({ { T("Ver mazmorras", "View dungeons"), function() GL.AbrirModo("mazmorras") end } })
end

local function Objetivos60(v, c)
  local N = N60()
  local O = N and N.Obj
  if not O then return end
  local activo, idActivo = O.Activo()
  local nivel = T("Nivel ", "Level ") .. tostring(UnitLevel("player") or 60)
  local function Barra(p) return p.frac and { p.frac, 1, GL.COLOR.verde } or nil end
  local function Corto(o, p)
    if o.tipo == "oro" then local m = GetMoney and tonumber(GL.Seguro(GetMoney())); return m and (math.floor(m / 10000) .. " / " .. math.floor(o.meta / 10000)) or "" end
    if o.tipo == "profesion" then return (p.texto or ""):match("^%d+/%d+") or "" end
    if p.falta then return "–" .. GL.FormatoMiles(p.falta) end
    return ""
  end
  local pend = O.Pendientes()
  c:Grupo(T("Tus objetivos", "Your goals"), nivel)
  if #pend == 0 then c:Parrafo(C.GRIS .. T("Aún no has elegido ninguno. Pulsa uno de la lista de abajo.", "None picked yet. Click one from the list below.") .. C.FIN) end
  for _, x in ipairs(pend) do
    local p = O.Progreso(x.o)
    c:Fila({ icono = Icono60(x.o), nombre = O.Titulo(x.o), detalle = TIPO60[x.o.tipo], dato = C.AMARILLO .. Corto(x.o, p) .. C.FIN, barra = Barra(p),
      activa = x.id == idActivo, objeto = x.o.tipo == "objeto" and x.o.id or nil, ayudaTexto = p.texto,
      alPulsar = function() O.Fijar(x.id); GL.Refrescar() end, accion = x.o.tipo ~= "otro" and function() O.Fijar(x.id); Abrir60(x.o) end or nil, hueco = true,
      ayudaBoton = T("Ver cómo", "Show me how") })
  end
  local sug = O.Sugerencias(6)
  if #sug > 0 then
    c:Hueco(4)
    c:Grupo(T("Puedes empezar", "You could start"))
    for _, x in ipairs(sug) do
      local p = O.Progreso(x.o)
      c:Fila({ icono = Icono60(x.o), nombre = O.Titulo(x.o), detalle = TIPO60[x.o.tipo], dato = C.GRIS .. Corto(x.o, p) .. C.FIN, barra = Barra(p),
        etiqueta = T("Elegir", "Pick"), accion = function() O.Anadir(x.o, true); GL.Refrescar() end, ayudaTexto = p.texto })
    end
  end
  c:Hueco(4)
  c:Botones({ { T("Seguir la ruta de leveo", "Follow the leveling route"), function() N.PonerModo("ruta") end, nil,
    T("Vuelve a la guía de leveo para terminar las misiones que te queden. Tu progreso no cambia.", "Back to the leveling guide to finish the quests you have left. Your progress does not change.") } })
end

------------------------------------------------------------------------
-- Más
------------------------------------------------------------------------
local abiertos = { secciones = true }
local function Plegable(v, c, clave, nombre, dato, icono)
  local ver = abiertos[clave]
  c:Grupo(nombre, (dato and (dato .. "   ") or "") .. GL.TonoTexto103() .. (ver and "–" or "+") .. C.FIN, function() abiertos[clave] = not abiertos[clave]; v.Refrescar() end, nil, nil, nil, icono)
  return ver
end
-- Cambiar de paso porque ya lo has hecho, has subido de nivel o has muerto varias veces: lo decides aquí
function Recalcular(v, c)
  local Q = GL._recalcular
  local p = Q and Q.Pendiente and Q.Pendiente()
  if not p then return end
  c:Grupo(p.hecho and T("Ruta recalculada", "Route recalculated") or T("¿Cambio de paso?", "Change step?"), nil, nil, nil, nil, nil, I("INV_Misc_PocketWatch_01"))
  c:Parrafo(p.texto)
  if p.hecho then c:Botones({ { T("Vale", "OK"), function() Q.Olvidar(); v.Refrescar() end }, { T("Deshacer", "Undo"), function() Q.Deshacer(); v.Refrescar() end } })
  else c:Botones({ { T("Cambiar de paso", "Change step"), function() Q.Confirmar(p); v.Refrescar() end, nil, nil, "accion" }, { T("Seguir aquí", "Stay here"), function() Q.Rechazar(p); v.Refrescar() end } }) end
  c:Hueco(4)
end
local function Preparar(v, c)
  local p = GL.ui.prepForzada and GL._prep103
  if not p then return end
  c:Grupo(T("Antes de salir de ", "Before leaving ") .. tostring(p.zona), nil, nil, nil, nil, { T("Entendido", "Got it"), function() GL.CerrarPreparacion103(); v.Refrescar() end }, I("INV_Misc_Bag_10"))
  for _, l in ipairs(p.lineas) do
    local texto = tostring(l[1] or "")
    local m = V.Limpio(texto):lower()
    local ico = (m:find("comida") or m:find("food")) and "INV_Misc_Food_15" or (m:find("poci") or m:find("potion")) and "INV_Potion_54" or (m:find("hechizo") or m:find("spell")) and "INV_Misc_Book_09"
      or (m:find("equipo") or m:find("repara") or m:find("gear") or m:find("repair")) and "Trade_BlackSmithing" or (m:find("munici") or m:find("ammo")) and "INV_Ammo_Arrow_02" or (m:find("bolsas") or m:find("bags")) and "INV_Misc_Bag_10" or "INV_Misc_Note_01"
    c:Fila({ icono = I(ico), ladoIcono = 22, alto = 30, nombre = texto, destino = l[2], ayudaTexto = "" })
  end
  c:Hueco(4)
end
local function Parada(v, c, materiales)
  local ok, a = pcall(GL.ParadaRutaR17 or function() end, materiales)
  if not ok or not a then return end
  local filas = {}
  local function Lista(l) local t = {}; for i = 1, math.min(#l, 3) do t[i] = l[i] end; return table.concat(t, ", ") .. (#l > 3 and (" +" .. #l - 3) or "") end
  if #a.entregar > 0 then filas[#filas + 1] = { "Interface\\GossipFrame\\ActiveQuestIcon", T("Entrega ", "Turn in ") .. #a.entregar, Lista(a.entregar), true } end
  if #a.aceptar > 0 then filas[#filas + 1] = { "Interface\\GossipFrame\\AvailableQuestIcon", T("Recoge ", "Accept ") .. #a.aceptar, Lista(a.aceptar), true } end
  if a.banco > 0 then filas[#filas + 1] = { I("INV_Misc_Coin_02"), T("Pasa por el banco", "Visit the bank"), T("Mira abajo qué guardar y qué sacar", "See below what to store and take") } end
  if a.instructor then filas[#filas + 1] = { I("INV_Misc_Book_09"), T("Instructor de clase", "Class trainer"), tostring(a.instructor.nombre) .. "  ·  " .. a.instructor.n .. T(" hechizos", " spells") } end
  if a.durabilidad then filas[#filas + 1] = { I("Trade_BlackSmithing"), T("Repara tu equipo", "Repair your gear"), T("Una pieza está al ", "An item is at ") .. a.durabilidad .. " %" } end
  if a.vuelo then filas[#filas + 1] = { I("Ability_Mount_WhiteTiger"), T("Punto de vuelo", "Flight point"), tostring((GL.ingles and a.vuelo.ing) or a.vuelo.n) } end
  if #filas == 0 then return end
  if Plegable(v, c, "parada", T("Aprovecha la parada: ", "While you are in ") .. tostring(a.ciudad), #filas, I("INV_Misc_Rune_01")) then
    for _, f in ipairs(filas) do c:Fila({ icono = f[1], coords = f[4] and ENTERO or nil, ladoIcono = 24, nombre = f[2], detalle = f[3] }) end
  end
  c:Hueco(3)
end
local function Materiales(v, c, lista)
  if not (type(lista) == "table" and #lista > 0) then return end
  local r = GL.QoL and GL.QoL.ResumenMateriales and GL.QoL.ResumenMateriales(lista)
  local dato = r and (r.faltan > 0 and (C.AMARILLO .. T("te faltan ", "missing ") .. r.faltan .. C.FIN) or r.desconocidos == 0 and (C.VERDE .. T("lo tienes todo", "all set") .. C.FIN)) or #lista
  if Plegable(v, c, "materiales", T("Guarda para tus misiones", "Keep for your quests"), dato, I("INV_Fabric_Linen_01")) then
    for _, a in ipairs(lista) do
      local tengo = (tonumber(a.bolsas) or 0) + (tonumber(a.banco) or 0)
      local total = tonumber(a.total) or 1
      local mis = {}
      for _, m in ipairs(a.misiones or {}) do mis[#mis + 1] = tostring(m.nombre) end
      local que = (tonumber(a.retirar) or 0) > 0 and (T("Saca del banco ", "Take from the bank ") .. a.retirar) or (tonumber(a.depositar) or 0) > 0 and (T("Guarda en el banco ", "Store in the bank ") .. a.depositar)
        or tengo >= total and T("No lo vendas", "Do not sell it") or a.bolsas == nil and T("Mira tus bolsas", "Check your bags") or (T("Te faltan ", "Missing ") .. (total - tengo))
      c:Fila({ icono = V.IconoObjeto(a.id) or I("INV_Misc_QuestionMark"), objeto = a.id, gris = tengo == 0, sello = tengo >= total and "hecho" or nil, nombre = tostring(a.nombre),
        detalle = que .. C.GRIS .. "  ·  " .. T("nivel ", "level ") .. tostring(a.nivel or "?") .. C.FIN, dato = (tengo >= total and C.VERDE or C.AMARILLO) .. math.min(tengo, total) .. " / " .. total .. C.FIN,
        barra = { tengo, total, tengo >= total and GL.COLOR.verde or GL.COLOR.acento }, ayudaTexto = #mis > 0 and (T("Para: ", "For: ") .. table.concat(mis, ", ")) or nil })
    end
  end
  c:Hueco(3)
end
local function Secciones(v, c)
  local R = GL.RUTA
  if not (R and R.secciones) then return end
  local _, actual = GL.TramoActual()
  if not Plegable(v, c, "secciones", T("Toda la ruta", "The whole route"), (actual or "?") .. "/" .. #R.secciones, I("INV_Misc_Map_01")) then return end
  local nivel = GL.NivelJugadorR14 and GL.NivelJugadorR14()
  for n, s in ipairs(R.secciones) do
    local h, t
    if GL.HechosSeccionItinerario then h, t = GL.HechosSeccionItinerario(n) end
    if not h and GL.HechosSeccion103 then h, t = GL.HechosSeccion103(n) end
    local ok, zonas = pcall(GL.ZonasTramo, n)
    local nombres = {}
    for _, z in ipairs(ok and type(zonas) == "table" and zonas or {}) do nombres[#nombres + 1] = type(z) == "table" and tostring(z.n or z[1] or "") or tostring(z) end
    local hecha = h and t and t > 0 and h >= t
    c:Fila({ icono = I(n == actual and "INV_Misc_Map_01" or "INV_Misc_Map02"), ladoIcono = 26, gris = not hecha and n ~= actual and (s.min or 0) > (nivel or 60), sello = hecha and "hecho" or nil,
      nombre = GL.ColorNivel103(s.min, s.max, nivel) .. GL.TituloTramo(s) .. C.FIN, detalle = table.concat(nombres, " · "), activa = n == actual,
      dato = h and t and ((hecha and C.VERDE or C.GRIS) .. h .. "/" .. t .. C.FIN) or nil, barra = h and t and t > 0 and { h, t, hecha and GL.COLOR.verde or GL.COLOR.acento } or nil,
      etiqueta = T("Ver", "View"), accion = function() GL.VistaPrevia(n) end, ayudaBoton = T("Ver esta sección", "View this section"), ayudaBotonTexto = T("Qué trae, cuánto dura y un botón para ir a ella.", "What is in it, how long it takes and a button to go there."),
      alPulsar = function() GL.VistaPrevia(n) end })
  end
end
-- Al 60: cómo va tu personaje, una fila por cosa con su icono
local ICO60 = { EQUIPO = "INV_Chest_Plate06", HECHIZOS = "INV_Misc_Book_09", TALENTOS = "Ability_Marksmanship", CLASE = "INV_Misc_Note_01", ["COLECCIÓN"] = "INV_Misc_Orb_01", CUENTA = "INV_Misc_GroupLooking", ORO = "INV_Misc_Coin_02" }
local BAJAS = { ["Á"] = "á", ["É"] = "é", ["Í"] = "í", ["Ó"] = "ó", ["Ú"] = "ú", ["Ñ"] = "ñ" }
local function Titulo(t)   -- «COLECCIÓN» -> «Colección»
  if t:find("%l") then return t end
  return (t:sub(1, 1) .. t:sub(2):lower():gsub("[\195][\129-\154]", BAJAS))
end
local function Personaje60(v, c)
  local N = N60()
  local function Poner(clave, nombre, modulo, icono)
    local ok, filas = pcall(modulo and modulo.Filas or function() return {} end)
    if not ok then GL.Fallo("guia60 " .. clave, filas); return end
    if type(filas) ~= "table" or #filas == 0 then return end
    if abiertos[clave] == nil then abiertos[clave] = true end
    if Plegable(v, c, clave, nombre, nil, I(icono)) then
      for _, x in ipairs(filas) do
        local etq = V.Limpio(x.etiqueta or "")
        local ico
        for k, i in pairs(ICO60) do if etq == L(k) or etq == k then ico = i end end
        local skill
        for _, p in ipairs((GL.RUTA and GL.RUTA.profesiones) or {}) do if p.icono and etq:lower():find((p.nombre or "\0"):lower(), 1, true) then skill = p.icono end end
        local fijar = x.fijar or x.accion2
        local texto = tostring(x.texto or ""):gsub("\n.*", "")
        texto = texto:gsub(L" · plantillas PvE/PvP: pendientes de fuente verificada|r", "|r"):gsub(L" (lista orientativa de Classic)", "")
        local titulo = Titulo(etq)
        c:Fila({ icono = skill or I(ico or icono), ladoIcono = 26, nombre = titulo, detalle = texto, ayudaTitulo = titulo, ayudaTexto = x.texto,
          accion = x.accion, alPulsar = x.accion, ayudaBoton = T("Ver", "View"), accion2 = fijar and function() fijar(); GL.Refrescar() end or nil, etiqueta2 = fijar and "+" or nil,
          ayuda2 = T("Ponerlo en tus objetivos", "Add to your goals"), ayuda2Texto = x.ayuda2 })
      end
    end
    c:Hueco(3)
  end
  Poner("personaje", T("Tu personaje", "Your character"), N.Personaje, "INV_Chest_Plate06")
  Poner("profesiones", T("Tus profesiones", "Your professions"), N.Profesiones, "Trade_Engineering")
  Poner("oro", T("Oro, cuenta y colección", "Gold, account and collection"), N.Oro, "INV_Misc_Coin_02")
end
local function Mas(v, c)
  Preparar(v, c)
  if PanelN60() then if not v.visto60 then v.visto60 = true; abiertos.secciones = false end; Personaje60(v, c); Secciones(v, c); return end
  local ok, materiales = pcall(GL.MaterialesRutaR3 or function() end)
  materiales = ok and type(materiales) == "table" and materiales or {}
  Parada(v, c, materiales)
  Materiales(v, c, materiales)
  Secciones(v, c)
end

------------------------------------------------------------------------
local AHORA = { "ahora", T("Ahora", "Now"), T("Qué te conviene ahora y por qué, tus favoritos y el resumen de la última mazmorra", "What to do now and why, your favorites and the summary of your last dungeon") }
GL.PonerVista103("guia", {
  escala = function() return DB().tamTexto end,   -- «Tamaño del texto del paso»
  crear = function(v)   -- el comparador de Equipo avanza por trozos; aquí solo mientras miras «Ahora»
    v.panel:HookScript("OnUpdate", function() if v.s.tab == "ahora" and GL.AvanzarMejoras103 then GL.AvanzarMejoras103() end end)
  end,
  antes = function(v)
    -- la Guía de siempre se calcula igual (avisos de zona, desvíos, cambio de paso); aquí solo se pinta de otra forma
    if v.refrescarBase then
      local ok, err = pcall(v.refrescarBase)
      if not ok then GL.Fallo("guia", err) end
    end
    local clave = tostring(DB().seccion) .. ":" .. tostring(DB().paso)
    if v.clave ~= clave then v.clave, v.s.abierta, v.s.px = clave, nil, {} end
    if GL.ui.prepForzada and not v.prep then v.prep = true; v.s.tab = "mas" elseif not GL.ui.prepForzada then v.prep = nil end
    if GL.resumenNuevo103 then GL.resumenNuevo103 = nil; v.s.tab = "ahora"; v.s.px.ahora = 0 end   -- acabas de salir de una mazmorra
    if pedirNivel then pedirNivel = false; v.s.tab = "nivel"; v.verNivel = true end
    if not PanelN60() then
      local ok, l = pcall(GL.ProximosPasos, 4)
      v.proximos = ok and l or {}
      v.opcionales = Opcionales()
      if v.s.tab == nil and FaltaNivel() then v.s.tab = "nivel" end
    end
  end,
  ficha = Ficha,
  tabs = function(v)
    if PanelN60() then return { { "objetivos", T("Objetivos", "Goals") }, AHORA, { "mas", T("Más", "More"), T("Cómo van tu equipo, tus hechizos, tus profesiones y tu oro", "How your gear, spells, professions and gold are doing") } } end
    local _, paso = GL.PasoActual()
    local n = 0
    if paso then
      local l, s = GL.TarjetasDelPaso(paso)
      n = #l * 3 + #s
    end
    local r = { { "pasos", T("Pasos", "Steps") .. (n > 0 and (" " .. n) or "") }, { "despues", T("Después ", "Next ") .. #(v.proximos or {}) + #(v.opcionales or {}) } }
    r[3] = AHORA
    if FaltaNivel() or v.verNivel then r[4] = { "nivel", T("Subir de nivel", "Level up") } end
    r[#r + 1] = { "mas", T("Más", "More"), T("Toda la ruta por secciones, los materiales que guardar y qué hacer en el poblado", "The whole route by sections, the materials to keep and what to do in town") }
    return r
  end,
  cuerpo = function(v, c, tab)
    if tab == "pasos" then Pasos(v, c) elseif tab == "despues" then Despues(v, c) elseif tab == "nivel" then Nivel(v, c)
    elseif tab == "objetivos" then Objetivos60(v, c) elseif tab == "ahora" then GL.PintarAhora103(c) elseif tab == "mas" then Mas(v, c) end
  end,
  pie = function(v)
    if PanelN60() then return nil end
    return { { T("Paso anterior", "Previous step"), function() GL.Anterior() end, T("Vuelve al paso anterior.", "Back to the previous step.") },
      { T("Mi nivel", "My level"), function() GL.IrAMiNivel() end, T("Si te pierdes: la guía vuelve a la sección de tu nivel y al primer paso que te falta.", "If you get lost: the guide returns to the section of your level and the first step you are missing.") },
      { T("Siguiente", "Next"), function() GL.Siguiente() end, T("Pasa al paso siguiente aunque este no esté hecho.", "Go to the next step even if this one is not done.") },
      { "?", function() if GL.comandos and GL.comandos["comprobar"] then GL.comandos["comprobar"]() end end,
        T("Comprueba qué misiones están en el diario y cuáles están entregadas; no altera tu progreso.", "Checks which quests are in your log and which are turned in; it does not change your progress."), nil, 26, nil, T("¿Atascado?", "Stuck?") } }
  end,
})
-- «Me falta XP» y /ga farmeo abren la pestaña nueva
local abrirAntes = GL.AbrirFarmeo
GL.AbrirFarmeo = function()
  if GL.SinVistas103 then return abrirAntes and abrirAntes() end
  pedirNivel = true
  if GL.AbrirModo then GL.AbrirModo("guia") end
end
local comandoAntes = GL.comandos and GL.comandos["farmeo"]
if comandoAntes then GL.comandos["farmeo"] = function(...) pedirNivel = true; return comandoAntes(...) end end
