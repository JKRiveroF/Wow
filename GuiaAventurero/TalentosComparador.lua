-- TalentosComparador.lua (10.2.2): compara los talentos que llevas con una configuración completa de nivel 60.
-- Solo lee y explica: no pone ni quita puntos, y no abre ventanas. Se pinta en la pestaña Talentos, bajo la tarjeta «Ahora».
-- Los datos (árboles y configuraciones) están en TalentosDatos.lua.
local _, GL = ...
if type(GL) ~= "table" or not GL.ARBOL60 then return end

local TOPE = 51
local C = GL.colores or {}
local function T(es, en) return GL.ingles and en or es end
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {} end
local function Norm(s) return GL.Normalizar and GL.Normalizar(s) or string.lower(s or "") end

------------------------------------------------------------------------
-- Árboles y repartos
------------------------------------------------------------------------
local arboles = {}
-- { ramas = { { nombre, talentos = { { en, es, fila, col, max, def, padres } } } }, porDef, porNombre }
function GL.Arbol60(clase)
  if arboles[clase] then return arboles[clase] end
  local datos = GL.ARBOL60[clase or ""]
  if not datos then return nil end
  local a = { ramas = {}, porDef = {}, porNombre = {} }
  local function Nombra(s, x)
    local k = Norm(s)
    if k == "" then return end
    if a.porNombre[k] == nil or a.porNombre[k] == x then a.porNombre[k] = x else a.porNombre[k] = false end
  end
  for r, d in ipairs(datos) do
    local rama = { nombre = d.rama, talentos = {} }
    for campo in string.gmatch(d[1], "[^|]+") do
      local en, es, fila, col, max, def, padres = string.match(campo, "^(.-);(.-);(%d+);(%d+);(%d+);(%d+);(.*)$")
      local x = { en = en, es = es, fila = tonumber(fila), col = tonumber(col), max = tonumber(max), def = tonumber(def), rama = r, padres = {} }
      for p in string.gmatch(padres or "", "%d+") do x.padres[#x.padres + 1] = tonumber(p) end
      rama.talentos[#rama.talentos + 1] = x
      x.pos = #rama.talentos
      a.porDef[x.def] = x
      Nombra(en, x); Nombra(es, x)
    end
    a.ramas[r] = rama
  end
  arboles[clase] = a
  return a
end

-- "303-55-1" -> { { [1]=3, [3]=3 }, { 5, 5 }, { 1 } }, total. nil si no se entiende o no es de esa clase.
function GL.LeerReparto60(clase, cadena)
  local a = GL.Arbol60(clase)
  if not a or type(cadena) ~= "string" or string.find(cadena, "[^%d%-]") then return nil end
  local pts, total, r = { {}, {}, {} }, 0, 0
  for trozo in string.gmatch(cadena .. "-", "(%d*)%-") do
    r = r + 1
    if #trozo > 0 and (r > 3 or #trozo > #a.ramas[r].talentos) then return nil end
    for i = 1, #trozo do
      local n = tonumber(string.sub(trozo, i, i))
      if n > 0 then pts[r][i] = n; total = total + n end
    end
  end
  return pts, total
end

function GL.ReglasReparto60(pts)
  local n = {}
  for r = 1, 3 do n[r] = 0; for _, v in pairs(pts[r] or {}) do n[r] = n[r] + v end end
  return n[1] .. "/" .. n[2] .. "/" .. n[3], n
end

-- Comprueba un reparto: suma, rango de cada talento, puertas de fila (5 puntos por fila) y requisitos completos.
-- Devuelve true, o false y la lista de fallos { tipo, talento, detalle }.
function GL.ValidarReparto60(clase, pts, tope)
  local a = GL.Arbol60(clase)
  if not a or type(pts) ~= "table" then return false, { { "datos" } } end
  local fallos, total = {}, 0
  for r = 1, 3 do
    local ts, mios = a.ramas[r].talentos, pts[r] or {}
    for i, v in pairs(mios) do
      total = total + v
      if not ts[i] then fallos[#fallos + 1] = { "ajeno", nil, i }
      elseif v < 0 or v > ts[i].max or v % 1 ~= 0 then fallos[#fallos + 1] = { "rango", ts[i], v } end
    end
    -- se van abriendo talentos hasta que no entra ninguno más: lo que quede no tiene acceso
    local puesto, porFila, cambio = {}, {}, true
    while cambio do
      cambio = false
      for i, v in pairs(mios) do
        local t = ts[i]
        if t and v > 0 and not puesto[i] then
          local debajo = 0
          for f, n in pairs(porFila) do if f < t.fila then debajo = debajo + n end end
          local padre = #t.padres == 0
          for _, p in ipairs(t.padres) do if puesto[p] and mios[p] >= ts[p].max then padre = true end end
          if debajo >= (t.fila - 1) * 5 and padre then
            puesto[i] = true; porFila[t.fila] = (porFila[t.fila] or 0) + v; cambio = true
          end
        end
      end
    end
    for i, v in pairs(mios) do if ts[i] and v > 0 and not puesto[i] then fallos[#fallos + 1] = { "acceso", ts[i], v } end end
  end
  if total > (tope or TOPE) then fallos[#fallos + 1] = { "suma", nil, total } end
  return #fallos == 0, fallos, total
end

------------------------------------------------------------------------
-- Lo que llevas puesto
------------------------------------------------------------------------
-- { pts, gastados, libres, sinIdentificar, parcial, nombres } o nil y el motivo
function GL.MiReparto60(clase)
  local a = GL.Arbol60(clase)
  if not a then return nil, "clase" end
  if not GL.LecturaTalentos60 then return nil, "sinarbol" end
  local l, motivo = GL.LecturaTalentos60()
  if not l then return nil, motivo end
  local m = { pts = { {}, {}, {} }, gastados = 0, libres = l.libres, sinIdentificar = 0, nombres = {}, sinLeer = l.sinLeer }
  local reconocidos = 0
  for _, t in ipairs(l.talentos) do
    local x = t.definicion and a.porDef[t.definicion]
    if not x and t.nombre then x = a.porNombre[Norm(t.nombre)] or nil end
    if x then
      reconocidos = reconocidos + 1
      if t.nombre then m.nombres[x] = t.nombre end
      if t.rango > 0 then m.pts[x.rama][x.pos] = t.rango end
    elseif t.rango > 0 then m.sinIdentificar = m.sinIdentificar + t.rango end
    m.gastados = m.gastados + t.rango
  end
  -- Varias clases comparten nombres de talento: con menos de la mitad reconocidos, el árbol no es de esta clase o cambió entero.
  if reconocidos * 2 < #l.talentos then return nil, "otroarbol" end
  m.parcial = m.sinIdentificar > 0 or m.sinLeer > 0
  return m
end

------------------------------------------------------------------------
-- Comparar
------------------------------------------------------------------------
-- Configuraciones de la clase: las de la especialización, o todas si no se dice cuál.
function GL.Configuraciones60(clase, esp)
  local c, l = GL.CONFIG60 and GL.CONFIG60[clase or ""], {}
  if not c then return l end
  local nombres = {}
  for k in pairs(c) do nombres[#nombres + 1] = k end
  table.sort(nombres)
  for _, k in ipairs(nombres) do
    if not esp or k == esp then for _, x in ipairs(c[k]) do x.esp = k; l[#l + 1] = x end end
  end
  return l
end

-- mio: lo de MiReparto60. Estados: vacio, igual, variante (solo cambian puntos libres), encaja (aún cabe), distinta.
function GL.CompararReparto60(clase, mio, conf, nivel)
  local a = GL.Arbol60(clase)
  local pts = conf and GL.LeerReparto60(clase, conf.reparto)
  if not (a and mio and pts) then return nil end
  local libres = conf.libres and GL.LeerReparto60(clase, conf.libres) or { {}, {}, {} }
  local r = { iguales = 0, faltan = {}, sobran = {}, puntosFaltan = 0, puntosSobran = 0, clavesFaltan = 0 }
  local union = { {}, {}, {} }
  for i = 1, 3 do
    for j, t in ipairs(a.ramas[i].talentos) do
      local yo, el = mio.pts[i][j] or 0, pts[i][j] or 0
      r.iguales = r.iguales + math.min(yo, el)
      local clave = el - math.min(el, libres[i][j] or 0)
      if yo < el then
        local c = math.max(0, clave - yo)
        r.faltan[#r.faltan + 1] = { t = t, n = el - yo, clave = c }
        r.puntosFaltan = r.puntosFaltan + el - yo
        r.clavesFaltan = r.clavesFaltan + c
      elseif yo > el then
        r.sobran[#r.sobran + 1] = { t = t, n = yo - el }
        r.puntosSobran = r.puntosSobran + yo - el
      end
      local u = math.max(yo, clave)
      if u > 0 then union[i][j] = u end
    end
  end
  r.gastados = mio.gastados
  r.hastaTope = math.max(0, TOPE - mio.gastados)
  r.pendientes = math.max(0, math.min(math.max((tonumber(nivel) or 60) - 9, 0), TOPE) - mio.gastados)
  r.reasignar = math.max(0, r.clavesFaltan - r.hastaTope)
  -- Que quepan los puntos no basta: con lo que llevas, los talentos clave tienen que tener la fila abierta y el requisito.
  if r.reasignar == 0 and r.clavesFaltan > 0 and not GL.ValidarReparto60(clase, union, TOPE) then r.faltaAcceso = true end
  if mio.gastados == 0 then r.estado = "vacio"
  elseif r.puntosFaltan == 0 and r.puntosSobran == 0 and mio.sinIdentificar == 0 then r.estado = "igual"
  elseif r.clavesFaltan == 0 then r.estado = "variante"
  elseif r.reasignar == 0 then r.estado = "encaja"
  else r.estado = "distinta" end
  return r
end

-- La configuración acreditada a la que más se parece lo que llevas (menos puntos por reasignar; luego, más coincidencias).
function GL.MasParecida60(clase, mio, nivel)
  local mejor, rm
  for _, x in ipairs(GL.Configuraciones60(clase)) do
    local r = GL.CompararReparto60(clase, mio, x, nivel)
    if r and (not rm or r.reasignar < rm.reasignar or (r.reasignar == rm.reasignar and r.iguales > rm.iguales)) then mejor, rm = x, r end
  end
  return mejor, rm
end

-- Proveedor para otros módulos: configuración de 60 de una especialización y modalidad (jce, jcj o prebanda), o nil.
function GL.ProveedorTalentos60(clase, rama, modalidad)
  for _, x in ipairs(GL.Configuraciones60(clase, rama)) do
    if x.uso == modalidad then
      return { reparto = x.reparto, nombre = x.nombre, nombreEN = x.nombreEN, fuente = x.fuente, fuenteEN = x.fuenteEN, compilacion = x.compilacion, grado = x.grado, gradoEN = x.gradoEN }
    end
  end
end

------------------------------------------------------------------------
-- Pestaña Talentos
------------------------------------------------------------------------
local USOS = { "jce", "prebanda", "jcj" }
local USO = {
  jce = { "Bandas y jefes", "Raids and bosses" }, prebanda = { "Mazmorras (Pre-banda)", "Dungeons (Pre-raid)" }, jcj = { "JcJ", "PvP" },
}
function GL.UsoTalentos60()
  local u = DB().talUso60
  if USO[u or ""] then return u end
  -- sin elegir, lo mismo que la última sección de equipo que abriste (Equipo JcE o Equipo JcJ)
  local R = GL.EquipoRecomendaciones
  local ok, m, f = pcall(function() return R.Modalidad(), R.Fase() end)
  if ok and m == "pvp" then return "jcj" end
  return ok and f == "prebanda" and "prebanda" or "jce"
end

local function Clase()
  if type(UnitClass) ~= "function" then return nil end
  local ok, _, c = pcall(UnitClass, "player")
  if ok and type(c) == "string" and not (issecretvalue and issecretvalue(c)) then return c end
end
local function Nombre(mio, t) return mio and mio.nombres[t] or T(t.es, t.en) end
local function NombreConf(x) return T(x.nombre, x.nombreEN or x.nombre) end

-- Configuraciones que se ofrecen: las de tu especialización para el uso elegido.
local function Ofrecidas(clase)
  local esp, uso, l = DB().especializacion, GL.UsoTalentos60(), {}
  local todas = GL.Configuraciones60(clase, esp)
  if #todas == 0 then
    local R = GL.RUTA
    todas = GL.Configuraciones60(clase, R and R.perfilEquipo)
  end
  for _, x in ipairs(todas) do if x.uso == uso then l[#l + 1] = x end end
  return l, uso
end

local function Lista(mio, l, signo)
  local s = {}
  for _, x in ipairs(l) do s[#s + 1] = Nombre(mio, x.t) .. " " .. signo .. x.n end
  return table.concat(s, ", ")
end

local MOTIVO = {
  pendientes = { "Tienes cambios de talentos sin aplicar. Aplícalos o descártalos y vuelvo a mirar.", "You have talent changes that are not applied yet. Apply or discard them and I will look again." },
  otroarbol = { "No reconozco la mayoría de los talentos que me da el juego: puede que el árbol haya cambiado.", "I do not recognise most of the talents the game gives me: the tree may have changed." },
}
local SIN = { "El juego no me deja leer tus talentos ahora mismo. No es que estén mal: no lo sé.", "The game is not letting me read your talents right now. That does not mean they are wrong: I do not know." }

-- Texto de la comparación. Sirve igual para la tarjeta y para las pruebas.
function GL.TextoComparacion60(clase, conf, nivel)
  local mio, motivo = GL.MiReparto60(clase)
  local gris, fin, ama, ver = C.GRIS or "", C.FIN or "", C.AMARILLO or "", C.VERDE or ""
  local pts = GL.LeerReparto60(clase, conf.reparto)
  local cab = GL.ReglasReparto60(pts)
  local pie = gris .. T(conf.nota or "", conf.notaEN or conf.nota or "") .. ((conf.nota and " ") or "") ..
    T("Fuente: ", "Source: ") .. T(conf.fuente or "?", conf.fuenteEN or conf.fuente or "?") .. ". " .. T(conf.grado or "", conf.gradoEN or conf.grado or "") .. "." .. fin
  if not mio then
    local m = MOTIVO[motivo or ""] or SIN
    return ama .. T("Estado desconocido", "Unknown state") .. fin, T(m[1], m[2]) .. "\n" .. pie, cab, nil
  end
  local r = GL.CompararReparto60(clase, mio, conf, nivel)
  local l = {}
  local titulo
  local function P(n) return T(n == 1 and " punto" or " puntos", n == 1 and " point" or " points") end
  if r.estado == "vacio" then
    titulo = gris .. T("Aún no has puesto talentos", "No talents spent yet") .. fin
  elseif r.estado == "igual" then
    titulo = ver .. T("Llevas justo esta configuración", "You have exactly this build") .. fin
  elseif r.estado == "variante" then
    titulo = ver .. T("Variante válida de esta configuración", "Valid variant of this build") .. fin
    l[#l + 1] = T("Tienes todos sus talentos clave. Lo que cambia son puntos que se pueden poner a gusto.", "You have all its key talents. What differs are points you can place as you like.")
  elseif r.estado == "encaja" then
    titulo = ver .. T("Vas camino de esta configuración", "You are on the way to this build") .. fin
    l[#l + 1] = r.faltaAcceso and T("Los puntos te alcanzan, pero alguna fila o requisito aún no está abierto.", "You have enough points, but a row or requirement is not open yet.")
      or T("Te cabe entera sin reasignar nada.", "It still fits without resetting anything.")
  else
    titulo = ama .. T("Tu reparto es otro", "You have a different build") .. fin
    local otra, ro = GL.MasParecida60(clase, mio, nivel)
    if otra and otra ~= conf and ro and (ro.estado == "igual" or ro.estado == "variante" or ro.estado == "encaja") then
      l[#l + 1] = ver .. T("Es válido: ", "It is valid: ") .. fin .. T("coincide con «", "it matches \"") .. NombreConf(otra) .. T("».", "\".")
    end
    l[#l + 1] = T("Para llegar a esta habría que reasignar ", "To reach this one you would reset ") .. r.reasignar .. P(r.reasignar) .. "."
  end
  if mio.gastados > 0 then
    l[#l + 1] = T("Coinciden ", "Matching: ") .. r.iguales .. T(" de tus ", " of your ") .. mio.gastados .. P(mio.gastados) .. "."
  end
  if r.pendientes > 0 then l[#l + 1] = T("Te quedan por poner ", "Still to spend: ") .. r.pendientes .. P(r.pendientes) .. "." end
  local claves, otros = {}, {}
  for _, x in ipairs(r.faltan) do if x.clave > 0 then claves[#claves + 1] = x else otros[#otros + 1] = x end end
  if #claves > 0 and r.estado ~= "vacio" then
    l[#l + 1] = ama .. T("Te faltan: ", "Missing: ") .. fin .. Lista(mio, claves, "+") .. "."
    -- por qué importan los dos más altos del árbol
    table.sort(claves, function(x, y) if x.t.fila ~= y.t.fila then return x.t.fila > y.t.fila end return x.t.pos < y.t.pos end)
    for i = 1, math.min(2, #claves) do
      local t = claves[i].t
      local s = GL.ResumenTalento and GL.ResumenTalento({ nombre = t.es .. " (" .. t.en .. ")" })
      if s then l[#l + 1] = gris .. Nombre(mio, t) .. ": " .. string.gsub(s, "^[^:]*: ", "") .. fin end
    end
  end
  if #otros > 0 and r.estado ~= "vacio" then l[#l + 1] = gris .. T("Sin prisa (puntos libres): ", "No rush (free points): ") .. Lista(mio, otros, "+") .. "." .. fin end
  if #r.sobran > 0 then l[#l + 1] = T("Tienes de más: ", "Extra: ") .. Lista(mio, r.sobran, "+") .. "." end
  if mio.parcial then
    l[#l + 1] = ama .. (mio.sinIdentificar > 0 and (T("Hay ", "There are ") .. mio.sinIdentificar .. P(mio.sinIdentificar) .. T(" en talentos que no identifico: no los cuento como error.", " in talents I cannot identify: I do not count them as wrong."))
      or T("Una parte del árbol no se deja leer: puede faltar algo en esta lista.", "Part of the tree cannot be read: something may be missing from this list.")) .. fin
  end
  l[#l + 1] = pie
  return titulo, table.concat(l, "\n"), cab, r
end

-- 10.2.4: los datos de la comparación para la vista nueva (VistaPersonaje103.lua); nil si no hay configuraciones de tu clase
-- { usos, uso, lista, n, conf, puntos, mio, motivo, r, parecida }
function GL.Comparacion103(nivel)
  local clase = Clase()
  if not clase or not GL.CONFIG60 or not GL.CONFIG60[clase] then return nil end
  local l, uso = Ofrecidas(clase)
  local d = { usos = {}, uso = uso, lista = l }
  for i, u in ipairs(USOS) do d.usos[i] = { u, T(USO[u][1], USO[u][2]) } end
  d.n = tonumber(DB().talConf60) or 1
  if d.n < 1 or d.n > #l then d.n = 1 end
  d.conf = l[d.n]
  if not d.conf then return d end
  d.puntos = GL.ReglasReparto60(GL.LeerReparto60(clase, d.conf.reparto))
  local motivo
  d.mio, motivo = GL.MiReparto60(clase)
  if not d.mio then local m = MOTIVO[motivo or ""] or SIN; d.motivo = T(m[1], m[2]); return d end
  d.r = GL.CompararReparto60(clase, d.mio, d.conf, nivel)
  if d.r and d.r.estado == "distinta" then
    local otra, ro = GL.MasParecida60(clase, d.mio, nivel)
    if otra and otra ~= d.conf and ro and (ro.estado == "igual" or ro.estado == "variante" or ro.estado == "encaja") then d.parecida = otra end
  end
  return d
end
GL.NombreConf60, GL.NombreTalento60 = NombreConf, Nombre

local pieza = {}
GL._Comparador60 = pieza   -- para las pruebas
-- Pinta el desplegable y su tarjeta desde y. Devuelve la y de debajo.
function GL.PintarComparador60(panel, y, ancho, refrescar, solo)   -- solo: sin el desplegable (vista nueva, 10.2.4)
  local clase = Clase()
  if not clase or not GL.CONFIG60 or not GL.CONFIG60[clase] or not GL.CrearTarjeta96 then return y end
  if not pieza.desp then
    pieza.desp = GL.CrearDesplegable96(panel, "talCompara60", refrescar)
    pieza.tarjeta = GL.CrearTarjeta96(panel)
  end
  if solo then pieza.desp:Hide()
  else y = y + pieza.desp:Pintar(y, T("Comparar con una configuración de nivel 60", "Compare with a level 60 build")) + 6 end
  if not solo and not pieza.desp:Abierto() then pieza.tarjeta:Hide(); return y end
  local l, uso = Ofrecidas(clase)
  local function CambiarUso()
    local i = 1
    for k, u in ipairs(USOS) do if u == uso then i = k end end
    DB().talUso60 = USOS[i % #USOS + 1]; DB().talConf60 = nil
    if refrescar then refrescar() end
  end
  local botones = { { T("Cambiar uso", "Change use"), CambiarUso, 104, { T("Uso de la configuración", "What the build is for"), T("Ahora: ", "Now: ") .. T(USO[uso][1], USO[uso][2]) .. ". " .. T("Pulsa para pasar al siguiente. No cambia tus talentos.", "Click for the next one. It does not change your talents.") } } }
  if #l == 0 then
    y = y + pieza.tarjeta:Pintar(y, ancho, (C.GRIS or "") .. T(USO[uso][1], USO[uso][2]) .. (C.FIN or ""), "", T("No hay ninguna configuración acreditada de tu especialización para este uso.", "There is no accredited build of your specialization for this use."), botones) + 8
    return y
  end
  local n = tonumber(DB().talConf60) or 1
  if n < 1 or n > #l then n = 1 end
  local x = l[n]
  if #l > 1 then
    botones[2] = { T("Otra variante", "Other variant"), function() DB().talConf60 = n % #l + 1; if refrescar then refrescar() end end, 104,
      { T("Otra configuración válida", "Another valid build"), T("Hay ", "There are ") .. #l .. T(" para este uso. No cambia tus talentos.", " for this use. It does not change your talents.") } }
  end
  local nivel = UnitLevel and UnitLevel("player") or 1
  local titulo, texto, cab = GL.TextoComparacion60(clase, x, nivel)
  texto = titulo .. "\n" .. texto
  y = y + pieza.tarjeta:Pintar(y, ancho, (C.BLANCO or "") .. NombreConf(x) .. (C.FIN or ""), (C.GRIS or "") .. T(USO[uso][1], USO[uso][2]) .. " · " .. cab .. (C.FIN or ""), texto, botones) + 8
  return y
end
function GL.OcultarComparador60()
  if pieza.desp then pieza.desp:Hide(); pieza.tarjeta:Hide() end
end

-- Contrato con el módulo de leveo: si está, usa estas configuraciones como destino a nivel 60. Sin él no pasa nada.
if GL.alIniciar then
  table.insert(GL.alIniciar, function()
    local leveo = GL.TalentosLeveo
    if type(leveo) == "table" and type(leveo.Proveedor60) == "function" then pcall(leveo.Proveedor60, GL.ProveedorTalentos60) end
  end)
end
