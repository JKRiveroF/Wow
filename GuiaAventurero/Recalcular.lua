-- Recalcular.lua (9.1): la guía cambia sola de paso en tres casos, y siempre se puede deshacer:
--  · Te has saltado pasos: el de ahora sigue pendiente, pero ya hiciste las misiones de 3 o más pasos de después.
--    Pasas al primero que falte detrás de lo que ya hiciste.
--  · Mueres mucho: 3 muertes en 10 minutos en el mismo paso. Si la sección es de más nivel que tú, vuelves a la
--    de tu nivel; si no, el paso se deja para luego y sigues con el siguiente.
--  · Vas adelantado: tienes 2 niveles o más por encima de la sección. Pasas a la sección de tu nivel.
-- QA-13: las muertes siempre requieren una decisión explícita, incluso en Sola.
-- Ajustes › Paso › «Recalcular la ruta»: Sola (de serie), Preguntar (tarjeta con botón) o No.
-- Si vuelves a mano a un paso anterior (con < o desde la lista), ese paso no se recalcula: lo has elegido tú.
-- Lo que hace queda en GuiaAventureroDB.recalculos (sale en /ga informe).
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil

local MIN_SALTADOS = 3       -- pasos ya hechos por delante para dar por saltado el de ahora
local MIN_EMPEZADO = 5       -- 9.7.9.4: los mismos, si el paso de ahora ya está empezado
local MIRAR = 25             -- pasos por delante que se miran
local MUERTES, VENTANA_MUERTES = 3, 600
local ADELANTO = 2           -- niveles por encima del máximo de la sección
local ESPERA = 60            -- segundos entre dos recalculados

local function DB() return GuiaAventureroDB or {} end
local function Ahora() return (GetTime and GetTime()) or 0 end
local function Modo() return DB().recalcular or "auto" end
local function Nivel() return GL.NivelJugadorR14() end

local muertes = {}           -- momentos de las muertes en el paso actual
local claveMuertes, rutaMuertes, umbralMuertes
local ultimo = -1000         -- último recalculado
local elegidoAMano = {}      -- pasos a los que volviste tú: no se tocan
local descartados = {}       -- "clave:motivo" que deshiciste o no quisiste
local indiceAntes
local enMundoR14, generacionR14 = true, 0
local pendiente              -- propuesta o cambio hecho: { motivo, texto, s, p, desde = {s, p, d}, hecho }

local function Clave() local db = DB(); return tostring(db.seccion) .. ":" .. tostring(db.paso) end

-- QA-13: las muertes se cuentan en el mismo paso/ruta y ventana estricta de 10 min.
-- La tercera muerte deja una propuesta pendiente aunque tardes en resucitar.
local function SincronizarMuertes()
  if rutaMuertes and rutaMuertes ~= GL.RUTA then
    descartados, elegidoAMano, indiceAntes = {}, {}, nil
  end
  if Clave() ~= claveMuertes or GL.RUTA ~= rutaMuertes then
    claveMuertes, rutaMuertes, muertes, umbralMuertes = Clave(), GL.RUTA, {}, nil
  end
end
local function RegistrarMuerte()
  SincronizarMuertes()
  local ahora = Ahora()
  local vigentes = {}
  for _, t in ipairs(muertes) do if ahora >= t and ahora - t < VENTANA_MUERTES then vigentes[#vigentes+1] = t end end
  vigentes[#vigentes+1] = ahora
  -- Bastan las tres últimas para el umbral; el contador mostrado queda acotado.
  while #vigentes > 20 do table.remove(vigentes, 1) end
  muertes = vigentes
  if #muertes >= MUERTES then umbralMuertes = #muertes end
end

local function ConMisiones(p)
  for _, d in ipairs((p and p.wp) or {}) do if d.q then return true end end
  return false
end

local function Apuntar(texto)
  local db = DB()
  if type(db.recalculos) ~= "table" then db.recalculos = {} end
  table.insert(db.recalculos, tostring((date and date("%d-%m %H:%M")) or "?") .. " · " .. texto)
  while #db.recalculos > 20 do table.remove(db.recalculos, 1) end
end

------------------------------------------------------------------------
-- Los tres casos: cada uno devuelve la propuesta o nil
------------------------------------------------------------------------
-- 9.7.9.4 (Quini: «la ruta cambia el paso automáticamente si ya tienes completados algunos posteriores todo el rato»).
-- Antes contaba como hecho un paso de Recoger con solo tener la misión en el diario: al coger varias misiones de golpe
-- en un campamento, los pasos de Recoger de después salían hechos y la guía te sacaba del paso en el que estabas.
-- Ahora un paso solo prueba que te lo saltaste si sus misiones están ENTREGADAS (o ignoradas a mano); no cuentan las
-- misiones extra (REFUERZO_97, se hacen en cualquier orden), y si el paso de ahora ya está empezado (misión cogida o
-- algún destino hecho) hacen falta MIN_EMPEZADO pasos entregados por delante, no 3.
local function Extra(p)
  if p and p.extra then return true end
  local t = p and p.t
  -- El texto de la ruta ya puede estar traducido por Idioma.lua.
  return type(t) == "string" and (t:find("^Misión extra") ~= nil or t:find("^Extra quest") ~= nil)
end
local function Entregado(p)
  local alguna = false
  for _, d in ipairs((p and p.wp) or {}) do
    if d.q then
      alguna = true
      local ignorado = GL.Marcado and GL.Marcado("ignorados", d)
      if not ignorado and not (GL.MisionCompletada and GL.MisionCompletada(d.q)) then return false end
    end
  end
  return alguna
end
local function Empezado(p)
  for _, d in ipairs((p and p.wp) or {}) do
    if d.q and (GL.DestinoHecho(d) == true or (GL.MisionEnDiario and GL.MisionEnDiario(d.q))) then return true end
  end
  return false
end

-- Las misiones del paso de ahora, y si otro paso trata de alguna de ellas (su objetivo o su entrega no son un hueco aparte).
local function Misiones(p)
  local t = {}
  for _, d in ipairs((p and p.wp) or {}) do if d.q then t[d.q] = true end end
  return t
end
local function Comparte(p, suyas)
  for _, d in ipairs(p.wp or {}) do if d.q and suyas[d.q] then return true end end
  return false
end

local function Saltados()
  local db = DB()
  local R = GL.RUTA
  local p = GL.PasoDisponible(R.secciones[db.seccion].pasos[db.paso])
  -- Una espera de experiencia puede proceder de una recogida bloqueada, sin meta en el paso original.
  if not p or p.espera or (p.meta and (Nivel() or 0) < p.meta) or GL.EstadoPaso(p) ~= "pendiente" then return nil end
  -- 10.2.1: unas pocas misiones hechas por libre no prueban que te hayas saltado lo que hay entre medias. Solo se
  -- llega hasta donde lo entregado pesa al menos tanto como lo pendiente, y nunca a una sección por encima de tu nivel.
  -- Si detrás del salto no queda nada de tu nivel, tampoco se salta: acabarías en la sección siguiente antes de tiempo.
  -- Una opcional o una misión anterior ya tienen a dónde volver: los pasos entregados se pasan solos al volver.
  if GL.SeccionVuelta and GL.SeccionVuelta() then return nil end
  local pide, nivel, suyas = Empezado(p) and MIN_EMPEZADO or MIN_SALTADOS, Nivel(), Misiones(p)
  local s, q = db.seccion, db.paso
  local hechos, faltan, total, ds, dq, firme = 0, 0, 0, nil, nil, nil
  -- 10.2.2: si al final de lo que se mira no queda nada pendiente detrás del salto, se sigue mirando (sin contar más) hasta
  -- encontrarlo o llegar a una espera de nivel o a una sección por encima del tuyo: los pasos bloqueados por lo que te saltas no son un destino.
  for n = 1, MIRAR * 3 do
    if n > MIRAR and not (ds and not (firme and firme[2] == ds and firme[3] == dq)) then break end
    s, q = GL.BaseDespues(s, q)
    if not s or not nivel then break end
    local paso = R.secciones[s].pasos[q]
    local parada = paso.meta and not GL.PuedeSaltar(s, q)
    if (s ~= db.seccion and (R.secciones[s].min or 0) > nivel) or (parada and n > MIRAR) then
      total, ds, dq = firme and firme[1] or 0, firme and firme[2], firme and firme[3]
      break
    end
    if parada then break end
    if ConMisiones(paso) and not Extra(paso) then
      if Entregado(paso) then
        if n <= MIRAR then hechos = hechos + 1 end
        if n <= MIRAR and hechos >= pide and hechos >= faltan then
          local x, y = GL.BaseDespues(s, q)
          if x and (x == db.seccion or (R.secciones[x].min or 0) <= nivel) then total, ds, dq = hechos, x, y end
        end
      elseif GL.EstadoPaso(GL.PasoDisponible(paso)) == "pendiente" then
        if ds then firme = { total, ds, dq } end
        if not Comparte(paso, suyas) then faltan = faltan + 1 end
      end
    end
  end
  hechos = total
  if not ds then return nil end
  return { motivo = "saltados", s = ds, p = dq,
    texto = L"Ya hiciste " .. hechos .. L" pasos de los siguientes: pasas a la sección " .. ds .. L", paso " .. dq .. "." }
end

local function Muertes()
  SincronizarMuertes()
  local n = umbralMuertes or 0
  if n < MUERTES then return nil end
  local db = DB()
  local sec, tramo = GL.TramoActual()
  local nivel = Nivel()
  if not nivel then return nil end
  if sec and nivel < sec.min then
    local s = GL.SeccionPorNivel(nivel)
    if s and s < tramo then
      return { motivo = "muertes", s = s, p = 1,
        texto = n .. L" muertes en 10 min y esta sección es de nivel " .. sec.min .. L": ¿volver a la de tu nivel (" .. GL.TituloTramo(GL.RUTA.secciones[s]) .. ")?" }
    end
  end
  local s, p = GL.BaseDespues(db.seccion, db.paso)
  if not s then return nil end
  return { motivo = "muertes", s = s, p = p, posponer = true,
    texto = n .. L" muertes en 10 min en este paso: ¿dejarlo para luego y continuar con el siguiente?" }
end

local function Adelantado()
  local db = DB()
  local sec, tramo = GL.TramoActual()
  tramo = math.max(tramo or 0, GL.SeccionVuelta() or 0)   -- recuperar una misión anterior no es quedarse atrás
  sec = GL.RUTA.secciones[tramo]
  local nivel = Nivel()
  if not nivel or not sec or nivel < (sec.max or 60) + ADELANTO then return nil end
  local s = GL.SeccionPorNivel(nivel)
  if not s or s <= tramo then return nil end
  return { motivo = "nivel", s = s, p = 1,
    texto = L"Tienes nivel " .. nivel .. L" y la sección es " .. sec.min .. "-" .. sec.max .. L": pasas a " .. GL.TituloTramo(GL.RUTA.secciones[s]) .. "." }
end

------------------------------------------------------------------------
-- Hacer, deshacer
------------------------------------------------------------------------
local function Aplicar(prop)
  if not enMundoR14 or Modo() == "no" or not GL.PersonajeVivoR14() or not Nivel() or not GL.TransitoLibreR14() then return false end
  if GL.N60 and GL.N60.Activo and GL.N60.Activo() then return false end
  if InCombatLockdown and InCombatLockdown() then return false end
  local db = DB()
  if (prop.clave and prop.clave ~= Clave()) or (prop.ruta and prop.ruta ~= GL.RUTA) then return false end
  if prop.motivo == "saltados" then
    local vigente = Saltados()
    if not vigente or vigente.s ~= prop.s or vigente.p ~= prop.p then return false end
  end
  if prop.motivo == "nivel" then
    local vigente = Adelantado()
    if not vigente or vigente.s ~= prop.s or vigente.p ~= prop.p then return false end
  end
  prop.desde = { db.seccion, db.paso, db.destino }
  prop.foto = GL.FotoItinerario()
  prop.marcasQA = {}
  if prop.posponer then
    local _, p = GL.PasoActual()
    for _, d in ipairs((p and p.wp) or {}) do
      if GL.DestinoHecho(d) == false and GL.Marcar and GL.Marcado and not GL.Marcado("pospuestos", d) then
        GL.Marcar("pospuestos", d, true); prop.marcasQA[#prop.marcasQA+1] = d
      end
    end
  end
  if prop.motivo ~= "nivel" then GL.OmitirItinerario() end
  if not GL.SaltarA(prop.s, prop.p, 1) then
    GL.RestaurarItinerario(prop.foto)
    for _, d in ipairs(prop.marcasQA) do GL.Marcar("pospuestos", d, false) end
    prop.marcasQA = nil
    return false
  end
  prop.hecho = true
  ultimo = Ahora()
  muertes, umbralMuertes = {}, nil
  Apuntar(prop.texto)
  return true
end

local function Deshacer()
  local prop = pendiente
  pendiente = nil
  if not prop then return end
  if prop.hecho and prop.desde then
    descartados[prop.desde[1] .. ":" .. prop.desde[2] .. ":" .. prop.motivo] = true
    elegidoAMano[prop.desde[1] .. ":" .. prop.desde[2]] = true
    GL.RestaurarItinerario(prop.foto)
    if GL.SaltarA(prop.desde[1], prop.desde[2], prop.desde[3]) then
      for _, d in ipairs(prop.marcasQA or {}) do if GL.Marcar then GL.Marcar("pospuestos", d, false) end end
      Apuntar(L"deshecho: " .. prop.texto)
    end
  end
  if GL.Refrescar then GL.Refrescar() end
end

-- QA-13: aviso persistente, sin cuenta atrás. Los botones de la tarjeta y del aviso
-- comparten exactamente la misma decisión. Nunca aplicar una propuesta obsoleta.
local decisionQA, ActualizarDecisionQA
local function VigenteQA(prop)
  return prop and prop == pendiente and not prop.hecho and Modo() ~= "no"
    and prop.clave == Clave() and prop.ruta == GL.RUTA
    and not (GL.N60 and GL.N60.Activo and GL.N60.Activo())
end
local function ConfirmarQA(prop)
  if not VigenteQA(prop) then if ActualizarDecisionQA then ActualizarDecisionQA() end; return false end
  if not Aplicar(prop) then return false end
  pendiente = prop
  if ActualizarDecisionQA then ActualizarDecisionQA() end
  if GL.Refrescar then GL.Refrescar() end
  return true
end
local function RechazarQA(prop)
  if not VigenteQA(prop) then if ActualizarDecisionQA then ActualizarDecisionQA() end; return false end
  descartados[prop.clave .. ":" .. prop.motivo] = true
  if prop.motivo == "muertes" then
    elegidoAMano[prop.clave] = true
    muertes, umbralMuertes = {}, nil
  end
  pendiente = nil
  if ActualizarDecisionQA then ActualizarDecisionQA() end
  if GL.Refrescar then GL.Refrescar() end
  return true
end
ActualizarDecisionQA = function()
  SincronizarMuertes()
  if pendiente and pendiente.ruta and pendiente.ruta ~= GL.RUTA then pendiente = nil end
  if pendiente and not pendiente.hecho and not VigenteQA(pendiente) then pendiente = nil end
  local p = pendiente
  local mostrar = p and not p.hecho and p.motivo == "muertes" and enMundoR14 and GL.PersonajeVivoR14()
    and GL.TransitoLibreR14() and not (InCombatLockdown and InCombatLockdown())
    and not (GL.N60 and GL.N60.Activo and GL.N60.Activo())
  if not mostrar then if decisionQA then decisionQA:Hide() end; return end
  if not decisionQA then
    -- Si la UI no está lista, la tarjeta existente sigue permitiendo decidir.
    if not UIParent or not GL.CrearBoton or not GL.Texto or not GL.Caja then return end
    local f = CreateFrame("Frame", nil, UIParent, PLANTILLA)
    f:SetWidth(344); f:SetHeight(108); f:SetClampedToScreen(true)
    f:SetFrameStrata("DIALOG"); f:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    GL.Caja(f, GL.COLOR.fondo, GL.COLOR.acento)
    f.titulo = GL.Texto(f, "GameFontNormal"); f.titulo:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -9)
    f.titulo:SetText(L"¿Cambiar de paso tras morir?")
    GL.Cabecera103(f, { icono = "Interface\\Icons\\Ability_Creature_Cursed_02", titulo = f.titulo, alto = 32, margen = 10 })
    f.texto = GL.Texto(f, "GameFontHighlightSmall"); f.texto:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -40)
    f.texto:SetWidth(324); f.texto:SetJustifyH("LEFT")
    f.si = GL.CrearBoton(f, L"Cambiar de paso", function() ConfirmarQA(f.prop) end, nil, 22, "accion")
    f.no = GL.CrearBoton(f, L"Seguir aquí", function() RechazarQA(f.prop) end, nil, 22)
    f.si:SetWidth(154); f.no:SetWidth(154)
    f.si:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 10, 9); f.no:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 9)
    f:Hide(); decisionQA = f
  end
  if decisionQA.prop ~= p then
    decisionQA.prop = p
    decisionQA.texto:SetText(p.texto .. "\n" .. L"La guía esperará a que elijas.")
    local h = GL.Alto and GL.Alto(decisionQA.texto, decisionQA.texto:GetText(), 13, 324) or 52
    decisionQA:SetHeight(math.max(118, 76 + h))
  end
  decisionQA:Show()
end

local function Mirar()
  if not enMundoR14 then return end
  if not GL.RUTA or not GL.frame or not GL.EstadoPaso or not GL.SaltarA then return end
  if Modo() == "no" then pendiente = nil; ActualizarDecisionQA(); return end
  if GL.N60 and GL.N60.Activo and GL.N60.Activo() then pendiente = nil; ActualizarDecisionQA(); return end
  ActualizarDecisionQA()
  if not GL.PersonajeVivoR14() or not Nivel() then return end
  if InCombatLockdown and InCombatLockdown() then return end
  if not GL.TransitoLibreR14() then return end
  local db = DB()
  local clave = Clave()
  -- volver atrás no lo hace la guía: si el paso retrocede, lo has elegido tú
  local indice = GL.PosicionEnRuta and GL.PosicionEnRuta()
  if indiceAntes and indice and indice < indiceAntes and not (pendiente and pendiente.hecho) then elegidoAMano[clave] = true end
  indiceAntes = indice
  SincronizarMuertes()
  if pendiente and not pendiente.hecho then
    -- la propuesta ya no vale si te has movido
    if pendiente.clave ~= clave then pendiente = nil
    elseif pendiente.motivo == "nivel" then
      local vigente = Adelantado()
      if not vigente or vigente.s ~= pendiente.s or vigente.p ~= pendiente.p then pendiente = nil end
    end
  end
  if pendiente and pendiente.hecho and Ahora() - ultimo > 300 then pendiente = nil end   -- el aviso de lo hecho se va solo
  -- Una decisión de muerte pendiente no se sustituye por recálculos de nivel ni caduca.
  if pendiente and not pendiente.hecho and pendiente.motivo == "muertes" then return end
  -- La decisión por muertes tiene prioridad, aun durante la espera entre otros recálculos.
  local okM, muerte = pcall(Muertes)
  if okM and muerte and not descartados[clave .. ":muertes"] then
    muerte.clave, muerte.ruta = clave, GL.RUTA
    pendiente = muerte
    ActualizarDecisionQA()
    if GL.Refrescar then GL.Refrescar() end
    return
  elseif not okM and GL.Fallo then GL.Fallo("recalcular", muerte) end
  if Ahora() - ultimo < ESPERA then return end
  if pendiente and not pendiente.hecho then return end
  local prop
  for _, caso in ipairs({ Adelantado, Saltados }) do
    local ok, r = pcall(caso)
    if ok and r then
      local manual = elegidoAMano[clave] and r.motivo ~= "muertes"
      if not manual and not descartados[clave .. ":" .. r.motivo] then prop = r; break end
    elseif not ok and GL.Fallo then GL.Fallo("recalcular", r) end
  end
  if not prop then return end
  prop.clave, prop.ruta = clave, GL.RUTA
  if Modo() == "auto" then
    if not Aplicar(prop) then return end
    pendiente = prop
    if GL.LanzarAvisoFuera and not (GL.frame:IsShown() and (db.tamano or "completo") == "completo") then
      pcall(GL.LanzarAvisoFuera, L"Ruta recalculada", prop.texto, false, "guia")
    end
    if GL.Mensaje then GL.Mensaje(L"ruta recalculada. " .. prop.texto .. L" (Deshacer en la pestaña Guía.)") end
  else
    pendiente = prop
    ultimo = Ahora()
  end
  if GL.Refrescar then GL.Refrescar() end
end
GL.MirarRecalculo = Mirar

------------------------------------------------------------------------
-- Tarjeta en la pestaña Guía
------------------------------------------------------------------------
local tarjeta
local function Tarjeta(panel, y, ancho)
  if tarjeta then tarjeta:Hide() end
  if not pendiente or Modo() == "no" then return 0 end
  if not tarjeta then
    tarjeta = CreateFrame("Frame", nil, panel, PLANTILLA)
    tarjeta.icono = tarjeta:CreateTexture(nil, "ARTWORK")
    tarjeta.icono:SetSize(16, 16)
    tarjeta.icono:SetPoint("TOPLEFT", tarjeta, "TOPLEFT", 8, -7)
    tarjeta.icono:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    tarjeta.texto = GL.Texto(tarjeta, "GameFontHighlightSmall")
    tarjeta.texto:SetPoint("TOPLEFT", tarjeta, "TOPLEFT", 30, -8)
    if tarjeta.texto.SetJustifyH then tarjeta.texto:SetJustifyH("LEFT") end
    tarjeta.si = GL.CrearBoton(tarjeta, L"Deshacer", function()
      if pendiente and not pendiente.hecho then
        ConfirmarQA(pendiente)
      else
        Deshacer()
      end
    end, nil, 18, "accion")
    tarjeta.si:SetWidth(78)
    tarjeta.no = GL.CrearBoton(tarjeta, L"Vale", function()
      if pendiente and not pendiente.hecho then RechazarQA(pendiente)
      else pendiente = nil; ActualizarDecisionQA(); if GL.Refrescar then GL.Refrescar() end end
    end, nil, 18)
    tarjeta.no:SetWidth(52)
    tarjeta.no:SetPoint("TOPRIGHT", tarjeta, "TOPRIGHT", -4, -4)
    tarjeta.si:SetPoint("RIGHT", tarjeta.no, "LEFT", -4, 0)
    tarjeta.texto:SetPoint("RIGHT", tarjeta.si, "LEFT", -6, 0)
  end
  tarjeta:SetParent(panel)
  local a = GL.COLOR.acento
  GL.Caja(tarjeta, { a[1], a[2], a[3], 0.10 }, { a[1], a[2], a[3], 0.55 })
  local titulo = pendiente.hecho and L"Ruta recalculada" or L"¿Recalcular la ruta?"
  tarjeta.texto:SetText(C.AMARILLO .. titulo .. C.FIN .. "\n" .. pendiente.texto)
  if pendiente.hecho then
    tarjeta.si.texto:SetText(L"Deshacer"); tarjeta.no.texto:SetText(L"Vale")
  else
    tarjeta.si.texto:SetText(L"Recalcular"); tarjeta.no.texto:SetText(L"No")
  end
  local h = math.max(30, ((tarjeta.texto.GetStringHeight and tonumber(tarjeta.texto:GetStringHeight())) or 24) + 14)
  tarjeta:ClearAllPoints()
  tarjeta:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  tarjeta:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -y)
  tarjeta:SetHeight(h)
  tarjeta:Show()
  return h
end
table.insert(GL.tarjetasGuia, 1, Tarjeta)

------------------------------------------------------------------------
-- Eventos y ajuste
------------------------------------------------------------------------
local ev = CreateFrame("Frame")
GL.Evento(ev, "PLAYER_DEAD")
GL.Evento(ev, "PLAYER_ALIVE")
GL.Evento(ev, "PLAYER_UNGHOST")
GL.Evento(ev, "PLAYER_REGEN_ENABLED")
GL.Evento(ev, "PLAYER_REGEN_DISABLED")
GL.Evento(ev, "PLAYER_LEVEL_UP")
GL.Evento(ev, "QUEST_TURNED_IN")
GL.Evento(ev, "ZONE_CHANGED_NEW_AREA")
GL.Evento(ev, "PLAYER_LEAVING_WORLD")
GL.Evento(ev, "PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(_, evento)
  if evento == "PLAYER_LEAVING_WORLD" then
    enMundoR14 = false
    generacionR14 = generacionR14 + 1
    if pendiente and not pendiente.hecho and pendiente.motivo ~= "muertes" then pendiente = nil end
    ActualizarDecisionQA()
    return
  elseif evento == "PLAYER_ENTERING_WORLD" then
    enMundoR14 = true
    generacionR14 = generacionR14 + 1
  end
  if not enMundoR14 then return end
  if evento == "PLAYER_REGEN_DISABLED" then ActualizarDecisionQA(); return end
  if evento == "PLAYER_DEAD" then
    if Modo() ~= "no" and not (GL.N60 and GL.N60.Activo and GL.N60.Activo()) then RegistrarMuerte() end
    ActualizarDecisionQA()
  end
  local generacion = generacionR14
  local ejecutado = false
  local function ejecutar()
    if ejecutado or not enMundoR14 or generacion ~= generacionR14 then return end
    ejecutado = true
    pcall(Mirar)
  end
  if C_Timer and C_Timer.After then
    local ok, resultado = pcall(C_Timer.After, 2, ejecutar)
    if not ok or resultado == false then ejecutar() end
  else ejecutar() end
end)
local reloj = 0
ev:SetScript("OnUpdate", function(_, dt)
  reloj = reloj + (dt or 0)
  if reloj < 15 then return end
  reloj = 0
  pcall(Mirar)
end)

-- Cambiar manualmente de paso o de modo invalida la propuesta antes del siguiente tick.
if GL.trasRefrescar then table.insert(GL.trasRefrescar, ActualizarDecisionQA) end
GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "recalcular", "Recalcular la ruta",
  "Si mueres 3 veces en menos de 10 min en el mismo paso, siempre se pregunta antes de cambiar. Para los demás recálculos: Sola, Preguntar o No. No desactiva todos los recálculos.",
  function() return Modo() end, function(v) DB().recalcular = v; pendiente = nil; muertes, umbralMuertes = {}, nil; ActualizarDecisionQA(); if GL.Refrescar then GL.Refrescar() end end,
  pestana = "paso", opciones = { { "auto", "Sola" }, { "preguntar", "Preguntar" }, { "no", "No" } } })

GL._recalcular = { Mirar = Mirar, Saltados = Saltados, Muertes = Muertes, Adelantado = Adelantado, Deshacer = Deshacer,
  Pendiente = function() return Modo() ~= "no" and pendiente or nil end, Olvidar = function() pendiente = nil; ActualizarDecisionQA(); if GL.Refrescar then GL.Refrescar() end end, Muerte = RegistrarMuerte,
  Confirmar = ConfirmarQA, Rechazar = RechazarQA, ActualizarDecision = ActualizarDecisionQA,
  Reiniciar = function() ultimo = -1000; pendiente = nil; descartados = {}; elegidoAMano = {}; indiceAntes = nil; muertes, umbralMuertes, claveMuertes, rutaMuertes = {}, nil, nil, nil; ActualizarDecisionQA() end }
