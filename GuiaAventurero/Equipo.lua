-- Equipo.lua (6.4): el panel de equipo, que desde la 10.2.4 son las secciones Equipo JcE y Equipo JcJ (lo que busca la guía para tu clase, lo que llevas con su
-- durabilidad y el dinero) y comparador en los tooltips. Solo datos del juego y de la ruta: no inventa precios.
-- Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores

local ALTO_FILA = 16
local ROJO = "|cffff7070"
local NOMBRES_RANURA = {
  [1] = "Cabeza", [2] = "Cuello", [3] = "Hombros", [5] = "Pecho", [6] = "Cintura", [7] = "Piernas", [8] = "Pies",
  [9] = "Muñecas", [10] = "Manos", [11] = "Anillo 1", [12] = "Anillo 2", [13] = "Abalorio 1", [14] = "Abalorio 2",
  [15] = "Espalda", [16] = "Mano derecha", [17] = "Mano izquierda", [18] = "A distancia",
}
local ORDEN = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
-- nombres de las estadísticas que más usan los pesos de las rutas (si el juego no da el suyo)
local NOMBRES_STAT = {
  ITEM_MOD_STRENGTH_SHORT = "Fuerza", ITEM_MOD_AGILITY_SHORT = "Agilidad", ITEM_MOD_STAMINA_SHORT = "Aguante",
  ITEM_MOD_INTELLECT_SHORT = "Intelecto", ITEM_MOD_SPIRIT_SHORT = "Espíritu", RESISTANCE0_NAME = "armadura",
  ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "daño por segundo", DPS = "daño del arma", VARITA = "daño de varita",
  DISTANCIA = "daño a distancia",
  -- 7.9.5: las que faltaban (salían como ITEM_MOD_..._SHORT si el juego no las traía)
  ITEM_MOD_ATTACK_POWER_SHORT = "poder de ataque", ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "poder de ataque a distancia",
  ITEM_MOD_CRIT_RATING_SHORT = "crítico", ITEM_MOD_HIT_RATING_SHORT = "golpe",
  ITEM_MOD_CRIT_SPELL_RATING_SHORT = "crítico con hechizos", ITEM_MOD_HIT_SPELL_RATING_SHORT = "golpe con hechizos",
  ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "defensa", ITEM_MOD_DODGE_RATING_SHORT = "esquivar",
  ITEM_MOD_MANA_REGENERATION_SHORT = "maná cada 5 s", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "daño con hechizos",
  ITEM_MOD_SPELL_POWER_SHORT = "poder con hechizos",
  ITEM_MOD_HEALING_DONE_SHORT = "poder de sanación",
  ITEM_MOD_PARRY_RATING_SHORT = "índice de parada",
  ITEM_MOD_BLOCK_RATING_SHORT = "índice de bloqueo",
  ITEM_MOD_EXPERTISE_RATING_SHORT = "pericia", ITEM_MOD_SPELL_PENETRATION_SHORT = "penetración de hechizos",
}

local function DB() return GuiaAventureroDB end
local function U() return GL.EquipoUtil end
local function Publico(v)
  return not (issecretvalue and issecretvalue(v))
end
local function NumeroValido(v)
  return Publico(v) and type(v) == "number" and v >= 0 and v < math.huge
end
local function Leer(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, v = pcall(fn, ...)
  if ok and Publico(v) then return v end
end
local function Durabilidad(id)
  if type(GetInventoryItemDurability) ~= "function" then return nil end
  local ok, cur, max = pcall(GetInventoryItemDurability, id)
  if ok and NumeroValido(cur) and NumeroValido(max) and max > 0 and cur <= max then
    return cur / max
  end
end

local function NombreStat(clave)
  local g = NOMBRES_STAT[clave] and L(NOMBRES_STAT[clave]) or _G[clave]
  if type(g) == "string" and g ~= "" and not string.find(g, "%%") then return g end
  return (NOMBRES_STAT[clave] and L(NOMBRES_STAT[clave])) or (string.find(clave, "^[A-Z0-9_]+$") and "" or clave)   -- 7.9.5: nunca un código
end

-- 10.2.4: con qué especialización se valora. Fuera de Equipo JcE y Equipo JcJ siempre es la de la guía. Dentro, la que hayas
-- elegido en ese módulo, y solo mientras dura la llamada: GL.ConEspEquipo pone el contexto y lo quita aunque algo falle.
local enModulo
-- 10.2.4: dentro de GL.ConJcJ103(true, …) la búsqueda de mejoras es la de JcJ (honor, rango y reputación de campos de batalla)
local enJcJ = false
function GL.ConJcJ103(si, fn, ...)
  local antes = enJcJ
  enJcJ = si and true or false
  local r = { pcall(fn, ...) }
  enJcJ = antes
  if not r[1] then error(r[2], 0) end
  return unpack(r, 2, 5)
end
function GL.EquipoEnUso() return enModulo and enModulo.equipo or GL.RUTA and GL.RUTA.equipo end
function GL.EspEnUso() return enModulo and enModulo.rama end
function GL.PerfilEquipoEnUso() return enModulo and enModulo.perfil or GL.RUTA end
function GL.ConEspEquipo(rama, fn, ...)
  local antes, equipo, perfil = enModulo, nil, nil
  if rama and GL.EquipoDeEspecializacion then equipo, perfil = GL.EquipoDeEspecializacion(rama) end
  enModulo = rama and { rama = rama, equipo = equipo, perfil = perfil } or nil   -- sin equipo propio: los pesos de tu guía
  local r = { pcall(fn, ...) }
  enModulo = antes
  if not r[1] then error(r[2], 0) end
  return unpack(r, 2, 5)
end
local Equipo = GL.EquipoEnUso
local AVISO_REQUISITOS = "Requisitos especiales sin confirmar"
-- Donde llevas dos a la vez (o un arma por otra): la ayuda dice con cuál se compara
local DOS_SITIOS = { INVTYPE_FINGER = true, INVTYPE_TRINKET = true, INVTYPE_WEAPON = true, INVTYPE_2HWEAPON = true }
-- Un enlace igual en bolsas o botín puede ser una segunda copia legítima.
-- Excluir únicamente tooltips del propio equipo del personaje.
local function Puesto(tooltip)
  local owner = Leer(tooltip.GetOwner, tooltip)
  if not owner then return false end
  if type(owner) == "table" and rawget(owner, "ranuraGuia") then return true end
  if owner == CharacterFinger0Slot or owner == CharacterFinger1Slot or owner == CharacterTrinket0Slot
      or owner == CharacterTrinket1Slot or owner == CharacterMainHandSlot or owner == CharacterSecondaryHandSlot then return true end
  local nombre = Leer(owner.GetName, owner)
  return type(nombre) == "string" and nombre:match("^Character[%w]+Slot$") and _G[nombre] == owner
end

------------------------------------------------------------------------
-- Comparador en los tooltips
------------------------------------------------------------------------
local function Formato(n)
  local s = string.format("%.1f", n)
  s = string.gsub(s, "%.0$", "")
  return GL.FormatoDecimal(s)
end

local esperaTooltip, refrescandoTooltip
local function EnlaceTooltip(t)
  local ok, _, e = pcall(t.GetItem, t)
  if ok and Publico(e) and type(e) == "string" and e ~= "" then return e end
  local datos = Leer(t.GetTooltipData, t)
  if type(datos) == "table" and Publico(datos.hyperlink) and type(datos.hyperlink) == "string" then return datos.hyperlink end
end
local function EsperarTooltip(t, enlace, ids)
  if refrescandoTooltip or type(t.RefreshData) ~= "function" then return end
  ids = ids or {}
  local id = tonumber(enlace:match("item:(%d+)"))
  if id then ids[id] = true end
  esperaTooltip = { enlace=enlace, ids=ids, owner=Leer(t.GetOwner,t) }
end
local function Comparar(tooltip)
  esperaTooltip = nil
  if DB() == nil or DB().comparador == false or not U() or not Equipo() then return end
  if not tooltip then return end
  if GL.QoL and GL.QoL.TooltipPlan and GL.QoL.TooltipPlan(tooltip) then return end   -- rc3 (RC2-REAL-003B)
  local enlace = EnlaceTooltip(tooltip)
  if not enlace or Puesto(tooltip) then return end
  local u, equipo = U(), Equipo()
  local info = u.InfoObjeto(enlace)
  if not info then
    local f = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if type(f) ~= "function" then return end
    local ok, _, _, _, ranura = pcall(f,enlace)
    if not ok or not Publico(ranura) or not u.RANURAS[ranura] then return end
    EsperarTooltip(tooltip,enlace)
    GL.comparado103 = true
    tooltip:AddLine(" ")
    tooltip:AddLine(L"Guía del Aventurero", 0.41, 0.80, 0.94)
    tooltip:AddLine(L"Cargando datos de equipo…", 1, 0.82, 0)
    tooltip:Show()
    return
  end
  if not u.RANURAS[info.ranura] then return end
  local nivel = Leer(UnitLevel, "player")
  if not NumeroValido(nivel) or nivel < 1 or nivel % 1 ~= 0 then return end
  -- prueba 07: si aún te falta nivel, rango o reputación, el juego ya lo pone en rojo; aquí, lo que ganarías al ponértela.
  local c = u.CompararEquipo(info, equipo, nivel, true)   -- antes que el nivel: es quien lee el que pone la ayuda
  local nivelReq = u.NivelEquipo(info, equipo)
  local futura = nivelReq > nivel
  if futura then c = u.CompararEquipo(info, equipo, nivelReq, true) end
  if c.aviso == "pendiente" then EsperarTooltip(tooltip,enlace,c.pendientes) end
  if GL.enPlan103 and not c.util and c.restriccion ~= "especializacion" then return end   -- la propone el plan de nivel 60: no decir debajo que no es para ti
  GL.comparado103 = true   -- la ayuda del plan de nivel 60 sigue debajo de este título, sin repetirlo
  tooltip:AddLine(" ")
  local p103 = GL.PerfilEquipoEnUso()
  local perfil = p103 and p103.perfilEquipo
  -- El prefijo de dos espacios lo usa el filtro de secciones repetidas.
  local titulo = L"Guía del Aventurero" .. (perfil and ("  " .. (GL.ingles and p103.perfilEquipoEN or L(perfil))) or "")
  if not c.util or not c.dif then
    tooltip:AddLine(titulo, 0.41, 0.80, 0.94)
    local aviso = c.restriccion == "especializacion" and L"No cumples el requisito de especialización de la pieza."
      or c.util and (u.TextoProvisional(c) or GL.AvisoBotin977(c.aviso))
      or L"No es para tu clase (o aún no puedes llevar ese tipo): la guía no la recomienda."
    tooltip:AddLine(aviso, 1, 0.82, 0, true)
    tooltip:Show()
    return
  end
  -- prueba 07: lo justo. En el título, si es mejor; debajo, qué cambia; y como mucho un aviso, el que más pesa.
  local piezas = c.piezas
  local frente = ""
  if DOS_SITIOS[info.ranura] and piezas[1] then   -- anillos, abalorios y armas: con cuál de las que llevas se compara
    frente = (u.InfoObjeto(piezas[1]) or {}).nombre or piezas[1]
    if piezas[2] then frente = frente .. " + " .. ((u.InfoObjeto(piezas[2]) or {}).nombre or piezas[2]) end
    frente = C.GRIS .. (GL.ingles and "Against " or "Frente a ") .. frente .. ": " .. C.FIN
  end
  local aviso, dudosa = nil, c.aviso and not (futura and c.aviso == "requisitos")
  if c.requisitos ~= true and not futura and not GL.enPlan103 then aviso = L(AVISO_REQUISITOS)
  elseif dudosa or c.parcial then
    aviso = c.motivo == "dps" and L"Falta el daño por segundo de un arma."
      or c.motivo == "conjunto" and L"No se ha valorado el cambio de bonificación de conjunto."
      or c.motivo == "conflicto" and L"Los valores del cliente no coinciden. Revisa las dos piezas."
      or c.motivo == "desconocida" and L"El cliente indica un atributo que la guía aún no valora."
      or c.motivo == "reliquia" and L"Falta la descripción del efecto de la reliquia."
      or u.TextoProvisional(c) or L"Estadísticas o efectos sin valorar"
  elseif c.pierde then aviso = L("Podrías perder la bonificación de %d piezas."):format(c.pierde)
  elseif c.ganaUmbral then aviso = L("Posible bonificación al alcanzar %d piezas."):format(c.ganaUmbral) end
  -- lo que todavía no puedes llevar no se marca como mejora: se dice por qué, y debajo lo que ganarías
  if futura then titulo = titulo .. "  " .. C.GRIS .. (GL.ingles and "requires level " or "requiere nivel ") .. nivelReq .. C.FIN
  elseif c.falta then titulo = titulo .. "  " .. C.GRIS .. (GL.ingles and "you cannot wear it yet" or "aún no puedes llevarla") .. C.FIN
  elseif not dudosa then
    local dif, pct = c.dif, c.pct
    -- No mostrar +0 % ni confundir una pieza de puntuación cero con una ranura vacía.
    local pctTexto = pct and math.abs(pct) >= 0.05 and Formato(pct) or nil
    local veredicto
    if dif > 0 then
      veredicto = GL.Icono("▲") .. " " .. C.VERDE .. (pctTexto and (L"mejor (+" .. pctTexto .. (c.minimo and (GL.ingles and " % or more)" or " % o más)") or " %)")) or (#piezas == 0 and L"mejor (tienes la ranura vacía)" or L"mejor")) .. C.FIN
    elseif dif < 0 then
      veredicto = GL.Icono("▼") .. " " .. ROJO .. (pctTexto and (L"peor (" .. pctTexto .. " %)") or L"peor") .. C.FIN
    else veredicto = "|cffffffff" .. L"igual" .. C.FIN end
    titulo = titulo .. "  " .. veredicto
  end
  tooltip:AddLine(titulo, 0.41, 0.80, 0.94)
  local nuevas, viejas = c.nuevas, c.viejas
  local claves, partes = {}, {}
  for k in pairs(nuevas) do claves[k] = true end
  for k in pairs(viejas) do claves[k] = true end
  local lista = {}
  for k in pairs(claves) do table.insert(lista, k) end
  local function Peso(k)
    if k == "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" then return c.pesoDPS or 0 end
    return u.PesoStat(equipo.pesos or {}, k) or 0
  end
  table.sort(lista, function(a, b)
    local pa, pb = Peso(a), Peso(b)
    if pa ~= pb then return pa > pb end
    return a < b
  end)
  for _, k in ipairs(lista) do
    local d = (tonumber(nuevas[k]) or 0) - (tonumber(viejas[k]) or 0)
    if math.abs(d) >= 0.05 and NombreStat(k) ~= "" then
      -- Las flechas se reservan para el resultado global.
      local color = dudosa and c.motivo ~= "pierde" and c.motivo ~= "gana" and C.GRIS or (d > 0 and C.VERDE or ROJO)
      table.insert(partes, color .. (d > 0 and "+" or "") .. Formato(d) .. " " .. NombreStat(k) .. C.FIN)
    end
  end
  if #partes > 0 then tooltip:AddLine(frente .. table.concat(partes, ", "), 1, 1, 1, true) end
  if aviso then tooltip:AddLine((aviso:gsub("^%l", string.upper)), 1, 0.82, 0, true) end
  tooltip:Show()
end

-- 7.9.1: en este cliente el tooltip puede no tener OnTooltipSetItem; si falla, el resto del archivo (la pestaña) se carga igual
local function CompararEnContexto(tooltip)   -- con el ratón dentro de Equipo JcE o JcJ, la especialización de ese módulo
  local R = GL.EquipoRecomendaciones
  local rama = R and R.EspBajoRaton and R.EspBajoRaton()
  if rama then return GL.ConEspEquipo(rama, Comparar, tooltip) end
  return Comparar(tooltip)
end
GL.EngancharTooltipObjeto(CompararEnContexto, L"comparador de Equipo", function() return L"Guía del Aventurero" end, true)

------------------------------------------------------------------------
-- Panel de equipo (Equipo JcE y Equipo JcJ)
------------------------------------------------------------------------
local panel, ui = nil, { filas = {} }

local function Prioridad()
  local equipo = Equipo()
  if not equipo or not equipo.pesos then return C.GRIS .. L"Tu ruta no tiene pesos de equipo." .. C.FIN end
  local lista = {}
  for k, v in pairs(equipo.pesos) do
    if type(v) == "number" and v > 0 then table.insert(lista, { k = k, v = v }) end
  end
  table.sort(lista, function(a, b)
    if a.v ~= b.v then return a.v > b.v end
    return a.k < b.k
  end)
  local partes, vistos = {}, {}
  for _, e in ipairs(lista) do
    local n = NombreStat(e.k)
    if n ~= "" and not vistos[n] then vistos[n] = true; table.insert(partes, n) end
    if #partes >= 5 then break end
  end
  return table.concat(partes, C.GRIS .. "  ›  " .. C.FIN)
end

local function Color(enlace)
  local c = enlace and string.match(enlace, "|c(%x%x%x%x%x%x%x%x)")
  return c and ("|c" .. c) or C.BLANCO
end

-- 7.6: mejor pieza a tu nivel por ranura, del botín de las mazmorras de tu nivel (DatosWowhead.lua), con los pesos de tu ruta.
local MEJORES_OTRAS = 6   -- 9.4.2: sin el bloque Dinero caben más (las 6 mejores de cualquier ranura, como antes)
local MEJORES = MEJORES_OTRAS + 2   -- 10.1.0 (Quini): dos filas más, una para anillos y otra para abalorios
local ALTO_MEJOR = 30   -- 9.8.3 (Quini: «no se ve bien lo que mejora»): dos líneas por objeto
local BASE = 6     -- 9.4.2: hueco que dejaba el dinero abajo (antes 96)
-- 10.2.4: un resultado por contexto (guía, JcE y JcJ pueden valorar con especializaciones distintas; si coinciden, es el mismo)
local MAX_CACHES = 4
local caches = {}   -- { clave, res, t, ids }, el último usado delante
local busqueda, aparcada, repintarEquipo   -- aparcada: la del otro módulo, a medias; sigue donde iba al volver a él
local modeloPendiente = true
local OBJETOS_POR_FOTOGRAMA, MILISEGUNDOS_POR_FOTOGRAMA = 12, 3
-- Prioridad: mejoras equipables ahora, luego ganancia, nivel y orden estable.
local function Antes(a, b)
  if a.futura ~= b.futura then return not a.futura end
  if a.requisitosSinConfirmar ~= b.requisitosSinConfirmar then return not a.requisitosSinConfirmar end
  if a.parcial ~= b.parcial then return not a.parcial end
  if a.gana ~= b.gana then return a.gana > b.gana end
  if a.nivelReq ~= b.nivelReq then return a.nivelReq < b.nivelReq end
  if a.mision ~= b.mision then return a.mision == true end
  if a.r ~= b.r then return a.r < b.r end
  return a.id < b.id
end
local function AhoraEquipo()
  local ahora = Leer(GetTime)
  return NumeroValido(ahora) and ahora or 0
end

local function ContextoEquipo()
  local u, equipo = U(), Equipo()
  local nivel = Leer(UnitLevel, "player")
  if not (u and equipo and NumeroValido(nivel) and nivel >= 1 and nivel % 1 == 0) then return nil end
  local db = DB()
  local datos = type(db) == "table" and db or {}
  local seccion = math.max(1, math.floor(tonumber(datos.seccion) or 1))
  local clave = table.concat({tostring(GL.RUTA), tostring(equipo), tostring(equipo.pesos),
    tostring(nivel), tostring(GL.EspEnUso() or datos.especializacion), tostring(seccion), tostring(db), tostring(GL.ingles)}, "|") .. (enJcJ and "|jcj" or "")
  return clave, u, equipo, nivel, GL.RUTA.secciones, seccion
end

local function CacheVigente(clave)
  local ahora = AhoraEquipo()
  for _, x in ipairs(caches) do
    if x.clave == clave then return ahora >= x.t and ahora - x.t < 10 and x.res or nil end
  end
end

local function GuardarMejores(clave, resultados, ids)
  for i = #caches, 1, -1 do if caches[i].clave == clave then table.remove(caches, i) end end
  table.insert(caches, 1, { clave = clave, res = resultados, t = AhoraEquipo(), ids = ids })
  caches[MAX_CACHES + 1] = nil
end
local function OlvidarMejores() caches, busqueda, aparcada = {}, nil, nil end

local function IdsEquipados()
  local ids = {}
  for _, r in ipairs(ORDEN) do
    local id = Leer(GetInventoryItemID, "player", r)
    if not id then
      local enlace = Leer(GetInventoryItemLink, "player", r)
      id = type(enlace) == "string" and tonumber(enlace:match("item:(%d+)")) or nil
    end
    if NumeroValido(id) then ids[id] = true end
  end
  return ids
end

-- 10.2.2: qué más da equipo a tu nivel fuera de las mazmorras y de los pasos de la ruta. Nada de esto sustituye a una mejora
-- que ya te da la ruta: lo que cuesta oro, materiales o reputación solo encabeza una ranura si no hay otra cosa.
local BIT_RAZA = { Human = 1, Orc = 2, Dwarf = 4, NightElf = 8, Scourge = 16, Tauren = 32, Gnome = 64, Troll = 128 }
local BIT_CLASE = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local OFICIO = { [164] = "Herrería", [165] = "Peletería", [171] = "Alquimia", [197] = "Sastrería", [202] = "Ingeniería", [333] = "Encantamiento" }
local ATRAS_OPCIONAL, ATRAS_OFICIO = 8, 8   -- niveles por debajo del tuyo que aún merece la pena mirar
local function Permite(mascara, bit)
  if not mascara or mascara == 0 then return true end
  return bit ~= nil and math.floor(mascara / bit) % 2 == 1
end
local function Lado() return Leer(UnitFactionGroup, "player") end
local function BitDeRaza(lado)
  local raza = GL.Raza and GL.Raza()
  if raza == "Skyborne" then return lado == "Alliance" and 4294967296 or 8589934592 end
  return BIT_RAZA[raza or ""]
end
local function FormatoSitio(v) return (tostring(v):gsub("%.", GL.ingles and "." or ",")) end
local function NombreDeMapa(m)
  local ok, info = pcall(function() return C_Map.GetMapInfo(m) end)
  return ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" and info.name or nil
end
-- Vinculación del objeto según el cliente: 1 al recoger, 2 al equipar. nil si el cliente aún no la da.
local function Vinculo(id)
  local v = Leer(function(x) return (select(14, ((C_Item and C_Item.GetItemInfo) or GetItemInfo)(x))) end, id)
  return NumeroValido(v) and v or nil
end
-- true, false o nil (el cliente no lo confirma): la misma lectura que usa Equipo actual.
local function EspecialidadFabricacion(h)
  local m = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  if m and m.Especialidad then return m.Especialidad(h, GL.RecetaConocida976) end
  return nil
end
local function Lleva(q) return GL.MisionCompletada and GL.MisionCompletada(q) or GL.MisionEnDiario and GL.MisionEnDiario(q) end
-- Falta una misión anterior de su cadena (las que no se saben hechas se dan por pendientes).
local function PideAnterior(o)
  if o.preT then for _, q in ipairs(o.preT) do if not (GL.MisionCompletada and GL.MisionCompletada(q)) then return true end end end
  if o.pre1 then
    for _, q in ipairs(o.pre1) do if Lleva(q) then return false end end
    return true
  end
  return false
end

-- Misiones opcionales de las zonas por las que pasa tu ruta en estos niveles, y las de tu clase.
local function MejorasDeOtrasMisiones(nivel, limite, clase, mapas, vistas, Mirar)
  if not (GL.RecompensasMision and GL.MisionesConRecompensa) then return end
  local lado, wh = Lado(), GL.WH or {}
  local horda = lado == "Horde"
  local tablas = horda and { wh.opcionalesH, wh.opcionalesNuevasH } or { wh.opcionales, wh.opcionalesNuevas }
  local raza, bit = BitDeRaza(lado), BIT_CLASE[clase or ""]
  for _, q in ipairs(GL.MisionesConRecompensa()) do
    local o = (tablas[1] or {})[q] or (tablas[2] or {})[q]
    if o and not vistas[q] and (GL.TiposMisionRuta or {})[q] ~= 62 then
      local min = math.max(o.nivelMinimo or 1, (GL.minimoOpcional or {})[q] or 1)
      local cerca = o.wp and o.wp[1] ~= nil
      for _, d in ipairs(o.wp or {}) do if d.a ~= "C" and not mapas[d.m] then cerca = false end end
      if cerca and min <= limite and (o.nivel or min) >= nivel - ATRAS_OPCIONAL and Permite(o.razas, raza) and Permite(o.clasesM, bit)
          and not (GL.MisionCompletada and GL.MisionCompletada(q)) then
        local fuera = false
        for _, x in ipairs(o.excl or {}) do fuera = fuera or Lleva(x) end
        if not fuera then
          vistas[q] = true
          local notas, tipo = {}, (GL.TiposMisionRuta or {})[q]
          if PideAnterior(o) then notas[#notas + 1] = L"Antes hay que hacer otra misión de su cadena." end
          if tipo == 81 then notas[#notas + 1] = L"Se hace en una mazmorra." elseif tipo == 1 then notas[#notas + 1] = L"Es una misión de grupo." end
          local zona = o.wp[1].z
          Mirar(GL.RecompensasMision(q), min, { via = "opcional", mision = true, m = { n = L"Misión opcional" },
            jefe = tostring(o.n or q) .. (zona and (", " .. tostring(zona)) or ""), notas = notas,
            destino = { m = o.wp[1].m, x = o.wp[1].x, y = o.wp[1].y, z = zona, n = o.wp[1].n or o.n } })
        end
      end
    end
  end
  for _, c in ipairs((GL.D94 and GL.D94.clase) or {}) do
    if c.clase == clase and (c.nivel or 1) <= limite and (not c.lado or c.lado == (horda and "H" or "A")) and Permite(c.razas, raza) then
      for _, p in ipairs(c.pasos or {}) do
        local premios = not vistas[p.q] and GL.RecompensasMision(p.q)
        if premios and not (GL.MisionCompletada and GL.MisionCompletada(p.q)) then
          vistas[p.q] = true
          Mirar(premios, math.max(c.nivel or 1, p.nivel or 1), { via = "clase", mision = true, m = { n = L"Misión de clase" },
            jefe = tostring(GL.ingles and p.ing or p.n or p.q), notas = {} })
        end
      end
    end
  end
end

-- Lo que se fabrica, se compra o se gana con reputación.
local function MejorasDePago(nivel, limite, equipo, mapas, Mirar)
  local tipos = {}
  for _, t in ipairs(equipo.armadura or {}) do tipos[t] = ((equipo.nivelArmadura or {})[t] or 0) <= limite end
  for _, g in ipairs(GL.PiezasFabricadas and GL.PiezasFabricadas() or {}) do
    if g.tipo == 0 or tipos[g.tipo] then
      local tuya = GL.NivelProfesion and GL.NivelProfesion({ skill = g.prof, nombre = "" })
      local oficio = L(OFICIO[g.prof])
      for _, x in ipairs(g) do
        if x[2] <= limite and x[2] >= nivel - ATRAS_OFICIO then
          Mirar({ x[1] }, x[2], { via = "fabricacion", m = { n = L"Fabricación" }, jefe = oficio .. " " .. x[3], filtro = function(id)
            -- Ligada al recoger, solo sirve si la fabricas tú; y si no consta cómo se liga, no se ofrece por encargo.
            local rama = x[4] and EspecialidadFabricacion(x[4])
            if tuya and tuya >= x[3] and (not x[4] or rama) then return L"Puedes fabricarla tú, si tienes la receta." end
            if Vinculo(id) ~= 2 then return nil end
            if tuya and tuya >= x[3] then
              return rama == false and L"Pide una especialización de la profesión que no es la tuya: encárgala o búscala en la subasta."
                or L"Pide una especialización de la profesión y el juego no confirma que la tengas. También puedes encargarla o buscarla en la subasta."
            end
            return tuya and L("Te falta habilidad: tienes %d. También puedes encargarla o buscarla en la subasta."):format(tuya)
              or L"Encárgala a quien tenga la profesión o búscala en la subasta."
          end })
        end
      end
    end
  end
  local lado = Lado()
  for _, g in ipairs(GL.PiezasVendedor and GL.PiezasVendedor() or {}) do
    if not g.lado or g.lado == (lado == "Horde" and "H" or lado == "Alliance" and "A" or "") then
      local sitio, aviso, sinRango, vale = NombreDeMapa(g.m), nil, nil, false
      local donde = (sitio and (sitio .. " ") or "") .. FormatoSitio(g.x) .. ", " .. FormatoSitio(g.y)
      local fuente = { via = "vendedor", m = { n = L"Vendedor" }, jefe = donde, destino = { m = g.m, x = g.x, y = g.y, z = sitio, n = L"Vendedor" } }
      if g.faccion then
        -- Sin tu reputación confirmada no se ofrece; con un rango menos, se enseña como objetivo.
        local f = GL.ReputacionPorID977 and GL.ReputacionPorID977(g.faccion)
        local pide = g.rango and g.rango > 0 and g.rango or 5
        if f and f.rango and f.rango >= pide - 1 then
          local rango = _G["FACTION_STANDING_LABEL" .. pide]
          vale, fuente.via, fuente.m, fuente.jefe = true, "reputacion", { n = L"Reputación" }, tostring(f.nombre or L"Reputación") .. ", " .. donde
          fuente.sinRango = g.rango == 0
          if f.rango < pide then fuente.falta, aviso = true, L"Aún te falta reputación" .. (type(rango) == "string" and (": " .. rango) or "") .. "." end
          if g.rango == 0 then aviso = L"El rango de reputación que pide lo dice la ficha del objeto." end
        end
      else vale = mapas[g.m] end
      if vale then
        fuente.notas = { aviso }
        for _, x in ipairs(g) do
          if x[2] <= limite and x[2] >= nivel - ATRAS_OFICIO then Mirar({ x[1] }, x[2], fuente) end
        end
      end
    end
  end
end

local function EscanearMejoras(u, equipo, nivel, secs, s0, ids, ceder)
  local limite = nivel + 2
  local res, infoPorID = {}, {}
  local function InfoUnaVez(id)
    if id == nil then return nil end
    if infoPorID[id] == nil then
      ids[id] = true
      infoPorID[id] = u.InfoObjeto(id) or false
    end
    return infoPorID[id] or nil
  end
  local ok, datos = false, nil
  if GL.WH and GL.WH.jefes and GL.DatosMazmorras then ok, datos = pcall(GL.DatosMazmorras) end
  local mejor, pago = {}, {}
  local mapas, vistas = {}, {}
  local puestosDe = {}   -- 10.2.2: ranuras que mejoraría cada mazmorra, para elegir a cuál ir
  local _, _, clase = pcall(UnitClass, "player")
  -- 10.1.0: cuántos anillos y abalorios utilizables a tu alcance se han mirado (para «Sin mejora encontrada»)
  local candidatos = { anillo = 0, abalorio = 0 }
  local dudas = {}
  local function Planificar(info, nivelFuente)
    if not info or not u.RANURAS[info.ranura] then return end
    local c = u.CompararEquipo(info, equipo, limite)
    if not c.util then return end
    local requerido = u.NivelEquipo(info, equipo)
    local fam = info.ranura == "INVTYPE_FINGER" and "anillo" or (info.ranura == "INVTYPE_TRINKET" and "abalorio")
    if fam then
      candidatos[fam] = candidatos[fam] + 1
      if c.aviso then dudas[fam] = c.aviso == "pendiente" and "cargando" or dudas[fam] or "parcial" end
    end
    if c.motivo == "conflicto" or c.motivo == "encantamiento" or not c.dif or c.dif <= 0 then return end
    c.gana, c.nivelReq, c.nivelFuente = c.dif, requerido, nivelFuente
    c.futura, c.requisitosSinConfirmar = requerido > nivel or nivelFuente > nivel, c.requisitos ~= true
    return c
  end
  for _, m in ipairs((ok and datos) or {}) do
    if ceder then ceder() end
    if m.min <= limite and m.max >= nivel - 4 then
      for _, j in ipairs((GL.JefesVisibles976 and GL.JefesVisibles976(m.clave or m.n)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[m.clave or m.n]) or {}) do
        for _, o in ipairs(j.botin or {}) do
          if ceder then ceder() end
          -- No promover botín cuya procedencia está pendiente ni objetos de misión.
          local e = not o.pendiente977 and not o.mision977 and Planificar(InfoUnaVez(o.id), m.min)
          if e then
            puestosDe[m] = puestosDe[m] or {}; puestosDe[m][e.r] = true
            e.id, e.m, e.jefe, e.mision = o.id, m, j.n, false
            e.destino = m.e and { m = m.e.m, x = m.e.x, y = m.e.y, z = m.z, n = L"Entrada de " .. m.n, mazmorraEntrada = m.clave or m.n }   -- 10.2.4
            if not mejor[e.r] or Antes(e, mejor[e.r]) then mejor[e.r] = e end
          end
        end
      end
    end
    -- 10.2.1: y las recompensas de las misiones de esa mazmorra que aún no has entregado
    for _, x in ipairs(GL.RecompensasMazmorra and m.min <= limite and m.misiones or {}) do
      local premios, min = GL.RecompensasMazmorra(x.q, clase)
      if premios and min <= limite and math.max(m.max, min) >= nivel - 4 and not (GL.MisionCompletada and GL.MisionCompletada(x.q)) then
        for _, id in ipairs(premios) do
          if ceder then ceder() end
          local e = Planificar(InfoUnaVez(id), math.max(m.min, min))
          if e then
            puestosDe[m] = puestosDe[m] or {}; puestosDe[m][e.r] = true
            e.id, e.m, e.jefe, e.mision = id, m, L"Misión: " .. tostring(x.n), false
            e.destino = m.e and { m = m.e.m, x = m.e.x, y = m.e.y, z = m.z, n = L"Entrada de " .. m.n, mazmorraEntrada = m.clave or m.n }
            if not mejor[e.r] or Antes(e, mejor[e.r]) then mejor[e.r] = e end
          end
        end
      end
    end
  end
  -- 9.2: también las recompensas de las misiones de tu ruta que aún no has entregado, desde tu sección hasta las de
  -- 2 niveles más (datos de RecompensasRuta.lua; lo que sale es la mejor de las que puedes elegir)
  if secs and GL.RecompensasMision then
    for s = s0, #secs do
      local sec = secs[s]
      if (sec.min or 1) > limite then break end
      for _, paso in ipairs(sec.pasos or {}) do
        for _, d in ipairs(paso.wp or {}) do
          if ceder then ceder() end
          if d.m then mapas[d.m] = true end
          if d.q then vistas[d.q] = true end
          if d.a == "T" and d.q and not (GL.MisionCompletada and GL.MisionCompletada(d.q)) then
            for _, id in ipairs(GL.RecompensasMision(d.q) or {}) do
              if ceder then ceder() end
              local e = Planificar(InfoUnaVez(id), sec.min or 1)
              if e then
                local nombre = tostring(d.n or ""):match("^.-: (.-) %(") or tostring(d.n or L"Misión")
                e.id, e.m, e.jefe, e.mision = id, {n = GL.TituloTramo and GL.TituloTramo(sec) or sec.titulo or L"Ruta"}, nombre, true
                e.destino = d.m and { m = d.m, x = d.x, y = d.y, z = d.z, n = d.n }
                if not mejor[e.r] or Antes(e, mejor[e.r]) then mejor[e.r] = e end
              end
            end
          end
        end
      end
    end
  end
  -- 10.2.2: opcionales, misiones de clase, fabricación, vendedores y reputación
  local function Mirar(tabla, comprado)   -- comprado: lo que se paga con honor o reputación de campos de batalla es de Equipo JcJ
    return function(premios, minimo, fuente)
      for _, id in ipairs(premios or {}) do
        if ceder then ceder() end
        local e = not (comprado and GL.JcJ103 and GL.JcJ103.Precio(id)) and Planificar(InfoUnaVez(id), minimo)
        local nota = e and fuente.filtro and fuente.filtro(id)
        if e and (nota or not fuente.filtro) then
          e.id, e.m, e.jefe, e.mision, e.via = id, fuente.m, fuente.jefe, fuente.mision or false, fuente.via
          e.destino = fuente.destino
          e.notas = nota and { nota } or fuente.notas
          if fuente.falta then e.futura = true end
          if fuente.sinRango and not e.futura then e.requisitosSinConfirmar = e.requisitos ~= true end
          if not tabla[e.r] or Antes(e, tabla[e.r]) then tabla[e.r] = e end
        end
      end
    end
  end
  local aqui = GL.PosicionJugador and GL.PosicionJugador()
  if type(aqui) == "number" then mapas[aqui] = true end
  MejorasDeOtrasMisiones(nivel, limite, clase, mapas, vistas, Mirar(mejor))
  MejorasDePago(nivel, limite, equipo, mapas, Mirar(pago, true))
  for r, e in pairs(pago) do
    if not mejor[r] then mejor[r] = e elseif Antes(e, mejor[r]) then mejor[r].tambien = e end
  end
  for _, v in pairs(mejor) do
    local n = 0
    for _ in pairs(puestosDe[v.m] or {}) do n = n + 1 end
    if n > 1 then v.puestosMazmorra = n end
    table.insert(res, v)
  end
  table.sort(res, Antes)
  res.candidatos, res.dudas = candidatos, dudas
  return res
end

-- 10.2.4: las mejoras de JcJ. La valoración es la de siempre (CompararEquipo con los pesos de tu especialización); lo que cambia
-- es de dónde salen las piezas: las de honor, las de honor con rango y las de reputación de campos de batalla (DatosJcJ.lua).
-- De cada sitio, la mejor de cada ranura. El rango o la reputación que te falta no la quita de la lista: se dice.
local function V103T(es, en) return GL.ingles and en or es end
local SITIO_JCJ = { honor = V103T("Honor, sin rango", "Honor, no rank"), rango = V103T("Honor, con rango", "Honor, with rank"), reputacion = V103T("Reputación de campos de batalla", "Battleground reputation") }
local ATRAS_JCJ = 10   -- las piezas de reputación van de diez en diez niveles
local function EscanearJcJ(u, equipo, nivel, ids, ceder)
  local limite, res = nivel + 2, {}
  local J = GL.JcJ103
  if not J then return res end
  local _, _, clase = pcall(UnitClass, "player")
  local candidatos, dudas, sitios = { anillo = 0, abalorio = 0 }, {}, {}
  local miRango = J.MiRango()
  for _, x in ipairs(J.Lista(Lado(), BIT_CLASE[clase], nivel - ATRAS_JCJ, limite)) do
    if ceder then ceder() end
    local id = x[1]
    ids[id] = true
    local info = u.InfoObjeto(id)
    if info and u.RANURAS[info.ranura] then
      local c = u.CompararEquipo(info, equipo, limite, true)
      if c.util then
        local fam = info.ranura == "INVTYPE_FINGER" and "anillo" or (info.ranura == "INVTYPE_TRINKET" and "abalorio")
        if fam then
          candidatos[fam] = candidatos[fam] + 1
          if c.aviso then dudas[fam] = c.aviso == "pendiente" and "cargando" or dudas[fam] or "parcial" end
        end
        if c.motivo ~= "conflicto" and c.motivo ~= "encantamiento" and c.dif and c.dif > 0 then
          local lineas, p = J.Lineas(id)
          c.id, c.gana, c.nivelReq, c.nivelFuente = id, c.dif, u.NivelEquipo(info, equipo), x[2]
          c.via, c.mision, c.jcj = "jcj", false, x[3]
          sitios[x[3]] = sitios[x[3]] or { n = SITIO_JCJ[x[3]], jcj = x[3] }
          c.m, c.jefe, c.notas, c.destino = sitios[x[3]], J.Vendedor(p), lineas, J.Destino(p)
          c.futura, c.requisitosSinConfirmar = c.nivelReq > nivel, c.requisitos ~= true
          if p.rango then
            if miRango then if miRango < p.rango then c.futura, c.faltaRango = true, true end
            elseif c.falta then c.futura, c.faltaRango = true, true
            else c.requisitosSinConfirmar = true end
          elseif p.faccion then
            local f = GL.ReputacionPorID977 and GL.ReputacionPorID977(p.faccion)
            if f and f.rango then if f.rango < p.rep then c.futura, c.faltaRep = true, true end
            elseif c.falta then c.futura, c.faltaRep = true, true
            else c.requisitosSinConfirmar = true end
          elseif c.falta then c.requisitosSinConfirmar = true end
          local k = x[3] .. c.r
          if not res[k] or Antes(c, res[k]) then res[k] = c end
        end
      end
    end
  end
  local l = {}
  for _, e in pairs(res) do l[#l + 1] = e end
  table.sort(l, Antes)
  l.candidatos, l.dudas = candidatos, dudas
  return l
end

-- El diagnóstico conserva la consulta síncrona. La pestaña calcula las mejoras por fotogramas.
local function MejoresANivel()
  local clave, u, equipo, nivel, secs, seccion = ContextoEquipo()
  if not clave then return {} end
  local guardado = CacheVigente(clave)
  if guardado then return guardado end
  local ids = IdsEquipados()
  local resultados = enJcJ and EscanearJcJ(u, equipo, nivel, ids) or EscanearMejoras(u, equipo, nivel, secs, seccion, ids)
  GuardarMejores(clave, resultados, ids)
  return resultados
end
GL.MejorEquipoANivel976 = MejoresANivel
GL._mejoresANivel = function() caches = {}; return MejoresANivel() end

local function SolicitarMejoras(forzar)
  local clave, u, equipo, nivel, secs, seccion = ContextoEquipo()
  if not clave then busqueda = nil; return {} end
  if busqueda and busqueda.clave ~= clave then
    if aparcada and aparcada.clave == clave then busqueda, aparcada = aparcada, busqueda
    else aparcada, busqueda = busqueda, nil end
  elseif not busqueda and aparcada and aparcada.clave == clave then busqueda, aparcada = aparcada, nil end
  local guardado = not forzar and CacheVigente(clave)
  if guardado then return guardado end
  if not busqueda then
    local actual = { clave = clave, ids = IdsEquipados(), jcj = enJcJ }
    actual.hilo = coroutine.create(function()
      local function Ceder()
        local ahora = actual.inicio and Leer(debugprofilestop)
        if actual.contador >= OBJETOS_POR_FOTOGRAMA or
            (NumeroValido(ahora) and ahora - actual.inicio >= MILISEGUNDOS_POR_FOTOGRAMA) then
          coroutine.yield()
        end
        actual.contador = actual.contador + 1
      end
      if actual.jcj then return EscanearJcJ(u, equipo, nivel, actual.ids, Ceder) end
      return EscanearMejoras(u, equipo, nivel, secs, seccion, actual.ids, Ceder)
    end)
    busqueda = actual
  end
  return {}, true
end

-- 7.6.3: la pantalla se pinta por partes; si una falla, las demás salen igual y el error se dice una vez en el chat.
local avisados = {}
local function Parte(nombre, fn)
  local ok, err = pcall(fn)
  if not ok and not avisados[nombre] then
    avisados[nombre] = true
    if GL.Mensaje then GL.Mensaje(L"error en Equipo (" .. nombre .. "): " .. tostring(err)) end
  end
end

-- 9.8.3: diferencias de estadísticas entre el objeto y lo que llevas en esa ranura, ordenadas por lo que pesan
local function FormatoStat983(v)
  if math.abs(v - math.floor(v + 0.5)) < 0.05 then return tostring(math.floor(v + 0.5)) end
  return (string.format("%.1f", v):gsub("%.", GL.ingles and "." or ","))
end
local function DiferenciasStats983(e)
  local u, equipo = U(), Equipo()
  local res = {}
  if not (u and u.Estadisticas and equipo and e and e.enlace) then return res end
  local pesos = equipo.pesos or {}
  local nuevo, viejo = e.nuevas or u.Estadisticas(e.enlace), e.viejas
  if not nuevo then return res end
  if not viejo then
    viejo = {}
    for _, p in ipairs(e.piezas or {}) do
      local stats = u.Estadisticas(p)
      if not stats then return res end
      for k, v in pairs(stats) do viejo[k] = (viejo[k] or 0) + v end
    end
  end
  local claves = {}
  for k in pairs(nuevo) do claves[k] = true end
  for k in pairs(viejo) do claves[k] = true end
  for k in pairs(claves) do
    local peso = u.PesoStat(pesos, k)
    if k == "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" then peso = e.pesoDPS or pesos.DPS or peso end
    local delta = (nuevo[k] or 0) - (viejo[k] or 0)
    local nombre = NombreStat(k)
    if peso and type(delta) == "number" and math.abs(delta) >= 0.05 and nombre ~= "" then
      res[#res + 1] = { clave = k, delta = delta, nombre = nombre, valor = math.abs(peso * delta) }
    end
  end
  table.sort(res, function(a, b) if a.valor ~= b.valor then return a.valor > b.valor end return a.clave < b.clave end)
  return res
end
GL.DiferenciasStats983, GL.FormatoStat983 = DiferenciasStats983, FormatoStat983   -- 9.8.4: también el botín de Mazmorras
-- 10.1.0 (Quini): anillos y abalorios siempre a la vista SIN desplazar otras mejoras. Las 6 primeras filas son las de
-- siempre (cualquier ranura, mismo orden). Debajo, una fila para anillos y otra para abalorios si no salieron arriba:
-- su mejor mejora o, si no hay, el estado («Cargando datos…», «Sin mejora encontrada», «Sin objetivo disponible»).
-- Solo reordena lo ya calculado: ni consultas nuevas ni cambios en la valoración.
local function EsAnillo(r) return r == 11 or r == 12 end
local function EsAbalorio(r) return r == 13 or r == 14 end
local function ElegirMejores(mejores, buscando)
  local sel, usados = {}, {}
  for i = 1, math.min(MEJORES_OTRAS, #mejores) do sel[i] = mejores[i]; if mejores[i].id then usados[mejores[i].id] = true end end
  local cand = type(mejores.candidatos) == "table" and mejores.candidatos or {}
  for _, fam in ipairs({ "anillo", "abalorio" }) do
    local es = fam == "anillo" and EsAnillo or EsAbalorio
    local arriba = false
    for _, e in ipairs(sel) do if es(e.r) then arriba = true end end
    if not arriba then
      local mejor
      -- rc2 (Q41): un mismo objeto (anillo o abalorio único) nunca sale dos veces
      for _, e in ipairs(mejores) do if es(e.r) and not (e.id and usados[e.id]) then mejor = e; break end end
      if mejor then sel[#sel + 1] = mejor; if mejor.id then usados[mejor.id] = true end
      else
        local estado = buscando and "cargando" or (mejores.dudas and mejores.dudas[fam]) or ((cand[fam] or 0) > 0 and "sinmejora") or "sinobjetivo"
        sel[#sel + 1] = { hueco = fam, estado = estado }
      end
    end
  end
  return sel
end
GL._elegirMejores1010 = ElegirMejores   -- solo para las pruebas automáticas
local TEXTO_HUECO = { parcial = "Comparación parcial", cargando = "Cargando datos…", sinmejora = "Sin mejora encontrada", sinobjetivo = "Sin objetivo disponible" }
-- 10.1.0: segunda línea corta (cabe en la fila); la explicación completa va en el tooltip
local CORTO_HUECO = {
  parcial = "Ninguna mejora confirmada",
  cargando = "Revisando botín y recompensas…",
  sinmejora = "Nada mejor en mazmorras ni misiones",
  sinobjetivo = "Nada a tu alcance ahora mismo",
}
local AYUDA_HUECO = {
  parcial = "Faltan datos para comparar todas las opciones.",
  cargando = "La guía aún está revisando el botín y las recompensas a tu alcance.",
  sinmejora = "Hay anillos o abalorios a tu alcance en mazmorras o misiones, pero ninguno mejora lo que llevas según la guía.",
  sinobjetivo = "No hay anillos ni abalorios a tu alcance en el botín de mazmorras ni en las recompensas de tu ruta.",
}

local function PintarMejores(todas, buscando)
  local nivel = Leer(UnitLevel, "player")
  if not NumeroValido(nivel) or nivel < 1 or nivel % 1 ~= 0 then nivel = nil end
  -- rc2 (PLAN60-H01): también con la lista vacía, para que salgan las filas de anillos y abalorios
  local mejores = ElegirMejores(todas, buscando)
  local reales = 0
  for _, e in ipairs(mejores) do if not e.hueco then reales = reales + 1 end end
  -- sin ninguna mejora, la primera fila queda libre para el mensaje (no se pisan)
  if reales == 0 and #mejores > 0 then table.insert(mejores, 1, false) end
  ui.mejorTitulo:SetText(L"Mejor a tu nivel " .. C.GRIS .. "(" .. (nivel or "?") .. ")" .. C.FIN)   -- 9.8.3: sin cortar; de dónde sale, en cada fila
  for i = 1, MEJORES do
    local fm, e = ui.mejor[i], mejores[i] or nil
    fm.e = e
    if e and e.hueco then
      -- fila de estado para anillos o abalorios (no es un objeto ni una ranura vacía de tu personaje)
      fm.e = nil
      fm.texto:SetText(L(e.hueco == "anillo" and "Anillos" or "Abalorios") .. ": " .. C.GRIS .. L(TEXTO_HUECO[e.estado]) .. C.FIN)
      fm.detalle:SetText(C.GRIS .. L(CORTO_HUECO[e.estado]) .. C.FIN)
      fm.lineasAyuda = nil
      fm.hueco = { titulo = L(e.hueco == "anillo" and "Anillos" or "Abalorios") .. ": " .. L(TEXTO_HUECO[e.estado]), ayuda = L(AYUDA_HUECO[e.estado]) }
      if fm.ver then fm.ver:Hide() end
      fm:Show()
    elseif e then
      fm.hueco = nil
      if fm.ver then fm.ver[(e.mision or e.via) and "Hide" or "Show"](fm.ver) end   -- 10.2.2: solo las mazmorras tienen ficha que abrir
      fm.texto:SetText(L(NOMBRES_RANURA[e.r] or "?") .. ": " .. e.enlace)
      -- lo que mejora: las estadísticas que cambian respecto a lo que llevas (las que más pesan para tu clase)
      local difs = DiferenciasStats983(e)
      local partes = {}
      for k = 1, math.min(3, #difs) do
        local d = difs[k]
        partes[#partes + 1] = (d.delta > 0 and C.VERDE .. "+" or "|cffff7070-") .. FormatoStat983(math.abs(d.delta)) .. " " .. d.nombre .. C.FIN
      end
      local mejora = #partes > 0 and table.concat(partes, C.GRIS .. ", " .. C.FIN) or ((e.parcial and C.GRIS or C.VERDE) .. "+" .. Formato(e.gana) .. " " .. L"según la guía" .. C.FIN)
      local avisos = {}
      if e.futura then avisos[#avisos + 1] = L"Mejora futura" end
      if nivel and e.nivelReq > nivel then avisos[#avisos + 1] = L"Nivel requerido" .. " " .. e.nivelReq end
      if nivel and e.nivelFuente > nivel then avisos[#avisos + 1] = L"Nivel orientativo de la fuente" .. " " .. e.nivelFuente end
      if e.requisitosSinConfirmar then avisos[#avisos + 1] = L(AVISO_REQUISITOS) end
      if e.parcial then avisos[#avisos + 1] = L"Estadísticas o efectos sin valorar" end
      local fuente = e.m.n .. " (" .. e.jefe .. ")"
      -- rc2 (Q08): el nivel que aún no tienes, en rojo y delante; (Q04) si ya lo tienes en bolsas o banco
      local futuro = (nivel and e.nivelReq and e.nivelReq > nivel) and ("|cffff7070" .. L"niv." .. " " .. e.nivelReq .. "|r" .. C.GRIS .. " · " .. C.FIN) or ""
      local QoL = GL.QoL
      local tengo = QoL and e.id and QoL.EtiquetaObtencion(e.id)
      fm.detalle:SetText(futuro .. mejora .. C.GRIS .. " · " .. fuente .. C.FIN .. (tengo and (C.GRIS .. " · " .. C.FIN .. tengo) or ""))
      -- prueba 07: qué cambia y si es mejor ya lo dice el comparador; aquí, de dónde sale y lo que no se ve en el objeto
      local ayuda = { L"De: " .. fuente }
      for _, a in ipairs(e.notas or {}) do ayuda[#ayuda + 1] = a end
      if QoL and QoL.YaLoTienes and QoL.YaLoTienes(e.id) then ayuda[#ayuda + 1] = QoL.YaLoTienes(e.id) end
      fm.lineasAyuda = ayuda
      fm:Show()
    else
      fm:Hide()
    end
  end
  local mensaje = buscando and L"Buscando mejoras de equipo…" or L"Nada mejor que lo tuyo para tu nivel (o faltan objetos por cargar)."
  ui.mejorVacio:SetText(reales == 0 and (C.GRIS .. mensaje .. C.FIN) or "")
end

-- 9.0: muñeco. Las ranuras alrededor del personaje con el color de la calidad; flecha verde donde hay mejora cerca.
local LADO, PASO_R = 26, 28
local IZQ_R = { 1, 2, 3, 15, 5, 4, 19, 9 }
local DER_R = { 10, 6, 7, 8, 11, 12, 13, 14 }
local ABAJO_R = { 16, 17, 18 }
local NOMBRE_EXTRA = { [4] = "Camisa", [19] = "Tabardo" }
local function Ranura(padre, id)
  local b = CreateFrame("Button", nil, padre, BackdropTemplateMixin and "BackdropTemplate" or nil)
  b:SetSize(LADO, LADO)
  b.id, b.ranuraGuia = id, true
  b.borde = b:CreateTexture(nil, "BACKGROUND")
  b.borde:SetPoint("TOPLEFT", b, "TOPLEFT", -1, 1)
  b.borde:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, -1)
  b.icono = b:CreateTexture(nil, "ARTWORK")
  b.icono:SetAllPoints()
  b.icono:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  b.roto = b:CreateTexture(nil, "OVERLAY")
  b.roto:SetAllPoints()
  b.roto:SetColorTexture(1, 0.1, 0.1, 0.35)
  b.flecha = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  b.flecha:SetPoint("TOPRIGHT", b, "TOPRIGHT", 3, 3)
  b.flecha:SetText(GL.Icono("↑"))
  b:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local hay = GameTooltip.SetInventoryItem and GameTooltip:SetInventoryItem("player", self.id)
    if not hay then GameTooltip:AddLine(L(NOMBRES_RANURA[self.id] or NOMBRE_EXTRA[self.id] or "Ranura"), 1, 1, 1); GameTooltip:AddLine(L"Vacía", 0.6, 0.6, 0.6) end
    if self.mejora then
      GameTooltip:AddLine(" ")
      GameTooltip:AddLine(L"Mejora cerca: " .. (self.mejora.enlace or "?"), 0.25, 0.9, 0.35)
      GameTooltip:AddLine(self.mejora.m.n .. " · " .. self.mejora.jefe, 0.7, 0.7, 0.75)
    end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  b:SetScript("OnClick", function(self) if GL.alPulsarRanura103 then GL.alPulsarRanura103(self.id) end end)   -- 10.2.4: su ficha arriba
  return b
end

local ALTO_MUNECO = #IZQ_R * PASO_R + PASO_R + 4
local function CrearMuneco(padre)
  local m = CreateFrame("Frame", nil, padre or panel)
  m:SetHeight(ALTO_MUNECO)
  m.ranuras = {}
  for i, id in ipairs(IZQ_R) do
    local b = Ranura(m, id); b:SetPoint("TOPLEFT", m, "TOPLEFT", 1, -(i - 1) * PASO_R - 1); m.ranuras[id] = b
  end
  for i, id in ipairs(DER_R) do
    local b = Ranura(m, id); b:SetPoint("TOPRIGHT", m, "TOPRIGHT", -1, -(i - 1) * PASO_R - 1); m.ranuras[id] = b
  end
  for i, id in ipairs(ABAJO_R) do
    local b = Ranura(m, id); b:SetPoint("TOP", m, "TOP", (i - 2) * (PASO_R + 4), -#IZQ_R * PASO_R - 2); m.ranuras[id] = b
  end
  m.fondo = m:CreateTexture(nil, "BACKGROUND")
  m.fondo:SetPoint("TOPLEFT", m, "TOPLEFT", LADO + 10, 0)
  m.fondo:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", -LADO - 10, PASO_R + 6)
  m.fondo:SetColorTexture(1, 1, 1, 0.03)
  local okM, modelo = pcall(CreateFrame, "PlayerModel", nil, m)
  if okM and modelo then
    modelo:SetPoint("TOPLEFT", m.fondo, "TOPLEFT", 4, -4)
    modelo:SetPoint("BOTTOMRIGHT", m.fondo, "BOTTOMRIGHT", -4, 22)
    m.modelo = modelo
  end
  m.nivel = GL.Texto(m, "GameFontHighlightSmall")
  m.nivel:SetPoint("BOTTOM", m.fondo, "BOTTOM", 0, 6)
  return m
end

local function PintarMuneco(y, lista)
  if not ui.muneco then ui.muneco = CrearMuneco() end
  local m = ui.muneco
  m:ClearAllPoints()
  m:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  m:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -y)
  m:Show()
  GL.PonerMuneco103(m, lista)
end
function GL.PonerMuneco103(m, lista)
  local mejoras = {}
  for _, e in ipairs(lista) do if e.r and not e.futura and not e.requisitosSinConfirmar and not e.parcial and not mejoras[e.r] then mejoras[e.r] = e end end
  local suma, n = 0, 0
  local fInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  for id, b in pairs(m.ranuras) do
    local tex = Leer(GetInventoryItemTexture, "player", id)
    if type(tex) ~= "string" and not NumeroValido(tex) then tex = nil end
    local enlace = Leer(GetInventoryItemLink, "player", id)
    if type(enlace) ~= "string" then enlace = nil end
    b.icono:SetTexture(tex or "Interface\\PaperDoll\\UI-Backpack-EmptySlot")
    b.icono:SetDesaturated(not tex)
    local q = Leer(GetInventoryItemQuality, "player", id)
    if not NumeroValido(q) then q = nil end
    local c = q and GL.RGBCalidad103(q)
    if c then b.borde:SetColorTexture(c[1], c[2], c[3], 0.9) else b.borde:SetColorTexture(0.2, 0.2, 0.25, 1) end
    local dur = Durabilidad(id)
    local roto = dur ~= nil and dur < 0.3
    GL.Mostrar(b.roto, roto)
    b.mejora = mejoras[id]
    GL.Mostrar(b.flecha, b.mejora ~= nil)
    if enlace and fInfo and id ~= 4 and id ~= 19 then
      local ok, _, _, _, ni = pcall(fInfo, enlace)
      if ok and NumeroValido(ni) then suma, n = suma + ni, n + 1 end
    end
  end
  m.media = n > 0 and math.floor(suma / n + 0.5) or nil
  m.nivel:SetText(n > 0 and (C.GRIS .. L"nivel medio de objeto " .. C.FIN .. C.BLANCO .. math.floor(suma / n + 0.5) .. C.FIN) or "")
end

-- 9.4.2: lo de reparar va en la cabecera de «Lo que llevas» (el bloque Dinero ya está en Oro)
local function Reparar()
  local db = DB()
  local rep = type(db) == "table" and db.ultimaReparacion
  if not NumeroValido(rep) or rep <= 0 then return "" end
  local D = GL.Dinero or function(c) return tostring(c) end
  return C.GRIS .. L"  ·  reparar todo: " .. C.FIN .. D(rep)
end

-- 10.1.0: bloque del selector JcE/JcJ (Nivel60/EquipoModalidad.lua) entre lo que busca la guía y lo que llevas.
-- Devuelve el alto que ocupa (0 si no sale o si el módulo no está), y lo de debajo baja eso.
local function Selector(y)
  local S = GL.EquipoSelector
  if not (S and S.Pintar) then return 0 end
  -- el ancho del panel lo pone ui.desp:Ajustar al final de Refrescar; el bloque lo necesita ya (al cambiar el tamaño)
  if ui.desp and ui.desp.sf then
    local w = tonumber(ui.desp.sf:GetWidth()) or 0
    if w > 1 then panel:SetWidth(w) end
  end
  local ok, h = pcall(S.Pintar, panel, y)
  if ok and type(h) == "number" and h == h and h >= 0 then return math.floor(h + 0.5) end
  if not ok then Parte(L"selector de modalidad", function() error(h) end) end
  if S.Ocultar then pcall(S.Ocultar) end
  return 0
end

local function PintarLlevas(lista)
  local u = U()
  ui.prioridad:SetText(Prioridad())
  if type(GuiaAventureroDB) == "table" and GuiaAventureroDB.muneco ~= false then   -- 9.0: el muñeco en lugar de la lista
    local hP = math.max(14, math.ceil(ui.prioridad:GetStringHeight() or 14))
    hP = hP + Selector(20 + hP + 8)
    ui.cabLlevas:ClearAllPoints()
    ui.cabLlevas:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(20 + hP + 8))
    ui.cabLlevas:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
    local rep = Reparar()   -- 9.4.2: con precio de reparar no cabe también lo de la flecha (sale en la ayuda de las ranuras)
    ui.cabLlevas:SetText(rep ~= "" and (L"Lo que llevas" .. rep) or (L"Lo que llevas " .. C.GRIS .. L"(flecha verde: hay mejora cerca)" .. C.FIN))
    ui.yLista = 20 + hP + 8 + 20
    for _, f in ipairs(ui.filas) do f:Hide() end
    ui.resto:SetText("")
    PintarMuneco(ui.yLista, lista)
    if ui.desp then ui.desp:Ajustar(ui.yLista + ALTO_MUNECO + 8 + (BASE + 22 + MEJORES * ALTO_MEJOR) + 20) end
    return
  end
  if ui.muneco then ui.muneco:Hide() end
  local rep = Reparar()
  ui.cabLlevas:SetText(L"Lo que llevas (lo más gastado primero)" .. rep)
  -- Alpha 10 (D-05): si con el precio de reparar no cabe, sin la aclaración del orden (como con el muñeco, 9.4.2)
  local medir = ui.cabLlevas.GetUnboundedStringWidth or ui.cabLlevas.GetStringWidth
  local hueco = tonumber(panel:GetWidth()) or 0
  if rep ~= "" and medir and hueco > 0 and (tonumber(medir(ui.cabLlevas)) or 0) > hueco then ui.cabLlevas:SetText(L"Lo que llevas" .. rep) end
  -- 7.9.2: si lo que busca la guía ocupa dos líneas, lo de debajo baja (antes se pisaban)
  local hP = math.max(14, math.ceil(ui.prioridad:GetStringHeight() or 14))
  hP = hP + Selector(20 + hP + 8)
  ui.cabLlevas:ClearAllPoints()
  ui.cabLlevas:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(20 + hP + 8))
  ui.cabLlevas:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  ui.yLista = 20 + hP + 8 + 20
  for i, f in ipairs(ui.filas) do
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -ui.yLista - (i - 1) * ALTO_FILA)
    f:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -ui.yLista - (i - 1) * ALTO_FILA)
  end
  -- lo que llevas: primero lo que tiene menos durabilidad
  local filas, vacias = {}, {}
  for _, r in ipairs(ORDEN) do
    local e = Leer(GetInventoryItemLink, "player", r)
    if type(e) == "string" then
      local nombre = string.match(e, "%[(.-)%]") or L(NOMBRES_RANURA[r])
      local nivelObj
      local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
      if f then local ok, _, _, _, ni = pcall(f, e); if ok and NumeroValido(ni) then nivelObj = ni end end
      local proporcion = Durabilidad(r)
      local dur = proporcion and math.floor(proporcion * 100 + 0.5)
      table.insert(filas, { nombre = Color(e) .. nombre .. C.FIN, nivel = nivelObj, dur = dur, orden = dur or 101 })
    else
      table.insert(vacias, L(NOMBRES_RANURA[r]))
    end
  end
  table.sort(filas, function(a, b) return a.orden < b.orden end)
  local caben = #ui.filas
  local mostrar = math.min(#filas, (#vacias > 0) and (caben - 1) or caben)
  for i = 1, caben do
    local f, e = ui.filas[i], filas[i]
    if i <= mostrar and e then
      f.nombre:SetText(e.nombre)
      f.nivel:SetText(e.nivel and (C.GRIS .. L"nv " .. e.nivel .. C.FIN) or "")
      local col = C.VERDE
      if e.dur and e.dur < 30 then col = ROJO elseif e.dur and e.dur < 70 then col = C.AMARILLO end
      f.dur:SetText(e.dur and (col .. e.dur .. " %" .. C.FIN) or "")
      f:Show()
    else
      f:Hide()
    end
  end
  local resto = ""
  if #filas > mostrar then resto = L"y " .. (#filas - mostrar) .. L" piezas más. " end
  if #vacias > 0 then resto = resto .. L"Vacías: " .. table.concat(vacias, ", ", 1, math.min(#vacias, 6)) .. (#vacias > 6 and "..." or "") end
  ui.resto:SetText(C.GRIS .. resto .. C.FIN)
  ui.resto:ClearAllPoints()
  ui.resto:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -ui.yLista - mostrar * ALTO_FILA - 2)
  ui.resto:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  -- 7.9.2: alto que hace falta para que no se pise con lo de abajo; si no cabe, sale la barra
  if ui.desp then ui.desp:Ajustar(ui.yLista + mostrar * ALTO_FILA + 2 + 16 + 8 + (BASE + 22 + MEJORES * ALTO_MEJOR) + 20) end
end

local function PintarEquipo(lista, buscando)
  Parte(L"mejor a tu nivel", function() PintarMejores(lista, buscando) end)
  Parte(L"lo que llevas", function() PintarLlevas(lista) end)
end

-- rc3 (RC2-REAL-001): con «Planificar nivel 60» activo la pestaña solo enseña la planificación. Ni muñeco (modelo 3D),
-- ni lo que llevas, ni «Mejor a tu nivel»: no se pintan, no se consulta el inventario para ellos y el comparador del
-- leveo no avanza (su búsqueda queda en pausa y sigue al volver a Equipo actual). El bloque sube arriba del todo.
local function Planificando()
  local R = GL.EquipoRecomendaciones
  return type(R) == "table" and type(R.PlanActivo) == "function" and R.PlanActivo() == true
end
local function MostrarActual(si)
  local cosas = { ui.cabBusca, ui.cabBusca and ui.cabBusca.linea, ui.prioridad, ui.cabLlevas, ui.cabLlevas and ui.cabLlevas.linea,
    ui.resto, ui.mejorTitulo, ui.mejorVacio }
  for _, c in pairs(cosas) do if c then if si then c:Show() else c:Hide() end end end
  if not si then
    if ui.muneco then ui.muneco:Hide() end
    for _, f in ipairs(ui.filas) do f:Hide() end
    for _, fm in ipairs(ui.mejor or {}) do fm:Hide() end
  end
end
local function PintarPlan()
  MostrarActual(false)
  ui.planRC3 = true
  local h = Selector(0)
  if ui.desp then ui.desp:Ajustar(h + 8) end
end

local function Refrescar()
  if not panel or not panel:IsVisible() then return end
  -- 10.2.4: dentro de la vista nueva, este panel solo es la pestaña de nivel 60 (lo demás está en Personaje y Mejoras)
  if Planificando() or panel.incrustado103 then PintarPlan(); return end
  if ui.planRC3 then ui.planRC3 = nil; MostrarActual(true) end
  local lista, buscando = SolicitarMejoras()
  PintarEquipo(lista, buscando)
end

local function AvanzarEquipo()
  if repintarEquipo then
    repintarEquipo = false
    Refrescar()
  end
  if ui.planRC3 then return end   -- rc3 (RC2-REAL-001): planificando, ni modelo 3D ni comparador del leveo
  if modeloPendiente and ui.muneco and ui.muneco:IsVisible() then
    modeloPendiente = false
    local modelo = ui.muneco.modelo
    if modelo and modelo.SetUnit then pcall(modelo.SetUnit, modelo, "player") end
    return
  end
  GL.AvanzarMejoras103()
end
function GL.AvanzarMejoras103()
  local actual = busqueda
  if not actual then return end
  if actual.clave ~= ContextoEquipo() then
    if panel:IsVisible() then Refrescar() else SolicitarMejoras() end
    return
  end
  actual.contador = 0
  local inicio = Leer(debugprofilestop)
  actual.inicio = NumeroValido(inicio) and inicio or nil
  local ok, resultados = coroutine.resume(actual.hilo)
  if busqueda ~= actual or coroutine.status(actual.hilo) ~= "dead" then return end
  busqueda = nil
  if not ok then
    Parte(L"mejor a tu nivel", function() error(resultados) end)
    resultados = {}
  end
  GuardarMejores(actual.clave, resultados, actual.ids)
  if panel:IsVisible() and not panel.incrustado103 then PintarEquipo(resultados) end
  if GL.alMejoras103 then GL.alMejoras103() end
  if ok and actual.repetir then SolicitarMejoras(true) end
end


local function Seccion(texto, y, abajo)
  local t = GL.Texto(panel, "GameFontNormal")
  if abajo then t:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 0, y) else t:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, y) end
  t:SetText(texto)
  local linea = panel:CreateTexture(nil, "ARTWORK")
  linea:SetHeight(1)
  linea:SetColorTexture(1, 1, 1, 0.08)
  linea:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -3)
  linea:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  t.linea = linea   -- rc3 (RC2-REAL-001): para ocultarla con su título en la planificación
  return t
end

local function Disponer()
  if not panel then return end
  local visible = (ui.desp and ui.desp.sf:GetHeight()) or (panel:GetHeight() or 0)   -- 7.9.2: el alto de la ventana, no el del panel
  local libre = visible - ui.yLista - (BASE + 16) - 16 - 22 - MEJORES * ALTO_MEJOR   -- abajo: mejor a tu nivel y la línea de vacías
  local caben = math.max(3, math.floor(libre / ALTO_FILA))
  for i = #ui.filas + 1, caben do
    local f = CreateFrame("Frame", nil, panel)
    f:SetHeight(ALTO_FILA)
    f:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -ui.yLista - (i - 1) * ALTO_FILA)
    f:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -ui.yLista - (i - 1) * ALTO_FILA)
    f.dur = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")
    f.dur:SetPoint("RIGHT", f, "RIGHT", 0, 0); f.dur:SetWidth(44)
    f.nivel = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")
    f.nivel:SetPoint("RIGHT", f.dur, "LEFT", -4, 0); f.nivel:SetWidth(44)
    f.nombre = GL.Texto(f, "GameFontHighlightSmall")
    f.nombre:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.nombre:SetPoint("RIGHT", f.nivel, "LEFT", -4, 0)
    GL.UnaLinea(f.nombre)
    ui.filas[i] = f
  end
  for i = #ui.filas, caben + 1, -1 do ui.filas[i]:Hide(); ui.filas[i] = nil end
end

local function CrearPanel()
  local frame = GL.frame
  if panel or not frame then return end
  panel = CreateFrame("Frame", nil, frame)
  panel:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -(GL.ARRIBA + GL.ALTO_SUB))
  panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  panel:Hide()
  panel:SetScript("OnUpdate", AvanzarEquipo)
  panel:SetScript("OnHide", function()
    local Sel = GL.EquipoSelector
    if Sel and Sel.CerrarMenuRanura then pcall(Sel.CerrarMenuRanura) end   -- rc3 (RC2-REAL-006)
    if panel.incrustado103 then return end
    if busqueda and busqueda.repetir then caches = {} end
    busqueda, aparcada = nil, nil
  end)
  ui.cabBusca = Seccion(L"Lo que busca la guía para tu clase", 0)
  ui.prioridad = GL.Texto(panel, "GameFontHighlightSmall")
  ui.prioridad:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -20)
  ui.prioridad:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  ui.cabLlevas = Seccion(L"Lo que llevas (lo más gastado primero)", -42)
  ui.cabLlevas:SetPoint("RIGHT", panel, "RIGHT", 0, 0); GL.UnaLinea(ui.cabLlevas)   -- 9.4.2: con lo de reparar no se sale
  ui.yLista = 62
  ui.resto = GL.Texto(panel, "GameFontHighlightSmall")
  GL.UnaLinea(ui.resto)
  -- 7.6: mejor a tu nivel (encima del dinero)
  local yM = BASE + 22 + MEJORES * ALTO_MEJOR
  ui.mejorTitulo = GL.Texto(panel, "GameFontNormal")
  ui.mejorTitulo:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 0, yM)
  ui.mejorTitulo:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, yM); GL.UnaLinea(ui.mejorTitulo)   -- 7.6.1: dentro del marco
  ui.mejorVacio = GL.Texto(panel, "GameFontHighlightSmall")
  ui.mejorVacio:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 0, yM - 18)
  ui.mejorVacio:SetPoint("RIGHT", panel, "RIGHT", 0, 0)
  GL.UnaLinea(ui.mejorVacio)
  ui.mejor = {}
  for i = 1, MEJORES do
    local fm = CreateFrame("Frame", nil, panel)
    fm:SetHeight(ALTO_MEJOR)
    fm:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 0, yM - 4 - i * ALTO_MEJOR)
    fm:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, yM - 4 - i * ALTO_MEJOR)
    fm.ver = GL.CrearBoton(fm, L"Ver", function(self)
      local e = self:GetParent().e
      if e and not e.mision and not e.via and GL.AbrirMazmorra then GL.AbrirMazmorra(e.m.n) end
    end, nil, 16)
    fm.ver:SetWidth(40)
    fm.ver:SetPoint("RIGHT", fm, "RIGHT", 0, 0)
    if GL.Ayuda then GL.Ayuda(fm.ver, L"Ver", L"Abre la mazmorra en la guía de mazmorras, con sus jefes y su botín.") end
    fm.texto = GL.Texto(fm, "GameFontHighlightSmall")
    fm.texto:SetPoint("TOPLEFT", fm, "TOPLEFT", 0, -1)
    fm.texto:SetPoint("RIGHT", fm.ver, "LEFT", -4, 0)
    GL.UnaLinea(fm.texto)
    -- 9.8.3: segunda línea con lo que mejora (estadísticas) y de dónde sale; todo, al pasar el ratón
    fm.detalle = GL.Texto(fm, "GameFontHighlightSmall")
    fm.detalle:SetPoint("TOPLEFT", fm, "TOPLEFT", 10, -15)
    fm.detalle:SetPoint("RIGHT", fm.ver, "LEFT", -4, 0)
    GL.UnaLinea(fm.detalle)
    fm:EnableMouse(true)
    fm:SetScript("OnEnter", function(self)
      if GameTooltip and self.hueco and not self.e then
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(self.hueco.titulo, 1, 1, 1, true)
        GameTooltip:AddLine(self.hueco.ayuda, 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
        return
      end
      if not (GameTooltip and self.e) then return end
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      local ok = self.e.enlace and GameTooltip.SetHyperlink and pcall(GameTooltip.SetHyperlink, GameTooltip, self.e.enlace)
      if not ok then GameTooltip:AddLine(tostring(self.e.enlace or "?"), 1, 1, 1) end
      GameTooltip:AddLine(" ")
      for _, l in ipairs(self.lineasAyuda or {}) do GameTooltip:AddLine(l, 0.85, 0.85, 0.85, true) end
      GameTooltip:Show()
    end)
    fm:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    -- rc2 (Q03): Mayús + clic enlaza el objeto en el chat (el enlace ya está calculado: sin consultas)
    fm:SetScript("OnMouseUp", function(self)
      local e = rawget(self, "e")
      if type(e) == "table" and e.enlace and GL.QoL then GL.QoL.ClicEnlace(e.enlace) end
    end)
    fm:Hide()
    ui.mejor[i] = fm
  end
  ui.desp = GL.Desplazable and GL.Desplazable(panel)   -- 7.9.2
  local hecho = false
  local function Cambio()   -- el panel cambia de alto al ajustarlo: no volver a entrar
    if hecho then return end
    hecho = true; pcall(Disponer); pcall(Refrescar); hecho = false
  end
  if ui.desp then ui.desp.sf:HookScript("OnSizeChanged", Cambio) else panel:SetScript("OnSizeChanged", Cambio) end
  Disponer()
  GL.modos.equipo = { panel = panel, refrescar = function() Disponer(); Refrescar() end }
  GL.modos.equipojce, GL.modos.equipojcj = GL.modos.equipo, GL.modos.equipo   -- 10.2.4: las dos secciones; su vista la pone VistaEquipo103
end

table.insert(GL.alIniciar, CrearPanel)

-- coste de reparar todo, apuntado en cada vendedor que repara; y refresco al cambiar el equipo o el dinero
local eventos = CreateFrame("Frame")
GL.Evento(eventos, "MERCHANT_SHOW")
GL.Evento(eventos, "PLAYER_EQUIPMENT_CHANGED")
GL.Evento(eventos, "UNIT_MODEL_CHANGED")
GL.Evento(eventos, "PLAYER_LEVEL_UP")
GL.Evento(eventos, "GET_ITEM_INFO_RECEIVED")
GL.Evento(eventos, "UPDATE_INVENTORY_DURABILITY")
GL.Evento(eventos, "PLAYER_MONEY")
GL.Evento(eventos, "QUEST_TURNED_IN")
GL.Evento(eventos, "QUEST_LOG_UPDATE")
local cambiosEquipo = { SPELLS_CHANGED=true, PLAYER_TALENT_UPDATE=true, UPDATE_FACTION=true, SKILL_LINES_CHANGED=true }
for e in pairs(cambiosEquipo) do GL.Evento(eventos, e) end
-- R13: configuraciones y grupos de talentos también cambian desde gestores externos.
-- Los eventos opcionales se registran por separado y no exigen API de Retail.
local cambiosConfigR13 = { TRAIT_CONFIG_UPDATED=true, ACTIVE_TALENT_GROUP_CHANGED=true, CHARACTER_POINTS_CHANGED=true, PLAYER_SPECIALIZATION_CHANGED=true }
for e in pairs(cambiosConfigR13) do pcall(eventos.RegisterEvent, eventos, e) end
eventos:SetScript("OnEvent", function(_, evento, unidad, exito)
  if evento == "PLAYER_SPECIALIZATION_CHANGED" and unidad ~= nil and unidad ~= "player" then return end
  if evento == "UNIT_MODEL_CHANGED" then
    if unidad == "player" then modeloPendiente = true end
    return
  end
  if evento == "GET_ITEM_INFO_RECEIVED" then
    if not Publico(exito) or exito == false or not NumeroValido(unidad) then return end
    if esperaTooltip and esperaTooltip.ids[unidad] then
      local espera, t = esperaTooltip, GameTooltip
      esperaTooltip = nil
      if t and DB() and DB().comparador ~= false and Leer(t.IsShown, t) and Leer(t.GetOwner,t) == espera.owner then
        if EnlaceTooltip(t) == espera.enlace then
          refrescandoTooltip = true
          pcall(t.RefreshData,t)
          refrescandoTooltip = nil
        end
      end
    end
    local toca
    for i = #caches, 1, -1 do if caches[i].ids[unidad] then toca = true; if not busqueda then table.remove(caches, i) end end end
    for _, b in pairs({ busqueda, aparcada }) do if b.ids[unidad] then toca = true end end
    if not toca then return end
    if busqueda then busqueda.repetir = true end
    if aparcada then aparcada.repetir = true end
  elseif cambiosConfigR13[evento] or cambiosEquipo[evento] or evento == "PLAYER_EQUIPMENT_CHANGED"
      or evento == "PLAYER_LEVEL_UP" or evento == "QUEST_TURNED_IN" or evento == "QUEST_LOG_UPDATE" then
    OlvidarMejores()
  end
  if evento == "PLAYER_EQUIPMENT_CHANGED" then modeloPendiente = true end
  if evento == "MERCHANT_SHOW" and type(GuiaAventureroDB) == "table" and CanMerchantRepair and GetRepairAllCost then
    local ok, puede = pcall(CanMerchantRepair)
    if ok and Publico(puede) and (puede == true or puede == 1) then
      local ok2, coste = pcall(GetRepairAllCost)
      if ok2 and NumeroValido(coste) then GuiaAventureroDB.ultimaReparacion = coste end
    end
  end
  repintarEquipo = true
  if GL.alMejoras103 then GL.alMejoras103() end
end)

-- 10.2.4: lo que usa la vista nueva (VistaEquipo103.lua)
-- Para la vista: si toca volver a mirar solo porque ha pasado el tiempo, enseña mientras lo último que se sabía
local function Ultimas(clave) for _, x in ipairs(caches) do if x.clave == clave then return x.res end end end
local function MejorasVista()
  local res, mirando = SolicitarMejoras()
  local antes = mirando and Ultimas((ContextoEquipo()))
  if antes then return antes, false end   -- la búsqueda sigue y, al acabar, avisa y se repinta
  return res, mirando
end
GL.Equipo103 = { Mejoras = function() return SolicitarMejoras() end, MejorasVista = MejorasVista, Buscando = function() return busqueda ~= nil, busqueda and busqueda.jcj end,
  Conocidas = function(rama, jcj) return GL.ConJcJ103(jcj, GL.ConEspEquipo, rama, function() return Ultimas((ContextoEquipo())) end) end, Prioridad = Prioridad, Reparar = Reparar, Durabilidad = Durabilidad,
  CrearMuneco = CrearMuneco, ALTO_MUNECO = ALTO_MUNECO, ORDEN = ORDEN, Hueco = function(r) return L(NOMBRES_RANURA[r] or NOMBRE_EXTRA[r] or "?") end,
  Leer = Leer, Formato = Formato, TEXTO_HUECO = TEXTO_HUECO,
  Modelo = function(m) if modeloPendiente or not m.modeloPuesto then modeloPendiente, m.modeloPuesto = false, true
    if m.modelo and m.modelo.SetUnit then pcall(m.modelo.SetUnit, m.modelo, "player") end end end }

GL._pintarMejoresRC2 = function(lista, buscando) return PintarMejores(lista, buscando) end   -- pruebas (H01)
GL._uiEquipoRC2 = function() return ui end
GL._equipoRC3 = function() return { busqueda = busqueda, modeloPendiente = modeloPendiente } end   -- pruebas (RC2-REAL-001)
GL.ajustesInterfaz = GL.ajustesInterfaz or {}   -- 9.0
table.insert(GL.ajustesInterfaz, { "muneco", "Equipo con muñeco",
  "En Equipo JcE y Equipo JcJ, las ranuras alrededor de tu personaje con el color de la calidad. Apagado: la lista de antes, con la durabilidad.",
  function() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB.muneco ~= false end,
  function(v) GuiaAventureroDB.muneco = v; pcall(Refrescar) end, pestana = "aspecto" })

-- rc2: textos nuevos (Q03/Q04/Q08)
if GL.AnadirIngles then
  GL.AnadirIngles({
    ["niv."] = "lvl",
    ["Objetivo futuro: aún no puedes equiparlo."] = "Future target: you cannot equip it yet.",
    ["Mejora inmediata: puedes equiparlo ya."] = "Immediate upgrade: you can equip it now.",
    ["Mayús + clic: enlazarlo en el chat."] = "Shift + click: link it in chat.",
  })
end
