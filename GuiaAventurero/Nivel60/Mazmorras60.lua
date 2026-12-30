-- Nivel60/Mazmorras60.lua (10.1.0 · F04): mazmorras y bandas al nivel 60, en una tarjeta de la Guía (modo contenido
-- final) con filtros: Todo, Equipo útil, Misiones y Acceso. Cada fila abre la ficha que ya existe (Mazmorras o Bandas).
-- Solo usa datos que la guía ya tiene con su fuente:
--   · Mazmorras: GL.DatosMazmorras (ya filtrada por facción; «nueva» = añadida en Forever) y sus misiones con id.
--   · Bandas: GL.D94.bandas (acceso por facción como en Bandas.lua; «anuncioForever977» = contenido Forever sin validar).
--   · Botín: GL.JefesVisibles976 (jefes de tu facción) y GL.BotinUtil (la comparación de equipo de la guía). Lo que
--     el juego aún no ha cargado cuenta como «sin cargar», nunca como «no sirve».
-- No infiere acceso ni bloqueos sin datos: sin pasos registrados dice «acceso sin datos». La preparación (consumibles
-- y resistencias) queda pendiente de los datos documentados de Forever. No toca la ruta ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N = GL.N60
local M = {}
N.Mazmorras = M
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS = "|cff8a8d99"
local MAX_FILAS = 6
local unpack = unpack or table.unpack
M.FILTROS = { "todo", "equipo", "misiones", "acceso" }
local ETQ_FILTRO = { todo = "Todo", equipo = "Equipo útil", misiones = "Misiones", acceso = "Acceso" }

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if r[1] then return unpack(r, 2, 7) end
end
local function IdValido(v) return type(v) == "number" and v == v and v >= 1 and v < 2^31 and v % 1 == 0 end
local function Lado()
  local f = Seguro(UnitFactionGroup, "player")
  if f == "Alliance" or f == "Horde" then return f == "Alliance" and "A" or "H" end
end
-- A09-001: el motor de leveo conserva su contrato booleano; aquí no confundimos
-- su false de seguridad con una lectura confirmada de misión no completada.
local function Hecha(q)
  if not IdValido(q) then return nil end
  local si = Seguro(GL.MisionCompletada, q)
  if si == true then return true end -- entrega reciente o inferencia válida del motor
  if si ~= false then return nil end
  local diario = Seguro(GL.MisionEnDiario, q)
  if diario == true then return false end -- activa, incluso si es repetible
  if diario ~= false then return nil end
  local f = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
  local cruda = Seguro(GL.ConsultarMisionR14, f, q)
  if cruda == nil and f ~= IsQuestFlaggedCompleted then
    cruda = Seguro(GL.ConsultarMisionR14, IsQuestFlaggedCompleted, q)
  end
  if cruda == false then return false end
  -- Una marca positiva contradictoria no debe convertir el false del motor en true.
  return nil
end
M.Hecha = Hecha

-- A09 R6: pendiente no significa disponible. Solo la API del diario acredita
-- que una misión está activa o lista para entregar; un dato ausente no basta.
local function EstadoMision(q)
  local h = Hecha(q)
  if h == true then return "hecha" end
  if h == nil then return "desconocida" end
  if Seguro(GL.MisionEnDiario, q) == true then
    local f = C_QuestLog and C_QuestLog.IsComplete
    if Seguro(GL.ConsultarMisionR14, f, q) == true then return "entrega" end
    return "activa"
  end
  return "pendiente"
end
M.EstadoMision = EstadoMision

------------------------------------------------------------------------
-- Botín: valoración por objeto con caché (se olvida al cambiar el equipo o al llegar datos de objetos)
------------------------------------------------------------------------
local cacheBotin = {}
local ranuraDe = {}   -- 10.2.2: ranura que mejora cada pieza valorada como «mejor»
function M.Olvidar() cacheBotin = {}; M._lista = nil end
-- N60-13: la comparación depende de la especialización elegida en la guía (Especializacion.lua la cambia sin evento
-- del cliente). Las cachés se ligan a ese contexto y se vacían si cambia; es una comparación de textos, sin consultas.
local contexto
local function Contexto()
  local db = GuiaAventureroDB
  local lado = Lado() or "?"
  if type(db) ~= "table" then return lado end
  return lado .. "|" .. tostring(db.especializacion) .. "|" .. tostring(db.especializacionElegidaManual) .. "|" .. tostring(db.especializacionIgnorar)
end
local function Vigente()
  local c = Contexto()
  if c ~= contexto then contexto = c; cacheBotin = {}; M._lista = nil end
end
-- "mejor", "util", "no", "pendiente" (sin cargar) o "desconocido" (sin comparación)
-- Solo se guardan los resultados firmes; «pendiente» y «desconocido» se vuelven a preguntar (N60-09).
local function Valorar(id, interno)
  if not interno then Vigente() end
  local v = cacheBotin[id]
  if v then return v end
  if not GL.BotinUtil then return "desconocido" end
  local util, mejor, _, pendiente, aviso, c = Seguro(GL.BotinUtil, id)
  if pendiente then return "pendiente" end
  -- N60-12: un aviso (requisitos, parcial, nivel, perfil...) manda sobre mejor/útil: no es una comparación firme
  if aviso ~= nil and aviso ~= false then return "desconocido" end
  ranuraDe[id] = mejor and type(c) == "table" and c.r or nil
  if mejor then v = "mejor" elseif util then v = "util" elseif util == nil then return "desconocido" else v = "no" end
  cacheBotin[id] = v
  return v
end
M.Valorar = function(id) return Valorar(id) end

local function Botin(clave)
  local r = { mejoras = 0, utiles = 0, sinCargar = 0, desconocidos = 0, total = 0, jefes = 0, puestos = 0, mejorJefe = nil }
  local jefes = (GL.JefesVisibles976 and Seguro(GL.JefesVisibles976, clave)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[clave]) or {}
  local vistos, ranuras = {}, {}
  for _, j in ipairs(jefes) do
    r.jefes = r.jefes + 1
    local mJefe = 0
    for _, o in ipairs((type(j) == "table" and j.botin) or {}) do
      -- no se promueve botín de procedencia pendiente ni objetos de misión (igual que Equipo.lua)
      if type(o) == "table" and IdValido(o.id) and not o.pendiente977 and not o.mision977 and not vistos[o.id] then
        vistos[o.id] = true
        r.total = r.total + 1
        local v = Valorar(o.id, true)
        if v == "mejor" then
          r.mejoras = r.mejoras + 1; mJefe = mJefe + 1
          -- 10.2.2: diez piezas para la misma ranura son un solo puesto por mejorar
          local puesto = ranuraDe[o.id] or -o.id
          if not ranuras[puesto] then ranuras[puesto] = true; r.puestos = r.puestos + 1 end
        elseif v == "util" then r.utiles = r.utiles + 1
        elseif v == "pendiente" then r.sinCargar = r.sinCargar + 1
        elseif v == "desconocido" then r.desconocidos = r.desconocidos + 1 end
      end
    end
    if mJefe > 0 and (not r.mejorJefe or mJefe > r.mejorJefe.n) then r.mejorJefe = { nombre = j.n, n = mJefe, npc = j.npc } end
  end
  return r
end

------------------------------------------------------------------------
-- Lista de contenido de nivel 60
------------------------------------------------------------------------
local function Mazmorras()
  local l = {}
  local lado = Lado()
  local ok, datos = false, nil
  if GL.DatosMazmorras then ok, datos = pcall(GL.DatosMazmorras) end
  if not ok or type(datos) ~= "table" then return l, false end
  for _, m in ipairs(datos) do
    if type(m) == "table" and type(m.max) == "number" and m.max >= N.NIVEL_MAX then
      local e = { tipo = "mazmorra", clave = m.clave or m.n, nombre = m.n, min = m.min, max = m.max, forever = m.nueva == true,
        incompleto = m.estadoForever977 ~= nil or lado == nil, misiones = 0, misionesPend = 0, misionesDesconocidas = 0,
        misionesActivas = 0, misionesEntrega = 0, misionesHechas = 0 }
      local vistas = {}
      for _, q in ipairs(lado and m.misiones or {}) do
        if type(q) == "table" and IdValido(q.q) and not vistas[q.q] then
          vistas[q.q] = true
          e.misiones = e.misiones + 1
          local estado = EstadoMision(q.q)
          if estado == "hecha" then e.misionesHechas = e.misionesHechas + 1
          elseif estado == "desconocida" then e.misionesDesconocidas = e.misionesDesconocidas + 1
          else
            e.misionesPend = e.misionesPend + 1
            if estado == "activa" or estado == "entrega" then e.misionesActivas = e.misionesActivas + 1 end
            if estado == "entrega" then e.misionesEntrega = e.misionesEntrega + 1 end
          end
        end
      end
      e.botin = Botin(e.clave)
      if e.botin.jefes == 0 then e.incompleto = true end
      l[#l + 1] = e
    end
  end
  return l, true
end

local function Bandas()
  local l = {}
  local lado = Lado()
  local datos = GL.D94 and GL.D94.bandas
  for _, b in ipairs(type(datos) == "table" and datos or {}) do
    if type(b) == "table" then
      local e = { tipo = "banda", clave = b.clave or b.n, nombre = L(b.n or "?"), ing = b.ing, min = b.nivel, max = b.nivel, jugadores = b.jugadores,
        forever = b.anuncioForever977 == true, incompleto = b.anuncioForever977 == true, misiones = 0, misionesPend = 0, misionesDesconocidas = 0 }
      -- acceso: los pasos de tu facción o los comunes; sin facción conocida no se decide nada
      local comun, especifica
      for _, a in ipairs(b.acceso or {}) do
        if a.lado == nil then comun = a.pasos elseif lado and a.lado == lado then especifica = a.pasos end
      end
      local pasos = lado and (especifica or comun) or nil
      local AC = N.Accesos   -- Alpha 14 (A03 R4): inicio de Forever y alternativas OR, sin tocar Datos94
      if pasos and AC then pasos = AC.Pasos(e.clave, lado, pasos) end
      if pasos then
        e.acceso = { total = #pasos, hechas = 0, desconocidas = 0, activas = 0, entregas = 0 }
        for i, p in ipairs(pasos) do
          local estado = type(p) == "table" and IdValido(p.q) and (AC and AC.EstadoPaso(p.q, EstadoMision) or EstadoMision(p.q)) or "desconocida"
          if estado == "hecha" then e.acceso.hechas = e.acceso.hechas + 1
          else
            if estado == "desconocida" then e.acceso.desconocidas = e.acceso.desconocidas + 1 end
            if estado == "activa" or estado == "entrega" then e.acceso.activas = e.acceso.activas + 1 end
            if estado == "entrega" then e.acceso.entregas = e.acceso.entregas + 1 end
            -- Primer paso no acreditado, sin saltar incertidumbres ni afirmar desbloqueo.
            if not e.acceso.siguiente then
              e.acceso.siguiente = { indice = i, id = type(p) == "table" and IdValido(p.q) and p.q or nil, estado = estado }
            end
          end
        end
      elseif #(b.acceso or {}) > 0 then
        e.acceso = { sinDatos = true }   -- hay cadenas, pero no para tu facción o no se sabe tu facción
      else
        e.acceso = { ninguno = true }    -- la guía no registra cadena de acceso
      end
      e.botin = Botin(e.clave)
      if e.botin.jefes == 0 then e.incompleto = true end
      l[#l + 1] = e
    end
  end
  return l
end

local function Relevancia(e)
  local a = e.acceso and e.acceso.total and (e.acceso.total - e.acceso.hechas - (e.acceso.desconocidas or 0)) or 0
  return (e.botin and e.botin.mejoras or 0) * 2 + e.misionesPend + (a > 0 and 1 or 0)
end
local function Pasa(e, filtro)
  if filtro == "equipo" then return e.botin and e.botin.mejoras > 0 end
  if filtro == "misiones" then return e.misionesPend > 0 or e.misionesDesconocidas > 0 end
  if filtro == "acceso" then return e.tipo == "banda" and e.acceso and e.acceso.total ~= nil and e.acceso.hechas < e.acceso.total end
  return true
end

-- Todo el contenido de nivel 60 (con caché hasta que algo cambie)
-- Con datos sin comparar o sin confirmar, la lista caduca a los 30 s (solo se mira al refrescar, nunca por fotograma).
local CADUCA = 30
local function Ahora() local t = GetTime and Seguro(GetTime); return type(t) == "number" and t or nil end
function M.Lista()
  Vigente()
  if M._lista then
    local t = Ahora()
    if not M._dudas or (t and M._listaT and t >= M._listaT and t - M._listaT < CADUCA) then return M._lista end
  end
  local l, datosMaz = Mazmorras()
  for _, b in ipairs(Bandas()) do l[#l + 1] = b end
  local dudas = not datosMaz or Lado() == nil
  M._datosIncompletos = dudas or not (GL.D94 and type(GL.D94.bandas) == "table")
  dudas = M._datosIncompletos
  for _, e in ipairs(l) do
    if (e.misionesDesconocidas or 0) > 0 or (e.botin and (e.botin.desconocidos > 0 or e.botin.sinCargar > 0))
      or (e.acceso and (e.acceso.desconocidas or 0) > 0) then dudas = true; break end
  end
  M._lista, M._dudas, M._listaT = l, dudas, Ahora()
  return l
end
function M.Filtrar(filtro)
  local r = {}
  for _, e in ipairs(M.Lista()) do if Pasa(e, filtro or "todo") then r[#r + 1] = e end end
  -- Prioridad específica por filtro; los objetos no desplazan entregas del diario.
  local function Prioridad(e)
    if filtro == "misiones" then
      return { e.misionesEntrega or 0, e.misionesActivas or 0, e.misionesPend or 0, e.misionesDesconocidas or 0 }
    elseif filtro == "acceso" then
      local a = e.acceso or {}
      local estado = a.siguiente and a.siguiente.estado
      local rango = ({ entrega = 3, activa = 2, pendiente = 1 })[estado or ""] or 0
      return { rango, a.hechas or 0, -(a.desconocidas or 0) }
    elseif filtro == "equipo" then
      return { e.botin and (e.botin.puestos or e.botin.mejoras) or 0, e.botin and e.botin.mejoras or 0, e.botin and e.botin.utiles or 0 }
    end
    return { Relevancia(e) }
  end
  local prioridades = {}
  for _, e in ipairs(r) do prioridades[e] = Prioridad(e) end
  table.sort(r, function(a, b)
    local ra, rb = prioridades[a], prioridades[b]
    for i = 1, #ra do if ra[i] ~= rb[i] then return ra[i] > rb[i] end end
    if a.tipo ~= b.tipo then return a.tipo == "mazmorra" end
    if tostring(a.nombre) ~= tostring(b.nombre) then return tostring(a.nombre) < tostring(b.nombre) end
    return tostring(a.clave) < tostring(b.clave)
  end)
  return r
end
function M.Filtro()
  local d = N.Datos()
  local f = d and d.filtroMaz
  for _, x in ipairs(M.FILTROS) do if x == f then return f end end
  return "todo"
end
function M.PonerFiltro(f)
  local d = N.Datos()
  for _, x in ipairs(M.FILTROS) do if x == f and d then d.filtroMaz = f; return true end end
  return false
end

-- Texto de una fila
function M.Detalle(e)
  local p = {}
  if e.tipo == "banda" then
    p[#p + 1] = (e.jugadores or "?") .. L" jugadores"
    -- Alpha 8 (A02): bloqueo semanal del servidor; sin dato no se dice nada
    local est, v = nil, nil
    if N.Bloqueos then est, v = N.Bloqueos.Estado(e) end
    if est == "bloqueada" then
      local s = "|cffff6060" .. L"bloqueada esta semana" .. "|r"
      if v.jefes and v.total and v.total > 0 then s = s .. GRIS .. " (" .. v.jefes .. "/" .. v.total .. L" jefes" .. ")|r" end
      local t = time and time()
      if v.finaliza and t and v.finaliza > t then
        local h = math.floor((v.finaliza - t) / 3600)
        s = s .. GRIS .. L", reinicio en " .. (h >= 24 and (math.floor(h / 24) .. L" d " .. (h % 24) .. " h") or (h .. " h")) .. "|r"
      end
      p[#p + 1] = s
      -- Alpha 11 (A02): jefes derrotados que confirma el servidor (solo los confirmados, como mucho 3 nombres)
      if type(v.encuentros) == "table" then
        local muertos, dudas = {}, 0
        for _, x in ipairs(v.encuentros) do
          if x.muerto == true and x.n then muertos[#muertos + 1] = x.n elseif x.muerto == nil then dudas = dudas + 1 end
        end
        if #muertos > 0 then
          p[#p + 1] = GRIS .. L"derrotados: " .. table.concat(muertos, ", ", 1, math.min(3, #muertos)) .. (#muertos > 3 and "…" or "") .. "|r"
        end
        if dudas > 0 then p[#p + 1] = GRIS .. dudas .. L" jefes sin confirmar" .. "|r" end
      end
    elseif est == "libre" then
      p[#p + 1] = C.VERDE .. L"sin bloqueo esta semana" .. C.FIN
    end
  end
  -- Alpha 11 (A02): visitas registradas por la guía al nivel máximo (no son victorias)
  if N.Visitas then
    local ok, v = pcall(N.Visitas.De, e)
    if ok and v and v.ultima then
      local hace = N.Visitas.Hace(v.ultima.entrada)
      if hace then
        p[#p + 1] = GRIS .. string.format(L"última visita: hace %s", hace) .. (v.semana and v.semana > 0 and (" (" .. v.semana .. L" esta semana)") or "") .. "|r"
      end
    end
  end
  if e.misiones > 0 then
    local dudas = e.misionesDesconocidas or 0
    if e.misionesPend > 0 then p[#p + 1] = C.AMARILLO .. e.misionesPend .. L" misiones pendientes" .. C.FIN end
    if (e.misionesActivas or 0) > 0 then p[#p + 1] = C.AMARILLO .. e.misionesActivas .. L" misiones activas" .. C.FIN end
    if (e.misionesEntrega or 0) > 0 then p[#p + 1] = C.VERDE .. e.misionesEntrega .. L" listas para entregar" .. C.FIN end
    if dudas > 0 then p[#p + 1] = GRIS .. dudas .. L" misiones sin confirmar" .. "|r" end
    if e.misionesPend == 0 and dudas == 0 then p[#p + 1] = C.VERDE .. L"misiones hechas" .. C.FIN end
  end
  local b = e.botin
  if b then
    if b.mejoras > 0 then p[#p + 1] = C.VERDE .. b.mejoras .. L" mejoras para ti" .. ((b.puestos or 0) > 0 and b.puestos < b.mejoras and (b.puestos == 1 and L" en un solo puesto" or (L" en %d puestos"):format(b.puestos)) or "") .. C.FIN .. (b.mejorJefe and (GRIS .. " (" .. tostring(b.mejorJefe.nombre) .. ")|r") or "")
    elseif b.total > 0 and b.sinCargar == 0 and (b.desconocidos or 0) == 0 then p[#p + 1] = GRIS .. L"sin mejoras para ti" .. "|r" end
    if b.sinCargar > 0 then p[#p + 1] = GRIS .. b.sinCargar .. L" objetos sin cargar" .. "|r" end
    if (b.desconocidos or 0) > 0 then p[#p + 1] = GRIS .. b.desconocidos .. L" objetos sin comparar" .. "|r" end
  end
  local a = e.acceso
  if a then
    if a.total then
      p[#p + 1] = (a.hechas >= a.total and (C.VERDE .. L"cadena registrada completada" .. C.FIN) or (C.AMARILLO .. L"acceso " .. a.hechas .. "/" .. a.total .. C.FIN))
        .. ((a.desconocidas or 0) > 0 and (GRIS .. " (" .. a.desconocidas .. L" sin confirmar)|r") or "")
      if a.siguiente then
        local estados = { entrega = "lista para entregar", activa = "activa en el diario", pendiente = "disponibilidad sin confirmar", desconocida = "estado sin confirmar" }
        p[#p + 1] = GRIS .. L"Primer paso no acreditado: " .. a.siguiente.indice .. "/" .. a.total .. " (" .. L(estados[a.siguiente.estado]) .. ")|r"
      end
    elseif a.sinDatos then p[#p + 1] = GRIS .. L"acceso sin datos para tu facción" .. "|r" end
  end
  if N.Accesos then   -- Alpha 14 (A03): llave, desbloqueo interior y posesión, separados de la cadena
    local ok, x = pcall(N.Accesos.Lineas, e)
    if ok and x then p[#p + 1] = x end
  end
  if e.incompleto then p[#p + 1] = "|cffff9f40" .. L"datos incompletos" .. "|r" end
  return table.concat(p, GRIS .. " · |r")
end

------------------------------------------------------------------------
-- Tarjeta
------------------------------------------------------------------------
local t
local function Abrir(e)
  if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
  if e.tipo == "banda" and GL.AbrirBanda976 then pcall(GL.AbrirBanda976, e.clave)
  elseif GL.AbrirMazmorra then pcall(GL.AbrirMazmorra, e.clave, e.botin and e.botin.mejorJefe and e.botin.mejorJefe.nombre) end
end
local function Fila(i)
  local f = t.filas[i]
  if f then return f end
  f = CreateFrame("Frame", nil, t)
  f.nombre = GL.Texto(f, "GameFontHighlightSmall")
  f.nombre:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -2)
  if GL.UnaLinea then GL.UnaLinea(f.nombre) end
  f.detalle = GL.Texto(f, "GameFontHighlightSmall")
  f.detalle:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -16)
  if f.detalle.SetJustifyH then f.detalle:SetJustifyH("LEFT") end
  f.ver = GL.CrearBoton(f, L"Ver", function(self) if self.e then Abrir(self.e) end end, nil, 18)
  f.ver:SetWidth(44)
  if GL.Ayuda then GL.Ayuda(f.ver, L"Ver", L"Abre la ficha de la mazmorra o la banda. No cambia nada del personaje.") end   -- 10.1.1 (C16 U-06)
  f.ver:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
  f.nombre:SetPoint("RIGHT", f.ver, "LEFT", -6, 0)
  f.detalle:SetPoint("RIGHT", f.ver, "LEFT", -6, 0)
  t.filas[i] = f
  return f
end

local function Tarjeta(panel, y, ancho)
  if t then t:Hide() end
  if not N.TarjetaVisible("mazmorras") then return 0 end
  if not t then
    t = CreateFrame("Frame", nil, panel, PLANTILLA)
    t.titulo = GL.Texto(t, "GameFontNormalSmall")
    t.titulo:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -7)
    t.plegar = GL.CrearBoton(t, "–", function()
      local d = N.Datos(); if d then d.mazPlegado = not d.mazPlegado end
      if GL.Refrescar then pcall(GL.Refrescar) end
    end, nil, 18)
    t.plegar:SetWidth(22)
    t.plegar:SetPoint("TOPRIGHT", t, "TOPRIGHT", -4, -4)
    if GL.Ayuda then GL.Ayuda(t.plegar, L"Plegar", L"Deja solo la línea de arriba.") end
    t.botones = {}
    for i, f in ipairs(M.FILTROS) do
      local b = GL.CrearBoton(t, L(ETQ_FILTRO[f]), function() M.PonerFiltro(f); if GL.Refrescar then pcall(GL.Refrescar) end end, nil, 18)
      b:SetWidth(f == "equipo" and 84 or 66)
      b.filtro = f
      if f == "acceso" and GL.Ayuda then   -- 10.1.1 (C16 U-06): el único filtro cuyo nombre no lo explica
        GL.Ayuda(b, L"Acceso", L"Muestra solo las bandas cuya cadena de acceso registrada en la guía aún no has completado. Solo filtra la lista.")
      end
      if i == 1 then b:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -26) else b:SetPoint("LEFT", t.botones[i - 1], "RIGHT", 4, 0) end
      t.botones[i] = b
    end
    t.mas = GL.Texto(t, "GameFontDisableSmall")
    t.filas = {}
  end
  t:SetParent(panel)
  local a = GL.COLOR.acento
  GL.Caja(t, GL.COLOR.caja, { a[1], a[2], a[3], 0.35 })
  t.titulo:SetText(C.AMARILLO .. L"NIVEL 60 · MAZMORRAS Y BANDAS" .. C.FIN)
  local d = N.Datos() or {}
  t.plegar.texto:SetText(d.mazPlegado and "+" or "–")
  for _, f in ipairs(t.filas) do f:Hide() end
  t.mas:Hide()
  local h = 26
  local filtro = M.Filtro()
  for _, b in ipairs(t.botones) do
    GL.Mostrar(b, not d.mazPlegado)
    -- el filtro activo, con texto además del color (marca ›)
    b.texto:SetText((b.filtro == filtro and "› " or "") .. L(ETQ_FILTRO[b.filtro]))
    if b.SetActivo then pcall(b.SetActivo, b, b.filtro == filtro) end
  end
  if not d.mazPlegado then
    h = h + 24
    local ok, lista = pcall(M.Filtrar, filtro)
    if not ok then if GL.Fallo then GL.Fallo("N60 mazmorras", lista) end; lista = {} end
    if #lista == 0 then
      t.mas:ClearAllPoints(); t.mas:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
      t.mas:SetText(M._datosIncompletos and L"datos incompletos" or L"Nada con este filtro con los datos que tiene la guía."); t.mas:Show()
      h = h + 18
    end
    for i = 1, math.min(#lista, MAX_FILAS) do
      local e = lista[i]
      local f = Fila(i)
      f.ver.e = e
      local etq = e.tipo == "banda" and ("|cffc27bff" .. L"BANDA" .. "|r") or ("|cff4fc3f7" .. L"MAZMORRA" .. "|r")
      local fv = e.forever and ("  |cffff9f40" .. L"FOREVER" .. "|r") or ""
      f.nombre:SetText(etq .. fv .. "  " .. tostring(e.nombre) .. GRIS .. "  " .. tostring(e.min or "?") .. ((e.max and e.max ~= e.min) and ("-" .. e.max) or "") .. "|r")
      local det = M.Detalle(e)
      f.detalle:SetText(det)
      local alto = 16 + math.max(12, GL.Alto(f.detalle, det, 12, ancho - 70)) + 6
      f:SetHeight(alto)
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
      f:SetPoint("TOPRIGHT", t, "TOPRIGHT", -10, -h)
      f:Show()
      h = h + alto
    end
    if #lista > MAX_FILAS then
      t.mas:ClearAllPoints(); t.mas:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
      t.mas:SetText("+" .. (#lista - MAX_FILAS) .. L" más en Mazmorras y bandas"); t.mas:Show()
      h = h + 16
    end
    h = h + 4
  end
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  t:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -y)
  t:SetHeight(h)
  t:Show()
  return h
end
M.Tarjeta = Tarjeta
M.TarjetaFrame = function() return t end
do   -- después de la tarjeta de personaje (o de la del objetivo)
  local pos = #GL.tarjetasGuia + 1
  for i, f in ipairs(GL.tarjetasGuia) do
    if (N.Personaje and f == N.Personaje.Tarjeta) or (N.Ventanas and f == N.Ventanas.Tarjeta) then pos = i + 1 end
  end
  table.insert(GL.tarjetasGuia, pos, Tarjeta)
end

-- se recalcula cuando cambian el equipo, las misiones o llegan datos de objetos (como mucho una vez por segundo)
local ev = CreateFrame("Frame")
local PERFIL = { PLAYER_EQUIPMENT_CHANGED = true, PLAYER_LEVEL_UP = true, PLAYER_TALENT_UPDATE = true,
  ACTIVE_TALENT_GROUP_CHANGED = true, CHARACTER_POINTS_CHANGED = true, PLAYER_SPECIALIZATION_CHANGED = true }
for _, e in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "GET_ITEM_INFO_RECEIVED", "QUEST_TURNED_IN", "QUEST_LOG_UPDATE", "PLAYER_LEVEL_UP",
  "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "CHARACTER_POINTS_CHANGED", "PLAYER_SPECIALIZATION_CHANGED", "QUEST_ACCEPTED", "QUEST_REMOVED" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
local espera = false
ev:SetScript("OnEvent", function(_, e)
  if PERFIL[e] then cacheBotin = {} end   -- equipo, nivel o especialización: otra comparación
  M._lista = nil
  if espera or not N.Activo() then return end
  espera = true
  local function Hacer() espera = false; if N.Activo() and GL.Refrescar and GL.frame and GL.frame:IsShown() then pcall(GL.Refrescar) end end
  if C_Timer and C_Timer.After then C_Timer.After(1, Hacer) else Hacer() end
end)
