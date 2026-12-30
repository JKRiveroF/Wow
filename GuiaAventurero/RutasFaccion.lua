-- Dos rutas de leveo. La clase solo se consulta para cargar el panel de personaje.
local _, GL = ...
local origen = {
  Human = "Elwynn", Dwarf = "DunMorogh", Gnome = "DunMorogh", NightElf = "Teldrassil",
  Orc = "Durotar", Troll = "Durotar", Tauren = "Mulgore", Scourge = "Tirisfal", Skyborne = "Zephras",
}
local razas = {
  Alliance = { "Human", "Dwarf", "Gnome", "NightElf", "Skyborne" },
  Horde = { "Orc", "Troll", "Tauren", "Scourge", "Skyborne" },
}

function GL.FaccionJugador()
  local f = UnitFactionGroup and UnitFactionGroup("player")
  if razas[f] then return f end
  local raza = GL.Raza()
  if raza == "Skyborne" then
    local id = select(3, UnitRace("player"))
    if id == 95 then return "Alliance" end
    if id == 96 then return "Horde" end
    return nil
  end
  for lado, lista in pairs(razas) do
    for _, token in ipairs(lista) do if token == raza then return lado end end
  end
end

function GL.RutaPermitida(id)
  for _, r in ipairs(GuiaAventurero_Rutas or {}) do
    if r.id == id and (r.propia or r.faccion == GL.FaccionJugador()) then return r end
  end
end

-- Una raza ausente o incompatible no debe desactivar el panel de clase.
-- Solo aceptar campos idénticos en todos los perfiles válidos del bando.
-- Nunca atribuir una raza, un id de migración, un instructor o un destino ficticio.
local function Iguales(a, b)
  if a == b then return true end
  if type(a) ~= "table" or type(b) ~= "table" then return false end
  for k, v in pairs(a) do if not Iguales(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end
local function DatosComunes(r, perfil, lado)
  local comunes
  for _, token in ipairs(razas[lado] or {}) do
    local candidato = {}
    perfil(candidato, token, lado)
    if candidato.idPerfil then
      if not comunes then
        comunes = candidato
      else
        for k, v in pairs(comunes) do
          if not Iguales(v, candidato[k]) then comunes[k] = nil end
        end
      end
    end
  end
  if not comunes then return end
  for _, k in ipairs({ "icono", "ramas", "talentos", "talentosIntro", "equipo", "especialidades",
      "hechizos", "entrenamiento", "ramaHechizo", "hechizosExtra" }) do r[k] = comunes[k] end
end
function GL.CargarPerfil(r)
  if UnitClass then r.clase = select(2, UnitClass("player")) end
  local perfil = GL.perfiles and GL.perfiles[r.clase]
  if perfil then
    local lado = r.faccion or GL.FaccionJugador()
    perfil(r, GL.Raza(), lado)
    if not r.idPerfil then DatosComunes(r, perfil, lado) end
  end
  r.talentos = r.talentos or {}
  r.profesiones = r.profesiones or {}
end

-- El acceso al instructor sigue disponible aunque no haya pasos de entrenamiento.
function GL.InstructorCercano(r, zona)
  local mapa, nivel = GL.MapaUnidadR14(), GL.NivelJugadorR14() or 1
  local mejor, distancia, prioridad
  for _, d in ipairs(r.instructoresClase or {}) do
    if (not zona or d.z == zona) and (d.m == 2521) == (mapa == 2521) then
      local dist
      if GL.Vector then
        local ok, este, _, metros = pcall(GL.Vector, d)
        if ok and este then dist = metros end
      end
      local valor = (d.m == mapa and 0 or 1e7) + (dist or (1e6 + math.abs(nivel - d.nivelZona)))
      if not prioridad or valor < prioridad then mejor, distancia, prioridad = d, dist, valor end
    end
  end
  return mejor, distancia
end

local function TextoDestinos(wp)
  -- Al cargar la ruta, el texto es parte de la identidad del paso y no cambia; después se enseña con frases.
  if GL.frasesRuta and GL.FrasesDestinos then return GL.FrasesDestinos(wp) end
  local nombres = {}
  for _, d in ipairs(wp) do nombres[#nombres + 1] = d.n end
  return table.concat(nombres, " · ")
end

-- Para los pasos divididos por nivel se usan los nombres ya traducidos de cada destino.
function GL.TextosRuta(r)
  if not r.inicio then return end
  for _, s in ipairs(r.secciones) do
    for _, p in ipairs(s.pasos) do
      if p.resumenDestinos then p.t = TextoDestinos(p.wp) end
    end
  end
end

-- Al desembarcar antes del nivel previsto, elegir el apoyo del continente actual.
local zonasAlianza = {
  [1416]="Elwynn", [1429]="Elwynn", [1453]="Elwynn", [1436]="Elwynn", [1433]="Elwynn",
  [1437]="DunMorogh", [1432]="DunMorogh", [1426]="DunMorogh", [1455]="DunMorogh",
  [1438]="Teldrassil", [1457]="Teldrassil", [1439]="Teldrassil",
}
local zonasHorda = {
  [1412]="Mulgore", [1456]="Mulgore", [1411]="Durotar", [1454]="Durotar", [1413]="Durotar",
  [1420]="Tirisfal", [1421]="Tirisfal", [1458]="Tirisfal",
}
-- «Mi nivel» también debe respetar el viaje si se hizo antes de lo previsto.
local function LimitesZona(r, nivel, cantidad)
  if not r.inicio then return 1, cantidad end
  local mapa = GL.MapaUnidadR14()
  if r.inicio == "Zephras" then
    if mapa == 2521 then return 1, 4 end
    if zonasAlianza[mapa] or zonasHorda[mapa] then return 5, cantidad end
  elseif nivel <= 22 and r.inicio == "Teldrassil" then
    if mapa == 1438 or mapa == 1457 then return 1, 4 end
    if mapa == 1439 then return 5, 7 end
    if zonasAlianza[mapa] then return 7, cantidad end
  elseif nivel <= 22 and r.inicio == "Tirisfal" then
    if zonasHorda[mapa] == "Tirisfal" then return 1, 4 end
    if zonasHorda[mapa] then return 5, cantidad end
  end
  return 1, cantidad
end
-- Un personaje que visita otra zona o una capital antes de tiempo sigue en la sección de su nivel: el viaje solo
-- recorta las secciones anteriores cuando su nivel ya alcanza la primera que queda.
function GL.LimitesInicio(r, nivel, cantidad)
  local inicio, fin = LimitesZona(r, nivel, cantidad)
  local primera = r.secciones and r.secciones[inicio]
  if inicio > 1 and primera and type(nivel) == "number" and type(primera.min) == "number" and nivel < primera.min then return 1, fin end
  return inicio, fin
end

local function SitioXP(nivel, r, dinamico)
  if not r or not r.inicio then return end
  if GL.apoyoXP[r.faccion][nivel] then return GL.apoyoXP[r.faccion][nivel] end
  local base = r.inicio
  local mapa = dinamico and GL.MapaUnidadR14()
  if base == "Zephras" and (nivel >= 13 or (mapa and mapa ~= 2521)) then
    base = r.faccion == "Alliance" and "Elwynn" or "Mulgore"
  end
  if mapa and mapa ~= 2521 then
    local zonas = r.faccion == "Alliance" and zonasAlianza or zonasHorda
    base = zonas[mapa] or base
    -- El tramo de Elwynn del 18 al 19 ya está en Costa Oscura.
    if base == "Elwynn" and nivel >= 18 then base = "DunMorogh" end
  end
  return GL.apoyoXP[base][nivel]
end

-- El indicador, la tarjeta y la franja identifican el destino por referencia.
-- Compartir el punto durante las reevaluaciones de una misma espera.
local destinoXP
local function Meta(nivel, r, apoyo, minimo)
  local sitio = SitioXP(nivel - 1, r, not apoyo)
  local paso = { meta = nivel, comprobar = { nivel = nivel } }
  if apoyo and nivel < 60 then
    -- Conserva la posición de las notas y los tiempos de la primera candidata.
    -- La experiencia intermedia es opcional, solo un requisito real detiene la guía.
    paso.aplazado = true
    paso.t = GL.ingles and ("Optional XP towards level " .. nivel .. ".") or
        ("Experiencia opcional para el nivel " .. nivel .. ".")
  elseif minimo then
    paso.t = GL.ingles and ("The next quest requires level " .. minimo .. ".") or
        ("La siguiente misión requiere nivel " .. minimo .. ".")
  elseif nivel == 60 then
    paso.t = GL.ingles and "Reach level 60 to finish the route." or "Alcanza el nivel 60 para terminar la ruta."
  else
    paso.t = GL.ingles and ("Reach level " .. nivel .. " before continuing.") or ("Sube al nivel " .. nivel .. " para continuar.")
  end
  if sitio then
    local nombre = sitio[GL.ingles and 6 or 5]
    paso.t = paso.t .. (GL.ingles and " Turn in nearby quests or look for " or " Entrega misiones cercanas o busca ") ..
        nombre .. " (" .. sitio[7] .. (sitio[7] ~= sitio[8] and "-" .. sitio[8] or "") .. ")."
    local d = not apoyo and destinoXP
    if not d or d.m ~= sitio[1] or d.x ~= sitio[3] or d.y ~= sitio[4] or d.n ~= nombre then
      d = { m = sitio[1], z = sitio[2], x = sitio[3], y = sitio[4], n = nombre }
      if not apoyo then GL.TraducirDestino(d); destinoXP = d end
    end
    paso.wp = { d }
  end
  return paso
end

function GL.InicioJugador(faccion)
  -- Las API pueden discrepar durante la carga. No invocar un inicio del otro bando.
  local token = GL.Raza()
  for _, permitida in ipairs(razas[faccion] or {}) do
    if token == permitida then return origen[token] end
  end
  return faccion == "Alliance" and "Elwynn" or "Durotar"
end

function GL.RegistrarFaccion(id, nombre, faccion, inicios, comun)
  GuiaAventurero_Rutas = GuiaAventurero_Rutas or {}
  local ruta = { id = id, nombre = nombre, faccion = faccion, razas = razas[faccion] }
  function ruta.cargar(r)
    GL.frasesRuta, r.retocada = nil, nil   -- Rutas/Retoques.lua: se retoca después de comprobar el guardado
    r.inicio = GL.InicioJugador(faccion)
    r.claveTiempos = id .. "_" .. r.inicio
    r.secciones = {}
    inicios[r.inicio](r.secciones)
    comun(r.secciones)
    for i, s in ipairs(r.secciones) do
      s.max = r.secciones[i + 1] and r.secciones[i + 1].min or 60
      local pasos, nivel = {}, s.min
      local function Hasta(meta)
        while nivel < meta do
          nivel = nivel + 1
          pasos[#pasos + 1] = Meta(nivel, r, true)
        end
      end
      for _, p in ipairs(s.pasos) do
        Hasta(p.nivel)
        if not p.t then p.resumenDestinos = true end
        pasos[#pasos + 1] = p
      end
      Hasta(s.max)
      s.pasos = pasos
    end
    if GL.AnadirZonasNuevas then GL.AnadirZonasNuevas(r.secciones, faccion) end   -- Rutas/ZonasNuevas.lua
    GL.TextosRuta(r)
    r.nombresPropios = GL.nombresRuta
    GL.CargarPerfil(r)
  end
  table.insert(GuiaAventurero_Rutas, ruta)
end

-- El nivel sugerido puede ser superior al mínimo que comprueba el servidor.
function GL.PuedeAceptarRuta(q, entregas)
  local req = GL.requisitosRuta[q]
  local nivel = GL.NivelJugadorR14()
  if not req or not nivel or (req.hasta and nivel > req.hasta) then return false end
  -- R37: conservar las entregas previstas DENTRO del paso para representar
  -- cadenas consecutivas, pero no convertir un historial desconocido en no.
  local function hecha(id)
    if entregas and entregas[id] then return true end
    if GL.HistorialRequisitoR37 then return GL.HistorialRequisitoR37(id) end
    return GL.MisionCompletada(id)
  end
  local incierto = false
  if req.desde then
    local h, d = hecha(req.desde), GL.MisionEnDiario(req.desde)
    if h ~= true and d ~= true then
      if h == false and d == false then return false end
      incierto = true
    end
  end
  if req.antesDe then
    local h = hecha(req.antesDe)
    if h == true then return false end
    if h == nil then incierto = true end
  end
  if req.desactiva and not (entregas and entregas[req.desactiva]) then
    local d = GL.MisionEnDiario(req.desactiva)
    if d == true then return false end
    if d == nil then incierto = true end
  end
  if req.todas then
    for _, id in ipairs(req.todas) do
      local h = hecha(id)
      if h == false then return false end
      if h == nil then incierto = true end
    end
  end
  if req.alguna then
    local cumple, duda = false, false
    for _, id in ipairs(req.alguna) do
      local h = hecha(id)
      if h == true then cumple = true; break end
      if h == nil then duda = true end
    end
    if not cumple then
      if not duda then return false end
      incierto = true
    end
  end
  if req.excluye then
    for _, id in ipairs(req.excluye) do
      local h, d = hecha(id), GL.MisionEnDiario(id)
      if h == true or d == true then return false end
      if h == nil or d == nil then incierto = true end
    end
  end
  if incierto then return false, nil, true end
  -- Solo devolver el mínimo cuando el nivel sea el único impedimento.
  if nivel < req[1] then return false, req[1] end
  return true
end

-- Aprovechar las misiones ya recogidas en un grupo mixto antes de pedir XP.
-- Consultar sus destinos originales sin mover el índice de las recogidas pendientes.
local rutaIndexada, seccionesIndexadas, objetivos
local function ObjetivosMision(q)
  if rutaIndexada ~= GL.RUTA or seccionesIndexadas ~= GL.RUTA.secciones then
    rutaIndexada, seccionesIndexadas, objetivos = GL.RUTA, GL.RUTA.secciones, {}
    for _, sec in ipairs(GL.RUTA.secciones) do
      for _, paso in ipairs(sec.pasos) do
        for _, d in ipairs(paso.wp or {}) do
          if d.q and (d.a == "C" or d.a == "T") then
            local lista = objetivos[d.q] or {}
            lista[#lista + 1] = d
            objetivos[d.q] = lista
          end
        end
      end
    end
  end
  return objetivos[q] or {}
end

local function PendientesDelGrupo(wp)
  local pendientes = {}
  for _, d in ipairs(wp) do
    if d.a == "A" and GL.MisionEnDiario(d.q) and GL.RUTA then
      for _, siguiente in ipairs(ObjetivosMision(d.q)) do
        if not GL.DestinoHecho(siguiente) then
          pendientes[#pendientes + 1] = siguiente
          break
        end
      end
    end
  end
  return pendientes
end

-- Una vista temporal mantiene los índices guardados y permite volver a evaluar el diario.
-- Las entregas anteriores dentro del propio paso pueden desbloquear la siguiente recogida.
function GL.PasoDisponible(p)
  if not p or not (p.nivel or p.meta) then return p end
  local nivel = GL.NivelJugadorR14()
  if not nivel then return { t = GL.ingles and "Waiting for player level." or "Esperando el nivel del personaje.", espera = true } end
  if p.meta and nivel == 60 and p.meta == 60 then
    return { meta = 60, comprobar = p.comprobar, t = GL.ingles and "Level 60 reached!" or "¡Has llegado al nivel 60!" }
  end
  if p.meta then
    if nivel < p.meta - 1 then return Meta(nivel + 1, GL.RUTA, p.aplazado) end
    return p
  end
  local mapa = p.extra and GL.MapaUnidadR14()
  local estilo = GuiaAventureroDB and GuiaAventureroDB.estiloRuta or "normal"
  -- R6: nivel de ruta recomendado, no máximo de aceptación. Recuperar extras
  -- locales hasta tres niveles por encima (Normal/Mazmorras) o sin ese límite
  -- en Completa. Nunca enviar al jugador a otro mapa para recuperar una extra.
  -- La que ha elegido el itinerario (Itinerario.lua) se enseña desde que toca, también durante el viaje.
  local localExtra = p.extra and mapa and p.wp[1] and
      (mapa == p.wp[1].m or (GL.EnMapaR14 and GL.EnMapaR14(p.wp[1].m)) or (GL.ExtraProgramada and GL.ExtraProgramada(p)))
  local atrasada = p.extra and nivel > p.nivel
  local omitirExtra = p.extra and (estilo == "rapida" or
      (mapa and not localExtra) or
      (atrasada and (not localExtra or (estilo ~= "completa" and nivel > p.nivel + 3))))
  local faltaNivel, diarioIncierto, cadenaIncierta
  local soloNulas = true   -- lo único que falta no da experiencia: el texto del paso sigue valiendo
  local wp, activas, entregas = {}, {}, {}
  for _, d in ipairs(p.wp) do
    local q = d.q
    -- R29: si esta misión ya ha sido incluida en el grupo, sus siguientes
    -- destinos conservan la decisión; no repetir una consulta que no se usa.
    local diario = q and not activas[q] and GL.MisionEnDiario(q)
    local incluir = not q or activas[q] or diario or GL.MisionCompletada(q)
    if q and not incluir and diario == nil then diarioIncierto = true end
    if not incluir and d.a == "A" and not omitirExtra then
      local minimo, requisitoIncierto
      incluir, minimo, requisitoIncierto = GL.PuedeAceptarRuta(q, entregas)
      if requisitoIncierto then diarioIncierto, cadenaIncierta = true, true end
      if incluir and GL.sinExperienciaRuta[q] and estilo ~= "completa" then incluir = false end   -- se puede aceptar, pero no aporta
      if minimo and not p.extra and not GL.DestinoHecho(d) then
        faltaNivel = math.min(minimo, faltaNivel or minimo)
      end
    end
    if not incluir and not GL.sinExperienciaRuta[q] then soloNulas = false end
    if incluir then
      wp[#wp + 1] = d
      if q then
        activas[q] = true
        if d.a == "T" then entregas[q] = true end
      end
    end
  end
  if #wp == #p.wp then return p end
  -- En grupos mixtos se hacen primero las misiones accesibles. Si solo quedan
  -- recogidas bloqueadas por nivel, mantener el índice y reevaluarlo al subir.
  if faltaNivel and GL.EstadoPaso({ wp = wp }) ~= "pendiente" then
    local pendientes = PendientesDelGrupo(wp)
    if #pendientes > 0 then return { wp = pendientes, t = TextoDestinos(pendientes) } end
    return Meta(nivel + 1, GL.RUTA, false, faltaNivel)
  end
  if diarioIncierto and (#wp == 0 or GL.EstadoPaso({ wp = wp }) == "hecho") then
    -- nil no significa que la misión no esté aceptada: no perder el paso.
    if cadenaIncierta then
      return { espera = true, t = GL.ingles and "Waiting for quest requirements to be confirmed." or
          "Esperando a que se confirmen los requisitos de misión." }
    end
    return { espera = true, t = GL.ingles and "Quest log not available yet. Wait for it to update before continuing." or
        "El diario de misiones aún no está disponible. Espera a que se actualice antes de continuar." }
  end
  if #wp == 0 then
    return { aplazado = true, noAplicableR5 = true, t = GL.ingles and "Step not applicable to your character. Continue to the next available task." or
        "Paso no aplicable a tu personaje. Continúa con la siguiente tarea disponible." }
  end
  return { wp = wp, t = soloNulas and p.t or TextoDestinos(wp), comprobar = p.comprobar, viaje = p.viaje }
end

-- R2: recomendaciones de objetivos ya aceptados en un mismo recorrido.
-- La vista adelanta puntos originales; no mueve pasos ni elimina su respaldo.
-- Se mantienen los índices de sección/paso, las notas y la migración de Codex.
local DisponibleSinAgrupar = GL.PasoDisponible
local agrupacionesR2 = {
  [56] = { q = 101, m = 1431, nivel = 26, entrega = true },
  [929] = { q = 488, m = 1438, nivel = 6, antes = true },
  [6381] = { q = 6393, m = 1442, nivel = 25 },
}
function GL.PasoDisponible(p)
  local vista = DisponibleSinAgrupar(p)
  if not p or not p.nivel or p.extra or not GL.RUTA or not GL.RUTA.inicio or not vista or not vista.wp then return vista end
  for i, d in ipairs(vista.wp) do
    local a = d.a == "C" and agrupacionesR2[d.q]
    if a and a.m == d.m and a.nivel == p.nivel and
       (GL.MisionEnDiario(a.q) == true or GL.MisionCompletada(a.q)) then
      local c, t
      for _, o in ipairs(ObjetivosMision(a.q)) do
        if o.m == a.m then
          if o.a == "C" then c = c or o elseif o.a == "T" then t = t or o end
        end
      end
      if c then
        local existe = false
        for _, o in ipairs(vista.wp) do if o.q == a.q then existe = true; break end end
        if not existe then
          local copia, wp = {}, {}
          for k, v in pairs(vista) do copia[k] = v end
          for j, o in ipairs(vista.wp) do
            if j == i and a.antes then wp[#wp+1] = c end
            wp[#wp+1] = o
            if j == i and not a.antes then wp[#wp+1] = c end
            if a.entrega and t and o.q == d.q and o.a == "T" then
              wp[#wp+1] = t
            end
          end
          copia.wp = wp
          copia.t = (vista.t or TextoDestinos(vista.wp)) .. (GL.ingles and " Also work on the nearby quest before returning: " or
              " Aprovecha el trayecto y realiza también la misión cercana: ") .. c.n .. "."
          return copia
        end
      end
    end
  end
  return vista
end

-- R4: recogida anticipada consultiva en Camposanto. La misión original
-- sigue siendo obligatoria en su posición original; nunca bloquear por el aviso.
local DisponibleR2 = GL.PasoDisponible
function GL.PasoDisponible(p)
  local vista = DisponibleR2(p)
  if not p or not vista or not vista.wp or p.extra or p.nivel~=2 or not GL.RUTA
     or GL.RUTA.faccion~="Horde" or GL.RUTA.inicio~="Tirisfal" then return vista end
  local activa = GL.MisionEnDiario(376)
  local hecha = GL.MisionCompletada(376)
  local aviso, objetivo
  for _,d in ipairs(vista.wp) do
    if d.q==364 and d.m==1420 then
      if (d.a=="A" or d.a=="C") and activa==false and hecha==false and GL.PuedeAceptarRuta(376) then aviso=true end
      if d.a=="C" and (activa==true or hecha==true) then
        for _,o in ipairs(ObjetivosMision(376)) do if o.a=="C" and o.m==1420 then objetivo=o;break end end
      end
    end
  end
  if not aviso and not objetivo then return vista end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  if aviso then
    local huecos=GL.HuecosDiarioR18() or (GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() and 0 or nil)
    local reserva=GL.MisionEnDiario(364)==true and 0 or 1
    if huecos~=nil and huecos<=reserva then return vista end
    copia.t=(vista.t or TextoDestinos(vista.wp))..(GL.ingles and " If you are still in Deathknell, before leaving, if offered and you have room in your quest log, also accept The Damned from Novice Elreth (30.9, 66.0). If unavailable, follow the original route." or " Si sigues en Camposanto, antes de salir, si está disponible y tienes espacio en el diario, acepta también Los Malditos del Novicio Elreth (30,9; 66,0). Si no está disponible, sigue la ruta original.")
  elseif objetivo then
    local wp={};local existe=false
    for _,d in ipairs(vista.wp) do if d==objetivo then existe=true end end
    if existe then return vista end
    for _,d in ipairs(vista.wp) do
      wp[#wp+1]=d
      if d.q==364 and d.a=="C" then wp[#wp+1]=objetivo end
    end
    copia.wp=wp
    copia.t=(vista.t or TextoDestinos(vista.wp))..(GL.ingles and " Complete The Damned on the same outing if accepted; then return to Deathknell." or " Completa también Los Malditos durante la misma salida si la has aceptado; después regresa a Camposanto.")
  end
  return copia
end

-- R7: circuito de los cinco encargos iniciales de los magos sangrientos.
-- No incluir las versiones repetibles ni modificar los pasos persistentes.
local DisponibleR4 = GL.PasoDisponible
local grupoR7 = { [2583]=true, [2585]=true, [2581]=true, [2601]=true, [2603]=true }
local rutaR7, seccionesR7, puntosR7
local function PuntosCircuitoR7(r)
  if rutaR7 == r and seccionesR7 == r.secciones then return puntosR7 end
  rutaR7, seccionesR7, puntosR7 = r, r.secciones, {}
  for _,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      local a,c,t = p.wp and p.wp[1], p.wp and p.wp[2], p.wp and p.wp[3]
      if p.extra and p.nivel==50 and a and c and t and #p.wp==3 and grupoR7[a.q]
        and a.a=="A" and c.a=="C" and t.a=="T" and a.q==c.q and a.q==t.q
        and a.m==1419 and c.m==1419 and t.m==1419 then
        puntosR7[a.q]={ paso=p, A=a, C=c, T=t }
      end
    end
  end
  return puntosR7
end
function GL.PasoDisponible(p)
  local vista=DisponibleR4(p)
  local r=GL.RUTA
  local a=p and p.extra and p.nivel==50 and p.wp and p.wp[1]
  if not a or not grupoR7[a.q] or a.m~=1419 or not vista or not vista.wp
    or not r or r.propia or not r.inicio then return vista end
  local mapa=GL.MapaUnidadR14()
  if not mapa or (mapa~=1419 and not (GL.EnMapaR14 and GL.EnMapaR14(1419))) then return vista end
  local puntos=PuntosCircuitoR7(r)
  if not puntos[a.q] or puntos[a.q].paso~=p then return vista end
  local estilo=GuiaAventureroDB and GuiaAventureroDB.estiloRuta or "normal"
  local nivel=GL.NivelJugadorR14()
  local aviso, incluidas, activas={}, {}, 0
  local orden=r.faccion=="Horde" and {2601,2581,2583,2585,2603} or {2583,2581,2585,2601,2603}
  for _,q in ipairs(orden) do
    local o=puntos[q]
    if o and q~=a.q then
      local activa=GL.MisionEnDiario(q)
      local hecha=GL.MisionCompletada(q)
      if (activa==true and GL.MisionFallidaR51(q)~=true) or hecha==true then
        incluidas[q]=true
        if activa==true and hecha~=true then activas=activas+1 end
      elseif activa==false and hecha==false and estilo~="rapida" and nivel
        and (estilo=="completa" or nivel<=53) and GL.PuedeAceptarRuta(q) and not GL.DestinoHecho(o.A) then
        aviso[#aviso+1]=o.A.n
      end
    end
  end
  local aplazadas=0
  local huecos=GL.HuecosDiarioR18() or (GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() and 0 or nil)
  if huecos~=nil then
    local libres=math.max(0,huecos-(GL.MisionEnDiario(a.q)==true and 0 or 1))
    aplazadas=math.max(0,#aviso-libres)
    for i=#aviso,libres+1,-1 do aviso[i]=nil end
  end
  if #aviso==0 and aplazadas==0 and activas==0 then return vista end
  local copia={}; for k,v in pairs(vista) do copia[k]=v end
  local texto=vista.t or TextoDestinos(vista.wp)
  if #aviso>0 then
    texto=texto..(GL.ingles and " Before leaving the bloodmages, if offered and you have quest log space, also accept: " or
      " Antes de salir de los magos sangrientos, si están disponibles y tienes espacio en el diario, recoge también: ")..table.concat(aviso," · ").."."
  end
  if aplazadas>0 then
    texto=texto..(GL.ingles and " Quest log: " or " Diario: ")..aplazadas..(GL.ingles and " companion pickup(s) deferred for space; turn in finished quests and check again." or " recogida(s) de compañía aplazada(s) por espacio; entrega las misiones terminadas y vuelve a comprobar.")
  end
  if activas>0 then
    incluidas[a.q]=true
    local wp={puntos[a.q].A}
    -- Todas las recogidas de compañía son consultivas; solo se adelantan
    -- objetivos y entregas de misiones aceptadas o ya completadas.
    for _,accion in ipairs({"C","T"}) do
      for _,q in ipairs(orden) do if incluidas[q] then wp[#wp+1]=puntos[q][accion] end end
    end
    copia.wp=wp
    texto=texto..(GL.ingles and " Complete the accepted quests together before returning to the bloodmages. Loot for all of them; each turn-in consumes its own ingredients." or
      " Completa juntas las misiones aceptadas antes de regresar a los magos sangrientos. Recoge botín para todas: cada entrega consume sus propios ingredientes.")
  end
  copia.t=texto
  return copia
end

-- R8: motor reutilizable para circuitos revisados de misiones extra A/C/T.
-- La proximidad por sí sola no acredita una cadena ni la disponibilidad del PNJ.
-- Ampliar el catálogo solo tras revisar los candidatos y sus requisitos.
local DisponibleR7 = GL.PasoDisponible
local circuitosR8 = {
  -- R19: dos salidas revisadas; solo se indexan rutas con A/C/T completos.
  { mapa=1413, ids={1491,959}, consejoES="Si vas a las Cuevas de los Lamentos, aprovecha la misma salida para recoger las esencias y buscar el vino de Magglish en las cuevas de acceso; prepara grupo para los objetivos de mazmorra.",
    consejoEN="If visiting Wailing Caverns, use the same outing to collect essence and look for Magglish's port in the entrance caves; prepare a group for dungeon objectives." },
  { mapa=1434, ids={213,577}, consejoES="Aprovecha la visita al lago Nazferiti para buscar los cristales de los geólogos y las pieles de crocolisco; comprueba ambas cantidades antes de regresar a Bahía del Botín.",
    consejoEN="Use the Lake Nazferiti outing to look for geologists' crystals and crocolisk skins; check both counts before returning to Booty Bay." },
  { mapa=1446, ids={8366,2875,2873} }, -- Tanaris: piratas del Mar del Sur
  { mapa=1417, ids={664,666,662} },    -- Arathi: costa de la Cala de Faldir
  { mapa=1451, ids={8277,8280} },      -- Silithus: circuito cercano al Fuerte Cenarion
  -- R9: objetivo lejano primero en el catálogo, intermedio segundo.
  -- No deducir transitabilidad a partir de las coordenadas.
  { mapa=1447, ids={5536,5535}, trayecto=true }, -- Azshara
  { mapa=1427, ids={7728,7729}, trayecto=true }, -- Garganta de Fuego (48)
  { mapa=1444, ids={2980,2863}, trayecto=true }, -- Feralas
  { mapa=1427, ids={7724,7723}, trayecto=true }, -- Garganta de Fuego (49)
  { mapa=1425, ids={7849,7850}, trayecto=true }, -- Tierras del Interior
  -- R10: objetivos revisados por enemigo/recinto compartido (Horda).
  { mapa=1424, ids={528,546}, consejoES="Saquea a los campesinos de Trabalomas mientras completas la batalla para avanzar también en Recuerdos de muerte; comprueba ambos objetivos antes de volver.",
    consejoEN="Loot Hillsbrad peasants while completing the battle to advance Souvenirs of Death too; check both objectives before returning." },
  { mapa=1424, ids={547,517}, consejoES="En Dun Garok, busca la espada de Humbert entre los enanos y recoge el barril para Elixir de agonía en la misma visita. Son objetivos de élite: busca grupo si lo necesitas.",
    consejoEN="In Dun Garok, look for Humbert's sword among the dwarves and collect the keg for Elixir of Agony on the same visit. These are elite objectives: find a group if needed." },
}
local grupoPorMisionR8 = {}
for _,g in ipairs(circuitosR8) do
  for _,q in ipairs(g.ids) do grupoPorMisionR8[q]=g end
end
local rutaR8, seccionesR8, circuitosIndexadosR8
local function DistanciaR8(a,b)
  return (a.x-b.x)^2+(a.y-b.y)^2
end
local function PuntoValidoR8(d,m,q,accion)
  return d and d.m==m and d.q==q and d.a==accion and not d.alternativa
    and type(d.x)=="number" and type(d.y)=="number"
    and d.x>=0 and d.x<=100 and d.y>=0 and d.y<=100
end
local function DependeR8(a,b)
  local req=GL.requisitosRuta[a]
  if not req then return true end
  if req.desde==b or req.antesDe==b or req.desactiva==b then return true end
  for _,campo in ipairs({"todas","alguna","excluye"}) do
    for _,q in ipairs(req[campo] or {}) do if q==b then return true end end
  end
  return false
end
-- R9: corredor geométrico del punto de recogida al objetivo lejano.
-- Limitar al segmento interior, no a la recta infinita, y exigir ahorro.
local function CorredorR9(lejana,cerca)
  local ax,ay=lejana.A.x,lejana.A.y
  local dx,dy=lejana.C.x-ax,lejana.C.y-ay
  local l2=dx*dx+dy*dy
  if l2<100 or DistanciaR8(lejana.C,cerca.C)<=25 then return false end
  local bx,by=cerca.C.x-ax,cerca.C.y-ay
  local u=(bx*dx+by*dy)/l2
  if u<0.2 or u>0.8 or (bx-u*dx)^2+(by-u*dy)^2>9 then return false end
  local function distancia(a,b) return math.sqrt(DistanciaR8(a,b)) end
  local separado=distancia(cerca.A,cerca.C)+distancia(cerca.C,cerca.T)
    +distancia(lejana.A,lejana.C)+distancia(lejana.C,lejana.T)
  -- Incluir las recogidas y las dos entregas en el coste agrupado.
  -- Comprobar ambos órdenes de recogida/entrega posibles.
  local comun=distancia(cerca.C,lejana.C)+distancia(cerca.A,lejana.A)+distancia(cerca.T,lejana.T)
  local peor=comun+math.max(distancia(cerca.A,cerca.C),distancia(lejana.A,cerca.C))
    +math.max(distancia(lejana.C,cerca.T),distancia(lejana.C,lejana.T))
  return separado>0 and peor<=separado*0.85
end
-- El siguiente eslabón de Drizzlik impide sugerir de nuevo el anterior.
local function PuedeAgruparRecogidaR19(q)
  if q==577 and (GL.MisionEnDiario(628)~=false or GL.MisionCompletada(628)~=false) then return false end
  return GL.PuedeAceptarRuta(q)
end
local function CompatibleR8(a,b,g)
  if a.paso.nivel~=b.paso.nivel or DistanciaR8(a.A,b.A)>9 or DistanciaR8(a.T,b.T)>9
    or DistanciaR8(a.A,a.C)<25 or DistanciaR8(b.A,b.C)<25
    or DependeR8(a.A.q,b.A.q) or DependeR8(b.A.q,a.A.q) then return false end
  if g.trayecto then
    if a.A.q==g.ids[1] then return CorredorR9(a,b) end
    return CorredorR9(b,a)
  end
  return DistanciaR8(a.C,b.C)<=25
end
local function IndiceCircuitosR8(r)
  if rutaR8==r and seccionesR8==r.secciones then return circuitosIndexadosR8 end
  rutaR8,seccionesR8,circuitosIndexadosR8=r,r.secciones,{}
  for _,sec in ipairs(r.secciones or {}) do
    local puntos,duplicados={},{}
    for _,p in ipairs(sec.pasos or {}) do
      local a,c,t=p.wp and p.wp[1],p.wp and p.wp[2],p.wp and p.wp[3]
      local g=a and grupoPorMisionR8[a.q]
      if p.extra and p.nivel and not p.viaje and not p.comprobar and g and #p.wp==3
        and PuntoValidoR8(a,g.mapa,a.q,"A") and PuntoValidoR8(c,g.mapa,a.q,"C")
        and PuntoValidoR8(t,g.mapa,a.q,"T") and GL.requisitosRuta[a.q] then
        if puntos[a.q] then duplicados[a.q]=true end
        puntos[a.q]={paso=p,A=a,C=c,T=t}
      end
    end
    for _,g in ipairs(circuitosR8) do
      for _,q in ipairs(g.ids) do
        local a=puntos[q]
        if a and not duplicados[q] then
          local lista={a}
          for _,otro in ipairs(g.ids) do
            local b=puntos[otro]
            if otro~=q and b and not duplicados[otro] then
              local compatible=true
              -- Exigir compatibilidad con todo el circuito, no solo el ancla.
              for _,o in ipairs(lista) do if not CompatibleR8(o,b,g) then compatible=false;break end end
              if compatible then lista[#lista+1]=b end
            end
          end
          if #lista>1 then circuitosIndexadosR8[a.paso]=lista end
        end
      end
    end
  end
  return circuitosIndexadosR8
end
-- R19: Forever admite 40 misiones (confirmación del autor). Priorizar límite explícito de API; nil si ocupación desconocida.
function GL.HuecosDiarioR18()
  local function entero(v)
    if issecretvalue then local ok,secreto=pcall(issecretvalue,v);if not ok or secreto then return nil end end
    if type(v)=="number" and v>=0 and v<=1000 and v%1==0 then return v end
  end
  local maximo
  if C_QuestLog and type(C_QuestLog.GetMaxNumQuestsCanAccept)=="function" then
    local ok,v=pcall(C_QuestLog.GetMaxNumQuestsCanAccept);if ok then maximo=entero(v); if maximo==0 then maximo=nil end end
  end
  -- La constante histórica puede corresponder a Classic (25), no a Forever.
  maximo=math.min(40,maximo or 40)
  local function ocupadas(contar)
    if type(contar)~="function" then return nil end
    local ok,_,n=pcall(contar)
    if ok then return entero(n) end
  end
  local n=ocupadas(C_QuestLog and C_QuestLog.GetNumQuestLogEntries)
  if n==nil then n=ocupadas(GetNumQuestLogEntries) end
  if n~=nil then return math.max(0,maximo-n) end
end
-- R18: exponer solo recogidas de circuitos ya validados, sin mutar el índice.
function GL.RecogidasCircuitoR18(p)
  local r=GL.RUTA
  if not p or not r or r.propia or not r.inicio then return {} end
  local lista=IndiceCircuitosR8(r)[p]
  if not lista then return {} end
  local out={}
  for i=2,#lista do
    local o=lista[i]
    if o.A.q~=577 or GL.MisionEnDiario(577)==true or PuedeAgruparRecogidaR19(577) then
      out[#out+1]={destino=o.A,paso=o.paso}
    end
  end
  return out
end
function GL.PasoDisponible(p)
  local vista=DisponibleR7(p)
  local r=GL.RUTA
  local a=p and p.extra and p.wp and p.wp[1]
  local g=a and grupoPorMisionR8[a.q]
  if not g or not r or r.propia or not r.inicio or not vista or not vista.wp
    or vista.espera or vista.noAplicableR5 then return vista end
  local mapa=GL.MapaUnidadR14()
  if not mapa or (mapa~=g.mapa and not (GL.EnMapaR14 and GL.EnMapaR14(g.mapa))) then return vista end
  local lista=IndiceCircuitosR8(r)[p]
  if not lista then return vista end
  local ancla=lista[1]
  local activa=GL.MisionEnDiario(a.q)
  if GL.MisionCompletada(a.q) or activa==nil or (GL.DestinoHecho(ancla.T)==true) then return vista end
  if activa~=true and (not PuedeAgruparRecogidaR19(a.q) or GL.DestinoHecho(a)) then return vista end
  local estilo=GuiaAventureroDB and GuiaAventureroDB.estiloRuta or "normal"
  local nivel=GL.NivelJugadorR14()
  local aviso,incluidas,activas={},{},0
  for i=2,#lista do
    local o=lista[i]
    local q=o.A.q
    local enDiario,hecha=GL.MisionEnDiario(q),GL.MisionCompletada(q)
    if enDiario==true and not hecha and not GL.DestinoHecho(o.T) and GL.MisionFallidaR51(q)~=true then
      incluidas[#incluidas+1]=o;activas=activas+1
    elseif hecha==true then
      -- Mantener la referencia de las ya entregadas si todavía hay compañeras activas.
      incluidas[#incluidas+1]=o
    elseif enDiario==false and hecha==false and estilo~="rapida" and nivel
      and (estilo=="completa" or nivel<=o.paso.nivel+3)
      and PuedeAgruparRecogidaR19(q) and not GL.DestinoHecho(o.A) then
      aviso[#aviso+1]=o.A.n .. string.format(" (%.1f, %.1f)",o.A.x,o.A.y)
    end
  end
  local aplazadas=0
  local huecos=GL.HuecosDiarioR18() or (GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() and 0 or nil)
  if huecos~=nil then
    -- Priorizar la misión ancla si aún falta aceptarla.
    local libres=math.max(0,huecos-(activa==true and 0 or 1))
    aplazadas=math.max(0,#aviso-libres)
    for i=#aviso,libres+1,-1 do aviso[i]=nil end
  end
  if #aviso==0 and aplazadas==0 and (activa~=true or activas==0) then return vista end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  local texto=vista.t or TextoDestinos(vista.wp)
  if #aviso>0 then
    texto=texto..(GL.ingles and " Before leaving, if still near the quest givers, offered and you have quest log space, also accept: " or
      " Antes de salir, si sigues cerca de los PNJ, están disponibles y tienes espacio en el diario, recoge también: ")..table.concat(aviso," · ").."."
  end
  if aplazadas>0 then
    texto=texto..(GL.ingles and " Quest log: " or " Diario: ")..aplazadas..(GL.ingles and " companion pickup(s) deferred for space; turn in finished quests and check again." or " recogida(s) de compañía aplazada(s) por espacio; entrega las misiones terminadas y vuelve a comprobar.")
  end
  if activa==true and activas>0 then
    local wp={ancla.A}
    if g.trayecto then
      -- Con dos misiones, el orden geométrico es fijo: intermedia, lejana.
      -- El paso original conserva su recogida y sus dos destinos.
      local otra=incluidas[1]
      if ancla.A.q==g.ids[1] then
        wp[#wp+1]=otra.C;wp[#wp+1]=ancla.C
      else
        wp[#wp+1]=ancla.C;wp[#wp+1]=otra.C
      end
    else
      wp[#wp+1]=ancla.C
      for _,o in ipairs(incluidas) do wp[#wp+1]=o.C end
    end
    wp[#wp+1]=ancla.T
    for _,o in ipairs(incluidas) do wp[#wp+1]=o.T end
    copia.wp=wp
    if g.trayecto then
      texto=texto..(GL.ingles and " If the route is passable, complete the intermediate objective on the way to the farther one; turn both in afterwards. " or
        " Si el camino es transitable, completa el objetivo intermedio de camino al más lejano y entrega ambas misiones después. ")
    else
      texto=texto..(GL.ingles and " Complete the accepted nearby quests on the same outing, then turn them in. " or
        " Completa las misiones cercanas ya aceptadas en la misma salida y después entrégalas. ")
    end
    if g.consejoES then
      texto=texto..(GL.ingles and g.consejoEN or g.consejoES)
    end
  end
  copia.t=texto
  return copia
end

-- R24: botín compartido a lo largo de una cadena. No añadir C/T de una
-- misión transversal: podría impedir entregar el eslabón que desbloquea el siguiente.
local DisponibleBaseR23=GL.PasoDisponible
-- R41: la agrupación de Tirión cambia destinos, por lo que también debe
-- pasar por la vista ligera (a diferencia de los avisos R24-R40).
local AgruparTirionR41, AgruparSalidaR42, AgruparCercanasR43
local anclasR42={[8365]=true,[3882]=true,[7003]=true,[295]=true}
local anclasR43={[22]=true,[596]=true,[189]=true,[598]=true,[209]=true,[6461]=true,[1069]=true}
local function DisponibleR23(p)
  local vista=DisponibleBaseR23(p)
  if p and p.grupoTirionR41 then return AgruparTirionR41(p,vista) end
  if p and p.wp and p.wp[1] and anclasR42[p.wp[1].q] then return AgruparSalidaR42(p,vista) end
  if p and p.wp then
    for _,w in ipairs(p.wp) do if anclasR43[w.q] then return AgruparCercanasR43(p,vista) end end
  end
  return vista
end
-- R29: R24-R28 solo añaden texto consultivo. Flecha, retrato y llegada al
-- PNJ necesitan destinos, no calcular esos avisos en cada actualización.
-- La vista de navegación conserva los filtros y agrupaciones R2-R19 y
-- las comprobaciones individuales de DestinoHecho R22-R23.
function GL.PasoDisponibleNavegacionR29(p)
  return DisponibleR23(p)
end

local botinR24={
  [3123]={q=3128,es="Bestias búho: usa la vasija muisek y recoge también tendones y fragmentos si aún los necesitas.",en="Owlbeasts: use the muisek vessel and also loot sinew and fragments if still needed."},
  [3124]={q=3128,es="Hipogrifos: usa la vasija muisek y recoge también tendones y fragmentos si aún los necesitas.",en="Hippogryphs: use the muisek vessel and also loot sinew and fragments if still needed."},
  [3125]={q=3128,es="Dragones feéricos: usa la vasija y aprovecha el botín de minerales y fragmentos si faltan.",en="Faerie dragons: use the vessel and loot minerals and fragments if needed."},
  [3126]={q=3128,es="Antárboles: usa la vasija y aprovecha los troncos y fragmentos si faltan.",en="Treants: use the vessel and loot logs and fragments if needed."},
  [3127]={q=3128,es="Gigantes: usa la vasija y aprovecha los minerales y fragmentos si faltan.",en="Giants: use the vessel and loot minerals and fragments if needed."},
  [529]={q=546,es="Saquea también a los herreros y aprendices para conseguir cráneos de Recuerdos de muerte si faltan.",en="Also loot blacksmiths and apprentices for Souvenirs of Death skulls if still needed."},
}
local rutaBotinR24,seccionesBotinR24,pasosBotinR24,companerasR24
local function IndexarBotinR24(r)
  if rutaBotinR24==r and seccionesBotinR24==r.secciones then return end
  rutaBotinR24,seccionesBotinR24,pasosBotinR24,companerasR24=r,r.secciones,{},{}
  for _,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      local a,c,t=p.wp and p.wp[1],p.wp and p.wp[2],p.wp and p.wp[3]
      if p.extra and not p.viaje and not p.comprobar and p.nivel and a and (botinR24[a.q] or a.q==3128 or a.q==546)
        and #p.wp==3 and PuntoValidoR8(a,a.m,a.q,"A") and PuntoValidoR8(c,c and c.m,a.q,"C") and PuntoValidoR8(t,a.m,a.q,"T") then
        if botinR24[a.q] then pasosBotinR24[p]={A=a,C=c,T=t} end
        if a.q==3128 or a.q==546 then
          -- No inferir una recogida a partir de varias alternativas ambiguas.
          if companerasR24[a.q]~=nil then companerasR24[a.q]=false
          else companerasR24[a.q]={A=a,C=c,T=t,paso=p} end
        end
      end
    end
  end
end
function GL.PasoDisponible(p)
  local vista=DisponibleR23(p)
  local r=GL.RUTA
  local a=p and p.wp and p.wp[1]
  local b=a and botinR24[a.q]
  if not b or not r or r.faccion~="Horde" or r.propia or not r.inicio or not vista or not vista.wp or vista.espera or vista.noAplicableR5 then return vista end
  IndexarBotinR24(r)
  local origen,otro=pasosBotinR24[p],companerasR24[b.q]
  if not origen or not otro or DependeR8(a.q,b.q) or DependeR8(b.q,a.q) or DistanciaR8(origen.A,otro.A)>9 or GL.MisionCompletada(a.q)~=false or GL.MisionCompletada(b.q)~=false or GL.DestinoHecho(origen.T) or GL.DestinoHecho(otro.T) or GL.DestinoHecho(otro.C) then return vista end
  local activa,comp=GL.MisionEnDiario(a.q),GL.MisionEnDiario(b.q)
  if activa==nil or comp==nil or (activa==true and GL.MisionFallidaR51(a.q)==true) or (comp==true and GL.MisionFallidaR51(b.q)==true) then return vista end
  local mapa=GL.MapaUnidadR14()
  local function localMapa(m) return mapa and (mapa==m or (GL.EnMapaR14 and GL.EnMapaR14(m))) end
  local texto
  if comp==true and activa==true and not GL.DestinoHecho(origen.C) and localMapa(origen.C.m) then
    texto=(GL.ingles and " Shared loot: " or " Botín compartido: ")..(GL.ingles and b.en or b.es)
  elseif comp==false and localMapa(origen.A.m) and otro.A.m==origen.A.m and (activa==true or (GL.PuedeAceptarRuta(a.q)==true and not GL.DestinoHecho(origen.A))) then
    local estilo=GuiaAventureroDB and GuiaAventureroDB.estiloRuta or "normal"
    local nivel=GL.NivelJugadorR14()
    if estilo=="rapida" or not nivel or (estilo~="completa" and nivel>otro.paso.nivel+3) or GL.PuedeAceptarRuta(b.q)~=true or GL.DestinoHecho(otro.A) then return vista end
    local huecos=GL.HuecosDiarioR18() or (GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() and 0 or nil)
    if huecos~=nil and huecos<=(activa==true and 0 or 1) then
      texto=GL.ingles and " Shared loot: companion pickup deferred for quest log space." or " Botín compartido: recogida de compañía aplazada por espacio en el diario."
    else
      texto=(GL.ingles and " Shared loot: before leaving, if still near the quest giver, offered and you have quest log space, also accept " or " Botín compartido: antes de salir, si sigues cerca del PNJ, se ofrece y hay hueco en el diario, recoge también ")..otro.A.n..string.format(" (%.1f, %.1f). ",otro.A.x,otro.A.y)..(GL.ingles and b.en or b.es)
    end
  end
  if not texto then return vista end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  copia.t=(vista.t or TextoDestinos(vista.wp))..texto..(GL.ingles and " Turn in the current quest normally; do not wait to finish the companion." or " Entrega la misión actual normalmente; no esperes a completar la compañera.")
  return copia
end

-- R25/R26: asociaciones por facción con pasos divididos y compañeras A/T.
-- No inventar destinos C ni alterar el orden; el diario sigue siendo la autoridad.
local DisponibleR24=GL.PasoDisponible
-- R39: no confundir IsComplete desconocido con un objetivo pendiente.
local function objetivoPendienteR39(q)
  return GL.ConsultarMisionR14 and GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)==false and GL.MisionFallidaR51(q)~=true
end
local function historialPendienteR39(q)
  if GL.HistorialRequisitoR37 then return GL.HistorialRequisitoR37(q)==false end
  return GL.MisionCompletada(q)==false
end
local botinR25={
  -- R26: las cuatro parejas existen en ambas rutas. Sin cambiar los puntos C.
  [8365]={nombreES="Mamporros en el Mar del Sur",nombreEN="Southsea Shakedown",q=8366,m=1446,minimo=40,ambas=true,entrega=true,es="Combate a los cuatro tipos de piratas del Mar del Sur y saquea sus sombreros durante la misma salida.",en="Fight the four types of Southsea pirates and loot their hats on the same outing."},
  [3882]={nombreES="El aparato volador de Shizzle",nombreEN="Shizzle's Flyer",q=4503,m=1449,minimo=49,ambas=true,entrega=true,es="Al buscar huesos de dinosaurio, aprovecha los diemetradones para reunir sus escamas; las escamas de pterrordáctilo se consiguen aparte.",en="While gathering dinosaur bones, loot diemetradon scales too; pterrordax scales come from other creatures."},
  [4503]={nombreES="Cuidado con los pterrordáctilos",nombreEN="Beware of Pterrordax",q=4501,m=1449,minimo=49,ambas=true,entrega=true,es="Saquea las escamas de los pterrordáctilos normales y frenéticos mientras avanzas en sus bajas. Los diemetradones requieren su propio objetivo.",en="Loot scales from normal and frenzied pterrordax while advancing their kill counts. Diemetradons have a separate objective."},
  [7003]={nombreES="Combustible para el Ultra-reductor",nombreEN="Fuel for the Zapping",q=7721,m=1444,minimo=45,ambas=true,entrega=true,es="En la Costa Olvidada, usa el Ultra-reductor en los gigantes y recoge también los núcleos de elementales de mar. Son enemigos distintos de la misma salida.",en="On the Forgotten Coast, use the Ultra-Shrinker on giants and also gather sea elemental cores. They are different enemies on the same outing."},
  [12]={q=153,m=1436,es="Saquea a los tramperos y contrabandistas Defias para los pañuelos rojos de cuero.",en="Loot Defias trappers and smugglers for red leather bandanas."},
  [13]={q=153,m=1436,es="Saquea también a los saqueadores y pilladores Defias si faltan pañuelos rojos de cuero.",en="Also loot Defias looters and pillagers if red leather bandanas are missing."},
  [22]={q=38,m=1436,es="Al buscar hígados de dentosangre, recoge también los hocicos para el estofado si faltan.",en="While gathering goretusk livers, also collect snouts for the stew if needed."},
  [295]={q=299,m=1437,minimo=25,es="En la excavación de Whelgar, busca las cuatro reliquias mientras combates a los raptores; comprueba el diario.",en="At Whelgar's Excavation, look for the four relics while fighting raptors; check your quest log."},
}
local function EsAnclaBotinR26(w,r)
  local b=botinR25[w.q]
  return b and (b.ambas or r.faccion=="Alliance") and (w.a=="A" or w.a=="C" or (b.entrega and w.a=="T"))
end
local rutaBotinR25,seccionesBotinR25,indiceBotinR25,anclasBotinR25
local function IndexarBotinR25(r)
  if rutaBotinR25==r and seccionesBotinR25==r.secciones then return end
  rutaBotinR25,seccionesBotinR25,indiceBotinR25,anclasBotinR25=r,r.secciones,{},{}
  local ids={[2875]=true};for q,b in pairs(botinR25) do ids[q]=true;ids[b.q]=true end
  for _,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      if not p.viaje and not p.comprobar and not p.meta then
        for _,w in ipairs(p.wp or {}) do
          if ids[w.q] and (w.a=="A" or w.a=="C" or w.a=="T") and PuntoValidoR8(w,w.m,w.q,w.a) then
            local o=indiceBotinR25[w.q] or {};indiceBotinR25[w.q]=o
            if w.a=="A" or w.a=="T" then
              local v=o[w.a]
              if v==nil then o[w.a]={w=w,p=p}
              elseif v and (v.w.m~=w.m or v.w.x~=w.x or v.w.y~=w.y) then o[w.a]=false end
            end
            if EsAnclaBotinR26(w,r) then anclasBotinR25[p]=true end
          end
        end
      end
    end
  end
  -- 153 figura en otros inicios de Alianza, pero falta en Humano/Zephras.
  -- Ofrecerla como recomendación independiente con retorno explícito, sin crear un paso.
  if r.faccion=="Alliance" and not indiceBotinR25[153] then
    local n=GL.ingles and "Red Leather Bandanas (Scout Galiaan)" or "Pañuelos rojos de cuero (Explorador Galiaan)"
    indiceBotinR25[153]={externa=true,A={w={q=153,a="A",m=1436,x=54,y=53,n=n},p={nivel=15,extra=true}},T={w={q=153,a="T",m=1436,x=54,y=53,n=n}}}
  end
end
function GL.PasoDisponible(p)
  local vista=DisponibleR24(p)
  if vista and vista.grupoSalidaActivoR42 then return vista end
  local r=GL.RUTA
  if not p or not r or (r.faccion~="Alliance" and r.faccion~="Horde") or r.propia or not r.inicio or not vista or not vista.wp or vista.espera or vista.noAplicableR5 then return vista end
  -- Salida rápida: no recorrer la ruta ni consultar el diario para pasos ajenos.
  local candidato=false;for _,w in ipairs(p.wp or {}) do if EsAnclaBotinR26(w,r) then candidato=true;break end end
  if not candidato then return vista end
  IndexarBotinR25(r);if not anclasBotinR25[p] then return vista end
  local mapa=GL.MapaUnidadR14()
  local function localMapa(m) return mapa and (mapa==m or (GL.EnMapaR14 and GL.EnMapaR14(m))) end
  local textos,vistos,presentes,entregas={},{},{},{}
  local reserva=0
  for _,w in ipairs(vista.wp) do
    if w.q and w.a=="T" then entregas[w.q]=true end
    if w.q and w.a=="A" and not presentes[w.q] then
      presentes[w.q]=true
      if GL.MisionEnDiario(w.q)~=true and not GL.DestinoHecho(w) then reserva=reserva+1 end
    end
  end
  for _,w in ipairs(vista.wp) do
    local b=botinR25[w.q]
    if EsAnclaBotinR26(w,r) and not vistos[w.q] and w.m==b.m and localMapa(b.m) then
      local a,o=indiceBotinR25[w.q],indiceBotinR25[b.q]
      if a and a.A and a.T and o and o.A and o.T and a.A.w.m==b.m and a.T.w.m==b.m and o.A.w.m==b.m and o.T.w.m==b.m
        and DistanciaR8(a.A.w,o.A.w)<=36 and not DependeR8(w.q,b.q) and not DependeR8(b.q,w.q)
        and GL.MisionCompletada(w.q)==false and GL.MisionCompletada(b.q)==false
        and not GL.DestinoHecho(a.T.w) and not GL.DestinoHecho(o.T.w) and GL.MisionFallidaR51(w.q)~=true and GL.MisionFallidaR51(b.q)~=true then
        local activa,comp=GL.MisionEnDiario(w.q),GL.MisionEnDiario(b.q)
        local texto
        local retorno=o.externa and (GL.ingles and " Turn in Red Leather Bandanas to Scout Galiaan (54.0, 53.0) when ready; this is an optional quest outside this itinerary." or " Entrega Pañuelos rojos de cuero al Explorador Galiaan (54,0; 53,0) cuando esté lista; es una misión opcional fuera de este itinerario.") or ""
        if b.entrega and w.a=="T" and not entregas[b.q] and activa==true and comp==true
          and GL.ObjetivosListos and GL.ObjetivosListos(w.q)==true and GL.ObjetivosListos(b.q)==true
          and DistanciaR8(a.T.w,o.T.w)<=25 then
          -- Ambos listos, mismo entorno de entrega. No insertar otro destino.
          local entrega=GL.ingles and "If you return to the nearby quest givers, also turn in the ready companion: " or "Al regresar a los PNJ cercanos, entrega también la compañera que ya está lista: "
          texto=entrega..(GL.ingles and b.nombreEN or b.nombreES or o.T.w.n)..string.format(" (%.1f, %.1f).",o.T.w.x,o.T.w.y)
        elseif activa==true and comp==true and o.externa and GL.ObjetivosListos and GL.ObjetivosListos(b.q)==true then
          texto=retorno
        elseif activa==true and comp==true and w.a=="C" and not GL.DestinoHecho(w)
          and GL.ObjetivosListos and GL.ObjetivosListos(b.q)==false then
          texto=(GL.ingles and b.en or b.es)..retorno
        elseif w.a=="A" and comp==false and not presentes[b.q] and (activa==true or (activa==false and not GL.DestinoHecho(w) and GL.PuedeAceptarRuta(w.q)==true)) then
          local estilo=GuiaAventureroDB and GuiaAventureroDB.estiloRuta or "normal"
          local nivel=GL.NivelJugadorR14()
          if nivel and nivel>=(b.minimo or 1) and estilo~="rapida" and (not o.A.p.extra or estilo=="completa" or nivel<=o.A.p.nivel+3)
            and GL.PuedeAceptarRuta(b.q)==true and not GL.DestinoHecho(o.A.w) and not (activa==true and GL.ObjetivosListos and GL.ObjetivosListos(w.q)) then
            local huecos=GL.HuecosDiarioR18() or (GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() and 0 or nil)
            if huecos~=nil and huecos<=reserva then
              texto=GL.ingles and "Companion pickup deferred for quest log space." or "Recogida de compañía aplazada por espacio en el diario."
            else
              texto=(GL.ingles and "Before leaving, if still near the quest giver, offered and you have quest log space, also accept " or "Antes de salir, si sigues cerca del PNJ, se ofrece y hay hueco en el diario, recoge también ")..(o.externa and (GL.ingles and "Red Leather Bandanas (Scout Galiaan)" or "Pañuelos rojos de cuero (Explorador Galiaan)") or (b.ambas and (GL.ingles and b.nombreEN or b.nombreES)) or o.A.w.n)..string.format(" (%.1f, %.1f). ",o.A.w.x,o.A.w.y)..(GL.ingles and b.en or b.es)..retorno
              presentes[b.q]=true;reserva=reserva+1
            end
          end
        end
        if texto then vistos[w.q]=true;textos[#textos+1]=texto end
      end
    end
  end
  -- R39: tercera misión de la cala de Tanaris, con el MISMO presupuesto
  -- de recogidas que R26. No prometer huecos si el diario es desconocido.
  local aviso39
  for _,w in ipairs(vista.wp) do
    if w.q==8365 and w.a=="A" and w.m==1446 and localMapa(1446) and not presentes[2875] then
      local a,o=indiceBotinR25[8365],indiceBotinR25[2875]
      local nivel=GL.NivelJugadorR14()
      local estilo=GuiaAventureroDB and GuiaAventureroDB.estiloRuta or "normal"
      if a and a.A and a.T and o and o.A and o.T and a.A.w.m==1446 and o.A.w.m==1446 and o.T.w.m==1446
        and DistanciaR8(a.A.w,o.A.w)<=36 and nivel and nivel>=40 and nivel<60 and estilo~="rapida"
        and (not o.A.p.extra or estilo=="completa" or nivel<=o.A.p.nivel+3)
        and historialPendienteR39(8365) and historialPendienteR39(2875)
        and GL.MisionEnDiario(2875)==false and GL.PuedeAceptarRuta(2875)==true
        and not GL.DestinoHecho(o.A.w) and not GL.DestinoHecho(o.T.w) and not GL.DestinoHecho(a.T.w)
        and not (GL.Marcado and (GL.Marcado("pospuestos",o.A.w) or GL.Marcado("pospuestos",o.T.w) or GL.Marcado("pospuestos",w)))
        and (GL.MisionEnDiario(8365)==true and objetivoPendienteR39(8365) or (GL.MisionEnDiario(8365)==false and not GL.DestinoHecho(w) and GL.PuedeAceptarRuta(8365)==true)) then
        local independiente=true
        for q in pairs(presentes) do if q~=2875 and (DependeR8(q,2875) or DependeR8(2875,q)) then independiente=false;break end end
        local huecos=GL.HuecosDiarioR18() or (GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() and 0 or nil)
        if independiente and type(huecos)=="number" and huecos>reserva then
          aviso39=(GL.ingles and " Shared targets: if offered and you have quest log space, also pick up WANTED: Andre Firebeard at the wanted poster" or " Objetivos compartidos: si se ofrece y hay hueco en el diario, recoge también SE BUSCA: Andre Barbafuego en el cartel")..string.format(" (%.1f, %.1f). ",o.A.w.x,o.A.w.y)..(GL.ingles and "Fight Andre at Lost Rigger Cove while collecting hats and fighting pirates; check the diary." or "Combate a Andre en la cala mientras reúnes sombreros y luchas contra piratas; comprueba el diario.")
          presentes[2875]=true;reserva=reserva+1
        end
      end
      break
    end
  end
  if #textos==0 and not aviso39 then return vista end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  copia.t=vista.t or TextoDestinos(vista.wp)
  if #textos>0 then
    copia.t=copia.t..(GL.ingles and " Shared outing: " or " Salida compartida: ")..table.concat(textos," ")..(GL.ingles and " Turn in the current quest normally; do not wait for the companion." or " Entrega la misión actual normalmente; no esperes a completar la compañera.")
  end
  if aviso39 then copia.t=copia.t..aviso39 end
  return copia
end

-- R27: aprovechar una parada real en un PNJ, incluso sin banco. No añadir
-- destinos ni consultar otros pasos para previsualizaciones. Las recogidas
-- futuras son acotadas a la misma sección y no atraviesan metas o viajes.
local DisponibleR26=GL.PasoDisponible
local function lecturaR27(f,...)
  if type(f)~="function" then return nil end
  local ok,v=pcall(f,...)
  if ok and not (issecretvalue and issecretvalue(v)) then return v end
end
local function jugadorR27(m)
  local v=lecturaR27(C_Map and C_Map.GetPlayerMapPosition,m,"player")
  if not v then return nil end
  local ok,x,y=pcall(function() return v:GetXY() end)
  if not ok or (issecretvalue and (issecretvalue(x) or issecretvalue(y))) or type(x)~="number" or type(y)~="number" or not (x>=0 and x<=1 and y>=0 and y<=1) or (x==0 and y==0) then return nil end
  return {x=x*100,y=y*100}
end
local function historialR27(q)
  local f=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
  local v=lecturaR27(GL.ConsultarMisionR14,f,q)
  if v==nil and f~=IsQuestFlaggedCompleted then v=lecturaR27(GL.ConsultarMisionR14,IsQuestFlaggedCompleted,q) end
  return v
end
-- R41: reutilizar los destinos originales de Tirión en la visita actual.
-- No mover pasos, ni perder la extra temprana que ayuda a alcanzar el 58.
-- Los objetivos adicionales solo se incorporan después de aceptar la misión.
local idsTirionR41={5542,5543,5544}
local combateTirionR41={5542,5544,5543}
local rutaTirionR41,seccionesTirionR41,indiceTirionR41
local function IndiceTirionR41(r)
  if rutaTirionR41==r and seccionesTirionR41==r.secciones then return indiceTirionR41 end
  rutaTirionR41,seccionesTirionR41,indiceTirionR41=r,r.secciones,{}
  local validos={ [5542]=true,[5543]=true,[5544]=true }
  for _,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      for _,w in ipairs(p.wp or {}) do
        if validos[w.q] and (w.a=="A" or w.a=="C" or w.a=="T") then
          local o=indiceTirionR41[w.q] or {};indiceTirionR41[w.q]=o
          if o[w.a] or not p.grupoTirionR41 or not PuntoValidoR8(w,1423,w.q,w.a) then o.invalido=true
          else o[w.a]=w;o.nivel=p.nivel end
        end
      end
    end
  end
  for _,q in ipairs(idsTirionR41) do
    local o=indiceTirionR41[q]
    if not o or o.invalido or not o.A or not o.C or not o.T or o.A.x~=5.2 or o.A.y~=35.6 or o.T.x~=5.2 or o.T.y~=35.6 then indiceTirionR41=false;break end
    for _,b in ipairs(idsTirionR41) do
      if q~=b and DependeR8(q,b) then indiceTirionR41=false;break end
    end
    if not indiceTirionR41 then break end
  end
  return indiceTirionR41
end
AgruparTirionR41=function(p,vista)
  local r,db=GL.RUTA,GuiaAventureroDB
  if not r or r.propia or r.faccion~="Alliance" or not r.inicio or not db or not vista or not vista.wp or vista.espera or vista.noAplicableR5 or p.viaje or p.comprobar then return vista end
  local sec=r.secciones and r.secciones[db.seccion]
  if not sec or sec.pasos[db.paso]~=p then return vista end
  local nivel=lecturaR27(GL.NivelJugadorR14)
  if type(nivel)~="number" or nivel<52 or nivel>=60 then return vista end
  local indice=IndiceTirionR41(r);if not indice then return vista end
  local presentes,originales,prefijo,acciones={},{},{},{}
  local pendiente,recogida,combatePendiente,reserva,incierto=false,false,false,0,false
  for _,w in ipairs(p.wp) do if indice[w.q] then originales[w.q]=true end end
  for _,w in ipairs(vista.wp) do
    if indice[w.q] then
      if indice[w.q][w.a]~=w then return vista end
      presentes[w.q]=true;acciones[w.q]=acciones[w.q] or {};acciones[w.q][w.a]=w
      if w.a=="T" and lecturaR27(GL.DestinoHecho,w)==false and lecturaR27(GL.Marcado,"pospuestos",w)~=true then pendiente=true end
      if w.a=="C" and lecturaR27(GL.MisionEnDiario,w.q)==true and objetivoPendienteR39(w.q) and lecturaR27(GL.DestinoHecho,w)==false then combatePendiente=true end
    else
      -- El tramo ajeno a Tirión (5903) precede al grupo, nunca se reordena.
      if next(presentes) then return vista end
      prefijo[#prefijo+1]=w
    end
    if w.a=="A" and w.q and lecturaR27(GL.DestinoHecho,w)==false then
      local enDiario=lecturaR27(GL.MisionEnDiario,w.q)
      if enDiario==false then reserva=reserva+1;if indice[w.q] then recogida=true end
      elseif enDiario==nil then incierto=true end
    end
  end
  if not next(presentes) then return vista end
  local mapa=lecturaR27(GL.MapaUnidadR14)
  local localMapa=mapa==1423 or (mapa and lecturaR27(GL.EnMapaR14,1423)==true)
  -- Una compañera activa que se añadió en esta visita permanece hasta su
  -- entrega, incluso si ya se entregó la misión que inició la agrupación.
  -- Nunca revivir un paso extra terminado desde otra zona.
  if not pendiente and not localMapa then return vista end
  local estilo=db.estiloRuta or "normal"
  local huecos,puedeRecoger=0,false
  if pendiente and localMapa and estilo~="rapida" and not incierto then
    local h=lecturaR27(GL.HuecosDiarioR18)
    if type(h)=="number" and h>reserva then
      if recogida then puedeRecoger=true
      elseif combatePendiente then
        local pos=jugadorR27(1423)
        puedeRecoger=pos and ((pos.x-5.2)^2+(pos.y-35.6)^2<=2.5^2) or false
      end
      huecos=h-reserva
    end
  end
  local nuevas=0
  for _,q in ipairs(idsTirionR41) do
    -- No reinsertar destinos propios filtrados por el motor original.
    if not originales[q] then
      local o=indice[q];local activa=lecturaR27(GL.MisionEnDiario,q)
      local marcada=false
      for _,a in ipairs({"A","C","T"}) do
        if lecturaR27(GL.Marcado,"ignorados",o[a])==true or lecturaR27(GL.Marcado,"pospuestos",o[a])==true then marcada=true;break end
      end
      if not marcada and historialPendienteR39(q) and lecturaR27(GL.DestinoHecho,o.T)==false then
        if activa==true then
          acciones[q]={A=o.A,C=o.C,T=o.T};nuevas=nuevas+1
        elseif activa==false and puedeRecoger and huecos>0 and (estilo=="completa" or nivel<=o.nivel+3)
          and lecturaR27(GL.PuedeAceptarRuta,q)==true and lecturaR27(GL.DestinoHecho,o.A)==false then
          -- A es seleccionable; C/T aparecen en el siguiente refresco al aceptar.
          acciones[q]={A=o.A};huecos=huecos-1;nuevas=nuevas+1
        end
      end
    end
  end
  if nuevas==0 then return vista end
  local wp=prefijo
  -- Las recogidas originales preceden a las adicionales: aceptar el ancla
  -- no debe dejar las nuevas recogidas detrás del índice seleccionado.
  for _,w in ipairs(vista.wp) do if indice[w.q] and w.a=="A" then wp[#wp+1]=w end end
  for _,q in ipairs(idsTirionR41) do local o=acciones[q];if not originales[q] and o and o.A then wp[#wp+1]=o.A end end
  for _,q in ipairs(combateTirionR41) do local o=acciones[q];if o and o.C then wp[#wp+1]=o.C end end
  for _,q in ipairs(idsTirionR41) do local o=acciones[q];if o and o.T then wp[#wp+1]=o.T end end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  copia.wp=wp;copia.grupoTirionActivoR41=true
  copia.t=(vista.t or TextoDestinos(vista.wp))..(GL.ingles and " Joint Tirion outing: collect available extra quests before leaving, complete accepted targets together and turn them in on return." or " Salida conjunta de Tirión: recoge las adicionales si se ofrecen antes de salir, completa juntas las misiones aceptadas y entrégalas al regresar.")
  return copia
end


-- R42: salidas verificadas en ambas facciones. Solo el ancla ordinaria
-- adquiere destinos adicionales; los pasos extra originales son el respaldo.
-- Un'Goro separa la recogida de la salida de combate, sin mover sus índices.
local salidasR42={
  [8365]={m=1446,minimo=40,ids={8365,8366,2875},centro={x=66.6,y=22.3},radio=3},
  [3882]={m=1449,minimo=49,ids={3882,4503,4501},centro={x=43.5,y=7.4},radio=5},
  -- R44: puntos originales de Feralas y zona de búsqueda recuperada en Humedales.
  [7003]={m=1444,minimo=45,ids={7003,7721},centro={x=44.8,y=43.4},radio=2.5},
  [295]={m=1437,minimo=25,ids={295,299},centro={x=38.5,y=51.6},radio=2.5,extra=true},
}
local rutaR42,seccionesR42,indicesR42
local function IndexarSalidaR42(r)
  if rutaR42==r and seccionesR42==r.secciones then return indicesR42 end
  rutaR42,seccionesR42,indicesR42=r,r.secciones,{}
  -- R69: un recorrido de la ruta para todos los circuitos.
  local candidatos,gruposPorMision={},{}
  for ancla,g in pairs(salidasR42) do
    candidatos[ancla]={}
    for _,q in ipairs(g.ids) do
      local grupos=gruposPorMision[q] or {};gruposPorMision[q]=grupos
      grupos[#grupos+1]=ancla
    end
  end
  for _,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      for _,w in ipairs(p.wp or {}) do
        local grupos=gruposPorMision[w.q]
        if grupos then
          for _,ancla in ipairs(grupos) do
            local indice,g=candidatos[ancla],salidasR42[ancla]
            local o=indice[w.q] or {};indice[w.q]=o
            if o[w.a] or p.viaje or p.comprobar or p.meta or not PuntoValidoR8(w,g.m,w.q,w.a) or (w.a~="A" and w.a~="C" and w.a~="T") then o.invalido=true
            else o[w.a]=w;o[w.a.."paso"]=p end
          end
        end
      end
    end
  end
  for ancla,g in pairs(salidasR42) do
    local indice=candidatos[ancla]
    local ok=true
    for _,q in ipairs(g.ids) do
      local o=indice[q]
      if not o or o.invalido or not o.A or not o.C or not o.T or DistanciaR8(o.A,g.centro)>g.radio^2 or DistanciaR8(o.T,g.centro)>g.radio^2 then ok=false;break end
      if q~=ancla and (not o.Apaso.extra or o.Apaso~=o.Cpaso or o.Apaso~=o.Tpaso) then ok=false;break end
      for _,b in ipairs(g.ids) do if q~=b and DependeR8(q,b) then ok=false;break end end
    end
    if ok then indicesR42[ancla]=indice end
  end
  return indicesR42
end
AgruparSalidaR42=function(p,vista)
  local r,db=GL.RUTA,GuiaAventureroDB
  if not r or r.propia or not r.inicio or (r.faccion~="Alliance" and r.faccion~="Horde") or not db or not vista or not vista.wp or vista.espera or vista.noAplicableR5 or p.viaje or p.comprobar or p.meta then return vista end
  local sec=r.secciones and r.secciones[db.seccion]
  if not sec or sec.pasos[db.paso]~=p then return vista end
  local ancla=p.wp[1] and p.wp[1].q;local g=salidasR42[ancla]
  if not g or (p.extra and not g.extra) then return vista end
  local nivel=lecturaR27(GL.NivelJugadorR14)
  if type(nivel)~="number" or nivel<g.minimo or nivel>=60 then return vista end
  local mapa=lecturaR27(GL.MapaUnidadR14)
  if mapa~=g.m and not (mapa and lecturaR27(GL.EnMapaR14,g.m)==true) then return vista end
  local indice=IndexarSalidaR42(r)[ancla];if not indice then return vista end
  local a=indice[ancla]
  local recogida=p==a.Apaso;local combate=p==a.Cpaso and p==a.Tpaso
  if not recogida and not combate then return vista end
  -- Asegurar que no se pierde ni reordena un destino ajeno al circuito.
  for _,w in ipairs(p.wp) do if w.q~=ancla or a[w.a]~=w then return vista end end
  for _,w in ipairs(vista.wp) do if w.q~=ancla or a[w.a]~=w then return vista end end
  local function marcada(o)
    for _,accion in ipairs({"A","C","T"}) do
      local w=o[accion]
      if lecturaR27(GL.Marcado,"ignorados",w)==true or lecturaR27(GL.Marcado,"pospuestos",w)==true then return true end
    end
    return false
  end
  if marcada(a) then return vista end
  local activa=lecturaR27(GL.MisionEnDiario,ancla)
  local puedeRecoger=false;local huecos=0
  local estilo=db.estiloRuta or "normal"
  if recogida and estilo~="rapida" and historialPendienteR39(ancla) and lecturaR27(GL.DestinoHecho,a.T)==false
    and ((activa==false and lecturaR27(GL.PuedeAceptarRuta,ancla)==true and lecturaR27(GL.DestinoHecho,a.A)==false) or (activa==true and objetivoPendienteR39(ancla))) then
    local pos=jugadorR27(g.m)
    local h=lecturaR27(GL.HuecosDiarioR18)
    local reserva=activa==false and 1 or 0
    if pos and DistanciaR8(pos,g.centro)<=g.radio^2 and type(h)=="number" and h>reserva then puedeRecoger=true;huecos=h-reserva end
  end
  local nuevasA,nuevasC,nuevasT={},{},{}
  for _,q in ipairs(g.ids) do
    if q~=ancla then
      local o=indice[q];local estado=lecturaR27(GL.MisionEnDiario,q)
      if not marcada(o) and historialPendienteR39(q) and lecturaR27(GL.DestinoHecho,o.T)==false then
        if estado==true and combate then
          -- R68: mismo criterio R44 para todas las salidas. Si el progreso
          -- es desconocido, conservar el paso original como respaldo.
          local listo=GL.ConsultarMisionR14 and GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)
          if listo==false then nuevasC[#nuevasC+1]=o.C;nuevasT[#nuevasT+1]=o.T
          elseif listo==true then nuevasT[#nuevasT+1]=o.T end
        elseif estado==false and puedeRecoger and huecos>0 and (estilo=="completa" or nivel<=o.Apaso.nivel+3)
          and lecturaR27(GL.PuedeAceptarRuta,q)==true and lecturaR27(GL.DestinoHecho,o.A)==false then
          nuevasA[#nuevasA+1]=o.A;huecos=huecos-1
        end
      end
    end
  end
  if #nuevasA+#nuevasC+#nuevasT==0 then return vista end
  local wp={}
  for _,accion in ipairs({"A","C","T"}) do
    for _,w in ipairs(vista.wp) do if w.a==accion then wp[#wp+1]=w end end
    local nuevas=accion=="A" and nuevasA or accion=="C" and nuevasC or nuevasT
    for _,w in ipairs(nuevas) do wp[#wp+1]=w end
  end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  copia.wp=wp;copia.grupoSalidaActivoR42=true
  copia.t=(vista.t or TextoDestinos(vista.wp))..(GL.ingles and " Joint outing: manually collect the optional quests if offered before leaving; complete accepted objectives together and turn them in on return. If unavailable, follow the original route." or " Salida conjunta R42: recoge manualmente las adicionales si se ofrecen antes de salir; completa juntos los objetivos aceptados y entrégalos al regresar. Si no están disponibles, sigue la ruta original.")
  if ancla==7003 then copia.t=copia.t..(GL.ingles and " Use the Ultra-Shrinker on giants and collect sea elemental cores on the coast; different enemies." or " Usa el Ultra-reductor en los gigantes y reúne núcleos de elementales de mar en la costa; son enemigos distintos.")
  elseif ancla==295 then copia.t=copia.t..(GL.ingles and " Fight the raptors and search ancient artifacts or loose soil for the Ados, Modr, Golm and Neru fragments; the fragments are not raptor loot." or " Combate a los raptores y busca los fragmentos de Ados, Modr, Golm y Neru en artefactos antiguos o tierra suelta; no son botín de los raptores.") end
  return copia
end

-- R43: misiones divididas y combates compartidos con PNJ lejanos.
-- Conservar el orden original y no añadir entregas lejanas.
local parejasR43={
  {a=22,b=38,m=1436,f="Alliance",min=9,localidad=true},
  {a=596,b=189,m=1434,f="Horde",min=30},
  {a=598,b=209,m=1434,f="Horde",min=37},
  {a=6461,b=1069,m=1442,f="Horde",min=15},
}
local rutaR43,seccionesR43,indiceR43
local function IndexarR43(r)
  if rutaR43==r and seccionesR43==r.secciones then return indiceR43 end
  rutaR43,seccionesR43,indiceR43=r,r.secciones,{}
  local ids={}
  for _,g in ipairs(parejasR43) do if g.f==r.faccion then ids[g.a]=g.m;ids[g.b]=g.m end end
  for si,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      for _,w in ipairs(p.wp or {}) do
        if ids[w.q] then
          local o=indiceR43[w.q] or {};indiceR43[w.q]=o
          local mapaPunto=(w.q==1069 and (w.a=="A" or w.a=="T")) and 1413 or ids[w.q]
          if o[w.a] or p.viaje or p.comprobar or p.meta or not PuntoValidoR8(w,mapaPunto,w.q,w.a) or (w.a~="A" and w.a~="C" and w.a~="T") then o.invalido=true
          else o[w.a]=w;o[w.a.."paso"]=p;o[w.a.."sec"]=si end
        end
      end
    end
  end
  return indiceR43
end
AgruparCercanasR43=function(p,vista)
  local r,db=GL.RUTA,GuiaAventureroDB
  if not r or r.propia or not r.inicio or not db or not vista or not vista.wp or vista.espera or vista.noAplicableR5 or p.viaje or p.comprobar or p.meta then return vista end
  local sec=r.secciones and r.secciones[db.seccion]
  if not sec or sec.pasos[db.paso]~=p then return vista end
  local n,m=lecturaR27(GL.NivelJugadorR14),lecturaR27(GL.MapaUnidadR14)
  if type(n)~="number" or n>=60 or not m then return vista end
  local propios,presentes={},{}
  for _,w in ipairs(p.wp) do propios[w]=true;presentes[w.q or false]=true end
  for _,w in ipairs(vista.wp) do if not propios[w] then return vista end end
  local indice=IndexarR43(r)
  local function valida(o)
    if not o or o.invalido or not o.A or not o.C or not o.T then return false end
    for _,a in ipairs({"A","C","T"}) do
      if lecturaR27(GL.Marcado,"ignorados",o[a])==true or lecturaR27(GL.Marcado,"pospuestos",o[a])==true then return false end
    end
    return historialPendienteR39(o.A.q) and lecturaR27(GL.DestinoHecho,o.T)==false
  end
  local function pendiente(o)
    return lecturaR27(GL.MisionEnDiario,o.A.q)==true and objetivoPendienteR39(o.A.q) and lecturaR27(GL.DestinoHecho,o.C)==false
  end
  for i,w in ipairs(vista.wp) do
    for _,g in ipairs(parejasR43) do
      local bq=w.q==g.a and g.b or (not g.localidad and w.q==g.b and g.a)
      if bq and not presentes[bq] and g.f==r.faccion and w.m==g.m and n>=g.min and (m==g.m or lecturaR27(GL.EnMapaR14,g.m)==true) then
        local a,b=indice[w.q],indice[bq]
        if valida(a) and valida(b) and a[w.a]==w and not DependeR8(w.q,bq) and not DependeR8(bq,w.q) then
          local nuevo
          if g.localidad and a.Asec==b.Asec and a.Csec==b.Csec and a.Tsec==b.Tsec and DistanciaR8(a.A,b.A)<=1 and DistanciaR8(a.T,b.T)<=1 then
            if w.a=="A" and #p.wp==1 and db.estiloRuta~="rapida" and lecturaR27(GL.MisionEnDiario,bq)==false and lecturaR27(GL.PuedeAceptarRuta,bq)==true and lecturaR27(GL.DestinoHecho,b.A)==false then
              local estado=lecturaR27(GL.MisionEnDiario,w.q)
              local h=lecturaR27(GL.HuecosDiarioR18);local pos=jugadorR27(g.m)
              if ((estado==false and lecturaR27(GL.PuedeAceptarRuta,w.q)==true and lecturaR27(GL.DestinoHecho,w)==false) or (estado==true and pendiente(a))) and type(h)=="number" and h>(estado==false and 1 or 0) and pos and DistanciaR8(pos,a.A)<=2.25 then nuevo=b.A end
            elseif w.a=="C" and pendiente(a) and pendiente(b) then nuevo=b.C
            elseif w.a=="T" and lecturaR27(GL.MisionEnDiario,w.q)==true and lecturaR27(GL.MisionEnDiario,bq)==true and lecturaR27(GL.ObjetivosListos,w.q)==true and lecturaR27(GL.ObjetivosListos,bq)==true then nuevo=b.T end
          elseif not g.localidad and w.a=="C" and DistanciaR8(a.C,b.C)<=25 and pendiente(a) and pendiente(b) then nuevo=b.C end
          if nuevo then
            local wp={};for j,d in ipairs(vista.wp) do wp[#wp+1]=d;if j==i then wp[#wp+1]=nuevo end end
            local copia={};for k,v in pairs(vista) do copia[k]=v end
            copia.wp=wp;copia.grupoCercanasActivoR43=true
            local aviso=g.localidad and (GL.ingles and " Joint local outing R43: pick up manually if offered; complete and turn in the accepted quests together." or " Salida local R43: recoge manualmente si se ofrece; completa y entrega juntas las misiones aceptadas.") or (GL.ingles and " Shared combat R43: complete the nearby accepted objective; retain the original turn-in destination." or " Combate compartido R43: completa el objetivo aceptado cercano; conserva el destino de entrega original.")
            copia.t=(vista.t or TextoDestinos(vista.wp))..aviso
            return copia
          end
        end
      end
    end
  end
  return vista
end

-- R50: plazos documentados (minutos nominales, no cuenta atrás simulada).
-- Proteger también una misión urgente activa al cambiar de paso. Los vuelos
-- se protegen solo en su propio paso, no durante todo el intervalo de retorno.
local plazosR50={[3364]=5,[95805]=10,[3522]=5,[257]=15,[258]=12,[647]=15,[212]=30,[1119]=120,[1560]=30,[2845]=15,[4491]=25,[2863]=60,[3843]=60}
local vuelosR50={[6323]=true,[6324]=true,[6342]=true}
-- R63: escolta documentada sin temporizador acreditado; proteger solo el paso.
local escoltasR63={[863]=true,[6641]=true,[6482]=true,[6544]=true} -- R65: Muglash/Vorsha, sin plazo inventado
-- R64: evento de combate; protección local, sin temporizador ficticio.
local eventosR64={[4021]=true}
-- R51: aceptar únicamente un estado de fallo explícito, nunca deducirlo
-- por IsComplete=false, un temporizador local o una API no disponible.
function GL.MisionFallidaR51(q)
  local f=C_QuestLog and C_QuestLog.IsFailed
  if type(f)~="function" and type(GetQuestLogTitle)~="function" then return nil end
  if type(q)~="number" or q<=0 or q%1~=0 or lecturaR27(GL.MisionEnDiario,q)~=true then return nil end
  local v=lecturaR27(f,q)
  if v==true or v==1 then return true end
  if v==false or v==0 then return false end
  local i=lecturaR27(GL.IndiceMisionR14,q)
  if type(i)=="number" and i>0 and i%1==0 and type(GetQuestLogTitle)=="function" then
    local ok,titulo,_,_,cabecera,_,estado,_,id=pcall(GetQuestLogTitle,i)
    if ok and not (issecretvalue and (issecretvalue(titulo) or issecretvalue(cabecera) or issecretvalue(estado) or issecretvalue(id)))
      and type(titulo)=="string" and cabecera==false and id==q then
      if estado==-1 then return true end
      if estado==1 then return false end
    end
  end
end
local function entregaUrgenteR49(p)
  for _,w in ipairs(p and p.wp or {}) do
    if (plazosR50[w.q] or vuelosR50[w.q] or escoltasR63[w.q] or eventosR64[w.q]) and (w.a=="A" or w.a=="C" or w.a=="T") and lecturaR27(GL.DestinoHecho,w)~=true then return true end
  end
  return false
end
local function consultarUrgenteR50()
  for q in pairs(plazosR50) do
    -- IsOnQuest/diario es la evidencia; no inferir actividad de un historial desconocido.
    if lecturaR27(GL.MisionEnDiario,q)==true and lecturaR27(GL.MisionCompletada,q)~=true and GL.MisionFallidaR51(q)~=true then return true end
  end
  return false
end
local function urgenteActivaR50()
  local c=GL._lecturasLeveo
  if not c or c.gen~=GL._genEstados or c.ruta~=GL.RUTA or c.db~=GuiaAventureroDB then return consultarUrgenteR50() end
  if c.urgente==nil then c.urgente=consultarUrgenteR50() end
  return c.urgente
end
function GL.PasoDisponible(p)
  local vista=DisponibleR26(p)
  if entregaUrgenteR49(p) then return vista end
  local r,d=GL.RUTA,GuiaAventureroDB
  -- No sumar otro presupuesto de huecos a una vista ya agrupada por R2-R26.
  if not p or vista~=p or not p.wp or p.viaje or p.meta or p.comprobar or not r or r.propia or not r.inicio or not d or d.paradaRutaR17==false then return vista end
  local sec=r.secciones and r.secciones[d.seccion]
  local pasos=sec and sec.pasos
  local i=d.paso
  if not pasos or type(i)~="number" or pasos[i]~=p then return vista end
  if GL.PersonajeVivoR14 and lecturaR27(GL.PersonajeVivoR14)~=true or lecturaR27(InCombatLockdown)==true then return vista end
  local nivel=lecturaR27(GL.NivelJugadorR14)
  if not nivel or nivel>=60 then return vista end
  local m=lecturaR27(GL.MapaUnidadR14)
  if not m then return vista end
  -- R29: consultar posición solo para recogida/entrega verificable; evitar
  -- repetir la consulta del estado del primer destino pendiente.
  local ancla,hechoAncla
  for _,w in ipairs(p.wp) do
    local hecho=lecturaR27(GL.DestinoHecho,w)
    if hecho~=true then ancla,hechoAncla=w,hecho;break end
  end
  if not ancla or not ancla.q or (ancla.a~="A" and ancla.a~="T") or not PuntoValidoR8(ancla,m,ancla.q,ancla.a) or hechoAncla~=false then return vista end
  if ancla.a=="T" and (lecturaR27(GL.MisionEnDiario,ancla.q)~=true or lecturaR27(GL.ObjetivosListos,ancla.q)~=true) then return vista end
  local pos=jugadorR27(m)
  if not pos or DistanciaR8(pos,ancla)>2.25 then return vista end
  if urgenteActivaR50() then return vista end
  local presentes,aceptar,entregar,recogidas={},{},{},{}
  local reserva=0
  for _,w in ipairs(p.wp) do
    if w.q and w.a=="A" and not recogidas[w.q] then
      recogidas[w.q]=true
      if lecturaR27(GL.DestinoHecho,w)~=true and lecturaR27(GL.MisionEnDiario,w.q)~=true then reserva=reserva+1 end
    end
    if w.q then presentes[w.q]=true end
  end
  local function cercano(w,a)
    return w.q and not presentes[w.q] and PuntoValidoR8(w,m,w.q,a) and DistanciaR8(w,ancla)<=2.25 and DistanciaR8(w,pos)<=2.25 and lecturaR27(GL.DestinoHecho,w)==false
  end
  local function nombre(w)
    return (w.n or tostring(w.q))..string.format(" (%.1f, %.1f)",w.x,w.y)
  end
  -- Entregas listas en ambos sentidos, aunque se hayan dejado atrás. No
  -- dependen de huecos ni del modo de ruta; no esperar a otra misión.
  for j=math.max(1,i-12),math.min(#pasos,i+12) do
    local otro=pasos[j]
    if otro~=p and not otro.viaje and not otro.meta and not otro.comprobar then
      for _,w in ipairs(otro.wp or {}) do
        if #entregar<4 and cercano(w,"T") and lecturaR27(GL.MisionEnDiario,w.q)==true and lecturaR27(GL.MisionCompletada,w.q)==false and lecturaR27(GL.ObjetivosListos,w.q)==true and GL.MisionFallidaR51(w.q)~=true then
          presentes[w.q]=true;entregar[#entregar+1]=nombre(w)
        end
      end
    end
  end
  local huecos=lecturaR27(GL.HuecosDiarioR18)
  local libres=huecos and math.max(0,huecos-reserva) or 0
  local estilo=d.estiloRuta or "normal"
  if estilo~="rapida" and libres>0 then
    for j=i+1,math.min(#pasos,i+12) do
      local otro=pasos[j]
      if otro.viaje or otro.meta or otro.comprobar or not otro.wp or #otro.wp==0 then break end
      for _,w in ipairs(otro.wp) do
        if #aceptar<math.min(4,libres) and cercano(w,"A") and (not otro.extra or estilo=="completa" or (otro.nivel and nivel<=otro.nivel+3))
          and lecturaR27(GL.MisionEnDiario,w.q)==false and lecturaR27(GL.MisionCompletada,w.q)==false and historialR27(w.q)==false
          and lecturaR27(GL.PuedeAceptarRuta,w.q)==true then
          local independiente=true
          for q in pairs(presentes) do if DependeR8(w.q,q) or DependeR8(q,w.q) then independiente=false;break end end
          if independiente then presentes[w.q]=true;aceptar[#aceptar+1]=nombre(w) end
        end
      end
    end
  end
  -- R38: una entrega lista puede desbloquear otra recogida en esta parada.
  -- Es una sugerencia condicional, no una aceptación ni un destino nuevo.
  -- Compartir el presupuesto R27 y contar como máximo un hueco tras entregar.
  local sucesora
  if estilo~="rapida" and huecos~=nil and huecos>=reserva+#aceptar
    and #aceptar<4 and ancla.a=="T" and lecturaR27(GL.Marcado,"pospuestos",ancla)~=true
    and lecturaR27(GL.MisionCompletada,ancla.q)==false then
    local function desbloquea(w)
      local req=GL.requisitosRuta[w.q]
      if not req then return false end
      local positiva=false
      for _,campo in ipairs({"todas","alguna"}) do
        for _,id in ipairs(req[campo] or {}) do if id==ancla.q then positiva=true end end
      end
      if not positiva or DependeR8(ancla.q,w.q) then return false end
      -- No tratar como futura una rama excluyente ni una cadena de otro PNJ
      -- lejano. Los demás requisitos deben estar confirmados ya.
      for q in pairs(presentes) do
        if q~=ancla.q and (DependeR8(w.q,q) or DependeR8(q,w.q)) then return false end
      end
      local ahora,_,duda=GL.PuedeAceptarRuta(w.q)
      return ahora==false and not duda and GL.PuedeAceptarRuta(w.q,{[ancla.q]=true})==true
    end
    for j=i+1,math.min(#pasos,i+12) do
      local otro=pasos[j]
      if otro.viaje or otro.meta or otro.comprobar or not otro.wp or #otro.wp==0 then break end
      for _,w in ipairs(otro.wp) do
        if cercano(w,"A") and (not otro.extra or estilo=="completa" or (otro.nivel and nivel<=otro.nivel+3))
          and lecturaR27(GL.Marcado,"pospuestos",w)~=true
          and lecturaR27(GL.MisionEnDiario,w.q)==false and lecturaR27(GL.MisionCompletada,w.q)==false
          and historialR27(w.q)==false and desbloquea(w) then
          sucesora=nombre(w);break
        end
      end
      if sucesora then break end
    end
  end
  if #aceptar+#entregar==0 and not sucesora then return vista end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  local texto={vista.t or TextoDestinos(vista.wp)}
  if #entregar>0 then texto[#texto+1]=(GL.ingles and "Nearby ready turn-ins (if accessible): " or "Entregas cercanas listas (si el PNJ es accesible): ")..table.concat(entregar,"; ") end
  if #aceptar>0 then texto[#texto+1]=(GL.ingles and "Nearby pickups before leaving (if offered): " or "Recogidas cercanas antes de salir (si se ofrecen): ")..table.concat(aceptar,"; ") end
  if sucesora then texto[#texto+1]=(GL.ingles and "After turning in the current quest, check for the follow-up before leaving (only if offered and a quest slot is free): " or "Tras entregar la misión actual, comprueba la continuación antes de salir (solo si se ofrece y queda hueco en el diario): ")..sucesora end
  copia.t=table.concat(texto,"\n")
  return copia
end

-- R28: oportunidades en el corredor geométrico hasta el destino seleccionado.
-- Consultivo: no deduce caminos transitables, no cambia índices ni waypoints.
local DisponibleR27=GL.PasoDisponible
function GL.PasoDisponible(p)
  local vista=DisponibleR27(p)
  if entregaUrgenteR49(p) then return vista end
  local r,d=GL.RUTA,GuiaAventureroDB
  if not p or vista~=p or not p.wp or p.viaje or p.meta or p.comprobar or not r or r.propia or not r.inicio or not d or d.paradaRutaR17==false then return vista end
  local sec=r.secciones and r.secciones[d.seccion]
  local pasos=sec and sec.pasos
  local i=d.paso
  if not pasos or type(i)~="number" or pasos[i]~=p then return vista end
  if (GL.PersonajeVivoR14 and lecturaR27(GL.PersonajeVivoR14)~=true) or lecturaR27(InCombatLockdown)==true then return vista end
  local nivel=lecturaR27(GL.NivelJugadorR14)
  if type(nivel)~="number" or nivel<1 or nivel>=60 then return vista end
  local m=lecturaR27(GL.MapaUnidadR14)
  if not m then return vista end
  -- R29: comprobar el destino antes de solicitar coordenadas al cliente.
  -- Respetar el destino seleccionado manualmente, no el primer punto de una lista reordenada.
  local indice=d.destino
  if type(indice)~="number" or indice%1~=0 then return vista end
  local ancla=p.wp[indice]
  if not ancla or not ancla.q or (ancla.a~="C" and ancla.a~="T") or not PuntoValidoR8(ancla,m,ancla.q,ancla.a)
    or lecturaR27(GL.MisionEnDiario,ancla.q)~=true or lecturaR27(GL.DestinoHecho,ancla)~=false or lecturaR27(GL.Marcado,"pospuestos",ancla)==true
    or (ancla.a=="T" and lecturaR27(GL.ObjetivosListos,ancla.q)~=true) then return vista end
  if urgenteActivaR50() then return vista end
  local pos=jugadorR27(m)
  if not pos then return vista end
  local dx,dy=ancla.x-pos.x,ancla.y-pos.y
  local l2=dx*dx+dy*dy
  if l2<25 then return vista end
  -- Una banda estrecha y solo la parte interior del segmento. No usar mapas distintos,
  -- extremos ni prolongaciones. El umbral es en % del mapa, no metros.
  local function corredor(w)
    if not w.q or not PuntoValidoR8(w,m,w.q,w.a) then return nil end
    local x,y=w.x-pos.x,w.y-pos.y
    local u=(x*dx+y*dy)/l2
    if u<0.08 or u>0.92 or (x-u*dx)^2+(y-u*dy)^2>1 then return nil end
    -- Máximo 1 punto porcentual extra de recorrido geométrico individual.
    if math.sqrt(DistanciaR8(pos,w))+math.sqrt(DistanciaR8(w,ancla))-math.sqrt(l2)>1 then return nil end
    return u
  end
  local presentes,reserva,recogidas={ },0,{}
  for _,w in ipairs(p.wp) do
    if w.q then
      presentes[w.q]=true
      if w.a=="A" and not recogidas[w.q] then
        recogidas[w.q]=true
        if lecturaR27(GL.DestinoHecho,w)~=true and lecturaR27(GL.MisionEnDiario,w.q)~=true then reserva=reserva+1 end
      end
    end
  end
  local candidatos,futuros={},{}
  local function escanear(j,fin,dir)
    while (dir==1 and j<=fin) or (dir==-1 and j>=fin) do
      local otro=pasos[j]
      if not otro or otro.viaje or otro.meta or otro.comprobar or not otro.wp or #otro.wp==0 then break end
      -- No atravesar cambio de mapa o puntos manuales sin misión verificable.
      local barrera=false
      for _,w in ipairs(otro.wp) do if w.m~=m or not w.q or not (w.a=="A" or w.a=="C" or w.a=="T") then barrera=true;break end end
      if barrera then break end
      for k,w in ipairs(otro.wp) do
        if not presentes[w.q] then
          local u=corredor(w)
          if u and lecturaR27(GL.DestinoHecho,w)==false and lecturaR27(GL.Marcado,"pospuestos",w)~=true and lecturaR27(GL.MisionCompletada,w.q)==false then
            local estado=lecturaR27(GL.MisionEnDiario,w.q)
            if estado==true and GL.MisionFallidaR51(w.q)~=true and (w.a=="C" and (not GL.HistorialRequisitoR37 or objetivoPendienteR39(w.q)) or (w.a=="T" and lecturaR27(GL.ObjetivosListos,w.q)==true)) then
              candidatos[#candidatos+1]={w=w,u=u}
            elseif dir==1 and estado==false and (w.a=="A" or w.a=="C") then
              local f=futuros[w.q] or {};futuros[w.q]=f
              local clave=w.a
              if f[clave] then f.ambiguo=true else f[clave]={w=w,u=u,p=otro,orden=j*1000+k} end
            end
          end
        end
      end
      j=j+dir
    end
  end
  escanear(i-1,math.max(1,i-12),-1)
  escanear(i+1,math.min(#pasos,i+12),1)
  local function antes(a,b) if a.u==b.u then if a.w.q==b.w.q then return a.w.a<b.w.a end return a.w.q<b.w.q end return a.u<b.u end
  table.sort(candidatos,antes)
  local elegidos={}
  -- R45: la suma de pequeños desvíos individuales puede exceder el límite.
  -- Evaluar la cadena completa de puntos en orden de avance, también los C
  -- asociados a las recogidas futuras. No cambiar los destinos de la flecha.
  local function dentroPresupuesto(o)
    local puntos={}
    local function agregar(v)
      puntos[#puntos+1]={w=v.w,u=v.u}
      if v.objetivo then puntos[#puntos+1]={w=v.objetivo,u=corredor(v.objetivo)} end
    end
    for _,v in ipairs(elegidos) do agregar(v) end
    agregar(o)
    table.sort(puntos,antes)
    local total,ultimo=0,pos
    for _,v in ipairs(puntos) do total=total+math.sqrt(DistanciaR8(ultimo,v.w));ultimo=v.w end
    total=total+math.sqrt(DistanciaR8(ultimo,ancla))
    return total-math.sqrt(l2)<=1+1e-9
  end
  for _,o in ipairs(candidatos) do
    if #elegidos>=4 then break end
    if not presentes[o.w.q] and dentroPresupuesto(o) then presentes[o.w.q]=true;elegidos[#elegidos+1]=o end
  end
  local estilo=d.estiloRuta or "normal"
  local huecos=lecturaR27(GL.HuecosDiarioR18)
  local libres=type(huecos)=="number" and math.max(0,huecos-reserva) or 0
  if estilo~="rapida" and libres>0 and #elegidos<4 then
    local posibles={}
    for q,f in pairs(futuros) do
      local a,c=f.A,f.C
      if not presentes[q] and not f.ambiguo and a and c and a.orden<c.orden and a.u<c.u
        and (not a.p.extra or estilo=="completa" or (a.p.nivel and nivel<=a.p.nivel+3))
        and (not c.p.extra or estilo=="completa" or (c.p.nivel and nivel<=c.p.nivel+3))
        and historialR27(q)==false and lecturaR27(PuedeAgruparRecogidaR19,q)==true then
        -- Comprobar también el desvío conjunto A+C, no sumar dos tolerancias.
        local desvio=math.sqrt(DistanciaR8(pos,a.w))+math.sqrt(DistanciaR8(a.w,c.w))+math.sqrt(DistanciaR8(c.w,ancla))-math.sqrt(l2)
        if desvio<=1 then posibles[#posibles+1]={w=a.w,u=a.u,objetivo=c.w} end
      end
    end
    table.sort(posibles,antes)
    for _,o in ipairs(posibles) do
      if libres<=0 or #elegidos>=4 then break end
      local independiente=true
      for q in pairs(presentes) do if DependeR8(o.w.q,q) or DependeR8(q,o.w.q) then independiente=false;break end end
      if independiente and dentroPresupuesto(o) then presentes[o.w.q]=true;elegidos[#elegidos+1]=o;libres=libres-1 end
    end
  end
  if #elegidos==0 then return vista end
  table.sort(elegidos,antes)
  local texto={vista.t or TextoDestinos(vista.wp),GL.ingles and "Along the way (approximate, if accessible; no forced detours):" or "Durante el trayecto (orientativo, si es accesible; sin desvíos obligatorios):"}
  local function nombre(w) return (w.n or tostring(w.q))..string.format(" (%.1f, %.1f)",w.x,w.y) end
  for _,o in ipairs(elegidos) do
    local w=o.w
    if o.objetivo then
      texto[#texto+1]=(GL.ingles and "If offered: " or "Si se ofrece: ")..nombre(w).." → "..nombre(o.objetivo)
    else
      texto[#texto+1]=(w.a=="T" and (GL.ingles and "Ready turn-in: " or "Entrega lista: ") or (GL.ingles and "Active objective: " or "Objetivo activo: "))..nombre(w)
    end
  end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  copia.t=table.concat(texto,"\n")
  return copia
end

-- R39: objetivos compartidos con recogidas alejadas. Solo aconsejar
-- cuando AMBAS misiones están activas; nunca insertar destinos ni desviar a otro PNJ.
local DisponibleR38=GL.PasoDisponible
local parejasR39={
  {a=596,b=189,m=1434,horda=true,es="Recoge orejas y collares de huesos sangrientos de los Sangrapellejo.",en="Loot Bloodscalp ears and bloody bone necklaces from Bloodscalp trolls."},
  {a=598,b=209,m=1434,horda=true,es="Recoge colmillos y collares de huesos partidos de los Machacacráneos.",en="Loot Skullsplitter tusks and split bone necklaces from Skullsplitter trolls."},
  {a=6461,b=1069,m=1442,horda=true,es="Combate a las arañas musgondo y busca los sacos de huevos de la zona; son objetivos distintos de la misma visita.",en="Fight Deepmoss spiders and look for egg sacs in the area; these are separate objectives on the same visit."},
  {a=8365,b=2875,m=1446,es="En la cala de piratas, recoge sombreros y derrota a Andre Barbafuego si faltan ambos objetivos.",en="At Lost Rigger Cove, collect hats and defeat Andre Firebeard if both objectives remain."},
  -- R40: zonas compartidas documentadas; no afirmar que todos los enemigos
  -- cuentan para ambas misiones. El radio 10 solo se usa para la pareja de Tirión.
  {a=6162,b=8460,m=1448,horda=true,r40=true,es="En la aldea Muertobosque, derrota al señor supremo Ror, recoge su garra y aprovecha los furbolgs Muertobosque que pide Grazle.",en="In Deadwood Village, defeat Overlord Ror, loot his claw and fight the Deadwood furbolgs requested by Grazle."},
  {a=5542,b=5543,m=1423,radio2=100,r40=true,es="En el suroeste de las Tierras de la Peste del Este, combate a los perros de la peste y murciélagos de la peste que pide Tirión; son bajas distintas.",en="In southwestern Eastern Plaguelands, fight the plaguehounds and plaguebats requested by Tirion; they are separate kill objectives."},
  {a=5542,b=5544,m=1423,r40=true,es="Mientras buscas perros de la peste, saquea también la carne de gusanos carroñeros de la zona para Tirión.",en="While looking for plaguehounds, also loot meat from carrion grubs in the area for Tirion."},
  {a=5543,b=5544,m=1423,r40=true,es="Mientras buscas murciélagos de la peste, saquea también la carne de gusanos carroñeros de la zona para Tirión.",en="While looking for plaguebats, also loot meat from carrion grubs in the area for Tirion."},
  {a=8464,b=977,m=1452,r40=true,es="Aprovecha la visita a la aldea Nevada y las cuevas de yetis al sur: son combates distintos; recoge los cuernos de yeti que falten.",en="Make use of the visit to Winterfall Village and the yeti caves to the south: these are separate fights; loot any remaining yeti horns."},
}
local porMisionR39={}
-- R40: una misión puede participar en varias asociaciones. No se pisan entre sí.
for _,par in ipairs(parejasR39) do
  for _,q in ipairs({par.a,par.b}) do
    local lista=porMisionR39[q] or {};porMisionR39[q]=lista;lista[#lista+1]=par
  end
end
local vaciasParejaR40={}
local function mapaParejaR40(q,r,m)
  local lista=porMisionR39[q]
  if not lista then return false end
  for _,par in ipairs(lista) do
    if (not par.horda or r.faccion=="Horde") and (not m or par.m==m) then return true end
  end
  return false
end
local rutaR39,seccionesR39,indiceR39,pasosR39
local function indexarR39(r)
  if rutaR39==r and seccionesR39==r.secciones then return end
  rutaR39,seccionesR39,indiceR39,pasosR39=r,r.secciones,{},{}
  for _,sec in ipairs(r.secciones or {}) do
    for _,p in ipairs(sec.pasos or {}) do
      if not p.viaje and not p.meta and not p.comprobar then
        for _,w in ipairs(p.wp or {}) do
          if mapaParejaR40(w.q,r) and (w.a=="C" or w.a=="T") and PuntoValidoR8(w,w.m,w.q,w.a) then
            local o=indiceR39[w.q] or {};indiceR39[w.q]=o
            local ant=o[w.a]
            if ant==nil then o[w.a]=w elseif ant and (ant.m~=w.m or ant.x~=w.x or ant.y~=w.y) then o[w.a]=false end
            if w.a=="C" and mapaParejaR40(w.q,r,w.m) then pasosR39[p]=true end
          end
        end
      end
    end
  end
end
function GL.PasoDisponible(p)
  local vista=DisponibleR38(p)
  if vista and vista.grupoSalidaActivoR42 then return vista end
  local r=GL.RUTA
  if not p or not vista or not vista.wp or vista.espera or vista.noAplicableR5 or not r or r.propia or not r.inicio or (r.faccion~="Alliance" and r.faccion~="Horde") then return vista end
  local candidato=false
  for _,w in ipairs(vista.wp) do if w.a=="C" and mapaParejaR40(w.q,r,w.m) then candidato=true;break end end
  if not candidato then return vista end
  indexarR39(r);if not pasosR39[p] then return vista end
  local nivel=lecturaR27(GL.NivelJugadorR14)
  local mapa=lecturaR27(GL.MapaUnidadR14)
  if not mapa or type(nivel)~="number" or nivel>=60 then return vista end
  local vistos,textos,estados={},{},{}
  local function pendiente(q,o)
    if estados[q]~=nil then return estados[q] end
    estados[q]=not not (o and o.C and o.T and lecturaR27(GL.MisionEnDiario,q)==true and lecturaR27(GL.MisionCompletada,q)==false
      and objetivoPendienteR39(q) and lecturaR27(GL.DestinoHecho,o.C)==false and lecturaR27(GL.DestinoHecho,o.T)==false
      and lecturaR27(GL.Marcado,"pospuestos",o.C)~=true and lecturaR27(GL.Marcado,"pospuestos",o.T)~=true)
    return estados[q]
  end
  for _,w in ipairs(vista.wp) do
    for _,par in ipairs(porMisionR39[w.q] or vaciasParejaR40) do
      if w.a=="C" and w.m==par.m and (not par.horda or r.faccion=="Horde") and not vistos[par]
        and (mapa==par.m or lecturaR27(GL.EnMapaR14,par.m)==true) then
        local a,b=indiceR39[par.a],indiceR39[par.b]
        if a and b and a.C and b.C and a.C.m==par.m and b.C.m==par.m and DistanciaR8(a.C,b.C)<=(par.radio2 or 25)
          and (not par.r40 or (historialPendienteR39(par.a) and historialPendienteR39(par.b)))
          and not DependeR8(par.a,par.b) and not DependeR8(par.b,par.a) and pendiente(par.a,a) and pendiente(par.b,b) then
          vistos[par]=true;textos[#textos+1]=GL.ingles and par.en or par.es
        end
      end
    end
  end
  if #textos==0 then return vista end
  local copia={};for k,v in pairs(vista) do copia[k]=v end
  copia.t=(vista.t or TextoDestinos(vista.wp))..(GL.ingles and " Shared targets: " or " Objetivos compartidos: ")..table.concat(textos," ")
  return copia
end

-- R51: punto común de protección de todas las capas, también de las que
-- modifican la navegación. No tocar el itinerario ni las metas originales.
do
  local completa,ligera,circuito=GL.PasoDisponible,GL.PasoDisponibleNavegacionR29,GL.RecogidasCircuitoR18
  local function oficial(r) return r and not r.propia and r.inicio and (r.faccion=="Alliance" or r.faccion=="Horde") end
  local function actual(r,db,p)
    local sec=type(db)=="table" and r and r.secciones and r.secciones[db.seccion]
    return sec and sec.pasos and sec.pasos[db.paso]==p
  end
  local function pasoActual(r,db)
    local sec=type(db)=="table" and r and r.secciones and r.secciones[db.seccion]
    return sec and sec.pasos and sec.pasos[db.paso]
  end
  function GL.ProteccionUrgenteR51(p)
    local r,db=GL.RUTA,GuiaAventureroDB
    if not oficial(r) then return false end
    p=p or pasoActual(r,db)
    local rec=type(db)=="table" and db.recuperacionR51
    if type(rec)=="table" and rec.ruta==r.id and rec.inicio==r.inicio and rec.s==db.seccion and rec.p==db.paso then return true end
    return entregaUrgenteR49(p) or urgenteActivaR50()
  end
  local function marcada(w)
    return lecturaR27(GL.Marcado,"ignorados",w)==true or lecturaR27(GL.Marcado,"pospuestos",w)==true
  end
  -- Una única recogida válida anterior o del mismo paso. No escoger entre
  -- alternativas ambiguas ni entre PNJ de facciones distintas.
  local function recogida(r,db,q)
    local a
    for si=1,db.seccion do
      for pi,sp in ipairs(r.secciones[si].pasos or {}) do
        if si<db.seccion or pi<=db.paso then
          for _,w in ipairs(sp.wp or {}) do
            if w.q==q and w.a=="A" then
              if a or type(w.m)~="number" or w.m<=0 or w.m%1~=0 or not PuntoValidoR8(w,w.m,q,"A") or w.alternativa then return nil end
              a=w
            end
          end
        end
      end
    end
    if a and not marcada(a) then return a end
  end
  local function recuperacion(p)
    local r,db=GL.RUTA,GuiaAventureroDB
    if not oficial(r) or type(db)~="table" or not p or not actual(r,db,p) or type(r.id)~="string" or type(r.inicio)~="string" then return nil end
    local rec=db.recuperacionR51
    local q
    if type(rec)=="table" and rec.ruta==r.id and rec.inicio==r.inicio and rec.s==db.seccion and rec.p==db.paso then
      for _,w in ipairs(p.wp or {}) do if w.q==rec.q and not marcada(w) then q=rec.q;break end end
      if q then
        local activa=lecturaR27(GL.MisionEnDiario,q)
        local fallo=GL.MisionFallidaR51(q)
        if activa==false and lecturaR27(GL.HistorialRequisitoR37,q)==false then rec.ausente=true end
        if lecturaR27(GL.MisionCompletada,q)==true or (activa==true and (fallo==false or (rec.ausente==true and fallo~=true))) then q=nil end
      end
    end
    if not q then
      if rec~=nil then db.recuperacionR51=nil end
      -- Limitar las consultas de fallo a misiones del paso actual.
      -- R67: consultar el fallo una vez por tramo del mismo ID. Solo las
      -- misiones con fallo confirmado requieren consultar marcas e historial.
      -- Si A está ignorada, C/T del mismo ID aún pueden requerir recuperación.
      local ultima,fallo,comprobada
      for _,w in ipairs(p.wp or {}) do
        if w.q then
          if w.q~=ultima then ultima,fallo,comprobada=w.q,GL.MisionFallidaR51(w.q),false end
          if fallo==true and not comprobada and not marcada(w) then
            comprobada=true
            if lecturaR27(GL.MisionCompletada,w.q)~=true then q=w.q;break end
          end
        end
      end
      if q then db.recuperacionR51={ruta=r.id,inicio=r.inicio,s=db.seccion,p=db.paso,q=q} end
    end
    if not q then return nil end
    local a=recogida(r,db,q)
    local estado=lecturaR27(GL.MisionEnDiario,q)
    local fallo=GL.MisionFallidaR51(q)
    local texto,wp
    local nombre=(a and a.n) or (GL.ingles and "Quest " or "Misión ")..tostring(q)
    if estado==true and fallo==true then
      texto=GL.ingles and "Quest failed: abandon it manually and accept it again. " or "Misión fallida: abandónala manualmente y vuelve a aceptarla. "
    elseif estado==false and lecturaR27(GL.HistorialRequisitoR37,q)==false then
      texto=GL.ingles and "Retry the quest at its original quest giver. " or "Repite la misión con su PNJ de recogida original. "
      local h=lecturaR27(GL.HuecosDiarioR18)
      if a and lecturaR27(GL.PuedeAceptarRuta,q)==true and type(h)=="number" and h>0 then wp={a}
      elseif type(h)~="number" or h<=0 then texto=texto..(GL.ingles and "Check that a quest log slot is free. " or "Comprueba que queda un hueco en el diario. ") end
    else
      texto=GL.ingles and "Waiting for the quest log to confirm the retry. " or "Esperando a que el diario confirme el estado de la misión para repetirla. "
    end
    texto=texto..nombre..(a and string.format(" (%s %.1f, %.1f).",a.z or tostring(a.m),a.x,a.y) or (GL.ingles and ". Check the original quest giver manually." or ". Comprueba manualmente el PNJ original."))
    return {t=texto,wp=wp or {},espera=true,recuperacionActivaR51=true}
  end
  -- R54: adelantar El ermitaño mediante referencias originales, sin mover pasos.
  local rutaR54,seccionesR54,ermitanoR54
  local function indiceR54(r)
    if rutaR54==r and seccionesR54==r.secciones then return ermitanoR54 end
    rutaR54,seccionesR54,ermitanoR54=r,r.secciones,nil
    local o={}
    for _,sec in ipairs(r.secciones or {}) do
      for _,sp in ipairs(sec.pasos or {}) do
        for _,w in ipairs(sp.wp or {}) do
          if w.q==165 then
            if not sp.extra or sp.viaje or sp.comprobar or #sp.wp~=2 or o[w.a]
              or (w.a~="A" and w.a~="T") or not PuntoValidoR8(w,1431,165,w.a) then return nil end
            o[w.a]=w
          end
        end
      end
    end
    if o.A and o.T and o.A.x==75.3 and o.A.y==48.8 and o.T.x==28.1 and o.T.y==31.5 then ermitanoR54=o end
    return ermitanoR54
  end
  local function adelantarR54(p,vista)
    local a,t=p and p.extra and p.wp and p.wp[1],p and p.wp and p.wp[2]
    if not a or (a.q~=148 and a.q~=164) or #p.wp~=2 or p.viaje or p.comprobar or p.meta
      or type(p.nivel)~="number" or not PuntoValidoR8(a,1431,a.q,"A") or not PuntoValidoR8(t,1431,a.q,"T") then return vista end
    local r,db=GL.RUTA,GuiaAventureroDB
    if not oficial(r) or r.faccion~="Alliance" or type(db)~="table" or db.estiloRuta=="rapida"
      or GL.ProteccionUrgenteR51(p) or marcada(a) or marcada(t) then return vista end
    local nivel,mapa=lecturaR27(GL.NivelJugadorR14),lecturaR27(GL.MapaUnidadR14)
    if type(nivel)~="number" or nivel<20 or nivel>=60 or not mapa or
      (mapa~=1431 and lecturaR27(GL.EnMapaR14,1431)~=true)
      or (db.estiloRuta~="completa" and nivel>p.nivel+3) then return vista end
    local o=indiceR54(r)
    if not o or marcada(o.A) or marcada(o.T) or lecturaR27(GL.HistorialRequisitoR37,165)~=false
      or lecturaR27(GL.HistorialRequisitoR37,a.q)~=false or lecturaR27(GL.DestinoHecho,t)~=false then return vista end
    local activa,ancla=lecturaR27(GL.MisionEnDiario,165),lecturaR27(GL.MisionEnDiario,a.q)
    if a.q==164 then
      -- Agrupar solo entregas aceptadas, listas y con desvío geométrico limitado.
      if not actual(r,db,p) or activa~=true or ancla~=true or lecturaR27(GL.MisionFallidaR51,165)==true
        or lecturaR27(GL.MisionFallidaR51,164)==true or lecturaR27(GL.ObjetivosListos,165)~=true
        or lecturaR27(GL.ObjetivosListos,164)~=true or lecturaR27(GL.DestinoHecho,o.T)~=false then return vista end
      if a.x~=o.A.x or a.y~=o.A.y or t.x~=7.8 or t.y~=34.1 then return vista end
      local pos=jugadorR27(1431)
      if not pos or math.sqrt(DistanciaR8(pos,o.T))+math.sqrt(DistanciaR8(o.T,t))-math.sqrt(DistanciaR8(pos,t))>5 then return vista end
      local copia={};for k,v in pairs(p) do copia[k]=v end
      copia.wp={a,o.T,t};copia.grupoErmitanoR54=true
      copia.t=GL.ingles and "Both deliveries are ready. Stop at Abercrombie for The Hermit (165) on the way to Sven; then deliver to Sven." or "Ambas entregas están listas. De camino a Sven, entrega El ermitaño (165) a Abercrombie y después Entrega a Sven."
      return copia
    end
    -- Si 148 ya está aceptada, no exigir de nuevo el requisito histórico.
    if ancla~=false or activa==nil or a.x~=o.T.x or a.y~=o.T.y then return vista end
    local texto,wp
    if activa==true then
      if lecturaR27(GL.MisionFallidaR51,165)==true then
        texto=GL.ingles and "The Hermit (165) failed. Abandon it manually and retry before Darkshire Supplies." or "El ermitaño (165) ha fallado. Abandónala manualmente y repítela antes de Suministros de Villa Oscura."
      elseif lecturaR27(GL.DestinoHecho,o.T)==false then
        wp={o.T};texto=GL.ingles and "Deliver The Hermit (165) to Abercrombie first. Darkshire Supplies will become available when the log confirms it." or "Entrega primero El ermitaño (165) a Abercrombie. Suministros de Villa Oscura aparecerá al confirmarse la entrega."
      end
    elseif activa==false and lecturaR27(GL.PuedeAceptarRuta,165)==true and lecturaR27(GL.DestinoHecho,o.A)==false then
      local h=lecturaR27(GL.HuecosDiarioR18)
      if type(h)=="number" and h>0 then
        wp={o.A};texto=GL.ingles and "Accept The Hermit (165) from Elaine Carevin first, then deliver to Abercrombie. This unlocks Darkshire Supplies." or "Recoge primero El ermitaño (165) con Elaine Carevin y entrégala a Abercrombie. Así desbloqueas Suministros de Villa Oscura."
      else
        texto=GL.ingles and "Check that a quest log slot is free before accepting The Hermit (165), or skip this optional chain manually." or "Comprueba que queda un hueco en el diario para El ermitaño (165), o pasa manualmente esta cadena opcional."
      end
    end
    if not texto then return vista end
    return {t=texto,wp=wp or {},espera=true,requisitoErmitanoR54=true}
  end
  local function vistaProtegida(p,fn)
    local rec=recuperacion(p)
    if rec then return rec end
    local v=fn(p)
    -- Camino caliente: si la vista es el paso original no hay ampliaciones
    -- que suprimir. Evita 13 consultas adicionales por cada actualización.
    if v~=p and p and p.wp then
      if GL.ProteccionUrgenteR51(p) then return DisponibleSinAgrupar(p) end
      -- Una compañera fallida no debe regresar como destino dinámico,
      -- aunque su temporizador ya no bloquee las demás recomendaciones.
      if v and v.wp and v.wp~=p.wp then
        for _,w in ipairs(v.wp) do
          if w.q then
            local original=false;for _,o in ipairs(p.wp) do if o==w then original=true;break end end
            if not original and GL.MisionFallidaR51(w.q)==true then return DisponibleSinAgrupar(p) end
          end
        end
      end
    end
    return adelantarR54(p,v)
  end
  function GL.PasoDisponible(p) return vistaProtegida(p,completa) end
  function GL.PasoDisponibleNavegacionR29(p) return vistaProtegida(p,ligera) end
  function GL.RecogidasCircuitoR18(p)
    if GL.ProteccionUrgenteR51() then return {} end
    return circuito(p)
  end
end

-- R5: distinguir un hueco filtrado de una tarea manual o de una meta XP.
-- La consulta es finita, no altera la ruta y nunca marca misiones como hechas.
function GL.BuscarPasoAplicableR5(r, s, p, direccion, incluirActual)
  if not (r and r.secciones and r.secciones[s] and r.secciones[s].pasos[p]) then return nil end
  direccion = direccion == -1 and -1 or 1
  while r.secciones[s] do
    if incluirActual then
      local vista = GL.PasoDisponible(r.secciones[s].pasos[p])
      if not vista or not vista.noAplicableR5 then return s, p, vista end
    end
    incluirActual = true
    p = p + direccion
    if p > #r.secciones[s].pasos then s, p = s + 1, 1
    elseif p < 1 then
      s = s - 1
      if r.secciones[s] then p = #r.secciones[s].pasos end
    end
    if not r.secciones[s] then return nil end
  end
end

function GL.NormalizarPasoR5(r, db)
  if not (r and db and r.secciones and r.secciones[db.seccion] and r.secciones[db.seccion].pasos[db.paso]) then return false end
  local s, p = GL.BuscarPasoAplicableR5(r, db.seccion, db.paso, 1, true)
  if not s or (s == db.seccion and p == db.paso) then return false end
  db.seccion, db.paso, db.destino = s, p, 1
  if GL.BloqueoPasoR09 then GL.BloqueoPasoR09(false) else db.bloqueoPasoR09 = nil end
  return true
end

-- Se conservan las fotos originales en progresoR09. Los números de paso y
-- destino solo tienen sentido en la ruta y el inicio donde se guardaron.
function GL.MigrarPerfilR6(r, db, foto)
  if not foto then return end
  local porAccion, ambiguas = {}, {}
  for i, sec in ipairs(r.secciones) do
    for j, p in ipairs(sec.pasos) do
      for _, d in ipairs(p.wp or {}) do
        if d.q and d.a then
          local clave = d.a .. d.q
          if porAccion[clave] then ambiguas[clave] = true end
          porAccion[clave] = { sec = i, paso = j, destino = d }
        end
      end
    end
  end
  local function buscar(clave)
    if clave and not ambiguas[clave] then return porAccion[clave] end
  end
  for _, campo in ipairs({"ignorados", "pospuestos"}) do
    if type(foto[campo]) == "table" then
      db[campo] = db[campo] or {}
      for clave, v in pairs(foto[campo]) do
        if v == true then
          local q, a = clave:match("^(%d+):([ACT]):")
          local entrada = q and buscar(a .. q)
          -- Un cambio de idioma no debe hacer desaparecer una marca.
          db[campo][entrada and GL.ClaveDestino(entrada.destino) or clave] = true
        end
      end
    end
  end

  -- Estas dos versiones comparten el mismo índice. Para otras se conserva
  -- el archivo íntegro y se parte de la sección de nivel y zona.
  if db.version ~= "10.0.0" and db.version ~= "10.0.1" then return end
  local indice = GL.IndiceAnteriorR6(r.idPerfil, GL.Raza())
  if not indice then return end
  for k, texto in pairs(foto.notas or {}) do
    local nueva
    for accion in (indice[k] or ""):gmatch("[ACT]%d+") do
      local m = buscar(accion)
      if m then
        local clave = m.sec .. ":" .. m.paso
        if nueva and nueva ~= clave then nueva = nil; break end
        nueva = clave
      end
    end
    if nueva then
      db.notas = db.notas or {}
      if not db.notas[nueva] then db.notas[nueva] = texto end
    end
  end
  local anterior = indice[tostring(foto.seccion) .. ":" .. tostring(foto.paso)]
  if not anterior then return end
  local orden, seleccionado = {}, GL.EnteroGuardado(foto.destino) or 1
  for accion in anterior:gmatch("[^,]+") do orden[#orden+1] = accion end
  if orden[seleccionado] then table.insert(orden, 1, table.remove(orden, seleccionado)) end
  for _, accion in ipairs(orden) do
    local q = tonumber(accion:sub(2))
    if q and not GL.MisionCompletada(q) then
      local activa = GL.MisionEnDiario(q)
      local m
      if activa then
        if not GL.ObjetivosListos(q) then m = buscar("C" .. q) end
        m = m or buscar("T" .. q)
      elseif accion:sub(1,1) == "A" then
        m = buscar(accion)
      end
      -- Al saltar de continente, respetar el lugar de desembarco. Para
      -- misiones activas se admite también una sección próxima a la actual.
      if m and (m.sec == db.seccion or (activa and m.destino.m == GL.MapaUnidadR14())) then
        local vista = GL.PasoDisponible(r.secciones[m.sec].pasos[m.paso])
        for pos, d in ipairs(vista.wp or {}) do
          if d == m.destino and not GL.DestinoHecho(d) then
            db.seccion, db.paso, db.destino = m.sec, m.paso, pos
            return
          end
        end
      end
    end
  end
end
-- L30: índice estático para futuras migraciones. Sin lecturas del cliente,
-- sin cambios en SavedVariables y sin uso en la proyección caliente.
-- Construir sobre la ruta recién cargada, antes de traducirla o editarla.
do
  local function entero(n) return type(n)=='number' and n==n and n>0 and n<math.huge and n%1==0 end
  local function cadena(s) return type(s)=='string' and #s>0 and #s<=16384 end
  local function clave(s) return type(s)=='string' and s:match('^[1-9]%d*:[1-9]%d*$')~=nil end
  -- Codificación de longitud prefijada: no hay colisiones por delimitadores,
  -- ni por confundir cadenas y números. No usar hashes truncados.
  -- Alpha 20 (A191-024): memoria de codificaciones de números y cadenas solo
  -- durante una llamada a CrearIndicePasosL30; el resultado es idéntico byte a byte.
  local memo
  local function orden(a,b)if type(a)==type(b) then return a<b end;return type(a)<type(b) end
  local function cod(v,prof)
    prof=prof or 0;if prof>8 then return nil end
    local t=type(v)
    if t=='nil' then return 'N' end
    if t=='boolean' then return v and 'B1' or 'B0' end
    if t=='number' then
      if v~=v or math.abs(v)==math.huge then return nil end
      local m=memo and memo[v];if m then return m end
      local s=v==0 and '0' or string.format('%.17g',v);s='D'..#s..':'..s
      if memo then memo[v]=s end;return s
    end
    if t=='string' then
      if #v>16384 then return nil end
      local m=memo and memo[v];if m then return m end
      local s='S'..#v..':'..v;if memo then memo[v]=s end;return s
    end
    if t~='table' then return nil end
    local ks={};for k in pairs(v)do if type(k)~='string' and not entero(k) then return nil end;ks[#ks+1]=k;if #ks>256 then return nil end end
    table.sort(ks,orden)
    local out={'T',tostring(#ks),':'}
    for _,k in ipairs(ks)do local a,b=cod(k,prof+1),cod(v[k],prof+1);if not a or not b then return nil end;out[#out+1]=a;out[#out+1]=b end
    return table.concat(out)
  end
  local camposP={wp=true,t=true,nivel=true,meta=true,comprobar=true,aplazado=true,extra=true,resumenDestinos=true,viaje=true,grupoTirionR41=true}
  local camposW={q=true,a=true,m=true,x=true,y=true,n=true,z=true,npc=true,alternativa=true,raza=true,objetivoItemR22=true,objetivoCantidadR23=true,objetivoNombreR23ES=true,objetivoNombreR23EN=true}
  local function coord(n) return type(n)=='number' and n==n and n>=0 and n<=100 end
  local function lista(t)
    if type(t)~='table' then return false end
    local n=0;for k in pairs(t)do if not entero(k) or k>#t then return false end;n=n+1 end
    return n==#t
  end
  local function firma(p,raza)
    if type(p)~='table' or type(p.wp)~='table' then return nil,'paso' end
    for k in pairs(p)do if not camposP[k] then return nil,'campo-paso' end end
    if p.meta~=nil and not entero(p.meta) then return nil,'meta' end
    local wps,misiones,otros={},0,0
    if not lista(p.wp) then return nil,'lista' end
    for _,w in ipairs(p.wp)do
      if type(w)~='table' then return nil,'destino' end
      if not w.raza or w.raza==raza then
        for k in pairs(w)do if not camposW[k] then return nil,'campo-destino' end end
        if not entero(w.m) or not coord(w.x) or not coord(w.y) then return nil,'coordenadas' end
        local d={m=w.m,x=w.x,y=w.y,npc=w.npc,alternativa=w.alternativa,raza=w.raza,objetivoItemR22=w.objetivoItemR22,objetivoCantidadR23=w.objetivoCantidadR23,objetivoNombreR23ES=w.objetivoNombreR23ES}
        if w.q~=nil or w.a~=nil then
          if not entero(w.q) or (w.a~='A' and w.a~='C' and w.a~='T') then return nil,'mision' end
          d.q,d.a=w.q,w.a;misiones=misiones+1
        else
          otros=otros+1
          -- Los nombres de apoyo XP se generan en ES/EN. El nivel y el
          -- punto estático identifican el apoyo, no el nombre traducido.
          if not p.meta then d.n=w.n;d.z=w.z end
        end
        wps[#wps+1]=d
      end
    end
    if #wps==0 and not p.meta and not cadena(p.t) then return nil,'sin-identidad' end
    local tipo=p.meta and 'nivel' or misiones>0 and otros==0 and 'mision' or 'literal'
    -- Un cambio de nivel sugerido, opcionalidad o redacción de una misión no
    -- reasigna su identidad; los destinos y objetivos exactos sí son obligatorios.
    -- Los pasos no ligados a una misión exigen texto literal, salvo las metas XP.
    local valor={tipo=tipo,wp=wps,meta=p.meta,comprobar=p.comprobar,viaje=p.viaje,grupoTirionR41=p.grupoTirionR41}
    if tipo=='literal' then valor.t=p.t;valor.nivel=p.nivel end
    local id=cod(valor);if not id then return nil,'estructura' end
    return id,tipo
  end
  local function scope(r,raza)
    if type(r)~='table' or r.propia or r.traducida or (r.adaptada and r.adaptada~=raza) or not cadena(raza) or not cadena(r.inicio) or not cadena(r.id) then return nil end
    if (r.id~='alianza' or r.faccion~='Alliance') and (r.id~='horda' or r.faccion~='Horde') then return nil end
    local permitido=false;for _,v in ipairs(razas[r.faccion])do if v==raza then permitido=true end end
    if not permitido or origen[raza]~=r.inicio then return nil end
    return cod({r.id,r.faccion,r.inicio,raza})
  end
  -- Formato versionado, serializable. No se guarda ni modifica la ruta.
  function GL.CrearIndicePasosL30(r,raza)
    local contexto=scope(r,raza)
    if not contexto or not lista(r.secciones) or #r.secciones==0 then return nil,'contexto' end
    local m={version=1,contexto=contexto,pasos={},sinIdentidad={},tipos={}}
    memo={}
    for s,sec in ipairs(r.secciones)do
      if type(sec)~='table' or not lista(sec.pasos) or #sec.pasos==0 then memo=nil;return nil,'seccion' end
      for i,p in ipairs(sec.pasos)do
        local k=s..':'..i;local id,t=firma(p,raza)
        if id then m.pasos[k]=id;m.tipos[k]=t else m.sinIdentidad[k]=t end
      end
    end
    memo=nil
    return m
  end
  local function validar(m)
    if type(m)~='table' or m.version~=1 or not cadena(m.contexto) or type(m.pasos)~='table' or type(m.sinIdentidad)~='table' then return nil end
    local inverso={};local n=0
    for k,id in pairs(m.pasos)do
      if not clave(k) or not cadena(id) or m.sinIdentidad[k]~=nil then return nil end
      n=n+1;if n>10000 then return nil end
      if inverso[id]~=nil then inverso[id]=false else inverso[id]=k end
    end
    for k,v in pairs(m.sinIdentidad)do if not clave(k) or not cadena(v) then return nil end;n=n+1;if n>10000 then return nil end end
    if n==0 then return nil end
    return inverso
  end
  -- Solo equivalencias unívocas en ambos extremos. Nunca inferir por posición.
  -- La procedencia de los manifiestos debe ser acreditada externamente.
  function GL.PlanIndicesPasosL30(antes,despues)
    local a,b=validar(antes),validar(despues)
    if not a or not b or antes.contexto~=despues.contexto then return nil,'contexto-o-formato' end
    local out={mapa={},pendientes={},nuevos={}}
    for k,id in pairs(antes.pasos)do
      if a[id]==false or b[id]==false then out.pendientes[k]='ambiguo'
      elseif not b[id] then out.pendientes[k]='sin-equivalencia'
      else out.mapa[k]=b[id] end
    end
    for k in pairs(antes.sinIdentidad)do out.pendientes[k]='sin-identidad' end
    for k,id in pairs(despues.pasos)do
      if a[id]==false or b[id]==false then out.nuevos[k]='ambiguo'
      elseif not a[id] then out.nuevos[k]='nuevo' end
    end
    for k in pairs(despues.sinIdentidad)do out.nuevos[k]='sin-identidad' end
    return out
  end
end
-- L32: representación compacta, reversible y versionada del índice L30.
-- La tabla de tokens de la versión 2 es fija. No sustituir ni reordenar tokens.
-- No se redondean coordenadas, no se usan hashes como identidades.
do
  local tokens='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
  local dic={
    'T2:S4:tipoS6:misionS2:wpT','T3:S4:tipoS6:misionS2:wpT',
    'S1:aS1:AS1:mD4:','S1:aS1:CS1:mD4:','S1:aS1:TS1:mD4:',
    'S1:qD','S1:xD','S1:yD','D1:1T5:','D1:2T5:','D1:3T5:','D1:4T5:',
    '9999999999','0000000000','999999','000000',
    'S4:tipoS7:literal','S4:tipoS5:nivel','S2:wpT','S5:nivelD','S4:metaD',
    'S1:mD4:','S1:aS1:','S1:nS','S1:zS','S1:tS','S3:npcD','S4:razaS',
    'S11:alternativa','S14:objetivoItemR22','S19:objetivoCantidadR23',
    'S19:objetivoNombreR23ES','S9:comprobar','S5:viaje','S15:grupoTirionR41',
  }
  local inverso={};for i,v in ipairs(dic)do inverso[tokens:sub(i,i)]=v end
  local function literal(s) return (s:gsub('([^%w])','%%%1')) end
  local patrones={};for i,v in ipairs(dic)do patrones[i]=literal(v) end
  -- Alpha 20 (A191-024): misma cadena de sustituciones y en el mismo orden; solo se
  -- omite gsub cuando el literal no aparece (gsub sin coincidencias devuelve la misma cadena).
  local sustituto={};for i=1,#dic do sustituto[i]='~'..tokens:sub(i,i) end
  local find=string.find
  local function comprimir(s)
    if find(s,'~',1,true) then s=s:gsub('~','~~') end
    for i,pat in ipairs(patrones)do if find(s,dic[i],1,true) then s=s:gsub(pat,sustituto[i]) end end
    return s
  end
  local function descomprimir(s)
    if type(s)~='string' or #s>32768 then return nil end
    local out,i,n={},1,0
    while i<=#s do
      local j=s:find('~',i,true) or (#s+1);local v=s:sub(i,j-1)
      n=n+#v;out[#out+1]=v
      if j<=#s then
        local k=s:sub(j+1,j+1);local x=k=='~' and '~' or inverso[k]
        if not x then return nil end;n=n+#x;out[#out+1]=x;i=j+2
      else i=j end
      if n>16384 then return nil end
    end
    return table.concat(out)
  end
  local function lista(t,max)
    if type(t)~='table' or getmetatable(t)~=nil or #t==0 or #t>max then return nil end
    local n=0;for k in pairs(t)do if type(k)~='number' or k%1~=0 or k<1 or k>#t then return nil end;n=n+1 end
    if n~=#t then return nil end;return n
  end
  local tipos={mision='m',literal='l',nivel='n'};local nombres={m='mision',l='literal',n='nivel'}
  -- L33: validar también el formato L31 sin comprimir ni modificar la entrada.
  local function tabla(t) return type(t)=='table' and getmetatable(t)==nil end
  local function validarV1(idx)
    if not tabla(idx) or idx.version~=1 or type(idx.contexto)~='string' or #idx.contexto==0 or #idx.contexto>16384
      or not tabla(idx.pasos) or not tabla(idx.tipos) or not tabla(idx.sinIdentidad) or next(idx.sinIdentidad) then return nil end
    for k in pairs(idx)do if k~='version' and k~='contexto' and k~='pasos' and k~='tipos' and k~='sinIdentidad' then return nil end end
    local secciones,n,bytes={},0,0
    for k,id in pairs(idx.pasos)do
      local a,b;if type(k)=='string' then a,b=k:match('^([1-9]%d*):([1-9]%d*)$') end;a,b=tonumber(a),tonumber(b)
      if not a or not b or a>10000 or b>10000 or not tipos[idx.tipos[k]] or type(id)~='string' or #id==0 or #id>16384 then return nil end
      n=n+1;bytes=bytes+#id;if n>10000 or bytes>8000000 then return nil end
      local sec=secciones[a] or {};secciones[a]=sec;sec[b]=true
    end
    for k in pairs(idx.tipos)do if idx.pasos[k]==nil then return nil end end
    if not lista(secciones,10000) then return nil end
    for _,sec in ipairs(secciones)do if not lista(sec,10000) then return nil end end
    return idx
  end
  -- Solo manifiestos íntegros, densos y sin identidades ausentes.
  function GL.EmpaquetarIndicePasosL32(idx)
    if not validarV1(idx) then return nil end
    local out={version=2,contexto=idx.contexto,secciones={}};local count=0
    for k,id in pairs(idx.pasos)do
      local a,b;if type(k)=='string' then a,b=k:match('^([1-9]%d*):([1-9]%d*)$') end;a,b=tonumber(a),tonumber(b)
      local t=tipos[idx.tipos[k]]
      if not a or not b or a>10000 or b>10000 or not t or type(id)~='string' or #id==0 or #id>16384 then return nil end
      count=count+1;if count>10000 then return nil end
      local sec=out.secciones[a] or {};out.secciones[a]=sec;sec[b]=t..comprimir(id)
    end
    for k in pairs(idx.tipos)do if idx.pasos[k]==nil then return nil end end
    if not lista(out.secciones,10000) then return nil end
    for _,sec in ipairs(out.secciones)do if not lista(sec,10000) then return nil end end
    return out
  end
  function GL.DesempaquetarIndicePasosL32(idx)
    if type(idx)~='table' or getmetatable(idx)~=nil then return nil end
    -- L33: ambas versiones tienen las mismas exigencias de integridad.
    if idx.version==1 then return validarV1(idx) end
    if idx.version~=2 or type(idx.contexto)~='string' or #idx.contexto==0 or #idx.contexto>16384 or not lista(idx.secciones,10000) then return nil end
    for k in pairs(idx)do if k~='version' and k~='contexto' and k~='secciones' then return nil end end
    local out={version=1,contexto=idx.contexto,pasos={},tipos={},sinIdentidad={}};local count,bytes=0,0
    for a,sec in ipairs(idx.secciones)do
      if not lista(sec,10000) then return nil end
      for b,s in ipairs(sec)do
        if type(s)~='string' or not nombres[s:sub(1,1)] or #s<2 or #s>32769 then return nil end
        local id=descomprimir(s:sub(2));if not id or #id==0 then return nil end
        count=count+1;bytes=bytes+#id;if count>10000 or bytes>8000000 then return nil end
        local k=a..':'..b;out.pasos[k]=id;out.tipos[k]=nombres[s:sub(1,1)]
      end
    end
    return out
  end
  -- L33: comparar la estructura actual sin construir un plan de migración.
  -- Las firmas duplicadas siguen bloqueadas aunque coincidan por posición.
  function GL.IndiceVigenteL33(guardado,actual)
    local a,b=GL.DesempaquetarIndicePasosL32(guardado),validarV1(actual)
    if not a or not b or a.contexto~=b.contexto then return false,'contexto-o-formato' end
    local vistos={}
    for k,id in pairs(b.pasos)do
      if vistos[id] then return false,'estructura-distinta' end;vistos[id]=true
      if a.pasos[k]~=id or a.tipos[k]~=b.tipos[k] then return false,'estructura-u-orden-distinto' end
    end
    for k in pairs(a.pasos)do if b.pasos[k]==nil then return false,'estructura-distinta' end end
    return true
  end
  function GL.PlanIndicesGuardadoL33(guardado,actual)
    local a,b=GL.DesempaquetarIndicePasosL32(guardado),validarV1(actual)
    if not a or not b then return nil,'contexto-o-formato' end
    local plan,err=GL.PlanIndicesPasosL30(a,b);if not plan then return nil,err end
    for k,v in pairs(plan.mapa)do if a.tipos[k]~=b.tipos[v] then return nil,'tipo-distinto' end end
    return plan
  end

end

-- L31: acreditar solo perfiles nuevos; identificar cambios de estructura antes
-- de consumir índices. La migración se prepara fuera del flujo de arranque.
do
  local function guidValido(g) return type(g)=='string' and g:match('^Player%-%w+%-%w+$')~=nil end
  local function esVacio(t) return t==nil or (type(t)=='table' and next(t)==nil) end
  local function entero(n) return type(n)=='number' and n>=1 and n<=100000 and n%1==0 end
  local function clave(s,p) if entero(s) and entero(p) then return s..':'..p end end
  local function separar(k) local s,p=k:match('^(%d+):(%d+)$');return tonumber(s),tonumber(p) end
  local function marca(db)
    if type(db)=='table' then return db.identidadesPasosL31 end
  end
  local function activa(m) return type(m)=='table' and m.version==1 and m.estado=='acreditado' end
  local function contexto(m,r,g)
    return activa(m) and guidValido(g) and m.guid==g and type(r)=='table' and not r.propia and m.ruta==r.id
  end
  -- Una invalidación no cambia la tabla previa (importación reversible), ni
  -- convierte datos importados o archivados en datos acreditados.
  function GL.InvalidarIdentidadesGuardadoL31(db,motivo)
    local m=marca(db)
    if activa(m) then
      db.identidadesPasosL31={version=1,estado='no-acreditado',motivo=motivo,anterior=m}
    end
  end
  function GL.ComprobarIdentidadesGuardadoL31(db,r,raza,guid,nuevo)
    local m=marca(db)
    if m==nil and not nuevo then return 'legado' end
    if type(m)=='table' and m.version==1 and m.estado=='no-acreditado' then return 'no-acreditado' end
    if m==nil and nuevo then
      if not guidValido(guid) then return 'sin-identidad' end
      local idx=GL.CrearIndicePasosL30(r,raza)
      if not idx then return 'sin-identidad' end
      local p=GL.PlanIndicesPasosL30(idx,idx)
      if not p or next(p.pendientes) or next(p.nuevos) then return 'sin-identidad' end
      local compacto=GL.EmpaquetarIndicePasosL32(idx);if not compacto then return 'sin-identidad' end
      return 'nuevo',{version=1,estado='acreditado',guid=guid,ruta=r.id,indice=compacto}
    end
    if not contexto(m,r,guid) then return 'bloqueado','contexto-o-formato' end
    if db.ruta~=r.id then return 'bloqueado','ruta-guardada' end
    local idx=GL.CrearIndicePasosL30(r,raza)
    local vigente,err=GL.IndiceVigenteL33(m.indice,idx)
    if not vigente then return 'bloqueado',err end
    return 'vigente'
  end
  -- El arranque entrega una propuesta de sello; solo la consolida al terminar
  -- correctamente y si la ruta activa sigue siendo la prevista.
  function GL.ConfirmarIdentidadesNuevasL31(db,r,m,guid)
    local indice=type(m)=="table" and GL.DesempaquetarIndicePasosL32(m.indice)
    if type(db)~='table' or marca(db)~=nil or not contexto(m,r,guid) or db.ruta~=r.id
      or type(indice)~="table" or type(indice.pasos)~="table"
      or not clave(db.seccion,db.paso) or not indice.pasos[clave(db.seccion,db.paso)]
      or not esVacio(db.progresoR09) or db.posNormal~=nil or db.traspasoPendienteR6~=nil then return false end
    db.identidadesPasosL31=m;return true
  end
  -- Copia literal independiente: no conserva funciones, referencias cíclicas,
  -- metatablas ni números no finitos. Rechaza antes de preparar ningún cambio.
  local function copiar(v,prof,vis,n)
    n[1]=n[1]+1;if n[1]>300000 or prof>48 then return nil,false end
    local t=type(v)
    if t=='nil' or t=='string' or t=='boolean' or (t=='number' and v==v and math.abs(v)<math.huge) then return v,true end
    if t~='table' or vis[v] or getmetatable(v)~=nil then return nil,false end
    vis[v]=true;local out={}
    for k,x in pairs(v)do
      if type(k)~='string' and (type(k)~='number' or k~=k or math.abs(k)==math.huge) then return nil,false end
      local y,ok=copiar(x,prof+1,vis,n);if not ok then return nil,false end;out[k]=y
    end
    vis[v]=nil;return out,true
  end
  local function copia(v) return copiar(v,0,{}, {0}) end
  -- Solo preparar copias de laboratorio, nunca escribir en SavedVariables.
  -- Las estadísticas de cuenta compartidas y los resúmenes activos se
  -- excluyen deliberadamente hasta disponer de su propia procedencia.
  function GL.PrepararMigracionIdentidadesL31(db,cuenta,r,raza,guid,confirmacion)
    if confirmacion~='procedencia-verificada' then return nil,'procedencia' end
    local m=marca(db)
    if not contexto(m,r,guid) or db.ruta~=r.id or (db.rutaElegida and db.rutaElegida~=r.id) then return nil,'contexto' end
    for _,k in ipairs({'progresoR09','posNormal','traspasoPendienteR6','resumenActual','resumenes','gSec','gSecAnt','recuperacionR51'})do
      if not esVacio(db[k]) then return nil,'pendiente:'..k end
    end
    if cuenta~=nil and type(cuenta)~='table' then return nil,'cuenta' end
    local id=r.claveTiempos
    if type(id)~='string' or id~=r.id..'_'..r.inicio then return nil,'tiempos-contexto' end
    local c=cuenta and cuenta.pasos9
    if c~=nil and (type(c)~='table' or not esVacio(c[id])) then return nil,'tiempos-cuenta' end
    local idx=GL.CrearIndicePasosL30(r,raza);local plan=idx and GL.PlanIndicesGuardadoL33(m.indice,idx)
    if not plan then return nil,'estructura' end
    local k=clave(db.seccion,db.paso);local destino=k and plan.mapa[k]
    if not destino then return nil,'paso-sin-equivalencia' end
    -- No avanzar implícitamente sobre un paso nuevo ni convertir un paso
    -- posterior en uno anterior: el conjunto de pasos previos debe coincidir.
    local function previo(x,limite)
      local a,b=separar(x);local c,d=separar(limite)
      return a<c or (a==c and b<d)
    end
    for anterior,nuevo in pairs(plan.mapa)do
      if previo(anterior,k)~=previo(nuevo,destino) then return nil,'frontera-progreso' end
    end
    for anterior in pairs(plan.pendientes)do if previo(anterior,k) then return nil,'paso-previo-sin-equivalencia' end end
    for nuevo in pairs(plan.nuevos)do if previo(nuevo,destino) then return nil,'paso-nuevo-anterior' end end
    local original,ok=copia(db);if not ok then return nil,'copia-original' end
    local out,ok2=copia(db);if not ok2 then return nil,'copia' end
    local ss,pp=separar(destino)
    local function remap(tab,esTiempo)
      if type(tab)~='table' then return nil end
      local t={};for anterior,v in pairs(tab)do
        local n=plan.mapa[anterior]
        if not n or t[n]~=nil or (esTiempo and (type(v)~='number' or v~=v or v<=0 or v>3600)) or (not esTiempo and type(v)~='string') then return nil end
        t[n]=v
      end;return t
    end
    if db.notas~=nil then out.notas=remap(db.notas,false);if not out.notas then return nil,'notas' end end
    if db.tiempos9~=nil then
      if type(db.tiempos9)~='table' then return nil,'tiempos' end
      for otro,t in pairs(db.tiempos9)do if otro~=id and not esVacio(t) then return nil,'tiempos-otra-ruta' end end
      if db.tiempos9[id]~=nil then out.tiempos9[id]=remap(db.tiempos9[id],true);if not out.tiempos9[id] then return nil,'tiempos' end end
    end
    if db.bloqueoPasoR09~=nil and db.bloqueoPasoR09~=false then
      if db.bloqueoPasoR09~=k then return nil,'bloqueo' end;out.bloqueoPasoR09=destino
    end
    -- Incluso con paso inequívoco, un índice dinámico no acredita un destino.
    -- R36 conserva identidad, y solo el motor de proyección resuelve el índice.
    local a=out.destinoR36
    if type(a)~='table' or not entero(db.destino) or db.destino>100 or a.i~=db.destino or a.ruta~=r.id or a.inicio~=r.inicio
      or a.s~=db.seccion or a.p~=db.paso or not entero(a.q) or (a.a~='A' and a.a~='C' and a.a~='T') then return nil,'destino-no-acreditado' end
    local matches=0
    for _,w in ipairs(r.secciones[ss].pasos[pp].wp or {})do
      if (not w.raza or w.raza==raza) and w.q==a.q and w.a==a.a and w.m==a.m and w.x==a.x and w.y==a.y
        and w.objetivoItemR22==a.objetivoItemR22 and w.objetivoNombreR23ES==a.objetivoNombreR23ES then matches=matches+1 end
    end
    if matches~=1 then return nil,'destino-sin-equivalencia' end
    out.seccion,out.paso=ss,pp;a.s,a.p=ss,pp
    local compacto=GL.EmpaquetarIndicePasosL32(idx);if not compacto then return nil,'formato-compacto' end
    out.identidadesPasosL31={version=1,estado='acreditado',guid=guid,ruta=r.id,indice=compacto}
    -- No transferir el progreso a pasos nuevos ni dar crédito por posición.
    return {original=original,candidato=out,plan=plan}
  end
  -- L32: alternativa explícita de laboratorio cuando la procedencia de los
  -- agregados/archivos no es demostrable. Aislar, no atribuir ni borrar del
  -- original. Nunca llamar desde inicio, cambio de ruta o importación.
  function GL.PrepararMigracionAisladaL32(db,cuenta,r,raza,guid,confirmacion)
    if confirmacion~='procedencia-verificada-y-aislar' then return nil,'procedencia-y-aislamiento' end
    if type(db)~='table' or type(cuenta)~='table' or not contexto(marca(db),r,guid) then return nil,'contexto' end
    local id=r.claveTiempos
    if type(id)~='string' or id~=r.id..'_'..r.inicio then return nil,'tiempos-contexto' end
    -- Se bloquean los estados operativos: no deben desaparecer por aislar estadísticas.
    for _,k in ipairs({'posNormal','traspasoPendienteR6','recuperacionR51'})do
      if not esVacio(db[k]) then return nil,'pendiente:'..k end
    end
    local original,ok=copia(db);if not ok then return nil,'copia-original' end
    local originalCuenta,okc=copia(cuenta);if not okc then return nil,'copia-cuenta' end
    local d,okd=copia(db);local c,ok2=copia(cuenta)
    if not okd or not ok2 then return nil,'copia' end
    local archivo={version=1,ruta=id,guid=guid,motivo='procedencia-de-agregados-no-acreditada',personaje={},cuenta={}}
    -- Copia exacta de cada campo completo, sin inferir nuevos índices.
    for _,k in ipairs({'progresoR09','resumenActual','resumenes','gSec','gSecAnt'})do
      if not esVacio(d[k]) then
        if type(d[k])~='table' then return nil,'formato:'..k end
        archivo.personaje[k]=d[k];d[k]=nil
      end
    end
    if c.pasos9~=nil then
      if type(c.pasos9)~='table' then return nil,'formato:pasos9' end
      if c.pasos9[id]~=nil and not esVacio(c.pasos9[id]) then
        if type(c.pasos9[id])~='table' then return nil,'formato:pasos9-ruta' end
        archivo.cuenta.pasos9={[id]=c.pasos9[id]};c.pasos9[id]=nil
      end
    end
    -- Conserva íntegros los tiempos de otras rutas; L31 seguirá rechazando
    -- tiempos personales de otra ruta, destinos ambiguos y fronteras nuevas.
    local m,err=GL.PrepararMigracionIdentidadesL31(d,c,r,raza,guid,'procedencia-verificada')
    if not m then return nil,err end
    return {original=original,originalCuenta=originalCuenta,candidato=m.candidato,
      candidatoCuenta=c,archivo=archivo,plan=m.plan,requiereRevision=true}
  end
  -- Alpha 20.1: traslado de un sello acreditado cuando una revisión de rutas solo
  -- INSERTA pasos (p. ej. L45). El protector sigue bloqueando cualquier otro cambio:
  -- pasos retirados, ambiguos o reordenados, pasos obligatorios nuevos por detrás
  -- del jugador, estados operativos pendientes o datos con formato inesperado.
  -- Solo se reescriben claves de posición «sección:paso»; nunca se da por hecha una
  -- misión ni se transfiere progreso a un paso nuevo. Se prepara sobre una copia y se
  -- aplica de una vez; el original queda en el respaldo previo a la migración.
  local DESTRUCTURA={['estructura-distinta']=true,['estructura-u-orden-distinto']=true}
  -- Solo posiciones activas. Los informes ya cerrados son instantáneas históricas.
  local function prepararPosiciones(db,r,plan,destino,legado)
    local out,ok=copia(db);if not ok then return nil,'copia' end
    local function remapClave(x) if type(x)~='string' or not x:match('^%d+:%d+$') then return x,true end
      local n=plan.mapa[x];if not n then return nil,false end;return n,true end
    local function remapTabla(t)
      if t==nil then return nil,true end
      if type(t)~='table' then return nil,false end
      local o={}
      for x,v in pairs(t)do local n,bien=remapClave(x);if not bien or o[n]~=nil then return nil,false end;o[n]=v end
      return o,true
    end
    local ss,pp=separar(destino)
    out.seccion,out.paso=ss,pp
    local paso=r.secciones[ss].pasos[pp]
    if not legado and db.destino~=nil and (not entero(db.destino) or not (paso.wp and paso.wp[db.destino])) then return nil,'destino' end
    if db.tiempos9~=nil and type(db.tiempos9)~="table" then return nil,"tiempos" end
    local bien
    out.notas,bien=remapTabla(out.notas);if not bien then return nil,'notas' end
    if db.bloqueoPasoR09~=nil and db.bloqueoPasoR09~=false then
      out.bloqueoPasoR09,bien=remapClave(db.bloqueoPasoR09);if not bien then return nil,'bloqueo' end
    end
    local id=r.claveTiempos or r.id
    if type(db.tiempos9)=='table' and db.tiempos9[id]~=nil then
      out.tiempos9[id],bien=remapTabla(out.tiempos9[id]);if not bien then return nil,'tiempos' end
    end
    local function remapPos(t,ks,kp,campoRuta)
      if t==nil then return true end
      if type(t)~='table' then return false end
      if t.inicio and t.inicio~=r.inicio then return false end
      if campoRuta and t[campoRuta]~=r.id then return true end
      local x=clave(t[ks],t[kp]);if not x then return false end
      local n=plan.mapa[x];if not n then return false end
      t[ks],t[kp]=separar(n);return true
    end
    if not remapPos(out.destinoR36,'s','p','ruta') then return nil,'destino-r36' end
    -- El itinerario se vuelve a calcular; solo se trasladan los pasos base que se dejaron para luego.
    if type(out.itinerario)=='table' then
      local it=out.itinerario
      it.extra,it.vuelve,it.grupo,it.lejos,it.recien=nil,nil,nil,nil,nil
      it.omitidos=remapTabla(type(it.omitidos)=='table' and it.omitidos or {}) or {}
    end
    if not remapPos(out.recuperacionR51,'s','p','ruta') then return nil,'recuperacion' end
    if not remapPos(out.posNormal,'seccion','paso','ruta') then return nil,'posicion-normal' end
    local resumen=out.resumenActual
    if type(resumen)=="table" and resumen.paso~=nil and not remapPos(resumen,"s","paso") then
      return nil,"resumen-actual"
    end
    return out
  end
  local function aplicarPosiciones(db,out)
    for _,c in ipairs({"seccion","paso","notas","bloqueoPasoR09","destinoR36","recuperacionR51","itinerario",
                       "posNormal","resumenActual","tiempos9","identidadesPasosL31","migracionesL31"}) do
      db[c]=out[c]
    end
  end
  -- 4d745ee ya usaba rutas generales, sin sello L31. Invertir exclusivamente
  -- las inserciones y movimientos comprobados entre ese corte y la revisión 3.
  -- No deducir el origen de otros guardados ni fabricar un sello para ellos.
  local bases1001={alianza={Elwynn=8,DunMorogh=7,Teldrassil=9,Zephras=9},
                   horda={Durotar=17,Tirisfal=18,Mulgore=18,Zephras=18}}
  function GL.MigrarGeneral1001(db,r)
    if db.version~="10.0.1" or db.revisionRutasR6~=2 or GL.REVISION_RUTAS_GUARDADOS~=3
      or db.identidadesPasosL31~=nil or db.ruta~=r.id or r.propia or db.traspasoPendienteR6~=nil
      or (type(db.progresoR09)=="table" and db.progresoR09[r.id]~=nil) then return nil,"contexto" end
    local s=bases1001[r.id] and bases1001[r.id][r.inicio]
    if not s then return nil,"inicio" end
    local listas={}
    for i,sec in ipairs(r.secciones) do
      listas[i]={}
      for j in ipairs(sec.pasos) do listas[i][j]=clave(i,j) end
    end
    local function mover(sec,pos,q,accion,a,p)
      local paso=r.secciones[sec] and r.secciones[sec].pasos[pos]
      local w=paso and paso.wp and paso.wp[1]
      if not w or w.q~=q or w.a~=accion or listas[sec][pos]~=clave(sec,pos) then return false end
      local k=table.remove(listas[sec],pos)
      if a then table.insert(listas[a],p,k) end
      return true
    end
    if r.id=="alianza" then
      if not (mover(s,4,473,"A") and mover(s,2,455,"A") and mover(s,1,468,"A")
        and mover(s+6,57,2865,"A",s+6,54) and mover(s+8,111,5142,"A",s+9,16)
        and mover(s+8,81,4324,"T") and mover(s+8,26,3785,"A",s+8,28)
        and mover(s+8,2,4324,"A")) then return nil,"referencia" end
    elseif not mover(s,16,2865,"A",s,14) then return nil,"referencia" end
    local plan={mapa={}}
    for i,lista in ipairs(listas) do
      for j,k in ipairs(lista) do plan.mapa[clave(i,j)]=k end
    end
    local destino=plan.mapa[clave(db.seccion,db.paso)]
    if not destino then return nil,"posicion" end
    local out,err=prepararPosiciones(db,r,plan,destino,true)
    if not out then return nil,err end
    aplicarPosiciones(db,out)
    db.revisionRutasR6=GL.REVISION_RUTAS_GUARDADOS
    return true
  end

  function GL.MigrarSelloInsercionL31(db,r,raza,guid,detalle)
    if not DESTRUCTURA[detalle] then return nil,'no-estructural' end
    local m=marca(db)
    if not contexto(m,r,guid) or db.ruta~=r.id then return nil,'contexto' end
    if db.traspasoPendienteR6~=nil then return nil,'pendiente:traspasoPendienteR6' end
    if type(db.progresoR09)=='table' and db.progresoR09[r.id]~=nil then return nil,'archivo-misma-ruta' end
    local idx=GL.CrearIndicePasosL30(r,raza);if not idx then return nil,'indice' end
    local plan=GL.PlanIndicesGuardadoL33(m.indice,idx);if not plan then return nil,'estructura' end
    if next(plan.pendientes) then return nil,'paso-sin-equivalencia' end
    for _,v in pairs(plan.nuevos)do if v~='nuevo' then return nil,'paso-nuevo-'..tostring(v) end end
    -- Solo inserciones: el orden relativo de todos los pasos anteriores se conserva.
    local function menor(x,y) local a,b=separar(x);local c,d=separar(y);return a<c or (a==c and b<d) end
    local viejos={};for k in pairs(plan.mapa)do viejos[#viejos+1]=k end
    table.sort(viejos,menor)
    for i=2,#viejos do if not menor(plan.mapa[viejos[i-1]],plan.mapa[viejos[i]]) then return nil,'orden-distinto' end end
    -- Las secciones no cambian (gSec y los resúmenes se guardan por sección).
    for k in pairs(plan.mapa)do if separar(k)~=separar(plan.mapa[k]) then return nil,'cambio-de-seccion' end end
    local k=clave(db.seccion,db.paso);local destino=k and plan.mapa[k]
    if not destino then return nil,'paso-sin-equivalencia' end
    -- Un paso nuevo por detrás del jugador solo se admite si es opcional (extra).
    local nuevosAtras=0
    for nk in pairs(plan.nuevos)do
      if menor(nk,destino) then
        local a,b=separar(nk);local p=r.secciones[a] and r.secciones[a].pasos[b]
        if not (p and p.extra==true) then return nil,'paso-obligatorio-nuevo-anterior' end
        nuevosAtras=nuevosAtras+1
      end
    end
    if not next(plan.nuevos) then return nil,"sin-inserciones" end
    local out,err=prepararPosiciones(db,r,plan,destino,false)
    if not out then return nil,err end
    local compacto=GL.EmpaquetarIndicePasosL32(idx);if not compacto then return nil,'formato-compacto' end
    out.identidadesPasosL31={version=1,estado='acreditado',guid=guid,ruta=r.id,indice=compacto}
    local nuevos=0;for _ in pairs(plan.nuevos)do nuevos=nuevos+1 end
    local reg={desde=k,hasta=destino,pasosNuevos=nuevos,nuevosAtras=nuevosAtras,revision=GL.REVISION_RUTAS_GUARDADOS}
    if out.migracionesL31~=nil and type(out.migracionesL31)~='table' then return nil,'registro' end
    out.migracionesL31=out.migracionesL31 or {}
    if #out.migracionesL31>=10 then table.remove(out.migracionesL31,1) end
    out.migracionesL31[#out.migracionesL31+1]=reg
    -- Aplicar de una vez: solo los campos de posición, el sello y el registro.
    aplicarPosiciones(db,out)
    return reg
  end
end
