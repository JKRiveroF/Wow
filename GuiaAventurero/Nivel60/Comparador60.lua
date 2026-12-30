-- Nivel60/Comparador60.lua (10.1.0 · Alpha 10, A01): comparador de equipo antes de banda al nivel 60.
-- Compara los candidatos PROVISIONALES de la guía (Nivel60/DatosEquipo60.lua, A01 R10) con lo que llevas,
-- con el comparador que ya existe (GL.BotinUtil → GL.EquipoUtil: elegibilidad, requisitos, configuración de
-- manos, unicidad y pesos de tu especialización). Añade lo que pide el contrato A01 sin tocar archivos compartidos:
--   · Conjuntos (A01-022/058): si la pieza nueva o la que sale pertenecen a un conjunto, la bonificación no está
--     valorada → «comparación parcial». Si el cliente no dice si hay conjunto, se avisa como dato sin confirmar.
--   · Encantamientos (A01-059/T11): la pieza nueva no hereda el encantamiento de la que llevas; se avisa.
--   · Anillos y abalorios (A01-055/T14): se compara con la peor de las dos; no se evalúan parejas.
--   · Golpe (A01-057/T13): el valor es lineal, sin límite verificado en Forever; se avisa.
-- Resultado por objeto: «mejora» (orientativa), «no» (no mejora), «parcial», «pendiente» (sin cargar), «noaplica»
-- o «desconocido». Nunca «BiS»: los candidatos no están certificados y el botín de banda no está verificado.
-- Caché solo de resultados firmes (el resumen, 5 s como mucho); se vacía al cambiar equipo, nivel, talentos o especialización (A01-T17).
-- Sin ventanas nuevas: una fila en la tarjeta «NIVEL 60 · PERSONAJE». Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local L = GL.L
local C = GL.colores
local N = GL.N60
local M = {}
N.Comparador = M
local GRIS = "|cff8a8d99"

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if r[1] then return unpack(r, 2, 20) end
  return nil
end
local function IdValido(v) return type(v) == "number" and v == v and v >= 1 and v < 2^31 and v % 1 == 0 end
-- E-R28: reimplementación de requisitos documentados E-R02–05.
-- No equivale al código histórico perdido.
local function Clase() local _, c = Seguro(UnitClass, "player"); return type(c) == "string" and c or nil end

M.FAMILIAS = { cabeza = "Cabeza", cuello = "Cuello", hombros = "Hombros", espalda = "Espalda", pecho = "Pecho", munecas = "Muñecas",
  manos = "Manos", cintura = "Cintura", piernas = "Piernas", pies = "Pies", anillo = "Anillo", abalorio = "Abalorio",
  principal = "Mano principal", secundaria = "Mano secundaria", distancia = "Arma a distancia" }

function M.Especializacion()
  local modulo = GL.EspEnUso and GL.EspEnUso()   -- 10.2.4: la elegida en Equipo JcE o JcJ, solo mientras se pinta
  if modulo then return modulo end
  local db = GuiaAventureroDB
  local e = type(db) == "table" and db.especializacion or nil
  return type(e) == "string" and e ~= "" and e or nil
end

-- Candidatos de tu clase y especialización: tabla por familia o nil y el motivo
function M.Candidatos()
  local datos = N.EQUIPO60
  if type(datos) ~= "table" then return nil, "sindatos" end
  local clase = Clase()
  if not clase then return nil, "clase" end
  local esp = M.Especializacion()
  if not esp then return nil, "especializacion" end
  local t = datos[clase] and datos[clase][esp]
  if type(t) ~= "table" then return nil, "sindatos" end
  return t
end

-- true / false / nil: ¿el objeto pertenece a un conjunto? (setID de GetItemInfo, si el cliente lo da)
local function Conjunto(enlace)
  if type(enlace) ~= "string" or enlace == "" then return nil end
  local function leer(f)
    if type(f) ~= "function" then return nil end
    local r = { pcall(f, enlace) }
    if not r[1] or type(r[2]) ~= "string" then return nil end
    local setID = r[17]   -- 16.º valor de retorno; nil no acredita ausencia
    if type(issecretvalue) == "function" then
      local ok, secreto = pcall(issecretvalue, setID)
      if not ok or secreto ~= false then return nil end
    end
    if type(setID) == "number" and setID >= 0 and setID < 2^31 and setID % 1 == 0 then return setID > 0 end
  end
  local moderna = C_Item and C_Item.GetItemInfo
  local v = leer(moderna)
  if v ~= nil then return v end
  if GetItemInfo ~= moderna then return leer(GetItemInfo) end
end
M.Conjunto = Conjunto
-- id del encantamiento de un enlace (0 sin encantar, nil si no se puede leer)
local function Encantamiento(enlace)
  if type(enlace) ~= "string" then return nil end
  local e = enlace:match("item:%-?%d+:(%-?%d*)")
  if e == nil then return nil end
  return tonumber(e) or 0
end
M.Encantamiento = Encantamiento

-- Contexto: especialización elegida y su configuración; si cambia, la caché no vale (A01-T17)
local cache, contexto = {}, nil
local guardadas = {}   -- 10.2.4: la caché de cada contexto (JcE y JcJ pueden usar especializaciones distintas); como mucho tres
local function Ahora() local t = Seguro(GetTime); return type(t) == "number" and t == t and t >= 0 and t < math.huge and t or nil end
-- Firma por contenido, no sólo identidad: cambios in situ de pesos y perfil.
-- Sólo campos usados en Misiones.lua/Botin.lua. Orden estable; sin depender de pares.
local function Firma(v, visitados)
  local t = type(v)
  if t == "nil" then return "n" end
  if t == "boolean" then return v and "b1" or "b0" end
  if t == "number" then return "d" .. string.format("%.17g", v) end
  if t == "string" then return "s" .. #v .. ":" .. v end
  if t ~= "table" then return t .. ":" .. tostring(v) end
  visitados = visitados or {}
  if visitados[v] then return "ciclo" end
  visitados[v] = true
  local partes = {}
  for k, valor in pairs(v) do
    partes[#partes+1] = Firma(k, visitados) .. "=" .. Firma(valor, visitados)
  end
  table.sort(partes)
  visitados[v] = nil
  local r = {}
  for _, parte in ipairs(partes) do r[#r+1] = #parte .. ":" .. parte end
  return "t" .. table.concat(r)
end
local function Faccion()
  local f = Seguro(UnitFactionGroup, "player")
  if f == "Alliance" or f == "Horde" then return f end
  return nil
end
local function Contexto()
  local db = GuiaAventureroDB
  if type(db) ~= "table" then db = {} end
  local equipo = GL.EquipoEnUso and GL.EquipoEnUso() or GL.RUTA and GL.RUTA.equipo
  local perfil = type(equipo) == "table" and equipo or {}
  return Firma({clase=Clase(), especializacion=M.Especializacion(),
    ignorar=db.especializacionIgnorar, faccion=Faccion(), nivel=Seguro(UnitLevel,"player"),
    doble=Seguro(CanDualWield), identidad=tostring(equipo), pesos=perfil.pesos,
    dosManos=perfil.dosManos, dobleArma=perfil.dobleArma, armadura=perfil.armadura,
    armas=perfil.armas, nivelArmadura=perfil.nivelArmadura})
end
local function Vigente()
  local c = Contexto()
  if c == contexto then return end
  if contexto then
    for i = #guardadas, 1, -1 do if guardadas[i].clave == contexto then table.remove(guardadas, i) end end
    table.insert(guardadas, 1, { clave = contexto, cache = cache, resumen = M._resumen, t = M._resumenT })
    guardadas[4] = nil
  end
  contexto, cache, M._resumen = c, {}, nil
  for _, g in ipairs(guardadas) do if g.clave == c then cache, M._resumen, M._resumenT = g.cache, g.resumen, g.t end end
end
function M.Olvidar() cache, guardadas = {}, {}; M._resumen = nil end

-- Identidad: admite enlaces del cliente y cadenas item:<ID> usadas por R60.
local function IdEnlace(enlace)
  if type(enlace) ~= "string" then return nil end
  local raw = enlace:match("^item:(%d+)$") or enlace:match("^item:(%d+):")
    or enlace:match("|Hitem:(%d+):") or enlace:match("|Hitem:(%d+)|h")
  local id = tonumber(raw)
  if IdValido(id) then return id end
  return nil
end
local function PiezasValidas(piezas)
  if type(piezas) ~= "table" then return false end
  local n, maximo = 0, 0
  for k,v in pairs(piezas) do
    if not IdValido(k) or k > 2 or not IdEnlace(v) then return false end
    n = n+1; if k > maximo then maximo=k end
  end
  return n == maximo
end
-- E-R24: sellos de intercambio/mejora no equipables. Inventario contrastado por ID.
local sellosNoEquipables = {
  [275229] = true, [275238] = true, [275239] = true, [275240] = true,
  [275241] = true, [275242] = true, [275243] = true, [275244] = true,
  [279024] = true, [279025] = true, [279026] = true, [279028] = true,
  [279029] = true, [279030] = true, [279031] = true, [279032] = true,
  [279033] = true, [279034] = true, [279035] = true, [279036] = true,
  [279037] = true, [279038] = true, [279039] = true, [279040] = true,
  [279041] = true, [279042] = true,
}
-- Restricciones conocidas cuya valoración combinada no está implementada:
-- Artisan's Tier (5 variantes investigadas), anillos de reputación de grupo único,
-- y abalorios de efecto contra bestias y grupo único. No se asigna puntuación inventada.
local requiereContexto = {
  [273902] = true, [273932] = true, [273933] = true, [273934] = true,
  [273935] = true, [275981] = true, [275982] = true, [275983] = true,
  [275984] = true, [278487] = true, [291869] = true,
}

local function Evaluar(id)
  if not IdValido(id) then return { estado = "desconocido" } end
  if sellosNoEquipables[id] then return { estado = "noaplica", motivos = { "noequipable" } } end
  local t, v = Ahora(), cache[id]
  if v and t and t >= v.t and t - v.t < 5 then return v.r end
  cache[id] = nil
  if type(GL.BotinUtil) ~= "function" then return { estado = "desconocido", motivos = { "comparacion" } } end
  local ok, util, mejor, peor, pendiente, aviso, comparado = pcall(GL.BotinUtil, id)
  if not ok then return { estado = "desconocido", motivos = { "comparacion" } } end
  local r = { motivos = {} }
  if pendiente == true then
    r.estado = "pendiente"
    if type(comparado) == "table" then r.equipoPendiente = comparado.pendientes end
  elseif type(util) ~= "boolean" then r.estado = "desconocido"; r.motivos[1] = "comparacion"
  elseif aviso then r.estado = (aviso == "parcial") and "parcial" or "desconocido"; r.motivos[1] = aviso
  elseif util == false then r.estado = "noaplica"
  elseif type(mejor) ~= "boolean" or type(peor) ~= "boolean" or (mejor and peor) then
    r.estado = "desconocido"; r.motivos[1] = "comparacion"
  elseif mejor == true then r.estado = "mejora"
  elseif mejor == false then r.estado = "no"
  else r.estado = "desconocido" end
  local piezas = type(comparado) == "table" and comparado.piezas or nil
  if type(comparado) == "table" and IdEnlace(comparado.enlace) == id and PiezasValidas(piezas) then
    r.enlace = comparado.enlace
    -- Una pieza saliente también puede perder un efecto o alterar un grupo único.
    local contextoEspecial = requiereContexto[id] == true
    for _, p in ipairs(piezas) do
      if requiereContexto[IdEnlace(p)] then contextoEspecial = true end
    end
    if contextoEspecial then
      r.motivos[#r.motivos + 1] = "contexto_especial"
      if r.estado == "mejora" or r.estado == "no" then r.estado = "parcial" end
    end
    -- Un conjunto solo cambia el veredicto si tira del otro lado: el de la pieza nueva no estropea una mejora, y el
    -- de la que llevas no salva a una pieza peor.
    local nuevo = Conjunto(comparado.enlace)
    local sets, setDuda = nuevo == true and r.estado ~= "mejora", nuevo == nil and r.estado ~= "mejora"
    for _, p in ipairs(piezas) do
      local s = Conjunto(p)
      if r.estado ~= "no" then if s then sets = true elseif s == nil then setDuda = true end end
      local e = Encantamiento(p)
      if e and e > 0 then r.encantada = true end
    end
    if sets then
      r.motivos[#r.motivos + 1] = "conjunto"
      if r.estado == "mejora" or r.estado == "no" then r.estado = "parcial" end
    elseif setDuda then
      r.conjuntoSinConfirmar = true
      if r.estado == "mejora" or r.estado == "no" then r.estado = "parcial" end
    end
  elseif r.estado == "mejora" or r.estado == "no" then
    r.estado = "desconocido"; r.motivos[#r.motivos + 1] = "comparacion"
  end
  -- solo los resultados firmes se guardan, hasta cinco segundos
  if t and (r.estado == "mejora" or r.estado == "no" or r.estado == "noaplica") then cache[id] = { r = r, t = t } end
  return r
end

function M.Evaluar(id)
  Vigente()
  return Evaluar(id)
end

-- Fuente de obtención de Nature's Cull: Horda (informe E-R03).
-- Sólo afecta sugerencias generales, no la posibilidad de llevar/comparar el objeto.
local function OrigenGeneral(id, faccion)
  -- El catálogo de investigación nunca acredita acceso. Evita presentar como pre-banda
  -- los indicios de banda, sellos, canje o PvP aún sin requisitos confirmados.
  local motores = N.MotoresEquipo
  local autoridad = motores and motores.CatalogoAcreditado60
  if autoridad and autoridad.BloqueoPrebanda(motores.IndiceInvestigacion60,id) then return false end
  -- 10.2.0-alpha1 (E03.C3/E04.C2): vías por ID; descarta las de banda y las del otro bando. Segundo valor: el motivo.
  local rutas = motores and motores.RutasEquipo60
  if rutas then
    local r = rutas.Resolver(id, { faccion = faccion, sinBanda = true })
    if r.estado == "bloqueada" then return false, r.motivo end
    if r.motivo == "bando" then return nil end
    if r.estado ~= "desconocida" then return true end
  end
  if id ~= 281588 then return true end
  if faccion == "Horde" then return true end
  if faccion == "Alliance" then return false end
  return nil
end
M.OrigenGeneral = OrigenGeneral   -- 10.1.0 planificación: mismo criterio para los candidatos A01 que se muestran sin comparar

-- Resumen de los candidatos generales de tu especialización, familia por familia
function M.Resumen()
  Vigente()
  local t = Ahora()
  if M._resumen and t and M._resumenT and t >= M._resumenT and t - M._resumenT < 5 then return M._resumen end
  local cand, motivo = M.Candidatos()
  if not cand then return { estado = motivo or "sindatos" } end
  local orden = N.EQUIPO60.orden
  local faccion = Faccion()
  local r = { estado = "ok", familias = 0, mejoras = 0, parciales = 0, pendientes = 0, dudas = 0, lista = {}, porFamilia = {} }
  for _, fam in ipairs(orden) do
    local f = cand[fam]
    if type(f) == "table" and type(f.g) == "table" and #f.g > 0 then
      r.familias = r.familias + 1
      local mejor, hayParcial, hayPendiente, hayDuda
      local evaluados = 0
      for _, id in ipairs(f.g) do
        local origen = OrigenGeneral(id, faccion)
        if origen == nil then hayDuda = true
        elseif origen then
          evaluados = evaluados + 1
          local v = Evaluar(id)
          if v.estado == "mejora" and not mejor then mejor = { id = id, familia = fam, r = v }
          elseif v.estado == "parcial" then hayParcial = true
          elseif v.estado == "pendiente" then
            hayPendiente = true
            for equipoID in pairs(v.equipoPendiente or {}) do
              r.equipoPendiente = r.equipoPendiente or {}
              r.equipoPendiente[equipoID] = true
            end
          elseif v.estado == "desconocido" then hayDuda = true end
        end
      end
      if mejor then r.mejoras = r.mejoras + 1; r.lista[#r.lista + 1] = mejor end
      -- 10.1.0: estado por familia para la pestaña (solo informa; la comparación no cambia)
      if evaluados > 0 or hayDuda then
        r.porFamilia[fam] = mejor and "mejora" or (hayPendiente and "cargando")
          or ((hayParcial or hayDuda) and "parcial") or "sinmejora"
      end
      if hayParcial then r.parciales = r.parciales + 1 end
      if hayPendiente then r.pendientes = r.pendientes + 1 end
      if hayDuda then r.dudas = r.dudas + 1 end
    end
  end
  r.siguiente = r.lista[1]
  M._resumen, M._resumenT = r, t
  return r
end

-- Último resumen calculado, sin recalcular (cero consultas): para rotular las ranuras de Equipo JcE
function M.UltimoResumen() return M._resumen end

local function Nombre(id)
  local n = Seguro(GL.NombreObjetoCliente or GetItemInfo, id)   -- 10.2.4 (EQ-REAL-001)
  return type(n) == "string" and n or (L"Objeto " .. tostring(id))
end

-- Fila para la tarjeta de personaje (la llama Personaje.lua si este módulo está cargado)
function M.Fila(Abrir)
  local s = M.Resumen()
  local fila = { etiqueta = L"PRE-BANDA", boton = L"Ver", accion = GL.AbrirEquipo103 and function() GL.AbrirEquipo103("plan") end or nil }
  if s.estado == "especializacion" then
    fila.texto = GRIS .. L"Elige tu especialización para comparar los candidatos (/ga especializacion)." .. "|r"
  elseif s.estado ~= "ok" then
    fila.texto = GRIS .. L"Sin candidatos de equipo para tu especialización en la guía." .. "|r"
  else
    local t
    if s.mejoras > 0 then
      t = C.AMARILLO .. s.mejoras .. L" ranuras con mejora orientativa" .. C.FIN
    elseif s.parciales == 0 and s.pendientes == 0 and s.dudas == 0 then
      t = C.VERDE .. L"Ningún candidato mejora lo que llevas" .. C.FIN
    else
      t = L"Ninguna mejora confirmada"
    end
    t = t .. GRIS .. " (" .. s.familias .. L" ranuras con candidatos provisionales)|r"
    local extra = {}
    if s.parciales > 0 then extra[#extra + 1] = s.parciales .. L" con comparación parcial" end
    if s.pendientes > 0 then extra[#extra + 1] = s.pendientes .. L" sin cargar" end
    if s.dudas > 0 then extra[#extra + 1] = s.dudas .. L" sin comparar" end
    if #extra > 0 then t = t .. GRIS .. " · " .. table.concat(extra, ", ") .. "|r" end
    local sig = s.siguiente
    if sig then
      t = t .. GRIS .. L" · siguiente: |r" .. Nombre(sig.id) .. GRIS .. " (" .. L(M.FAMILIAS[sig.familia] or sig.familia) .. ")|r"
      local notas = {}
      if sig.r.encantada then notas[#notas + 1] = L"pierdes el encantamiento de la pieza que llevas" end
      if sig.familia == "anillo" or sig.familia == "abalorio" then notas[#notas + 1] = L"se compara con la peor de las dos" end
      if sig.r.conjuntoSinConfirmar then notas[#notas + 1] = L"conjunto sin confirmar" end
      if #notas > 0 then t = t .. GRIS .. " · " .. table.concat(notas, ", ") .. "|r" end
      fila.boton2 = L"Fijar"
      fila.accion2 = function() if N.Obj and N.Obj.Anadir then N.Obj.Anadir({ tipo = "objeto", id = sig.id }, true) end end
      fila.ayuda2 = L"Fija como objetivo: " .. Nombre(sig.id)
    end
    t = t .. "\n" .. GRIS .. L"Candidatos sin certificar; no es una lista BiS. Botín de banda sin verificar en Forever." .. "|r"
    fila.texto = t
  end
  return fila
end

-- La caché se vacía con el equipo, el nivel, los talentos o la llegada de datos de objetos
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_TALENT_UPDATE",
  "CHARACTER_POINTS_CHANGED", "ACTIVE_TALENT_GROUP_CHANGED" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
-- E-R02: carga correcta de candidato general invalida resumen existente.
if GL.EventoOpcional then GL.EventoOpcional(ev, "GET_ITEM_INFO_RECEIVED")
else pcall(ev.RegisterEvent, ev, "GET_ITEM_INFO_RECEIVED") end
ev:SetScript("OnEvent", function(_, evento, id, exito)
  if evento ~= "GET_ITEM_INFO_RECEIVED" then M.Olvidar(); return end
  if exito ~= true or not IdValido(id) then return end
  for _, g in ipairs(guardadas) do g.cache[id], g.resumen = nil, nil end
  if M._resumen and M._resumen.equipoPendiente and M._resumen.equipoPendiente[id] then
    M._resumen = nil
  end
  local cand = M.Candidatos()
  if type(cand) ~= "table" then return end
  for _, f in pairs(cand) do
    if type(f) == "table" and type(f.g) == "table" then
      for _, candidato in ipairs(f.g) do
        if candidato == id then cache[id] = nil; M._resumen = nil; return end
      end
    end
  end
end)
