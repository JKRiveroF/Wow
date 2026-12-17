-- Nivel60/EquipoModalidad.lua (10.1.0 · selector PvE/PvP): modalidad del equipo recomendado en Personaje › Equipo.
-- Solo interfaz y estado: el selector JcE/JcJ (PvE/PvP), dentro de JcE la fase Pre-banda/BiS, la clase y la
-- especialización elegidas, y un contrato (GL.EquipoRecomendaciones) para que el motor de recomendaciones de equipo
-- entregue sus listas sin tocar este archivo. No contiene catálogo, estadísticas, ponderaciones ni algoritmos.
--   · La modalidad se guarda en GuiaAventureroDB.equipoModalidad ("pve" | "pvp") y la fase en
--     GuiaAventureroDB.equipoFase ("prebanda" | "bis"). Sin valor o con un valor desconocido: JcE y Pre-banda.
--     Los guardados antiguos no se reescriben hasta que el jugador cambia algo.
--   · Sin proveedor de datos para una modalidad, se dice que está pendiente: nunca se enseña lo de JcE como JcJ.
--   · Los proveedores marcados como simulados solo se aceptan si GL.SIMULACION_EQUIPO es true (pruebas).
--   · Cambiar de modalidad repinta solo la pestaña Equipo; no recarga la interfaz.
--   · Planificar nivel 60 (desde cualquier nivel): un conmutador «Equipo actual | Planificar nivel 60». La planificación
--     solo vive en la sesión (no se guarda), empieza apagada y no consulta nada hasta que el jugador la abre. Usa su
--     propia especialización (de la clase del personaje) sin tocar la de la guía, no cambia el nivel real y solo
--     admite proveedores marcados planifica=true (no el comparador del equipo actual).
-- Sin ventanas nuevas ni atajos: un bloque dentro de la pestaña Equipo (Equipo.lua le deja sitio). Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local GRIS = "|cff8a8d99"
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

function R.Modalidad()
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

local function Repintar()
  local modo = GL.modos and GL.modos.equipo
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
local memo = nil          -- último resultado completo de la planificación (clave de contexto)
function R.PlanActivo() return plan.activo == true end
function R.CambiarPlan(activo)
  activo = activo == true
  if plan.activo == activo then return false end
  plan.activo = activo
  memo = nil
  Repintar()
  return true
end
function R.InvalidarPlan() memo = nil end

-- «Mostrar ranuras sin objetivo» (solo en la planificación). Preferencia del jugador en GuiaAventureroDB.equipoRanurasVacias:
-- sin valor = activada; solo se escribe cuando el jugador la cambia.
function R.RanurasVacias()
  local db = DB()
  return not (db and db.equipoRanurasVacias == false)
end
function R.CambiarRanurasVacias(si)
  local db = DB()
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
  local db = DB()
  local v = db and db.equipoFiltroRanura
  return (type(v) == "string" and v ~= "") and v or nil
end
function R.CambiarFiltroRanura(k)
  local db = DB()
  if not db then return false end
  if k ~= nil and (type(k) ~= "string" or k == "") then return false end
  if db.equipoFiltroRanura == k then return false end
  db.equipoFiltroRanura = k
  Repintar()
  return true
end
function R.SoloPendientes()
  local db = DB()
  return db ~= nil and db.equipoSoloPendientes == true
end
function R.CambiarSoloPendientes(si)
  local db = DB()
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

-- Especialización elegida en la guía (la rama de GL.ESPECIALIZACIONES) y su nombre en el idioma de la guía
function R.Especializacion()
  local db = DB()
  local rama = db and db.especializacion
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
  local e = (plan.esp and Buscar(plan.esp)) or Buscar((DB() or {}).especializacion) or lista[1]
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
  plan.esp = lista[i % #lista + 1].rama
  memo = nil
  Repintar()
  return plan.esp
end
function R.ElegirEspPlan(rama)
  for _, e in ipairs(R.EspecializacionesClase()) do
    if e.rama == rama then
      if plan.esp ~= rama then plan.esp = rama; memo = nil; Repintar() end
      return true
    end
  end
  return false
end

function R.Contexto()
  if plan.activo then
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
  Repintar()
  return true
end
function R.Quitar(clave) proveedores[clave] = nil; Repintar() end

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
  if memo and memo.clave == clave then return memo.res, ctx end
  local res = Resultado(ctx)
  memo = nil
  -- Solo se guarda una lista completa: si el motor no pudo leer algún objeto (caché fría), se vuelve a pedir
  -- cuando el cliente entregue datos (repintado diferido). Los nombres de las filas no hacen falta para guardarla.
  if res.estado == "ok" and (res.faltan or 0) == 0 then memo = { clave = clave, res = res } end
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
-- Bloque visual dentro de Personaje › Equipo
------------------------------------------------------------------------
local S = {}
GL.EquipoSelector = S
local ALTO_FILA = 16
local ALTO_PLAN, ALTO_PLAN_DOS = 19, 32   -- rc3 (RC2-REAL-003): filas de la planificación (una o dos líneas)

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
  if ui.nota.SetWordWrap then ui.nota:SetWordWrap(true) end
  if ui.nota.SetMaxLines then ui.nota:SetMaxLines(3) end
  ui.resto = GL.Texto(panel, "GameFontHighlightSmall")
  GL.UnaLinea(ui.resto)
  ui.aviso = GL.Texto(panel, "GameFontHighlightSmall")   -- rc3 (RC2-REAL-003): advertencia general, siempre a la vista
  GL.UnaLinea(ui.aviso)
  ui.todos = {}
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
  f:EnableMouse(true)
  f:SetScript("OnEnter", function(self)
    if GameTooltip and rawget(self, "planRC3") and S.TooltipPlan then return S.TooltipPlan(self) end
    if GameTooltip and self.vacia then
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      GameTooltip:AddLine(self.vacia.etiqueta, 1, 1, 1)
      local st = self.vacia.estado or "sinobjetivo"
      GameTooltip:AddLine(L(TEXTO_VACIA_T[st] or TEXTO_VACIA_T.sinobjetivo), 0.75, 0.75, 0.75, true)
      GameTooltip:AddLine(L(AYUDA_VACIA_T[st] or AYUDA_VACIA_T.sinobjetivo), 0.85, 0.85, 0.85, true)
      GameTooltip:Show()
      return
    end
    if not (GameTooltip and self.e) then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    local hay = self.e.id and GameTooltip.SetHyperlink and pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. self.e.id)
    if not hay then GameTooltip:AddLine(self.e.nombre or tostring(self.e.id), 1, 1, 1) end
    if self.e.fuente then GameTooltip:AddLine(L(self.e.fuente), 0.85, 0.85, 0.85, true) end
    if type(self.e.nivelRequerido) == "number" then
      local n = Nivel()
      if self.e.equipableAhora == false then
        GameTooltip:AddLine(L"Nivel requerido " .. self.e.nivelRequerido .. (n and (" (" .. L"tú: " .. n .. ")") or "") .. ": " .. L"aún no puedes equiparlo.", 1, 0.45, 0.45, true)
      else
        GameTooltip:AddLine(L"Nivel requerido " .. self.e.nivelRequerido, 0.85, 0.85, 0.85, true)
      end
    end
    if self.e.restricciones == "sin_comprobar" then GameTooltip:AddLine(L"Restricciones sin comprobar: puede que no puedas equiparlo.", 1, 0.82, 0.3, true) end
    if self.e.detalle then GameTooltip:AddLine(L(self.e.detalle), 0.85, 0.85, 0.85, true) end
    if self.alternativa == "doble" then
      GameTooltip:AddLine(L"Objetivo alternativo para las dos ranuras: elige entre ellos. No es una combinación BiS certificada.", 0.6, 0.8, 1, true)
    elseif self.alternativa == "simple" then
      GameTooltip:AddLine(L"Una de varias alternativas para esta ranura, sin orden de mejora.", 0.6, 0.8, 1, true)
    end
    if self.simulado then GameTooltip:AddLine(L"Dato simulado de prueba", 1, 0.4, 0.4) end
    if GL.QoL and type(self.e.id) == "number" then
      local linea, st = GL.QoL.LineaObtencion(self.e.id)
      local c = st == "pendiente" and { 1, 0.82, 0 } or (st == "desconocido" and { 0.6, 0.6, 0.6 } or { 0.4, 0.8, 1 })
      GameTooltip:AddLine(linea, c[1], c[2], c[3], true)
      GameTooltip:AddLine(L"Mayús + clic: enlazarlo en el chat.", 0.6, 0.6, 0.6, true)
    end
    GameTooltip:Show()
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

-- rc3 (RC2-REAL-003B): tooltip de un objetivo de nivel 60. Primero el del objeto (el del cliente, intacto: estadísticas,
-- efectos y bonificaciones de conjunto); debajo, una sección de la guía ordenada (estado, obtención, restricciones, si
-- ya lo tienes y lo demás) sin repetir nivel requerido, tipo ni ranura, que ya da el cliente. Si el cliente aún no tiene
-- el objeto, el nivel sí se dice. Sin consultas nuevas: el nivel de objeto sale de la lectura hecha al pintar la fila.
function S.TooltipPlan(self)
  local tt = GameTooltip
  local Q = GL.QoL
  if Q and Q.AnclarTooltip then Q.AnclarTooltip(tt, self) else tt:SetOwner(self, "ANCHOR_LEFT") end
  local vacia = rawget(self, "vacia")
  if vacia then
    tt:AddLine(vacia.etiqueta, 1, 1, 1)
    local st = vacia.estado or "sinobjetivo"
    tt:AddLine(L(TEXTO_VACIA_T[st] or TEXTO_VACIA_T.sinobjetivo), 0.75, 0.75, 0.75, true)
    tt:AddLine(L(AYUDA_VACIA_T[st] or AYUDA_VACIA_T.sinobjetivo), 0.85, 0.85, 0.85, true)
    tt:Show()
    return
  end
  local e = rawget(self, "e")
  if not e then return end
  local hay = e.id and tt.SetHyperlink and pcall(tt.SetHyperlink, tt, rawget(self, "enlace") or ("item:" .. e.id))
  if not hay then tt:AddLine(e.nombre or tostring(e.id), 1, 1, 1) end
  tt:AddLine(" ")
  tt:AddLine(L"Guía del Aventurero", 0.41, 0.80, 0.94)
  local verificado = e.estado == "verificada" or (e.estado ~= "provisional" and rawget(self, "verificado") == true)
  tt:AddLine(L"Estado: " .. (verificado and L"objetivo verificado" or L"objetivo provisional, no es BiS certificado"), 1, 0.82, 0.3, true)
  local fuente = type(e.fuente) == "string" and L(e.fuente) or nil
  if fuente then fuente = fuente:gsub("^Provisional%s*·%s*", "") end
  local detalle = Q and Q.DetalleSinRepetir and Q.DetalleSinRepetir(e.detalle and L(e.detalle)) or (e.detalle and L(e.detalle))
  if fuente or detalle then
    tt:AddLine(L"Obtención: " .. (fuente or "") .. ((fuente and detalle) and " · " or "") .. (detalle or ""), 0.85, 0.85, 0.85, true)
  end
  if e.restricciones == "sin_comprobar" then tt:AddLine(L"Restricciones: " .. L"sin comprobar (puede que no puedas equiparlo)", 1, 0.82, 0.3, true) end
  if not hay and type(e.nivelRequerido) == "number" then
    tt:AddLine(L"Nivel requerido " .. e.nivelRequerido, e.equipableAhora == false and 1 or 0.85, e.equipableAhora == false and 0.45 or 0.85, e.equipableAhora == false and 0.45 or 0.85, true)
  end
  if Q and type(e.id) == "number" and Q.LineaObtencion then
    local linea, st = Q.LineaObtencion(e.id)
    local c = st == "pendiente" and { 1, 0.82, 0 } or (st == "desconocido" and { 0.6, 0.6, 0.6 } or { 0.4, 0.8, 1 })
    tt:AddLine(linea, c[1], c[2], c[3], true)
  end
  if rawget(self, "alternativa") == "doble" then tt:AddLine(L"Alternativa para las dos ranuras: elige uno.", 0.6, 0.8, 1, true)
  elseif rawget(self, "alternativa") == "simple" then tt:AddLine(L"Una de varias alternativas, sin orden de mejora.", 0.6, 0.8, 1, true) end
  if rawget(self, "simulado") then tt:AddLine(L"Dato simulado de prueba", 1, 0.4, 0.4) end
  local ilvl = rawget(self, "ilvl")
  tt:AddLine("ID " .. tostring(e.id or "?") .. (ilvl and (" · " .. L"nivel de objeto " .. ilvl) or "") .. " · " .. L"Mayús: comparar con lo equipado · Mayús + clic: enlazar", 0.6, 0.6, 0.6, true)
  tt:Show()
  if Q and Q.CerrarComparacion then Q.CerrarComparacion() end
end

-- rc3 (RC2-REAL-003): tipo de objetivo de la fila, con color propio (Tier, Banda, Pre-banda, JcJ). Sale de la
-- procedencia que ya da el proveedor; si no la trae, de la modalidad elegida. Nada se clasifica de nuevo.
local COLOR_OBJETIVO = { Tier = "|cffc79cff", Banda = "|cffff9d4d", ["Pre-banda"] = "|cff5fd3bc", JcJ = "|cffff6f6f" }
local function EtiquetaObjetivo(e, ctx)
  local f = type(e.fuente) == "string" and e.fuente or ""
  local k
  if f:find("Tier") then k = "Tier"
  elseif f:find("JcJ") or f:find("PvP") then k = "JcJ"
  elseif f:find("banda") or f:find("[Rr]aid") then k = "Banda"
  elseif e.a01 or f:find("A01") then k = "Pre-banda"
  elseif ctx and ctx.modalidad == "pvp" then k = "JcJ"
  elseif ctx and ctx.fase == "bis" then k = "Banda"
  else k = "Pre-banda" end
  return COLOR_OBJETIVO[k] .. L(k) .. "|r"
end

-- Devuelve el nombre coloreado y si el cliente ya lo tenía en caché (una sola llamada a GetItemInfo por fila:
-- con todas las filas visibles se mantiene el presupuesto de consultas de RC1).
local function NombreObjeto(e)
  local n, enlace, calidad, ilvl, nivelMin = Seguro(GetItemInfo, e.id)
  enlace = type(enlace) == "string" and enlace or nil
  local cacheado = type(n) == "string"
  nivelMin = (cacheado and type(nivelMin) == "number") and nivelMin or nil
  S._ilvl = (cacheado and type(ilvl) == "number") and ilvl or nil   -- rc3: para el tooltip (misma lectura, sin otra consulta)
  local nombre = (cacheado and n) or e.nombre or (L"Objeto " .. tostring(e.id))
  local c = type(calidad) == "number" and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[calidad]
  if c and c.hex then return c.hex .. nombre .. "|r", cacheado, nivelMin, enlace end
  if type(e.calidad) == "number" and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[e.calidad] and ITEM_QUALITY_COLORS[e.calidad].hex then
    return ITEM_QUALITY_COLORS[e.calidad].hex .. nombre .. "|r", cacheado, nivelMin, enlace
  end
  return nombre, cacheado, nivelMin, enlace
end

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
      for _, id in ipairs(f.g) do
        if n >= math.min(R.MAX_OPCIONES, (cubiertas[destino] or 0) + R.MAX_A01) then break end
        if type(id) == "number" and not ids[id] and (not origen or origen(id, ctx.faccion) == true) then
          ids[id] = true
          n = n + 1
          r[#r + 1] = { id = id, ranura = destino, estado = "provisional", a01 = true, restricciones = "sin_comprobar",
            fuente = "Provisional · A01",
            detalle = "Candidato general A01 R10 para antes de banda: sin certificar, sin comparar con tu equipo y sin acceso comprobado. No es BiS." }
        end
      end
    end
  end
  return r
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
  if not planificando and ctx.modalidad == "pve" and ctx.fase == "prebanda" then
    local cmp = GL.N60 and GL.N60.Comparador
    local s = cmp and cmp.UltimoResumen and cmp.UltimoResumen()
    local pf = type(s) == "table" and s.porFamilia
    local fam = k
    if k == "reliquia" then fam = "distancia" end
    local st = type(pf) == "table" and pf[fam]
    if st == "cargando" or st == "sinmejora" then return st end
  end
  return "sinobjetivo"
end
local TEXTO_VACIA = { cargando = "Cargando datos…", sinmejora = "Sin mejora encontrada", sinobjetivo = "Sin objetivo disponible",
  filtrada = "Sin objetivos con los filtros activos" }
for k, v in pairs(TEXTO_VACIA) do TEXTO_VACIA_T[k] = v end
local AYUDA_VACIA = {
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
  ui.titulo:SetText(texto)
  ui.titulo:ClearAllPoints()
  ui.titulo:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  ui.titulo:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  ui.titulo:Show()
  ui.linea:ClearAllPoints()
  ui.linea:SetPoint("TOPLEFT", ui.titulo, "BOTTOMLEFT", 0, -3)
  ui.linea:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  ui.linea:Show()
  -- conmutador Equipo actual | Planificar nivel 60, siempre en su propia fila bajo el título
  ui.plan:Textos({ actual = "Equipo actual", plan = "Planificar nivel 60" })
  ui.plan:Colocar("TOPLEFT", panel, "TOPLEFT", 0, -(y + 20))
  ui.plan:Marcar(planificando and "plan" or "actual")
  return 20 + 22
end

local planReintento = false   -- planificación pendiente por caché fría: un repintado diferido cuando llegan objetos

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
    ui.opcionesMenu = R.OpcionesMenuRanura(ctx.clase, res.estado == "ok" and res.elementos or nil)
    local fr = R.FiltroRanura()
    if fr and (SUBTIPOS[fr] and res.estado == "ok" or not SUBTIPOS[fr]) and not Contiene(ui.opcionesMenu, fr) then
      local db = DB()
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
    ui.aviso:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
    ui.aviso:SetText("|cffffd166" .. L"Objetivos provisionales: no son configuraciones BiS certificadas. Detalles al pasar el ratón." .. "|r")
    ui.aviso:Show()
    h = h + 18
  else
    ui.aviso:Hide()
  end
  -- 4) recomendaciones (del proveedor) o el motivo por el que no las hay
  local simulado = res.proveedor and res.proveedor.simulado
  local nota = TextoEstado(res, ctx)
  if not nota then
    nota = res.nota and L(res.nota) or nil
    if res.proveedor and res.proveedor.verificado == false and not nota then nota = L"Lista provisional, sin verificar en Forever." end
  end
  if res.respaldo and res.estado ~= "pendiente" then
    local porque = MOTIVOS[res.respaldo.motivo or ""] and L(MOTIVOS[res.respaldo.motivo]) or nil
    nota = L"Se muestran los candidatos anteriores" .. (porque and (": " .. porque) or "") .. "." .. (nota and (" " .. nota) or "")
  end
  if planificando then
    local bloqueados = false
    if res.estado == "ok" and type(ctx.nivel) == "number" and ctx.nivel < R.NIVEL_OBJETIVO then bloqueados = true end   -- incluye los candidatos A01
    nota = L"Planificación: no cambia tu equipo actual, tu especialización ni el leveo." ..
      (bloqueados and (" " .. L"En rojo, el nivel requerido que aún no tienes: todavía no puedes equiparlo.") or "") .. (nota and (" " .. nota) or "")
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
        if planificando and ctx.modalidad == "pve" and ctx.fase == "prebanda" then v.cargando = true end
        vista[#vista + 1] = v
      end
    end
  end
  if res.estado == "ok" then
    if planificando then
      local elementos, filtradas = AplicarFiltrosPlan(res.elementos, ctx)
      local extra = AplicarFiltrosPlan(R.ComplementoA01(ctx, elementos), ctx)
      local todos = {}
      for _, e in ipairs(elementos) do todos[#todos + 1] = e end
      for _, e in ipairs(extra) do todos[#todos + 1] = e end
      vista = R.VistaPlan(todos, ctx.clase, R.RanurasVacias(), filtradas)
    elseif R.RanurasVacias() then
      -- Equipo actual (nivel 60) con «Mostrar ranuras sin objetivo»: misma lista del proveedor, ordenada por ranura
      local elementos, filtradas = AplicarFiltrosPlan(res.elementos, ctx)
      vista = R.VistaPlan(elementos, ctx.clase, true, filtradas)
    else
      for _, e in ipairs((AplicarFiltrosPlan(res.elementos, ctx))) do vista[#vista + 1] = { ranura = e.ranura, e = e } end
    end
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
      fila.e, fila.simulado, fila.vacia = e, simulado, nil
      fila.alternativa = v.alt and (v.alternativas and "doble" or "simple") or nil
      fila.planRC3, fila.l1, fila.l2, fila.ilvl = planificando or nil, nil, nil, nil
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
      local corta = FuenteCorta(e.fuente)
      local extra = corta and (GRIS .. " · " .. corta .. "|r") or ""
      if e.restricciones == "sin_comprobar" then extra = extra .. GRIS .. " · " .. L"sin comprobar" .. "|r" end
      if e.equipableAhora == false and type(e.nivelRequerido) == "number" then
        extra = "|cffff7070 · " .. L"niv." .. " " .. e.nivelRequerido .. "|r" .. extra
      end
      if v.tipo then extra = GRIS .. " · " .. L(v.tipo) .. "|r" .. extra end
      local nombreFila, cacheado, nivelMin, enlaceFila = NombreObjeto(e)
      fila.enlace = enlaceFila
      -- rc2 (Q04): ya lo llevas, en bolsas o en el banco (lo guardado por la guía; sin consultas)
      local tengo = GL.QoL and type(e.id) == "number" and GL.QoL.EtiquetaObtencion(e.id)
      if tengo then extra = extra .. GRIS .. " · |r" .. tengo end
      -- candidatos A01 (sin lectura del motor): el nivel requerido sale de la misma consulta del nombre
      if planificando and e.a01 and nivelMin and ctx.nivel and nivelMin > ctx.nivel then
        extra = "|cffff7070 · " .. L"niv." .. " " .. nivelMin .. "|r" .. extra
      end
      if type(e.id) == "number" and not cacheado then esperando[e.id] = true end
      if planificando then
        -- rc3 (RC2-REAL-003): nombre con su calidad; detrás o debajo, el tipo de objetivo (con color propio), el tipo de
        -- arma, el nivel requerido, si está sin comprobar y si ya lo tienes. Lo largo va en el tooltip.
        fila.ilvl = S._ilvl
        local partes = { EtiquetaObjetivo(e, ctx) }
        if v.tipo then partes[#partes + 1] = GRIS .. L(v.tipo) .. "|r" end
        -- nivel requerido: solo el que aún no tienes, en rojo (el que ya cumples lo da el tooltip del cliente)
        local nr
        if e.equipableAhora == false and type(e.nivelRequerido) == "number" then nr = e.nivelRequerido
        elseif e.a01 and nivelMin and ctx.nivel and nivelMin > ctx.nivel then nr = nivelMin end
        if nr then partes[#partes + 1] = "|cffff7070" .. L"niv." .. " " .. nr .. "|r" end
        if e.restricciones == "sin_comprobar" then partes[#partes + 1] = GRIS .. L"sin comprobar" .. "|r" end
        if tengo then partes[#partes + 1] = tengo end
        fila.l1, fila.l2 = nombreFila, table.concat(partes, GRIS .. " · |r")
        fila.nombre:SetText(fila.l1 .. GRIS .. "  ·  |r" .. fila.l2)
      else
        fila.nombre:SetText(nombreFila .. extra)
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
      if planificando then
        alto = ALTO_PLAN
        local l1, l2 = rawget(fila, "l1"), rawget(fila, "l2")
        if l1 and libre > 0 and AnchoTexto(fila.nombre) > libre then
          fila.nombre:SetText(l1)
          fila.info:SetText(l2)
          fila.info:Show()
          alto = ALTO_PLAN_DOS
        else
          fila.info:Hide()
        end
        fila.ranura:SetPoint("TOPLEFT", fila, "TOPLEFT", 0, -3)
        fila.nombre:SetPoint("TOPLEFT", fila.ranura, "TOPRIGHT", 4, 0)
      else
        fila.info:Hide()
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
      nota = (nota and (nota .. " ") or "") .. L"«Sin objetivo disponible»: el catálogo aún no recomienda nada para esa ranura; no se refiere a lo que llevas puesto."
    end
    if estadosVacias.sinmejora then
      nota = (nota and (nota .. " ") or "") .. L"«Sin mejora encontrada»: hay candidatos, pero ninguno mejora lo que llevas según el comparador."
    end
  end
  -- rc2 (Q05/Q06): qué filtros están activos y si dejan la lista vacía
  if res.estado == "ok" and (R.FiltroRanura() or R.SoloPendientes()) then
    local t = (#vista == 0) and L"Sin objetivos con los filtros activos." or L"Filtros activos: la lista no muestra todo."
    nota = t .. (nota and (" " .. nota) or "")
  end
  if fria then
    nota = L"Cargando datos de objetos del cliente: las ranuras se completan solas al llegar." .. (nota and (" " .. nota) or "")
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
  return h + 6
end

-- Lo que hay que repintar si cambian especialización o nivel (la pestaña ya se refresca con sus propios eventos)
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "GET_ITEM_INFO_RECEIVED" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
local diferido = false
ev:SetScript("OnEvent", function(_, evento, id)
  if evento == "GET_ITEM_INFO_RECEIVED" then   -- solo si es un objeto de las filas que aún no tenía nombre
    if type(id) ~= "number" or not esperando[id] then
      -- Planificación pendiente por caché fría: UN repintado diferido (medio segundo), nunca uno por objeto.
      if planReintento and not diferido and C_Timer and C_Timer.After then
        diferido = true
        C_Timer.After(0.5, function() diferido = false; if planReintento then Repintar() end end)
      end
      return
    end
    esperando[id] = nil
  end
  Repintar()
end)

------------------------------------------------------------------------
-- Inglés
------------------------------------------------------------------------
if GL.AnadirIngles then
  GL.AnadirIngles({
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
