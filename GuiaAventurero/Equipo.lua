-- Equipo.lua (6.4): pestaña Personaje > Equipo (lo que busca la guía para tu clase, lo que llevas con su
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

local function Equipo() return GL.RUTA and GL.RUTA.equipo end
local AVISO_REQUISITOS = "Requisitos especiales sin confirmar"
local function RequisitosSinConfirmar(u, enlace)
  return not u.RequisitosEspeciales or u.RequisitosEspeciales(enlace) == nil
end

------------------------------------------------------------------------
-- Comparador en los tooltips
------------------------------------------------------------------------
local function Formato(n)
  local s = string.format("%.1f", n)
  s = string.gsub(s, "%.0$", "")
  return GL.FormatoDecimal(s)
end

local function Comparar(tooltip)
  if DB() == nil or DB().comparador == false or not U() or not Equipo() then return end
  if not tooltip or not tooltip.GetItem then return end
  if GL.QoL and GL.QoL.TooltipPlan and GL.QoL.TooltipPlan(tooltip) then return end   -- rc3 (RC2-REAL-003B)
  local ok, _, enlace = pcall(tooltip.GetItem, tooltip)
  if not ok or not enlace then return end
  local u, equipo = U(), Equipo()
  local info = u.InfoObjeto(enlace)
  if not info or not u.RANURAS[info.ranura or ""] then return end
  -- Mostrar el requisito aunque todavía no pueda compararse la ranura.
  local nivel = Leer(UnitLevel, "player")
  if not NumeroValido(nivel) or nivel < 1 or nivel % 1 ~= 0 then return end
  local nivelReq = u.NivelEquipo(info, equipo)
  if nivelReq > nivel then
    tooltip:AddLine(" ")
    tooltip:AddLine(L"Guía del Aventurero", 0.41, 0.80, 0.94)
    tooltip:AddLine(L"Aún no la puedes usar: requiere nivel " .. nivelReq .. ".", 0.6, 0.6, 0.6, true)
    tooltip:Show()
    return
  end
  local valorEq, _, piezas = u.CosteSustitucion(info, equipo, equipo.pesos or {})
  if valorEq == nil then return end
  for _, e in ipairs(piezas) do if e == enlace then return end end
  local enlaceEq = piezas[1]
  tooltip:AddLine(" ")
  local nombreEq = enlaceEq and ((u.InfoObjeto(enlaceEq) or {}).nombre or enlaceEq)
  if piezas[2] then nombreEq = (nombreEq or enlaceEq or "?") .. " + " .. ((u.InfoObjeto(piezas[2]) or {}).nombre or piezas[2]) end
  tooltip:AddLine(L"Guía del Aventurero" .. "  " .. C.GRIS .. (nombreEq and (L"frente a tu " .. nombreEq .. ":") or L"frente a la ranura vacía:") .. C.FIN,
    0.41, 0.80, 0.94)
  if not u.Usable(info, equipo) then
    tooltip:AddLine(L"No es para tu clase (o aún no puedes llevar ese tipo): la guía no la recomienda.", 0.6, 0.6, 0.6, true)
    tooltip:Show()
    return
  end
  if RequisitosSinConfirmar(u, enlace) then
    tooltip:AddLine(L(AVISO_REQUISITOS), 1, 0.82, 0, true)
  end
  local parcial = u.ComparacionParcial and u.ComparacionParcial(info, piezas)
  if parcial then
    tooltip:AddLine(L"Estadísticas o efectos sin valorar; compara manualmente.", 1, 0.82, 0, true)
    tooltip:Show()
  end
  -- diferencias de estadísticas
  local nuevas = u.Estadisticas(enlace)
  if not nuevas then return end
  local viejas = {}
  for _, e in ipairs(piezas) do
    local stats = u.Estadisticas(e)
    if not stats then return end
    for k, v in pairs(stats) do
      if type(v) == "number" then viejas[k] = (viejas[k] or 0) + v end
    end
  end
  local claves, partes = {}, {}
  for k in pairs(nuevas) do claves[k] = true end
  for k in pairs(viejas) do claves[k] = true end
  local lista = {}
  for k in pairs(claves) do table.insert(lista, k) end
  table.sort(lista, function(a, b)
    local pa, pb = (equipo.pesos or {})[a] or 0, (equipo.pesos or {})[b] or 0
    if pa ~= pb then return pa > pb end
    return a < b
  end)
  for _, k in ipairs(lista) do
    local d = (tonumber(nuevas[k]) or 0) - (tonumber(viejas[k]) or 0)
    if math.abs(d) >= 0.05 and NombreStat(k) ~= "" then
      -- 9.4.2: con flecha verde (sube) o roja (baja) delante, para verlo de un vistazo
      table.insert(partes, (d > 0 and (GL.Icono("▲") .. C.VERDE .. "+") or (GL.Icono("▼") .. ROJO)) .. Formato(d) .. " " .. NombreStat(k) .. C.FIN)
    end
  end
  tooltip:AddLine(#partes > 0 and table.concat(partes, ", ") or (C.GRIS .. (parcial and L"Sin diferencias en las estadísticas mostradas." or L"Mismas estadísticas.") .. C.FIN), 1, 1, 1, true)
  if parcial then tooltip:Show(); return end
  local nota = u.Puntuar(enlace, info, equipo.pesos or {})
  if nota == nil then return end
  local dif, pct = u.DiferenciaEquipo(nota, valorEq)
  if dif == nil then return end
  local veredicto
  -- No mostrar +0 % ni confundir una pieza de puntuación cero con una ranura vacía.
  local pctTexto = pct and math.abs(pct) >= 0.05 and Formato(pct) or nil
  if dif > 0 then
    veredicto = GL.Icono("▲") .. " " .. C.VERDE .. (pctTexto and (L"mejor (+" .. pctTexto .. " %)") or (#piezas == 0 and L"mejor (tienes la ranura vacía)" or L"mejor")) .. C.FIN
  elseif dif < 0 then
    veredicto = GL.Icono("▼") .. " " .. ROJO .. (pctTexto and (L"peor (" .. pctTexto .. " %)") or L"peor") .. C.FIN
  else veredicto = L"igual" end
  tooltip:AddLine(L"Puntuación orientativa de equipo: " .. veredicto, 1, 0.82, 0, true)
  tooltip:Show()
end

-- 7.9.1: en este cliente el tooltip puede no tener OnTooltipSetItem; si falla, el resto del archivo (la pestaña) se carga igual
GL.EngancharTooltipObjeto(Comparar, L"comparador de Equipo", function() return L"Guía del Aventurero" end, true)

------------------------------------------------------------------------
-- Personaje > Equipo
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
local cacheMejores, cacheT, cacheContexto, idsMejores = nil, -100, nil, {}
local busqueda, repintarEquipo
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
    tostring(nivel), tostring(datos.especializacion), tostring(seccion), tostring(db), tostring(GL.ingles)}, "|")
  return clave, u, equipo, nivel, GL.RUTA.secciones, seccion
end

local function CacheVigente(clave)
  if not cacheMejores or clave ~= cacheContexto then return false end
  local ahora = AhoraEquipo()
  return ahora >= cacheT and ahora - cacheT < 10
end

local function GuardarMejores(clave, resultados, ids)
  cacheMejores, cacheT, cacheContexto, idsMejores = resultados, AhoraEquipo(), clave, ids
end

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

local function EscanearMejoras(u, equipo, nivel, secs, s0, ids, ceder)
  local limite = nivel + 2
  local pesos = equipo.pesos or {}
  local res, infoPorID = {}, {}
  local function InfoUnaVez(id)
    if id == nil then return nil end
    if infoPorID[id] == nil then
      ids[id] = true
      infoPorID[id] = u.InfoObjeto(id) or false
    end
    return infoPorID[id] or nil
  end
  local function Ranuras(info)
    if not info then return nil end
    if equipo.dobleArma and info.ranura == "INVTYPE_WEAPON" then return u.DOS_MANOS_ARMA end
    return u.RANURAS[info.ranura or ""]
  end
  local ok, datos = false, nil
  if GL.WH and GL.WH.jefes and GL.DatosMazmorras then ok, datos = pcall(GL.DatosMazmorras) end
  local mejor = {}
  -- 10.1.0: cuántos anillos y abalorios utilizables a tu alcance se han mirado (para «Sin mejora encontrada»)
  local candidatos = { anillo = 0, abalorio = 0 }
  local function Contar(info)
    if info.ranura == "INVTYPE_FINGER" then candidatos.anillo = candidatos.anillo + 1
    elseif info.ranura == "INVTYPE_TRINKET" then candidatos.abalorio = candidatos.abalorio + 1 end
  end
  -- El nivel del objeto y el nivel orientativo de su fuente son independientes.
  local function Planificar(info, nivelFuente)
    if not Ranuras(info) then return nil end
    local requerido = u.NivelEquipo(info, equipo)
    if requerido > limite or not u.Usable(info, equipo, limite) then return nil end
    local futura = requerido > nivel or nivelFuente > nivel
    return requerido, futura
  end
  for _, m in ipairs((ok and datos) or {}) do
    if ceder then ceder() end
    if m.min <= limite and m.max >= nivel - 4 then
      for _, j in ipairs((GL.JefesVisibles976 and GL.JefesVisibles976(m.clave or m.n)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[m.clave or m.n]) or {}) do
        for _, o in ipairs(j.botin or {}) do
          if ceder then ceder() end
          -- No promover botín cuya procedencia está pendiente ni objetos de misión.
          local info = not o.pendiente977 and not o.mision977 and InfoUnaVez(o.id) or nil
          local enlace = info and info.enlace
          local requerido, futura = Planificar(info, m.min)
          if requerido then
            Contar(info)
            local coste, r, piezas = u.CosteSustitucion(info, equipo, pesos)
            local nota = u.Puntuar(enlace, info, pesos)
            local gana = u.DiferenciaEquipo(nota, coste)
            if r and gana and gana > 0 then
              local e = { r = r, id = o.id, enlace = enlace, gana = gana, m = m, jefe = j.n,
                futura = futura, nivelReq = requerido, nivelFuente = m.min, mision = false, requisitosSinConfirmar = RequisitosSinConfirmar(u, enlace), parcial = u.ComparacionParcial and u.ComparacionParcial(info, piezas) or false, piezas = piezas }
              if not mejor[r] or Antes(e, mejor[r]) then mejor[r] = e end
            end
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
          if d.a == "T" and d.q and not (GL.MisionCompletada and GL.MisionCompletada(d.q)) then
            for _, id in ipairs(GL.RecompensasMision(d.q) or {}) do
              if ceder then ceder() end
              local info = InfoUnaVez(id)
              local enlace = info and info.enlace
              local requerido, futura = Planificar(info, sec.min or 1)
              if requerido then
                Contar(info)
                local coste, r, piezas = u.CosteSustitucion(info, equipo, pesos)
                local nota = u.Puntuar(enlace, info, pesos)
                local gana = u.DiferenciaEquipo(nota, coste)
                if r and gana and gana > 0 then
                  local nombre = tostring(d.n or ""):match("^.-: (.-) %(") or tostring(d.n or L"Misión")
                  local e = { r = r, id = id, enlace = enlace, gana = gana, m = { n = sec.titulo or L"Ruta" }, jefe = nombre,
                    mision = true, futura = futura, nivelReq = requerido, nivelFuente = sec.min or 1, requisitosSinConfirmar = RequisitosSinConfirmar(u, enlace), parcial = u.ComparacionParcial and u.ComparacionParcial(info, piezas) or false, piezas = piezas }
                  if not mejor[r] or Antes(e, mejor[r]) then mejor[r] = e end
                end
              end
            end
          end
        end
      end
    end
  end
  for _, v in pairs(mejor) do table.insert(res, v) end
  table.sort(res, Antes)
  res.candidatos = candidatos
  return res
end

-- El diagnóstico conserva la consulta síncrona. La pestaña calcula las mejoras por fotogramas.
local function MejoresANivel()
  local clave, u, equipo, nivel, secs, seccion = ContextoEquipo()
  if not clave then return {} end
  if CacheVigente(clave) then return cacheMejores end
  local ids = IdsEquipados()
  local resultados = EscanearMejoras(u, equipo, nivel, secs, seccion, ids)
  GuardarMejores(clave, resultados, ids)
  return resultados
end
GL.MejorEquipoANivel976 = MejoresANivel
GL._mejoresANivel = function() cacheMejores = nil; return MejoresANivel() end

local function SolicitarMejoras(forzar)
  local clave, u, equipo, nivel, secs, seccion = ContextoEquipo()
  if not clave then busqueda = nil; return {} end
  if busqueda and busqueda.clave ~= clave then busqueda = nil end
  if not forzar and CacheVigente(clave) then return cacheMejores end
  if not busqueda then
    local actual = { clave = clave, ids = IdsEquipados() }
    actual.hilo = coroutine.create(function()
      local function Ceder()
        local ahora = actual.inicio and Leer(debugprofilestop)
        if actual.contador >= OBJETOS_POR_FOTOGRAMA or
            (NumeroValido(ahora) and ahora - actual.inicio >= MILISEGUNDOS_POR_FOTOGRAMA) then
          coroutine.yield()
        end
        actual.contador = actual.contador + 1
      end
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
  local nuevo = u.Estadisticas(e.enlace) or {}
  local viejo = {}
  for _, p in ipairs(e.piezas or {}) do
    for k, v in pairs(u.Estadisticas(p) or {}) do viejo[k] = (viejo[k] or 0) + v end
  end
  local claves = {}
  for k in pairs(nuevo) do claves[k] = true end
  for k in pairs(viejo) do claves[k] = true end
  for k in pairs(claves) do
    local peso = pesos[k]
    if k == "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" then peso = pesos.VARITA or pesos.DISTANCIA or pesos.DPS or peso end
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
        local estado = buscando and "cargando" or ((cand[fam] or 0) > 0 and "sinmejora") or "sinobjetivo"
        sel[#sel + 1] = { hueco = fam, estado = estado }
      end
    end
  end
  return sel
end
GL._elegirMejores1010 = ElegirMejores   -- solo para las pruebas automáticas
local TEXTO_HUECO = { cargando = "Cargando datos…", sinmejora = "Sin mejora encontrada", sinobjetivo = "Sin objetivo disponible" }
-- 10.1.0: segunda línea corta (cabe en la fila); la explicación completa va en el tooltip
local CORTO_HUECO = {
  cargando = "Revisando botín y recompensas…",
  sinmejora = "Nada mejor en mazmorras ni misiones",
  sinobjetivo = "Nada a tu alcance ahora mismo",
}
local AYUDA_HUECO = {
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
      if fm.ver then fm.ver:Show() end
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
      local ayuda = {}
      if #difs > 0 then
        local todas = {}
        for _, d in ipairs(difs) do todas[#todas + 1] = (d.delta > 0 and "+" or "-") .. FormatoStat983(math.abs(d.delta)) .. " " .. d.nombre end
        ayuda[#ayuda + 1] = L"Cambia respecto a lo que llevas: " .. table.concat(todas, ", ") .. "."
      end
      ayuda[#ayuda + 1] = L"Puntuación de la guía: " .. "+" .. Formato(e.gana)
      ayuda[#ayuda + 1] = L"De: " .. fuente
      for _, a in ipairs(avisos) do ayuda[#ayuda + 1] = a end
      -- rc2 (Q08): mejora inmediata u objetivo futuro; (Q04) estado de obtención; (Q03) cómo enlazarlo
      if nivel and e.nivelReq and e.nivelReq > nivel then ayuda[#ayuda + 1] = L"Objetivo futuro: aún no puedes equiparlo."
      elseif not e.futura then ayuda[#ayuda + 1] = L"Mejora inmediata: puedes equiparlo ya." end
      if QoL and e.id then ayuda[#ayuda + 1] = (QoL.LineaObtencion(e.id)) end
      ayuda[#ayuda + 1] = L"Mayús + clic: enlazarlo en el chat."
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
  b.id = id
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
  return b
end

local ALTO_MUNECO = #IZQ_R * PASO_R + PASO_R + 4
local function CrearMuneco()
  local m = CreateFrame("Frame", nil, panel)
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
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if c and c.r then b.borde:SetColorTexture(c.r, c.g, c.b, 0.9) else b.borde:SetColorTexture(0.2, 0.2, 0.25, 1) end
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
  ui.cabLlevas:SetText(L"Lo que llevas (lo más gastado primero)" .. Reparar())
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
  if Planificando() then PintarPlan(); return end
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
  local actual = busqueda
  if not actual then return end
  if actual.clave ~= ContextoEquipo() then
    Refrescar()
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
  PintarEquipo(resultados)
  if ok and actual.repetir then SolicitarMejoras(true) end
end

local function Par(y, abajo)
  local k = GL.Texto(panel, "GameFontHighlightSmall")
  local v = GL.Texto(panel, "GameFontHighlightSmall", "RIGHT")
  if abajo then
    k:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 0, y)
    v:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, y)
  else
    k:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, y)
    v:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, y)
  end
  GL.UnaLinea(k); GL.UnaLinea(v)
  return k, v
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
    if busqueda and busqueda.repetir then cacheMejores = nil end
    busqueda = nil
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
      if e and not e.mision and GL.AbrirMazmorra then GL.AbrirMazmorra(e.m.n) end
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
    if exito == false or not NumeroValido(unidad) or not (idsMejores[unidad] or (busqueda and busqueda.ids[unidad])) then return end
    if busqueda then busqueda.repetir = true else cacheMejores = nil end
  elseif cambiosConfigR13[evento] or cambiosEquipo[evento] or evento == "PLAYER_EQUIPMENT_CHANGED"
      or evento == "PLAYER_LEVEL_UP" or evento == "QUEST_TURNED_IN" or evento == "QUEST_LOG_UPDATE" then
    cacheMejores, busqueda = nil, nil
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
end)

GL._pintarMejoresRC2 = function(lista, buscando) return PintarMejores(lista, buscando) end   -- pruebas (H01)
GL._uiEquipoRC2 = function() return ui end
GL._equipoRC3 = function() return { busqueda = busqueda, modeloPendiente = modeloPendiente } end   -- pruebas (RC2-REAL-001)
GL.ajustesInterfaz = GL.ajustesInterfaz or {}   -- 9.0
table.insert(GL.ajustesInterfaz, { "muneco", "Equipo con muñeco",
  "En Personaje › Equipo, las ranuras alrededor de tu personaje con el color de la calidad. Apagado: la lista de antes, con la durabilidad.",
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
