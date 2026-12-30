-- AsistenteLeveo.lua (10.2.2): lo que el asistente de siempre cuenta durante el leveo.
-- No crea ventanas ni atajos y no acepta, entrega ni salta nada: añade líneas a los avisos (GL.avisosExtra, Mejoras.lua)
-- y a «Antes de salir» (Guia9.lua) con datos que ya calculan otros archivos.
local _, GL = ...
if type(GL) ~= "table" then return end

local C = GL.colores or {}
local function T(es, en) return GL.ingles and en or es end
local function Leer(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, v = pcall(f, ...)
  if not ok or (issecretvalue and issecretvalue(v)) then return nil end
  return v
end
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or nil end
-- «Recoger: Misión (PNJ)»: misión y PNJ de un destino de la ruta
local function Partes(n)
  local m, p = tostring(n or ""):match("^[^:]+: (.*) %((.-)%)$")
  if not m then m = tostring(n or ""):match("^[^:]+: (.+)$") end
  return m, p
end
local A = { Leer = Leer, Partes = Partes, T = T }
GL._asistenteLeveo = A

GL.avisosExtra = GL.avisosExtra or {}

------------------------------------------------------------------------
-- El PNJ del paso no ofrece la misión que toca
-- La guía conoce los requisitos por datos; el juego puede pedir algo más. Se dice en vez de dejar al jugador buscando,
-- y no se salta nada: el paso sigue y «Siguiente» lo deja para después.
------------------------------------------------------------------------
local noOfrece   -- { q, mision, pnj, clave }
local function Clave() local db = DB(); return db and tostring(db.seccion) .. ":" .. tostring(db.paso) end

-- Misiones que enseña el diálogo abierto; nil si alguna no se puede identificar. listas: hay alguna por entregar.
local function DelDialogo(evento)
  local v, listas = {}, false
  if evento == "GOSSIP_SHOW" then
    if not C_GossipInfo or not C_GossipInfo.GetAvailableQuests or not C_GossipInfo.GetActiveQuests then return nil end
    for _, f in ipairs({ C_GossipInfo.GetAvailableQuests, C_GossipInfo.GetActiveQuests }) do
      local l = Leer(f)
      if type(l) ~= "table" then return nil end
      for i = 1, #l do
        local q = type(l[i]) == "table" and Leer(function() return l[i].questID end)
        if type(q) ~= "number" then return nil end
        v[q] = true
        if Leer(function() return l[i].isComplete end) == true then listas = true end
      end
    end
    return v, listas
  end
  local na, nd = Leer(GetNumActiveQuests), Leer(GetNumAvailableQuests)
  if type(na) ~= "number" or type(nd) ~= "number" or not GetActiveQuestID or not GetAvailableQuestInfo then return nil end
  for i = 1, na do
    local q = Leer(GetActiveQuestID, i)
    if type(q) ~= "number" then return nil end
    v[q] = true
    if GetActiveTitle and Leer(function() return (select(2, GetActiveTitle(i))) end) == true then listas = true end
  end
  for i = 1, nd do
    local q = Leer(function() return (select(5, GetAvailableQuestInfo(i))) end)
    if type(q) ~= "number" then return nil end
    v[q] = true
  end
  return v, listas
end

local function Mirar(evento)
  noOfrece = nil
  if not GL.RUTA or not GL.PasoActual or not GL.ItinerarioActivo or not GL.ItinerarioActivo() then return end
  local pnj = Leer(UnitName, "npc")
  if type(pnj) ~= "string" or pnj == "" then return end
  local v, listas = DelDialogo(evento)
  if not v or listas then return end   -- al entregar lo que ya está listo puede aparecer
  local _, p = GL.PasoActual()
  for _, w in ipairs(p and p.wp or {}) do
    local mision, da = Partes(w.n)
    if w.a == "A" and w.q and mision and da == pnj and not v[w.q] and GL.DestinoHecho(w) == false
      and GL.MisionEnDiario(w.q) == false and Leer(GL.PuedeAceptarRuta, w.q) == true then
      noOfrece = { q = w.q, mision = mision, pnj = pnj, clave = Clave() }
      return
    end
  end
end

table.insert(GL.avisosExtra, function()
  local o = noOfrece
  if not o then return nil end
  if o.clave ~= Clave() or GL.MisionEnDiario(o.q) ~= false or GL.MisionCompletada(o.q) then noOfrece = nil; return nil end
  return { { "noofrece", T("%s no te ofrece ahora [%s]. El juego puede pedir más nivel, reputación u otra misión antes. Con Siguiente la guía continúa.",
    "%s is not offering you [%s] right now. The game may require a higher level, reputation or another quest first. Next continues the guide."):format(o.pnj, o.mision) } }
end)

------------------------------------------------------------------------
-- Una misión de la zona da una mejora para tu equipo
-- La valoración es la de siempre (GL.EquipoUtil.CompararEquipo, la del comparador y «Mejor a tu nivel»); las recompensas,
-- las de RecompensasRuta.lua. Aquí solo se elige qué misiones están a mano: las de la ruta y las opcionales de este mapa.
------------------------------------------------------------------------
local MARGEN_NIVEL = 2
-- Las de mazmorra están en su propia tabla, con la clase que las puede hacer.
function GL.PremiosMision(q)
  local premios = GL.RecompensasMision and GL.RecompensasMision(q)
  if premios or not GL.RecompensasMazmorra then return premios end
  return (GL.RecompensasMazmorra(q, select(2, UnitClass("player"))))
end
local porMapa, deRuta, deSecciones
local function MisionesConPremio(mapa)
  local r = GL.RUTA
  if deRuta ~= r or deSecciones ~= r.secciones then
    porMapa, deRuta, deSecciones = {}, r, r.secciones
    for _, s in ipairs(r.secciones or {}) do for _, p in ipairs(s.pasos or {}) do for _, w in ipairs(p.wp or {}) do
      if w.a == "A" and w.q and w.m and GL.PremiosMision(w.q) then
        porMapa[w.m] = porMapa[w.m] or {}
        table.insert(porMapa[w.m], { q = w.q, w = w, p = p })
      end
    end end end
  end
  return porMapa[mapa] or {}
end
-- La mejor recompensa que puedes usar ya de la misión q: objeto, comparación
local function MejorPremio(q, u, equipo, nivel)
  local mejor, mc
  for _, id in ipairs(GL.PremiosMision(q) or {}) do
    local info = Leer(u.InfoObjeto, id)
    if type(info) == "table" and u.RANURAS[info.ranura] and u.NivelEquipo(info, equipo) <= nivel then
      local c = Leer(u.CompararEquipo, info, equipo, nivel)
      if type(c) == "table" and c.util and c.dif and c.dif > 0 and c.motivo ~= "conflicto" and c.motivo ~= "encantamiento" and (not mc or c.dif > mc.dif) then mejor, mc = info, c end
    end
  end
  return mejor, mc
end
local function MejoraCerca()
  local u, equipo, db = GL.EquipoUtil, GL.RUTA and GL.RUTA.equipo, DB()
  local nivel, mapa = GL.NivelJugadorR14(), GL.MapaUnidadR14 and GL.MapaUnidadR14()
  if not (u and u.RANURAS and equipo and db and nivel and mapa and GL.RecompensasMision) or db.estiloRuta == "rapida" then return nil end
  local lista, enPaso = {}, {}
  local _, actual = GL.PasoActual()
  for _, w in ipairs(actual and actual.wp or {}) do if w.q then enPaso[w.q] = true end end
  for _, e in ipairs(MisionesConPremio(mapa)) do
    if (e.p.nivel or 1) <= nivel + MARGEN_NIVEL and Leer(GL.PuedeAceptarRuta, e.q) == true and (not e.p.extra or not GL.PideGrupoRuta(e.q)) then
      local mision, pnj = Partes(e.w.n)
      lista[#lista + 1] = { q = e.q, mision = mision, pnj = pnj }
    end
  end
  for _, c in ipairs(Leer(GL._opcionales) or {}) do
    local w = c.w
    if c.o and w and w.a == "A" and w.m == mapa then
      local mision, pnj = Partes(w.n)
      lista[#lista + 1] = { q = c.q, mision = mision or c.o.n, pnj = pnj }
    end
  end
  local mejor, vistas = nil, {}
  for _, e in ipairs(lista) do
    if not enPaso[e.q] and not vistas[e.q] and e.mision and GL.MisionEnDiario(e.q) == false and not GL.MisionCompletada(e.q) then
      vistas[e.q] = true
      local info, c = MejorPremio(e.q, u, equipo, nivel)
      if info and (not mejor or c.dif > mejor.c.dif) then mejor = { e = e, info = info, c = c } end
    end
  end
  return mejor
end

local ultima, ultimaClave, ultimaT = nil, nil, -100
table.insert(GL.avisosExtra, function()
  if not GL.ItinerarioActivo or not GL.ItinerarioActivo() then return nil end
  local clave = table.concat({ tostring(GL.MapaUnidadR14 and GL.MapaUnidadR14()), tostring(GL.NivelJugadorR14()), tostring(Clave()), tostring(DB().estiloRuta), tostring(GL.RUTA) }, "|")
  local t = Leer(GetTime) or 0
  if clave ~= ultimaClave or t - ultimaT >= 10 or t < ultimaT then ultimaClave, ultimaT, ultima = clave, t, MejoraCerca() end
  if not ultima then return nil end
  local e, dudosa = ultima.e, ultima.c.aviso ~= nil
  local texto = (dudosa and T("[%s] da %s: posible mejora de tu equipo.", "[%s] rewards %s: possible upgrade for you.")
    or T("[%s] da %s: mejora tu equipo.", "[%s] rewards %s: an upgrade for you.")):format(e.mision, tostring(ultima.info.enlace or ultima.info.nombre))
  if e.pnj then texto = texto .. " " .. T("En esta zona, con %s.", "In this zone, from %s."):format(e.pnj) end
  return { { "mejoramision", texto } }
end)

------------------------------------------------------------------------
-- «Antes de salir»: vendas y siguiente rango de las profesiones
-- Comida, pociones, reactivos, munición, bolsas, reparar, hechizos y materiales ya los dicen Guia9.lua y GuiaAventurero.lua.
------------------------------------------------------------------------
local PRIMEROS_AUXILIOS, VENDAS_MINIMAS = 129, 5
-- hechizo de la receta (GL.WH.profesiones) -> venda
local VENDA = { [3275] = 1251, [3276] = 2581, [3277] = 3530, [3278] = 3531, [7928] = 6450, [7929] = 6451, [10840] = 8544, [10841] = 8545, [18629] = 14529, [18630] = 14530 }
local function Contar(id) local n = Leer(GetItemCount or C_Item and C_Item.GetItemCount, id); return type(n) == "number" and n or nil end
local function Vendas()
  local datos
  for _, p in ipairs(GL.WH and GL.WH.profesiones or {}) do if p.skill == PRIMEROS_AUXILIOS then datos = p end end
  local habilidad = datos and Leer(GL.NivelProfesion, { skill = datos.skill, nombre = GL.L(datos.n) })
  if type(habilidad) ~= "number" or habilidad < 1 then return nil end
  local tengo, mejor, salen = 0, nil, 0
  for _, t in ipairs(datos.tramos or {}) do
    local id, m = VENDA[t.sp], t.mat and t.mat[1]
    if id and t.d <= habilidad then
      local n = Contar(id)
      if not n then return nil end
      tengo = tengo + n
      local por = m and t.c and t.c > 0 and m[2] / t.c or 0
      local tela = por > 0 and Contar(m[1]) or 0
      if tela and por > 0 and tela >= por then mejor, salen = t, math.floor(tela / por) end
    end
  end
  if tengo >= VENDAS_MINIMAS then return nil end
  local a, f = C.AMARILLO or "", C.FIN or ""
  return T("Vendas: tienes ", "Bandages: you have ") .. a .. tengo .. f ..
    (mejor and T(", con tu tela puedes hacer ", ", your cloth is enough for ") .. a .. salen .. f .. " · " .. GL.L(mejor.r) or T(", guarda tela para hacer unas ", ", keep cloth to make about ") .. VENDAS_MINIMAS)
end
-- En ciudad o posada: la profesión que está cerca de su tope (el umbral y el texto son los de la pestaña Profesiones)
local function Rangos(l)
  if Leer(IsResting) ~= true or not GL.AvisoRangoProfesion975 then return end
  for _, p in ipairs(GL.WH and GL.WH.profesiones or {}) do
    local prof = { skill = p.skill, nombre = GL.L(p.n) }
    local ok, n, tope = pcall(GL.NivelProfesion, prof)
    if ok and type(n) == "number" and type(tope) == "number" and n > 0 then
      local aviso = Leer(GL.AvisoRangoProfesion975, prof, n, tope)
      if aviso then l[#l + 1] = { prof.nombre .. " " .. n .. "/" .. tope .. ": " .. aviso } end
    end
  end
end
local deSiempre = GL.LineasAntesDeSalir
if deSiempre then
  function GL.LineasAntesDeSalir(zona)
    local l = deSiempre(zona)
    if type(l) ~= "table" then return l end
    local nivel = GL.NivelJugadorR14()
    local ok, v = pcall(Vendas)
    if ok and v and nivel and nivel >= 5 then l[#l + 1] = { v } end
    pcall(Rangos, l)
    return l
  end
end

local marco = CreateFrame("Frame")
GL.EventoOpcional(marco, "GOSSIP_SHOW")
GL.EventoOpcional(marco, "QUEST_GREETING")
marco:SetScript("OnEvent", function(_, evento)
  local antes = noOfrece and noOfrece.q
  local ok, err = pcall(Mirar, evento)
  if not ok then noOfrece = nil; if GL.Fallo then GL.Fallo("asistente: diálogo", err) end end
  if (noOfrece and noOfrece.q) ~= antes and GL.Refrescar then GL.Refrescar() end
end)

table.insert(GL.alIniciar, function()
  if GL.URGENCIA_AVISO then GL.URGENCIA_AVISO.noofrece, GL.URGENCIA_AVISO.mejoramision = 1, 3 end
  if GL.NOMBRE_PILDORA then
    GL.NOMBRE_PILDORA.noofrece = T("Misión no disponible", "Quest unavailable")
    GL.NOMBRE_PILDORA.mejoramision = T("Mejora cerca", "Upgrade nearby")
  end
end)
