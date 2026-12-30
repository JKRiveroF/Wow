-- Nivel60/EquipoModalidad.lua (10.1.0 · selector PvE/PvP): modalidad del equipo recomendado.
-- 10.2.4: Equipo JcE y Equipo JcJ son dos secciones con su propio contexto (ver «Los dos módulos» más abajo); el selector
-- JcE/JcJ ya no sale en pantalla. Lo que sigue describe el contrato con el motor, que no cambia.
-- Solo interfaz y estado: el selector JcE/JcJ (PvE/PvP), dentro de JcE la fase Pre-banda/BiS, la clase y la
-- especialización elegidas, y un contrato (GL.EquipoRecomendaciones) para que el motor de recomendaciones de equipo
-- entregue sus listas sin tocar este archivo. No contiene catálogo, estadísticas, ponderaciones ni algoritmos.
--   · La modalidad se guarda en GuiaAventureroDB.equipoModalidad ("pve" | "pvp") y la fase en
--     GuiaAventureroDB.equipoFase ("prebanda" | "bis"). Sin valor o con un valor desconocido: JcE y Pre-banda.
--     Los guardados antiguos no se reescriben hasta que el jugador cambia algo.
--   · Sin proveedor de datos para una modalidad, se dice que está pendiente: nunca se enseña lo de JcE como JcJ.
--   · Los proveedores marcados como simulados solo se aceptan si GL.SIMULACION_EQUIPO es true (pruebas).
--   · Cambiar de modalidad repinta solo la sección de equipo; no recarga la interfaz.
--   · Planificar nivel 60 (desde cualquier nivel): un conmutador «Equipo actual | Planificar nivel 60». La planificación
--     solo vive en la sesión (no se guarda), empieza apagada y no consulta nada hasta que el jugador la abre. Usa su
--     propia especialización (de la clase del personaje) sin tocar la de la guía, no cambia el nivel real y solo
--     admite proveedores marcados planifica=true (no el comparador del equipo actual).
-- Sin ventanas nuevas ni atajos: un bloque dentro del panel de equipo (Equipo.lua le deja sitio). Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local GRIS = "|cff8a8d99"
-- 10.2.0-alpha1 (E12.C3): nombre de respaldo cuando el cliente aún no tiene el objeto en caché. Sale del índice
-- documental de 678 IDs (nombres enUS), sin consultas al cliente. En un cliente que no está en inglés se marca, para no
-- hacerlo pasar por el nombre localizado; al llegar GET_ITEM_INFO_RECEIVED la fila se repinta con el nombre del cliente.
local function NombreDocumental(id)
  local mods = GL.N60 and GL.N60.MotoresEquipo
  local ind = type(mods) == "table" and mods.IndiceInvestigacion60
  local v = type(ind) == "table" and type(id) == "number" and ind[id]
  local n = type(v) == "table" and v.nombre
  return (type(n) == "string" and n:match("%S")) and n or nil
end
local function ClienteEnIngles()
  local ok, l = pcall(type(GetLocale) == "function" and GetLocale or function() return nil end)
  return not (ok and type(l) == "string") or l:sub(1, 2) == "en"
end
local TEXTO_VACIA_T, AYUDA_VACIA_T = {}, {}   -- se rellenan más abajo (las usa la ayuda de las filas)
local VACIA = "|cff7c7f8a"   -- ranuras sin objetivo (planificación): más apagadas que el gris de las filas con objetivo

local R = {}
GL.EquipoRecomendaciones = R
R.VERSION = 1
R.NIVEL_MINIMO = 60            -- el bloque solo sale con el personaje a este nivel o más
R.MAX_FILAS = 40               -- 10.1.0 (Quini): se pintan TODAS las filas, sin «Ver los N restantes». Los proveedores ya
                               -- limitan sus listas (JcE ≤12 lecturas por contexto) y las ranuras de la planificación son ≤18; 40 es solo un tope.
R.MODALIDADES = { "pve", "pvp" }
R.FASES = { pve = { "prebanda", "bis" }, pvp = {} }
R.PREDETERMINADA = { modalidad = "pve", fase = "prebanda" }

local ETIQUETA_MODALIDAD = { pve = "JcE", pvp = "JcJ" }
-- Alpha 20 (A191-003): la fase «bis» (clave guardada) se llama «Banda»; el título solo dice BiS si el proveedor
-- está verificado. Mientras tanto: «Objetivos de banda (provisionales)».
local ETIQUETA_FASE = { prebanda = "Pre-banda", bis = "Banda" }
local NOMBRES_RANURA = {
  [1] = "Cabeza", [2] = "Cuello", [3] = "Hombros", [5] = "Pecho", [6] = "Cintura", [7] = "Piernas", [8] = "Pies",
  [9] = "Muñecas", [10] = "Manos", [11] = "Anillo 1", [12] = "Anillo 2", [13] = "Abalorio 1", [14] = "Abalorio 2",
  [15] = "Espalda", [16] = "Mano derecha", [17] = "Mano izquierda", [18] = "A distancia",
  cabeza = "Cabeza", cuello = "Cuello", hombros = "Hombros", espalda = "Espalda", pecho = "Pecho", munecas = "Muñecas",
  manos = "Manos", cintura = "Cintura", piernas = "Piernas", pies = "Pies", anillo = "Anillo", abalorio = "Abalorio",
  principal = "Mano principal", secundaria = "Mano secundaria", distancia = "Arma a distancia",
  -- ranuras del contrato EXP-MOTOR-01 (botín directo de banda); antes salía la clave interna (p. ej. «dos_manos»)
  dos_manos = "Dos manos", una_mano = "Una mano", mano_principal = "Mano principal", mano_secundaria = "Mano secundaria",
  sostener = "Sostener (mano izq.)", escudo = "Escudo", reliquia = "Reliquia",
}

------------------------------------------------------------------------
-- Estado guardado
------------------------------------------------------------------------
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or nil end
local function Contiene(lista, v) for _, x in ipairs(lista) do if x == v then return true end end return false end

-- Los dos módulos (10.2.4): Equipo JcE ("pve") y Equipo JcJ ("pvp"). Una sola lista, un solo motor y dos contextos.
--   · R.ActivarModulo(m) lo llama la vista al enseñar cada sección. Desde ahí la modalidad es la suya y todo lo que se
--     elige (fase, filtros, especialización, plan) se lee y se guarda en su sitio, sin tocar lo del otro.
--   · JcE sigue usando las claves de siempre de GuiaAventureroDB (equipoFase, equipoFiltroRanura, equipoSoloPendientes,
--     equipoRanurasVacias, mejPlegados): una versión anterior de la guía las sigue entendiendo.
--   · JcJ guarda las suyas, con los mismos nombres, en GuiaAventureroDB.equipoJcJ.
--   · Lo nuevo de cada uno (especialización, plan y dónde lo dejaste) va en equipoJcE.x y equipoJcJ.x.
--   · Sin módulo abierto (motor y pruebas), todo funciona como antes, con equipoModalidad.
local modulo = nil
local sesion = {}   -- memo de cada módulo: el último resultado completo de su planificación
local function Tabla(t, k) if type(t[k]) ~= "table" then t[k] = {} end return t[k] end
local function Caja(m)   -- dónde guarda sus preferencias el módulo
  local db = DB()
  if db and (m or modulo) == "pvp" then return Tabla(db, "equipoJcJ") end
  return db
end
local function Extra(m)
  local db = DB()
  m = m or modulo
  return db and m and Tabla(Tabla(db, m == "pvp" and "equipoJcJ" or "equipoJcE"), "x") or nil
end
R.Caja, R.Extra = Caja, Extra
function R.Modulo() return modulo end
function R.ActivarModulo(m)
  if m ~= "pve" and m ~= "pvp" then return false end
  local db = DB()
  if modulo == m or not db then return false end
  R.Migrar()
  modulo = m
  db.equipoModalidad = m   -- el último abierto; también lo que leería una versión anterior
  return true
end
-- Paso de lo guardado antes de los dos módulos. Se puede repetir: solo copia si JcJ aún no tiene su sitio y no borra nada.
R.ESQUEMA_MODULOS = 1
function R.Migrar()
  local db = DB()
  if not db or (type(db.equipoModulos) == "number" and db.equipoModulos >= R.ESQUEMA_MODULOS and type(db.equipoJcJ) == "table") then return false end
  if type(db.equipoJcJ) ~= "table" then
    -- hasta ahora los filtros eran comunes: los dos módulos empiezan con lo que tenías puesto
    local j = { equipoFiltroRanura = type(db.equipoFiltroRanura) == "string" and db.equipoFiltroRanura or nil,
      equipoSoloPendientes = db.equipoSoloPendientes == true or nil }
    if db.equipoRanurasVacias == false then j.equipoRanurasVacias = false end
    if type(db.mejPlegados) == "table" then
      j.mejPlegados = {}
      for k, v in pairs(db.mejPlegados) do j.mejPlegados[k] = v end
    end
    db.equipoJcJ = j
  end
  db.equipoModulos = R.ESQUEMA_MODULOS
  return true
end
-- La sección abierta al salir con una versión anterior: «equipo» (una pestaña de Personaje) pasa al módulo que estabas mirando.
-- Se hace siempre, por si vuelves a una versión anterior y luego a esta. Personaje abre entonces por Talentos.
function R.MigrarSecciones()
  local db = DB()
  if not db then return end
  R.Migrar()
  local destino = db.equipoModalidad == "pvp" and "equipojcj" or "equipojce"
  if db.modo == "equipo" then db.modo = destino end
  if db.modoGuia == "equipo" then db.modoGuia = destino end
  if db.subPersonaje == "equipo" then db.subPersonaje = "talentos" end
  if type(db.vista103) == "table" and db.vista103.modo == "equipo" then db.vista103.modo = destino end
end

function R.Modalidad()
  if modulo then return modulo end
  local db = DB()
  local m = db and db.equipoModalidad
  if type(m) == "string" and Contiene(R.MODALIDADES, m) then return m end
  return R.PREDETERMINADA.modalidad
end

-- Fase de la modalidad actual (nil si la modalidad no tiene fases)
function R.Fase(modalidad)
  modalidad = modalidad or R.Modalidad()
  local fases = R.FASES[modalidad] or {}
  if #fases == 0 then return nil end
  local db = DB()
  local f = db and db.equipoFase
  if type(f) == "string" and Contiene(fases, f) then return f end
  return fases[1]
end

local oyentes = {}
-- fn(modalidad, fase, anterior) se llama tras cada cambio; los errores de un oyente no paran a los demás
function R.AlCambiar(fn) if type(fn) == "function" then oyentes[#oyentes + 1] = fn end end

-- 10.2.4: el panel que se ve es el de la vista nueva (VistaEquipo103); el de siempre solo queda de respaldo
local function ModoEquipo() local m = GL.modos; return m and (m.v103_equipojce or m.v103_equipojcj or m.equipo) end
local function Repintar()
  local modo = ModoEquipo()
  if modo and modo.panel and modo.panel.IsVisible and modo.panel:IsVisible() and modo.refrescar then pcall(modo.refrescar) end
end
R.Repintar = Repintar

-- Cambia la modalidad y/o la fase. Devuelve true si algo cambió. Valores no válidos: no se guarda nada.
function R.Cambiar(modalidad, fase)
  local db = DB()
  if not db then return false end
  modalidad = modalidad or R.Modalidad()
  if not Contiene(R.MODALIDADES, modalidad) then return false end
  local fases = R.FASES[modalidad] or {}
  if fase ~= nil and not Contiene(fases, fase) then return false end
  local antes = { modalidad = R.Modalidad(), fase = R.Fase() }
  db.equipoModalidad = modalidad
  if modulo then modulo = modalidad end
  if fase ~= nil then db.equipoFase = fase end
  local ahora = { modalidad = R.Modalidad(), fase = R.Fase() }
  if antes.modalidad == ahora.modalidad and antes.fase == ahora.fase then return false end
  for _, fn in ipairs(oyentes) do pcall(fn, ahora.modalidad, ahora.fase, antes) end
  Repintar()
  return true
end

------------------------------------------------------------------------
-- Planificación de nivel 60 (solo sesión: ni GuiaAventureroDB ni el nivel real cambian)
------------------------------------------------------------------------
R.NIVEL_OBJETIVO = 60
local plan = { activo = false, esp = nil }
-- último resultado completo de la planificación (clave de contexto), uno por módulo
local function Memo() return sesion[modulo or "_"] end
local function PonerMemo(x) sesion[modulo or "_"] = x end
local function OlvidarMemos() for k in pairs(sesion) do sesion[k] = nil end end
-- En un módulo se recuerda por personaje; antes del 60 solo hay plan.
function R.PlanActivo()
  if modulo then
    local ok, n = pcall(UnitLevel or tostring, "player")
    if ok and not (issecretvalue and issecretvalue(n)) and type(n) == "number" and n < R.NIVEL_MINIMO then return true end
    local x = Extra()
    return x ~= nil and x.plan == true
  end
  return plan.activo == true
end
function R.CambiarPlan(activo)
  activo = activo == true
  if modulo then
    local x = Extra()
    if not x or R.PlanActivo() == activo then return false end
    x.plan = activo or nil
  else
    if plan.activo == activo then return false end
    plan.activo = activo
  end
  PonerMemo(nil)
  Repintar()
  return true
end
function R.InvalidarPlan() OlvidarMemos() end

-- «Mostrar ranuras sin objetivo» (solo en la planificación). Preferencia del jugador en GuiaAventureroDB.equipoRanurasVacias:
-- sin valor = activada; solo se escribe cuando el jugador la cambia.
function R.RanurasVacias()
  local db = Caja()
  return not (db and db.equipoRanurasVacias == false)
end
function R.CambiarRanurasVacias(si)
  local db = Caja()
  if not db then return false end
  si = si ~= false
  if R.RanurasVacias() == si then return false end
  db.equipoRanurasVacias = si
  Repintar()
  return true
end

-- Filtros de la planificación (punto de enganche para los filtros futuros, p. ej. Q05/Q06). fn(elemento, ctx) -> true para
-- conservarlo. Deben ser puros: sin consultas al cliente. Un filtro que falla no oculta nada.
local filtrosPlan = {}
R._filtrosPlan = filtrosPlan
function R.RegistrarFiltroPlan(clave, fn)
  if type(clave) ~= "string" or type(fn) ~= "function" then return false end
  filtrosPlan[clave] = fn
  Repintar()
  return true
end
function R.QuitarFiltroPlan(clave) if filtrosPlan[clave] then filtrosPlan[clave] = nil; Repintar() end end

-- rc2 (Q05/Q06/Q07): filtros de la guía, guardados por personaje y aplicados a la lista YA calculada (cero consultas).
--   · GuiaAventureroDB.equipoFiltroRanura: clave de ranura de la vista ("anillo", "principal"...) o nil (todas).
--   · GuiaAventureroDB.equipoSoloPendientes: true = oculta lo que ya está equipado, en bolsas o en el banco;
--     lo de estado desconocido se conserva siempre.
-- Un valor guardado dañado equivale a no filtrar.
function R.FiltroRanura()
  local db = Caja()
  local v = db and db.equipoFiltroRanura
  return (type(v) == "string" and v ~= "") and v or nil
end
function R.CambiarFiltroRanura(k)
  local db = Caja()
  if not db then return false end
  if k ~= nil and (type(k) ~= "string" or k == "") then return false end
  if db.equipoFiltroRanura == k then return false end
  db.equipoFiltroRanura = k
  Repintar()
  return true
end
function R.SoloPendientes()
  local db = Caja()
  return db ~= nil and db.equipoSoloPendientes == true
end
function R.CambiarSoloPendientes(si)
  local db = Caja()
  if not db then return false end
  si = si == true
  if R.SoloPendientes() == si then return false end
  db.equipoSoloPendientes = si or nil
  Repintar()
  return true
end
------------------------------------------------------------------------
-- Contexto que reciben los proveedores
------------------------------------------------------------------------
local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  for i = 2, #r do if issecretvalue and issecretvalue(r[i]) then r[i] = nil end end
  return unpack(r, 2, 6)
end
local function Clase() local _, c = Seguro(UnitClass, "player"); return type(c) == "string" and c or nil end
local function NombreClase()
  local n, c = Seguro(UnitClass, "player")
  if type(n) == "string" and n ~= "" and n ~= c then return n end
  local LOC = (GL.ingles and LOCALIZED_CLASS_NAMES_MALE) or nil
  if type(LOC) == "table" and type(c) == "string" and LOC[c] then return LOC[c] end
  local ES = { WARRIOR = "Guerrero", PALADIN = "Paladín", HUNTER = "Cazador", ROGUE = "Pícaro", PRIEST = "Sacerdote",
    SHAMAN = "Chamán", MAGE = "Mago", WARLOCK = "Brujo", DRUID = "Druida" }
  local EN = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
    SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" }
  return (GL.ingles and EN or ES)[c or ""] or tostring(c or "?")
end
local function Nivel() local n = Seguro(UnitLevel, "player"); return type(n) == "number" and n or nil end
local function Faccion() local f = Seguro(UnitFactionGroup, "player"); return (f == "Alliance" or f == "Horde") and f or nil end

-- La elegida en el módulo (m: "pve" o "pvp"; sin m, el que se ve). nil: la de la guía, y entonces la sigue si cambia sola.
function R.EspModulo(m)
  local x = Extra(m)
  local rama = x and x.esp
  if type(rama) ~= "string" or rama == (DB() or {}).especializacion then return nil end
  for _, e in ipairs((GL.ESPECIALIZACIONES and GL.ESPECIALIZACIONES[Clase() or ""]) or {}) do if e.rama == rama then return rama end end
end
-- Con el ratón encima de Equipo JcE o Equipo JcJ, la especialización de ese módulo (la usa el comparador de los tooltips)
function R.EspBajoRaton()
  local modo = modulo and ModoEquipo()
  local p = modo and modo.panel
  if not (p and p.IsVisible and p:IsVisible() and p.IsMouseOver) then return nil end
  local ok, si = pcall(p.IsMouseOver, p)
  if ok and si and not (issecretvalue and issecretvalue(si)) then return R.EspModulo() end
end

-- Especialización elegida en la guía (la rama de GL.ESPECIALIZACIONES) y su nombre en el idioma de la guía
function R.Especializacion()
  local db = DB()
  local rama = R.EspModulo() or db and db.especializacion
  if type(rama) ~= "string" or rama == "" then return nil end
  local lista = GL.ESPECIALIZACIONES and GL.ESPECIALIZACIONES[Clase() or ""]
  for _, e in ipairs(lista or {}) do
    if e.rama == rama then return rama, (GL.ingles and e.nombreEN) or L(e.rama), e end
  end
  return rama, L(rama)
end

-- Especializaciones de la clase del personaje (las de GL.ESPECIALIZACIONES), para planificar
function R.EspecializacionesClase()
  local r = {}
  for _, e in ipairs((GL.ESPECIALIZACIONES and GL.ESPECIALIZACIONES[Clase() or ""]) or {}) do
    if type(e) == "table" and type(e.rama) == "string" and e.rama ~= "" then r[#r + 1] = e end
  end
  return r
end
-- Especialización que se planifica: la elegida aquí en la sesión; si no, la de la guía; si no, la primera de la clase
function R.EspPlan()
  local lista = R.EspecializacionesClase()
  local function Buscar(rama) for _, e in ipairs(lista) do if e.rama == rama then return e end end end
  local e = modulo and Buscar(R.EspModulo()) or (not modulo and plan.esp and Buscar(plan.esp)) or Buscar((DB() or {}).especializacion) or lista[1]
  if not e then return nil end
  return e.rama, (GL.ingles and e.nombreEN) or L(e.rama), e
end
-- Pasa a la siguiente especialización de la clase (solo en la planificación). Devuelve la nueva rama.
function R.SiguienteEspPlan()
  local lista = R.EspecializacionesClase()
  if #lista == 0 then return nil end
  local actual = R.EspPlan()
  local i = 0
  for k, e in ipairs(lista) do if e.rama == actual then i = k end end
  local rama = lista[i % #lista + 1].rama
  R.ElegirEspPlan(rama)
  return rama
end
function R.ElegirEspPlan(rama)
  for _, e in ipairs(R.EspecializacionesClase()) do
    if e.rama == rama then
      if modulo then
        local x = Extra()
        local antes = R.EspPlan()
        x.esp = rama ~= (DB() or {}).especializacion and rama or nil
        if antes ~= rama then PonerMemo(nil); Repintar() end
      elseif plan.esp ~= rama then plan.esp = rama; PonerMemo(nil); Repintar() end
      return true
    end
  end
  return false
end

function R.Contexto()
  if R.PlanActivo() then
    local rama, nombre = R.EspPlan()
    return {
      version = R.VERSION, modalidad = R.Modalidad(), fase = R.Fase(),
      clase = Clase(), especializacion = rama, nombreEspecializacion = nombre,
      faccion = Faccion(), nivel = Nivel(), idioma = GL.ingles and "enUS" or "esES",
      planificacion = true, nivelObjetivo = R.NIVEL_OBJETIVO,
    }
  end
  local rama, nombre = R.Especializacion()
  return {
    version = R.VERSION, modalidad = R.Modalidad(), fase = R.Fase(),
    clase = Clase(), especializacion = rama, nombreEspecializacion = nombre,
    faccion = Faccion(), nivel = Nivel(), idioma = GL.ingles and "enUS" or "esES",
  }
end

------------------------------------------------------------------------
-- Proveedores (el motor de recomendaciones se registra aquí; ver INTERFAZ_SELECTOR_EQUIPO.md)
------------------------------------------------------------------------
local proveedores = {}
R._proveedores = proveedores
function R.Registrar(clave, p)
  if type(clave) ~= "string" or type(p) ~= "table" then return false, "parámetros" end
  if not Contiene(R.MODALIDADES, p.modalidad) then return false, "modalidad" end
  local fases = R.FASES[p.modalidad] or {}
  if p.fase ~= nil and not Contiene(fases, p.fase) then return false, "fase" end
  if #fases > 0 and p.fase == nil then return false, "fase" end
  if type(p.Obtener) ~= "function" then return false, "Obtener" end
  if p.simulado and GL.SIMULACION_EQUIPO ~= true then return false, "simulado" end
  p.clave = clave
  proveedores[clave] = p
  OlvidarMemos()
  Repintar()
  return true
end
function R.Quitar(clave) proveedores[clave] = nil; OlvidarMemos(); Repintar() end

-- El proveedor que toca para el contexto: el de más prioridad que diga estar disponible
-- Proveedores disponibles de la modalidad y fase, del preferido al último (prioridad mayor; a igualdad, clave).
-- Alpha 20 (A191-001/009): R.Resultado los recorre en orden y pasa al siguiente si uno queda pendiente.
local function Candidatos(ctx)
  local lista, motivo = {}, nil
  for _, p in pairs(proveedores) do
    if p.modalidad == ctx.modalidad and p.fase == ctx.fase and not (p.simulado and GL.SIMULACION_EQUIPO ~= true)
      and (not ctx.planificacion or p.planifica == true) then
      local ok, si, porque = true, true, nil
      if type(p.Disponible) == "function" then ok, si, porque = pcall(p.Disponible, ctx) end
      if ok and si then lista[#lista + 1] = p
      elseif ok and porque and not motivo then motivo = porque end
    end
  end
  table.sort(lista, function(a, b)
    local pa, pb = tonumber(a.prioridad) or 0, tonumber(b.prioridad) or 0
    if pa ~= pb then return pa > pb end
    return a.clave < b.clave
  end)
  return lista, motivo
end

function R.Proveedor(ctx)
  ctx = ctx or R.Contexto()
  local mejor, motivo
  for _, p in pairs(proveedores) do
    if p.modalidad == ctx.modalidad and p.fase == ctx.fase and not (p.simulado and GL.SIMULACION_EQUIPO ~= true) then
      local ok, si, porque = true, true, nil
      if type(p.Disponible) == "function" then ok, si, porque = pcall(p.Disponible, ctx) end
      if ok and si then
        local pp, pm = tonumber(p.prioridad) or 0, mejor and (tonumber(mejor.prioridad) or 0)
        -- a igual prioridad decide la clave (orden alfabético), para que el resultado no dependa del orden de pairs
        if not mejor or pp > pm or (pp == pm and p.clave < mejor.clave) then mejor = p end
      elseif ok and porque then motivo = porque end
    end
  end
  return mejor, motivo
end

-- Resultado normalizado para pintar: { estado, titulo, nota, elementos, total, proveedor }
local ESTADOS = { ok = true, vacio = true, pendiente = true, especializacion = true, sindatos = true, error = true }
local function Normalizar(p, r)
  local res = { estado = ESTADOS[r.estado] and r.estado or "ok", titulo = r.titulo, nota = r.nota, motivo = r.motivo, proveedor = p, elementos = {} }
  for _, e in ipairs(type(r.elementos) == "table" and r.elementos or {}) do
    if type(e) == "table" and (type(e.id) == "number" or type(e.nombre) == "string") then res.elementos[#res.elementos + 1] = e end
  end
  res.total = tonumber(r.total) or #res.elementos
  res.faltan = tonumber(r.faltan)   -- objetos aún sin datos en la caché del cliente (la lista puede estar incompleta)
  res.faltanRanuras = type(r.faltanRanuras) == "table" and r.faltanRanuras or nil
  if res.estado == "ok" and #res.elementos == 0 then res.estado = "vacio" end
  return res
end

-- Resultado del primer proveedor que dé algo que no sea «pendiente». Si el preferido queda pendiente (build o
-- datos sin acreditar) y otro de la misma modalidad y fase responde, se usa ese y se dice por qué (res.respaldo).
-- Nunca se mezcla modalidad ni fase: JcJ no recibe listas JcE.
local function ClaveMemo(ctx)
  return table.concat({ tostring(ctx.clase), tostring(ctx.especializacion), tostring(ctx.modalidad), tostring(ctx.fase),
    tostring(ctx.nivel), tostring(ctx.faccion), tostring(ctx.idioma) }, "|")
end
local Resultado
function R.Resultado()
  local ctx = R.Contexto()
  if not ctx.planificacion then return Resultado(ctx) end
  -- Planificación: se reutiliza el último resultado completo mientras no cambie el contexto (evita releer en
  -- cada refresco de la pestaña durante el leveo). Solo se guarda si todas sus filas ya tienen nombre en caché.
  local clave = ClaveMemo(ctx)
  local memo = Memo()
  if memo and memo.clave == clave then return memo.res, ctx end
  local res = Resultado(ctx)
  PonerMemo(nil)
  -- Solo se guarda una lista completa: si el motor no pudo leer algún objeto (caché fría), se vuelve a pedir
  -- cuando el cliente entregue datos (repintado diferido). Los nombres de las filas no hacen falta para guardarla.
  if res.estado == "ok" and (res.faltan or 0) == 0 then PonerMemo({ clave = clave, res = res }) end
  return res, ctx
end
Resultado = function(ctx)
  if not ctx.especializacion then return { estado = "especializacion", elementos = {}, total = 0 }, ctx end
  local lista, motivo = Candidatos(ctx)
  if #lista == 0 then return { estado = "pendiente", motivo = motivo, elementos = {}, total = 0 }, ctx end
  local pendiente
  for _, p in ipairs(lista) do
    local ok, r = pcall(p.Obtener, ctx)
    local res
    if not ok or type(r) ~= "table" then res = { estado = "error", proveedor = p, elementos = {}, total = 0 }
    else res = Normalizar(p, r) end
    if res.estado ~= "pendiente" then
      if pendiente or motivo then res.respaldo = { motivo = (pendiente and pendiente.motivo) or motivo, de = pendiente and pendiente.proveedor } end
      return res, ctx
    end
    pendiente = pendiente or res
  end
  if motivo and not pendiente.motivo then pendiente.motivo = motivo end
  return pendiente, ctx
end

------------------------------------------------------------------------
-- Proveedor de serie para JcE · Pre-banda: los candidatos PROVISIONALES que ya compara Nivel60/Comparador60.lua
-- (solo se leen; ni sus datos ni su comparación cambian). Prioridad 0: el motor nuevo lo sustituye al registrarse.
------------------------------------------------------------------------
R.Registrar("comparador60", {
  modalidad = "pve", fase = "prebanda", prioridad = 0, verificado = false,
  nombre = "Candidatos provisionales A01 R10", origen = "Nivel60/DatosEquipo60.lua + Nivel60/Comparador60.lua",
  Disponible = function()
    local M = GL.N60 and GL.N60.Comparador
    return type(M) == "table" and type(M.Resumen) == "function", "sincomparador"
  end,
  Obtener = function()
    local M = GL.N60.Comparador
    local s = M.Resumen()
    if type(s) ~= "table" or s.estado ~= "ok" then
      return { estado = (s and s.estado == "especializacion") and "especializacion" or "sindatos", elementos = {} }
    end
    local elementos = {}
    for _, m in ipairs(s.lista or {}) do
      elementos[#elementos + 1] = { ranura = m.familia, id = m.id, estado = "mejora", detalle = L"mejora orientativa" }
    end
    local nota = s.familias .. L" ranuras con candidatos provisionales" .. " · " .. L"Candidatos sin certificar; no es una lista BiS."
    return { estado = "ok", elementos = elementos, nota = nota, total = #elementos }
  end,
})

------------------------------------------------------------------------
-- Bloque visual del equipo recomendado (panel de Equipo JcE y Equipo JcJ)
------------------------------------------------------------------------
local S = {}
GL.EquipoSelector = S
local ALTO_FILA = 16
local ALTO_PLAN, ALTO_PLAN_DOS = 19, 32   -- rc3 (RC2-REAL-003): filas de la planificación (una o dos líneas)
-- 10.1.1 (RC3-REAL-002): icono del objeto en la planificación; signo de interrogación hasta que el cliente lo cargue
local LADO_ICONO, ICONO_DESCONOCIDO = 16, "Interface\\Icons\\INV_Misc_QuestionMark"

-- El bloque sale a cualquier nivel conocido: por debajo de R.NIVEL_MINIMO solo el conmutador hasta que se planifica
local function Visible()
  local n = Nivel()
  return n ~= nil and n >= 1
end
local function NivelMaximo() local n = Nivel(); return n ~= nil and n >= R.NIVEL_MINIMO end
S.Visible = Visible

local function AnchoTexto(fs)   -- ancho del texto entero, aunque el botón todavía sea estrecho
  local f = fs and (fs.GetUnboundedStringWidth or fs.GetStringWidth)
  local w = f and tonumber(f(fs)) or 0
  return (w == w and w > 0) and w or 0
end

-- Alpha 10 (D-05): si el texto no cabe en su ancho, se reparte en las líneas que hagan falta en vez de cortarse.
-- Devuelve lo que crece respecto a una sola línea (0 si cabe, que es lo normal: entonces todo queda como estaba).
local function Envolver(fs, ancho)
  local no = not (fs.SetWordWrap and fs.GetStringHeight) or not ancho or ancho <= 0 or AnchoTexto(fs) <= ancho
  if fs.SetWordWrap then fs:SetWordWrap(not no) end
  if no then return 0 end
  fs:SetWidth(ancho)   -- ancho explícito: el alto que se mide ya es el de este ancho
  local _, tam = fs:GetFont()
  return math.max(0, math.ceil((tonumber(fs:GetStringHeight()) or 0) - (tonumber(tam) or 10)))
end

-- Botones segmentados con el estilo de las pestañas de la guía (GL.CrearBoton "pestana" + SetActivo)
local function Segmentado(padre, opciones, alPulsar)
  local g = { botones = {} }
  for i, o in ipairs(opciones) do
    local b = GL.CrearBoton(padre, o[2], function() alPulsar(o[1]) end, nil, 18, "pestana")
    b.clave = o[1]
    b.texto:SetJustifyH("CENTER")
    g.botones[i] = b
  end
  function g:Ancho()
    local suma = 0
    for _, b in ipairs(self.botones) do suma = suma + math.max(44, math.ceil(AnchoTexto(b.texto)) + 18) end
    return suma + 2 * (#self.botones - 1)
  end
  function g:Colocar(punto, rel, puntoRel, x, y)
    for i, b in ipairs(self.botones) do
      b:ClearAllPoints()
      b:SetWidth(math.max(44, math.ceil(AnchoTexto(b.texto)) + 18))
      if i == 1 then b:SetPoint(punto, rel, puntoRel, x, y) else b:SetPoint("LEFT", self.botones[i - 1], "RIGHT", 2, 0) end
      b:Show()
    end
  end
  function g:Marcar(clave) for _, b in ipairs(self.botones) do b:SetActivo(b.clave == clave) end end
  function g:Ocultar() for _, b in ipairs(self.botones) do b:Hide() end end
  function g:Textos(etiquetas) for _, b in ipairs(self.botones) do b.texto:SetText(L(etiquetas[b.clave] or b.clave)) end end
  return g
end

local ui
local function Crear(panel)
  ui = { panel = panel, filas = {}, ANCHO_RESERVA = 0 }
  ui.titulo = GL.Texto(panel, "GameFontNormal")
  GL.UnaLinea(ui.titulo)
  ui.linea = panel:CreateTexture(nil, "ARTWORK")
  ui.linea:SetHeight(1)
  ui.linea:SetColorTexture(1, 1, 1, 0.08)
  ui.plan = Segmentado(panel, { { "actual", "Equipo actual" }, { "plan", "Planificar nivel 60" } }, function(v) R.CambiarPlan(v == "plan") end)
  for _, b in ipairs(ui.plan.botones) do
    GL.Ayuda(b, b.clave == "actual" and L"Equipo actual" or L"Planificar nivel 60",
      b.clave == "actual" and L"Recomendaciones para el equipo que llevas ahora." or
      L"Consulta tus objetivos de nivel 60 (Pre-banda, banda y JcJ) desde cualquier nivel. No cambia tu equipo actual, tu especialización ni el leveo.")
  end
  ui.modalidad = Segmentado(panel, { { "pve", "JcE" }, { "pvp", "JcJ" } }, function(m) R.Cambiar(m) end)
  ui.fase = Segmentado(panel, { { "prebanda", "Pre-banda" }, { "bis", "BiS" } }, function(f) R.Cambiar("pve", f) end)
  for _, b in ipairs(ui.modalidad.botones) do
    GL.Ayuda(b, b.clave == "pve" and L"Equipo JcE" or L"Equipo JcJ",
      b.clave == "pve" and L"Recomendaciones para mazmorras y bandas." or L"Recomendaciones para campos de batalla y JcJ en el mundo.")
  end
  for _, b in ipairs(ui.fase.botones) do
    GL.Ayuda(b, b.clave == "prebanda" and L"Pre-banda" or L"Banda",
      b.clave == "prebanda" and L"Lo que conviene tener antes de la primera banda." or
      L"Objetivos de equipo de banda. Mientras no estén verificados en Forever se muestran como provisionales: no es una lista BiS.")
  end
  ui.clase = GL.Texto(panel, "GameFontHighlightSmall")
  GL.UnaLinea(ui.clase)
  ui.cambiar = GL.CrearBoton(panel, L"Especialización", function() if GL.AbrirEspecializacion then GL.AbrirEspecializacion() end end, nil, 16)
  ui.cambiar.texto:SetJustifyH("CENTER")
  GL.Ayuda(ui.cambiar, L"Especialización", L"Elige la especialización: el equipo recomendado depende de ella.")
  ui.vacias = GL.CrearBoton(panel, L"Mostrar ranuras sin objetivo", function() R.CambiarRanurasVacias(not R.RanurasVacias()) end, nil, 16, "pestana")
  ui.vacias.texto:SetJustifyH("CENTER")
  GL.Ayuda(ui.vacias, L"Mostrar ranuras sin objetivo",
    L"Muestra también las ranuras de tu clase para las que el catálogo aún no tiene objetivos. Se recuerda tu elección.")
  -- rc2 (Q05/Q06): filtro por ranura (clic: la siguiente; clic derecho: todas) y «Solo pendientes»
  ui.filtroRanura = GL.CrearBoton(panel, L"Ranura: todas", function(self, boton)
    if boton == "RightButton" then S.CerrarMenuRanura(); R.CambiarFiltroRanura(nil); return end
    if ui.menu and ui.menu:IsShown() then S.CerrarMenuRanura() else S.AbrirMenuRanura() end
  end, nil, 16, "pestana")
  if ui.filtroRanura.RegisterForClicks then pcall(ui.filtroRanura.RegisterForClicks, ui.filtroRanura, "LeftButtonUp", "RightButtonUp") end
  ui.filtroRanura.texto:SetJustifyH("CENTER")
  GL.Ayuda(ui.filtroRanura, L"Filtrar por ranura",
    L"Clic: abre la lista de ranuras de tu clase para elegir una. Clic derecho: todas. Solo filtra la lista ya calculada; se recuerda tu elección.")
  ui.pendientes = GL.CrearBoton(panel, L"Solo pendientes", function() R.CambiarSoloPendientes(not R.SoloPendientes()) end, nil, 16, "pestana")
  ui.pendientes.texto:SetJustifyH("CENTER")
  GL.Ayuda(ui.pendientes, L"Solo pendientes",
    L"Oculta lo que ya llevas puesto o guardas en bolsas o banco. Lo que no se puede comprobar (estado desconocido) sigue a la vista. Se recuerda tu elección.")
  ui.cambiarPlan = GL.CrearBoton(panel, L"Otra especialización", function() R.SiguienteEspPlan() end, nil, 16)
  ui.cambiarPlan.texto:SetJustifyH("CENTER")
  GL.Ayuda(ui.cambiarPlan, L"Otra especialización",
    L"Pasa a la siguiente especialización de tu clase para planificar. No cambia la especialización elegida en la guía.")
  ui.nota = GL.Texto(panel, "GameFontHighlightSmall")
  -- 10.1.1 (RC3-REAL-004): sin tope de líneas (antes 3: con varias frases la nota salía cortada). El alto se mide.
  if ui.nota.SetWordWrap then ui.nota:SetWordWrap(true) end
  ui.resto = GL.Texto(panel, "GameFontHighlightSmall")
  GL.UnaLinea(ui.resto)
  ui.aviso = GL.Texto(panel, "GameFontHighlightSmall")   -- rc3 (RC2-REAL-003): advertencia general, siempre a la vista
  -- 10.1.1 (RC3-REAL-004): la advertencia se parte en líneas en lugar de cortarse en ventanas estrechas
  if ui.aviso.SetWordWrap then ui.aviso:SetWordWrap(true) end
  ui.todos = {}
end

local function LineaCanje(tt)
  tt:AddLine(GL.ingles and "Public data shows this piece as a quest reward for a raid token, not as direct loot."
      or "Según los datos públicos, esta pieza se consigue entregando un sello de banda en una misión.", 0.6, 0.8, 1, true)
end

-- Indicios documentales del plan. Se consultan al pasar el ratón, sin alterar objetivos ni puntuación.
local function AvisosPlan(tt, id, simulado)
  if simulado or type(id) ~= "number" or id < 1 or id % 1 ~= 0 then return end
  -- Inicio de avisos generados por r39_avisos.py
  -- Cada byte menos 48 codifica nivel (0–3), enemigo (4), penetración (8), Valdrus (16) y canje (32).
  local aviso
  if id == 17064 then aviso = 4
  elseif id >= 18204 and id <= 18205 then aviso = 4
  elseif id == 18348 then aviso = 6
  elseif id == 228165 then aviso = 4
  elseif id >= 272452 and id <= 272604 then aviso = ("100000000000000000000000000000000000000000000012211111212111112112111111111122212111111111212100000000111111220000000011111122000000000000011111111111191"):byte(id - 272451) - 48
  elseif id >= 272681 and id <= 272859 then aviso = ("11111100000010000000000000000000000000000000000000000000000000000111112211111121221121111111112211111212121211111000000001212111100000000121211110000000000001111111111119100001111"):byte(id - 272680) - 48
  elseif id >= 273327 and id <= 273436 then aviso = ("11112121011112121111121210000000000000000000000000000000000000111121211111212121121111211211111212111111111122"):byte(id - 273326) - 48
  elseif id >= 273902 and id <= 273935 then aviso = ("3000000000000000000000000000003333"):byte(id - 273901) - 48
  elseif id >= 274183 and id <= 274255 then aviso = ("1111212100000001111212111112121000000000000000000001111212100000011112121"):byte(id - 274182) - 48
  elseif id >= 275981 and id <= 275984 then aviso = 2
  elseif id >= 278157 and id <= 278278 then aviso = ("11000000000000000000000000000000000000000000000000004000040040004400004040000000000000000000004004000004000404000000000004"):byte(id - 278156) - 48
  elseif id >= 278390 and id <= 278668 then aviso = ("40004400000000000000400000000004000000000000040000400000000400004000004400000011000400404000000004@000000000000000400000040000000000004000000000000400040040000000040400000000000000000000000000000000000000000000000000000000004000000000000000000000000000000000000000000004000000004"):byte(id - 278389) - 48
  elseif id >= 278918 and id <= 278960 then aviso = ("4400000000000000000000000000000000000000004"):byte(id - 278917) - 48
  elseif id == 280206 then aviso = 4
  elseif id >= 280450 and id <= 280454 then aviso = ("`0P0P"):byte(id - 280449) - 48
  elseif id >= 280876 and id <= 281000 then aviso = ("P0P`00P`00000P0000P0`P00P0`P00P0`P00`0P00P0`0P0P00P0`P00P0`P000P0`P0PP0000`00P0`P00P0`P00000000000`0P0000000000P`0P00P`0P00P`"):byte(id - 280875) - 48
  elseif id == 291869 then aviso = 4
  else return end
  if aviso == 0 then return end
  local codigo = aviso % 4
  local nivel = codigo == 1 and "65 > 68" or codigo == 2 and "65 > 70" or codigo == 3 and "61 > 60"
  local condicional, penetracion = aviso % 8 >= 4, aviso % 16 >= 8
  local valdrus, canje = aviso % 32 >= 16, aviso >= 32
  -- Fin de avisos generados
  if nivel then
    -- A2: contrastado en los 294 objetos. Las webs que leen el cliente base muestran el nivel anterior a la corrección.
    local formato = GL.ingles and "A server fix changed the item level (%s). Some websites still show the old one."
        or "Una corrección del servidor cambió el nivel de objeto (%s). Algunas webs aún muestran el anterior."
    tt:AddLine(formato:format(nivel), 1, 0.82, 0.3, true)
  end
  if penetracion then
    tt:AddLine(GL.ingles and "A server fix changed the spell penetration. The item tooltip is right."
        or "Una corrección del servidor cambió la penetración de hechizos. Vale la que indica el objeto.", 1, 0.82, 0.3, true)
  end
  if condicional then
    tt:AddLine(GL.ingles and "Part of the effect depends on the enemy type. Check the target before comparing."
        or "Parte del efecto depende del tipo de enemigo. Comprueba el objetivo antes de comparar.", 0.6, 0.8, 1, true)
  end
  if valdrus then
    tt:AddLine(GL.ingles and "The Wild King and Valdrus Blackthorne are the same Hyjal encounter."
        or "En Hyjal, The Wild King y Valdrus Blackthorne son el mismo encuentro.", 0.6, 0.8, 1, true)
  end
  if canje then LineaCanje(tt) end
  return canje
end

-- 10.2.0-post1: las 108 piezas que se consiguen con un sello de banda llevan el aviso (faltaba en 56, cuya vía ya está
-- documentada) y lo demás que pide la misión. Al pasar el ratón no se consulta el cliente: los nombres son los documentados.
local function AvisoCanje(tt, id, simulado, avisado)
  local rutas = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  local pide = not simulado and rutas and rutas.PideCanje and rutas.PideCanje(id)
  if not pide then return end
  if not avisado then LineaCanje(tt) end
  local nombres = {}
  for i, objeto in ipairs(pide) do nombres[i] = rutas.NOMBRES_CANJE[objeto] end
  tt:AddLine(GL.ingles and "Besides the token, the quest asks for: " .. table.concat(nombres, " and ") .. "."
    or "Además del sello, la misión pide: " .. table.concat(nombres, " y ") .. " (en inglés en la documentación).", 0.6, 0.8, 1, true)
end

-- El plan reutiliza las diferencias por ID. Nunca aplica cifras de una web al personaje.
local function CamposPlan(tt, id, simulado)
  if simulado or type(id) ~= "number" or id < 1 or id % 1 ~= 0 then return end
  -- R41 inicio de campos
  local codigo
  if id >= 17064 and id <= 17078 then codigo = ("@00@@000000@00@"):byte(id - 17063) - 48
  elseif id >= 18202 and id <= 18205 then codigo = ("@@@@"):byte(id - 18201) - 48
  elseif id == 18348 then codigo = 3
  elseif id == 18813 then codigo = 16
  elseif id == 22383 then codigo = 32
  elseif id >= 228162 and id <= 228166 then codigo = ("@00@D"):byte(id - 228161) - 48
  elseif id == 250600 then codigo = 32
  elseif id >= 272452 and id <= 272604 then codigo = ("300000000000000000000000000000000000000000000055551155111111111111111111111111111111111111111100000000111111110000000011111111000000000000013333333333333"):byte(id - 272451) - 48
  elseif id >= 272681 and id <= 272859 then codigo = ("33331100000030000000000000000000000000000000000000000000000000000511555551111111111111111111111111111111111111111000000001111111100000000111111110000000000001333333333333300003333"):byte(id - 272680) - 48
  elseif id >= 273327 and id <= 273436 then codigo = ("11111111011111111111111110000000000000000000000000000000000000111111111111111111111111111111111111111111111111"):byte(id - 273326) - 48
  elseif id >= 273884 and id <= 273951 then codigo = ("88888888888888888898888888888888888888888888888899998888888888888888"):byte(id - 273883) - 48
  elseif id >= 274183 and id <= 274255 then codigo = ("1111111100000001111111111111111000000000000000000001111111100000011111111"):byte(id - 274182) - 48
  elseif id >= 275981 and id <= 275984 then codigo = ("1111"):byte(id - 275980) - 48
  elseif id >= 276538 and id <= 276541 then codigo = ("8888"):byte(id - 276537) - 48
  elseif id >= 278157 and id <= 278322 then codigo = ("110000000000000000000000000000000000000000000@0@00@0@@@@A@@@@@@@@@000@@@@000000@@@00000000@@0@@0@@@@@@@@00@@0@@@@@@@@@@0@@0@0000000000000@@@@@0@0@00@@@0@0@A@@@0@@@@@@"):byte(id - 278156) - 48
  elseif id >= 278389 and id <= 278669 then codigo = ("@@000@0000000000@0@@@@0@@@0@@00@@@00@0@@@@@@@@@@0@@@@@@0@0@0@@00@@0@@000000@00011000@@@0@00@@00000@00000000A@00000@@0000@@@00000000@000@0@0000000000@0@0@@0@@@@@@@@@@0C000000000000000000000000000000000000000000000000000@000000D@@0000000000000000000000000000000000000000@@D@@@@@0@@D@"):byte(id - 278388) - 48
  elseif id >= 278918 and id <= 278962 then codigo = ("@@@@00000@@@@@@@@@A0@@00@0000000000000000@@@@"):byte(id - 278917) - 48
  elseif id >= 279482 and id <= 279497 then codigo = ("@00@@@@@0@@0@@0@"):byte(id - 279481) - 48
  elseif id >= 280206 and id <= 280213 then codigo = ("@@00000@"):byte(id - 280205) - 48
  elseif id >= 280450 and id <= 280455 then codigo = ("@0@0@@"):byte(id - 280449) - 48
  elseif id >= 280876 and id <= 281002 then codigo = ("@@@@00@@000@0@0000@0@@@0@0@@@0@0@@@0@0@00@@@0@0@@0@0@@@0@0@@@@0@0@@0@@0000@@0@0@@@0@0@@@000@000000@0@@00000000@@@0@0@@@0@0@@@0@"):byte(id - 280875) - 48
  elseif id == 291869 then codigo = 20
  else return end
  -- R41 fin de campos
  if codigo == 0 then return end
  local en = GL.ingles
  if codigo % 4 >= 2 then
    tt:AddLine(en and "A server fix changed the weapon damage and DPS. The item link is right."
        or "Una corrección del servidor cambió el daño y los DPS del arma. Valen los del enlace.", 1, 0.82, 0.3, true)
  elseif codigo % 2 == 1 then
    tt:AddLine(en and "A server fix changed the stats. The comparison uses the item data from your client."
        or "Una corrección del servidor cambió las estadísticas. La comparación usa los datos de tu cliente.", 1, 0.82, 0.3, true)
  end
  if codigo % 8 >= 4 then
    tt:AddLine(en and "An effect is missing from one source. Check the in-game description."
        or "Una fuente indica un efecto sin describirlo. Comprueba la descripción en el juego.", 1, 0.82, 0.3, true)
  end
  if codigo >= 8 and R.Fase() == "prebanda" then
    local aviso
    -- la marca 16 (vía de banda) la resuelve S.AccesoPlan con las vías de RutasEquipo60
    if codigo % 16 >= 8 then
      aviso = en and "The recipe uses material 274030, which only comes from disenchanting raid loot."
          or "La receta usa el material 274030, que solo sale al desencantar botín de banda."
    elseif codigo >= 32 then
      aviso = en and "This craft also needs an alchemy flask. Check access to its recipe and ingredients."
          or "La fabricación también requiere un frasco de Alquimia. Comprueba el acceso a su receta e ingredientes."
    end
    if aviso then tt:AddLine(aviso, 1, 0.82, 0.3, true) end
  end
end

-- 10.2.0-alpha1 (E03.C3/C4): acceso real a la pieza con este personaje, según las vías de RutasEquipo60. Solo habla si
-- hay algo que decidir: un bloqueo, un requisito que falta o una fabricación que se puede encargar.
function S.PersonajeRutas(ctx)
  ctx = ctx or R.Contexto()
  return { faccion = ctx.faccion, sinBanda = ctx.modalidad == "pve" and ctx.fase == "prebanda",
    profesiones = function(s) return GL.NivelProfesion and (GL.NivelProfesion({ skill = s })) or nil end,
    especialidades = function(h)   -- 10.2.2: true, false si tiene la rama que la excluye, o nil si el cliente no lo confirma
      local m = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
      if m and m.Especialidad then return m.Especialidad(h, GL.RecetaConocida976) end
      return GL.RecetaConocida976 and GL.RecetaConocida976(h)
    end,
    reputaciones = function(f) local d = GL.ReputacionPorID977 and GL.ReputacionPorID977(f); return d and d.rango end,
    misiones = function(q) return C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(q) end }
end
-- 10.2.1 (AUD-EQ-004): nombre de una especialización de fabricación; primero el del propio cliente.
local function NombreEspecialidad(h)
  local r = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  local v = r and r.ESPECIALIDADES and r.ESPECIALIDADES[h]
  return v and (GL.NombreHechizo and GL.NombreHechizo(h) or GL.ingles and v.en or v.es or v.en) or nil
end
function S.TextoAcceso(r)
  local en, o = GL.ingles, r and r.ruta
  if not o or not r.motivo then return nil end
  if r.motivo == "banda" then return en and "Every known source requires a raid." or "Todas las vías conocidas requieren banda.", true end
  if r.motivo == "bando" then
    if r.estado ~= "bloqueada" then return nil end
    local horda = o.bando == "Horde"
    return en and ("Only the %s can get it."):format(horda and "Horde" or "Alliance") or ("Solo la consigue la %s."):format(horda and "Horda" or "Alianza"), true
  end
  if r.motivo == "profesion" or r.motivo == "encargo" then
    local nombre
    for _, p in ipairs(GL.N60 and GL.N60.Profesiones and GL.N60.Profesiones.LISTA or {}) do if p.skill == o.profesion then nombre = en and p.en or p.es end end
    if not nombre then return nil end
    if r.motivo == "encargo" then return (en and "Crafted with %s %d: another player can make it or sell it to you." or "Se fabrica con %s %d: puedes encargarla o comprarla."):format(nombre, o.habilidad) end
    return (en and "Requires %s %d to craft it yourself; it binds on pickup." or "Requiere %s %d y fabricarla tú: se liga al recogerla."):format(nombre, o.habilidad)
  end
  if r.motivo == "reputacion" then
    local f = GL.DatosReputacion and GL.DatosReputacion()[o.faccion]
    local rango = _G["FACTION_STANDING_LABEL" .. tostring(o.rango)]
    local t = (en and "Requires reputation: %s, %s." or "Requiere reputación: %s, %s."):format(f and f.n or tostring(o.faccion), type(rango) == "string" and rango or tostring(o.rango) .. "/8")
    if o.via == "mejorar" then t = t .. (en and " Upgrade the previous ring with Nelanna's Enchanted Jewel (Winterspring)." or " Se mejora el anillo anterior con la joya de Nelanna (Cuna del Invierno).") end
    return t
  end
  if r.motivo == "mision" and r.estado == "falta" then return en and "A previous quest is still missing." or "Te falta una misión previa." end
end
-- 10.2.1: etapa de la progresión y dificultad de llegar a la pieza, contada por requisitos (EtapasEquipo60). No dice nada
-- de su rendimiento, ni da probabilidades o tiempos: no hay fuente que los acredite en Forever.
local TXT_ETAPA = { prebanda = { "antes de banda", "before raids" }, banda = { "banda", "raid" }, jcj = { "JcJ", "PvP" } }
local TXT_DIFICULTAD = { facil = { "fácil", "easy" }, media = { "media", "medium" }, dificil = { "difícil", "hard" } }
local TXT_REQUISITO = {
  botin = { "botín", "loot" }, jcj = { "honor", "honor" }, mejorar = { "mejora del anillo anterior", "upgrade of the previous ring" },
  canje = { "sello de banda", "raid token" }, banda = { "banda", "raid" }, profesion = { "profesión propia", "own profession" },
  especialidad = { "especialización", "specialization" }, previa = { "misión previa", "previous quest" },
  reputacion = { "reputación", "reputation" }, rango = { "rango", "rank" },
  moneda = { "moneda u objeto especial", "special currency or item" },
}
function S.TextoEtapa(id, rutas, p)
  local E = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.EtapasEquipo60
  local v = E and E.Objeto(id, rutas, p)
  if not (v and v.dificultad) or v.estado == "bloqueada" then return nil end
  local k, t = GL.ingles and 2 or 1, {}
  local T = GL.N60.TextosObtencion
  if T and T.ReputacionPorConfirmar(id) then     -- 10.2.4: sin saber la reputación no se promete un acceso fácil
    return (k == 2 and "Stage: %s. Access: depends on a reputation still to be confirmed." or "Etapa: %s. Acceso: depende de una reputación por confirmar."):format(TXT_ETAPA[v.etapa][k])
  end
  for i, m in ipairs(v.motivos) do t[i] = TXT_REQUISITO[m][k] end
  return (k == 2 and "Stage: %s. Access: %s%s." or "Etapa: %s. Acceso: %s%s."):format(TXT_ETAPA[v.etapa][k], TXT_DIFICULTAD[v.dificultad][k], #t > 0 and " (" .. table.concat(t, ", ") .. ")" or "")
end
-- 10.2.4 (bloque 4): por qué está esa pieza en el plan, dicho para el jugador. Las referencias de la investigación siguen en
-- e.fuente y e.detalle; aquí no salen.
local TXT_PORQUE = {
  pvp = { "Recompensa JcJ elegida para tu especialización. Provisional: no es una lista BiS.", "PvP reward picked for your specialization. Provisional: not a BiS list." },
  pvp_resto = { "Completa el equipo donde no hay recompensa JcJ, o es la alternativa. Sale de simulaciones JcE: no miden el aguante ni los efectos en JcJ.",
    "Fills the gear where there is no PvP reward, or is the alternative. It comes from PvE simulations: they do not measure survival or PvP effects." },
  pvp_clase = { "Conjunto JcJ de tu clase: no está elegido para tu especialización.", "PvP set of your class: it is not picked for your specialization." },
  pve = { "Candidata para tu especialización según simulaciones JcE, sin comprobar en el juego.", "Candidate for your specialization from PvE simulations, not checked in the game." },
  tier = { "Pieza del conjunto de banda para tu función.", "Raid set piece for your role." },
  botin = { "Botín de banda para tu función.", "Raid drop for your role." },
  mazmorra = { "Pieza de mazmorra recomendada para tu clase.", "Dungeon piece suggested for your class." },
  a01 = { "Candidata para tu especialización antes de la primera banda. No se compara con tu equipo.", "Candidate for your specialization before the first raid. It is not compared with your gear." },
  medida = { "En el simulador supera a las demás candidatas de antes de banda. No se compara con tu equipo.", "In the simulator it beats the other pre-raid candidates. It is not compared with your gear." },
}
function S.PorQue(e, ctx)
  local f, k = type(e.fuente) == "string" and e.fuente or "", nil
  if e.guia then k = ctx and ctx.modalidad == "pvp" and (e.recompensaJcJ and "pvp" or "pvp_resto") or "pve"
  elseif e.a01 then k = f:find("Laboratorio", 1, true) and "medida" or "a01"
  elseif f:find("Provisional", 1, true) then
    k = f:find("Tier", 1, true) and "tier" or (f:find("JcJ", 1, true) or f:find("PvP", 1, true)) and "pvp_clase"
      or (f:find("banda", 1, true) or f:find("raid", 1, true)) and "botin" or "mazmorra"
  end
  return k and TXT_PORQUE[k][GL.ingles and 2 or 1] or nil
end
-- Obtención de una fila: una línea por vía (jefe, misión, vendedor, reputación, profesión y materiales, honor). Una fila que
-- no viene del plan (lista del comparador) conserva su propio detalle.
function S.ObtencionPlan(tt, e, ctx, propio, plan)
  local en = GL.ingles
  local porque = (propio or e.guia or e.a01) and S.PorQue(e, ctx) or nil
  if porque then tt:AddLine(porque, 0.85, 0.85, 0.85, true)
  else
    -- lista de otro proveedor o del comparador: su propia procedencia y su detalle, como antes
    local Q = GL.QoL
    local fuente = plan and type(e.fuente) == "string" and L(e.fuente):gsub("^Provisional%s*·%s*", "") or nil
    local detalle = type(e.detalle) == "string" and L(e.detalle) or nil
    if plan and detalle and Q and Q.DetalleSinRepetir then detalle = Q.DetalleSinRepetir(detalle) end
    if fuente or detalle then tt:AddLine((plan and L"Obtención: " or "") .. (fuente or "") .. ((fuente and detalle) and " · " or "") .. (detalle or ""), 0.85, 0.85, 0.85, true) end
  end
  local T = GL.N60 and GL.N60.TextosObtencion
  local lineas, callan = nil, 0
  if T and type(e.id) == "number" then lineas, callan = T.Lineas(e.id, ctx and ctx.faccion) end
  if not lineas or #lineas == 0 and not porque then return end
  tt:AddLine(L"Obtención: ", 0.41, 0.80, 0.94)
  if #lineas == 0 then tt:AddLine(en and "The sources do not say yet where it comes from." or "Las fuentes aún no dicen de dónde sale.", 0.6, 0.6, 0.6, true) end
  for _, t in ipairs(lineas) do tt:AddLine(t, 0.9, 0.9, 0.9, true) end
  if callan > 0 then tt:AddLine((en and "And %d more ways." or "Y %d vías más."):format(callan), 0.6, 0.6, 0.6, true) end
end
function S.AccesoPlan(tt, e, ctx)
  local rutas = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  if not rutas or type(e.id) ~= "number" then return end
  local p = S.PersonajeRutas(ctx)
  local r = rutas.Resolver(e.id, p)
  local texto, bloqueo = S.TextoAcceso(r)
  -- reputación, oficio y materiales ya salen en «Obtención»: aquí solo lo que cierra la pieza o lo que te falta
  if texto and not bloqueo and r.motivo ~= "mision" and GL.N60.TextosObtencion then texto = nil end
  if texto then tt:AddLine(texto, bloqueo and 1 or 0.85, bloqueo and 0.45 or 0.85, bloqueo and 0.45 or 0.85, true) end
  for _, o in ipairs(rutas.Leer(e.id) or {}) do     -- la especialización solo limita a quien la fabrica: la pieza se puede encargar
    local esp = o.especialidad and NombreEspecialidad(o.especialidad)
    if esp then tt:AddLine((GL.ingles and "Whoever crafts it needs the specialization: %s." or "Quien la fabrique necesita la especialización: %s."):format(esp), 0.85, 0.85, 0.85, true); break end
  end
  local etapa = S.TextoEtapa(e.id, rutas, p)
  if etapa then tt:AddLine(etapa, 0.7, 0.7, 0.75, true) end
  local s = e.sustituye
  if s then
    local motivo = s.motivo == "banda" and (GL.ingles and "it requires a raid" or "requiere banda") or (GL.ingles and "it belongs to the other faction" or "es del otro bando")
    tt:AddLine((GL.ingles and "Replaces %s here: %s." or "Ocupa el sitio de %s: %s."):format(NombreDocumental(s.id) or ("ID " .. s.id), motivo), 0.6, 0.8, 1, true)
  end
end
-- prueba 07: la ayuda de una pieza en dos o tres líneas. Las de JcJ, su precio; las demás, de dónde salen (las dos primeras
-- vías) y solo lo que de verdad te cierra el paso. Si las fuentes no dan ninguna vía, lo que diga la lista de la que viene.
S.MAX_VIAS = 2
function S.ResumenPlan(tt, e, ctx, propio)
  local J, T, en = GL.JcJ103, GL.N60 and GL.N60.TextosObtencion, GL.ingles
  local lineas, mas = J and J.Lineas(e.id), 0
  if not lineas and T and type(e.id) == "number" then
    local l, callan = T.Lineas(e.id, ctx and ctx.faccion)
    if l and #l > 0 then
      lineas = {}
      for i = 1, math.min(#l, S.MAX_VIAS) do lineas[i] = l[i] end
      mas = #l - #lineas + (callan or 0)
    end
  end
  if not lineas then
    local fuente = not (propio or e.guia or e.a01) and (type(e.detalle) == "string" and e.detalle or type(e.fuente) == "string" and e.fuente) or nil
    lineas = { fuente and L(fuente) or en and "The sources do not say yet where it comes from." or "Las fuentes aún no dicen de dónde sale." }
  end
  for _, t in ipairs(lineas) do tt:AddLine(t, 0.9, 0.9, 0.9, true) end
  if mas > 0 then tt:AddLine((en and "And %d more." or "Y %d más."):format(mas), 0.6, 0.6, 0.6, true) end
  local rutas = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  if not rutas or type(e.id) ~= "number" or J and J.Precio(e.id) then return end
  local pide, nombres = rutas.PideCanje and rutas.PideCanje(e.id), {}
  for i, objeto in ipairs(pide or {}) do nombres[i] = rutas.NOMBRES_CANJE[objeto] end
  if #nombres > 0 then tt:AddLine((en and "Besides the token: " or "Además del sello: ") .. table.concat(nombres, en and " and " or " y ") .. ".", 0.9, 0.9, 0.9, true) end
  local r = rutas.Resolver(e.id, S.PersonajeRutas(ctx))
  local texto, bloqueo = S.TextoAcceso(r)
  if texto and (bloqueo and r.motivo ~= "banda" or r.motivo == "mision") then tt:AddLine(texto, 1, 0.45, 0.45, true) end
end
-- 10.2.2: lo demás que sirve en ese puesto antes de banda, para quien no tiene a mano lo que enseña la fila. La lista
-- (EQUIPO60_ALTERNATIVAS) va de más a menos en el simulador; el acceso se dice aparte y no cambia el orden. Solo se lee al
-- abrir la ayuda: pintar el plan no hace ninguna consulta más. Las que tu bando o la banda cierran no salen.
-- El nombre se pide al cliente una sola vez por pieza y se guarda durante la sesión: volver a pasar el ratón no consulta nada.
local nombresAlt = {}
local function NombreAlternativa(id)
  if nombresAlt[id] then return nombresAlt[id] end
  local n, cacheado = S._NombreObjeto({ id = id })
  if cacheado then nombresAlt[id] = n else S._altEspera = S._altEspera or {}; S._altEspera[id] = true end
  return n
end
-- 10.2.4: si la ayuda sigue abierta sobre su fila cuando llegan los nombres que le faltaban, se rehace una vez con ellos
function S.RefrescarAyuda()
  local f, esp = S._altFila, S._altEspera
  if not (f and esp and next(esp)) then return end
  local tt = GameTooltip
  local abierta = tt and tt.IsOwned and tt.IsShown and tt:IsShown() and tt:IsOwned(f)
  if abierta == true and f:IsVisible() then S.TooltipPlan(f) else S._altEspera, S._altFila = nil, nil end
end
function S.AlternativasPlan(tt, ranura, id)
  local ctx, N = R.Contexto(), GL.N60
  local sobran = S._sobran and S._sobran[R.ClaveVista(ranura) or ""]
  if ctx and sobran and N and N.MotoresEquipo and N.MotoresEquipo.EtapasEquipo60 then     -- 10.2.4: Banda y JcJ, lo que no cabe en las dos filas
    local E, rutas, p, n, en = N.MotoresEquipo.EtapasEquipo60, N.MotoresEquipo.RutasEquipo60, S.PersonajeRutas(ctx), 0, GL.ingles
    for _, x in ipairs(sobran) do
      local v = x ~= id and n < 4 and E.Objeto(x, rutas, p)
      if v and v.estado ~= "bloqueada" then
        if n == 0 then tt:AddLine(en and "Other pieces that work here, in no particular order:" or "Otras piezas que sirven aquí, sin orden de mejora:", 0.41, 0.80, 0.94, true) end
        n = n + 1
        tt:AddLine("  " .. NombreAlternativa(x) .. (v.dificultad and " · " .. TXT_ETAPA[v.etapa][en and 2 or 1] or ""), 0.85, 0.85, 0.85, true)
      end
    end
    return
  end
  if not (ctx and ctx.modalidad == "pve" and ctx.fase == "prebanda" and N and N.EQUIPO60_ALTERNATIVAS and N.MotoresEquipo) then return end
  local t = N.EQUIPO60_ALTERNATIVAS[ctx.clase or ""]
  t = t and t[ctx.especializacion or ""]
  local rutas, E, k = N.MotoresEquipo.RutasEquipo60, N.MotoresEquipo.EtapasEquipo60, R.ClaveVista(ranura)
  if type(t) ~= "string" or not (rutas and E and k) then return end
  local lista, p, n, en = (";" .. t .. ";"):match(";" .. (k == "reliquia" and "distancia" or k) .. "=([^;]*);"), S.PersonajeRutas(ctx), 0, GL.ingles
  local pintado = {}
  for _, e in ipairs(S._pintados or {}) do if e.id then pintado[e.id] = true end end
  for x, dos in (lista or ""):gmatch("(%d+)(d?)") do
    x = tonumber(x)
    local v = x ~= id and not pintado[x] and E.Objeto(x, rutas, p)
    if v and v.dificultad and v.estado ~= "bloqueada" then
      if n == 0 then tt:AddLine(en and "Other pieces that work here, from most to least in the simulator:" or "Otras piezas que sirven aquí, de más a menos en el simulador:", 0.41, 0.80, 0.94, true) end
      n = n + 1
      local azar = v.ruta.via == "botin" and not v.ruta.fuente
      tt:AddLine("  " .. NombreAlternativa(x) .. (dos == "d" and (en and " (two-hand)" or " (dos manos)") or "") .. " · "
        .. (azar and (en and "world drop" or "botín del mundo") or (en and TXT_DIFICULTAD[v.dificultad][2] .. " access" or "acceso " .. (v.dificultad == "media" and "medio" or TXT_DIFICULTAD[v.dificultad][1]))), 0.85, 0.85, 0.85, true)
    end
  end
end

local function Fila(i)
  local f = ui.filas[i]
  if f then return f end
  f = CreateFrame("Frame", nil, ui.panel)
  f:SetHeight(ALTO_FILA)
  f.ranura = GL.Texto(f, "GameFontHighlightSmall")
  f.ranura:SetPoint("LEFT", f, "LEFT", 0, 0)
  f.ranura:SetWidth(96)
  GL.UnaLinea(f.ranura)
  f.nombre = GL.Texto(f, "GameFontHighlightSmall")
  f.nombre:SetPoint("LEFT", f.ranura, "RIGHT", 4, 0)
  f.nombre:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  GL.UnaLinea(f.nombre)
  -- rc3 (RC2-REAL-003): segunda línea de la planificación (procedencia, nivel, estado) cuando no cabe en una
  f.info = GL.Texto(f, "GameFontHighlightSmall")
  f.info:SetPoint("TOPLEFT", f.nombre, "BOTTOMLEFT", 0, -2)
  f.info:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  GL.UnaLinea(f.info)
  f.info:Hide()
  -- 10.1.1 (RC3-REAL-002): icono del objeto en la planificación (solo filas con objeto)
  f.icono = f:CreateTexture(nil, "ARTWORK")
  f.icono:SetSize(LADO_ICONO, LADO_ICONO)
  if f.icono.SetTexCoord then f.icono:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
  f.icono:Hide()
  f:EnableMouse(true)
  f:SetScript("OnEnter", function(self)
    if GameTooltip and (self.vacia or self.e) then S.TooltipPlan(self) end
  end)
  f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end; if GL.QoL and GL.QoL.CerrarComparacion then GL.QoL.CerrarComparacion() end end)
  -- rc2 (Q03): Mayús + clic enlaza el objeto (enlace de la caché ya leída al pintar; si no estaba, se lee al hacer clic)
  f:SetScript("OnMouseUp", function(self)
    local e = rawget(self, "e")
    if type(e) == "table" and not rawget(self, "vacia") and GL.QoL then GL.QoL.ClicEnlace(rawget(self, "enlace") or e.enlace or e.id) end
  end)
  ui.filas[i] = f
  return f
end

local AYUDA_OBJETO = {
  cargando = "El cliente aún no ha enviado el nombre de este objeto. La fila cambia sola al recibirlo.",
  sinrespuesta = "El servidor no ha devuelto los datos de este objeto. Se reintenta un número limitado de veces.",
  noexiste = "El servidor dice que este objeto no existe en tu versión del juego.",
}
-- rc3 (RC2-REAL-003B): tooltip de un objetivo de nivel 60. Primero el del objeto (el del cliente, intacto: estadísticas,
-- efectos y bonificaciones de conjunto); debajo, una sección de la guía ordenada (estado, obtención, restricciones, si
-- ya lo tienes y lo demás) sin repetir nivel requerido, tipo ni ranura, que ya da el cliente. Si el cliente aún no tiene
-- el objeto, el nivel sí se dice. Sin consultas nuevas: el nivel de objeto sale de la lectura hecha al pintar la fila.
function S.TooltipPlan(self)
  local tt = GameTooltip
  S._altEspera, S._altFila = nil, self
  local Q = GL.QoL
  if Q and Q.AnclarTooltip then Q.AnclarTooltip(tt, self) else tt:SetOwner(self, "ANCHOR_LEFT") end
  local vacia = rawget(self, "vacia")
  if vacia then
    tt:AddLine(vacia.etiqueta, 1, 1, 1)
    local st = vacia.estado or "sinobjetivo"
    tt:AddLine(L(TEXTO_VACIA_T[st] or TEXTO_VACIA_T.sinobjetivo), 0.75, 0.75, 0.75, true)
    tt:AddLine(L(AYUDA_VACIA_T[st] or AYUDA_VACIA_T.sinobjetivo), 0.85, 0.85, 0.85, true)
    if st == "sinobjetivo" and not rawget(self, "simulado") then S.AlternativasPlan(tt, vacia.ranura) end
    tt:Show()
    return
  end
  local e = rawget(self, "e")
  if not e then return end
  GL.comparado103, GL.enPlan103 = nil, true
  local hay = e.id and tt.SetHyperlink and pcall(tt.SetHyperlink, tt, rawget(self, "enlace") or ("item:" .. e.id))
  GL.enPlan103 = nil
  if not hay then tt:AddLine(e.nombre or NombreDocumental(e.id) or tostring(e.id), 1, 1, 1) end
  if rawget(self, "respaldo") == "en" then
    tt:AddLine(L"Nombre en inglés de la documentación: el cliente aún no ha enviado el suyo. Cambia solo al recibirlo.", 0.75, 0.75, 0.75, true)
  elseif AYUDA_OBJETO[rawget(self, "sinNombre") or ""] then
    tt:AddLine(L(AYUDA_OBJETO[rawget(self, "sinNombre")]), 0.75, 0.75, 0.75, true)
  end
  -- prueba 07: solo lo que cuesta o de dónde sale, lo que te lo impide y si ya es tuya
  if not GL.comparado103 then
    tt:AddLine(" ")
    tt:AddLine(L"Guía del Aventurero", 0.41, 0.80, 0.94)
  end
  if rawget(self, "simulado") then tt:AddLine(L"Dato simulado de prueba", 1, 0.4, 0.4)
  else S.ResumenPlan(tt, e, R.Contexto(), rawget(self, "propio")) end
  if not hay and type(e.nivelRequerido) == "number" then
    tt:AddLine(L"Nivel requerido " .. e.nivelRequerido, e.equipableAhora == false and 1 or 0.85, e.equipableAhora == false and 0.45 or 0.85, e.equipableAhora == false and 0.45 or 0.85, true)
  end
  local tuya = Q and Q.YaLoTienes and Q.YaLoTienes(e.id, Q.TooltipPlan and Q.TooltipPlan(tt))
  if tuya then tt:AddLine(tuya, 0.4, 0.8, 1, true) end
  tt:Show()
  if Q and Q.CerrarComparacion then Q.CerrarComparacion() end
end

-- rc3 (RC2-REAL-003): tipo de objetivo de la fila, con color propio (Tier, Banda, Pre-banda, JcJ). Sale de la
-- procedencia que ya da el proveedor; si no la trae, de la modalidad elegida. Nada se clasifica de nuevo.
local COLOR_OBJETIVO = { Tier = "|cffc79cff", Banda = "|cffff9d4d", ["Pre-banda"] = "|cff5fd3bc", JcJ = "|cffff6f6f" }
local etapaGuia = {}
local function EtiquetaObjetivo(e, ctx)
  local f = type(e.fuente) == "string" and e.fuente or ""
  local k
  if e.guia then   -- 10.2.4: de dónde sale la pieza de verdad; en las listas de Banda y JcJ hay piezas de mazmorra o de oficio
    if etapaGuia[e.id] == nil then
      local m = GL.N60 and GL.N60.MotoresEquipo
      local v = m and m.EtapasEquipo60 and m.EtapasEquipo60.Objeto(e.id, m.RutasEquipo60)
      etapaGuia[e.id] = v and v.etapa or false
    end
    local v = etapaGuia[e.id]
    k = v == "banda" and "Banda" or v == "prebanda" and "Pre-banda" or (v == "jcj" or ctx and ctx.modalidad == "pvp") and "JcJ" or "Banda"
  elseif f:find("Tier") then k = "Tier"
  elseif f:find("JcJ") or f:find("PvP") then k = "JcJ"
  elseif f:find("banda") or f:find("[Rr]aid") then k = "Banda"
  elseif e.a01 or f:find("A01") then k = "Pre-banda"
  elseif ctx and ctx.modalidad == "pvp" then k = "JcJ"
  elseif ctx and ctx.fase == "bis" then k = "Banda"
  else k = "Pre-banda" end
  return COLOR_OBJETIVO[k] .. L(k) .. "|r"
end

-- 10.2.4 (EQ-REAL-001): la fila solo preguntaba a GetItemInfo global. Forever trae C_Item.GetItemInfo y puede no traer la
-- global: la fila se quedaba en «Objeto ID» para siempre aunque el tooltip, que es del cliente, sí lo enseñara. Ahora se
-- pregunta primero a C_Item y a la global solo si es otra función y la primera no dio nombre.
-- Devuelve el nombre coloreado y si el cliente ya lo tenía en caché (una sola llamada a GetItemInfo por fila:
-- con todas las filas visibles se mantiene el presupuesto de consultas de RC1).
-- 10.1.1 (RC3-REAL-002): la misma y única llamada a GetItemInfo de siempre, leyendo también su 10.º valor (la textura).
local function Limpio(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local function LeerCon(f, id)
  if type(f) ~= "function" then return nil end
  local ok, n, enlace, calidad, ilvl, nivelMin, _, _, _, _, textura = pcall(f, id)
  n = ok and Limpio(n) or nil
  if type(n) ~= "string" or not n:match("%S") then return nil end
  enlace = Limpio(enlace)
  local otro = type(enlace) == "string" and tonumber(enlace:match("|Hitem:(%d+)") or enlace:match("^item:(%d+)"))
  if otro and otro ~= id then return nil end
  return n, enlace, Limpio(calidad), Limpio(ilvl), Limpio(nivelMin), Limpio(textura)
end
local function LeerObjeto(id)
  local moderna, clasica = C_Item and C_Item.GetItemInfo or nil, GetItemInfo
  local n, enlace, calidad, ilvl, nivelMin, textura = LeerCon(moderna, id)
  if not n and clasica ~= moderna then n, enlace, calidad, ilvl, nivelMin, textura = LeerCon(clasica, id) end
  return n, enlace, calidad, ilvl, nivelMin, textura
end
local function TexturaValida(t) return (type(t) == "string" and t ~= "") or (type(t) == "number" and t > 0) end
-- R41: reutilizar la lectura validada del motor (enlace del cliente con el mismo ID). El resto de proveedores,
-- incluidas las filas A01, conserva la ruta de GetItemInfo y sus avisos de caché fría.
-- 10.1.5-alpha1: el motor no trae la textura. Si la fila la trae válida se usa; si no, el icono del objeto por su ID
-- (C_Item.GetItemIconByID o GetItemIcon, como Bandas.lua y Botin.lua), sin una segunda llamada a GetItemInfo.
local function IconoPorId(id)
  for _, f in ipairs({ C_Item and C_Item.GetItemIconByID or false, GetItemIcon or false }) do
    if type(f) == "function" then
      local ok, t = pcall(f, id)
      t = ok and Limpio(t) or nil
      if TexturaValida(t) then return t end
    end
  end
end

-- 10.2.4 (EQ-REAL-001): peticiones de objetos sin nombre. Con tope: R.MAX_PEDIDOS por objeto y sesión, y solo desde las
-- filas que se están pintando. pedidos[id] = { n = veces pedido, fallo = "noexiste" | "sinrespuesta" | nil }.
local repaso = { vueltas = 0 }   -- repasos hechos para lo que hay a la vista (más abajo)
R.MAX_PEDIDOS = 3
local pedidos = {}
S._pedidos = pedidos   -- pruebas
local function PedirObjeto(id, repetir)
  if type(id) ~= "number" then return end
  local p = pedidos[id]
  if not p then p = { n = 0 }; pedidos[id] = p end
  if p.n >= R.MAX_PEDIDOS or p.fallo == "noexiste" or (p.n > 0 and not repetir) then return end   -- pintar pide una vez; repetir, solo el repaso
  p.n = p.n + 1
  local f = C_Item and C_Item.RequestLoadItemDataByID
  if type(f) == "function" then pcall(f, id) end   -- sin ella, la propia lectura de la ficha ya la pide
end
-- Un objeto no existe solo si el servidor lo dijo Y el cliente tampoco lo conoce; un fallo suelto es «sin respuesta».
local function AusenciaConfirmada(id)
  local f = C_Item and C_Item.DoesItemExistByID
  if type(f) == "function" then
    local ok, v = pcall(f, id)
    if ok then
      v = Limpio(v)
      if v == false then return IconoPorId(id) == nil end
    end
  end
  -- Solo un false explícito sin icono acredita ausencia. Un error o nil no la acredita.
  return false
end
local function ObjetoFallido(id, exito)
  local p = pedidos[id]
  if not p then p = { n = R.MAX_PEDIDOS }; pedidos[id] = p end
  local antes = p.fallo
  p.fallo = exito == false and AusenciaConfirmada(id) and "noexiste" or "sinrespuesta"
  return p.fallo ~= antes
end
function S.EstadoObjeto(id)
  local p = pedidos[id]
  return p and p.fallo or "cargando"
end
local MARCA_OBJETO = { cargando = "cargando nombre…", sinrespuesta = "sin respuesta del servidor", noexiste = "no existe en este cliente" }
local function NombreObjeto(e)
  local n, enlace, calidad, ilvl, nivelMin, textura
  if type(e.enlaceCliente) == "string" and type(e.nombre) == "string" and type(e.calidad) == "number"
      and type(e.ilvl) == "number" and tonumber(e.enlaceCliente:match("|Hitem:(%d+)")) == e.id then
    n, enlace, calidad, ilvl, nivelMin = e.nombre, e.enlaceCliente, e.calidad, e.ilvl, e.nivelRequerido
    textura = Limpio(e.textura)
    if not TexturaValida(textura) then
      textura = IconoPorId(e.id)
      if not textura then
        local _, _, _, _, _, t = LeerObjeto(e.id)
        textura = t
      end
    end
  else
    n, enlace, calidad, ilvl, nivelMin, textura = LeerObjeto(e.id)
  end
  enlace = type(enlace) == "string" and enlace or nil
  local cacheado = type(n) == "string"
  nivelMin = (cacheado and type(nivelMin) == "number") and nivelMin or nil
  S._ilvl = (cacheado and type(ilvl) == "number") and ilvl or nil   -- rc3: para el tooltip (misma lectura, sin otra consulta)
  -- 10.2.4: el icono es un dato fijo del cliente; si la ficha aún no ha llegado, se pide por ID sin esperar al nombre
  S._textura = (cacheado and TexturaValida(textura)) and textura or IconoPorId(e.id)
  local respaldo
  S._sinNombre = nil
  local nombre = cacheado and n or nil
  if not nombre then
    nombre = (type(e.nombre) == "string" and e.nombre:match("%S") and e.nombre) or NombreDocumental(e.id)
    if nombre then respaldo = ClienteEnIngles() and "doc" or "en" end
  end
  if not nombre then
    nombre = L"Objeto " .. tostring(e.id)
    S._sinNombre = S.EstadoObjeto(e.id)   -- 10.2.4: «cargando», «sinrespuesta» o «noexiste»: el número solo no dice qué pasa
  end
  local c = type(calidad) == "number" and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[calidad]
  if c and c.hex then return (GL.ColorCalidad103 and GL.ColorCalidad103(calidad) or c.hex) .. nombre .. "|r", cacheado, nivelMin, enlace, respaldo end
  if type(e.calidad) == "number" and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[e.calidad] and ITEM_QUALITY_COLORS[e.calidad].hex then
    return (GL.ColorCalidad103 and GL.ColorCalidad103(e.calidad) or ITEM_QUALITY_COLORS[e.calidad].hex) .. nombre .. "|r", cacheado, nivelMin, enlace, respaldo
  end
  return nombre, cacheado, nivelMin, enlace, respaldo
end
S._NombreDocumental, S._NombreObjeto = NombreDocumental, NombreObjeto   -- pruebas (E12.C3)

------------------------------------------------------------------------
-- Ranuras de la planificación: vista por ranura de equipo, con las ranuras sin objetivo (solo visual, sin consultas)
------------------------------------------------------------------------
local ORDEN_PLAN = { "cabeza", "cuello", "hombros", "espalda", "pecho", "munecas", "manos", "cintura", "piernas", "pies",
  "anillo", "abalorio", "principal", "secundaria", "distancia", "reliquia" }
local ARMADURA_JOYAS = { "cabeza", "cuello", "hombros", "espalda", "pecho", "munecas", "manos", "cintura", "piernas", "pies", "anillo", "abalorio" }
-- clave del catálogo -> ranura de equipo y tipo de objeto que se pone en ella
local GRUPO_PLAN = {
  dos_manos = { "principal", "dos manos" }, una_mano = { "principal", "una mano" }, mano_principal = { "principal", "mano principal" },
  mano_secundaria = { "secundaria", "arma" }, escudo = { "secundaria", "escudo" }, sostener = { "secundaria", "sostener" },
}
local ALTERNATIVAS = { anillo = 2, abalorio = 2 }   -- dos ranuras: sus objetivos son alternativos, no una pareja
local ETIQUETA_PLAN = { anillo = "Anillo", abalorio = "Abalorio", principal = "Mano principal", secundaria = "Mano secundaria",
  distancia = "A distancia", reliquia = "Reliquia" }
local ARMAS = { "2:0", "2:1", "2:4", "2:5", "2:6", "2:7", "2:8", "2:10", "2:13", "2:15" }
local A_DISTANCIA = { "2:2", "2:3", "2:16", "2:18", "2:19" }
local RELIQUIAS = { "4:7", "4:8", "4:9" }

-- Ranuras aplicables a la clase. Armas, armas a distancia y reliquias, según las competencias acreditadas del catálogo
-- (CatalogoAcreditado60.subclasesPermitidas); la mano secundaria siempre (objetos para sostener, como en el motor).
-- Solo lee tablas: ninguna consulta al cliente.
function R.RanurasClase(clase)
  local r = {}
  for _, k in ipairs(ARMADURA_JOYAS) do r[k] = true end
  r.secundaria = true
  local mods = GL.N60 and GL.N60.MotoresEquipo
  local cat = type(mods) == "table" and mods.CatalogoAcreditado60
  local pm = type(cat) == "table" and type(cat.subclasesPermitidas) == "table" and cat.subclasesPermitidas[clase or ""]
  if type(pm) ~= "table" then r.principal = true; return r end   -- sin competencias acreditadas: ni distancia ni reliquia
  for _, k in ipairs(ARMAS) do if pm[k] then r.principal = true end end
  for _, k in ipairs(A_DISTANCIA) do if pm[k] then r.distancia = true end end
  for _, k in ipairs(RELIQUIAS) do if pm[k] then r.reliquia = true end end
  return r
end

R.MAX_COL_RANURA = 150   -- tope de la columna de ranura (px)
R.MAX_OPCIONES = 2   -- alternativas por ranura (anillos y abalorios: dos ranuras, opciones intercambiables)
-- Lista de filas de la planificación: { ranura, e (objetivo) | vacia=true, tipo, alt, filtrada }
function R.VistaPlan(elementos, clase, conVacias, filtradas)
  local por, orden, vistos = {}, {}, {}
  for _, e in ipairs(elementos or {}) do
    local g = GRUPO_PLAN[e.ranura]
    local k = g and g[1] or e.ranura
    if not por[k] then por[k] = {}; vistos[k] = {}; orden[#orden + 1] = k end
    -- hasta R.MAX_OPCIONES por ranura y sin repetir objeto (un objeto único no se propone dos veces)
    local idk = e.id or e.nombre
    if #por[k] < R.MAX_OPCIONES and not (idk and vistos[k][idk]) then
      if idk then vistos[k][idk] = true end
      por[k][#por[k] + 1] = { e = e, tipo = g and g[2] }
    end
  end
  local aplica = R.RanurasClase(clase)
  local vista, conocidas = {}, {}
  for _, k in ipairs(ORDEN_PLAN) do
    conocidas[k] = true
    local lista = por[k]
    if lista then
      for i, x in ipairs(lista) do
        vista[#vista + 1] = { ranura = k, e = x.e, tipo = x.tipo, alt = (#lista > 1 or ALTERNATIVAS[k]) and i or nil, alternativas = ALTERNATIVAS[k] ~= nil }
      end
      -- anillos y abalorios: todas las clases tienen dos ranuras; si hay menos objetivos que ranuras, la que falta sale vacía
      if conVacias and ALTERNATIVAS[k] and aplica[k] then
        for i = #lista + 1, ALTERNATIVAS[k] do
          vista[#vista + 1] = { ranura = k, vacia = true, num = i, filtrada = filtradas and filtradas[k] or nil }
        end
      end
    elseif conVacias and aplica[k] then
      for i = 1, (ALTERNATIVAS[k] or 1) do
        vista[#vista + 1] = { ranura = k, vacia = true, num = ALTERNATIVAS[k] and i or nil, filtrada = filtradas and filtradas[k] or nil }
      end
    end
  end
  for _, k in ipairs(orden) do   -- claves que no están en el orden conocido: al final, tal cual (nunca se pierden)
    if not conocidas[k] then for _, x in ipairs(por[k]) do vista[#vista + 1] = { ranura = k, e = x.e, tipo = x.tipo } end end
  end
  return vista
end

local function ClaveVista(ranura) local g = GRUPO_PLAN[ranura]; return g and g[1] or ranura end
R.ClaveVista = function(r) return ClaveVista(r) end
-- Ranuras que ofrece el filtro: las de la clase, en el orden de la vista
function R.OpcionesFiltroRanura(clase)
  local aplica, r = R.RanurasClase(clase), {}
  for _, k in ipairs(ORDEN_PLAN) do if aplica[k] then r[#r + 1] = k end end
  return r
end

local function EtiquetaRanura(v)
  local base = L(ETIQUETA_PLAN[v.ranura] or NOMBRES_RANURA[v.ranura] or tostring(v.ranura or ""))
  if v.vacia and v.num then return base .. " " .. v.num end
  if v.alt then return base .. " (" .. L"opc." .. " " .. v.alt .. ")" end
  return base
end

-- Pre-banda planificada: para las ranuras sin objetivo del catálogo R24, los candidatos GENERALES A01 R10 de la guía
-- (Nivel60/DatosEquipo60.lua), como máximo dos por ranura, con el mismo filtro de procedencia que el comparador.
-- Solo se muestran: no se comparan con tu equipo ni se leen estadísticas (el nombre sale de la caché al pintar).
R.MAX_A01 = 2
function R.ComplementoA01(ctx, elementos)
  local r = {}
  if not (ctx and ctx.modalidad == "pve" and ctx.fase == "prebanda") then return r end
  local datos = GL.N60 and GL.N60.EQUIPO60
  local t = type(datos) == "table" and datos[ctx.clase or ""] and datos[ctx.clase or ""][ctx.especializacion or ""]
  if type(t) ~= "table" then return r end
  local cmp = GL.N60.Comparador
  local origen = cmp and cmp.OrigenGeneral
  local aplica = R.RanurasClase(ctx.clase)
  -- R24 va primero; A01 completa cada ranura hasta R.MAX_OPCIONES y nunca repite un objeto que R24 ya propone
  local cubiertas, ids = {}, {}
  for _, e in ipairs(elementos or {}) do
    local g = GRUPO_PLAN[e.ranura]
    local k = g and g[1] or e.ranura
    cubiertas[k] = (cubiertas[k] or 0) + 1
    if e.id then ids[e.id] = true end
  end
  for _, fam in ipairs(datos.orden or {}) do
    local destino = fam
    if fam == "distancia" and aplica.reliquia and not aplica.distancia then destino = "reliquia" end
    local f = t[fam]
    if aplica[destino] and type(f) == "table" and type(f.g) == "table" then
      local n = cubiertas[destino] or 0
      local fuera   -- primer candidato descartado por acceso: lo explica la ayuda de quien ocupa su sitio
      for _, id in ipairs(f.g) do
        if n >= math.min(R.MAX_OPCIONES, (cubiertas[destino] or 0) + R.MAX_A01) then break end
        local vale, motivo = true, nil
        if origen then vale, motivo = origen(id, ctx.faccion) end
        -- Sin atribuir una prohibición real. La etiqueta JcJ genérica sin requisitos
        -- no basta para recomendar un abalorio si la única misión es del otro bando.
        if vale and (id == 17904 or id == 17909) and (ctx.faccion == "Alliance" or ctx.faccion == "Horde") then
          local rutas = GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
          local ajena, otra
          for _, o in ipairs(rutas and rutas.Leer(id) or {}) do
            if o.bando and o.bando ~= ctx.faccion then ajena = true
            elseif o.via ~= "jcj" or o.rangoJcJ or o.fuente then otra = true end
          end
          if ajena and not otra then vale = nil end
        end
        if vale == false and motivo and not fuera then fuera = { id = id, motivo = motivo } end
        if type(id) == "number" and not ids[id] and vale == true then
          ids[id] = true
          n = n + 1
          local ff = GL.N60.EQUIPO60_FUENTES
          local ajena = ff and (ff[id] or ff[ctx.clase .. "/" .. ctx.especializacion .. "/" .. id])
          local dos = destino == "principal" and GL.N60.DOS_MANOS60 and GL.N60.DOS_MANOS60:find(";" .. id .. ";", 1, true)   -- 10.2.4
          r[#r + 1] = { id = id, ranura = dos and "dos_manos" or destino, estado = "provisional", a01 = true, restricciones = "sin_comprobar",
            fuente = ajena and "Provisional · " .. ajena or "Provisional · A01",
            detalle = ajena == "Laboratorio WoWSims Forever" and "Pieza que supera a los candidatos de la lista en el simulador WoWSims Forever, medida con dos equipos de partida: sin certificar en el juego, sin comparar con tu equipo y sin acceso comprobado. No es BiS."
              or ajena and "Candidato del equipo publicado por WoWSims Forever para antes de banda: sin certificar, sin comparar con tu equipo y sin acceso comprobado. No es BiS."
              or "Candidato general A01 R10 para antes de banda: sin certificar, sin comparar con tu equipo y sin acceso comprobado. No es BiS.",
            sustituye = fuera }
          fuera = nil
        end
      end
    end
  end
  return r
end

-- 10.2.4: candidatos de Banda y JcJ por especialización y bando (Nivel60/DatosPlan60.lua). El motor solo traía conjuntos y algún
-- botín, así que faltaban capa, joyas, armas… En Banda completan lo que da el motor; en JcJ van delante, porque el motor propone por
-- clase y estos son del conjunto de la especialización. Provisionales: nada de esto certifica un BiS. Sin consultas.
local TIPO_LETRA = { d = "dos_manos", u = "una_mano", m = "mano_principal", w = "mano_secundaria", e = "escudo", s = "sostener", r = "reliquia" }
local planLeido = {}
local function CandidatosPlan(ctx)
  local datos = GL.N60 and GL.N60.PLAN60
  local modo = ctx and (ctx.modalidad == "pvp" and "pvp" or ctx.modalidad == "pve" and (ctx.fase == "bis" and "pve" or "pre"))
  local t = modo and type(datos) == "table" and datos[ctx.clase or ""]
  t = t and t[ctx.especializacion or ""]
  t = t and t[modo]
  if type(t) == "table" then t = t[ctx.faccion or ""] end
  if type(t) ~= "string" then return nil end
  if planLeido.texto == t and planLeido.modo == modo then return planLeido.lista end
  local r, aplica = {}, R.RanurasClase(ctx.clase)
  for k, ids in t:gmatch("(%w+)=([^;]*)") do
    for letra, id, jcj in ids:gmatch("(%l?)(%d+)(j?)") do
      local ranura = TIPO_LETRA[letra] or k
      local vista = GRUPO_PLAN[ranura] and GRUPO_PLAN[ranura][1] or ranura
      if aplica[vista] then
        r[#r + 1] = { id = tonumber(id), ranura = ranura, estado = "provisional", guia = true, recompensaJcJ = jcj == "j" or nil, restricciones = "sin_comprobar",
          fuente = "Provisional · DatosPlan60", detalle = modo .. "/" .. k }   -- trazabilidad interna; en pantalla sale S.PorQue
      end
    end
  end
  planLeido.texto, planLeido.modo, planLeido.lista = t, modo, r
  return r
end
R.CandidatosPlan = CandidatosPlan
-- Pre-banda: solo donde DatosEquipo60 no llega. Una ranura vacía, o la pareja de un anillo o un abalorio, toma lo primero de
-- EQUIPO60_ALTERNATIVAS (ya medido y con acceso conocido) y, si tampoco hay, de PLAN60. Lo que ya se recomendaba no se mueve.
function R.HuecosPrebanda(ctx, elementos)
  local r, N = {}, GL.N60
  if not (ctx and ctx.modalidad == "pve" and ctx.fase == "prebanda" and N) then return r end
  local hay, ids = {}, {}
  for _, e in ipairs(elementos) do
    local k = GRUPO_PLAN[e.ranura] and GRUPO_PLAN[e.ranura][1] or e.ranura
    hay[k] = (hay[k] or 0) + 1
    if e.ranura == "dos_manos" then hay.secundaria = 2 end     -- con un arma de dos manos esa ranura no aplica
    if e.id then ids[e.id] = true end
  end
  local t = type(N.EQUIPO60_ALTERNATIVAS) == "table" and N.EQUIPO60_ALTERNATIVAS[ctx.clase or ""]
  t = t and t[ctx.especializacion or ""]
  local rutas, p = N.MotoresEquipo and N.MotoresEquipo.RutasEquipo60, S.PersonajeRutas and S.PersonajeRutas(ctx)
  for _, k in ipairs(ORDEN_PLAN) do
    local tope = (k == "anillo" or k == "abalorio") and 2 or 1
    if R.RanurasClase(ctx.clase)[k] and (hay[k] or 0) < tope then
      local lista = type(t) == "string" and (";" .. t .. ";"):match(";" .. (k == "reliquia" and "distancia" or k) .. "=([^;]*);") or ""
      for id, d in lista:gmatch("(%d+)(d?)") do
        id = tonumber(id)
        local v = rutas and not ids[id] and (hay[k] or 0) < tope and rutas.Resolver(id, p)
        if v and v.estado ~= "bloqueada" then
          ids[id] = true; hay[k] = (hay[k] or 0) + 1
          r[#r + 1] = { id = id, ranura = d == "d" and "dos_manos" or k, estado = "provisional", a01 = true, restricciones = "sin_comprobar", fuente = "Provisional · EQUIPO60_ALTERNATIVAS", detalle = "pre/" .. k }
        end
      end
    end
  end
  for _, e in ipairs(CandidatosPlan(ctx) or {}) do
    local k = GRUPO_PLAN[e.ranura] and GRUPO_PLAN[e.ranura][1] or e.ranura
    if not hay[k] and not ids[e.id] then e.a01, e.guia = true, nil; r[#r + 1] = e end
  end
  return r
end
-- 10.2.4: cada pestaña, lo suyo. En JcJ, solo lo que se consigue jugando JcJ (honor, rango y reputación de campos de batalla:
-- DatosJcJ.lua); en JcE (Pre-banda y Banda), nada de eso. Una ranura para la que no quede ninguna pieza se queda sin objetivo.
function R.SoloSuyo(ctx, lista)
  local J = GL.JcJ103
  if not (J and ctx and lista) then return lista end
  local r, pvp = {}, ctx.modalidad == "pvp"
  for _, e in ipairs(lista) do if (type(e.id) == "number" and J.Precio(e.id) ~= nil) == pvp then r[#r + 1] = e end end
  return r
end
-- Lista completa de Banda o JcJ: { elementos hasta R.MAX_OPCIONES por ranura }, { [ranura de la vista] = { ids que no caben } }.
-- Devuelve nil si para ese contexto no hay datos: se queda lo que diera el motor.
function R.Completar(ctx, elementos, plan60)
  plan60 = plan60 or CandidatosPlan(ctx)
  if not plan60 then return nil end
  plan60, elementos = R.SoloSuyo(ctx, plan60), R.SoloSuyo(ctx, elementos)
  local por, vistos, r, sobran = {}, {}, {}, {}
  local function pon(lista)
    for _, e in ipairs(lista or {}) do
      local k = GRUPO_PLAN[e.ranura] and GRUPO_PLAN[e.ranura][1] or e.ranura
      local idk = e.id or e.nombre
      if not (idk and vistos[idk]) then
        if idk then vistos[idk] = true end
        if (por[k] or 0) < R.MAX_OPCIONES then por[k] = (por[k] or 0) + 1; r[#r + 1] = e
        elseif type(e.id) == "number" then sobran[k] = sobran[k] or {}; table.insert(sobran[k], e.id) end
      end
    end
  end
  if ctx.modalidad == "pvp" then pon(plan60); pon(elementos) else pon(elementos); pon(plan60) end
  return r, sobran
end

-- Estado de una ranura sin fila de objeto (solo tablas ya calculadas: cero consultas)
--   cargando   · el motor no pudo leer algún objeto de esa ranura (caché del cliente) o el comparador espera datos
--   sinmejora  · Equipo actual · Pre-banda: hay candidatos, pero el comparador no encontró mejora sobre lo que llevas
--   sinobjetivo· el catálogo no tiene recomendaciones para esa ranura
local function EstadoVacia(k, ctx, res, planificando)
  for clave in pairs(res.faltanRanuras or {}) do
    local g = GRUPO_PLAN[clave]
    if (g and g[1] or clave) == k then return "cargando" end
  end
  if planificando and k == "secundaria" then
    -- Se muestra una condición, sin dar por elegida ninguna de las alternativas.
    local una, dos
    for _, e in ipairs(S._pintados or res.elementos or {}) do
      if e.ranura == "dos_manos" then dos = true end
      if e.ranura == "una_mano" or e.ranura == "mano_principal" then una = true end
    end
    if dos then return una and "sinpareja" or "dosmanos" end
  end
  if not planificando and ctx.modalidad == "pve" and ctx.fase == "prebanda" then
    local cmp = GL.N60 and GL.N60.Comparador
    local s = cmp and cmp.UltimoResumen and cmp.UltimoResumen()
    local pf = type(s) == "table" and s.porFamilia
    local fam = k
    if k == "reliquia" then fam = "distancia" end
    local st = type(pf) == "table" and pf[fam]
    if st == "cargando" or st == "parcial" or st == "sinmejora" then return st end
  end
  return "sinobjetivo"
end
local TEXTO_VACIA = { sinpareja = "Sin pareja acreditada para una mano", parcial = "Comparación parcial", dosmanos = "Vacía con un arma de dos manos", cargando = "Cargando datos…", sinmejora = "Sin mejora encontrada", sinobjetivo = "Sin objetivo disponible",
  filtrada = "Sin objetivos con los filtros activos" }
for k, v in pairs(TEXTO_VACIA) do TEXTO_VACIA_T[k] = v end
local AYUDA_VACIA = {
  sinpareja = "Con dos manos queda vacía. Con una mano, faltan datos para recomendar la secundaria.",
  parcial = "Faltan datos para comparar todas las opciones.",
  dosmanos = "Si eliges el arma de dos manos, deja esta ranura vacía. La guía aún no acredita una pareja para este perfil.",
  cargando = "Faltan datos de objetos en la caché del cliente; la ranura se completa sola al llegar.",
  sinmejora = "Hay candidatos para esta ranura, pero el comparador no encontró ninguno mejor que lo que llevas.",
  sinobjetivo = "El catálogo aún no tiene objetivos de nivel 60 para esta ranura en esta modalidad. No indica lo que llevas puesto.",
  filtrada = "Los filtros activos ocultan los objetivos de esta ranura.",
}
for k, v in pairs(AYUDA_VACIA) do AYUDA_VACIA_T[k] = v end

-- rc3 (RC2-REAL-006): desplegable directo de ranuras. Además de las ranuras de la vista, los tipos de arma y de mano
-- secundaria que ya usa el catálogo (claves de GRUPO_PLAN), solo si la lista calculada trae alguno. Sin consultas.
local SUBTIPOS = { una_mano = true, dos_manos = true, escudo = true, sostener = true }
local ORDEN_MENU = { "cabeza", "cuello", "hombros", "espalda", "pecho", "munecas", "manos", "cintura", "piernas", "pies",
  "anillo", "abalorio", "principal", "secundaria", "una_mano", "dos_manos", "escudo", "sostener", "distancia", "reliquia" }
local ETIQUETA_MENU = { anillo = "Anillos", abalorio = "Abalorios", una_mano = "Armas de una mano", dos_manos = "Armas de dos manos",
  escudo = "Escudos", sostener = "Objetos de sostener", distancia = "Armas a distancia", reliquia = "Reliquias" }
R.SUBTIPOS_RANURA = SUBTIPOS
local function EtiquetaMenu(k) return L(ETIQUETA_MENU[k] or ETIQUETA_PLAN[k] or NOMBRES_RANURA[k] or k) end
R.EtiquetaMenuRanura = EtiquetaMenu
function R.OpcionesMenuRanura(clase, elementos)
  local aplica, hay, r = R.RanurasClase(clase), {}, {}
  for _, e in ipairs(elementos or {}) do if type(e) == "table" and SUBTIPOS[e.ranura] then hay[e.ranura] = true end end
  for _, k in ipairs(ORDEN_MENU) do
    if SUBTIPOS[k] then
      if hay[k] and aplica[GRUPO_PLAN[k][1]] then r[#r + 1] = k end
    elseif aplica[k] then r[#r + 1] = k end
  end
  return r
end
local function CoincideRanura(ranura, fr)
  if SUBTIPOS[fr] then return ranura == fr end
  return ClaveVista(ranura) == fr
end
local function VistaCoincide(v, fr)
  if v.e then return CoincideRanura(v.e.ranura, fr) end
  return not SUBTIPOS[fr] and ClaveVista(v.ranura) == fr
end

local function FiltrosGuia(e)
  local fr = R.FiltroRanura()
  if fr then
    if not CoincideRanura(e.ranura, fr) then return false end
  end
  if R.SoloPendientes() and GL.QoL and type(e.id) == "number" then
    local st = GL.QoL.EstadoObtencion(e.id)
    if st == "equipado" or st == "bolsas" or st == "banco" then return false end
  end
  return true
end
local function AplicarFiltrosPlan(elementos, ctx)
  if next(filtrosPlan) == nil and not R.FiltroRanura() and not R.SoloPendientes() then return elementos, nil end
  local claves = {}
  for k in pairs(filtrosPlan) do claves[#claves + 1] = k end
  table.sort(claves)
  local r, filtradas = {}, {}
  for _, e in ipairs(elementos) do
    local okG, siG = pcall(FiltrosGuia, e)
    local seguir = not (okG and siG == false)
    for _, k in ipairs(claves) do
      if not seguir then break end
      local ok, si = pcall(filtrosPlan[k], e, ctx)
      if ok and si == false then seguir = false; break end
    end
    if seguir then r[#r + 1] = e else
      local g = GRUPO_PLAN[e.ranura]
      filtradas[g and g[1] or e.ranura] = true
    end
  end
  return r, filtradas
end

local function Titulo(m, f, res, planificando)
  local verificado = res and res.proveedor and res.proveedor.verificado == true and res.estado == "ok"
  if planificando then
    local fase
    if m == "pvp" then fase = L"JcJ"
    elseif f == "bis" then fase = L"JcE" .. " · " .. (verificado and L"BiS" or L"Banda")
    else fase = L"JcE" .. " · " .. L(ETIQUETA_FASE[f] or f) end
    return L"Objetivos de nivel 60" .. GRIS .. " · " .. fase .. (verificado and "" or (" " .. L"(provisional)")) .. "|r"
  end
  if m == "pvp" then return L"Equipo recomendado JcJ" .. (verificado and "" or (GRIS .. " · " .. L"provisional" .. "|r")) end
  local fase
  if f == "bis" then fase = verificado and L"BiS" or L"Objetivos de banda (provisionales)"
  else fase = L(ETIQUETA_FASE[f] or f) .. (verificado and "" or (" " .. L"(provisional)")) end
  return L"Equipo recomendado JcE" .. GRIS .. " · " .. fase .. "|r"
end

-- Alpha 20 (A191-001/009): por qué se muestra el respaldo y no el motor preferido
local MOTIVOS = {
  build = "la versión del cliente aún no está acreditada para el motor nuevo",
  evidencia_insuficiente = "faltan datos de objetos del cliente (se completan al pasar por ellos o al recargar)",
  personaje = "el personaje no cumple las condiciones del motor nuevo",
  especializacion = "el motor nuevo no tiene datos de esta especialización",
  idioma_cliente = "el idioma del cliente no está soportado por el motor nuevo",
  error_motor = "el motor nuevo no pudo calcular la lista",
}
-- Alpha 20 (A191-004): la fuente larga va en la ayuda de la fila; en la fila, una abreviatura fija
local function FuenteCorta(fuente)
  if type(fuente) ~= "string" then return nil end
  local t = L(fuente)
  local resto = t:match("^Provisional%s*·%s*(.+)$")
  if resto then return L"Prov." .. " " .. resto end
  return t
end

local function TextoEstado(res, ctx)
  local m, f = ctx.modalidad, ctx.fase
  if ctx.planificacion then
    if res.estado == "pendiente" then
      local porque = MOTIVOS[res.motivo or ""] and L(MOTIVOS[res.motivo]) or nil
      if m == "pvp" then return L"Objetivos JcJ de nivel 60 aún no disponibles" .. (porque and (": " .. porque) or "") .. ". " .. L"No se muestra equipo JcE en su lugar." end
      return L"Objetivos de nivel 60 aún no disponibles para esta especialización" .. (porque and (": " .. porque) or "") .. "."
    end
    if res.estado == "vacio" then return L"Sin objetivos de nivel 60 para esta especialización en esta modalidad." end
  end
  if res.estado == "especializacion" then return L"Elige tu especialización para ver el equipo recomendado." end
  if res.estado == "pendiente" then
    if m == "pvp" then return L"Recomendaciones JcJ en preparación: aún no hay datos verificados para Forever. No se muestra equipo JcE en su lugar." end
    if f == "bis" then return L"Objetivos de banda en preparación: aún no hay datos verificados para Forever." end
    return L"Recomendaciones pre-banda en preparación: aún no hay datos verificados para Forever."
  end
  if res.estado == "sindatos" then return L"Sin datos de equipo para tu clase y especialización en esta modalidad." end
  if res.estado == "error" then return L"No se pudieron leer las recomendaciones de equipo." end
  if res.estado == "vacio" then return L"Nada que recomendar: lo que llevas ya cubre esta lista." end
  return nil
end

local function OcultarTodo()
  if not ui then return end
  ui.titulo:Hide(); ui.linea:Hide(); ui.clase:Hide(); ui.cambiar:Hide(); ui.nota:Hide(); ui.resto:Hide()
  if ui.ver then ui.ver:Hide() end
  if ui.cambiarPlan then ui.cambiarPlan:Hide() end
  if ui.vacias then ui.vacias:Hide() end
  if ui.filtroRanura then ui.filtroRanura:Hide() end
  if ui.pendientes then ui.pendientes:Hide() end
  if ui.aviso then ui.aviso:Hide() end
  S.CerrarMenuRanura()
  ui.plan:Ocultar(); ui.modalidad:Ocultar(); ui.fase:Ocultar()
  for _, f in ipairs(ui.filas) do f:Hide() end
end
S.Ocultar = OcultarTodo

-- rc3 (RC2-REAL-006): el desplegable. Hecho con los botones de la guía (GL.CrearBoton «pestana», con la opción activa
-- marcada) dentro de un marco con GL.Caja, hijo de la ventana de la guía: no es una ventana aparte ni tiene atajos.
-- Una o dos columnas según el número de opciones; se abre hacia abajo o hacia arriba según el sitio y nunca sale
-- de la pantalla (SetClampedToScreen). Elegir una opción la aplica sobre la lista ya calculada y lo cierra.
function S.CerrarMenuRanura() if ui and ui.menu then ui.menu:Hide() end end
function S.AbrirMenuRanura()
  if not (ui and ui.filtroRanura) then return end
  local op = ui.opcionesMenu or R.OpcionesMenuRanura(Clase())
  local m = ui.menu
  if not m then
    m = CreateFrame("Frame", nil, GL.frame or ui.panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    pcall(m.SetFrameStrata, m, "DIALOG")
    pcall(m.SetClampedToScreen, m, true)
    m:EnableMouse(true)
    if GL.CajaRC3 then GL.CajaRC3(m, { 0.06, 0.06, 0.08, 0.97 }, { 1, 1, 1, 0.25 }) end
    m.botones = {}
    ui.menu = m
  end
  local lista = { "" }
  for _, k in ipairs(op) do lista[#lista + 1] = k end
  local cols = (#lista > 11) and 2 or 1
  local porCol = math.ceil(#lista / cols)
  local fr = R.FiltroRanura()
  local ancho = 110
  for i, k in ipairs(lista) do
    local b = m.botones[i]
    if not b then
      b = GL.CrearBoton(m, "", function(self) S.CerrarMenuRanura(); R.CambiarFiltroRanura(self.clave ~= "" and self.clave or nil) end, nil, 18, "pestana")
      b.texto:SetJustifyH("LEFT")
      m.botones[i] = b
    end
    b.clave = k
    b.texto:SetText(k == "" and L"Todas las ranuras" or EtiquetaMenu(k))
    if b.SetActivo then b:SetActivo((k == "" and fr == nil) or k == fr) end
    ancho = math.max(ancho, math.ceil(AnchoTexto(b.texto)) + 20)
  end
  for i, b in ipairs(m.botones) do
    if i <= #lista then
      local c, f = math.floor((i - 1) / porCol), (i - 1) % porCol
      b:ClearAllPoints()
      b:SetWidth(ancho)
      b:SetPoint("TOPLEFT", m, "TOPLEFT", 4 + c * (ancho + 2), -4 - f * 20)
      b:Show()
    else b:Hide() end
  end
  m:SetWidth(8 + cols * ancho + (cols - 1) * 2)
  m:SetHeight(8 + porCol * 20 - 2)
  m:ClearAllPoints()
  local arriba = false
  pcall(function()
    local b = ui.filtroRanura
    arriba = (b:GetBottom() * b:GetEffectiveScale()) < (m:GetHeight() * m:GetEffectiveScale() + 8)
  end)
  if arriba then m:SetPoint("BOTTOMLEFT", ui.filtroRanura, "TOPLEFT", 0, 2) else m:SetPoint("TOPLEFT", ui.filtroRanura, "BOTTOMLEFT", 0, -2) end
  m.lado = arriba and "arriba" or "abajo"
  m:Show()
  return m
end
S._ui = function() return ui end   -- solo para las pruebas automáticas (geometría)

-- Pinta el bloque desde y (px desde arriba del panel) y devuelve el alto que ocupa (0 si no sale).
local esperando = {}   -- ids de las filas pintadas cuyo nombre aún no estaba en caché

local function Cabecera(panel, y, texto, planificando)
  local y0 = y
  ui.titulo:SetText(texto)
  ui.titulo:ClearAllPoints()
  ui.titulo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  ui.titulo:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  y = y + Envolver(ui.titulo, tonumber(panel:GetWidth()))
  ui.titulo:Show()
  ui.linea:ClearAllPoints()
  ui.linea:SetPoint("TOPLEFT", ui.titulo, "BOTTOMLEFT", 0, -3)
  ui.linea:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  ui.linea:Show()
  -- conmutador Equipo actual | Planificar nivel 60, siempre en su propia fila bajo el título
  ui.plan:Textos({ actual = "Equipo actual", plan = "Planificar nivel 60" })
  ui.plan:Colocar("TOPLEFT", panel, "TOPLEFT", 0, -(y + 20))
  ui.plan:Marcar(planificando and "plan" or "actual")
  return (y - y0) + 20 + 22
end

local planReintento = false   -- planificación pendiente por caché fría: un repintado diferido cuando llegan objetos

-- 10.1.1 (RC3-REAL-004): cada frase informativa de la nota en su propia línea (antes, todas seguidas y cortadas a 3 líneas)
local function UnirNota(a, b)
  if a and a ~= "" and b and b ~= "" then return a .. "\n" .. b end
  return (a ~= "" and a) or b
end

function S.Pintar(panel, y)
  if not Visible() then OcultarTodo(); return 0 end
  if not ui or ui.panel ~= panel then Crear(panel) end
  local planificando = R.PlanActivo()
  planReintento = false
  -- Por debajo de nivel 60 y sin planificar: solo título y conmutador. Ninguna consulta de objetos.
  if not planificando and not NivelMaximo() then
    OcultarTodo()
    local h = Cabecera(panel, y, L"Objetivos de nivel 60" .. GRIS .. " · " .. L"sin consultar" .. "|r", false)
    esperando = {}
    return h + 4
  end
  local ancho = tonumber(panel:GetWidth()) or 0
  local m, f = R.Modalidad(), R.Fase()
  local res, ctx = R.Resultado()
  -- 1) título de sección (cambia con la modalidad), con la línea fina de las demás secciones, y el conmutador
  local h = Cabecera(panel, y, Titulo(m, f, res, planificando), planificando)
  -- 2) selectores: JcE/JcJ a la izquierda; Pre-banda/BiS (solo JcE) a la derecha o debajo si no caben
  ui.modalidad:Textos(ETIQUETA_MODALIDAD)
  ui.fase:Textos(ETIQUETA_FASE)
  ui.modalidad:Colocar("TOPLEFT", panel, "TOPLEFT", 0, -(y + h))
  ui.modalidad:Marcar(m)
  local hFila = 20
  if m == "pve" then
    local x = ui.modalidad:Ancho() + 12
    if ancho <= 0 or x + ui.fase:Ancho() <= ancho - ui.ANCHO_RESERVA then
      ui.fase:Colocar("TOPLEFT", panel, "TOPLEFT", x, -(y + h))
    else
      ui.fase:Colocar("TOPLEFT", panel, "TOPLEFT", 0, -(y + h + 20))
      hFila = 40
    end
    ui.fase:Marcar(f)
  else
    ui.fase:Ocultar()
  end
  h = h + hFila + 2
  -- 3) clase y especialización, con el botón que abre la elección de especialización que ya existe
  --    En la planificación el botón pasa a la siguiente especialización de la clase (solo para esta consulta).
  local nombreEsp
  if planificando then _, nombreEsp = R.EspPlan() else _, nombreEsp = R.Especializacion() end
  local boton = planificando and ui.cambiarPlan or ui.cambiar
  ;(planificando and ui.cambiar or ui.cambiarPlan):Hide()
  boton:SetWidth(math.max(70, math.ceil(AnchoTexto(boton.texto)) + 14))
  boton:ClearAllPoints()
  boton:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -(y + h))
  boton:Show()
  ui.clase:ClearAllPoints()
  ui.clase:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h + 3))
  ui.clase:SetPoint("RIGHT", boton, "LEFT", -6, 0)
  ui.clase:SetText(NombreClase() .. GRIS .. " · |r" .. (nombreEsp or (GRIS .. L"sin especialización" .. "|r"))
    .. (planificando and (GRIS .. " · " .. L"tu nivel" .. " " .. tostring(ctx.nivel or "?") .. "|r") or ""))
  ui.clase:Show()
  h = h + 20
  local extraMenu, planMenu, sobranMenu
  -- 3b) «Mostrar ranuras sin objetivo» (preferencia guardada): en la planificación y en Equipo actual a nivel 60
  do
    ui.vacias:SetWidth(math.max(90, math.ceil(AnchoTexto(ui.vacias.texto)) + 16))
    ui.vacias:ClearAllPoints()
    ui.vacias:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h))
    if ui.vacias.SetActivo then ui.vacias:SetActivo(R.RanurasVacias()) end
    ui.vacias:Show()
    -- rc2 (Q05/Q06): filtros en la misma fila si caben; si no, en la siguiente
    -- rc3 (RC2-REAL-006): opciones del desplegable y una ranura guardada que ya no aplica vuelve a «todas»
    -- (la de un tipo de arma solo se descarta con la lista calculada: con la caché fría aún no se sabe)
    local opciones = res.estado == "ok" and res.elementos or nil
    if opciones and res.proveedor and res.proveedor.origen == "MotorEquipo60" then
      if planificando and ctx.modalidad == "pve" and ctx.fase == "prebanda" then
        extraMenu = R.ComplementoA01(ctx, opciones)
        local tmp = {}
        for _, lista in ipairs({ opciones, extraMenu }) do
          for _, e in ipairs(lista) do tmp[#tmp + 1] = e end
        end
        opciones = tmp
      elseif ctx.modalidad == "pvp" or ctx.fase == "bis" then
        planMenu, sobranMenu = R.Completar(ctx, opciones)
        opciones = planMenu or opciones
      end
    end
    ui.opcionesMenu = R.OpcionesMenuRanura(ctx.clase, opciones)
    local fr = R.FiltroRanura()
    if fr and (SUBTIPOS[fr] and res.estado == "ok" or not SUBTIPOS[fr]) and not Contiene(ui.opcionesMenu, fr) then
      local db = Caja()
      if db then db.equipoFiltroRanura = nil end
      fr = nil
    end
    if not fr and ui.menu and ui.menu:IsShown() then S.AbrirMenuRanura() end
    ui.filtroRanura.texto:SetText(L"Ranura" .. ": " .. (fr and EtiquetaMenu(fr) or L"todas") .. " " .. (GL.Icono and GL.Icono("▼") or "v"))
    ui.filtroRanura:SetWidth(math.max(80, math.ceil(AnchoTexto(ui.filtroRanura.texto)) + 16))
    if ui.filtroRanura.SetActivo then ui.filtroRanura:SetActivo(fr ~= nil) end
    ui.pendientes:SetWidth(math.max(80, math.ceil(AnchoTexto(ui.pendientes.texto)) + 16))
    if ui.pendientes.SetActivo then ui.pendientes:SetActivo(R.SoloPendientes()) end
    local wV = tonumber(ui.vacias:GetWidth()) or 0
    local wF, wP = tonumber(ui.filtroRanura:GetWidth()) or 0, tonumber(ui.pendientes:GetWidth()) or 0
    ui.filtroRanura:ClearAllPoints(); ui.pendientes:ClearAllPoints()
    if ancho <= 0 or wV + 4 + wF + 4 + wP <= ancho then
      ui.filtroRanura:SetPoint("TOPLEFT", panel, "TOPLEFT", wV + 4, -(y + h))
    else
      h = h + 20
      ui.filtroRanura:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h))
    end
    ui.pendientes:SetPoint("LEFT", ui.filtroRanura, "RIGHT", 4, 0)
    ui.filtroRanura:Show(); ui.pendientes:Show()
    h = h + 20
  end
  -- rc3 (RC2-REAL-003): una sola advertencia general arriba de la lista (no en cada fila)
  if planificando and res.estado == "ok" then
    ui.aviso:ClearAllPoints()
    ui.aviso:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h + 2))
    -- 10.1.1 (RC3-REAL-004): ancho explícito y alto medido (una o más líneas), como la nota
    if ancho > 0 then ui.aviso:SetWidth(ancho) else ui.aviso:SetPoint("RIGHT", panel, "RIGHT", 0, 0) end
    ui.aviso:SetText("|cffffd166" .. L"Objetivos provisionales: no son configuraciones BiS certificadas. Detalles al pasar el ratón." .. "|r")
    ui.aviso:Show()
    h = h + math.max(12, math.ceil(tonumber(ui.aviso:GetStringHeight()) or 12)) + 6
  else
    ui.aviso:Hide()
  end
  -- 10.2.4: los candidatos de la guía solo completan al motor propio; la lista de otro proveedor se enseña tal cual
  local completable = res.proveedor and res.proveedor.origen == "MotorEquipo60"
  -- 4) recomendaciones (del proveedor) o el motivo por el que no las hay
  local simulado = res.proveedor and res.proveedor.simulado
  local nota = TextoEstado(res, ctx)
  if not nota then
    nota = res.nota and L(res.nota) or nil
    if res.proveedor and res.proveedor.verificado == false and not nota then nota = L"Lista provisional, sin verificar en Forever." end
  end
  if res.respaldo and res.estado ~= "pendiente" then
    local porque = MOTIVOS[res.respaldo.motivo or ""] and L(MOTIVOS[res.respaldo.motivo]) or nil
    nota = UnirNota(L"Se muestran los candidatos anteriores" .. (porque and (": " .. porque) or "") .. ".", nota)
  end
  if planificando then
    local bloqueados = false
    if res.estado == "ok" and type(ctx.nivel) == "number" and ctx.nivel < R.NIVEL_OBJETIVO then bloqueados = true end   -- incluye los candidatos A01
    nota = UnirNota(L"Planificación: no cambia tu equipo actual, tu especialización ni el leveo." ..
      (bloqueados and (" " .. L"En rojo, el nivel requerido que aún no tienes: todavía no puedes equiparlo.") or ""), nota)
    if res.estado == "pendiente" and res.motivo == "evidencia_insuficiente" then planReintento = true end
  end
  -- caché a medio cargar (cualquier modo): un repintado diferido cuando el cliente entregue datos
  if res.estado == "ok" and (res.faltan or 0) > 0 then planReintento = true end
  local notaVacias = res.estado == "ok" and R.RanurasVacias()
  if simulado then nota = "|cffff6060" .. L"DATOS SIMULADOS DE PRUEBA" .. "|r" .. (nota and (" · " .. nota) or "") end
  local n = 0
  esperando = {}
  -- Alpha 20 (A191-002): todos los elementos son accesibles; con más de R.MAX_FILAS, un botón despliega el resto
  -- dentro del mismo bloque (el panel de Equipo ya se desplaza). El estado desplegado no se guarda.
  local clave = (planificando and "plan:" or "") .. m .. ":" .. tostring(f)
  local expandido = ui.expandido == clave
  -- Filas a pintar: en la planificación, por ranura de equipo (con las ranuras sin objetivo si el jugador lo quiere);
  -- en Equipo actual, la lista del proveedor tal cual (como en RC1).
  local vista = {}
  local hayVacias, estadosVacias = false, {}
  -- rc2 (PLAN60-H02): caché del cliente fría (el motor aún no pudo leer ningún objeto). Con la vista por ranuras,
  -- cada ranura de la clase sale como «Cargando datos…»: filas solo visuales, sin consultas; la lista llega sola.
  local fria = res.estado == "pendiente" and res.motivo == "evidencia_insuficiente" and (planificando or R.RanurasVacias())
  if fria then
    planReintento = true
    for _, v in ipairs(R.VistaPlan({}, ctx.clase, true)) do
      local fr = R.FiltroRanura()
      -- ranura por ranura: «Cargando datos…» donde el motor espera objetos; en la Pre-banda planificada también donde
      -- completarían los candidatos A01 (aún no se muestran); el resto, su estado normal (EstadoVacia)
      if not fr or v.ranura == (SUBTIPOS[fr] and GRUPO_PLAN[fr][1] or fr) then
        if planificando and (ctx.modalidad == "pve" and ctx.fase == "prebanda" or completable and CandidatosPlan(ctx)) then v.cargando = true end
        vista[#vista + 1] = v
      end
    end
  end
  S._pintados, S._sobran = nil, nil
  if res.estado == "ok" and completable and not (ctx.modalidad == "pve" and ctx.fase == "prebanda") and CandidatosPlan(ctx) then
    local elementos, filtradas = AplicarFiltrosPlan(res.elementos, ctx)
    local todos, quitadas = AplicarFiltrosPlan(CandidatosPlan(ctx), ctx)
    for k in pairs(quitadas or {}) do filtradas = filtradas or {}; filtradas[k] = true end
    if planMenu and elementos == res.elementos and todos == CandidatosPlan(ctx) then
      todos, S._sobran = planMenu, sobranMenu
    else
      todos, S._sobran = R.Completar(ctx, elementos, todos)
    end
    S._pintados = todos
    vista = R.VistaPlan(todos, ctx.clase, R.RanurasVacias(), filtradas)
  elseif res.estado == "ok" then
    if planificando and completable then
      local elementos, filtradas = AplicarFiltrosPlan(res.elementos, ctx)
      local extra = AplicarFiltrosPlan(elementos == res.elementos and extraMenu or R.ComplementoA01(ctx, elementos), ctx)
      local todos = {}
      for _, e in ipairs(elementos) do todos[#todos + 1] = e end
      for _, e in ipairs(extra) do todos[#todos + 1] = e end
      if completable then for _, e in ipairs((AplicarFiltrosPlan(R.HuecosPrebanda(ctx, todos), ctx))) do todos[#todos + 1] = e end end
      S._pintados = todos
      vista = R.VistaPlan(todos, ctx.clase, R.RanurasVacias(), filtradas)
    elseif planificando or R.RanurasVacias() then
      -- Equipo actual (nivel 60) con «Mostrar ranuras sin objetivo»: misma lista del proveedor, ordenada por ranura
      local elementos, filtradas = AplicarFiltrosPlan(res.elementos, ctx)
      vista = R.VistaPlan(elementos, ctx.clase, R.RanurasVacias(), filtradas)
    else
      for _, e in ipairs((AplicarFiltrosPlan(res.elementos, ctx))) do vista[#vista + 1] = { ranura = e.ranura, e = e } end
    end
  end
  if res.estado == "ok" then
    -- rc2 (Q05): con una ranura elegida, solo esa (sin las filas vacías de las demás)
    local fr = R.FiltroRanura()
    if fr then
      local solo = {}
      for _, v in ipairs(vista) do if VistaCoincide(v, fr) then solo[#solo + 1] = v end end
      vista = solo
    end
  end
  if res.estado == "ok" or fria then
    n = expandido and #vista or math.min(#vista, R.MAX_FILAS)
    for i = 1, n do
      local v = vista[i]
      local e = v.e
      local fila = Fila(i)
      fila.e, fila.simulado, fila.vacia, fila.propio = e, simulado, nil, completable or nil
      fila.alternativa = v.alt and (v.alternativas and "doble" or "simple") or nil
      fila.planRC3, fila.l1, fila.l2, fila.ilvl, fila.tex, fila.respaldo = planificando or nil, nil, nil, nil, nil, nil
      fila.ranura:SetWidth((planificando or R.RanurasVacias()) and 112 or 96)
      if v.vacia then
        -- fila solo visual: ni objeto, ni consulta; distinta de una ranura vacía en el personaje
        local st = (v.cargando and "cargando") or (v.filtrada and "filtrada") or EstadoVacia(v.ranura, ctx, res, planificando)
        estadosVacias[st] = true
        hayVacias = true
        local etiqueta = EtiquetaRanura(v)
        fila.vacia = { etiqueta = etiqueta, filtrada = v.filtrada, estado = st, ranura = v.ranura }
        fila.ranura:SetText(VACIA .. etiqueta .. "|r")
        fila.nombre:SetText(VACIA .. "— " .. L(TEXTO_VACIA[st]) .. "|r")
        fila.info:Hide()
        fila:Show()
      else
      local porRanura = planificando or R.RanurasVacias()
      fila.ranura:SetWidth(porRanura and 112 or 96)
      fila.ranura:SetText(GRIS .. (porRanura and EtiquetaRanura(v) or L(NOMBRES_RANURA[e.ranura] or tostring(e.ranura or ""))) .. "|r")
      local corta = e.guia and EtiquetaObjetivo(e, ctx) or FuenteCorta(e.fuente)
      local extra = corta and (GRIS .. " · " .. corta .. "|r") or ""
      if e.restricciones == "sin_comprobar" then extra = extra .. GRIS .. " · " .. L"sin comprobar" .. "|r" end
      if e.equipableAhora == false and type(e.nivelRequerido) == "number" then
        extra = "|cffff7070 · " .. L"niv." .. " " .. e.nivelRequerido .. "|r" .. extra
      end
      if v.tipo then extra = GRIS .. " · " .. L(v.tipo) .. "|r" .. extra end
      local nombreFila, cacheado, nivelMin, enlaceFila, respaldo = NombreObjeto(e)
      fila.enlace, fila.respaldo, fila.sinNombre = enlaceFila, respaldo, S._sinNombre
      local marcaIngles = respaldo == "en" and (GRIS .. L"nombre en inglés" .. "|r")
        or S._sinNombre and (GRIS .. L(MARCA_OBJETO[S._sinNombre]) .. "|r") or nil
      -- rc2 (Q04): ya lo llevas, en bolsas o en el banco (lo guardado por la guía; sin consultas)
      local tengo = GL.QoL and type(e.id) == "number" and GL.QoL.EtiquetaObtencion(e.id)
      if tengo then extra = extra .. GRIS .. " · |r" .. tengo end
      -- candidatos A01 (sin lectura del motor): el nivel requerido sale de la misma consulta del nombre
      if planificando and e.a01 and nivelMin and ctx.nivel and nivelMin > ctx.nivel then
        extra = "|cffff7070 · " .. L"niv." .. " " .. nivelMin .. "|r" .. extra
      end
      if type(e.id) == "number" then
        if not cacheado then esperando[e.id] = true; PedirObjeto(e.id)
        elseif planificando and not S._textura then esperando[e.id] = "icono"; PedirObjeto(e.id) end
      end
      if planificando then
        -- rc3 (RC2-REAL-003): nombre con su calidad; detrás o debajo, el tipo de objetivo (con color propio), el tipo de
        -- arma, el nivel requerido, si está sin comprobar y si ya lo tienes. Lo largo va en el tooltip.
        fila.ilvl = S._ilvl
        fila.tex = S._textura or ICONO_DESCONOCIDO   -- 10.1.1 (RC3-REAL-002)
        local partes = { EtiquetaObjetivo(e, ctx) }
        if v.tipo then partes[#partes + 1] = GRIS .. L(v.tipo) .. "|r" end
        -- nivel requerido: solo el que aún no tienes, en rojo (el que ya cumples lo da el tooltip del cliente)
        local nr
        if e.equipableAhora == false and type(e.nivelRequerido) == "number" then nr = e.nivelRequerido
        elseif (e.a01 or e.guia) and nivelMin and ctx.nivel and nivelMin > ctx.nivel then nr = nivelMin end
        if nr then partes[#partes + 1] = "|cffff7070" .. L"niv." .. " " .. nr .. "|r" end
        if e.restricciones == "sin_comprobar" then partes[#partes + 1] = GRIS .. L"sin comprobar" .. "|r" end
        if tengo then partes[#partes + 1] = tengo end
        if marcaIngles then partes[#partes + 1] = marcaIngles end
        fila.l1, fila.l2 = nombreFila, table.concat(partes, GRIS .. " · |r")
        fila.nombre:SetText(fila.l1 .. GRIS .. "  ·  |r" .. fila.l2)
      else
        fila.nombre:SetText(nombreFila .. extra .. (marcaIngles and (GRIS .. " · |r" .. marcaIngles) or ""))
      end
      fila:Show()
      end
    end
    -- 10.1.0: la columna de ranura se ensancha lo justo para que su texto no se salga ni se corte
    -- («Mano secundaria (opc. 2)»); el nombre ocupa el resto en una línea y el tooltip da el detalle completo.
    local base = ((planificando or R.RanurasVacias()) and 112 or 96)
    local col = base
    for i = 1, n do col = math.max(col, math.ceil(AnchoTexto(ui.filas[i].ranura)) + 6) end
    col = math.min(col, R.MAX_COL_RANURA)
    if col ~= base then for i = 1, n do ui.filas[i].ranura:SetWidth(col) end end
    -- rc3 (RC2-REAL-003): colocación. En la planificación, filas algo más altas; si el nombre y su información no caben
    -- en el ancho, la información baja a una segunda línea (sin cortar el nombre). Fuera de ella, como en RC2.
    local libre = (ancho > 0) and (ancho - col - 4) or 0
    for i = 1, n do
      local fila = ui.filas[i]
      local alto = ALTO_FILA
      fila.ranura:ClearAllPoints()
      fila.nombre:ClearAllPoints()
      fila.icono:ClearAllPoints()
      local tex = planificando and rawget(fila, "tex") or nil
      if tex then fila.icono:SetTexture(tex); fila.icono:Show() else fila.icono:Hide() end
      if planificando then
        alto = ALTO_PLAN
        local l1, l2 = rawget(fila, "l1"), rawget(fila, "l2")
        local libreFila = tex and (libre - LADO_ICONO - 4) or libre
        if l1 and libreFila > 0 and AnchoTexto(fila.nombre) > libreFila then
          fila.nombre:SetText(l1)
          fila.info:SetText(l2)
          fila.info:Show()
          alto = ALTO_PLAN_DOS + Envolver(fila.nombre, libreFila) + Envolver(fila.info, libreFila)
        else
          alto = alto + Envolver(fila.nombre, libreFila)
          fila.info:Hide()
        end
        fila.ranura:SetPoint("TOPLEFT", fila, "TOPLEFT", 0, -3)
        if tex then
          fila.icono:SetPoint("TOPLEFT", fila.ranura, "TOPRIGHT", 4, 2)
          fila.nombre:SetPoint("TOPLEFT", fila.icono, "TOPRIGHT", 4, -2)
        else
          fila.nombre:SetPoint("TOPLEFT", fila.ranura, "TOPRIGHT", 4, 0)
        end
      else
        fila.info:Hide()
        alto = alto + Envolver(fila.nombre, libre)
        fila.ranura:SetPoint("LEFT", fila, "LEFT", 0, 0)
        fila.nombre:SetPoint("LEFT", fila.ranura, "RIGHT", 4, 0)
      end
      fila.nombre:SetPoint("RIGHT", fila, "RIGHT", 0, 0)
      fila:SetHeight(alto)
      fila:ClearAllPoints()
      fila:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h))
      fila:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -(y + h))
      h = h + alto
    end
  end
  for i = n + 1, #ui.filas do ui.filas[i]:Hide() end
  local total = res.total or #res.elementos
  local ocultos = (res.estado == "ok" or fria) and (#vista - n) or 0
  if res.estado == "ok" and (ocultos > 0 or (expandido and #vista > R.MAX_FILAS)) then
    if not ui.ver then
      ui.ver = GL.CrearBoton(panel, "", function()
        ui.expandido = (ui.expandido ~= ui.verClave) and ui.verClave or nil
        Repintar()
      end, nil, 16)
      ui.ver.texto:SetJustifyH("CENTER")
    end
    ui.verClave = clave
    ui.ver.texto:SetText(expandido and L"Ver menos" or (ocultos == 1 and L"Ver el restante" or (L"Ver los " .. ocultos .. L" restantes")))
    ui.ver:SetWidth(math.max(90, math.ceil(AnchoTexto(ui.ver.texto)) + 16))
    ui.ver:ClearAllPoints()
    ui.ver:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h + 1))
    ui.ver:Show()
    h = h + 19
  elseif ui.ver then
    ui.ver:Hide()
  end
  -- elementos que el proveedor contó pero no entregó (total mayor que la lista): solo se informa
  if res.estado == "ok" and total > #res.elementos then
    ui.resto:ClearAllPoints()
    ui.resto:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h))
    ui.resto:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
    ui.resto:SetText(GRIS .. L"y " .. (total - #res.elementos) .. L" más sin detalle" .. "|r")
    ui.resto:Show()
    h = h + 14
  else
    ui.resto:Hide()
  end
  if notaVacias and hayVacias then
    if estadosVacias.sinobjetivo then
      nota = UnirNota(nota, L"«Sin objetivo disponible»: el catálogo aún no recomienda nada para esa ranura; no se refiere a lo que llevas puesto.")
    end
    if estadosVacias.sinmejora then
      nota = UnirNota(nota, L"«Sin mejora encontrada»: hay candidatos, pero ninguno mejora lo que llevas según el comparador.")
    end
  end
  -- rc2 (Q05/Q06): qué filtros están activos y si dejan la lista vacía
  if res.estado == "ok" and (R.FiltroRanura() or R.SoloPendientes()) then
    local t = (#vista == 0) and L"Sin objetivos con los filtros activos." or L"Filtros activos: la lista no muestra todo."
    nota = UnirNota(t, nota)
  end
  if fria then
    nota = UnirNota(L"Cargando datos de objetos del cliente: las ranuras se completan solas al llegar.", nota)
  end
  if nota and nota ~= "" then
    ui.nota:ClearAllPoints()
    ui.nota:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(y + h + 1))
    -- ancho explícito: así el alto que se mide ya es el del ancho nuevo al cambiar el tamaño de la ventana
    if ancho > 0 then ui.nota:SetWidth(ancho) else ui.nota:SetPoint("RIGHT", panel, "RIGHT", 0, 0) end
    ui.nota:SetText(GRIS .. nota .. "|r")
    ui.nota:Show()
    local hn = math.ceil(tonumber(ui.nota:GetStringHeight()) or 12)
    h = h + math.max(12, hn) + 3
  else
    ui.nota:Hide()
  end
  S.ProgramarRepaso((clave or "") .. ":" .. tostring(ctx.especializacion) .. ":" .. tostring(R.FiltroRanura()) .. ":" .. tostring(R.SoloPendientes()))   -- 10.2.4: solo si quedan filas sin nombre
  return h + 6
end

-- 10.2.4: lo mismo que pinta S.Pintar, sin dibujarlo: la vista nueva (VistaEquipo103, pestaña «Nivel 60») lo enseña con las
-- piezas comunes. Mismos filtros, mismas listas y mismos avisos; devuelve { ctx, res, vista, fria, avisos, total, tengo }.
--   vista[i] = { ranura, etiqueta, corta, vacia = true, texto, ayuda } o { ranura, etiqueta, corta, e, nombre, enlace, icono, obj, tengo, nivel }
--   obj: Tier, Banda, Pre-banda o JcJ, con su color.
function S.Modelo103()
  if not Visible() then return nil end
  local planificando = R.PlanActivo()
  local res, ctx = R.Resultado()
  local completable = res.proveedor and res.proveedor.origen == "MotorEquipo60"
  local prebanda = ctx.modalidad == "pve" and ctx.fase == "prebanda"
  local r = { ctx = ctx, res = res, planificando = planificando, avisos = {}, vista = {}, total = 0, tengo = 0 }
  local vista, simulado = {}, res.proveedor and res.proveedor.simulado
  planReintento, esperando = false, {}
  S._pintados, S._sobran = nil, nil
  local fria = res.estado == "pendiente" and res.motivo == "evidencia_insuficiente" and (planificando or R.RanurasVacias())
  local opciones = res.estado == "ok" and res.elementos or nil
  if fria then
    planReintento = true
    for _, v in ipairs(R.VistaPlan({}, ctx.clase, true)) do
      v.cargando = planificando and (prebanda or completable and CandidatosPlan(ctx)) and true or nil
      vista[#vista + 1] = v
    end
  elseif res.estado == "ok" then
    local todos = res.elementos
    if completable and not prebanda and CandidatosPlan(ctx) then
      todos, S._sobran = R.Completar(ctx, res.elementos)
    elseif planificando and completable then
      todos = {}
      for _, lista in ipairs({ res.elementos, R.ComplementoA01(ctx, res.elementos) }) do
        for _, e in ipairs(lista) do todos[#todos + 1] = e end
      end
      for _, e in ipairs(R.HuecosPrebanda(ctx, todos)) do todos[#todos + 1] = e end
    end
    todos = R.SoloSuyo(ctx, todos)
    opciones = todos
    -- cuántas ranuras tienes ya, contadas sobre la lista entera
    local por = {}
    for _, v in ipairs(R.VistaPlan(todos, ctx.clase, false)) do
      local k = v.ranura
      if por[k] == nil then por[k] = false; r.total = r.total + 1 end
      local st = GL.QoL and type(v.e.id) == "number" and GL.QoL.EstadoObtencion(v.e.id)
      if not por[k] and (st == "equipado" or st == "bolsas" or st == "banco") then por[k] = true; r.tengo = r.tengo + 1 end
    end
    local elegidos, filtradas = AplicarFiltrosPlan(todos, ctx)
    S._pintados = elegidos
    vista = R.VistaPlan(elegidos, ctx.clase, R.RanurasVacias(), filtradas)
    if (res.faltan or 0) > 0 then planReintento = true end
  end
  r.fria = fria
  r.opciones = R.OpcionesMenuRanura(ctx.clase, opciones)
  local fr = R.FiltroRanura()
  if fr and (SUBTIPOS[fr] and res.estado == "ok" or not SUBTIPOS[fr]) and not Contiene(r.opciones, fr) then
    local db = Caja()
    if db then db.equipoFiltroRanura = nil end   -- una ranura guardada que ya no aplica: todas
    return S.Modelo103()
  end
  for _, v in ipairs(vista) do
    if not fr or VistaCoincide(v, fr) or (fria and v.ranura == (SUBTIPOS[fr] and GRUPO_PLAN[fr][1] or fr)) then
      local x = { ranura = v.ranura, etiqueta = EtiquetaRanura(v), corta = L(ETIQUETA_PLAN[v.ranura] or NOMBRES_RANURA[v.ranura] or tostring(v.ranura or "")), alt = v.alt }
      if v.vacia then
        local st = v.cargando and "cargando" or v.filtrada and "filtrada" or EstadoVacia(v.ranura, ctx, res, planificando)
        x.vacia, x.texto, x.ayuda = { etiqueta = x.etiqueta, filtrada = v.filtrada, estado = st, ranura = v.ranura }, L(TEXTO_VACIA[st]), L(AYUDA_VACIA_T[st] or AYUDA_VACIA_T.sinobjetivo)
      else
        local e = v.e
        local nombre, cacheado, nivelMin, enlace, respaldo = NombreObjeto(e)
        x.e, x.nombre, x.enlace, x.respaldo, x.sinNombre = e, nombre, enlace, respaldo, S._sinNombre
        x.icono, x.ilvl = S._textura or ICONO_DESCONOCIDO, S._ilvl
        if type(e.id) == "number" then
          if not cacheado then esperando[e.id] = true; PedirObjeto(e.id)
          elseif not S._textura then esperando[e.id] = "icono"; PedirObjeto(e.id) end
          local st = GL.QoL and GL.QoL.EstadoObtencion(e.id)
          x.tengo = (st == "equipado" or st == "bolsas" or st == "banco") and st or nil
        end
        x.marca = respaldo == "en" and L"nombre en inglés" or S._sinNombre and L(MARCA_OBJETO[S._sinNombre]) or nil
        x.tipo = v.tipo and L(v.tipo) or nil
        x.nivel = type(e.nivelRequerido) == "number" and e.nivelRequerido or nivelMin
        x.obj = EtiquetaObjetivo(e, ctx)
        x.alternativa = v.alt and (v.alternativas and "doble" or "simple") or nil
        x.simulado, x.propio = simulado, completable or nil
      end
      r.vista[#r.vista + 1] = x
    end
  end
  -- avisos, de más a menos: por qué no hay lista, si es provisional y si falta algo por cargar
  local function Aviso(t) if t and t ~= "" then r.avisos[#r.avisos + 1] = t end end
  if simulado then Aviso("|cffff6060" .. L"DATOS SIMULADOS DE PRUEBA" .. "|r") end
  if fria then Aviso(L"Cargando datos de objetos del cliente: las ranuras se completan solas al llegar.")
  else Aviso(TextoEstado(res, ctx)) end
  if #r.vista == 0 and res.estado == "ok" then Aviso(L"Sin objetivos con los filtros activos.") end
  if res.estado == "ok" and not (res.proveedor and res.proveedor.verificado == true) then
    Aviso(L"Objetivos provisionales: no son configuraciones BiS certificadas. Detalles al pasar el ratón.")
  end
  if res.nota and res.estado == "ok" and not completable then Aviso(L(res.nota)) end
  S.ProgramarRepaso(table.concat({ planificando and "plan" or "ahora", tostring(ctx.modalidad), tostring(ctx.fase), tostring(ctx.especializacion), tostring(fr), tostring(R.SoloPendientes()) }, ":"))
  return r
end
-- La ayuda de un objetivo (S.TooltipPlan) lee los datos de su fila: se le pasan los del modelo.
function S.Ayuda103(marco, x)
  marco.e, marco.vacia, marco.enlace, marco.respaldo, marco.sinNombre, marco.ilvl = x.e, x.vacia, x.enlace, x.respaldo, x.sinNombre, x.ilvl
  marco.alternativa, marco.simulado, marco.propio = x.alternativa, x.simulado, x.propio
  if GameTooltip then S.TooltipPlan(marco) end
end

-- Lo que hay que repintar si cambian especialización o nivel (la pestaña ya se refresca con sus propios eventos)
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
-- 10.1.1 (RC3-REAL-003): los objetos llegan de uno en uno. Antes, cada objeto de una fila sin nombre repintaba la
-- pestaña al momento (con 15 filas frías, 15 repintados seguidos). Ahora todos esperan UN repintado diferido (medio
-- segundo) que pone a la vez los nombres, iconos y niveles que hayan llegado, igual que la planificación con caché fría.
local diferido, nombresLlegados = false, false
local function RepintarDiferido()
  if diferido then return end
  if not (C_Timer and C_Timer.After) then nombresLlegados = false; Repintar(); return end
  diferido = true
  C_Timer.After(0.5, function()
    diferido = false
    local repintar = nombresLlegados or planReintento
    nombresLlegados = false
    if repintar then Repintar() end
    if S.RefrescarAyuda then S.RefrescarAyuda() end
  end)
end
S._diferido = function() return diferido end   -- pruebas
-- 10.2.4: hay clientes que no avisan de cada objeto. Mientras queden filas sin nombre a la vista, tres repasos como mucho
-- (a los 2, 6 y 15 s) miran si ya se pueden leer y, si no, repiten la petición dentro de su tope. Un solo repaso en marcha.
local ESPERAS = { 2, 4, 9 }
local function Recibido(id) if pedidos[id] then pedidos[id].fallo = nil end end
local function IconoListo(id)
  if IconoPorId(id) then return true end
  local _, _, _, _, _, tex = LeerObjeto(id)
  return TexturaValida(tex)
end
local function Repasar()
  repaso.activo = false
  local modo = ModoEquipo()
  if not (modo and modo.panel and modo.panel.IsVisible and modo.panel:IsVisible()) then return end
  for id in pairs(esperando) do
    local icono = esperando[id] == "icono"
    if (icono and IconoListo(id)) or (not icono and LeerObjeto(id)) then nombresLlegados = true; esperando[id] = nil; Recibido(id)
    elseif repaso.vueltas < #ESPERAS then PedirObjeto(id, true)
    elseif not icono and pedidos[id] and not pedidos[id].fallo then pedidos[id].fallo = "sinrespuesta"; nombresLlegados = true end   -- último repaso: se dice
  end
  if nombresLlegados or planReintento then RepintarDiferido() else S.ProgramarRepaso() end
end
function S.ProgramarRepaso(contexto)
  if contexto and repaso.contexto ~= contexto then repaso.contexto, repaso.vueltas = contexto, 0 end
  if repaso.activo or not (next(esperando) or planReintento) or repaso.vueltas >= #ESPERAS or not (C_Timer and C_Timer.After) then return end
  repaso.vueltas = repaso.vueltas + 1
  repaso.activo = true
  C_Timer.After(ESPERAS[repaso.vueltas], Repasar)
end
S._repaso = repaso   -- pruebas
ev:SetScript("OnEvent", function(_, evento, id, exito)
  if evento == "GET_ITEM_INFO_RECEIVED" or evento == "ITEM_DATA_LOAD_RESULT" then
    id = Limpio(id)
    if type(id) ~= "number" then return end
    local falta = esperando[id]                      -- un objeto de las filas pintadas que aún no tenía nombre
    local ayuda = S._altEspera and S._altEspera[id]   -- o una pieza de la ayuda abierta
    if not (falta or ayuda or planReintento) then return end
    -- Un aviso sin éxito (nil o false) no trae nada nuevo salvo la primera vez que se sabe. Sin esto, cada repintado volvería
    -- a preguntar por un objeto que no existe, el cliente volvería a avisar y el panel no pararía de repintarse.
    if falta == "icono" and not IconoListo(id) then return end
    if falta ~= "icono" and Limpio(exito) ~= true and not LeerObjeto(id) then
      if falta and ObjetoFallido(id, Limpio(exito)) then nombresLlegados = true; RepintarDiferido() end
      return
    end
    if falta then esperando[id] = nil; Recibido(id); nombresLlegados = true end
    RepintarDiferido()
    return
  end
  Repintar()
end)

------------------------------------------------------------------------
-- Inglés
------------------------------------------------------------------------
if GL.AnadirIngles then
  GL.AnadirIngles({
    ["Esta arma ocupa ambas manos. Al comparar, cuenta también lo que perderías en la mano secundaria."] =
      "This weapon takes both hands. Include the loss of your off-hand item when comparing gear.",
    ["Necesitas una mano secundaria libre. No se combina con un arma de dos manos."] =
      "Requires a free off hand. Cannot be used with a two-handed weapon.",
    ["Sin pareja acreditada para una mano"] = "No verified off-hand pairing",
    ["Con dos manos queda vacía. Con una mano, faltan datos para recomendar la secundaria."] =
      "Leave it empty with a two-handed weapon. There is not enough information to recommend a pairing for the one-handed weapon.",
    ["Vacía con un arma de dos manos"] = "Empty with a two-handed weapon",
    ["nombre en inglés"] = "English name",
    ["cargando nombre…"] = "loading name…", ["sin respuesta del servidor"] = "no answer from the server",
    ["no existe en este cliente"] = "not in this client",
    ["El cliente aún no ha enviado el nombre de este objeto. La fila cambia sola al recibirlo."] =
      "The client has not sent this item's name yet. The row updates on its own when it arrives.",
    ["El servidor no ha devuelto los datos de este objeto. Se reintenta un número limitado de veces."] =
      "The server did not return this item's data. The guide retries a limited number of times.",
    ["El servidor dice que este objeto no existe en tu versión del juego."] =
      "The server says this item does not exist in your version of the game.",
    ["Nombre en inglés de la documentación: el cliente aún no ha enviado el suyo. Cambia solo al recibirlo."] =
      "English name from the documentation: the client has not sent its own yet. It updates on its own when it arrives.",
    ["Si eliges el arma de dos manos, deja esta ranura vacía. La guía aún no acredita una pareja para este perfil."] =
      "Leave this slot empty if you choose the two-handed weapon. The guide has no verified weapon pairing for this profile yet.",
    ["Todas las ranuras"] = "All slots", ["Anillos"] = "Rings", ["Abalorios"] = "Trinkets", ["Armas de una mano"] = "One-hand weapons",
    ["Armas de dos manos"] = "Two-hand weapons", ["Escudos"] = "Shields", ["Objetos de sostener"] = "Held in off-hand",
    ["Armas a distancia"] = "Ranged weapons", ["Reliquias"] = "Relics", ["Tier"] = "Tier", ["Nivel"] = "Level",
    ["Clic: abre la lista de ranuras de tu clase para elegir una. Clic derecho: todas. Solo filtra la lista ya calculada; se recuerda tu elección."] =
      "Click: opens the list of your class's slots to pick one. Right-click: all. It only filters the list already calculated; your choice is remembered.",
    ["Objetivos provisionales: no son configuraciones BiS certificadas. Detalles al pasar el ratón."] =
      "Provisional targets: not certified BiS setups. Hover for details.",
  })
  GL.AnadirIngles({
    ["JcE"] = "PvE", ["Pre-banda"] = "Pre-Raid", ["BiS"] = "BiS",
    ["Equipo JcE"] = "PvE gear", ["Equipo JcJ"] = "PvP gear",
    ["Recomendaciones para mazmorras y bandas."] = "Recommendations for dungeons and raids.",
    ["Recomendaciones para campos de batalla y JcJ en el mundo."] = "Recommendations for battlegrounds and world PvP.",
    ["Lo que conviene tener antes de la primera banda."] = "What is worth having before your first raid.",
    ["Lo mejor para cada ranura (Best in Slot)."] = "The best item for each slot (Best in Slot).",
    ["Elige la especialización: el equipo recomendado depende de ella."] = "Choose your specialization: the recommended gear depends on it.",
    ["sin especialización"] = "no specialization",
    ["Equipo recomendado JcE"] = "Recommended PvE gear",
    ["Equipo recomendado JcJ"] = "Recommended PvP gear",
    ["Elige tu especialización para ver el equipo recomendado."] = "Choose your specialization to see the recommended gear.",
    ["Recomendaciones JcJ en preparación: aún no hay datos verificados para Forever. No se muestra equipo JcE en su lugar."] =
      "PvP recommendations in preparation: there is no verified data for Forever yet. PvE gear is not shown instead.",
    ["Lista BiS en preparación: aún no hay datos verificados para Forever."] = "BiS list in preparation: there is no verified data for Forever yet.",
    ["Recomendaciones pre-banda en preparación: aún no hay datos verificados para Forever."] =
      "Pre-Raid recommendations in preparation: there is no verified data for Forever yet.",
    ["Sin datos de equipo para tu clase y especialización en esta modalidad."] = "No gear data for your class and specialization in this mode.",
    ["No se pudieron leer las recomendaciones de equipo."] = "The gear recommendations could not be read.",
    ["Nada que recomendar: lo que llevas ya cubre esta lista."] = "Nothing to recommend: what you wear already covers this list.",
    ["Lista provisional, sin verificar en Forever."] = "Provisional list, not verified in Forever.",
    ["DATOS SIMULADOS DE PRUEBA"] = "SIMULATED TEST DATA",
    ["Dato simulado de prueba"] = "Simulated test data",
    ["selector de modalidad"] = "mode selector",
    ["mejora orientativa"] = "indicative upgrade",
    [" ranuras con candidatos provisionales"] = " slots with provisional candidates",
    ["Candidatos sin certificar; no es una lista BiS."] = "Uncertified candidates; this is not a BiS list.",
    -- Alpha 20
    ["Banda"] = "Raid", ["provisional"] = "provisional", ["(provisional)"] = "(provisional)",
    ["Objetivos de banda (provisionales)"] = "Raid targets (provisional)",
    ["Objetivos de equipo de banda. Mientras no estén verificados en Forever se muestran como provisionales: no es una lista BiS."] =
      "Raid gear targets. Until they are verified in Forever they are shown as provisional: this is not a BiS list.",
    ["Prov."] = "Prov.", ["sin comprobar"] = "unchecked",
    ["Objetivos de banda en preparación: aún no hay datos verificados para Forever."] = "Raid targets in preparation: there is no verified data for Forever yet.",
    ["Restricciones sin comprobar: puede que no puedas equiparlo."] = "Restrictions unchecked: you may not be able to equip it.",
    ["Ver menos"] = "Show less", ["Ver los "] = "Show the ", [" restantes"] = " remaining", ["Ver el restante"] = "Show the remaining one",
    [" más sin detalle"] = " more without details",
    ["Se muestran los candidatos anteriores"] = "Showing the previous candidates",
    ["la versión del cliente aún no está acreditada para el motor nuevo"] = "the client version is not yet accredited for the new engine",
    ["faltan datos de objetos del cliente (se completan al pasar por ellos o al recargar)"] = "item data from the client is missing (it fills in as items are seen or after a reload)",
    ["el personaje no cumple las condiciones del motor nuevo"] = "the character does not meet the new engine's conditions",
    ["el motor nuevo no tiene datos de esta especialización"] = "the new engine has no data for this specialization",
    ["el idioma del cliente no está soportado por el motor nuevo"] = "the client language is not supported by the new engine",
    ["el motor nuevo no pudo calcular la lista"] = "the new engine could not compute the list",
    -- Planificación de nivel 60
    ["Dos manos"] = "Two-hand", ["Una mano"] = "One-hand", ["Sostener (mano izq.)"] = "Held in off hand",
    ["Escudo"] = "Shield", ["Reliquia"] = "Relic",
    ["Mostrar ranuras sin objetivo"] = "Show slots without targets",
    ["Muestra también las ranuras de tu clase para las que el catálogo aún no tiene objetivos. Se recuerda tu elección."] =
      "Also shows your class's slots for which the catalogue has no targets yet. Your choice is remembered.",
    ["Sin objetivo disponible"] = "No target available", ["Sin objetivo disponible."] = "No target available.",
    ["Sin objetivos con los filtros activos"] = "No targets with the active filters", ["Sin objetivos con los filtros activos."] = "No targets with the active filters.",
    ["El catálogo aún no tiene objetivos de nivel 60 para esta ranura en esta modalidad. No indica lo que llevas puesto."] =
      "The catalogue has no level 60 targets for this slot in this mode yet. It does not describe what you are wearing.",
    ["Objetivo alternativo para las dos ranuras: elige entre ellos. No es una combinación BiS certificada."] =
      "Alternative target for both slots: choose among them. It is not a certified BiS combination.",
    ["Una de varias alternativas para esta ranura, sin orden de mejora."] = "One of several alternatives for this slot, not ranked.",
    ["«Sin objetivo disponible»: el catálogo aún no recomienda nada para esa ranura; no se refiere a lo que llevas puesto."] =
      "“No target available”: the catalogue does not recommend anything for that slot yet; it does not refer to what you are wearing.",
    ["opc."] = "opt.", ["A distancia"] = "Ranged", ["dos manos"] = "two-hand", ["una mano"] = "one-hand", ["mano principal"] = "main hand",
    ["arma"] = "weapon", ["escudo"] = "shield", ["sostener"] = "held in off hand",
    ["Provisional · A01"] = "Provisional · A01",
    ["Candidato general A01 R10 para antes de banda: sin certificar, sin comparar con tu equipo y sin acceso comprobado. No es BiS."] =
      "General A01 R10 pre-raid candidate: uncertified, not compared with your gear and access unchecked. Not BiS.",
    ["Provisional · Laboratorio WoWSims Forever"] = "Provisional · WoWSims Forever lab",
    ["Pieza que supera a los candidatos de la lista en el simulador WoWSims Forever, medida con dos equipos de partida: sin certificar en el juego, sin comparar con tu equipo y sin acceso comprobado. No es BiS."] =
      "Beats the listed candidates in the WoWSims Forever simulator, measured from two starting sets: not certified in game, not compared with your gear and access not checked. Not BiS.",
    ["Provisional · WoWSims Forever"] = "Provisional · WoWSims Forever",
    ["Candidato del equipo publicado por WoWSims Forever para antes de banda: sin certificar, sin comparar con tu equipo y sin acceso comprobado. No es BiS."] =
      "Candidate from the pre-raid set published by WoWSims Forever: uncertified, not compared with your gear and access unchecked. Not BiS.",
    ["Cargando datos…"] = "Loading data…", ["Sin mejora encontrada"] = "No upgrade found",
    ["Faltan datos de objetos en la caché del cliente; la ranura se completa sola al llegar."] =
      "Item data is missing from the client cache; the slot fills in by itself when it arrives.",
    ["Hay candidatos para esta ranura, pero el comparador no encontró ninguno mejor que lo que llevas."] =
      "There are candidates for this slot, but the comparator found none better than what you wear.",
    ["Los filtros activos ocultan los objetivos de esta ranura."] = "The active filters hide this slot's targets.",
    ["«Sin mejora encontrada»: hay candidatos, pero ninguno mejora lo que llevas según el comparador."] =
      "“No upgrade found”: there are candidates, but none improves what you wear according to the comparator.",
    ["Equipo actual"] = "Current gear", ["Planificar nivel 60"] = "Plan level 60",
    ["Recomendaciones para el equipo que llevas ahora."] = "Recommendations for the gear you wear now.",
    ["Consulta tus objetivos de nivel 60 (Pre-banda, banda y JcJ) desde cualquier nivel. No cambia tu equipo actual, tu especialización ni el leveo."] =
      "Check your level 60 targets (Pre-Raid, raid and PvP) from any level. It does not change your current gear, your specialization or levelling.",
    ["Otra especialización"] = "Other specialization",
    ["Pasa a la siguiente especialización de tu clase para planificar. No cambia la especialización elegida en la guía."] =
      "Switches to your class's next specialization for planning. It does not change the specialization chosen in the guide.",
    ["Objetivos de nivel 60"] = "Level 60 targets", ["sin consultar"] = "not loaded", ["tu nivel"] = "your level",
    ["Nivel requerido "] = "Required level ", ["tú: "] = "you: ", ["aún no puedes equiparlo."] = "you cannot equip it yet.",
    ["niv."] = "lvl", ["En rojo, el nivel requerido que aún no tienes: todavía no puedes equiparlo."] = "In red, the required level you do not have yet: you cannot equip it yet.",
    ["Planificación: no cambia tu equipo actual, tu especialización ni el leveo."] = "Planning: it does not change your current gear, your specialization or levelling.",
    ["Objetivos JcJ de nivel 60 aún no disponibles"] = "Level 60 PvP targets not available yet",
    ["No se muestra equipo JcE en su lugar."] = "PvE gear is not shown instead.",
    ["Objetivos de nivel 60 aún no disponibles para esta especialización"] = "Level 60 targets not available yet for this specialization",
    -- rc2
    ["Ranura: todas"] = "Slot: all", ["Ranura"] = "Slot", ["todas"] = "all", ["Filtrar por ranura"] = "Filter by slot",
    ["Clic: pasa a la siguiente ranura de tu clase. Clic derecho: todas. Solo filtra la lista ya calculada; se recuerda tu elección."] =
      "Click: next slot of your class. Right-click: all. It only filters the list already computed; your choice is remembered.",
    ["Solo pendientes"] = "Missing only",
    ["Oculta lo que ya llevas puesto o guardas en bolsas o banco. Lo que no se puede comprobar (estado desconocido) sigue a la vista. Se recuerda tu elección."] =
      "Hides what you already wear or keep in your bags or bank. Items that cannot be checked (unknown status) stay visible. Your choice is remembered.",
    ["Filtros activos: la lista no muestra todo."] = "Filters active: the list does not show everything.",
    ["Cargando datos de objetos del cliente: las ranuras se completan solas al llegar."] =
      "Loading item data from the client: the slots fill in by themselves when it arrives.",
    ["Mayús + clic: enlazarlo en el chat."] = "Shift + click: link it in chat.",
    ["Sin objetivos de nivel 60 para esta especialización en esta modalidad."] = "No level 60 targets for this specialization in this mode.",
  })
end
