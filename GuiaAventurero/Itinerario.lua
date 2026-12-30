-- Itinerario.lua: en qué orden se visitan los pasos de la ruta.
-- Los pasos no se mueven: su índice «sección:paso» sigue siendo la identidad de notas, tiempos y guardados. Este módulo
-- decide cuál toca después y es la única fuente para la ventana, la compacta, la franja, «Siguiente» y el avance solo:
--   1. la ruta base, en su orden;
--   2. antes de salir de una zona, las misiones extra que se pueden hacer en ella, agrupadas por cercanía;
--   3. si vas corto de nivel, una zona con varias misiones extra de tu nivel;
--   4. las cadenas de la ruta base que dependen de una misión anterior sin hacer.
-- Las rutas propias (Editor.lua) conservan el orden físico. Sin estimaciones de experiencia: solo nivel, requisitos y mapa.
local _, GL = ...
if type(GL) ~= "table" then return end

local MARGEN_ARRIBA = 2     -- niveles por encima del tuyo que puede tener una extra
local MARGEN_ABAJO = 3      -- niveles por debajo (sin límite en Completa)
local DEFICIT = 2           -- niveles por debajo del paso base a partir de los que se busca otra zona
local MIN_ZONA, MIN_OTRO = 3, 6   -- misiones disponibles que justifican un viaje: mismo continente, otro continente
local MIN_PARADO = 2              -- lo mismo si la ruta ya no puede seguir sin subir de nivel
local RADIO, MAX_GRUPO = 8, 5     -- recogidas a menos de esto (en % del mapa) y misiones como mucho por salida
local MAX_PREVIAS = 6
local RESERVA_DIARIO = 18   -- huecos del diario que las misiones de grupo y de mazmorra dejan libres
local MARGEN_PREVIA = 8      -- una cadena anterior más baja que esto casi no da experiencia: no se recupera (salvo en Completa)

local KALIMDOR = { [2521]=false, [2482]=true, [2652]=true, [1411]=true, [1412]=true, [1413]=true, [1454]=true, [1456]=true, [1457]=true }
for m = 1438, 1452 do KALIMDOR[m] = true end
local function Continente(m) if m == 2521 then return "Z" end; return KALIMDOR[m] and "K" or "R" end

local function DB() return GuiaAventureroDB end
function GL.ItinerarioActivo()
  local r = GL.RUTA
  return type(DB()) == "table" and r and not r.propia and r.inicio and type(r.secciones) == "table" or false
end
local function Estado()
  local db = DB()
  if type(db.itinerario) ~= "table" then db.itinerario = {} end
  local e = db.itinerario
  if e.ruta ~= GL.RUTA.id or e.inicio ~= GL.RUTA.inicio then
    for k in pairs(e) do e[k] = nil end
    e.ruta, e.inicio = GL.RUTA.id, GL.RUTA.inicio
  end
  if type(e.omitidas) ~= "table" then e.omitidas = {} end
  if type(e.omitidos) ~= "table" then e.omitidos = {} end
  return e
end
local function Clave(s, i) return s .. ":" .. i end

------------------------------------------------------------------------
-- Índice de la ruta cargada: solo lectura, una vez por ruta
------------------------------------------------------------------------
local idx
local function Indice()
  local r = GL.RUTA
  if idx and idx.ruta == r and idx.secciones == r.secciones then return idx end
  idx = { ruta = r, secciones = r.secciones, base = {}, posBase = {}, porClave = {}, porMapa = {}, baseMapa = {}, porPaso = {}, recoge = {}, sigue = {}, deSeccion = {} }
  for s, sec in ipairs(r.secciones) do
    idx.deSeccion[s] = {}
    for i, p in ipairs(sec.pasos) do
      local e = { p = p, s = s, i = i, k = Clave(s, i) }
      idx.porClave[e.k], idx.porPaso[p] = e, e
      if p.extra then
        local vistos = {}
        for _, w in ipairs(p.wp or {}) do
          e.q = e.q or w.q
          if w.m and not vistos[w.m] then
            vistos[w.m] = true
            idx.porMapa[w.m] = idx.porMapa[w.m] or {}
            table.insert(idx.porMapa[w.m], e)
          end
        end
      elseif not (p.meta and p.aplazado) then
        table.insert(idx.deSeccion[s], e)
      end
      for _, w in ipairs(p.wp or {}) do
        if w.q then
          local l = w.a == "A" and idx.recoge or idx.sigue
          l[w.q] = l[w.q] or {}
          if l[w.q][#l[w.q]] ~= e then table.insert(l[w.q], e) end
        end
      end
    end
    if GL.OrdenarBase then idx.deSeccion[s] = GL.OrdenarBase(idx.deSeccion[s]) end
    for _, e in ipairs(idx.deSeccion[s]) do
      idx.base[#idx.base + 1] = e
      e.n = #idx.base
      idx.posBase[e.k] = e.n
      local vistos = {}
      for _, w in ipairs(e.p.wp or {}) do
        if w.q and w.a ~= "A" and w.m and not vistos[w.m] then
          vistos[w.m] = true
          idx.baseMapa[w.m] = idx.baseMapa[w.m] or {}
          table.insert(idx.baseMapa[w.m], e)
        end
      end
    end
  end
  return idx
end
local function Actual() local db = DB(); return Indice().porClave[Clave(db.seccion, db.paso)] end
-- La primera entrada de la ruta base en esa posición o después.
local function BaseDesde(e)
  if e.n then return e.n end
  local I = Indice()
  for s = e.s, #GL.RUTA.secciones do
    for _, b in ipairs(I.deSeccion[s]) do if s > e.s or b.i > e.i then return b.n end end
  end
  return #I.base + 1
end

------------------------------------------------------------------------
-- Estilos: qué misiones extra entran en cada uno
------------------------------------------------------------------------
local function EstiloRuta() return DB().estiloRuta or "normal" end
local function Tipo(q) return (GL.TiposMisionRuta and GL.TiposMisionRuta[q]) or (GL.ELITE_RUTA and GL.ELITE_RUTA[q] and 1) or nil end
function GL.PideGrupoRuta(q)
  local t = Tipo(q)
  if not t and GL.WH and type(GL.WH.grupo) == "table" and GL.WH.grupo[q] then t = 1 end
  return t
end
-- rapida: ninguna. normal: las que se hacen solo. mazmorras: además las de mazmorra. completa: todas.
local function EntraEnEstilo(q, estilo)
  if estilo == "completa" then return true end
  if estilo == "rapida" then return false end
  local t = GL.PideGrupoRuta(q)
  if not t then return true end
  return estilo == "mazmorras" and t == 81
end
GL.EntraEnEstilo = EntraEnEstilo   -- MazmorrasLeveo.lua

------------------------------------------------------------------------
-- Qué se puede hacer ahora
------------------------------------------------------------------------
-- c (contexto): mapa, nivel, estilo, huecos y, al mirar por adelantado, lo que se da por entregado (hechas) o visto.
local function Contexto()
  return { mapa = GL.MapaUnidadR14(), nivel = GL.NivelJugadorR14(), estilo = EstiloRuta(), huecos = GL.HuecosDiarioR18(), hechas = {}, vistos = {} }
end
local function Primera(p, c)
  for _, w in ipairs(p.wp or {}) do
    if w.q and not c.hechas[w.q] then
      local h = GL.DestinoHecho(w)
      if h == nil then return nil end
      if h == false then return w end
    end
  end
end
local function Pospuesta(w) return GL.Marcado and GL.Marcado("pospuestos", w) end

local function MuyBaja(e, w, c)
  local niv = GL.requisitosRuta[w.q] and GL.requisitosRuta[w.q][2] or GL.RUTA.secciones[e.s].max
  return niv and c.nivel and c.estilo ~= "completa" and niv < c.nivel - MARGEN_PREVIA
end

-- Primer destino pendiente de una extra que se puede hacer ahora; nil si no toca.
local function Disponible(e, c)
  if c.vistos[e.k] or c.estilo == "rapida" or not c.nivel then return nil end
  local w = Primera(e.p, c)
  if not w or Pospuesta(w) or Estado().omitidas[w.q] then return nil end
  local activa = GL.MisionEnDiario(w.q)
  if activa == true then
    if GL.MisionFallidaR51 and GL.MisionFallidaR51(w.q) == true then return nil end
    -- 10.2.2: aceptada hace muchos niveles y a medias: sus objetivos ya casi no dan experiencia. Si está lista, se entrega.
    if w.a == "C" and MuyBaja(e, w, c) then return nil end
    return w
  end
  if activa == nil or w.a ~= "A" or (c.huecos and c.huecos <= 0) then return nil end
  if e.p.nivel > c.nivel + MARGEN_ARRIBA or (c.estilo ~= "completa" and c.nivel > e.p.nivel + MARGEN_ABAJO) then return nil end
  if not EntraEnEstilo(w.q, c.estilo) then return nil end
  -- Las de grupo y de mazmorra pueden quedarse mucho tiempo en el diario: siempre dejan sitio para las de la ruta.
  if c.huecos and c.huecos <= RESERVA_DIARIO and GL.PideGrupoRuta(w.q) then return nil end
  if GL.PuedeAceptarRuta(w.q, c.hechas) ~= true then return nil end
  return w, true
end
local function EnMapa(m, c)
  return m == c.mapa or (not c.previsto and GL.EnMapaR14 and GL.EnMapaR14(m)) or false
end
local function DeMapa(m, c)
  local l = {}
  for _, e in ipairs(Indice().porMapa[m] or {}) do
    local w, nueva = Disponible(e, c)
    if w and w.m == m then l[#l + 1] = { e = e, w = w, nueva = nueva } end
  end
  return l
end

------------------------------------------------------------------------
-- Salidas: varias misiones que se recogen juntas, se hacen de una vez y se entregan al volver
------------------------------------------------------------------------
local function Dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
local function Excluyentes(a, b)
  for _, par in ipairs({ { a, b }, { b, a } }) do
    local r = GL.requisitosRuta[par[1]]
    for _, campo in ipairs({ "excluye", "todas", "alguna" }) do
      for _, q in ipairs((r and r[campo]) or {}) do if q == par[2] then return true end end
    end
    if r and (r.antesDe == par[2] or r.desde == par[2] or r.desactiva == par[2]) then return true end
  end
  return false
end
-- Lo que se puede hacer de una extra sin salir de la zona m: lo ya hecho y lo pendiente seguido en ella. Lo que
-- queda en otra zona se ofrece cuando se pasa por allí, en vez de cruzar el mundo por una sola entrega.
local function EnZona(p, m, hechas)
  local l = {}
  for _, w in ipairs(p.wp) do
    local h = hechas and hechas[w.q] or GL.DestinoHecho(w) == true
    if w.m ~= m and not h then break end
    if w.m == m then l[#l + 1] = w end
  end
  return l
end
-- Solo misiones con destinos completos y sin tratamiento propio.
local function Agrupable(e, m)
  local p = e.p
  if p.viaje or p.comprobar or p.grupoTirionR41 then return false end
  for _, w in ipairs(p.wp) do
    if w.q ~= e.q or w.alternativa or w.objetivoItemR22 or type(w.x) ~= "number" or type(w.y) ~= "number" then return false end
  end
  return #p.wp > 0
end
local function Salida(m, c)
  local l = DeMapa(m, c)
  if #l == 0 then return nil end
  local pos
  if m == c.mapa and not c.previsto and GL.PosicionJugador then
    local ok, mp, x, y = pcall(GL.PosicionJugador)
    if ok and mp == m and x and y then pos = { x = x * 100, y = y * 100 } end
  end
  pos = pos or (c.pos and c.pos.m == m and c.pos) or nil
  -- La más cercana; sin posición, la recogida con más compañeras alrededor.
  local mejor, valor
  for _, o in ipairs(l) do
    local v
    if pos then v = Dist(pos, o.w)
    else
      v = 0
      for _, x in ipairs(l) do if Dist(x.w, o.w) <= RADIO then v = v - 1 end end
    end
    if not mejor or v < valor or (v == valor and (o.e.p.nivel < mejor.e.p.nivel or (o.e.p.nivel == mejor.e.p.nivel and o.e.q < mejor.e.q))) then mejor, valor = o, v end
  end
  local grupo = { mejor.e.q }
  if Agrupable(mejor.e, m) then
    local cerca = {}
    for _, o in ipairs(l) do
      if o ~= mejor and Agrupable(o.e, m) and (o.w.a ~= "A" or Dist(o.w, mejor.w) <= RADIO) then cerca[#cerca + 1] = o end
    end
    table.sort(cerca, function(a, b)
      local da, db = Dist(a.w, mejor.w), Dist(b.w, mejor.w)
      if da ~= db then return da < db end
      return a.e.q < b.e.q
    end)
    local libres = (c.huecos or MAX_GRUPO) - (mejor.nueva and 1 or 0)
    for _, o in ipairs(cerca) do
      if #grupo >= MAX_GRUPO then break end
      local vale = not o.nueva or libres > 0
      for _, q in ipairs(grupo) do if q == o.e.q or Excluyentes(q, o.e.q) then vale = false end end
      if vale then grupo[#grupo + 1] = o.e.q; if o.nueva then libres = libres - 1 end end
    end
  end
  return mejor.e, grupo, #l
end

-- Orden fijo de los destinos de una salida: recogidas, objetivos y entregas, cada bloque por cercanía.
local ordenes = setmetatable({}, { __mode = "k" })
local function EntradaExtra(q)
  for _, e in ipairs(Indice().porQ and Indice().porQ[q] or {}) do return e end
end
local function OrdenSalida(e, grupo, m)
  local I = Indice()
  if not I.porQ then
    I.porQ = {}
    for _, x in pairs(I.porClave) do
      if x.p.extra and x.q then I.porQ[x.q] = I.porQ[x.q] or {}; table.insert(I.porQ[x.q], x) end
    end
    for _, l in pairs(I.porQ) do table.sort(l, function(a, b) return a.s < b.s or (a.s == b.s and a.i < b.i) end) end
  end
  local por = ordenes[e.p]
  if not por then por = {}; ordenes[e.p] = por end
  local clave = m .. ":" .. table.concat(grupo, ",")
  if por.clave == clave then return por.lista, por.miembros end
  local lista, miembros = {}, { [e.q] = e }
  local quedan = { A = {}, C = {}, T = {} }
  for i, q in ipairs(grupo) do
    local x = i == 1 and e or EntradaExtra(q)
    if x then
      miembros[q] = x
      for _, w in ipairs(x.p.wp) do if w.m == m then table.insert(quedan[w.a] or quedan.C, w) end end
    end
  end
  local desde = (quedan.A[1] or quedan.C[1] or quedan.T[1])
  for _, a in ipairs({ "A", "C", "T" }) do
    local l = quedan[a]
    while #l > 0 do
      local k = 1
      for j = 2, #l do if Dist(l[j], desde) < Dist(l[k], desde) then k = j end end
      desde = table.remove(l, k)
      lista[#lista + 1] = desde
    end
  end
  por.clave, por.lista, por.miembros = clave, lista, miembros
  return lista, miembros
end

------------------------------------------------------------------------
-- El siguiente paso
------------------------------------------------------------------------
local function Vista(p) return (GL.PasoDisponibleNavegacionR29 or GL.PasoDisponible)(p) end
-- Lo que queda por hacer de la misión q en un paso.
local function Suya(p, q, activa)
  for _, w in ipairs(p.wp or {}) do
    if w.q == q and (w.a == "A") ~= activa and GL.DestinoHecho(w) == false then return w end
  end
end
-- Una misión anterior sin hacer que desbloquea este paso y se puede recoger en su zona o donde estás.
local function Previa(e, c)
  local destino
  for _, w in ipairs(e.p.wp or {}) do
    if w.q and w.a == "A" and not GL.MisionCompletada(w.q) and GL.MisionEnDiario(w.q) == false then destino = w; break end
  end
  if not destino then return nil end
  local vistas, hallada = {}, nil
  local function Buscar(q, prof)
    if prof > MAX_PREVIAS or vistas[q] or hallada then return end
    vistas[q] = true
    local r = GL.requisitosRuta[q]
    if not r then return end
    local faltan = {}
    for _, x in ipairs(r.todas or {}) do if GL.HistorialRequisitoR37(x) == false then faltan[#faltan + 1] = x end end
    if r.alguna then
      local ok
      for _, x in ipairs(r.alguna) do if GL.HistorialRequisitoR37(x) ~= false then ok = true end end
      if not ok then for _, x in ipairs(r.alguna) do faltan[#faltan + 1] = x end end
    end
    for _, x in ipairs(faltan) do
      -- Aceptada: toca su objetivo o su entrega. Sin aceptar: toca recogerla.
      local activa = GL.MisionEnDiario(x)
      for _, o in ipairs(activa ~= nil and (activa and Indice().sigue or Indice().recoge)[x] or {}) do
        if not c.vistos[o.k] and not Estado().omitidos[o.k] and not Estado().omitidas[x] and not Vista(o.p).noAplicableR5 then
          local w = Suya(o.p, x, activa)
          if w and (activa or not MuyBaja(o, w, c)) and (w.m == destino.m or EnMapa(w.m, c)) and not Pospuesta(w)
            and (activa or (EntraEnEstilo(x, "normal") and GL.PuedeAceptarRuta(x) == true)) then
            hallada = o; return
          end
        end
      end
      if not activa then Buscar(x, prof + 1) end
    end
  end
  Buscar(destino.q, 1)
  return hallada
end
-- Un paso base que se cumple dentro de una mazmorra solo entra en los estilos que las incluyen, o si ya llevas la misión.
-- 4148 pertenece a la misma cadena, pero su objetivo es una planta de Un'Goro.
local FUERA_MAZMORRA = { [4148] = true }
local function EsDeMazmorra(q) return GL.PideGrupoRuta(q) == 81 and not FUERA_MAZMORRA[q] end
local function MazmorraOpcional(e, c)
  if e.p.extra or c.estilo == "mazmorras" or c.estilo == "completa" then return false end
  local w = Primera(e.p, c)
  return w ~= nil and w.a == "A" and EsDeMazmorra(w.q)   -- con la misión en el diario, lo pendiente ya no es recogerla
end
local function Saltable(e, c)
  if c.vistos[e.k] or MazmorraOpcional(e, c) then return true end
  if not GL.PuedeSaltar(e.s, e.i) then return false end
  if c.previsto and next(c.hechas) then
    -- Al mirar por adelantado, un paso que se abre al entregar el de ahora no es un hueco.
    for _, w in ipairs(e.p.wp or {}) do
      if w.q and w.a == "A" and GL.DestinoHecho(w) == false and GL.PuedeAceptarRuta(w.q, c.hechas) == true then return false end
    end
  end
  return true
end
local function PasoBase(n, c)
  local I = Indice()
  for k = n, #I.base do
    local e = I.base[k]
    if not Saltable(e, c) then return e end
    if not c.previsto and Vista(e.p).noAplicableR5 then
      local x = Previa(e, c)
      if x then return x, e end
    end
  end
end
local function MapaDe(e, c)
  local w = Primera(e.p, c)
  if w then return w.m end
  for _, d in ipairs(e.p.wp or {}) do if d.m then return d.m end end
end
-- Un paso con una misión pendiente que pide grupo: saltarlo es una decisión, no un descuido.
local function PasoDeGrupo(p)
  for _, w in ipairs(p.wp or {}) do
    if w.q and GL.PideGrupoRuta(w.q) and GL.DestinoHecho(w) == false then return true end
  end
  return false
end
-- El paso que acabas de saltar con «Siguiente» no vuelve hasta que hagas otro o subas de nivel.
local function Reciente(k, c)
  local st = Estado()
  return st.recien == k and st.recienNivel == c.nivel
end
-- Una misión de la ruta que ya llevas y cuyo paso quedó atrás (empezaste la guía con ella o cambiaste de sección) se
-- termina al pasar por su zona: la entrega siempre; el objetivo, si aún es de tu nivel.
local function Atrasada(c, n, m, salvo)
  local objetivo
  for _, e in ipairs(Indice().baseMapa[m] or {}) do
    if e.n >= n then break end
    if e.k ~= salvo and not c.vistos[e.k] and not Estado().omitidos[e.k] and not PasoDeGrupo(e.p) then
      for _, w in ipairs(e.p.wp) do
        if w.q and w.a ~= "A" and w.m == m and GL.MisionEnDiario(w.q) == true and GL.DestinoHecho(w) == false and not Pospuesta(w)
          and not (GL.MisionFallidaR51 and GL.MisionFallidaR51(w.q) == true) then
          local lista = GL.ObjetivosListos(w.q)
          if (w.a == "T" and lista) or (w.a == "C" and not lista and not objetivo and not MuyBaja(e, w, c)) then
            local v = Vista(e.p)
            if not v.noAplicableR5 and not v.espera and not v.meta and GL.EstadoPaso(v) == "pendiente" then
              if w.a == "T" then return e end
              objetivo = e
            end
          end
        end
      end
    end
  end
  return objetivo
end
-- Un paso base que te saltaste en esta zona se ofrece otra vez, una sola, antes de irte.
local function Omitido(c, salvo)
  for k, veces in pairs(Estado().omitidos) do
    local e = Indice().porClave[k]
    if veces == 1 and e and k ~= salvo and not Reciente(k, c) and not c.vistos[k] and not PasoDeGrupo(e.p) then
      local w = Primera(e.p, c)
      if w and EnMapa(w.m, c) and not (GL.MisionEnDiario(w.q) ~= true and MuyBaja(e, w, c)) then
        -- Si abandonaste una de sus misiones, lo que queda a la vista puede estar hecho: ofrecerlo dejaría «Siguiente» sin salida.
        local v = Vista(e.p)
        -- Con el diario lleno no se puede recoger: se ofrecerá cuando haya sitio.
        if not v.noAplicableR5 and not v.espera and GL.EstadoPaso(v) ~= "hecho" then return e end
      end
    end
  end
end
local function OtraZona(c, destino, parado)
  local mejor, valor
  for m in pairs(Indice().porMapa) do
    local pide = GL.nivelViajeZona and GL.nivelViajeZona[m]
    if (m ~= 2521 or c.mapa == 2521) and not (pide and c.nivel < pide and m ~= c.mapa) then
      local l = DeMapa(m, c)
      local otro = c.mapa and Continente(m) ~= Continente(c.mapa)
      if #l >= (otro and MIN_OTRO or parado and MIN_PARADO or MIN_ZONA) then
        local v = #l - (otro and MIN_OTRO or 0) + (m == destino and MIN_ZONA or 0)
        if not mejor or v > valor or (v == valor and m < mejor) then mejor, valor = m, v end
      end
    end
  end
  return mejor
end

-- Devuelve la entrada que toca, el grupo, el paso base al que se vuelve y, si es otra zona, cuántas misiones hay.
local function Planificar(n, c, salvo)
  local base, espera = PasoBase(n, c)
  if espera then return base, nil, espera end
  local vista = base and Vista(base.p)
  local sinNivel = base and vista.meta and c.nivel and c.nivel < 60
  local final = base and base.p.meta
  local mapa = base and MapaDe(base, c)
  -- Sin huecos en el diario no se puede recoger nada: antes, lo que ya llevas y se puede terminar.
  local lleno = base and vista.espera and c.huecos and c.huecos <= 0
  local seVa = not base or final or sinNivel or lleno or base.p.viaje or (base.p.comprobar and base.p.comprobar.llegar) or (mapa and not EnMapa(mapa, c))
  if seVa and c.mapa and c.nivel and c.nivel < 60 then
    if not c.previsto then
      local o = Omitido(c, salvo)
      if o then return o, nil, base end
      for m in pairs(GL.MapasZonaR14 and GL.MapasZonaR14() or { [c.mapa] = true }) do
        local x = Atrasada(c, base and base.n or n, m, salvo)
        if x then return x, nil, base end
      end
    end
    for m in pairs(GL.MapasZonaR14 and not c.previsto and GL.MapasZonaR14() or { [c.mapa] = true }) do
      local e, grupo = Salida(m, c)
      if e then return e, grupo, base end
    end
    if c.mapa then local e, grupo = Salida(c.mapa, c); if e then return e, grupo, base end end
    if sinNivel or final or lleno or not base or (base.p.nivel and base.p.nivel - c.nivel >= DEFICIT) then
      local z = OtraZona(c, mapa, sinNivel or final or lleno)
      if z then
        local e, grupo, cuantas = Salida(z, c)
        if e then return e, grupo, base, cuantas end
      end
    end
  end
  return base
end

------------------------------------------------------------------------
-- Moverse
------------------------------------------------------------------------
local function Poner(e, grupo, base, cuantas)
  local w = e.p.extra and Primera(e.p, Contexto())
  local db, st = DB(), Estado()
  GL._avanceItinerario = { de = Clave(db.seccion, db.paso), a = e.k, tramo = GL.SeccionTramo() }
  local u = GL._deshacerR16   -- «Atrás» deshace también lo que la guía avanzó sola desde donde te dejó «Siguiente»
  if u and u.llegada and u.llegada[1] == db.seccion and u.llegada[2] == db.paso then u.llegada = { e.s, e.i } end
  db.seccion, db.paso, db.destino, db.destinoR36 = e.s, e.i, 1, nil
  st.extra = (e.p.extra or base) and e.k or nil
  st.vuelve = base and base ~= e and base.k or nil
  st.grupo = grupo and #grupo > 1 and grupo or nil
  st.lejos = cuantas
  st.mapa = w and w.m or nil
  return e.s, e.i
end
local function Reanudar(actual, saltar)
  local st = Estado()
  local I = Indice()
  if st.extra == actual.k and st.vuelve and I.posBase[st.vuelve] then return I.posBase[st.vuelve] end
  local n = BaseDesde(actual)
  return actual.n and saltar and n + 1 or n
end
-- Avance solo: el paso de ahora ya no tiene nada pendiente.
function GL.AvanzarItinerario(saltando)
  local a = GL.ItinerarioActivo() and Actual()
  if not a then return nil end
  local c = Contexto()
  c.vistos[a.k] = true
  local st = Estado()
  if saltando then st.recien, st.recienNivel = saltando, c.nivel
  elseif st.recien ~= a.k then st.recien, st.recienNivel = nil, nil end
  local e, grupo, base, cuantas = Planificar(Reanudar(a, true), c, a.k)
  e = e or Indice().base[#Indice().base]   -- sin nada pendiente: el final de la ruta
  if not e or e == a then return nil end
  return Poner(e, grupo, base, cuantas)
end
-- «Siguiente»: lo pendiente de este paso queda omitido (una extra, hasta «Mi nivel»; un paso base se ofrece otra vez).
function GL.SaltarItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  if not a then return nil end
  local st = Estado()
  local _, v = GL.PasoActual(true)
  local pendiente = v and GL.EstadoPaso(v) == "pendiente" and not v.meta
  if pendiente then
    if a.p.extra then
      for _, w in ipairs(v.wp or {}) do if w.q and GL.DestinoHecho(w) == false then st.omitidas[w.q] = true end end
    else st.omitidos[a.k] = math.min(2, (st.omitidos[a.k] or 0) + 1) end
  end
  local s, i = GL.AvanzarItinerario(pendiente and not a.p.extra and a.k or nil)
  return s, i, pendiente and not a.p.extra and a or nil
end
-- La ruta recalculada deja atrás el paso de ahora: no vuelve como misión anterior, pero se ofrece otra vez en su zona.
function GL.OmitirItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  if a and not a.p.extra then local o = Estado().omitidos; o[a.k] = o[a.k] or 1 end
end
-- «Atrás» sin nada que deshacer: el paso base anterior que te corresponde.
function GL.RetrocederItinerario()
  local a = Actual()
  if not a then return nil end
  local I = Indice()
  for n = (a.p.extra and Reanudar(a) or BaseDesde(a)) - 1, 1, -1 do
    local e = I.base[n]
    if e and not Vista(e.p).noAplicableR5 then return Poner(e) end
  end
end
-- Cuántos pasos base de la sección esperan a la misión de este.
function GL.DependientesItinerario(e)
  local mias, n = {}, 0
  for _, w in ipairs(e.p.wp or {}) do if w.q then mias[w.q] = true end end
  for _, b in ipairs(Indice().deSeccion[e.s]) do
    if e.n and b.n > e.n and Vista(b.p).noAplicableR5 then
      for _, w in ipairs(b.p.wp or {}) do
        local r = w.a == "A" and GL.requisitosRuta[w.q]
        local depende
        for _, campo in ipairs({ "todas", "alguna" }) do for _, q in ipairs((r and r[campo]) or {}) do depende = depende or mias[q] end end
        if depende then n = n + 1; mias[w.q] = true; break end
      end
    end
  end
  return n
end
-- Parado en un paso que pide más nivel: aprovechar las extras que se abran al subir.
function GL.DesvioItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  if not a or a.p.extra then return nil end
  local v = Vista(a.p)
  if not v or not v.meta or v.noAplicableR5 then return nil end
  local e, grupo, base, cuantas = Planificar(a.n or BaseDesde(a), Contexto())
  if not e or e == a then return nil end
  return Poner(e, grupo, base, cuantas)
end
-- Al colocarse en un paso (guardado antiguo, cambio de sección, «Mi nivel»): si no toca, ir al que toca.
local normalizar = GL.NormalizarPasoR5
function GL.NormalizarPasoR5(r, db)
  if r ~= GL.RUTA or db ~= DB() or not GL.ItinerarioActivo() then return normalizar(r, db) end
  local a = Actual()
  if not a then return false end
  local v = Vista(a.p)
  if not v.noAplicableR5 and not (a.p.meta and a.p.aplazado) then return false end
  local antes = GL.AvanzarItinerario()
  if not antes then return false end
  if GL.BloqueoPasoR09 then GL.BloqueoPasoR09(false) end
  return true
end
-- Primer paso base pendiente de una sección, o la misión anterior que lo desbloquea.
function GL.PendienteItinerario(s, desde)
  if not GL.ItinerarioActivo() then return nil end
  local c = Contexto()
  for _, e in ipairs(Indice().deSeccion[s] or {}) do
    if e.i >= (desde or 1) and not Saltable(e, c) then return e.i end
  end
  return false
end
-- Al cambiar de sección a mano: su primer paso pendiente o, si está hecha, el primero que te corresponde. Una sección sin
-- nada para tu personaje se pasa de largo en la dirección pedida.
function GL.EntradaSeccion(s, delta)
  if not GL.ItinerarioActivo() then return s end
  local I, n = Indice(), s
  while I.deSeccion[n] do
    local i = GL.PendienteItinerario(n, 1)
    if i then return n, i end
    for _, e in ipairs(I.deSeccion[n]) do if not Vista(e.p).noAplicableR5 then return n, e.i end end
    n = n + (delta < 0 and -1 or 1)
  end
  return s
end
function GL.PreviaItinerario(s)
  if not GL.ItinerarioActivo() then return nil end
  local c = Contexto()
  for _, e in ipairs(Indice().deSeccion[s] or {}) do
    if not Saltable(e, c) then return nil end
    if Vista(e.p).noAplicableR5 then
      local x = Previa(e, c)
      if x then return x, e end
    end
  end
end
function GL.IrAPreviaItinerario(x, e) return Poner(x, nil, e) end
function GL.OlvidarOmitidosItinerario()
  if not GL.ItinerarioActivo() then return end
  local st = Estado()
  st.omitidas, st.omitidos, st.extra, st.vuelve, st.grupo, st.lejos = {}, {}, nil, nil, nil, nil
  st.recien, st.recienNivel = nil, nil
end
-- Foto para deshacer un avance.
function GL.FotoItinerario()
  if not GL.ItinerarioActivo() then return nil end
  local st, f = Estado(), {}
  for k, v in pairs(st) do
    if type(v) == "table" then local t = {}; for a, b in pairs(v) do t[a] = b end; v = t end
    f[k] = v
  end
  return f
end
function GL.RestaurarItinerario(f) if f and GL.ItinerarioActivo() then DB().itinerario = f end end

------------------------------------------------------------------------
-- Lo que viene después, sin moverse
------------------------------------------------------------------------
-- Hasta n entradas: { s, p, paso }. Supone hecho lo que va delante; no toca el guardado.
function GL.ProximosPasos(n)
  local salida = {}
  local a = GL.ItinerarioActivo() and Actual()
  if not a then
    local db = DB()
    local s, p = db.seccion, db.paso
    for _ = 1, n do
      s, p = GL.PasoDespues(s, p)
      if not s then break end
      salida[#salida + 1] = { s = s, p = p, paso = GL.PasoDisponible(GL.RUTA.secciones[s].pasos[p]) }
    end
    return salida
  end
  local c = Contexto()
  c.previsto = true
  local function Dar(e, wp)
    c.vistos[e.k] = true
    for _, w in ipairs(wp or e.p.wp or {}) do
      if w.q then c.hechas[w.q] = true end
      if w.m then c.mapa, c.pos = w.m, w end
    end
  end
  local _, v = GL.PasoActual(true)
  Dar(a, v and v.wp)
  local desde = Reanudar(a, true)
  for _ = 1, n do
    local e, grupo, base = Planificar(desde, c)
    if not e or e.p.meta and c.nivel == 60 then break end
    local paso
    if grupo and #grupo > 1 then paso = GL.VistaSalida(e, grupo, (Primera(e.p, c) or e.p.wp[1]).m)
    else
      paso = Vista(e.p)
      if paso.noAplicableR5 then paso = e.p end
    end
    salida[#salida + 1] = { s = e.s, p = e.i, paso = paso, extra = e.p.extra }
    Dar(e, paso.wp)
    desde = e.n and e.n + 1 or (base and base.n) or desde
  end
  return salida
end

------------------------------------------------------------------------
-- Vistas: una extra elegida se enseña aunque aún no estés en su zona, y una salida reúne sus destinos
------------------------------------------------------------------------
function GL.ExtraProgramada(p)
  if not p.extra or not GL.ItinerarioActivo() then return false end
  local db = DB()
  local st = db.itinerario
  local e = type(st) == "table" and st.extra and Indice().porPaso[p]
  return e and st.extra == e.k and db.seccion == e.s and db.paso == e.i or false
end
local function Nombre(p)
  local w = p.wp and p.wp[1]
  local n = tostring(w and w.n or ""):gsub("^[^:]+:%s*", ""):gsub("%s*%([^()]*%)$", "")
  return "[" .. n .. "]"
end
local function TextoPaso(wp)
  local n = {}
  for _, w in ipairs(wp) do n[#n + 1] = w.n end
  return table.concat(n, " · ")
end
function GL.VistaSalida(e, grupo, m)
  local lista, miembros = OrdenSalida(e, grupo, m)
  local entra, nombres = {}, {}
  for _, q in ipairs(grupo) do
    local x = miembros[q]
    if x and (GL.MisionEnDiario(q) == true or GL.MisionCompletada(q) or GL.PuedeAceptarRuta(q) == true) then
      for _, w in ipairs(EnZona(x.p, m)) do entra[w] = true end
      nombres[#nombres + 1] = Nombre(x.p)
    end
  end
  local wp = {}
  for _, w in ipairs(lista) do if entra[w] then wp[#wp + 1] = w end end
  local zona = tostring(wp[1] and wp[1].z or "")
  local t = GL.ingles and (#nombres .. " optional quests in " .. zona .. ": " .. table.concat(nombres, ", ") .. ". Pick them up together, complete the objectives on one trip and turn them in on the way back.") or
      (#nombres .. " misiones opcionales en " .. zona .. ": " .. table.concat(nombres, ", ") .. ". Recógelas juntas, haz los objetivos en una sola salida y entrégalas al volver.")
  return { wp = wp, t = t, extraItinerario = true }
end
local function EnvolverSalida(f, conTexto)
  return function(p)
    local v = f(p)
    if not p or not p.extra or not v or v.noAplicableR5 or v.espera or not GL.ExtraProgramada(p) then return v end
    local st = DB().itinerario
    local e = Indice().porPaso[p]
    local grupo = st.grupo
    local s
    if type(grupo) == "table" and #grupo > 1 and grupo[1] == e.q and not (GL.ProteccionUrgenteR51 and GL.ProteccionUrgenteR51(p)) then s = GL.VistaSalida(e, grupo, st.mapa or p.wp[1].m) end
    if s and #s.wp == 0 then s = nil end
    if not s and st.mapa and v.wp then
      local l = EnZona(p, st.mapa)
      if #l > 0 and #l < #p.wp and v.wp == p.wp then
        s = {}
        for k, x in pairs(v) do s[k] = x end
        s.wp = l
        local falta = p.wp[#p.wp]
        if conTexto and falta.m ~= st.mapa then
          s.t = (v.t or TextoPaso(l)) .. (GL.ingles and (" The rest is in " .. tostring(falta.z) .. ": the guide will bring it up when you are there.") or
            (" Lo demás está en " .. tostring(falta.z) .. ": la guía te lo recordará cuando pases por allí."))
        end
      end
    end
    if not conTexto then return s or v end
    if type(st.lejos) == "number" and v.wp and v.wp[1] and not (GL.EnMapaR14 and GL.EnMapaR14(v.wp[1].m)) then
      if not s then s = {}; for k, x in pairs(v) do s[k] = x end end
      local zona = tostring(v.wp[1].z or "")
      local acceso = GL.accesoZona and GL.accesoZona[v.wp[1].m]
      acceso = acceso and acceso[GL.RUTA.faccion == "Horde" and "H" or "A"][GL.ingles and 2 or 1] .. " " or ""
      s.t = (GL.ingles and ("Travel to " .. zona .. ": it has " .. st.lejos .. " optional quests for your level, and the next stretch of the route is above it. ") or
          ("Viaja a " .. zona .. ": tiene " .. st.lejos .. " misiones opcionales de tu nivel y el siguiente tramo de la ruta queda por encima. ")) .. acceso .. (s.t or v.t or "")
    end
    return s or v
  end
end
GL.PasoDisponible = EnvolverSalida(GL.PasoDisponible, true)
GL.PasoDisponibleNavegacionR29 = EnvolverSalida(GL.PasoDisponibleNavegacionR29, false)

------------------------------------------------------------------------
-- Contadores
------------------------------------------------------------------------
-- Una misión que ya no da experiencia no se ofrece: su destino no deja el paso pendiente. Devuelve "hecho" si el resto
-- está hecho y "fuera" si el paso no tenía nada más.
local function SinNulas(p)
  if EstiloRuta() == "completa" then return nil end
  local otras, nula = false, false
  for _, w in ipairs(p.wp or {}) do
    if w.q and GL.sinExperienciaRuta[w.q] and GL.DestinoHecho(w) == false and GL.MisionEnDiario(w.q) == false then nula = true
    elseif w.q and GL.DestinoHecho(w) ~= true then return nil
    else otras = true end
  end
  return nula and (otras and "hecho" or "fuera") or nil
end
-- Un paso base cuenta salvo que otra misión lo excluya para siempre.
local function Excluido(p)
  local fuera = {}
  for _, w in ipairs(p.wp or {}) do
    if not (w.q and fuera[w.q]) then
      local r = w.q and w.a == "A" and GL.requisitosRuta[w.q]
      if not (r and r.excluye) or GL.DestinoHecho(w) ~= false or GL.MisionEnDiario(w.q) ~= false then return false end
      for _, q in ipairs(r.excluye) do if GL.MisionCompletada(q) or GL.MisionEnDiario(q) == true then fuera[w.q] = true end end
      if not fuera[w.q] then return false end
    end
  end
  return next(fuera) ~= nil
end
local cuenta = { t = -100 }
-- hechos, total, hechos de la sección y total de la sección. Solo pasos de la ruta base: las extras y la
-- experiencia no son obligatorias, así que el total no depende de la zona en la que estés.
function GL.ProgresoItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  if not a then return nil end
  local I, db, ahora = Indice(), DB(), GetTime and GetTime() or 0
  local st = Estado()
  local n = Reanudar(a)
  if not (cuenta.I == I and cuenta.db == db and cuenta.gen == GL._genEstados and cuenta.n == n and GetTime and ahora >= cuenta.t and ahora - cuenta.t < 3) then
    local h, t, sec = 0, 0, {}
    for k, e in ipairs(I.base) do
      local s = sec[e.s] or { 0, 0 }
      sec[e.s] = s
      local est = GL.EstadoPaso(e.p)
      if est == "pendiente" then est = SinNulas(e.p) or est end
      -- Un viaje cuenta por el sitio de la ruta en el que vas, no por la zona en la que estés.
      if e.p.comprobar and e.p.comprobar.llegar and (est == "pendiente" or est == "hecho") then est = k < n and not st.omitidos[e.k] and "manual" or "pendiente" end
      if est == "hecho" or (est == "manual" and k < n and not st.omitidos[e.k]) then h, t = h + 1, t + 1; s[1], s[2] = s[1] + 1, s[2] + 1
      elseif est ~= "fuera" and not Excluido(e.p) and not (st.omitidos[e.k] and PasoDeGrupo(e.p)) then t = t + 1; s[2] = s[2] + 1 end
    end
    cuenta.I, cuenta.db, cuenta.gen, cuenta.n, cuenta.t, cuenta.h, cuenta.total, cuenta.sec = I, db, GL._genEstados, n, ahora, h, t, sec
  end
  local b = I.base[math.min(n, #I.base)]
  local s = cuenta.sec[a.p.extra and b and b.s or a.s] or { 0, 0 }
  return cuenta.h, cuenta.total, s[1], s[2]
end
function GL.HechosSeccionItinerario(n)   -- pasos hechos y pasos de una sección, con lo ya contado por ProgresoItinerario
  local s = cuenta.sec and cuenta.sec[n]
  if s then return s[1], s[2] end
end
-- Paso base de la sección en el que estás y cuántos tiene; en una extra, cuántas quedan en su zona.
function GL.ContadorItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  if not a then return nil end
  if a.p.extra then
    local c = Contexto()
    local w = a.p.wp and a.p.wp[1]
    local _, v = GL.PasoActual(true)
    for _, d in ipairs((v and v.wp) or {}) do if GL.DestinoHecho(d) == false then w = d; break end end
    local n = w and #DeMapa(w.m, c) or 0
    return nil, nil, math.max(1, n)
  end
  local x, y = 0, 0
  local n = a.n or BaseDesde(a)   -- un paso opcional de experiencia no está en la ruta base: cuenta el que viene después
  for _, e in ipairs(Indice().deSeccion[a.s]) do
    if e == a or (not Excluido(e.p) and SinNulas(e.p) ~= "fuera") then
      y = y + 1
      if e.n <= n then x = x + 1 end
    end
  end
  return x, y
end
-- «paso 3/9» u «opcional, quedan 4»; las rutas propias siguen contando sus pasos.
function GL.TextoContador()
  local x, y, extras = GL.ContadorItinerario()
  if extras then return GL.ingles and ("optional, " .. extras .. " left") or ("opcional, " .. (extras == 1 and "queda " or "quedan ") .. extras) end
  local db = DB()
  local sec = GL.RUTA and GL.RUTA.secciones[db.seccion]
  return (GL.ingles and "step " or "paso ") .. (x or db.paso or 1) .. "/" .. (y or (sec and #sec.pasos) or 1)
end
-- Pasos base de una sección (Vista.lua, Resumen.lua y las estimaciones de tiempo).
function GL.PasosDeSeccion(s)
  local r = GL.RUTA
  local l = {}
  if GL.ItinerarioActivo() then
    for _, e in ipairs(Indice().deSeccion[s] or {}) do l[#l + 1] = e.i end
  else
    for i = 1, #((r and r.secciones[s] and r.secciones[s].pasos) or {}) do l[i] = i end
  end
  return l
end
-- La sección que se enseña: en una extra, la del paso base al que vuelves.
function GL.SeccionTramo()
  local a = GL.ItinerarioActivo() and Actual()
  if not a then return nil end
  local b = a.p.extra and Indice().base[math.min(Reanudar(a), #Indice().base)]
  return b and b.s or a.s
end
-- Al recuperar una misión anterior, la sección del paso que la necesita.
function GL.SeccionVuelta()
  local st = GL.ItinerarioActivo() and Estado()
  local db = DB()
  local e = st and st.extra == Clave(db.seccion, db.paso) and st.vuelve and Indice().porClave[st.vuelve]
  return e and e.s or nil
end
-- El paso base que va detrás de uno en el orden de visita; desde una extra, aquel al que se vuelve.
function GL.BaseDespues(s, p)
  if not GL.ItinerarioActivo() then return GL.PasoDespues(s, p) end
  local e = Indice().porClave[Clave(s, p)]
  if not e then return nil end
  -- Recuperando una misión anterior, un paso base también tiene a dónde volver: no se sigue desde su puesto en la lista.
  local vuelve = e == Actual() and GL.SeccionVuelta() ~= nil
  local b = Indice().base[e.n and not vuelve and e.n + 1 or e == Actual() and Reanudar(e) or BaseDesde(e)]
  if b then return b.s, b.i end
end
function GL.PosicionItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  if not a then return nil end
  return math.min(Reanudar(a), #Indice().base), #Indice().base
end

------------------------------------------------------------------------
-- Avisos del paso: nivel corto y misiones de grupo en la ruta base
------------------------------------------------------------------------
function GL.AvisoItinerario()
  local a = GL.ItinerarioActivo() and Actual()
  local nivel = GL.NivelJugadorR14()
  if not a or not nivel or nivel >= 60 or a.p.meta then return nil end
  local l = {}
  if not a.p.extra and a.p.nivel and a.p.nivel - nivel >= MARGEN_ABAJO then
    local f = a.p.nivel - nivel
    l[#l + 1] = GL.ingles and ("You are " .. f .. " levels below this step (" .. a.p.nivel .. "). Do the optional quests the guide offers and gain experience on the way.") or
        ("Vas " .. f .. " niveles por debajo de este paso (" .. a.p.nivel .. "). Haz las opcionales que te ofrezca la guía y gana experiencia por el camino.")
  end
  local _, v = GL.PasoActual(true)
  for _, w in ipairs((v and v.wp) or {}) do
    local t = w.q and GL.DestinoHecho(w) == false and GL.PideGrupoRuta(w.q)
    if t and EsDeMazmorra(w.q) then
      l[#l + 1] = GL.ingles and "It is completed inside a dungeon: bring a group. If you are not going to run it, press Next; the route continues without it." or
          "Se completa dentro de una mazmorra: ve con grupo. Si no vas a hacerla, pulsa Siguiente; la ruta continúa sin ella."
      break
    elseif t and not FUERA_MAZMORRA[w.q] then
      l[#l + 1] = GL.ingles and "It has elite enemies: bring a group. If you play alone, press Next; the route continues without it." or
          "Tiene enemigos élite: ve con grupo. Si juegas en solitario, pulsa Siguiente; la ruta continúa sin ella."
      break
    end
  end
  return #l > 0 and table.concat(l, " ") or nil
end
-- El texto del paso en el que estás, con el aviso delante si lo hay.
function GL.TextoConAviso(p)
  local t = GL.Colorear and GL.Colorear(p.t or "") or (p.t or "")
  local ok, a = pcall(GL.AvisoItinerario)
  if not ok or not a then return t end
  return (GL.colores and GL.colores.NARANJA or "|cffff9933") .. a .. "|r " .. t
end
