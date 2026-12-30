-- TalentosLeveo.lua (10.2.2): talentos durante el leveo, del nivel 10 al 60, y paso a nivel 60.
-- Qué especialización conviene en cada modalidad, una progresión para jugar en solitario y otra para mazmorras, qué pide cada
-- punto y qué hacer si tu reparto se aparta del plan. Usa la ventana «Elige tu especialización» (Especializacion.lua) y la
-- tarjeta «Ahora» de la pestaña Talentos (Pestanas96.lua): no crea ventanas ni atajos y no gasta ni quita puntos; de ponerlos
-- se sigue ocupando Talentos.lua. Los árboles y los repartos están en DatosTalentos.lua.
-- Las configuraciones de nivel 60 no son de este archivo: las entrega el módulo de equipo con GL.TalentosLeveo.Proveedor60.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end

local C = GL.colores
local L = GL.L
local PUNTOS = 51
local function T(es, en) return GL.ingles and en or es end
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or nil end
local function Clase()
  local ok, _, c = pcall(UnitClass, "player")
  if ok and not (issecretvalue and issecretvalue(c)) and type(c) == "string" then return c end
end
local M = {}
GL.TalentosLeveo = M

------------------------------------------------------------------------
-- Árbol de la clase: { [1..3] = { nombre, { en, es, fila, max, padres, resumen } ... } }, y el sitio de cada nombre
------------------------------------------------------------------------
local claseLeida, arbol, sitio
function M.Arbol(clase)
  if clase == claseLeida and arbol then return arbol, sitio end
  local datos = GL.DATOS_TALENTOS and GL.DATOS_TALENTOS.ARBOL[clase or ""]
  if not datos then return nil end
  arbol, sitio, claseLeida = {}, {}, clase
  for a, d in ipairs(datos) do
    arbol[a] = { nombre = d[1] }
    for en, es, fila, max, padres in d[2]:gmatch("([^|\n]+)|([^|]+)|(%d+)|(%d+)|([%d/]*)") do
      local t = { en = en, es = es, fila = tonumber(fila), max = tonumber(max), padres = {}, a = a, i = #arbol[a] + 1 }
      for p in padres:gmatch("%d+") do t.padres[#t.padres + 1] = tonumber(p) end
      arbol[a][t.i] = t
      sitio[GL.Normalizar(en)] = t
      sitio[GL.Normalizar(es)] = sitio[GL.Normalizar(es)] or t
    end
  end
  -- los nombres de los planes de la guía que no son los del cliente
  for _, e in ipairs((GL.ESPECIALIZACIONES or {})[clase] or {}) do for _, p in ipairs(e.plan or {}) do
    local es, en = p[1]:match("^(.-)%s*%((.-)%)%s*$")
    if es then sitio[GL.Normalizar(es)] = sitio[GL.Normalizar(es)] or sitio[GL.Normalizar(en)] end
  end end
  return arbol, sitio
end
-- Nombre del cliente en español, normalizado, de un talento dado por otro nombre normalizado; nil si no se conoce.
function M.NombreCliente(clase, nombre)
  local _, s = M.Arbol(clase)
  local t = s and nombre and s[nombre]
  return t and GL.Normalizar(t.es) or nil
end
-- Talento de un nombre de plan: «Español (English)» o, traducido, «English (Español)».
local function DelPlan(nombre)
  local a, b = tostring(nombre):match("^(.-)%s*%((.-)%)%s*$")
  return sitio[GL.Normalizar(b or nombre)] or a and sitio[GL.Normalizar(a)] or nil
end
local function Vacio() return { {}, {}, {} } end
local function Nombre(t) return T(t.es, t.en) end
local function EnArbol(r, a) local n = 0; for _, v in pairs(r[a]) do n = n + v end; return n end
-- ¿Se puede poner el siguiente punto en este talento con los rangos r? Si no, qué falta: "completo", "puntos" o "previo".
function M.Legal(A, r, t)
  if (r[t.a][t.i] or 0) >= t.max then return false, "completo" end
  local antes = 0
  for i, v in pairs(r[t.a]) do if A[t.a][i].fila < t.fila then antes = antes + v end end
  if antes < (t.fila - 1) * 5 then return false, "puntos" end
  local ok = #t.padres == 0
  for _, p in ipairs(t.padres) do if (r[t.a][p] or 0) >= A[t.a][p].max then ok = true end end
  return ok, not ok and "previo" or nil
end

------------------------------------------------------------------------
-- Planes: el de la guía (Especializacion.lua), el de jugar en solitario y el de mazmorras
------------------------------------------------------------------------
M.MODOS = { "guia", "individual", "grupo" }
M.MODALIDADES60 = { "jce", "jcj", "prebanda" }
local NOMBRE_MODO = {
  guia = { "Plan de la guía", "Guide plan" }, individual = { "Leveo en solitario", "Solo leveling" }, grupo = { "Leveo en mazmorras", "Dungeon leveling" },
  jce = { "Nivel 60: JcE", "Level 60: PvE" }, jcj = { "Nivel 60: JcJ", "Level 60: PvP" }, prebanda = { "Nivel 60: pre-banda", "Level 60: pre-raid" },
}
function M.NombreModo(m) local n = NOMBRE_MODO[m]; return n and T(n[1], n[2]) or tostring(m) end
local function Especializacion(clase, rama)
  for _, e in ipairs((GL.ESPECIALIZACIONES or {})[clase or ""] or {}) do if e.rama == rama then return e end end
end
-- Pone un punto detrás de otro. pasos = { {talento, rango al que se llega}, ... }
local function DeCadena(A, s)
  local l = {}
  for a, i, r in s:gmatch("(%d)%.(%d+)%.(%d)") do l[#l + 1] = { A[tonumber(a)][tonumber(i)], tonumber(r) } end
  return l
end
-- Un reparto final («rangos-rangos-rangos») en un orden que se puede poner punto a punto. nil si no es legal o no cabe.
local function DeReparto(A, reparto)
  local fin, total = Vacio(), 0
  local a = 1
  for parte in (tostring(reparto) .. "-"):gmatch("(%d*)%-") do
    for i = 1, #parte do
      local n, t = tonumber(parte:sub(i, i)), A[a] and A[a][i]
      if n > 0 and not t then return nil end
      if n > 0 then fin[a][i] = n; total = total + n end
    end
    a = a + 1
  end
  if a > 4 or total == 0 or total > PUNTOS then return nil end
  local r, l, n = Vacio(), {}, 0
  while n < total do
    local avanza = false
    for x = 1, 3 do for i, t in ipairs(A[x]) do
      while (r[x][i] or 0) < (fin[x][i] or 0) and M.Legal(A, r, t) do
        r[x][i] = (r[x][i] or 0) + 1; n = n + 1; avanza = true
        if l[#l] and l[#l][1] == t then l[#l][2] = r[x][i] else l[#l + 1] = { t, r[x][i] } end
      end
    end end
    if not avanza then return nil end
  end
  return l
end
local proveedor60
-- fn(clase, rama, modalidad) -> { reparto, nombre, nombreEN, fuente, fuenteEN, compilacion, grado, gradoEN } o nil. Modalidad: jce, jcj o prebanda.
function M.Proveedor60(fn) proveedor60 = type(fn) == "function" and fn or nil end
function M.Config60(clase, rama, modalidad)
  if not proveedor60 then return nil end
  local ok, c = pcall(proveedor60, clase, rama, modalidad)
  if not ok or type(c) ~= "table" or type(c.reparto) ~= "string" then return nil end
  local A = M.Arbol(clase)
  local pasos = A and DeReparto(A, c.reparto)
  if not pasos then return nil end   -- de otra clase, con puntos de más o imposible de poner: no se enseña
  return c, pasos
end
-- Pasos de un plan. nil si esa especialización no lo tiene.
function M.Pasos(clase, rama, modo)
  local A = M.Arbol(clase)
  if not A then return nil end
  if modo == "guia" then
    local e, l = Especializacion(clase, rama), {}
    for _, p in ipairs(e and e.plan or {}) do
      local t = DelPlan(p[1])
      if not t then return nil end
      l[#l + 1] = { t, p[2] }
    end
    return #l > 0 and l or nil
  elseif modo == "jce" or modo == "jcj" or modo == "prebanda" then
    local _, l = M.Config60(clase, rama, modo)
    return l
  end
  local s = (GL.DATOS_TALENTOS.PROGRESION[clase] or {})[tostring(rama) .. "|" .. tostring(modo)]
  return s and DeCadena(A, s) or nil
end
-- Modalidad elegida: la de la guía mientras no se elija otra o si la especialización no la tiene.
function M.Modo(clase, rama)
  local m = DB() and DB().talentosModo
  if NOMBRE_MODO[m] and m ~= "guia" and M.Pasos(clase, rama, m) then return m end
  return "guia"
end
-- La especialización con el plan de la modalidad elegida (para Especializacion.lua). Con la de la guía, la misma tabla.
function M.ConModo(clase, e)
  local m = e and M.Modo(clase, e.rama) or "guia"
  if m == "guia" then return e end
  local x = {}
  for k, v in pairs(e) do x[k] = v end
  x.plan = {}
  for _, p in ipairs(M.Pasos(clase, e.rama, m)) do
    local t = p[1]
    x.plan[#x.plan + 1] = { t.es .. " (" .. t.en .. ")", p[2], M.Arbol(clase)[t.a].nombre, t.fila, t.max }
  end
  return x
end

------------------------------------------------------------------------
-- Lo que pide cada punto y lo que llevas acumulado (nota de cada fila del plan)
------------------------------------------------------------------------
local function Pide(A, t)
  local l = {}
  if t.fila > 1 then l[1] = ((t.fila - 1) * 5) .. " " .. T("puntos en ", "points in ") .. L(A[t.a].nombre) end
  local previos = {}
  for _, p in ipairs(t.padres) do local x = A[t.a][p]; previos[#previos + 1] = Nombre(x) .. " " .. x.max .. "/" .. x.max end
  if #previos > 0 then l[#l + 1] = table.concat(previos, T(" o ", " or ")) end
  return #l > 0 and table.concat(l, T(" y ", " and ")) or nil
end
M.Pide = Pide
-- l: filas del plan de la ruta (Plan() de Especializacion.lua), en orden.
function M.Anotar(l, clase)
  local A = M.Arbol(clase)
  if not A then return l end
  local n, puestos = { 0, 0, 0 }, {}
  for _, f in ipairs(l) do
    local t = DelPlan(f.nombre)
    local hasta = tonumber(tostring(f.puntos):match("^(%d+)"))
    if t and hasta then
      n[t.a] = n[t.a] + hasta - (puestos[t] or 0); puestos[t] = hasta
      local pide = Pide(A, t)
      f.nota = (pide and T("Pide ", "Needs ") .. pide .. ". " or "") .. T("Objetivo ", "Target ") .. table.concat(n, "/") .. "."
      -- el nombre del plan no siempre es el que enseña el juego en español
      if not GL.ingles and not GL.Normalizar(f.nombre):find(GL.Normalizar(t.es), 1, true) then f.nota = f.nota .. " En el juego: " .. t.es .. "." end
    end
  end
  return l
end

------------------------------------------------------------------------
-- Qué especialización conviene en cada modalidad
-- R rápida, N normal y completa, T tanque, S sanador, A aguanta más en solitario, M gasta menos maná. Las demás, daño en grupo.
-- Base: la especialización recomendada por la guía y la estimación publicada por ForeverDB en sus guías de leveo (12-12-2026),
-- que pondera a medias el ritmo simulado y lo que eligen los jugadores. Donde discrepan (guerrero), Furia queda como rápida.
------------------------------------------------------------------------
local PARA = {
  WARRIOR = { Armas = "N", Furia = "R", ["Protección"] = "TA" },
  PALADIN = { ["Reprensión"] = "RN", ["Protección"] = "TA", Sagrado = "S" },
  HUNTER = { Bestias = "RNA" }, ROGUE = { Combate = "RNA" },
  PRIEST = { Sombra = "RN", Disciplina = "SM", Sagrado = "S" },
  SHAMAN = { Mejora = "RNA", ["Restauración"] = "S" },
  MAGE = { Escarcha = "RNA" }, WARLOCK = { ["Aflicción"] = "RNM", ["Demonología"] = "A" },
  DRUID = { ["Feral (gato)"] = "RN", ["Feral (oso)"] = "TA", ["Restauración"] = "S" },
}
local function Estilo() local e = DB() and DB().estiloRuta; return (e == "rapida" or e == "completa" or e == "mazmorras") and e or "normal" end
-- Para qué se recomienda: letras de PARA; "" si solo es otra opción de daño. nil si no existe.
function M.Para(clase, rama) return Especializacion(clase, rama) and ((PARA[clase] or {})[rama] or "") or nil end
function M.Recomendada(clase, estilo)
  local letra = estilo == "rapida" and "R" or "N"
  for rama, p in pairs(PARA[clase] or {}) do if p:find(letra, 1, true) then return rama end end
end
function M.Etiquetas(clase, rama)
  local p = M.Para(clase, rama)
  if not p then return nil end
  local l, solo = {}, {}
  if p:find("R", 1, true) then solo[#solo + 1] = T("rápido", "fast") end
  if p:find("N", 1, true) then solo[#solo + 1] = T("normal", "normal"); solo[#solo + 1] = T("completo", "full") end
  if #solo > 0 then l[1] = T("Leveo ", "Leveling: ") .. table.concat(solo, ", ") end
  l[#l + 1] = T("en mazmorras, ", "in dungeons, ") .. (p:find("T", 1, true) and T("tanque", "tank") or p:find("S", 1, true) and T("sanador", "healer") or T("daño", "damage"))
  if p:find("A", 1, true) then l[#l + 1] = T("aguanta más en solitario", "sturdier when solo") end
  if p:find("M", 1, true) then l[#l + 1] = T("para menos a beber", "less drinking") end
  return table.concat(l, " · ")
end
-- Modalidad que va con el estilo de ruta: «Mazmorras» o cualquiera de los otros tres.
function M.ModoDelEstilo(clase, rama)
  local m = Estilo() == "mazmorras" and "grupo" or "individual"
  return M.Pasos(clase, rama, m) and m or "guia"
end

------------------------------------------------------------------------
-- Tu árbol de verdad frente a los planes
------------------------------------------------------------------------
-- Rangos puestos: r, total y cuántos no se han podido identificar. nil si el juego no deja leerlos.
function M.Rangos(clase)
  local real = GL.PuntosRealesPorRama and GL.PuntosRealesPorRama()
  local A, S = M.Arbol(clase)
  if not real or not A then return nil end
  local r, suma = Vacio(), 0
  for nombre, n in pairs(real.rangosPorNombre or {}) do
    local t = S[nombre]
    if t then r[t.a][t.i] = (r[t.a][t.i] or 0) + n; suma = suma + n end
  end
  return r, real.total or suma, (real.total or suma) - suma
end
-- Cuánto encaja un reparto en un plan: puntos dentro, puntos fuera y cuántos puntos fuera admite sin perder su último
-- talento de una sola mejora en la fila más alta (el que define el plan) al llegar al 60.
function M.Encaje(r, pasos)
  local fin, dentro, total, puntos, clave = {}, 0, 0, 0, nil
  local fila = 0
  local hecho = {}
  for _, p in ipairs(pasos) do
    puntos = puntos + p[2] - (hecho[p[1]] or 0); hecho[p[1]] = p[2]
    if p[1].max == 1 and p[1].fila >= fila then fila, clave = p[1].fila, { t = p[1], en = puntos } end
    fin[p[1]] = p[2]
  end
  for t, n in pairs(fin) do dentro = dentro + math.min(n, r[t.a][t.i] or 0) end
  for a = 1, 3 do total = total + EnArbol(r, a) end
  return { dentro = dentro, fuera = total - dentro, holgura = PUNTOS - (clave and clave.en or puntos), clave = clave and clave.t }
end
local PEQUENA, MEJORA, MINIMO = 5, 5, 5   -- puntos: diferencia pequeña, ventaja para proponer otro plan, reparto mínimo para opinar
-- estado: sigue, variante, otro (otro plan encaja mejor), reasignar o desconocido; nil sin plan o con muy pocos puntos.
function M.Consejo(clase, rama)
  clase = clase or Clase()
  local modo = M.Modo(clase, rama)
  local pasos = M.Pasos(clase, rama, modo)
  if not pasos then return nil end
  local r, total, sin = M.Rangos(clase)
  if not r then return { estado = "desconocido" } end
  if total < MINIMO then return nil end
  if sin > 0 then return { estado = "desconocido", sin = sin } end
  local e = M.Encaje(r, pasos)
  local c = { estado = "variante", total = total, dentro = e.dentro, fuera = e.fuera, clave = e.clave, modo = modo }
  if e.fuera == 0 then c.estado = "sigue"; return c end
  if e.fuera <= PEQUENA then return c end
  local mejor
  for _, x in ipairs(GL.ESPECIALIZACIONES[clase] or {}) do for _, m in ipairs(M.MODOS) do
    local p = (x.rama ~= rama or m ~= modo) and M.Pasos(clase, x.rama, m)
    if p then
      local o = M.Encaje(r, p)
      if o.fuera <= o.holgura and o.fuera <= e.fuera - MEJORA and (not mejor or o.fuera < mejor.fuera) then mejor = { rama = x.rama, x = x, modo = m, dentro = o.dentro, fuera = o.fuera } end
    end
  end end
  if mejor then c.estado, c.otro = "otro", mejor
  elseif e.fuera > e.holgura then c.estado = "reasignar" end
  return c
end
local function NombrePlan(e, modo) return (GL.ingles and e.nombreEN or L(e.rama)) .. (modo and modo ~= "guia" and " (" .. M.NombreModo(modo):lower() .. ")" or "") end
function M.TextoConsejo(c)
  if not c or c.estado == "sigue" then return nil end
  if c.estado == "desconocido" then
    return c.sin and T("Hay ", "") .. c.sin .. T(" puntos en talentos que no reconozco: no comparo tu reparto con el plan.", " points are in talents I don't recognize: I can't compare your build with the plan.") or nil
  end
  if c.estado == "variante" then
    return T("Tu reparto es una variante válida: no hace falta reasignar talentos.", "Your build is a valid variant: no need to reset talents.")
  elseif c.estado == "otro" then
    return T("Tus puntos encajan mejor con ", "Your points fit better with ") .. C.AMARILLO .. NombrePlan(c.otro.x, c.otro.modo) .. C.FIN .. " (" .. c.otro.dentro .. T(" de ", " of ") .. c.total ..
      T("). Puedes elegirla en Especialización sin reasignar nada.", "). You can pick it under Specialization without resetting anything.")
  end
  return T("Con ", "With ") .. c.fuera .. T(" puntos fuera del plan no llegarías a ", " points outside the plan you wouldn't reach ") .. (c.clave and Nombre(c.clave) or T("su último talento", "its last talent")) ..
    T(" a nivel 60. Si quieres este plan, aquí sí compensa reasignar.", " by level 60. If you want this plan, a reset is worth it here.")
end
-- Cambiar de especialización: cuántos de tus puntos sirven para otra.
function M.Conserva(clase, rama, modo)
  local pasos = M.Pasos(clase, rama, modo or M.Modo(clase, rama))
  local r, total, sin = M.Rangos(clase)
  if not pasos or not r or total == 0 or sin > 0 then return nil end
  return M.Encaje(r, pasos).dentro, total
end

------------------------------------------------------------------------
-- Alternativas: el siguiente punto de los otros planes de la misma especialización
------------------------------------------------------------------------
function M.Alternativas(clase, rama, r, salvo)
  local A, l, vistos = M.Arbol(clase), {}, {}
  if not A or not r then return l end
  local usa = M.Modo(clase, rama)
  for _, m in ipairs(M.MODOS) do
    if m ~= usa then
      for _, p in ipairs(M.Pasos(clase, rama, m) or {}) do
        local t = p[1]
        if (r[t.a][t.i] or 0) < p[2] then   -- lo anterior de ese plan ya está puesto: siempre se puede poner
          if t ~= salvo and not vistos[t] then vistos[t] = true; l[#l + 1] = { t = t, modo = m } end
          break
        end
      end
    end
  end
  return l
end

------------------------------------------------------------------------
-- Líneas para la tarjeta «Ahora» (Pestanas96.lua). x: fila del plan que toca; real: GL.EstadoTalentosReal()
------------------------------------------------------------------------
function M.LineasTarjeta(x, real)
  local clase = Clase()
  local R, db = GL.RUTA, DB()
  local A = M.Arbol(clase)
  if not R or not db or not A then return nil end
  local rama
  for _, e in ipairs((GL.ESPECIALIZACIONES or {})[clase] or {}) do if e.rama == db.especializacion then rama = e.rama end end
  rama = rama or (GL.EspecializacionEnUso and GL.EspecializacionEnUso())
  local l = {}
  if x then
    local res = GL.ResumenTalento and GL.ResumenTalento(x)
    if res then l[#l + 1] = (res:gsub("^[^:]+: ", "")) end
    local t = DelPlan(x.nombre)
    local r, _, sin = M.Rangos(clase)
    if real and rama and r and sin == 0 then
      local otras = {}
      for _, o in ipairs(M.Alternativas(clase, rama, r, t)) do otras[#otras + 1] = Nombre(o.t) .. " (" .. M.NombreModo(o.modo):lower() .. ")" end
      if #otras > 0 then l[#l + 1] = T("También vale: ", "Also fine: ") .. table.concat(otras, ", ") .. "." end
    end
  end
  local consejo = real and rama and M.TextoConsejo(M.Consejo(clase, rama))
  if consejo then l[#l + 1] = consejo end
  local nivel = GL.NivelJugadorR14 and GL.NivelJugadorR14() or UnitLevel("player")
  if rama and nivel and nivel >= 60 and not NOMBRE_MODO[db.talentosModo or ""] then
    local hay = {}
    for _, m in ipairs(M.MODALIDADES60) do if M.Config60(clase, rama, m) then hay[#hay + 1] = M.NombreModo(m):gsub("^[^:]+: ", "") end end
    l[#l + 1] = #hay > 0 and T("Configuraciones de nivel 60 en Especialización: ", "Level 60 builds under Specialization: ") .. table.concat(hay, ", ") .. "."
      or T("Las configuraciones de nivel 60 para JcE y JcJ aún no están acreditadas: sigue el plan de la guía.", "Level 60 PvE and PvP builds aren't verified yet: keep following the guide plan.")
  end
  return #l > 0 and l or nil
end

------------------------------------------------------------------------
-- Filas de modalidad en «Elige tu especialización»
------------------------------------------------------------------------
function M.Elegir(modo)
  local db = DB()
  if not db or not NOMBRE_MODO[modo] then return false end
  if GL.CancelarContextoTalentosR14 then GL.CancelarContextoTalentosR14() end
  db.talentosModo = modo ~= "guia" and modo or nil
  GL.AplicarEspecializacion()
  GL.Mensaje(T("plan de talentos: ", "talent plan: ") .. M.NombreModo(modo) .. ".")
  if GL.ventanaEspecializacion then GL.ventanaEspecializacion:Hide() end
  if GL.Refrescar then GL.Refrescar() end
  if GL.ProgramarTalentosEspecializacion then GL.ProgramarTalentosEspecializacion() end
  return true
end
local AYUDA = {
  guia = { "El plan de siempre de la guía para tu especialización.", "The guide's usual plan for your specialization." },
  individual = { "Reparto publicado por ForeverDB para subir de nivel por tu cuenta, a los niveles 20, 30, 40, 50 y 60. No obliga a reasignar por el camino.",
    "Build published by ForeverDB for leveling on your own, at levels 20, 30, 40, 50 and 60. No reset needed along the way." },
  grupo = { "Reparto publicado por ForeverDB para mazmorras, a los niveles 20, 30, 40, 50 y 60. No obliga a reasignar por el camino.",
    "Build published by ForeverDB for dungeons, at levels 20, 30, 40, 50 and 60. No reset needed along the way." },
}
function M.FilasModo(clase, rama)
  local filas = {}
  if not rama or not M.Pasos(clase, rama, "guia") then return filas end
  local usa, propio = M.Modo(clase, rama), M.ModoDelEstilo(clase, rama)
  local function Fila(m, detalle)
    filas[#filas + 1] = { texto = M.NombreModo(m) .. (m == propio and C.VERDE .. "  " .. T("Va con tu estilo de ruta", "Matches your route style") .. C.FIN or ""), detalle = detalle,
      boton = m == usa and L"Elegida" or L"Elegir", hecha = m == usa, accion = function() M.Elegir(m) end, ayudaTitulo = M.NombreModo(m), ayudaTexto = detalle, talentosModo = m }
  end
  for _, m in ipairs(M.MODOS) do if M.Pasos(clase, rama, m) then
    local dentro, total = M.Conserva(clase, rama, m)
    Fila(m, T(AYUDA[m][1], AYUDA[m][2]) .. (dentro and total >= MINIMO and " " .. T("Sirven ", "It uses ") .. dentro .. T(" de tus ", " of your ") .. total .. T(" puntos.", " points.") or ""))
  end end
  for _, m in ipairs(M.MODALIDADES60) do
    local c = M.Config60(clase, rama, m)
    if c then Fila(m, tostring(T(c.nombre, c.nombreEN or c.nombre)) .. " · " .. tostring(T(c.fuente or "?", c.fuenteEN or c.fuente or "?")) .. " · " .. tostring(c.compilacion or "?") .. " · " .. T("grado ", "grade ") .. tostring(T(c.grado or "?", c.gradoEN or c.grado or "?"))) end
  end
  return filas
end
