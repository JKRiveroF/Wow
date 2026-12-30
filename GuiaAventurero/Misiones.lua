-- Misiones.lua: acepta y entrega solas las misiones de la guía y recomienda la recompensa. Creado por JKRiveroF.
-- Solo toca misiones que están en la ruta. Con Mayús pulsada al hablar con el PNJ no hace nada.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L

local aceptar, entregar = {}, {}      -- misiones de la ruta: las que se recogen y las que se entregan
local marca                           -- marca sobre la recompensa recomendada
local revisionDialogo = 0
local opcionesAbiertas
local rutaPreparada
local accionesMision, accionesSaludo = {}, {}
local ultimoAviso

local function DB() return GuiaAventureroDB end

local function PrepararMisiones()
  opcionesAbiertas = nil
  revisionDialogo = revisionDialogo + 1
  if marca then marca:Hide() end
  rutaPreparada = nil
  accionesMision, accionesSaludo, ultimoAviso = {}, {}, nil
  aceptar, entregar = {}, {}
  local secciones = GL.RUTA and GL.RUTA.secciones or {}
  for i = 1, #secciones do
    local pasos = secciones[i].pasos
    for j = 1, #pasos do
      local wp = pasos[j].wp or {}
      for k = 1, #wp do
        local d = wp[k]
        if d.q and d.a == "A" then aceptar[d.q] = pasos[j] end
        if d.q and d.a == "T" then entregar[d.q] = true end
      end
    end
  end
  rutaPreparada = GL.RUTA
end

local function Activo()
  -- R55. Conservar la preferencia del usuario para las otras rutas y el nivel 60.
  if GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() then return false end
  if not GL.RUTA or rutaPreparada ~= GL.RUTA then return false end
  if not DB() or DB().autoMisiones == false then return false end
  if not GL.PersonajeVivoR14() or not GL.AccionProtegidaPermitidaR13() then return false end
  if GL.QuestieConvivencia976 and GL.QuestieConvivencia976() then return false end
  if IsShiftKeyDown and IsShiftKeyDown() then return false end
  return true
end

-- Registrar antes de llamar a la API: puede disparar otro evento de forma síncrona.
-- Si el juego rechaza la acción, se deja el diálogo al jugador hasta que lo cierre.
local function UnaVez(registro, accion, q, f, ...)
  if not Activo() or type(f) ~= "function" then return end
  local clave = accion .. ":" .. tostring(q)
  if registro[clave] then return end
  registro[clave] = true
  f(...)
end

local function MisionDelDialogo()
  if not GetQuestID then return nil end
  local q = GL.Seguro(GetQuestID())
  if type(q) ~= "number" or q <= 0 or q >= math.huge or q ~= math.floor(q) then return nil end
  return q
end

local function Completa(q)
  return GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete, q) == true
end

------------------------------------------------------------------------
-- Recompensa recomendada
------------------------------------------------------------------------
-- Ranuras del equipo donde iría cada tipo de objeto (anillos y abalorios: se compara con el peor de los dos).
local RANURAS = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_BODY = { 4 },
  INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 },
  INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 },
  INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16 }, INVTYPE_2HWEAPON = { 16 },
  INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_HOLDABLE = { 17 },
  INVTYPE_SHIELD = { 17 }, INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 },
  INVTYPE_RELIC = { 18 },
}

local function Publico(v)
  return not (issecretvalue and issecretvalue(v))
end
local function Numero(v)
  return Publico(v) and type(v) == "number" and v > -math.huge and v < math.huge
end
local function Texto(v)
  return Publico(v) and type(v) == "string" and v ~= ""
end
local function LeerInfo(f, objeto)
  if type(f) ~= "function" then return nil end
  local ok, nombre, enlace, calidad, nivel, nivelReq, _, nombreSubclase, _, ranura, _, precio, clase, subclase, _, _, setID = pcall(f, objeto)
  if not ok or not Texto(nombre) or not Publico(ranura) or type(ranura) ~= "string" or not Numero(nivelReq) or nivelReq < 0
      or not Numero(clase) or not Numero(subclase) then return nil end
  if not Texto(enlace) then
    if not Texto(objeto) then return nil end
    enlace = objeto
  end
  -- Conservar la variante solicitada aunque GetItemInfo devuelva el enlace base.
  local pedido = Numero(objeto) and objeto or Texto(objeto) and tonumber(objeto:match("item:(%d+)") or objeto)
  if pedido and pedido ~= tonumber(enlace:match("item:(%d+)") or enlace) then return nil end
  if Texto(objeto) and objeto:match("item:%d+:") then
    enlace = objeto
  end
  return { nombre = nombre, enlace = enlace, ranura = ranura, conjunto = Numero(setID) and setID > 0, idConjunto = Numero(setID) and setID > 0 and setID or nil, precio = Numero(precio) and precio >= 0 and precio or 0,
    precioConocido = Numero(precio) and precio >= 0, calidad = Numero(calidad) and calidad or nil,
    clase = clase, subclase = subclase, nombreSubclase = Texto(nombreSubclase) and nombreSubclase or nil, nivelReq = nivelReq, nivel = Numero(nivel) and nivel >= 0 and nivel or nil }
end
local function InfoObjeto(objeto)
  if not Publico(objeto) or not objeto then return nil end
  local f = C_Item and C_Item.GetItemInfo
  return LeerInfo(f, objeto) or (GetItemInfo ~= f and LeerInfo(GetItemInfo, objeto) or nil)
end
local function LeerStats(f, enlace)
  if type(f) ~= "function" then return nil end
  local ok, t = pcall(f, enlace)
  if not ok or not Publico(t) or type(t) ~= "table" or next(t) == nil then return nil end
  local parcial
  for k, v in pairs(t) do
    if not Texto(k) or not Numero(v) then
      parcial = {}
      for clave, valor in pairs(t) do
        if Texto(clave) and Numero(valor) then parcial[clave] = valor end
      end
      return nil, next(parcial) and parcial or nil
    end
  end
  return t
end
local function StatsCliente(enlace)
  if not Publico(enlace) or not enlace then return nil end
  local f = C_Item and C_Item.GetItemStats
  local completa, parcial = LeerStats(f, enlace)
  if completa then return completa end
  if GetItemStats ~= f then
    local antigua, resto = LeerStats(GetItemStats, enlace)
    if antigua then return antigua end
    parcial = parcial or resto
  end
  -- No mezclar respuestas de dos API. Los atributos recuperables solo informan.
  return parcial, true
end

local function Esta(lista, valor)
  for i = 1, #(lista or {}) do
    if lista[i] == valor then return true end
  end
  return false
end

-- Puedes llevarlo: armadura (clase 4) o arma (clase 2) de los tipos de la ruta; lo demás (bolsas, pociones) no cuenta.
-- equipo.nivelArmadura: tipos de armadura que se aprenden más tarde (la malla del chamán al 40).
-- equipo.dosManos: la ruta lleva arma de dos manos, así que escudos y objetos de la mano izquierda no sirven.
-- equipo.dobleArma: la ruta lleva un arma en cada mano (el pícaro): nada de armas de dos manos ni de objetos de la mano
-- izquierda que no son armas, y un arma de una mano se compara con la peor de las dos que llevas.
local MANO_IZQUIERDA = { INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true, INVTYPE_WEAPONOFFHAND = true }
local NO_DOBLE = { INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true, INVTYPE_2HWEAPON = true }
local DOS_MANOS_ARMA = { 16, 17 }

local function IdObjeto(enlace)
  if not Texto(enlace) then return nil end
  return tonumber(enlace:match("item:(%d+)")) or tonumber(enlace)
end
local function Encantamiento(enlace)
  local id = enlace:match("item:%d+:(%d*)")
  return id and (tonumber(id) or 0)
end

local function Limpiar(t)
  if not Texto(t) then return "" end
  return t:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("\194\160"," "):match("^%s*(.-)%s*$"):lower()
end

local function ColorRequisito(c)
  if type(c) == "table" and Numero(c.r) and Numero(c.g) and Numero(c.b) and c.b < 0.35 then
    if c.r >= 0.7 and c.g < 0.35 then return "rojo" end
    if c.g >= 0.7 and c.r < 0.35 then return "verde" end
  end
end

local function NivelEscrito(t)
  return t:match("^requires level (%d+)%.?$") or t:match("^requiere nivel (%d+)%.?$")
    or t:match("^necesitas ser de nivel (%d+)%.?$")
end

-- Una lectura por variante dentro de la comparación. No se guarda entre eventos.
local function DatosObjeto(info)
  if not info then return nil end
  if info.tooltip ~= nil then return info.tooltip or nil end
  info.tooltip = false
  local f = C_TooltipInfo and C_TooltipInfo.GetHyperlink
  if type(f) ~= "function" then return nil end
  local ok, d = pcall(f, info.enlace)
  if not ok or not Publico(d) or type(d) ~= "table" or not Publico(d.lines)
      or type(d.lines) ~= "table" or #d.lines < 1 then return nil end
  local id = IdObjeto(info.enlace)
  if not Publico(d.itemID) or (d.itemID and id and d.itemID ~= id) or not Publico(d.type)
      or not Publico(d.hyperlink) or (Texto(d.hyperlink) and id and IdObjeto(d.hyperlink) ~= id) then return nil end
  if d.type and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item and d.type ~= Enum.TooltipDataType.Item then return nil end
  if Texto(d.hyperlink) then
    -- El cliente puede cambiar el nivel de enlace. El encantamiento, en cambio,
    -- distingue dos variantes del mismo objeto (igual que en Comparador60).
    local a, b = Encantamiento(info.enlace), Encantamiento(d.hyperlink)
    if (a or 0) ~= (b or 0) then return nil end
  end
  -- Una sola normalización, incluidas las columnas derechas. No modificar
  -- la estructura del cliente ni considerar el título un atributo o requisito.
  local textos, colores, nivelVisible = {}, {}, 0
  for i, l in ipairs(d.lines) do
    if not Publico(l) or type(l) ~= "table" then return nil end
    for lado = 1, 2 do
      local t, color
      if lado == 1 then t, color = l.leftText, l.leftColor else t, color = l.rightText, l.rightColor end
      if not Publico(t) then return nil end
      if Texto(t) then
        if t == RETRIEVING_ITEM_INFO or t:find("Retrieving item",1,true) or t:find("Recuperando informaci",1,true) then return nil end
        if i > 1 then
          local limpio = Limpiar(t)
          if limpio ~= "" then
            textos[#textos+1] = limpio
            if Publico(color) then colores[#textos] = ColorRequisito(color) end
            local nivel = NivelEscrito(limpio)
            if nivel then nivelVisible = math.max(nivelVisible,tonumber(nivel)) end
          end
        end
      end
    end
  end
  -- Evitar retener los datos del cliente durante el barrido de mazmorras.
  info.tooltip, info.textos, info.colores = true, textos, colores
  info.tipoTooltip, info.nivelVisible = d.type, nivelVisible
  return true
end

local FACCION_ETIQUETA = {
  ["alliance only"]="Alliance", ["horde only"]="Horde", ["solo alianza"]="Alliance", ["solo horda"]="Horde",
  ["faction: alliance"]="Alliance", ["faction: horde"]="Horde", ["facción: alianza"]="Alliance", ["facción: horda"]="Horde",
}
local function FiguraEnLista(texto)
  local lista = texto:match("^classes:%s*(.+)") or texto:match("^clases:%s*(.+)")
  local fn = UnitClass
  if not lista then
    lista = texto:match("^races:%s*(.+)") or texto:match("^razas:%s*(.+)")
    fn = UnitRace
  end
  if not lista or type(fn) ~= "function" then return false end
  local ok, nombre = pcall(fn,"player")
  if not ok or not Texto(nombre) then return false end
  for x in lista:gmatch("[^,]+") do if Limpiar(x) == Limpiar(nombre) then return true end end
  return false
end

-- Los requisitos especiales se consultan sin abrir ni modificar el tooltip visible.
-- tolera (10.2.4, la búsqueda de JcJ): un «Requiere…» en rojo no descarta la pieza. En lo que se compra con honor o reputación
-- es el rango o la reputación que aún te falta; se devuelve su texto para decirlo.
local function RequisitosEspeciales(enlace, info, tolera)
  info = info or InfoObjeto(enlace)
  local datos = DatosObjeto(info)
  if not datos then return nil end
  local incierto, falta = false, nil
  local completas = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item ~= nil
    and info.tipoTooltip == Enum.TooltipDataType.Item and #info.textos > 0
  local subtipo = info.nombreSubclase and Limpiar(info.nombreSubclase)
  for i,t in ipairs(info.textos) do
    local color = info.colores[i]
    if t == subtipo and color == "rojo" then return false, t end
    local faccion = FACCION_ETIQUETA[t]
    if faccion then
      local ok, actual = pcall(UnitFactionGroup, "player")
      if ok and Publico(actual) and (actual == "Alliance" or actual == "Horde") then
        if actual ~= faccion then return false, t end
      else incierto = true end
    elseif info.nivelVisible > 0 and NivelEscrito(t) then
      -- NivelEquipo incorpora el máximo entre el texto y GetItemInfo.
      if color == "rojo" then incierto = true end
    elseif t:match("^specializations?:") or t:match("^especialización:") or t:match("^especializaciones:") then
      -- El plan de talentos de la guía no certifica una restricción del cliente.
      if color == "rojo" then return false, t, "especializacion" end
      if color ~= "verde" then incierto = true end
    elseif t:match("^requires%s") or t:match("^requirement%s") or t:match("^requiere%s") or t:match("^requisito%s")
        or t:match("^classes:") or t:match("^races:") or t:match("^clases:") or t:match("^razas:") then
      if color == "rojo" then
        if not tolera or t:match("^classes:") or t:match("^races:") or t:match("^clases:") or t:match("^razas:") then return false, t end
        falta = falta or t
      elseif color ~= "verde" and not FiguraEnLista(t) then incierto = true end
    end
  end
  if completas and not incierto then return true, falta end
end

-- Los perfiles de las rutas no incluyen la subclase 6 (escudos), aunque
-- Guerrero y Paladín disponen de talentos específicos de escudo en Forever.
-- Para las demás clases no ampliar competencias sin confirmación.
local function EscudoDeClase(info)
  if info.clase ~= 4 or info.subclase ~= 6 or info.ranura ~= "INVTYPE_SHIELD" then return false end
  if type(UnitClass) ~= "function" then return false end
  local ok, _, clase = pcall(UnitClass, "player")
  return ok and (clase == "WARRIOR" or clase == "PALADIN")
end

local function NivelEquipo(info, equipo)
  local requerido = math.max(info.nivelReq or 0,info.nivelVisible or 0)
  if info.clase == 4 then
    requerido = math.max(requerido, (equipo.nivelArmadura or {})[info.subclase] or 0)
  end
  return requerido
end

-- Algunas rutas enumeran solo las armas iniciales de la raza. Una ya equipada
-- acredita ese mismo subtipo, sin extender el permiso a otras armas de la clase.
local function YaUsaTipo(info)
  if type(GetInventoryItemLink) ~= "function" then return false end
  if info.clase ~= 2 and info.ranura ~= "INVTYPE_SHIELD" and info.ranura ~= "INVTYPE_RELIC" then return false end
  for slot = 16, 18 do
    local ok, e = pcall(GetInventoryItemLink, "player", slot)
    local i = ok and Texto(e) and InfoObjeto(e)
    if i and i.clase == info.clase and i.subclase == info.subclase then return true end
  end
  return false
end

local function Usable(info, equipo, nivelObjetivo, tolera)
  if not info or not equipo or not RANURAS[info.ranura or ""] then return false end
  local nivelJugador = nivelObjetivo or ((UnitLevel and UnitLevel("player")) or 1)
  if NivelEquipo(info, equipo) > nivelJugador then return false end
  if equipo.dosManos and MANO_IZQUIERDA[info.ranura or ""] then return false end
  if equipo.dobleArma and NO_DOBLE[info.ranura or ""] then return false end
  local permitido = (info.clase == 4 and (Esta(equipo.armadura, info.subclase) or EscudoDeClase(info)))
    or (info.clase == 2 and Esta(equipo.armas, info.subclase))
  if not permitido and not YaUsaTipo(info) then return false end
  -- R8: conservar el primer resultado para comparaciones provisionales de Equipo/Botin.
  -- El segundo distingue los requisitos confirmados de los que aún no se conocen.
  local requisitos, falta, restriccion = RequisitosEspeciales(info.enlace, info, tolera)
  if info.nivelVisible and info.nivelVisible > nivelJugador then return false end
  return requisitos ~= false, requisitos, restriccion, requisitos and falta or nil
end

-- Daño por segundo del arma: la varita (subclase 19) y las armas a distancia (arco 2, arma de fuego 3, arrojadiza 16
-- y ballesta 18) tienen su propio peso si la ruta lo trae (VARITA y DISTANCIA: el cazador, que vive de su arma a
-- distancia, y el pícaro, que casi no la usa); si no, cuentan como DPS.
local A_DISTANCIA = { [2] = true, [3] = true, [16] = true, [18] = true }

local DPS = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT"
local PODER, DANO, CURA = "ITEM_MOD_SPELL_POWER_SHORT", "ITEM_MOD_SPELL_DAMAGE_DONE_SHORT", "ITEM_MOD_HEALING_DONE_SHORT"
local ALIAS = {
  ITEM_MOD_DAMAGE_PER_SECOND = DPS, ITEM_MOD_ARMOR_SHORT = "RESISTANCE0_NAME",
  ITEM_MOD_SPELL_HEALING_DONE_SHORT = "ITEM_MOD_HEALING_DONE_SHORT",
}
local ATRIBUTOS = {
  strength="STRENGTH", fuerza="STRENGTH", agility="AGILITY", agilidad="AGILITY",
  stamina="STAMINA", aguante="STAMINA", intellect="INTELLECT", intelecto="INTELLECT",
  spirit="SPIRIT", ["espíritu"]="SPIRIT", ["attack power"]="ATTACK_POWER", ["poder de ataque"]="ATTACK_POWER",
}
local function AtributoEscrito(t)
  local valor, nombre = t:match("^%+(%d+) (.+)$")
  local clave = ATRIBUTOS[nombre]
  if clave then return "ITEM_MOD_"..clave.."_SHORT",tonumber(valor) end
end
local function DpsEscrito(t)
  local n = t:match("^%(?(%d+[.,]?%d*) damage per second%)?$")
    or t:match("^%(?(%d+[.,]?%d*) puntos de daño por segundo%)?$")
    or t:match("^%(?(%d+[.,]?%d*) p%. de daño por segundo%)?$")
    or t:match("^%(?(%d+[.,]?%d*) daño por segundo%)?$")
    or t:match("^%(?(%d+[.,]?%d*) dps%)?$")
  if n then return tonumber((n:gsub(",","."))) end
end
local function Estadisticas(enlace, info)
  info = info or InfoObjeto(enlace)
  if info and info.stats ~= nil then return info.stats or nil end
  local originales, parcial = StatsCliente(enlace)
  if not info then return originales end
  if parcial then info.incompleta = true end
  local stats = {}
  for k,v in pairs(originales or {}) do
    local clave = ALIAS[k] or k
    if originales[clave] and originales[clave] ~= v then info.conflicto = true end
    stats[clave] = originales[clave] or v
  end
  -- Solo números explícitos del propio enlace. No inferir el DPS por nivel,
  -- rareza ni velocidad, ni sustituir lo que ya ha declarado la API.
  if info.clase == 2 or info.clase == 4 then
    DatosObjeto(info)
    local bajo, alto, velocidad, mixto
    -- Con la pieza encantada, una línea que no cuadra es la del encantamiento, no una contradicción.
    local encantada = (Encantamiento(info.enlace) or 0) > 0
    for _, t in ipairs(info.textos or {}) do
      local clave, valor = AtributoEscrito(t)
      if clave and stats[clave] ~= valor and not encantada then
        -- El texto podría incluir un encantamiento. La lectura de la API tiene
        -- prioridad, y una diferencia sin explicar deja el dictamen abierto.
        if stats[clave] then info.conflicto = true else stats[clave],info.incompleta = valor,true end
      end
      if info.clase == 2 then
        -- Una sola pareja de extremos físicos y una velocidad en el enlace.
        -- Una segunda línea de daño o de velocidad impide atribuirla al arma.
        local a,b = t:match("^(%d+)%s*%-%s*(%d+) damage$")
        if not a then a,b = t:match("^(%d+)%s*%-%s*(%d+) daño$") end
        local v = t:match("^speed%s+([%d%.%,]+)$") or t:match("^velocidad%s+([%d%.%,]+)$")
        if a then
          if bajo then mixto = true end
          bajo, alto = tonumber(a), tonumber(b)
        elseif v then
          if velocidad then mixto = true end
          velocidad = tonumber((v:gsub(",",".")))
        elseif t:match("^%+?%d+%s*%-%s*%d+") then mixto = true end
        local d = DpsEscrito(t)
        if Numero(d) and d > 0 then
          if stats[DPS] and math.abs(stats[DPS] - d) > 0.051 then info.conflicto = true end
          stats[DPS] = stats[DPS] or d
        end
      else
        local arm = t:match("^(%d+) armor$") or t:match("^(%d+) de armadura$") or t:match("^(%d+) p%. de armadura$")
          or t:match("^armadura:?%s+(%d+)$") or t:match("^(%d+) armadura$")
        if arm then
          if stats.RESISTANCE0_NAME and stats.RESISTANCE0_NAME ~= tonumber(arm) then info.conflicto = true end
          stats.RESISTANCE0_NAME = stats.RESISTANCE0_NAME or tonumber(arm)
        end
      end
    end
    if not mixto and Numero(bajo) and Numero(alto) and Numero(velocidad)
        and bajo > 0 and alto >= bajo and velocidad > 0 then
      local calculado = (bajo + alto) / (2 * velocidad)
      if Numero(calculado) then
        info.dpsDerivado = calculado
        if stats[DPS] and math.abs(stats[DPS] - calculado) > 0.051 then info.conflicto = true end
      end
    end
  end
  if stats[PODER] and stats[DANO] and stats[PODER] ~= stats[DANO] then
    info.conflicto = true
  end
  -- Sin desglose no sabemos si la sanación incluye ya el poder con hechizos.
  -- Conservar las lecturas originales y no sumar componentes dudosos.
  if (stats[PODER] or 0) ~= 0 and (stats[CURA] or 0) ~= 0 then
    info.magia = true
    -- Si el propio texto da los dos números («hasta 184 p. la sanación y hasta 61 p. el daño»), ya no hay duda.
    for _, t in ipairs(info.textos or {}) do
      local cura, dano = GL._parejaMagica(t)
      if cura == stats[CURA] and dano == stats[PODER] and (not stats[DANO] or stats[DANO] == dano) then
        stats[DANO], stats[PODER], info.magia, info.conflicto = dano, nil, nil, nil
        break
      end
    end
  end

  if info.clase == 2 and (stats[DPS] or 0) <= 0 then info.sinDPS = true end
  info.stats = next(stats) and stats or false
  return info.stats or nil
end

-- El crítico y el golpe de los objetos de Forever valen para armas y hechizos: un perfil de lanzador solo trae el
-- peso «con hechizos», y sin esto un bastón con crítico no le sumaba nada. La pericia pesa como el golpe.
local OTRO_PESO = {
  ITEM_MOD_CRIT_RATING_SHORT = "ITEM_MOD_CRIT_SPELL_RATING_SHORT", ITEM_MOD_HIT_RATING_SHORT = "ITEM_MOD_HIT_SPELL_RATING_SHORT",
  ITEM_MOD_EXPERTISE_RATING_SHORT = "ITEM_MOD_HIT_RATING_SHORT",
}
local function PesoStat(pesos, clave)
  -- El poder con hechizos da a la vez daño y sanación: nunca vale menos que las dos cosas por separado.
  if clave == PODER then
    local v = math.max(pesos[PODER] or 0, (pesos[DANO] or 0) + (pesos[CURA] or 0))
    return v > 0 and v or nil
  end
  return pesos[clave] or (OTRO_PESO[clave] and pesos[OTRO_PESO[clave]])
end
local function PesoDPS(info, pesos)
  if info and info.clase == 2 and info.subclase == 19 then return pesos.VARITA or pesos.DPS or pesos[DPS] end
  if info and info.clase == 2 and A_DISTANCIA[info.subclase] then return pesos.DISTANCIA or pesos.DPS or pesos[DPS] end
  return pesos.DPS or pesos[DPS]
end
local function Puntuar(enlace, info, pesos)
  local total = 0
  info = info or InfoObjeto(enlace)
  if not info then return nil end
  local stats = Estadisticas(enlace, info)
  if not stats then return nil end
  -- Poder con hechizos y daño mágico pueden representar el mismo atributo.
  -- Solo deduplicar valores idénticos; si difieren, conservar la información.
  local duplicado = stats[PODER] and stats[PODER] == stats[DANO]
  for clave, valor in pairs(stats) do
    local peso = PesoStat(pesos, clave)
    if duplicado and clave == DANO then peso = nil end
    if info.magia and (clave == PODER or clave == CURA or clave == DANO) then peso = nil end
    if clave == DPS then peso = PesoDPS(info, pesos) end
    if peso and type(valor) == "number" then total = total + peso * valor end
  end
  return Numero(total) and total or nil
end

-- Un mismo umbral para tooltip, botín y recompensas. El porcentaje es de la
-- puntuación orientativa, no de DPS ni sanación real.
local function DiferenciaEquipo(nueva, anterior)
  if not Numero(nueva) or not Numero(anterior) then return nil end
  local d = nueva - anterior
  if not Numero(d) then return nil end
  if math.abs(d) <= 0.05 then return 0 end
  local pct = anterior > 0.05 and d / anterior * 100 or nil
  return d, Numero(pct) and pct or nil
end

-- Una API ausente, un error o una pieza aún sin enlace no son una ranura vacía.
local function EnlaceEquipado(slot)
  if type(GetInventoryItemLink) ~= "function" then return false end
  local ok, enlace = pcall(GetInventoryItemLink, "player", slot)
  if not ok or not Publico(enlace) then return false end
  if Texto(enlace) then return true, enlace end
  if enlace ~= nil then return false end
  if type(GetInventoryItemID) == "function" then
    local okID, id = pcall(GetInventoryItemID, "player", slot)
    if not okID or not Publico(id) or id ~= nil then return false end
  end
  return true, nil
end

local function PuntuacionEquipada(ranuras, pesos)
  local peor
  for i = 1, #ranuras do
    local ok, enlace = EnlaceEquipado(ranuras[i])
    if not ok then return nil end
    local valor = 0
    if enlace then
      local info = InfoObjeto(enlace)
      if not info then return nil end
      valor = Puntuar(enlace, info, pesos)
      if valor == nil then return nil end
    end
    if peor == nil or valor < peor then peor = valor end
  end
  return peor or 0
end

local function LimiteEquipo(info)
  if info.limite ~= nil then return info.limite or nil, info.maximo end
  local f = C_Item and C_Item.GetItemUniqueness
  info.limite = false
  if type(f) == "function" then
    local ok, categoria, maximo = pcall(f, info.enlace)
    if ok and Numero(categoria) and categoria > 0 and Numero(maximo) and maximo >= 1 then
      info.limite, info.maximo = categoria, maximo
      return categoria, maximo
    end
  end
  -- Solo comparar nombres de grupo explícitos del mismo cliente y la misma
  -- lectura. «Único» a secas es un límite de posesión.
  DatosObjeto(info)
  for _, texto in ipairs(info.textos or {}) do
    local t = texto:gsub("^Ú","ú"):gsub("^unique%-equipped","unique equipped"):gsub("^único%-equipado","único equipado")
    local grupo = t:match("^unique equipped:%s*(.+)") or t:match("^único equipado:%s*(.+)")
    if t == "unique equipped" or t == "único equipado" then
      local id = IdObjeto(info.enlace)
      if id then info.limite,info.maximo = "item:"..id,1 end
    elseif grupo then
      local nombre,n = grupo:match("^(.-)%s*%((%d+)%)$")
      if Texto(nombre) and tonumber(n) >= 1 then info.limite, info.maximo = "grupo:"..nombre,tonumber(n)
      else info.incompleta = true end
    end
  end
  return info.limite or nil, info.maximo
end

-- Un pasivo reconocido no añade puntos. Solo confirma una clave ya devuelta
-- por GetItemStats, sin convertir porcentajes a índices ni acumular dos veces.
local PASIVOS = {
  ["increases attack power by"]="ATTACK_POWER", ["aumenta el poder de ataque en"]="ATTACK_POWER",
  ["increases your critical strike rating by"]="CRIT_RATING", ["aumenta tu índice de golpe crítico en"]="CRIT_RATING",
  ["increases your hit rating by"]="HIT_RATING", ["aumenta tu índice de golpe en"]="HIT_RATING",
  ["increases your dodge rating by"]="DODGE_RATING", ["aumenta tu índice de esquivar en"]="DODGE_RATING",
  ["increases your parry rating by"]="PARRY_RATING", ["aumenta tu índice de parada en"]="PARRY_RATING",
  ["increases your shield block rating by"]="BLOCK_RATING", ["aumenta tu índice de bloqueo con escudo en"]="BLOCK_RATING",
  ["increases your defense rating by"]="DEFENSE_SKILL_RATING", ["aumenta tu índice de defensa en"]="DEFENSE_SKILL_RATING",
  ["increases damage and healing done by magical spells and effects by up to"]="SPELL_POWER",
  ["increases damage done by magical spells and effects by up to"]="SPELL_DAMAGE_DONE",
  ["increases healing done by spells and effects by up to"]="HEALING_DONE",
}
local function Pareja(t)
  t = t:gsub("%.$",""):gsub("^equip:%s*",""):gsub("^equipar:%s*",""):gsub("^al equipar:%s*","")
  local cura, dano = t:match("^increases healing done by up to (%d+) and damage done by up to (%d+) for all magical spells and effects$")
  if not cura then cura, dano = t:match("^increases healing done by spells and effects by up to (%d+) and damage done by up to (%d+)$") end
  if not cura then cura, dano = t:match("^aumenta hasta (%d+) p%. la sanación realizada y hasta (%d+) p%. el daño infligido con todos los hechizos y efectos mágicos$") end
  if cura then return tonumber(cura), tonumber(dano) end
end
GL._parejaMagica = Pareja   -- la necesita Estadisticas, que va más arriba
-- Forever escribe estos efectos en porcentaje («Mejora un 1.5% tu probabilidad de conseguir un golpe crítico») y la API
-- los da en índice (+21). El número no puede coincidir: basta con que el atributo esté entre los que ya se suman.
local PORCENTAJES = {
  { "critical strike", "CRIT_RATING", "CRIT_SPELL_RATING" }, { "golpe crítico", "CRIT_RATING", "CRIT_SPELL_RATING" },
  { "chance to hit", "HIT_RATING", "HIT_SPELL_RATING" }, { "hit chance", "HIT_RATING", "HIT_SPELL_RATING" },
  { "probabilidad de golpear", "HIT_RATING", "HIT_SPELL_RATING" }, { "probabilidad de golpe", "HIT_RATING", "HIT_SPELL_RATING" },
  { "probabilidad de impact", "HIT_RATING", "HIT_SPELL_RATING" }, { "probabilidad de acertar", "HIT_RATING", "HIT_SPELL_RATING" },
  { "expertise", "EXPERTISE_RATING" }, { "pericia", "EXPERTISE_RATING" }, { "dodged or parried", "EXPERTISE_RATING" },
  { "chance to dodge", "DODGE_RATING" }, { "probabilidad de esquivar", "DODGE_RATING" },
  { "chance to parry", "PARRY_RATING" }, { "probabilidad de parar", "PARRY_RATING" },
  { "chance to block", "BLOCK_RATING" }, { "probabilidad de bloquear", "BLOCK_RATING" },
  { "magical resistances", "SPELL_PENETRATION" }, { "resistencias mágicas", "SPELL_PENETRATION" }, { "resistencia mágica", "SPELL_PENETRATION" },
}
-- Palabras que convierten la frase en algo que solo pasa a veces: eso no está en los atributos.
local CONDICION = { " sec", " for %d", " when ", " while ", " during ", " areas", " doubled", " vs", " against", " undead", " chance on ", " on hit",
  " durante", " cuando ", " mientras ", " zonas", " duplica", " contra ", " no%-muert", " al golpear", " al lanzar", " al recibir", " %d+ s$", "[%.;]%s+%a" }
local function Porcentaje(t, stats)
  if not (t:match("^improves ") or t:match("^increases ") or t:match("^decreases ") or t:match("^reduces ") or t:match("^mejora ") or t:match("^aumenta ")
      or t:match("^disminuye ") or t:match("^reduce ")) or not t:find("%",1,true) then return nil end
  for _, c in ipairs(CONDICION) do if t:find(c) then return nil end end
  for _, p in ipairs(PORCENTAJES) do
    if t:find(p[1], 1, true) then
      for i = 2, #p do
        local clave = "ITEM_MOD_" .. p[i] .. "_SHORT"
        if (stats[clave] or 0) > 0 then return clave end
      end
      return nil
    end
  end
end
local function Pasivo(t)
  t = t:gsub("%.$","")
  local cura, dano = Pareja(t)
  if cura then return CURA, cura, dano end
  local poder = t:match("^aumenta hasta (%d+) p%. el daño infligido y la sanación realizada con hechizos y efectos mágicos$")
  if poder then return PODER, tonumber(poder) end
  local directa = t:match("^%+(%d+) healing power$")
  if directa then return CURA, tonumber(directa) end
  directa = t:match("^%+(%d+) spell damage$")
  if directa then return DANO, tonumber(directa) end
  local distancia = t:match("^%+(%d+) ranged attack power$") or t:match("^%+(%d+) poder de ataque a distancia$")
  if distancia then return "ITEM_MOD_RANGED_ATTACK_POWER_SHORT", tonumber(distancia) end
  local n = t:match("^%+%s*(%d+) attack power$") or t:match("^%+%s*(%d+) poder de ataque$")
  if n then return "ITEM_MOD_ATTACK_POWER_SHORT", tonumber(n) end
  n = t:match("^restores (%d+) mana per 5 sec$") or t:match("^restaura (%d+) p%. de maná cada 5 s$")
  if n then return "ITEM_MOD_MANA_REGENERATION_SHORT", tonumber(n) end
  local prefijo, valor = t:gsub(" p$",""):match("^(.-) (%d+)$")
  local clave = PASIVOS[prefijo]
  if clave then return "ITEM_MOD_"..clave.."_SHORT", tonumber(valor) end
end
local function EfectosSinPuntuar(info)
  if info.conjunto then return true end
  local encantada = (Encantamiento(info.enlace) or 0) > 0
  local abalorio = info.ranura == "INVTYPE_TRINKET"
  local vistos, confirmado
  DatosObjeto(info)
  for _,t in ipairs(info.textos or {}) do
    local efecto = t:match("^equip:%s*(.*)") or t:match("^equipar:%s*(.*)") or t:match("^al equipar:%s*(.*)") or t:match("^equipado:%s*(.*)")
    -- Incluir las líneas directas completas para que «Vs Undead», por ejemplo,
    -- impida tratar el daño condicional como aplicable a cualquier enemigo.
    if not efecto and not encantada and (t:match("^%+%d+ spell damage") or t:match("^%+%d+ healing power")) then efecto = t end
    local porcentaje = efecto and info.stats and Porcentaje(efecto:gsub("%.$",""), info.stats)
    if porcentaje then
      vistos = vistos or {}
      if vistos[porcentaje] then return true end
      vistos[porcentaje], confirmado = true, true
    elseif efecto then
      local clave, n, dano = Pasivo(efecto)
      if not clave or not info.stats or info.stats[clave] ~= n then return true end
      vistos = vistos or {}
      if vistos[clave] then return true end
      if dano then
        if vistos[DANO] or info.stats[DANO] ~= dano then return true end
        vistos[DANO] = true
      end
      vistos[clave], confirmado = true, true
    elseif t:match("^use:") or t:match("^chance on hit:") or t:match("^al usar:")
        or t:match("^uso:") or t:match("^usar:") or t:match("^on hit:") or t:match("^al golpear:")
        or t:match("^probabilidad al golpear:") or t:match("^%(%d+%)%s*set") or t:match("^%(%d+%)%s*conjunto")
        or t == "has an effect not listed here." or t == "this effect is doubled at night."
        or t == "this effect is doubled during the day." or t == "(not shown in game tooltip)"
        or t == "el efecto se duplica de día." or t == "el efecto se duplica de noche." then return true
    elseif abalorio then
      local clave,valor = AtributoEscrito(t)
      if clave and info.stats and info.stats[clave] == valor then confirmado = true end
    end
  end
  -- Un efecto confirmado que la rama no usa (sanación para un mago) vale cero, igual que un atributo sin peso. No es una duda.
  return abalorio and not confirmado
end

-- Solo las estadísticas contempladas por los perfiles existentes están clasificadas.
-- Una clave nueva del cliente no equivale a una estadística de valor cero.
local ESTADISTICAS_CONOCIDAS = {
  ITEM_MOD_STRENGTH_SHORT = true,
  ITEM_MOD_AGILITY_SHORT = true,
  ITEM_MOD_STAMINA_SHORT = true,
  ITEM_MOD_INTELLECT_SHORT = true,
  ITEM_MOD_SPIRIT_SHORT = true,
  RESISTANCE0_NAME = true,
  ITEM_MOD_DAMAGE_PER_SECOND_SHORT = true,
  ITEM_MOD_ATTACK_POWER_SHORT = true,
  ITEM_MOD_RANGED_ATTACK_POWER_SHORT = true,
  ITEM_MOD_CRIT_RATING_SHORT = true,
  ITEM_MOD_HIT_RATING_SHORT = true,
  ITEM_MOD_CRIT_SPELL_RATING_SHORT = true,
  ITEM_MOD_HIT_SPELL_RATING_SHORT = true,
  ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = true,
  ITEM_MOD_DODGE_RATING_SHORT = true,
  ITEM_MOD_MANA_REGENERATION_SHORT = true,
  ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = true,
  ITEM_MOD_SPELL_POWER_SHORT = true,
  ITEM_MOD_HEALING_DONE_SHORT = true,
  ITEM_MOD_PARRY_RATING_SHORT = true,
  ITEM_MOD_BLOCK_RATING_SHORT = true,
  ITEM_MOD_EXPERTISE_RATING_SHORT = true,
  ITEM_MOD_SPELL_PENETRATION_SHORT = true,
  RESISTANCE1_NAME = true, RESISTANCE2_NAME = true, RESISTANCE3_NAME = true, RESISTANCE4_NAME = true, RESISTANCE5_NAME = true, RESISTANCE6_NAME = true,
}
-- Frases que perjudican al que lleva la pieza: no se pueden dar por ganancia.
local PERJUDICA = { "damage taken", "damage you take", "reduces your", "decreases your", "daño recibido", "daño que recibes", "reduce tu", "disminuye tu" }
-- Dos clases de duda. «Dura»: los números de la pieza no son de fiar. «Efecto»: los números valen, y además trae algo
-- (un efecto, un conjunto) que no se puede medir. Un efecto solo suma a quien lo lleva, así que no tapa una mejora clara.
local function Duda(info)
  local stats = Estadisticas(info.enlace, info)
  if info.magia then return "dura", "magia" end
  if info.conflicto then return "dura", "conflicto" end
  if info.sinDPS then return "dura", "dps" end
  if info.ranura == "INVTYPE_RELIC" and not info.tooltip then return "dura", "reliquia" end
  if info.incompleta or not stats then return "dura" end
  if DatosObjeto(info) and #info.textos == 0 then return "dura" end
  if info.conjunto then return "efecto", "conjunto" end
  if EfectosSinPuntuar(info) then
    for _, t in ipairs(info.textos or {}) do
      for _, p in ipairs(PERJUDICA) do if t:find(p, 1, true) then return "dura" end end
    end
    return "efecto"
  end
end
local function Parcial(info)
  local stats = Estadisticas(info.enlace, info)
  if info.magia then return true, "magia" end
  if info.conflicto then return true, "conflicto" end
  if info.sinDPS then return true, "dps" end
  if info.conjunto then return true, "conjunto" end
  if info.ranura == "INVTYPE_RELIC" and not info.tooltip then return true, "reliquia" end
  if info.incompleta or not stats or EfectosSinPuntuar(info) then return true end
  local datos = DatosObjeto(info)
  if datos and #info.textos == 0 then return true end
  for clave, valor in pairs(stats) do
    if valor ~= 0 and not ESTADISTICAS_CONOCIDAS[clave] then return true, "desconocida" end
  end
  return false
end

-- Un atributo sin peso no resta valor. Si la pieza nueva no pierde ninguno de
-- ellos, la ganancia de los atributos valorados es un mínimo.
local function NoPierdeSinPeso(nuevas, viejas)
  for clave, valor in pairs(viejas) do
    if not ESTADISTICAS_CONOCIDAS[clave] and valor > (nuevas[clave] or 0) then return false end
  end
  for clave, valor in pairs(nuevas) do
    if not ESTADISTICAS_CONOCIDAS[clave] and valor < (viejas[clave] or 0) then return false end
  end
  return true
end

-- Una pieza dice «poder con hechizos» y la otra «daño» y «sanación»: es lo mismo escrito de dos formas. Se pasan las dos
-- a daño y sanación para que la diferencia salga como en el juego (+9 y +132), no como «+61, +184 y -52».
local function IgualarMagia(nuevas, viejas)
  local function Suelta(t) return (t[DANO] or 0) ~= 0 and t[DANO] ~= t[PODER] or (t[CURA] or 0) ~= 0 end
  if not (Suelta(nuevas) or Suelta(viejas)) or not (nuevas[PODER] or viejas[PODER]) then return nuevas, viejas end
  local function Pasar(t)
    if not t[PODER] then return t end
    local r = {}
    for k, v in pairs(t) do r[k] = v end
    r[PODER], r[DANO], r[CURA] = nil, (t[DANO] == t[PODER] and 0 or t[DANO] or 0) + t[PODER], (t[CURA] or 0) + t[PODER]
    return r
  end
  return Pasar(nuevas), Pasar(viejas)
end

local function ComparacionParcial(info, piezas)
  if Parcial(info) then return true end
  for _, e in ipairs(piezas or {}) do
    local i = InfoObjeto(e)
    if not i or Parcial(i) then return true end
  end
  return false
end

-- Contador y umbral del tooltip actual. No mirar inventario adicional ni sumar auras.
-- Se informa del posible cruce solo con una cabecera y una línea de umbral inequívocas.
local function Umbral(info, incremento)
  local n, total
  for _, t in ipairs(info.textos or {}) do
    local a,b = t:match("^.+ %((%d+)%s*/%s*(%d+)%)$")
    if a then
      if n then return nil end
      n,total = tonumber(a),tonumber(b)
    end
  end
  if not n or n+incremento<1 or n+incremento>total or total>19 then return nil end
  for _, t in ipairs(info.textos) do
    local k=t:match("^%((%d+)%)%s*set:") or t:match("^%((%d+)%)%s*conjunto:")
    if tonumber(k)==n+incremento then return n+incremento end
  end
end

-- Una ranura desconocida no equivale a una ranura vacía. Con varias opciones
-- se necesita el coste de todas las sustituciones legales antes de decidir.
local function CosteSustitucion(info, equipo, pesos)
  local tipo, ranuras = info.ranura, RANURAS[info.ranura]
  if not ranuras then return nil end
  local porRanura, pendientes = {}, {}
  local function Puesta(slot)
    if porRanura[slot] ~= nil then return porRanura[slot] end
    local ok, enlace = EnlaceEquipado(slot)
    local i = ok and enlace and InfoObjeto(enlace)
    if not ok or (enlace and not i) then
      local id = IdObjeto(enlace)
      if not id and type(GetInventoryItemID) == "function" then
        local bien, valor = pcall(GetInventoryItemID, "player", slot)
        if bien and Numero(valor) then id = valor end
      end
      if id then pendientes[id] = true end
      return nil
    end
    porRanura[slot] = i or false
    return porRanura[slot]
  end
  local function Esperar() return nil, nil, nil, "pendiente", pendientes end
  if MANO_IZQUIERDA[tipo] or (tipo == "INVTYPE_WEAPON" and not equipo.dosManos) then
    local ip = Puesta(16)
    if ip == nil then return Esperar() end
    local una = ip and ip.clase == 2 and (ip.ranura == "INVTYPE_WEAPON" or ip.ranura == "INVTYPE_WEAPONMAINHAND")
    local puede = una
    if una and info.clase == 2 then
      local izquierda = Puesta(17)
      if izquierda == nil then return Esperar() end
      local arma = izquierda and izquierda.clase == 2
      puede = arma
      if type(CanDualWield) == "function" then
        local ok, v = pcall(CanDualWield)
        if ok and Publico(v) and type(v) == "boolean" then puede = v end
      end
      if tipo == "INVTYPE_WEAPON" and puede and (equipo.dobleArma or arma or not izquierda) then ranuras = DOS_MANOS_ARMA end
    end
    if MANO_IZQUIERDA[tipo] and not puede then return nil, nil, nil, "manos" end
  end
  local categoria, maximo = LimiteEquipo(info)
  local nuevoEncanto = Encantamiento(info.enlace) or 0
  local candidato = IdObjeto(info.enlace)
  local mismoID = candidato and categoria == "item:"..candidato
  local function Coincide(slot)
    -- Para un límite por ID basta la identidad. No cargar estadísticas ni
    -- tooltips de otras ranuras solo para comprobar una segunda copia.
    if mismoID and type(GetInventoryItemID) == "function" then
      local bien, id = pcall(GetInventoryItemID, "player", slot)
      if bien and Numero(id) then return id == candidato end
    end
    local i = Puesta(slot)
    if not i then return i end
    if candidato and IdObjeto(i.enlace) == candidato then return true end
    if mismoID then return false end
    local grupo, cantidad = LimiteEquipo(i)
    if grupo == categoria then
      if cantidad ~= maximo then return nil end
      return true
    end
    -- Dos mecanismos de identificación incompatibles no acreditan grupos distintos.
    if grupo and type(grupo) ~= type(categoria) and grupo ~= "item:"..tostring(IdObjeto(i.enlace)) then return nil end
    if i.incompleta then return nil end
    if type(categoria) == "string" and not DatosObjeto(i) then
      local id = IdObjeto(i.enlace)
      if id then pendientes[id] = true end
      return nil
    end
    return false
  end
  local function RespetaLimite(destino)
    if not categoria then return true end
    local cantidad = 1
    for slot = 1, 19 do
      if slot ~= destino and not (tipo == "INVTYPE_2HWEAPON" and slot == 17) then
        local coincide = Coincide(slot)
        if coincide == nil then return nil end
        if coincide then cantidad = cantidad + 1 end
      end
    end
    return cantidad <= maximo
  end
  local mejor, destino, piezas, datos, firme
  local algunaParcial, algunaDura = false, false
  for _, r in ipairs(ranuras) do
    local legal = RespetaLimite(r)
    if legal == nil then return Esperar() end
    if legal then
      local enlaces, total, viejas, parcial = {}, 0, {}, false
      local motivo, sinNota, pierde, conserva, dpsAnterior, dura, efecto, encantada
      for slot = r, tipo == "INVTYPE_2HWEAPON" and 17 or r do
        local i = Puesta(slot)
        if i == nil then return Esperar() end
        if i then
          local valor = Puntuar(i.enlace, i, pesos)
          if valor == nil and DatosObjeto(i) and #i.textos > 0 and EfectosSinPuntuar(i) then
            -- Una activación sin atributos no tiene coste cero. Se puede
            -- comparar otra ranura legal que conserve este efecto.
            sinNota, parcial = true, true
            break
          end
          if valor == nil or (C_TooltipInfo and C_TooltipInfo.GetHyperlink and not DatosObjeto(i)) then
            local id = IdObjeto(i.enlace)
            if id then pendientes[id] = true end
            return Esperar()
          end
          local limitada, razon = Parcial(i)
          local clase, porque = Duda(i)
          parcial, motivo = parcial or limitada, motivo or porque or razon
          dura, efecto = dura or clase == "dura", efecto or clase == "efecto"
          if razon == "magia" then motivo = razon end
          -- La nueva pieza no hereda el encantamiento saliente. Un arma de
          -- dos manos tampoco conserva el de la secundaria aunque coincida el ID.
          if i.idConjunto and i.idConjunto == info.idConjunto then conserva = true end
          if i.idConjunto and i.idConjunto ~= info.idConjunto then pierde = Umbral(i,0) or pierde end
          if i.dpsDerivado and i.sinDPS then dpsAnterior = i.dpsDerivado end
          local encanto = Encantamiento(i.enlace) or 0
          if encanto > 0 and (slot ~= r or nuevoEncanto ~= encanto) then
            parcial, motivo, encantada = true, motivo or "encantamiento", true
          end
          enlaces[#enlaces+1] = i.enlace
          total = total + valor
          for k,v in pairs(i.stats) do viejas[k] = (viejas[k] or 0) + v end
        end
      end
      algunaParcial, algunaDura = algunaParcial or parcial, algunaDura or dura or sinNota
      if #ranuras > 1 and not parcial and (not firme or total < firme.coste) then
        firme = {coste=total, r=r, piezas=enlaces, viejas=viejas}
      end
      if not sinNota and (not mejor or total < mejor or (total == mejor and datos.parcial and not parcial)) then
        mejor, destino, piezas = total, r, enlaces
        datos = {viejas=viejas, parcial=parcial, motivo=motivo, pierde=pierde, conserva=conserva, dpsAnterior=dpsAnterior, dura=dura, efecto=efecto, encantada=encantada}
      end
    end
  end
  if not datos then return nil, nil, nil, algunaParcial and "parcial" or "limite" end
  -- Si la ranura más barata es incierta y la otra ya aporta una mejora,
  -- mostrar únicamente la ganancia contra la pieza que sí se puede valorar.
  if datos.parcial and firme then
    local dif = DiferenciaEquipo(Puntuar(info.enlace,info,pesos),firme.coste)
    if dif and dif > 0 then
      mejor, destino, piezas = firme.coste, firme.r, firme.piezas
      datos = {viejas=firme.viejas, parcial=false}
    end
  end
  datos.otraParcial, datos.otraDura = algunaParcial, algunaDura
  return mejor, destino, piezas, nil, nil, datos
end

-- Resultado común del tooltip, botín, recompensas y buscador de mejoras.
-- Si hay dos lecturas mágicas que se solapan se oculta incluso el subtotal.
local function CompararEquipo(info, equipo, nivel, tolera)
  local util, requisitos, restriccion, falta = Usable(info, equipo, nivel, tolera)
  local c = {util=util, requisitos=requisitos, enlace=info.enlace, restriccion=restriccion, falta=falta}
  if not util then return c end
  local pesos = equipo.pesos or {}
  local coste, r, piezas, aviso, pendientes, datos = CosteSustitucion(info, equipo, pesos)
  c.r, c.piezas, c.aviso, c.pendientes = r, piezas, aviso, pendientes
  if aviso then return c end
  local nota = Puntuar(info.enlace, info, pesos)
  if info.sinDPS then c.dpsDerivado = info.dpsDerivado end
  c.dif, c.pct = DiferenciaEquipo(nota, coste)
  if not c.dif then
    c.aviso = (c.dpsDerivado or EfectosSinPuntuar(info)) and "parcial" or "pendiente"
    return c
  end
  c.nuevas, c.viejas = IgualarMagia(info.stats, datos.viejas)
  c.pesoDPS = PesoDPS(info, pesos)
  c.pierde = datos.pierde
  if not datos.conserva and info.idConjunto then c.ganaUmbral = Umbral(info,1) end
  c.dpsAnterior = datos.dpsAnterior
  c.cambiaGolpe = c.nuevas.ITEM_MOD_HIT_RATING_SHORT ~= c.viejas.ITEM_MOD_HIT_RATING_SHORT
    or c.nuevas.ITEM_MOD_HIT_SPELL_RATING_SHORT ~= c.viejas.ITEM_MOD_HIT_SPELL_RATING_SHORT
  local parcial, motivo = Parcial(info)
  local duda = Duda(info)
  c.parcial = parcial or datos.parcial or (c.dif <= 0 and datos.otraParcial)
  c.motivo = motivo or datos.motivo
  if motivo == "magia" or datos.motivo == "magia" then
    c.motivo, c.aviso, c.dif, c.pct = "magia", "parcial", nil, nil
    return c
  end
  -- Dos ceros por falta de pesos no acreditan un empate entre objetos distintos.
  if nota == 0 and coste == 0 then
    for k,v in pairs(c.nuevas) do if v ~= c.viejas[k] then c.parcial = true end end
    for k,v in pairs(c.viejas) do if v ~= c.nuevas[k] then c.parcial = true end end
  end
  -- No deducir la variante por nombre ni sumar de nuevo su valor al de la API.
  local encantamiento = Encantamiento(info.enlace)
  if encantamiento == 1483 or encantamiento == 1504 then
    c.variante = encantamiento
    c.parcial, c.motivo = true, c.motivo or "encantamiento"
  end
  -- Los números de las dos piezas son de fiar: decidir quién gana aunque haya efectos que no se miden.
  if c.parcial and c.dif ~= 0 and duda ~= "dura" and not datos.dura and not c.variante then
    local conserva = NoPierdeSinPeso(c.nuevas, c.viejas)
    local da = duda == "efecto" or not NoPierdeSinPeso(c.viejas, c.nuevas)   -- la nueva trae algo sin medir
    local quita = datos.efecto or c.pierde or not conserva                    -- lo pierdes al cambiar
    if c.dif > 0 then
      c.sinEncantar = datos.encantada
      if quita then c.motivo = "pierde"
      else c.parcial, c.motivo, c.minimo = false, nil, da and true or nil end
    elseif not datos.encantada and not datos.otraDura then
      if da then c.motivo = "gana"
      else c.parcial, c.motivo = false, nil end
    end
  end
  if c.parcial then c.aviso = "parcial"
  elseif requisitos ~= true then c.aviso = "requisitos" end
  return c
end

-- Compartido por el diario y el diálogo: no elegir entre datos incompletos.
local function ElegirRecompensa(lista, equipo, pendientes)
  if not equipo or lista.incompleta then return nil, nil, true end
  local mejor, mejora, caro, precio = nil, 0, nil, -1
  local faltan, hayParcial, faltaPrecio = false, false, false
  local minimos = {}   -- mejoras que además traen un efecto sin medir: podrían valer más de lo que se calcula
  local function Esperar(enlace, ids)
    if not pendientes then return end
    if ids and next(ids) then
      for id in pairs(ids) do pendientes[id] = true end
    else
      local id = IdObjeto(enlace)
      if id then pendientes[id] = true end
    end
  end
  for i, r in ipairs(lista) do
    if r.elegir then
      local info = InfoObjeto(r.enlace)
      if not info then
        faltan = true
        Esperar(r.enlace)
      else
        local c = CompararEquipo(info, equipo)
        if c.util then
          if c.aviso == "pendiente" or c.requisitos ~= true then
            faltan = true
            if c.aviso == "pendiente" or not info.tooltip then Esperar(r.enlace, c.pendientes) end
          elseif c.aviso then hayParcial = true
          else
            if c.minimo then minimos[#minimos + 1] = i end
            if c.dif > mejora then mejor, mejora = i, c.dif end
          end
        end
        if not info.precioConocido then faltaPrecio = true; Esperar(r.enlace)
        elseif info.precio > precio then caro, precio = i, info.precio end
      end
    end
  end
  if faltan then return nil, nil, true end
  -- Una alternativa con efectos no valorados puede superar la mejor puntuación conocida.
  -- No destacar ninguna elección como óptima hasta poder compararlas todas.
  for _, i in ipairs(minimos) do if i ~= mejor then hayParcial = true end end
  if hayParcial then return nil, nil, false end
  if mejor then return mejor, nil, false end
  if not faltaPrecio and precio > 0 then return nil, caro, false end
  return nil, nil, faltaPrecio
end

-- 6.4: lo usa Equipo.lua (comparador en los tooltips y secciones Equipo JcE y Equipo JcJ)
local function TextoProvisional(c)
  if c.variante == 1483 then return L"Encantamiento 1483 de maná. No se ha valorado por separado." end
  if c.variante == 1504 then return L"Encantamiento 1504 de armadura. No se ha valorado por separado." end
  if c.motivo == "magia" then return L"Poder con hechizos y sanación sin desglosar" end
  if not c.dif then return nil end
  if c.parcial then
    if c.motivo == "encantamiento" then
      return c.dif == 0 and L"Puntuación parcial igual. Cambia el encantamiento." or L"Cambio de encantamiento sin valorar"
    end
    if c.motivo == "conflicto" then return L"Datos contradictorios" end
    if c.motivo == "pierde" then return GL.ingles and "Better, but you lose an effect" or "Mejora, pero pierdes un efecto" end
    if c.motivo == "gana" then return GL.ingles and "Fewer stats, but has an effect" or "Menos atributos, pero da un efecto" end
    if c.dif > 0 then return L"Sube la puntuación parcial" end
    if c.dif < 0 then return L"Baja la puntuación parcial" end
    return L"Empate parcial"
  end
  if c.aviso == "requisitos" and c.dif > 0 then return L"posible mejora" end
  if c.aviso == "requisitos" and c.dif < 0 then return L"Posible empeoramiento" end
  if c.dif == 0 then return L"Igual puntuación" end
end

GL.EquipoUtil = { PesoStat = PesoStat, TextoProvisional = TextoProvisional, CompararEquipo = CompararEquipo, InfoObjeto = InfoObjeto, Estadisticas = Estadisticas, Usable = Usable, Puntuar = Puntuar, PuntuacionEquipada = PuntuacionEquipada,
  ElegirRecompensa = ElegirRecompensa, ComparacionParcial = ComparacionParcial, DiferenciaEquipo = DiferenciaEquipo, RequisitosEspeciales = RequisitosEspeciales, NivelEquipo = NivelEquipo, RANURAS = RANURAS, DOS_MANOS_ARMA = DOS_MANOS_ARMA, CosteSustitucion = CosteSustitucion }

local function BotonRecompensa(i)
  local f = QuestInfoRewardsFrame
  if f and f.RewardButtons then
    for _, b in pairs(f.RewardButtons) do
      if b.IsShown and b:IsShown() and b.type == "choice" and b.GetID and b:GetID() == i then return b end
    end
  end
  return _G["QuestInfoRewardsFrameQuestInfoItem" .. i]
end

local function Marcar(i, motivo, q, enlace, mejora)
  -- No repetir el aviso de chat cuando el cliente vuelve a emitir QUEST_COMPLETE.
  local aviso = tostring(q) .. ":" .. i .. ":" .. enlace .. ":" .. motivo
  if ultimoAviso ~= aviso then
    ultimoAviso = aviso
    GL.Mensaje(L"recompensa recomendada: " .. enlace .. " (" .. motivo .. ").")
  end
  local b = BotonRecompensa(i)
  if not b then return end
  if not marca then
    marca = CreateFrame("Frame", nil, b)
    marca.brillo = marca:CreateTexture(nil, "OVERLAY")
    marca.brillo:SetTexture("Interface\\Buttons\\CheckButtonHilight")
    marca.brillo:SetBlendMode("ADD")
    marca.brillo:SetAllPoints(marca)
    marca.visto = marca:CreateTexture(nil, "OVERLAY")
    marca.visto:SetWidth(18)
    marca.visto:SetHeight(18)
    -- Posición y nivel se actualizan para el botón de recompensa actual.
  end
  marca.visto:SetTexture(mejora and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\MoneyFrame\\UI-GoldIcon")
  marca:SetParent(b)
  marca:ClearAllPoints()
  local icono = b.Icon or b.icon or b
  marca:SetAllPoints(icono)
  local nivel = b:GetFrameLevel() or 1
  if icono.GetFrameLevel then nivel = math.max(nivel, icono:GetFrameLevel() or 1) end
  marca:SetFrameStrata(b:GetFrameStrata())
  marca:SetFrameLevel(nivel + 10)
  marca.visto:ClearAllPoints()
  -- En botones anchos, colocar el visto en el extremo derecho de la fila, fuera del icono.
  -- En botones que son solo el icono, situarlo inmediatamente a su derecha.
  if icono ~= b and b:GetWidth() >= icono:GetWidth() + 22 then
    marca.visto:SetPoint("TOPRIGHT", b, "TOPRIGHT", -2, -2)
  else
    marca.visto:SetPoint("TOPLEFT", marca, "TOPRIGHT", 2, 0)
  end
  marca:Show()
end

local function NumeroOpciones()
  if not GetNumQuestChoices then return nil end
  local n = GL.Seguro(GetNumQuestChoices())
  if not Numero(n) or n < 0 or n ~= math.floor(n) then return nil end
  return n
end

local function Recomendar(n, intento, revision, q)
  if revision ~= revisionDialogo or not GL.RUTA or rutaPreparada ~= GL.RUTA or not DB() or DB().recompensa == false then return end
  if not GL.PersonajeVivoR14() or (IsShiftKeyDown and IsShiftKeyDown()) then return end
  if not q or q ~= MisionDelDialogo() or NumeroOpciones() ~= n then return end
  local equipo = GL.RUTA and GL.RUTA.equipo
  local lista = {}
  for i = 1, n do
    lista[i] = { elegir = true, enlace = GetQuestItemLink and GetQuestItemLink("choice", i) }
  end
  local pendientes = {}
  local mejor, caro, faltan = ElegirRecompensa(lista, equipo, pendientes)
  -- el juego a veces aún no tiene los datos del objeto: se reintenta un momento después
  if faltan and (intento or 0) < 3 and C_Timer and type(C_Timer.After) == "function" then
    local pendiente = true
    local function Reintentar()
      if not pendiente then return end
      pendiente = false
      if revision ~= revisionDialogo then return end
      local ok, err = pcall(Recomendar, n, (intento or 0) + 1, revision, q)
      if not ok then GL.Fallo("misiones: recompensa", err) end
    end
    local ok, resultado = pcall(C_Timer.After, 0.4, Reintentar)
    if not ok or resultado == false then
      pendiente = false
      if not ok then GL.Fallo("misiones: temporizador recompensa", resultado) end
    end
    if ok and resultado ~= false then return end
  end
  if faltan then
    -- Tras los tres intentos solo interesa la llegada de los IDs sin resolver.
    -- No iniciar otro ciclo de temporizadores por una notificación tardía.
    if revision == revisionDialogo and opcionesAbiertas then opcionesAbiertas.pendientes = pendientes end
    return
  end
  local i = mejor or caro
  if not i or not lista[i] or not Texto(lista[i].enlace) then return end
  -- Verificar de nuevo el diálogo y la opción antes de mostrar la recomendación.
  if revision ~= revisionDialogo or q ~= MisionDelDialogo() or NumeroOpciones() ~= n
      or not DB() or DB().recompensa == false or not GL.PersonajeVivoR14() or (IsShiftKeyDown and IsShiftKeyDown())
      or not GetQuestItemLink or GetQuestItemLink("choice", i) ~= lista[i].enlace then return end
  Marcar(i, mejor and L"mejora tu equipo" or L"ninguna mejora tu equipo; es la que más vale en el vendedor", q, lista[i].enlace, mejor ~= nil)
end

------------------------------------------------------------------------
-- Diálogos de misión
------------------------------------------------------------------------
local function Aceptable(q)
  local paso = aceptar[q]
  if not paso then return false end
  if not GL.RUTA.inicio then return true end
  if not GL.PuedeAceptarRuta(q) then return false end
  -- Una misión extra solo se automatiza cuando el jugador sigue ese paso.
  if paso.extra then
    local _, actual = GL.PasoActual()
    if actual == paso then return true end
    -- R41/R44: la vista agrupada puede ser una copia del paso extra original.
    -- Mantener la automatización ya autorizada SOLO para ese paso, nunca
    -- para la extra trasladada a un paso obligatorio posterior.
    if actual and (actual.grupoTirionActivoR41 or actual.grupoSalidaActivoR42) then
      local db=DB();local sec=db and GL.RUTA.secciones and GL.RUTA.secciones[db.seccion]
      if sec and sec.pasos[db.paso]==paso then
        local huecos=GL.HuecosDiarioR18 and GL.HuecosDiarioR18()
        if type(huecos)=="number" and huecos>0 then
          for _,w in ipairs(actual.wp or {}) do
            if w.q==q and w.a=="A" and GL.DestinoHecho(w)==false and not (GL.Marcado and GL.Marcado("pospuestos",w)) then return true end
          end
        end
      end
    end
    return false
  end
  return true
end

local function AlDetalle()          -- te ofrecen una misión
  if not Activo() then return end
  local q = MisionDelDialogo()
  if q and Aceptable(q) and AcceptQuest then UnaVez(accionesMision, "aceptar", q, AcceptQuest) end
end

local function AlProgreso()         -- vas a entregar: pide los objetos
  if not Activo() then return end
  local q = MisionDelDialogo()
  if q and entregar[q] and IsQuestCompletable and GL.EstadoMisionR14(IsQuestCompletable()) == true and CompleteQuest then UnaVez(accionesMision, "completar", q, CompleteQuest) end
end

local function AlCompletar()        -- ventana de recompensa
  local q = MisionDelDialogo()
  local n = NumeroOpciones()
  if not q or n == nil then return end
  if n > 1 then
    opcionesAbiertas = {q=q, n=n}
    if DB() and DB().recompensa ~= false then Recomendar(n, 0, revisionDialogo, q) end
    return
  end
  if Activo() and q and entregar[q] and GetQuestReward then UnaVez(accionesMision, "recompensa", q, GetQuestReward, n) end
end

local function AlSaludo()           -- PNJ con varias misiones (ventana de saludo)
  if not Activo() then return end
  for i = 1, ((GetNumActiveQuests and GetNumActiveQuests()) or 0) do
    local q = GetActiveQuestID and GetActiveQuestID(i)
    local lista = GetActiveTitle and select(2, GetActiveTitle(i))
    if SelectActiveQuest and q and entregar[q] and (GL.EstadoMisionR14(lista) == true or Completa(q)) then UnaVez(accionesSaludo, "entregar", q, SelectActiveQuest, i); return end
  end
  for i = 1, ((GetNumAvailableQuests and GetNumAvailableQuests()) or 0) do
    local q = GetAvailableQuestInfo and select(5, GetAvailableQuestInfo(i))
    if SelectAvailableQuest and q and Aceptable(q) then UnaVez(accionesSaludo, "aceptar", q, SelectAvailableQuest, i); return end
  end
end

local function AlChisme()           -- PNJ con opciones de diálogo
  if not Activo() or not C_GossipInfo then return end
  local activas = (C_GossipInfo.GetActiveQuests and C_GossipInfo.GetActiveQuests()) or {}
  for i = 1, #activas do
    local info = activas[i]
    if C_GossipInfo.SelectActiveQuest and info.questID and entregar[info.questID] and (GL.EstadoMisionR14(info.isComplete) == true or Completa(info.questID)) then
      UnaVez(accionesSaludo, "entregar", info.questID, C_GossipInfo.SelectActiveQuest, info.questID)
      return
    end
  end
  local disponibles = (C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests()) or {}
  for i = 1, #disponibles do
    local info = disponibles[i]
    if C_GossipInfo.SelectAvailableQuest and info.questID and Aceptable(info.questID) then
      UnaVez(accionesSaludo, "aceptar", info.questID, C_GossipInfo.SelectAvailableQuest, info.questID)
      return
    end
  end
end

-- Si el equipo cambia con el diálogo abierto, retirar la marca anterior antes
-- de comparar. No volver a tramitar la misión ni elegir una recompensa.
function GL.ActualizarMarcaEquipo()
  local o = opcionesAbiertas
  if not o then return end
  o.pendientes, o.revisados = nil, nil
  revisionDialogo = revisionDialogo + 1
  if marca then marca:Hide() end
  local ok, err = pcall(Recomendar, o.n, 0, revisionDialogo, o.q)
  if not ok then GL.Fallo("misiones: recompensa", err) end
end

local eventos = CreateFrame("Frame")
GL.Evento(eventos, "GET_ITEM_INFO_RECEIVED")
GL.Evento(eventos, "PLAYER_EQUIPMENT_CHANGED")
GL.Evento(eventos, "PLAYER_LEVEL_UP")
GL.Evento(eventos, "QUEST_DETAIL")
GL.Evento(eventos, "QUEST_PROGRESS")
GL.Evento(eventos, "QUEST_COMPLETE")
GL.Evento(eventos, "QUEST_GREETING")
GL.Evento(eventos, "GOSSIP_SHOW")
GL.Evento(eventos, "QUEST_FINISHED")
GL.Evento(eventos, "PLAYER_DEAD")
GL.Evento(eventos, "PLAYER_LEAVING_WORLD")
GL.Evento(eventos, "GOSSIP_CLOSED")
eventos:SetScript("OnEvent", function(self, event, id, exito)
  if event == "GET_ITEM_INFO_RECEIVED" then
    local o = opcionesAbiertas
    if not o or not o.pendientes or not Numero(id) or not Publico(exito) or exito ~= true
        or not o.pendientes[id] or (o.revisados and o.revisados[id]) then return end
    o.revisados = o.revisados or {}
    o.revisados[id], o.pendientes = true, nil
    local ok, err = pcall(Recomendar, o.n, 3, revisionDialogo, o.q)
    if not ok then GL.Fallo("misiones: recompensa", err) end
    return
  end
  if event == "PLAYER_EQUIPMENT_CHANGED" or event == "PLAYER_LEVEL_UP" then
    GL.ActualizarMarcaEquipo()
    return
  end
  if event == "GOSSIP_CLOSED" then
    accionesSaludo = {}
    return
  end
  opcionesAbiertas = nil
  revisionDialogo = revisionDialogo + 1
  if marca then marca:Hide() end
  if event == "QUEST_FINISHED" or event == "PLAYER_DEAD" or event == "PLAYER_LEAVING_WORLD" then
    accionesMision, accionesSaludo, ultimoAviso = {}, {}, nil
    return
  end
  if not GL.RUTA then return end
  local f
  if event == "QUEST_DETAIL" then f = AlDetalle
  elseif event == "QUEST_PROGRESS" then f = AlProgreso
  elseif event == "QUEST_COMPLETE" then f = AlCompletar
  elseif event == "QUEST_GREETING" then f = AlSaludo
  elseif event == "GOSSIP_SHOW" then f = AlChisme
  end
  if not f then return end
  local ok, err = pcall(f)
  if not ok and GL.Fallo("misiones", err) then GL.Mensaje(L"error: " .. tostring(err)) end
end)

table.insert(GL.alIniciar, PrepararMisiones)

GL.comandos["misiones"] = function()
  if GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() then
    GL.Mensaje(GL.ingles and "Accept and turn in faction route quests manually while leveling." or
      "Durante el leveo de facción, recoge y entrega las misiones a mano.")
    return
  end
  local db = DB()
  db.autoMisiones = (db.autoMisiones == false)
  GL.Mensaje(db.autoMisiones and L"aceptar y entregar solas las misiones de la guía: activado (Mayús para hacerlo a mano)."
    or L"aceptar y entregar solas las misiones de la guía: desactivado.")
end
