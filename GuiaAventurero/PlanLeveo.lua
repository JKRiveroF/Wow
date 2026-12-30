-- Decisiones de la guía 1–59. Solo proyecciones en memoria, sin editar pasos ni guardados.
local _, GL = ...
local function oficial()
  local r = GL.RUTA
  if not (r and not r.propia and r.inicio and (r.id == "alianza" or r.id == "horda")) then return false end
  local n = GL.NivelJugadorR14()
  return not n or n < 60
end
GL.MisionesManualesLeveo = oficial

local function marcado(w)
  return GL.Marcado("ignorados", w) or GL.Marcado("pospuestos", w)
end
local function copiar(v)
  local nueva = {}
  for k, valor in pairs(v) do nueva[k] = valor end
  return nueva
end
local function actual()
  local db = GuiaAventureroDB
  local sec = db and GL.RUTA.secciones[db.seccion]
  return sec and sec.pasos[db.paso]
end
local function espacio()
  local n = GL.HuecosDiarioR18()
  if type(n) == "number" then return math.min(40, n) end
end

-- El desplegable de opcionales comparte presupuesto con el paso visible.
-- El único hueco restante se reserva para la ruta, incluso si no hay extras marcadas.
function GL.CupoOpcionalesLeveo()
  if not oficial() then return nil end
  local n = espacio()
  if not n or n <= 1 or GL.ProteccionUrgenteR51() then return 0 end
  local p = actual()
  local v = p and GL.PasoDisponibleNavegacionR29(p)
  if not v or v.espera then return 0 end
  local reservados = 0
  for _,w in ipairs(v.wp or {}) do
    if w.q and w.a=="A" and not GL.DestinoHecho(w) then reservados = reservados + 1 end
  end
  return math.max(0, n - math.max(1,reservados))
end

-- R55. El diario no se da por libre al entregar en el futuro. Las misiones en curso
-- y las entregas se conservan incluso con 40/40. Priorizar el paso sobre sus anexos.
local function limitar(p,v,esOficial)
  local n, pendientes, bloqueo
  for _,w in ipairs(v.wp) do
    if w.a=="A" and w.q and not (pendientes and pendientes[w.q]) then
      -- R64: solo consultar nivel/oficial si hay recogida que presupuestar.
      if esOficial==nil then esOficial=oficial() end
      if not esOficial then return v end
      local activa=GL.MisionEnDiario(w.q)
      local historial=activa or GL.HistorialRequisitoR37(w.q)
      if historial~=true and not GL.Marcado("ignorados",w) and not (w.alternativa and GL.DestinoHecho(w)) then
        if not pendientes then n,pendientes = espacio(),{} end
        pendientes[w.q] = activa==false and historial==false and 1 or -1
        if pendientes[w.q]<0 then bloqueo="datos" end
      end
    end
  end
  if not pendientes then return v end
  -- Solo un identificador consume cada plaza, aunque haya varios marcadores.
  local function reservar(lista,extra)
    for _,w in ipairs(lista) do
      if w.a=="A" and pendientes[w.q]==1 then
        if n and n>(extra and 1 or 0) then
          pendientes[w.q]=2
          n=n-1
        else
          pendientes[w.q]=-1
          bloqueo=bloqueo or (not n and "datos" or "lleno")
        end
      end
    end
  end
  reservar(p.wp or {},false)
  if v.wp~=p.wp then reservar(v.wp,true) end
  if not bloqueo then return v end
  local nueva = copiar(v)
  nueva.wp = {}
  for _,w in ipairs(v.wp) do
    if not w.q or pendientes[w.q]~=-1 then nueva.wp[#nueva.wp+1]=w end
  end
  local original = false
  for _,w in ipairs(p.wp or {}) do
    if w.q and pendientes[w.q]==-1 then original=true end
  end
  -- Si solo se descartó una compañera, recuperar el texto original.
  if not original then
    nueva.t=p.t
    return nueva
  end
  nueva.espera, nueva.limiteDiarioR55=true,bloqueo
  if bloqueo=="datos" then
    nueva.t=GL.ingles and "Check your quest log. Wait until available slots and quest status are confirmed." or
      "Revisa el diario. Espera a que se confirmen los huecos y el estado de las misiones."
  else
    nueva.t=GL.ingles and "Not enough quest log slots. Finish active quests and turn in ready ones before taking more." or
      "Faltan huecos en el diario. Completa las misiones activas y entrega las que estén listas antes de recoger más."
  end
  if p.extra then
    nueva.t=nueva.t..(GL.ingles and " You can skip this optional step." or " Puedes saltar este paso opcional.")
  end
  return nueva
end

-- R56. Parejas de extras presentes en las rutas. Solo sirven los puntos originales
-- del inicio cargado. No inferir un enemigo común a partir de dos coordenadas.
local parejas = {
  [164]={165,1431,"Alliance"}, -- misma visita a Elaine, regreso a cargo de R54
  [684]={685,1417,"Alliance"}, -- tablón y objetivos distintos en Stromgarde
  [3823]={3825,1428,"Alliance"},
  [5097]={5537,1422,"Alliance"},
  [216]={6462,1440,"Horde"},
  [7730]={7731,1444,"Horde"},
}
-- L36: el constructor oficial sustituye secciones al cargar otro inicio.
-- Indexar todas las recogidas en un recorrido; las duplicadas no son utilizables.
-- No guardar estados de misiones, marcas ni coordenadas derivadas.
local arbol, pares
local function localizar(r,id)
  if arbol~=r.secciones then
    local nuevo={}
    for _,sec in ipairs(r.secciones) do
      for _,p in ipairs(sec.pasos) do
        for _,w in ipairs(p.wp or {}) do
          if w.q and w.a=="A" then
            if nuevo[w.q]~=nil then nuevo[w.q]=false else nuevo[w.q]=p end
          end
        end
      end
    end
    arbol,pares=r.secciones,nuevo
  end
  return pares[id] or nil
end
local function valida(p,id,m,n)
  if not p or not p.extra or p.comprobar or p.viaje or p.meta or #p.wp~=n then return false end
  for i,w in ipairs(p.wp) do
    local accion=i==1 and "A" or i==n and "T" or "C"
    if w.q~=id or w.a~=accion or w.m~=m or w.alternativa or marcado(w)
      or type(w.x)~="number" or type(w.y)~="number" or not (w.x>0 and w.x<100 and w.y>0 and w.y<100) then return false end
  end
  return true
end
local function distancia(a,b)
  return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2)
end
local function agrupar(p,v)
  local a=p.extra and p.wp and p.wp[1]
  local par=a and parejas[a.q]
  if not par or not v or v.espera or v.aplazado or v.wp~=p.wp or actual()~=p then return v end
  local r,db=GL.RUTA,GuiaAventureroDB
  local q,m=par[1],par[2]
  if r.faccion~=par[3] or db.estiloRuta=="rapida" or db.paradaRutaR17==false
    or GL.MapaUnidadR14()~=m or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or GL.MisionFallidaR51(q)==true then return v end
  local mapa,x,y=GL.PosicionJugador()
  if mapa~=m or not x or not y then return v end
  local pos={x=x*100,y=y*100}
  local otra=localizar(r,q)
  local n=a.q==164 and 2 or 3
  if not valida(p,a.q,m,n) or not valida(otra,q,m,n)
    or GL.HistorialRequisitoR37(a.q)~=false or GL.HistorialRequisitoR37(q)~=false then return v end
  local activa,b=GL.MisionEnDiario(a.q),GL.MisionEnDiario(q)
  if activa==nil or b==nil then return v end
  local insertar,extra,texto
  if not b then
    -- Dejar libre al menos una plaza. El itinerario no se altera si el jugador
    -- sale sin recoger la compañera. Una marca manual siempre tiene prioridad.
    local h=espacio()
    local nivel=GL.NivelJugadorR14()
    if not h or h<(activa and 2 or 3) or not nivel
      or (db.estiloRuta~="completa" and nivel>otra.nivel+3)
      or not GL.PuedeAceptarRuta(q) or not GL.PuedeAceptarRuta(a.q) and not activa
      or distancia(a,otra.wp[1])>1 or distancia(pos,otra.wp[1])>1.5 then return v end
    insertar,extra=2,otra.wp[1]
    texto=GL.ingles and "Optional nearby pickup if offered" or "Recogida cercana opcional si está disponible"
  elseif activa and n==3 then
    local estado=GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)
    local lista=GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,a.q)
    if estado==nil or lista==nil then return v end
    local objetivo=lista and 3 or 2
    local candidata=otra.wp[estado and 3 or 2]
    -- Nunca regresar antes por una entrega ni bloquear la vuelta por otro combate.
    if lista~=estado or GL.DestinoHecho(candidata)~=false or GL.DestinoHecho(p.wp[objetivo])~=false then return v end
    local ancla=p.wp[objetivo]
    local separacion=distancia(ancla,candidata)
    if separacion>(lista and 1 or 5.5) then return v end
    local antes=distancia(pos,candidata)+separacion-distancia(pos,ancla)
    insertar,extra=antes<=1 and objetivo or objetivo+1,candidata
    texto=lista and (GL.ingles and "Both turn-ins are ready" or "Ambas entregas están listas")
      or (GL.ingles and "Check both objectives before returning" or "Comprueba los dos objetivos antes de volver")
  end
  if not extra then return v end
  local salida=copiar(v)
  salida.wp={}
  for i,w in ipairs(p.wp) do salida.wp[i]=w end
  table.insert(salida.wp,insertar,extra)
  salida.t=(v.t or "").." · "..texto.." — "..extra.n
  salida.grupoR56=q
  return salida
end

-- R60. Punto de apoyo del catálogo solo si ambos extremos coinciden con la
-- ruta cargada y el diario confirma trabajo pendiente. No cargar otro continente.
local function puntoLocal(p,v,a)
  local q=a.q
  if actual()~=p or GL.RUTA.faccion~="Alliance" or not valida(p,q,a.m,2)
    or GuiaAventureroDB.estiloRuta=="rapida" or GL.MapaUnidadR14()~=a.m
    or GL.MisionEnDiario(q)~=true or GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)~=false
    or GL.ProteccionUrgenteR51(p) or GL.MisionFallidaR51(q)==true then return v end
  local tabla=GL.WH and GL.WH.opcionalesNuevas
  local wp=tabla and tabla[q] and tabla[q].wp
  if not wp or #wp~=3 then return v end
  for i,w in ipairs(wp) do
    if w.m~=a.m or w.q and w.q~=q then return v end
    if i~=2 then
      local d=p.wp[i==1 and 1 or 2]
      if w.a~=d.a or w.x~=d.x or w.y~=d.y then return v end
    end
  end
  local c=copiar(wp[2])
  c.q=q
  if c.a~="C" or type(c.x)~="number" or type(c.y)~="number" or type(c.n)~="string"
    or not (c.x>0 and c.x<100 and c.y>0 and c.y<100) or marcado(c) then return v end
  local salida=copiar(v)
  salida.wp={a,c,p.wp[2]}
  salida.referenciaR60=true
  -- R61: instrucción específica sin atribuir precisión al punto orientativo.
  if q==10 then
    salida.t=GL.ingles and "Optional quest: [The Scrimshank Redemption]. Recover the surveying gear in the southern Tanaris hive area and return to the surveyor. Check your quest log before returning." or
      "Misión extra: [La redención de Patagolpe]. Recupera el equipo de prospección en la zona de la colmena del sur de Tanaris y vuelve con el perito. Comprueba el diario antes de regresar."
  -- R62: puntos de búsqueda corroborados documentalmente; guardas R60 intactas.
  elseif q==89 then
    salida.t=GL.ingles and "Optional quest: [The Everstill Bridge]. Collect five Iron Pikes and five Iron Rivets from gnolls in Redridge Canyons north of Lakeshire. Both materials come from the same gnoll types; check the quest log before returning to the foreman. The marker is a search area." or
      "Misión extra: [La reconstrucción del puente]. Busca cinco picas de hierro y cinco remaches entre los gnolls de los cañones de Crestagrana, al norte de Villa del Lago. Ambos materiales se consiguen de los mismos tipos de gnoll; comprueba el diario antes de volver con el supervisor. El punto indica un área de búsqueda."
  elseif q==115 then
    salida.t=GL.ingles and "Optional quest: [Shadow Magic]. Collect three Midnight Orbs from Blackrock Shadowcasters around Stonewatch. The referenced records list them as elite: check whether you need help. Return only after the quest log confirms completion. The marker is approximate." or
      "Misión extra: [Magia de las Sombras]. Consigue tres orbes de medianoche de los taumaturgos de las Sombras Roca Negra en la zona de Stonewatch. Son enemigos de élite según las fichas consultadas: comprueba si necesitas ayuda. No regreses hasta completar el diario. El punto es orientativo."
  elseif q==1022 then
    salida.t=GL.ingles and "Optional quest: [The Howling Vale]. Find and read the Tome of Mel’Thandris in the Howling Vale. Check the objective in your quest log before returning." or
      "Misión extra: [La Vega del Aullido]. Busca y lee el tomo de Mel’Thandris en la Vega del Aullido. Comprueba el objetivo en el diario antes de regresar."
  elseif q==5165 then
    salida.t=GL.ingles and "Optional quest: [Dousing the Flames of Protection]. Manually use the purified water on all four braziers in Shadow Hold. The point is approximate, not a location for each brazier. Check all four objectives in your quest log before returning." or
      "Misión extra: [Sofocar las llamas de protección]. Usa manualmente el agua purificada en los cuatro braseros de la fortaleza Shadow Hold. El punto es orientativo, no indica cada brasero. Comprueba los cuatro objetivos en el diario antes de regresar."
  else
    salida.t=GL.ingles and "Approximate objective from the optional quest list. Check the quest log before returning." or
      "Objetivo orientativo del catálogo de misiones opcionales. Comprueba el diario antes de volver."
  end
  return salida
end
-- R65: objetivos de zona distinta y tres informes individuales. Solo en la
-- vista actual, con el catálogo de Horda cargado y bolsas/diario confirmados.
-- No marcar una misión entregada por tener los objetos. No tocar A/T guardados.
local informesR65={{6547,16764,"Explorador Grito de Guerra","Warsong Scout",71,68.4},
  {6546,16765,"Escolta Grito de Guerra","Warsong Outrider",81.8,53.5},
  {6545,16763,"Corredor Grito de Guerra","Warsong Runner",12.2,34.2}}
local function cantidadR65(id)
  if type(GL.CantidadObjetivoR22)~="function" then return nil end
  local n=GL.CantidadObjetivoR22({objetivoItemR22=id})
  if type(n)=="number" and n>=0 and n<math.huge and n%1==0 then return n end
end
local function destinoR65(q,m,z,x,y,es,en,item)
  local w={q=q,a="C",m=m,z=z,x=x,y=y,n=GL.ingles and en or es,objetivoItemR22=item}
  if GL.TraducirDestino then GL.TraducirDestino(w) end
  return w
end
local function mismosExtremosR65(wp,base,q)
  if type(wp)~="table" or #wp~=2 or type(base)~="table" or #base~=2 then return false end
  for i=1,2 do
    local a,b=wp[i],base[i]
    if type(a)~="table" or type(b)~="table" or a.q~=q or a.alternativa or
      (b.q and b.q~=q) or b.a~=a.a or a.a~=(i==1 and "A" or "T") or
      b.m~=a.m or b.x~=a.x or b.y~=a.y or marcado(a) then return false end
  end
  return true
end
local function zonaR65(p,v,a,cat)
  local q=a.q
  if GL.RUTA.faccion~="Horde" or actual()~=p or v.wp~=p.wp or p.comprobar or p.viaje
    or GuiaAventureroDB.estiloRuta=="rapida" or not mismosExtremosR65(p.wp,cat[q].wp,q)
    or GL.MisionEnDiario(q)~=true or GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)~=false
    or GL.HistorialRequisitoR37(q)~=false or GL.MisionFallidaR51(q)==true
    or GL.ProteccionUrgenteR51(p) or not GL.PersonajeVivoR14() then return v end
  local mapa=GL.MapaUnidadR14()
  local objetivos={}
  local texto
  if q==3924 then
    if mapa~=1413 and mapa~=1454 then return v end
    local manual,cubierta,paginas=cantidadR65(11149),cantidadR65(11147),cantidadR65(11148)
    if manual==nil or cubierta==nil or paginas==nil then return v end
    if manual>0 then
      texto=GL.ingles and "Manual already in your bags. Check that the quest log is ready before returning to Rilli." or "Ya tienes el manual en las bolsas. Comprueba que el diario está listo antes de volver con Rilli."
    elseif cubierta>0 and paginas>=5 then
      texto=GL.ingles and "Cover and five pages are in your bags. Combine them manually; check the quest log before returning to Rilli." or "Tienes la cubierta y cinco páginas en las bolsas. Combínalas manualmente y comprueba el diario antes de volver con Rilli."
    else
      local w=destinoR65(q,1413,"Los Baldíos",60,4.1,"Área de la mina Boulder Lode (cubierta y páginas)","Boulder Lode Mine search area (cover and pages)")
      if marcado(w) then return v end
      objetivos[1]=w
      texto=GL.ingles and "Search Boulder Lode Mine (around 60.0, 4.1). Boss Copperplug supplies the cover; Venture Co. Enforcers and Overseers supply pages. Get what is missing and combine manually before returning to Rilli. Approximate area, not the mine entrance." or "Busca en la mina Boulder Lode (en torno a 60,0 — 4,1). Boss Copperplug proporciona la cubierta; los esbirros y supervisores de Ventura y Cía., las páginas. Consigue lo que falte y combina manualmente antes de volver con Rilli. Área aproximada, no entrada a la mina."
      if GL.MisionEnDiario(896)==true and GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,896)==false
        and GL.MisionFallidaR51(896)~=true then
        texto=texto..(GL.ingles and " If Miner's Fortune (896) is also active and unfinished, the same Enforcers and Overseers can drop its emerald." or " Si La fortuna de un minero (896) está activa y pendiente, esos mismos trabajadores pueden proporcionar su esmeralda.")
      end
    end
  else
    if mapa~=1413 and mapa~=1440 then return v end
    -- Los puntos de intercambio coinciden con las tres submisiones del catálogo.
    -- El escolta patrulla: usar un área orientativa y no una posición fija.
    for _,dato in ipairs(informesR65) do
      local sub=cat[dato[1]];local d=sub and sub.wp and sub.wp[1]
      if not d or d.a~="A" or d.m~=1440 or d.x~=dato[5] or d.y~=dato[6] then return v end
      local n=cantidadR65(dato[2]);if n==nil then return v end
      if n==0 then
        local w=destinoR65(q,1440,"Vallefresno",d.x,d.y,"Informe de "..dato[3].." (zona orientativa)",dato[4].." update (approximate area)",dato[2])
        if marcado(w) then return v end
        objetivos[#objetivos+1]=w
      end
    end
    texto=GL.ingles and "Open the Bundle of Reports manually if needed. Exchange the orders for the missing updates: Scout (71.0, 68.4), Outrider (around 81.8, 53.5; may patrol), Runner (12.2, 34.2). Check the quest log before returning to Kadrak; use an existing visit to Zoram’gar when possible." or "Abre manualmente el fardo de informes si hace falta. Intercambia las órdenes por los informes que falten: explorador (71,0 — 68,4), escolta (en torno a 81,8 — 53,5; puede patrullar), corredor (12,2 — 34,2). Comprueba el diario antes de regresar a Kadrak; aprovecha una visita a Zoram’gar si es posible."
  end
  local salida=copiar(v)
  salida.wp={a}
  for _,w in ipairs(objetivos) do salida.wp[#salida.wp+1]=w end
  salida.wp[#salida.wp+1]=p.wp[2]
  salida.t=texto
  salida.referenciaR65=true
  return salida
end

-- R66: cuatro áreas de búsqueda documentadas de Vallefresno. No se
-- incorporan al itinerario estático ni se afirma una aparición exacta.
local areasR66={
  [1010]={32,23,"Cabellos de Bathran (área orientativa)","Bathran’s Hair (approximate area)"},
  [1011]={75.3,71.9,"Botella de enfermedad (área orientativa)","Bottle of Disease (approximate area)"},
  [1033]={46,46,"Lágrima de Elune (área orientativa)","Elune’s Tear (approximate area)"},
  [1034]={33,68,"Polvo estelar (área orientativa)","Stardust (approximate area)"},
}
local function areaR66(p,v,a,dato)
  local q=a.q
  if GL.RUTA.faccion~="Alliance" or actual()~=p or v.wp~=p.wp or p.comprobar or p.viaje
    or GuiaAventureroDB.estiloRuta=="rapida" or GL.MapaUnidadR14()~=1440
    or GL.MisionEnDiario(q)~=true or GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)~=false
    or GL.HistorialRequisitoR37(q)~=false or GL.MisionFallidaR51(q)==true
    or GL.ProteccionUrgenteR51(p) or not GL.PersonajeVivoR14() then return v end
  local cat=GL.WH and GL.WH.opcionalesNuevas
  local registro=cat and cat[q]
  if not registro or not mismosExtremosR65(p.wp,registro.wp,q) or a.m~=1440 or p.wp[2].m~=1440 then return v end
  local w=destinoR65(q,1440,"Vallefresno",dato[1],dato[2],dato[3],dato[4])
  if marcado(w) then return v end
  local salida=copiar(v)
  salida.wp={a,w,p.wp[2]};salida.referenciaR66=true
  return salida
end

-- R71: la misión 201 de ambas facciones exige explorar el campamento.
-- Punto orientativo observado en el mapa de misiones de Forever (no aparición fija).
-- Solo proyectar en el paso original activo, sin cambiar A/T ni el guardado.
local function campamentoR71(p,v,a)
  local q=a.q
  local fac=GL.RUTA.faccion
  if (fac~="Alliance" and fac~="Horde") or actual()~=p or v.wp~=p.wp or p.comprobar or p.viaje
    or GuiaAventureroDB.estiloRuta=="rapida" or GL.MapaUnidadR14()~=1434
    or GL.MisionEnDiario(q)~=true or GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)~=false
    or GL.HistorialRequisitoR37(q)~=false or GL.MisionFallidaR51(q)==true
    or GL.ProteccionUrgenteR51(p) or not GL.PersonajeVivoR14() then return v end
  if #p.wp~=2 then return v end
  for i,w in ipairs(p.wp) do
    if w.q~=201 or w.a~=(i==1 and "A" or "T") or w.alternativa
      or w.m~=1434 or w.x~=26.9 or w.y~=77.2 or marcado(w) then return v end
  end
  local w=destinoR65(q,1434,"Vega de Tuercespina",35.6,11.0,"Campamento de cazadores (área orientativa)","Hunters' camp (approximate area)")
  if marcado(w) then return v end
  local salida=copiar(v)
  salida.wp={a,w,p.wp[2]};salida.referenciaR71=true
  return salida
end

-- R73: áreas orientativas del mapa comunitario Forever; no son puntos de aparición fijos.
local areasR73={
  [177]={82,59.1,80.9,71.6,"Necrófago demente (área orientativa)","Insane Ghoul (approximate area)"},
  [181]={79.8,48,37,81.5,"Zzarc'Vul (área orientativa)","Zzarc'Vul (approximate area)"},
}
local function areaR73(p,v,a,dato)
  local q=a.q
  if GL.RUTA.faccion~="Alliance" or actual()~=p or v.wp~=p.wp or p.comprobar or p.viaje
    or GuiaAventureroDB.estiloRuta=="rapida" or GL.MapaUnidadR14()~=1431
    or GL.MisionEnDiario(q)~=true or GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)~=false
    or GL.HistorialRequisitoR37(q)~=false or GL.MisionFallidaR51(q)==true
    or GL.ProteccionUrgenteR51(p) or not GL.PersonajeVivoR14() then return v end
  if #p.wp~=2 then return v end
  for i,w in ipairs(p.wp) do
    if w.q~=q or w.a~=(i==1 and "A" or "T") or w.alternativa or w.m~=1431
      or w.x~=(i==1 and dato[1] or 79.8) or w.y~=(i==1 and dato[2] or 48) or marcado(w) then return v end
  end
  local w=destinoR65(q,1431,"Bosque del Ocaso",dato[3],dato[4],dato[5],dato[6])
  if marcado(w) then return v end
  local salida=copiar(v)
  salida.wp={a,w,p.wp[2]};salida.referenciaR73=true
  return salida
end

-- L11: puntos de exploración contrastados; solo en el paso original activo.
local exploracionesL11={
  [4296]={1428,65.2,23.9,54.1,40.8,"Las Estepas Ardientes","Copia la tablilla de los Siete (área orientativa)","Copy the Tablet of the Seven (approximate area)"},
  [6025]={1422,51.9,28.1,45.81,18.25,"Tierras de la Peste del Oeste","Observa Vega del Amparo desde un punto elevado (área orientativa)","Overlook Hearthglen from a high vantage point (approximate area)"},
  [2989]={1425,9.8,44.5,48.98,68.66,"Tierras del Interior","Explora la cima del Altar de Zul (área orientativa)","Explore the top of the Altar of Zul (approximate area)","Alliance"},
  [4842]={1452,31.3,45.2,59.82,74.25,"Cuna del Invierno","Descubre la Garganta Rumor Negro (área orientativa)","Discover Darkwhisper Gorge (approximate area)"},
}
local function estadoPendienteL11(q)
  return GL.MisionEnDiario(q)==true and GL.HistorialRequisitoR37(q)==false
    and GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)==false
    and GL.MisionFallidaR51(q)~=true
end
local function explorarL11(p,v,a,d)
  if actual()~=p or v.wp~=p.wp or GuiaAventureroDB.estiloRuta=="rapida"
    or (d[9] and d[9]~=GL.RUTA.faccion) or GL.MapaUnidadR14()~=d[1]
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown()) or GL.ProteccionUrgenteR51(p) or not estadoPendienteL11(a.q)
    or not valida(p,a.q,d[1],2) then return v end
  for _,w in ipairs(p.wp) do if w.x~=d[2] or w.y~=d[3] then return v end end
  local w=destinoR65(a.q,d[1],d[6],d[4],d[5],d[7],d[8]);if marcado(w) then return v end
  local salida=copiar(v);salida.wp={a,w,p.wp[2]};salida.referenciaL11=true
  return salida
end

-- L11: asociaciones acreditadas por tablas de botín, con texto acotado al
-- objetivo que comparten. No añadir C ficticios ni bloquear la entrega original.
local gruposL11={
  {a=576,b=587,m=1434,recogida=1434,es="Los piratas de Velasangre pueden proporcionar los ojos y el tabaco; recoge ambos objetos pendientes en la misma salida.",en="Bloodsail pirates can drop the eyes and snuff; collect both outstanding items on the same outing."},
  {a=587,b=610,m=1434,recogida=1434,es="Al buscar el tabaco, derrota también al Guapo Duncan si falta su espada; no todos los piratas sueltan la espada.",en="While collecting snuff, defeat Pretty Boy Duncan if his blade is still needed; not every pirate drops the blade."},
  {a=609,b=621,m=1434,recogida=1434,es="Al derrotar a Jon-Jon y Chucky por las deudas de MacKinley, aprovecha sus posibles mezclas de Zanzil; busca las demás por separado.",en="When defeating Jon-Jon and Chucky for MacKinley's debts, loot any Zanzil mixtures they drop; find the other items separately."},
  {a=4496,b=4504,m=1449,recogida=1446,es="Las criaturas de alquitrán pueden dar tierra de Un'Goro y alquitrán superpegajoso. La glándula Gorishi se consigue aparte.",en="Tar creatures can drop Un'Goro Soil and Super Sticky Tar. The Gorishi gland is obtained separately."},
}
local gruposPorIdL11={}
for _,g in ipairs(gruposL11) do for _,q in ipairs({g.a,g.b}) do
  local lista=gruposPorIdL11[q] or {};gruposPorIdL11[q]=lista;lista[#lista+1]=g
end end
local function validoGrupoL11(p,q,g)
  if not p or not p.extra or p.comprobar or p.viaje or p.meta or not p.wp or (#p.wp~=2 and #p.wp~=3) then return false end
  for i,w in ipairs(p.wp) do
    local a=i==1 and "A" or i==#p.wp and "T" or "C"
    if w.q~=q or w.a~=a or w.m~=(a=="C" and g.m or g.recogida) or w.alternativa or marcado(w)
      or type(w.x)~="number" or type(w.y)~="number" or not (w.x>0 and w.x<100 and w.y>0 and w.y<100) then return false end
  end
  return true
end
local function agruparL11(p,v,a)
  local r,db=GL.RUTA,GuiaAventureroDB
  if actual()~=p or v.wp~=p.wp or db.estiloRuta=="rapida" or db.paradaRutaR17==false
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown()) or GL.ProteccionUrgenteR51(p) then return v end
  local n,m=GL.NivelJugadorR14(),GL.MapaUnidadR14()
  if type(n)~="number" or n>=60 then return v end
  local activa=GL.MisionEnDiario(a.q)
  if activa==nil or GL.HistorialRequisitoR37(a.q)~=false or GL.MisionFallidaR51(a.q)==true
    or (activa and not estadoPendienteL11(a.q)) then return v end
  local textos,recogida={},nil
  for _,g in ipairs(gruposPorIdL11[a.q]) do
    local q=g.a==a.q and g.b or g.a
    if (m==g.m or m==g.recogida) and validoGrupoL11(p,a.q,g) then
      local otra=localizar(r,q)
      if validoGrupoL11(otra,q,g) and GL.HistorialRequisitoR37(q)==false and GL.MisionFallidaR51(q)~=true then
        local b=GL.MisionEnDiario(q)
        if activa and b==true and estadoPendienteL11(q) then
          textos[#textos+1]=GL.ingles and g.en or g.es
        elseif b==false and not recogida and m==g.recogida then
          local h=espacio();local destino=otra.wp[1]
          if h and h>=(activa and 2 or 3) and type(otra.nivel)=="number"
            and (db.estiloRuta=="completa" or n<=otra.nivel+3)
            and GL.PuedeAceptarRuta(q)==true and (activa or GL.PuedeAceptarRuta(a.q)==true)
            and distancia(a,destino)<=3 and GL.DestinoHecho(destino)==false then
            local pm,x,y=GL.PosicionJugador()
            if pm==m and type(x)=="number" and type(y)=="number" and distancia({x=x*100,y=y*100},destino)<=1.5 then
              recogida=destino
              textos[#textos+1]=(GL.ingles and "Nearby optional pickup, if offered: " or "Recogida cercana opcional, si se ofrece: ")..destino.n..". "..(GL.ingles and g.en or g.es)
            end
          end
        end
      end
    end
  end
  if #textos==0 then return v end
  local salida=copiar(v);salida.t=(v.t or "")..(GL.ingles and " Shared outing: " or " Salida compartida: ")..table.concat(textos," ");salida.grupoL11=true
  if recogida then
    salida.wp={};for i,w in ipairs(p.wp) do salida.wp[i]=w end
    table.insert(salida.wp,2,recogida)
  end
  return salida
end

-- L12: visitas a la misma instancia; no supone que una sola entrada baste.
-- La tablilla 4296 es exterior y se excluye deliberadamente.
local instanciasL12={
  {ids={377,386,388},min=22,mapas={[1431]=true,[1433]=true,[1453]=true},es="Las Mazmorras de Ventormenta",en="The Stockade"},
  {ids={4024,4123,4136,4286},min=52,mapas={[1428]=true,[1427]=true},es="Profundidades de Roca Negra",en="Blackrock Depths"},
  {ids={2922,2924,2928,2930},min=25,mapas={[1455]=true,[1453]=true},soloActivas=true,visitaExterior=true,es="Gnomeregan",en="Gnomeregan"},
  {ids={2768,2770,2846,2865,3042,3527},min=40,mapas={[1446]=true,[1441]=true,[1445]=true},ambas=true,soloActivas=true,es="Zul'Farrak",en="Zul'Farrak"},
  {ids={4729,4862},min=55,mapas={[1428]=true,[1427]=true},es="Cumbre de Roca Negra (parte inferior)",en="Lower Blackrock Spire"},
}
local instanciaPorIdL12={}
for _,g in ipairs(instanciasL12) do for _,q in ipairs(g.ids) do instanciaPorIdL12[q]=g end end
local function visitaL12(p,v,a,g)
  local r,db=GL.RUTA,GuiaAventureroDB
  if (r.faccion~="Alliance" and not (g.ambas and r.faccion=="Horde")) or actual()~=p or v.wp~=p.wp or db.estiloRuta=="rapida"
    or db.paradaRutaR17==false or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) then return v end
  local n,m=GL.NivelJugadorR14(),GL.MapaUnidadR14()
  if type(n)~="number" or n<g.min or n>=60 or not g.mapas[m]
    or not valida(p,a.q,a.m,2) then return v end
  local activa=GL.MisionEnDiario(a.q)
  if activa==nil or GL.HistorialRequisitoR37(a.q)~=false or GL.MisionFallidaR51(a.q)==true
    or (activa and not estadoPendienteL11(a.q))
    or (not activa and GL.PuedeAceptarRuta(a.q)~=true) then return v end
  local texto,recogida,mejor={},nil,nil
  local proponer=not g.soloActivas and (db.estiloRuta=="mazmorras" or db.estiloRuta=="completa")
  local h=proponer and espacio()
  local pm,x,y
  if h and h>=(activa and 2 or 3) then pm,x,y=GL.PosicionJugador() end
  for _,q in ipairs(g.ids) do if q~=a.q then
    local otra=localizar(r,q)
    if otra and otra.wp and otra.wp[1] and valida(otra,q,otra.wp[1].m,2)
      and GL.HistorialRequisitoR37(q)==false and GL.MisionFallidaR51(q)~=true then
      local b=GL.MisionEnDiario(q)
      if activa and b==true and estadoPendienteL11(q) then
        texto[#texto+1]="#"..q
      elseif b==false and pm==m and type(x)=="number" and type(y)=="number"
        and otra.wp[1].m==m and a.m==m and GL.PuedeAceptarRuta(q)==true
        and GL.DestinoHecho(otra.wp[1])==false and distancia(a,otra.wp[1])<=3 then
        local d=distancia({x=x*100,y=y*100},otra.wp[1])
        if d<=1.5 and (not mejor or d<mejor) then mejor,recogida=d,otra.wp[1] end
      end
    end
  end end
  if #texto==0 and not recogida then return v end
  local s=copiar(v);s.visitaL12=true
  local nombre=GL.ingles and g.en or g.es
  s.t=(v.t or "")..(g.visitaExterior and (GL.ingles and " Same trip: " or " Misma visita: ") or (GL.ingles and " Same dungeon: " or " Misma mazmorra: "))..nombre.."."
  if #texto>0 then s.t=s.t..(GL.ingles and " Also pending: " or " También pendientes: ")..table.concat(texto,", ").."." end
  if recogida then
    s.t=s.t..(GL.ingles and " Nearby optional pickup if offered: " or " Recogida cercana opcional si se ofrece: ").."#"..recogida.q.."."
    s.wp={a,recogida,p.wp[2]}
  end
  -- L18: named shared drop sources, not a promise of simultaneous loot.
  local function compartido(x,y)
    if a.q~=x and a.q~=y then return false end
    local otro=a.q==x and y or x
    for _,id in ipairs(texto) do if id=="#"..otro then return true end end
    return false
  end
  if compartido(377,388) then
    s.t=s.t..(GL.ingles and " Dextren Ward (1663) can also drop a red wool bandana; check both objectives." or " Dextren Ward (1663) también puede soltar un pañuelo de lana roja; comprueba ambos objetivos.")
  elseif compartido(3042,3527) then
    s.t=s.t..(GL.ingles and " Theka the Martyr and his transformed form share a tablet and troll temper drop source; the other tablet is separate." or " Theka el Mártir y su forma transformada comparten fuente de una tablilla y temple trol; la otra tablilla se consigue aparte.")
  end
  s.t=s.t..(GL.ingles and " Coordinate with your group; separate objectives or runs may be needed." or " Coordínate con tu grupo; pueden hacer falta objetivos o visitas distintos.")
  return s
end
-- Eventos sin destino intermedio fijo: informar, nunca simular crédito.
local eventosL12={
  [219]={"Escolta a Keeshan hasta Villa del Lago y espera el crédito del diario.","Escort Keeshan to Lakeshire and wait for quest credit."},
  [1090]={"Protege a Piznik mientras extrae el mineral; espera a que termine.","Protect Piznik while he mines; wait until he finishes."},
  [2742]={"Escolta a Rin'ji fuera del pabellón antes de buscar su secreto.","Escort Rin'ji out of the lodge before looking for his secret."},
  [3367]={"Acompaña a Dorius y espera el resultado de la escolta antes de buscar la carta.","Escort Dorius and wait for the outcome before looking for the letter."},
  [4901]={"Protege a Ranshalla durante el ritual del altar; espera el crédito antes de viajar a entregar.","Protect Ranshalla during the altar ritual; wait for credit before travelling to turn in."},
  [2992]={"Espera a que Grimshade termine su ritual de adivinación.","Wait for Grimshade to finish the divination ritual."},
  [5742]={"Escucha el relato de Tirion hasta que el diario indique que puedes entregar.","Listen to Tirion until the quest log shows the quest is ready to turn in."},
  [2801]={"Escucha el relato del Héroe caído antes de entregar.","Listen to the Fallen Hero's story before turning in."},
  [6627]={"Responde correctamente a Braug y vuelve a hablar con él.","Answer Braug correctly and speak to him again."},
  [6628]={"Responde correctamente a Parqual y vuelve a hablar con él.","Answer Parqual correctly and speak to him again."},
}
local function eventoL12(p,v,a,d)
  if actual()~=p or v.wp~=p.wp or p.comprobar or p.viaje or p.meta or p.nivel==nil
    or #p.wp~=2 or not estadoPendienteL11(a.q) or GL.ProteccionUrgenteR51(p)
    or GuiaAventureroDB.estiloRuta=="rapida" or not GL.PersonajeVivoR14() then return v end
  local t=p.wp[2]
  if a.a~="A" or t.q~=a.q or t.a~="T" or a.alternativa or t.alternativa or marcado(a) or marcado(t)
    or GL.MapaUnidadR14()~=a.m then return v end
  local s=copiar(v);s.eventoL12=true;s.t=(v.t or "").." "..d[GL.ingles and 2 or 1];return s
end

-- L13: instrucciones de procesamiento y objetivos múltiples. No se toca el
-- diario, no se añade una reserva fija para resultados de azar, ni se cambian A/C/T.
local procesosL13={
 [288]={"Alliance","Consigue una jarra de hidromiel en una visita prevista a un vendedor; comprueba primero las bolsas. No necesitas farmearla.","Obtain one Flagon of Dwarven Honeymead at a vendor on a planned stop; check your bags first. No farming needed."},
 [3785]={"Alliance","Cultiva con la bolsa perenne: cada intento usa un paquete de semillas y dos tierras de Un'Goro. Necesitas diez mañagranas; el resultado es variable. Conserva tierra adicional para intentos, sin descontar la reserva de entrega de 3764.","Use the Evergreen Pouch: each attempt uses a seed packet and two Un'Goro Soil. You need ten Morrowgrain; the outcome varies. Keep extra soil for attempts, separate from the 3764 turn-in reserve."},
 [3786]={"Horde","Cultiva con la bolsa perenne: cada intento usa un paquete de semillas y dos tierras de Un'Goro. Necesitas diez mañagranas; el resultado es variable. Conserva tierra adicional para intentos, sin descontar la reserva de entrega de 3761.","Use the Evergreen Pouch: each attempt uses a seed packet and two Un'Goro Soil. You need ten Morrowgrain; the outcome varies. Keep extra soil for attempts, separate from the 3761 turn-in reserve."},
 [4293]={"Horde","Procesa las muestras brutas de Frondavil junto a Fuely; cinco muestras corruptas válidas no equivalen a cinco muestras brutas. No se garantiza el resultado de cada análisis.","Process the raw Felwood samples beside Fuely; five valid corrupted samples are not five raw samples. Each test may have a different outcome."},
 [4294]={"Horde","Procesa las muestras brutas de Un'Goro junto a Fuely; cinco muestras puras válidas no equivalen a cinco muestras brutas. No se garantiza el resultado de cada análisis.","Process the raw Un'Goro samples beside Fuely; five valid pure samples are not five raw samples. Each test may have a different outcome."},
 [4510]={"Alliance","Entrega el vale suministrado a Idriana en el banco; si mantienes esta visita, aprovecha para revisar tus reservas. No compres ni farmees el vale.","Deliver the supplied voucher to Idriana at the bank; if keeping this stop, check your material reserves. Do not buy or farm the voucher.",true},
 [4511]={"Horde","Entrega el vale suministrado a Karus en el banco; si mantienes esta visita, aprovecha para revisar tus reservas. No compres ni farmees el vale.","Deliver the supplied voucher to Karus at the bank; if keeping this stop, check your material reserves. Do not buy or farm the voucher.",true},
 [1452]={"Alliance","Con la misión activa, reúne tres mollejas de roc en Tanaris y tres hígados de cada tipo (Groddoc y Peloferro) en Feralas. Aprovecha viajes previstos; no supongas que se obtienen antes de aceptar.","While the quest is active, collect three Roc Gizzards in Tanaris and three of each liver (Groddoc and Ironfur) in Feralas. Use planned trips; do not assume pre-acceptance loot."},
 [5163]={nil,"Conserva el yeti mecánico: úsalo con Legacki en Vista Eterna, Roxio en Gadgetzan y Quixxil en el Refugio de Marshal. Comprueba los tres créditos antes de volver a Umi.","Keep the Mechanical Yeti: use it on Legacki in Everlook, Sprinkle in Gadgetzan and Quixxil in Marshal's Refuge. Check all three credits before returning to Umi."},
 [4024]={nil,"En Profundidades de Roca Negra, usa la muda alterada sobre los restos de Bael'Gar para capturar la esencia ígnea. No basta con derrotarlo.","In Blackrock Depths, use the Altered Black Dragonflight Molt on Bael'Gar's remains to capture the Fiery Essence. Killing him alone is not enough."},
 [3463]={nil,"Lleva la antorcha de retribución e incendia los cuatro braseros de las torres norte, sur, este y oeste. Comprueba cada crédito en el diario.","Carry the Torch of Retribution and light the braziers of the north, south, east and west towers. Check each credit in the quest log."},
 [4146]={"Horde","Conserva el irradior suministrado y reúne cinco muestras de bruma Atal'ai dentro del Templo Sumergido. Si ya tienes una visita prevista, aprovecha; entrega ambos a Larion en Un'Goro.","Keep the supplied Unloaded Zapper and obtain five Atal'ai Haze inside Sunken Temple. Use a planned visit if you have one; turn both in to Larion in Un'Goro."},
 [590]={"Horde","Desafía a Calvin Montague y espera el crédito del duelo antes de entregar.","Challenge Calvin Montague and wait for duel credit before turning in."},
 [4005]={nil,"Antes de partir a Tanaris, comprueba que llevas el libro de Aquor, once garras plateadas y un corazón Troncoferro. Conserva los componentes hasta obtener el tótem.","Before leaving for Tanaris, check that you have the Book of Aquor, eleven Silvery Claws and one Irontree Heart. Keep the components until you obtain the totem."},
 [2681]={nil,"Libera nueve siervos de Razelikh y tres de cada grupo: Grol, Allistarj y Sevine. Mantente cerca de las piedras y comprueba los cuatro créditos por separado.","Free nine Servants of Razelikh and three each of Grol, Allistarj and Sevine. Stay near the stones and check the four credits separately."},
 [2991]={"Alliance","Si ya tienes prevista una visita a Zul'Farrak, consigue el medallón de Nekrum allí y llévaselo a Grimshade. No requiere visitar otra mazmorra.","If you already plan to visit Zul'Farrak, obtain Nekrum's Medallion there and bring it to Grimshade. No other dungeon is required."},
 [1014]={"Horde","Si ya tienes prevista una visita al Castillo de Colmillo Oscuro, derrota a Arugal y recoge su cabeza; confirma el objetivo antes de volver a Dalar.","If you already plan to visit Shadowfang Keep, defeat Arugal and collect his head; confirm the objective before returning to Dalar."},
 [5529]={nil,"Si ya tienes prevista una visita a Scholomance, derrota veinte crías infestadas; comprueba el contador del diario antes de volver a Betina.","If you already plan to visit Scholomance, defeat twenty plagued hatchlings; check the quest log counter before returning to Betina."},
 [91500]={"Horde","Rompe los sellos dentro del círculo del campamento sin'dorei; espera a Rimtori y recoge su cabeza. Comprueba el crédito antes de volver a Valormok.","Break the seals within the circle at the Sin'dorei camp; wait for Rimtori and collect her head. Check the quest credit before returning to Valormok."},
 [1126]={nil,"En la torre de la Aldea del Viento del Sur, activa la colmena y recupera el objeto silítido taraceado; comprueba el crédito antes de volver a Layo.","At the Southwind Village tower, stir the hive and recover the Encrusted Silithid Object; check quest credit before returning to Layo."},
 [5157]={nil,"Lleva la cantimplora vacía al pozo de la Luna en Jaedenar, llénala y vuelve a Greta. Conserva la muestra para la entrega.","Take the Empty Canteen to the moonwell in Jaedenar, fill it and return to Greta. Keep the sample for turn-in."},
}
-- En las otras etapas de la ruta, avisos de oportunidad de la zona; sin añadir
-- marcadores, ni asumir que el objetivo local sigue pendiente o que hay botín.
local oportunidadesL13={
 [1421]={{1014,"Horde","Si ya tienes prevista una visita al Castillo de Colmillo Oscuro, aprovecha para obtener la cabeza de Arugal (#1014).","If you already plan to visit Shadowfang Keep, collect Arugal's head (#1014)."}},
 [1422]={{5529,nil,"Si ya tienes prevista una visita a Scholomance, comprueba las veinte crías infestadas pendientes (#5529).","If you already plan to visit Scholomance, check the remaining plagued hatchlings (#5529)."}},
 [1452]={{5163,nil,"Si falta Legacki (#5163), usa el yeti en Vista Eterna durante esta visita.","If Legacki (#5163) is still pending, use the yeti in Everlook during this visit."}},
 [1446]={{2991,"Alliance","Si ya tienes prevista una visita a Zul'Farrak, aprovecha para obtener el medallón de Nekrum (#2991).","If you already plan to visit Zul'Farrak, collect Nekrum's Medallion (#2991)."},{5163,nil,"Si falta Roxio (#5163), usa el yeti en Gadgetzan durante esta visita.","If Sprinkle (#5163) is still pending, use the yeti in Gadgetzan during this visit."},{1452,"Alliance","Si faltan mollejas de roc (#1452), recógelas durante esta visita a Tanaris.","If Roc Gizzards (#1452) are still missing, collect them during this Tanaris visit."}},
 [1449]={{5163,nil,"Si falta Quixxil (#5163), usa el yeti en el Refugio de Marshal durante esta visita.","If Quixxil (#5163) is still pending, use the yeti in Marshal's Refuge during this visit."},{4294,"Horde","Si faltan muestras para #4294, conserva las muestras brutas de babosas de Un'Goro; se analizan en Entrañas.","If samples for #4294 are still missing, keep raw Un'Goro slime samples; test them in Undercity."}},
 [1448]={{4293,"Horde","Si faltan muestras para #4293, conserva las muestras brutas de babosas de Frondavil; se analizan en Entrañas.","If samples for #4293 are still missing, keep raw Felwood slime samples; test them in Undercity."}},
 [1444]={{1452,"Alliance","Si faltan hígados (#1452), reúne los de Groddoc y Peloferro durante esta visita a Feralas.","If livers (#1452) are still missing, collect Groddoc and Ironfur livers during this Feralas visit."}},
}
local function sinMarcasL13(p,q)
  local n=0
  for _,w in ipairs(p.wp or {}) do
    if w.q~=q or w.alternativa or marcado(w) then return false end
    if w.a=="A" or w.a=="T" then n=n+1 end
  end
  return n==2 and p.wp[1].a=="A" and p.wp[#p.wp].a=="T"
end
-- L14: Aquementas usa componentes de misión suministrados por Eridan.
-- Solo bolsas, sin banco ni cantidades inventadas; ninguna decisión de navegación.
local aquementasL14={{11169,1,"libro de Aquor","Book of Aquor"},{11172,11,"garras plateadas","Silvery Claws"},{11173,1,"corazón Troncoferro","Irontree Heart"}}
local function cuentaBolsaL14(id)
  if type(GL.BolsasProfesion975)~="function" then return nil end
  local ok,n=pcall(GL.BolsasProfesion975,id)
  if not ok then return nil end
  if type(issecretvalue)=="function" then local seguro,s=pcall(issecretvalue,n);if not seguro or s then return nil end end
  if type(n)=="number" and n==n and n>=0 and n<=2147483647 and n%1==0 then return n end
end
local function revisarAquementasL14()
  -- Un tótem ya obtenido sustituye a los componentes aunque el diario se demore.
  local totem=cuentaBolsaL14(11522)
  if totem and totem>=1 then return GL.ingles and "The silver totem is already in your bags; check the quest log before travelling." or "Ya llevas el tótem de plata en bolsas; comprueba el diario antes de viajar." end
  local faltan,desconocido={},totem==nil
  for _,o in ipairs(aquementasL14) do
    local n=cuentaBolsaL14(o[1])
    if n==nil then desconocido=true
    elseif n<o[2] then faltan[#faltan+1]=(o[2]-n).." "..o[GL.ingles and 4 or 3] end
  end
  if #faltan==0 and not desconocido then
    return GL.ingles and "Bag check: the book, eleven claws and heart are present." or "Bolsas comprobadas: llevas el libro, once garras y el corazón."
  end
  if #faltan==0 then return GL.ingles and "Bag check unavailable or incomplete; check your supplies manually." or "Lectura de bolsas incompleta o no disponible; comprueba los suministros manualmente." end
  local bolsa=cuentaBolsaL14(11617)
  local texto=(GL.ingles and "Missing in bags: " or "Faltan en bolsas: ")..table.concat(faltan,", ").."."
  if desconocido then texto=texto..(GL.ingles and " Some counts are unknown." or " Algunas cantidades no se han podido comprobar.") end
  if bolsa and bolsa>=1 then return texto..(GL.ingles and " Open Eridan's Supplies before leaving; then check again." or " Abre los suministros de Eridan antes de partir y vuelve a comprobar.") end
  return texto..(GL.ingles and " Check Eridan's supplies before travelling; do not assume replacement drops." or " Revisa los suministros de Eridan antes de viajar; no presupongas que vuelvan a caer.")
end
local function consejosL13(p,v,primero,esOficial)
  local lista=primero and oportunidadesL13[primero.m]
  local dato=primero and procesosL13[primero.q]
  if not (lista or dato) or v.wp~=p.wp or actual()~=p or p.comprobar or p.viaje or p.meta or not p.nivel
    or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or esOficial==false or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) then return v,esOficial end
  local mapa=GL.MapaUnidadR14()
  if mapa~=primero.m then return v,esOficial end
  for _,w in ipairs(p.wp) do if marcado(w) then return v,esOficial end end
  local r=GL.RUTA;local textos={};local aquementas
  local q=primero.q
  if dato and (not dato[1] or r.faccion==dato[1]) and sinMarcasL13(p,q)
    and ((dato[4] and GL.MisionEnDiario(q)==true and GL.HistorialRequisitoR37(q)==false and GL.MisionFallidaR51(q)~=true
        and GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)==true)
      or (not dato[4] and estadoPendienteL11(q))) then
    textos[#textos+1]=dato[GL.ingles and 3 or 2]
    aquementas=q==4005
  end
  if lista then
    for _,o in ipairs(lista) do
      local id=o[1]
      if id~=q and (not o[2] or r.faccion==o[2]) and estadoPendienteL11(id) then
        local paso=localizar(r,id)
        if paso and sinMarcasL13(paso,id) then textos[#textos+1]=o[GL.ingles and 4 or 3] end
      end
    end
  end
  if #textos==0 then return v,esOficial end
  if esOficial==nil then esOficial=oficial() end
  if not esOficial then return v,esOficial end
  if aquementas then
    textos[#textos+1]=revisarAquementasL14()
  end
  local salida=copiar(v);salida.consejosL13=true;salida.t=(v.t or "").." "..table.concat(textos," ");return salida,esOficial
end

-- L15: the Alliance A/T-only variants lacked two documented objective areas.
-- Preserve existing C (Horde), A/T identities and original route; no synthetic credit.
local objetivosL15={
 [1126]={1451,81.9,18.9,60.2,52.5,"Silithus","Colmena en la torre (área orientativa)","Hive in the tower (approximate area)"},
 [5157]={1448,51.2,82.1,35.2,59.8,"Frondavil","Pozo de la Luna corrupto de Jaedenar (área orientativa)","Corrupt Jaedenar moonwell (approximate area)"},
}
local function objetivoL15(p,v,a,d,esOficial)
  local db=GuiaAventureroDB
  if GL.RUTA.faccion~="Alliance" or actual()~=p or v.wp~=p.wp or #p.wp~=2 or p.viaje or p.comprobar or p.meta or not p.nivel
    or db.estiloRuta=="rapida" or db.paradaRutaR17==false or GL.MapaUnidadR14()~=d[1]
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown()) or GL.ProteccionUrgenteR51(p)
    or not estadoPendienteL11(a.q) or not sinMarcasL13(p,a.q) then return v,esOficial end
  for _,w in ipairs(p.wp) do if w.m~=d[1] or w.x~=d[2] or w.y~=d[3] then return v,esOficial end end
  if esOficial==nil then esOficial=oficial() end
  if not esOficial then return v,esOficial end
  local w=destinoR65(a.q,d[1],d[6],d[4],d[5],d[7],d[8]);if marcado(w) then return v,esOficial end
  local salida=copiar(v);salida.wp={a,w,p.wp[2]};salida.objetivoL15=true
  return salida,esOficial
end

-- L14: same quest giver, two different objectives. Keep the static backup
-- and original A/T identities. Only advance a pickup in the giver's vicinity
-- with confirmed eligibility and room for every pending pickup.
local function salidaCrestagranaL14(p,v)
  local r,db=GL.RUTA,GuiaAventureroDB
  if r.faccion~="Alliance" or actual()~=p or v.wp~=p.wp or #p.wp~=5 or p.viaje or p.comprobar or p.meta
    or db.estiloRuta=="rapida" or db.paradaRutaR17==false or GL.MapaUnidadR14()~=1433
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown()) or GL.ProteccionUrgenteR51(p) then return v end
  local a,c,t,b,u=p.wp[1],p.wp[2],p.wp[3],p.wp[4],p.wp[5]
  if a.q~=20 or a.a~="A" or c.q~=20 or c.a~="C" or t.q~=20 or t.a~="T"
    or b.q~=98387 or b.a~="A" or u.q~=98387 or u.a~="T" or c.x~=62.5 or c.y~=55 then return v end
  for _,w in ipairs(p.wp) do
    if w.m~=1433 or w.alternativa or marcado(w) then return v end
  end
  for _,w in ipairs({a,t,b,u}) do if w.x~=28.4 or w.y~=49 then return v end end
  local actA,actB=GL.MisionEnDiario(20),GL.MisionEnDiario(98387)
  local histA,histB=GL.HistorialRequisitoR37(20),GL.HistorialRequisitoR37(98387)
  if (actA~=true and actA~=false) or (actB~=true and actB~=false) or (histA~=true and histA~=false) or histB~=false or (actA and histA)
    or GL.MisionFallidaR51(20)==true or GL.MisionFallidaR51(98387)==true then return v end
  local listoA,listoB
  if actA then listoA=GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,20);if listoA==nil then return v end end
  if actB then listoB=GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,98387);if listoB==nil then return v end end
  local w
  if actB and listoB==false then
    w=destinoR65(98387,1433,"Montañas Crestagrana",68.9,79.0,"Armas y suministros Roca Negra (área orientativa)","Blackrock weapons and supplies (approximate area)")
    if marcado(w) then return v end
  end
  local m,x,y=GL.PosicionJugador()
  local cerca=m==1433 and type(x)=="number" and type(y)=="number" and distancia(a,{x=x*100,y=y*100})<=1.5
  local conjunta=actA and actB and not histA
  if not conjunta and cerca and histA==false and (not actA or not actB) then
    local necesarias=(actA and 0 or 1)+(actB and 0 or 1)
    local h=espacio()
    conjunta=h~=nil and h>=necesarias and (actA or GL.PuedeAceptarRuta(20)==true) and (actB or GL.PuedeAceptarRuta(98387)==true)
  end
  if not conjunta and not w then return v end
  local salida=copiar(v);salida.salidaCrestagranaL14=true
  if conjunta then
    salida.wp={a,b}
    -- Do not delay a ready turn-in when already beside Marris.
    if cerca and listoA==true then salida.wp[#salida.wp+1]=t end
    if cerca and listoB==true then salida.wp[#salida.wp+1]=u end
    salida.wp[#salida.wp+1]=c
    if w then salida.wp[#salida.wp+1]=w end
    if not (cerca and listoA==true) then salida.wp[#salida.wp+1]=t end
    if not (cerca and listoB==true) then salida.wp[#salida.wp+1]=u end
    salida.t=GL.ingles and "If offered and the log allows, accept both quests before leaving Marris. Turn in any ready quest if you are still beside him. Collect ten axes from orcs and separately gather eight weapons and ten supplies from camp objects; complete both on one outing if possible. Turn in each quest when ready." or "Si se ofrecen y tienes hueco, acepta ambas antes de salir de Marris. Si sigues junto a él, entrega las que estén listas. Consigue diez hachas de los orcos y recoge por separado ocho armas y diez suministros de objetos del campamento; aprovecha una misma salida cuando sea posible. Entrega cada misión cuando esté lista."
  else
    salida.wp={a,c,t,b,w,u}
    salida.t=(v.t or "")..(GL.ingles and " Gather eight weapons and ten supplies from camp objects; do not assume they drop from the orcs." or " Recoge ocho armas y diez suministros de los objetos del campamento; no presupongas que los sueltan los orcos.")
  end
  return salida
end

-- L17: objetivos documentados sin inventar destinos ni crédito.
local objetivosTextoL17={
  [1173]={"Derrota a Mok'Morokk antes de informar a Draz'Zilb en el Poblado Murohelecho.","Defeat Mok'Morokk before reporting to Draz'Zilb in Brackenwall Village."},
  [1190]={"Pide a Zamek que distraiga a Rizzle y recoge sus planos; después utiliza el destino de entrega.","Ask Zamek to distract Rizzle, then steal his plans and use the turn-in destination."},
  [1270]={"Escolta a Ignatz antes de viajar a hablar con Mebok Mizzyrix en Trinquete.","Escort Ignatz before travelling to speak to Mebok Mizzyrix in Ratchet."},
  [1273]={"Acompaña a Ogron durante el interrogatorio de Reethe; espera el crédito antes de informar a Krog.","Accompany Ogron during Reethe's questioning; wait for credit before reporting to Krog."},
  [1286]={"Investiga a Balos Jacken y a los desertores para obtener información sobre Reethe antes de informar.","Investigate Balos Jacken and the deserters for information about Reethe before reporting back."},
  [2879]={"Carga el bastón de Troyas con las cuatro llamas y busca el monolito de Equinex.","Energize Troyas' Stave with the four flames and find the Equinex Monolith."},
  [290]={"Consigue la llave de Halyndor y úsala para abrir el cofre cerrado del Intrépido.","Obtain Halyndor's key and use it to open the Intrepid's Locked Strongbox."},
  [2944]={"Usa la Superistánea FX para fotografiar a Gammerita; conserva la fotografía para Daryn.","Use the Super Snapper FX to photograph Gammerita; keep the snapshot for Daryn."},
  [3912]={"En el juego, usa el elixir Videre en el cementerio de Gadgetzan y sigue las instrucciones de Donova para encontrar a Gaeriyan.","In game, use the Videre Elixir at the Gadgetzan graveyard and follow Donova's instructions to find Gaeriyan."},
  [3913]={"Resucita a tu personaje y busca la lápida indicada por Gaeriyan; no es una entrega directa al NPC.","Resurrect your character and find the gravestone indicated by Gaeriyan; this is not a direct NPC turn-in."},
  [4245]={"Escolta a Memo 01 hasta Karna; no abandones la escolta para ir directamente a la entrega.","Escort A-Me 01 to Karna; do not abandon the escort to go straight to the turn-in."},
  [4265]={"Libera a Raschal de la colmena Zukk'ash y confirma su seguridad antes de informar en el Bastión Plumaluna.","Free Raschal from the Zukk'ash hive and confirm his safety before reporting at Feathermoon."},
  [4770]={"Escolta a Pao'ka desde el nido de Wyverns y después habla con Motega en el puesto.","Escort Pao'ka from Highperch, then speak to Motega at Whitereach Post."},
  [4904]={"Escolta a Lakota desde el risco antes de hablar con Thalia en el puesto.","Escort Lakota from Darkcloud Pinnacle before speaking to Thalia at Freewind Post."},
  [5245]={"Usa el pico de Jaron y reúne los cuatro fragmentos de reliquia distintos antes de viajar a Aurora.","Use Jaron's Pick to collect the four distinct relic fragments before travelling to Aurora."},
  [5821]={"Espera a que la caravana Gizelton ofrezca la escolta; protégela al pasar por el poblado Kolkar y confirma el crédito antes de volver a Smeed.","Wait for the Gizelton Caravan to offer the escort; protect it past the Kolkar village and confirm credit before returning to Smeed."},
  [5943]={"Espera la oferta de la caravana Gizelton y protégela durante el paso por Mannoroc; confirma el crédito antes de volver a Smeed.","Wait for the Gizelton Caravan's offer and protect it through Mannoroc Coven; confirm credit before returning to Smeed."},
  [665]={"Protege al profesor Phizzlethorpe en su viaje a la cueva y de regreso.","Protect Professor Phizzlethorpe on the way to the cave and back."},
  [667]={"Defiende a Shakes O'Breen durante el ataque y espera el crédito del evento.","Defend Shakes O'Breen during the attack and wait for event credit."},
  [731]={"Protege a Remtravel mientras busca el fósil; regresa con Hollee después de confirmar el crédito.","Protect Remtravel while he searches for the fossil; return to Hollee after confirming credit."},
  [7845]={"Rescata al anciano Cuernorroto en lo alto de Jintha'alor; no es una visita de entrega simple.","Rescue Elder Torntusk at the top of Jintha'alor; this is not a simple delivery visit."},
  [1141]={"Pesca seis meros de Costa Oscura para Gubber Blump; confirma la cantidad antes de entregar.","Catch six Darkshore Grouper for Gubber Blump; confirm the count before turning in."},
  [1149]={"Sigue la prueba de fe indicada por Dorn dentro del juego y utiliza únicamente la plataforma de la misión. No saltes desde otro lugar.","Follow Dorn's in-game Test of Faith and use only the quest's platform. Do not jump from another location."},
  [1249]={"Reduce a Tapoke Jahn antes de que escape; espera el crédito antes de volver a Mikhail.","Subdue Tapoke Jahn before he escapes; wait for credit before returning to Mikhail."},
  [1447]={"Derrota a Dashel en Ventormenta y comprueba el crédito antes de entregar.","Defeat Dashel in Stormwind and confirm credit before turning in."},
  [2969]={"Usa la llave de bambú para liberar los dracohadas; deben sobrevivir al menos seis y Kindal. El plazo indicado por la misión es de seis minutos.","Use the Bamboo Cage Key to free the sprite darters; at least six and Kindal must survive. The quest states a six-minute limit."},
  [3129]={"Espera junto a Uzer'i hasta que termine de preparar las armas; no hagas otro viaje para este objetivo.","Wait beside Uzer'i until the weapons are ready; no separate trip is needed for this objective."},
  [3377]={"Escucha el relato de Zamael hasta que el diario confirme que puedes entregar.","Listen to Zamael until the quest log confirms the quest is ready to turn in."},
  [3441]={"Escucha el relato de Velarok hasta que el diario confirme el objetivo.","Listen to Velarok's story until the quest log confirms the objective."},
  [3453]={"Espera junto a Velarok mientras fabrica la antorcha; no busques otro objetivo fuera del campamento.","Wait beside Velarok while he prepares the torch; do not look for another objective outside the camp."},
  [3701]={"Examina las reliquias de Thaurissan en las Estepas Ardientes; vuelve al historiador cuando obtengas el crédito.","Examine the Thaurissan Relics in the Burning Steppes; return to the historian after obtaining credit."},
  [3702]={"Escucha la historia de Thaurissan que relata el historiador Archesonus antes de entregar.","Listen to Historian Archesonus recount Thaurissan's history before turning in."},
  [3883]={"Usa el vial de raspado en una pared de la colmena Gorishi, en las cámaras con larvas colgantes, y conserva la muestra.","Use the Scraping Vial on a Gorishi hive wall in the chambers with hanging larvae, and keep the sample."},
  [4290]={"Busca el cadáver de la última presa de Lar'korwi y recoge el trozo de trillanodonte antes de volver a Torwa.","Find the carcass of Lar'korwi's latest kill and collect a Piece of Threshadon Carcass before returning to Torwa."},
  [4291]={"Consigue dos glándulas de feromonas de ravasaurio antes de volver a Torwa.","Collect two Ravasaur Pheromone Glands before returning to Torwa."},
  [4292]={"Usa el contenido de la bolsa de Torwa para invocar a Lar'korwi; derrótalo y conserva su cabeza.","Use the contents of Torwa's Pouch to summon Lar'korwi; defeat him and keep his head."},
  [4507]={"Invoca a la reina Gorishi según las instrucciones de la misión, derrótala y conserva el cerebro para Pestlezugg.","Summon the Gorishi Hive Queen as instructed by the quest, defeat her and keep her brain for Pestlezugg."},
  [4512]={"Llena seis frascos de moco maldito y seis de moco corrupto; comprueba ambas cantidades antes de regresar a Laris.","Fill six cursed ooze jars and six tainted ooze jars; check both counts before returning to Laris."},
  [4513]={"Llena diez frascos de muestra pura; consulta las pistas de Laris si no localizas las muestras.","Fill ten pure sample jars; consult Laris's clues if you cannot locate the samples."},
  [4726]={"Reúne ocho esencias de cría usando el aparato de la misión y conserva el aparato para devolverlo a Tinkee.","Collect eight Broodling Essences using the quest device and keep the device to return to Tinkee."},
  [5561]={"Usa el combinobulador de kodos y lleva cinco kodos domados a Smeed; no los mates y devuelve el aparato.","Use the Kodo Kombobulator and bring five tamed kodos to Smeed; do not kill them and return the device."},
}
local objetivosTextoL18={
  [1013]={"Busca el Libro de Ur en el Castillo de Colmillo Oscuro y llévalo a Bel'dugur.","Find the Book of Ur in Shadowfang Keep and return it to Bel'dugur."},
  [1050]={"Recupera el libro Mitología de los Titanes en la biblioteca del Monasterio Escarlata.","Retrieve Mythology of the Titans in Scarlet Monastery's library."},
  [1102]={"Obtén el corazón de Razorflank para Auld Picopiedra.","Obtain Razorflank's heart for Auld Stonespire."},
  [1107]={"Reúne diez aletas dorsales escamadas (5796); no confundas este objetivo con otras aletas.","Collect ten Encrusted Tail Fins (5796); do not confuse them with other fins."},
  [1109]={"Recoge un montón de guano del Horado (5801) para Faranell.","Collect one pile of Kraul Guano (5801) for Faranell."},
  [1116]={"Consigue diez motas de polvo de sueño de las crías de dragón del Pantano de las Penas.","Collect ten Specks of Dream Dust from dragon whelps in the Swamp of Sorrows."},
  [1135]={"Reúne diez glándulas de veneno de Nido Alto (5809) para Fiora.","Collect ten Highperch Venom Sacs (5809) for Fiora."},
  [1139]={"Recupera la tablilla de Voluntad (5824) y devuélvela a Belgrum.","Recover the Tablet of Will (5824) and return it to Belgrum."},
  [1199]={"Reúne diez colgantes del Crepúsculo (5879).","Collect ten Twilight Pendants (5879)."},
  [1244]={"Recupera el expediente Defias (5947) antes de regresar con Backus.","Recover the Defias Docket (5947) before returning to Backus."},
  [1258]={"Recoge doce patas de reptador prístinas (5938).","Collect twelve Pristine Crawler Legs (5938)."},
  [1360]={"Busca el cofre de Krom en la sala común norte de Uldaman; recupera su posesión.","Find Krom's chest in Uldaman's North Common Hall and retrieve his possession."},
  [1398]={"Recoge ocho trozos de madera a la deriva secada al sol (6146).","Collect eight pieces of Sundried Driftwood (6146)."},
  [1421]={"Localiza el cofre de la caravana en el Santuario de Fallow y recupera los reactivos (6170).","Find the caravan chest in Fallow Sanctuary and recover the reagents (6170)."},
  [1446]={"Obtén la cabeza de Jammal'an (6212) para el exiliado Atal'ai.","Obtain Jammal'an's head (6212) for the Atal'ai Exile."},
  [1475]={"Reúne diez tablillas Atal'ai (6288) para Brohann.","Collect ten Atal'ai Tablets (6288) for Brohann."},
  [197]={"Derrota a Tethis, el raptor de Vega de Tuercespina; comprueba el objeto de misión (3877).","Defeat Tethis in Stranglethorn and check the quest item (3877)."},
  [204]={"Reúne siete remedios de la jungla y un extracto de helecho venenoso (2633/2634).","Collect seven Jungle Remedies and one Venom Fern Extract (2633/2634)."},
  [2040]={"Recupera el mecanismo de Gnoam (7365) en Minas de la Muerte.","Retrieve Gnoam's mechanism (7365) in the Deadmines."},
  [205]={"Consigue cuatro fetiches de los Machacacráneos (2466).","Collect four Skullsplitter Fetishes (2466)."},
  [206]={"Recupera el Ojo de la Mente (3616) para el hermano Nimetz.","Recover the Mind's Eye (3616) for Brother Nimetz."},
  [207]={"Recupera las cuatro leyendas de las tablillas (2005–2008); verifica cada objeto por separado.","Recover the four tablet legends (2005–2008); check each item separately."},
  [2641]={"Busca la planta Violet Tragan (8526) para Roxio en Gadgetzan.","Find the Violet Tragan (8526) for Sprinkle in Gadgetzan."},
  [2768]={"En Zul'Farrak consigue el Cetro Divinomático (8548); no salgas sin comprobar el diario.","Obtain the Divino-matic Rod (8548) in Zul'Farrak; check the quest log before leaving."},
  [277]={"Reúne nueve pedernales toscos (2611) para Rethiel.","Collect nine Crude Flints (2611) for Rethiel."},
  [2770]={"Obtén la escama electrificada de Gahz'rilla (8707) en Zul'Farrak; confirma la invocación con tu grupo.","Obtain Gahz'rilla's Electrified Scale (8707) in Zul'Farrak; confirm summoning with your group."},
  [2841]={"En Gnomeregan recupera los planos (9153) y la combinación de la caja fuerte (9299); comprueba ambos.","Recover the Rig Blueprints (9153) and safe combination (9299) in Gnomeregan; check both."},
  [2846]={"Recupera la Tiara de la Profundidad (9234) en Zul'Farrak.","Retrieve the Tiara of the Deep (9234) in Zul'Farrak."},
  [2865]={"Después del encargo de Tran'rek, consigue cinco caparazones intactos de escarabajo (9238) en Zul'Farrak.","After Tran'rek's referral, collect five Uncracked Scarab Shells (9238) in Zul'Farrak."},
  [2922]={"Recupera el núcleo de memoria de Techrobot (9277) en los túneles de acceso a Gnomeregan, antes del portal de instancia.","Recover Techbot's Memory Core (9277) in Gnomeregan's entrance tunnels, before the instance portal."},
  [2924]={"Reúne doce esencias artificiales (9278) en Gnomeregan.","Collect twelve Essential Artificials (9278) in Gnomeregan."},
  [2928]={"Reúne veinticuatro vísceras robomecánicas (9309) de robots de Gnomeregan.","Collect twenty-four Robo-mechanical Guts (9309) from Gnomeregan robots."},
  [2930]={"Consigue una tarjeta blanca en los túneles y usa el terminal 3005-A antes de entrar; continúa la secuencia hasta el 3005-D para conseguir la tarjeta prismática (9316).","Obtain a white card in the tunnels and use terminal 3005-A before entering; follow the sequence through 3005-D to obtain the Prismatic Punch Card (9316)."},
  [304]={"Derrota a Balgaras y recoge su oreja (3639).","Defeat Balgaras and collect his ear (3639)."},
  [3042]={"Reúne veinte viales de temple trol (9523) en Zul'Farrak.","Collect twenty Vials of Troll Temper (9523) in Zul'Farrak."},
  [3161]={"Recoge treinta adornos Gahz'ridianos (8443); conserva el objeto de misión 9978 mientras los buscas.","Collect thirty Gahz'ridian Ornaments (8443); retain quest item 9978 while searching."},
  [335]={"Consigue una lágrima de Tilloa en Villa Oscura y una raíz de Musquash en los Humedales; aprovecha visitas previstas.","Collect a Tear of Tilloa in Darkshire and a Musquash Root in the Wetlands; use planned visits."},
  [3444]={"Recupera el círculo de piedras (10556) en el taller de Marvon en Trinquete.","Retrieve the Stone Circle (10556) from Marvon's workshop in Ratchet."},
  [3527]={"Recupera las dos tablillas de Mosh'aru (10660 y 10661) en Zul'Farrak.","Recover both Mosh'aru Tablets (10660 and 10661) in Zul'Farrak."},
  [3601]={"Busca la brújula, la mira, el pollo disecado y el Wizzlegoober de Kim'jael en el campamento thalassiano.","Search the Thalassian Base Camp for Kim'jael's compass, scope, stuffed chicken and Wizzlegoober."},
  [3661]={"Reúne quince plumas de lechúcico salvaje en Tierras del Interior.","Collect fifteen Wildkin Feathers in the Hinterlands."},
  [377]={"En Las Mazmorras de Ventormenta, recoge la mano de Dextren Ward (3628).","In the Stockade, collect Dextren Ward's hand (3628)."},
  [386]={"En Las Mazmorras de Ventormenta, recupera la cabeza de Targorr (3630).","In the Stockade, recover Targorr's head (3630)."},
  [388]={"Reúne diez pañuelos de lana roja (2909) en Las Mazmorras de Ventormenta.","Collect ten Red Wool Bandanas (2909) in the Stockade."},
  [3881]={"Recupera la caja de alimentos y el equipo de investigación (11113 y 11112); comprueba ambos.","Recover the food crate and research equipment (11113 and 11112); check both."},
  [3791]={"Reúne diez mañagranas (11040). Conserva la bolsa perenne; no presupongas un rendimiento fijo del cultivo.","Collect ten Morrowgrain (11040). Keep the Evergreen Pouch; do not assume a fixed cultivation yield."},
  [4729]={"Usa la jaula de Kibler sobre un cachorro de huargo Hacha de Sangre en Cumbre de Roca Negra; no lo mates.","Use Kibler's cage on a Bloodaxe Worg Pup in Blackrock Spire; do not kill it."},
  [4862]={"Recoge quince huevos de araña (12530) cerca de las arañas de Cumbre de Roca Negra.","Collect fifteen Spire Spider Eggs (12530) near spiders in Blackrock Spire."},
  [4972]={"Busca cinco relojes de Andorhal (12638) en cajas cerradas entre las ruinas.","Search lockboxes among Andorhal's ruins for five watches (12638)."},
  [512]={"Reúne siete anillos de sello de Alterac (3505).","Collect seven Alterac Signet Rings (3505)."},
  [5154]={"Recupera las Crónicas de Villa Darrow (12900) para Cromi.","Recover the Annals of Darrowshire (12900) for Chromie."},
  [559]={"Reúne diez cabezas de múrloc en la Costa Occidental para Farren.","Collect ten Murloc Heads along the Western Strand for Farren."},
  [576]={"Recupera el ojo de Dizzy (3897) de los bucaneros Velasangre.","Recover Dizzy's eye (3897) from Bloodsail Buccaneers."},
  [587]={"Reúne quince porciones de tabaco rapé (3910).","Collect fifteen shares of Snuff (3910)."},
  [609]={"Consigue el pie de Maury, el catalejo de Jon-Jon y el anillo de Chucky (3924–3926).","Collect Maury's foot, Jon-Jon's spyglass and Chucky's ring (3924–3926)."},
  [610]={"Recoge el arma de Catelyn (4027) de Duncan el Guapo.","Collect Catelyn's weapon (4027) from Pretty Boy Duncan."},
  [621]={"Reúne doce muestras de mezcla de Zanzil (4016).","Collect twelve samples of Zanzil's Mixture (4016)."},
  [4496]={"Consigue una glándula aromática Gorishi y cinco tierras de Un'Goro; son objetivos distintos.","Collect one Gorishi Scent Gland and five Un'Goro Soil; they are separate objectives."},
  [4504]={"Reúne doce muestras de alquitrán superpegajoso (11834).","Collect twelve samples of Super Sticky Tar (11834)."},
}
local function textoObjetivoL17(p,v,a,esOficial,tabla,marca)
  local dato=a and (tabla or objetivosTextoL17)[a.q]
  if not dato or a.a~="A" or v.wp~=p.wp or actual()~=p or p.comprobar or p.viaje or p.meta or not p.nivel
    or esOficial==false or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or not estadoPendienteL11(a.q) or not sinMarcasL13(p,a.q) then return v,esOficial end
  local m=GL.MapaUnidadR14()
  if not m then return v,esOficial end
  local cerca=false
  for _,w in ipairs(p.wp) do if w.m==m then cerca=true end end
  if not cerca then return v,esOficial end
  if esOficial==nil then esOficial=oficial() end
  if not esOficial then return v,esOficial end
  local salida=copiar(v);salida[marca or "textoL17"]=true;salida.t=(v.t or "").." "..dato[GL.ingles and 2 or 1]
  return salida,esOficial
end

-- L20: las dos reputaciones de Desolace son rivales, no una agrupación de farmeo.
-- Aviso consultivo antes de aceptar y mientras se esté completando el objetivo.
local clanesL20={[1367]="Magram",[1385]="Magram",[1368]="Gelkis",[1382]="Gelkis"}
local function avisoClanL20(p,v,a,esOficial)
  local clan=a and clanesL20[a.q]
  if not clan or a.a~="A" or v.wp~=p.wp or actual()~=p or p.comprobar or p.viaje or p.meta or not p.nivel
    or esOficial==false or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or GL.MapaUnidadR14()~=1443 or not sinMarcasL13(p,a.q) then return v,esOficial end
  local activa=GL.MisionEnDiario(a.q)
  if GL.HistorialRequisitoR37(a.q)~=false or GL.MisionFallidaR51(a.q)==true
    or (activa~=true and activa~=false) or (activa==true and not estadoPendienteL11(a.q))
    or (activa==false and GL.PuedeAceptarRuta(a.q)~=true) then return v,esOficial end
  if esOficial==nil then esOficial=oficial() end
  if not esOficial then return v,esOficial end
  local rival=clan=="Magram" and "Gelkis" or "Magram"
  local texto=GL.ingles and ("Choose one centaur clan before proceeding. Reach Friendly with "..clan.."; raising it lowers "..rival.." reputation. Do not treat the two rival quests as a shared farming run.")
    or ("Elige un clan centauro antes de continuar. Alcanza Amistoso con "..clan.."; al subir esa reputación pierdes la de "..rival..". No agrupes el farmeo de las dos misiones rivales.")
  local salida=copiar(v);salida.clanL20=true;salida.t=(v.t or "").." "..texto;return salida,esOficial
end

-- L24: objetivos contrastados por ID, sin añadir destinos ni crédito.
local objetivosTextoL24={
  [3909]={"Habla con Gregan Brebajes en el norte de Feralas para conseguir el elixir de Videre; llévalo a Donova.","Speak with Gregan Brewspewer in northern Feralas to obtain the Videre Elixir; take it to Donova."},
  [4022]={"Muestra a Cyrus la muda del Vuelo Negro (10575) recibida de Velarok.","Show Cyrus the Black Dragonflight Molt (10575) received from Velarok."},
  [4023]={"Muestra a Cyrus la prueba de tu valía (10575); esta vía es alternativa a 4022.","Show Cyrus proof of your worth (10575); this route is an alternative to 4022."},
  [4123]={"Recupera el Corazón de la Montaña (11309) de la cámara acorazada en Profundidades de Roca Negra.","Recover the Heart of the Mountain (11309) from the vault in Blackrock Depths."},
  [4136]={"Consigue la cabeza de Ribbly (11313) en Profundidades de Roca Negra.","Obtain Ribbly's Head (11313) in Blackrock Depths."},
  [4285]={"Localiza el pilón de cristal del norte de Un'Goro y comprueba el crédito.","Find the Northern Crystal Pylon in Un'Goro and check quest credit."},
  [4286]={"Recoge veinte riñoneras Hierro Negro (11468) de los enanos de la instancia.","Collect twenty Dark Iron Fanny Packs (11468) from dwarves inside the instance."},
  [4287]={"Localiza el pilón de cristal del este de Un'Goro y comprueba el crédito.","Find the Eastern Crystal Pylon in Un'Goro and check quest credit."},
  [4288]={"Localiza el pilón de cristal del oeste de Un'Goro y comprueba el crédito.","Find the Western Crystal Pylon in Un'Goro and check quest credit."},
  [4297]={"Consigue cinco costados de acechador Crinargenta (11472) en Tierras del Interior.","Collect five Silvermane Stalker Flanks (11472) in the Hinterlands."},
  [4763]={"Llena el cuenco en el pozo lunar de Auberdine. Reúne fruta, nuez y grano de los campamentos Bosque Negro, mezcla el cuenco y colócalo junto a la hoguera próxima al río. Derrota al corruptor y recupera el talismán.","Fill the bowl at the Auberdine moonwell. Collect fruit, nut and grain from the Blackwood camps, mix the bowl and place it by the bonfire near the river. Defeat the corruptor and recover the talisman."},
  [543]={"Busca a Grel'borg el Avaro en las ruinas de Alterac y recupera la tiara (3684).","Find Grel'borg the Miser in the Ruins of Alterac and retrieve the tiara (3684)."},
  [5501]={"Recoge diez huesos de kodo en el cementerio de kodos (13703).","Collect ten Kodo Bones at the Kodo Graveyard (13703)."},
  [578]={"Localiza la isla encantada al noroeste de Bahía del Botín; comprueba el crédito de exploración.","Locate the haunted island northwest of Booty Bay; check exploration credit."},
  [5781]={"Recupera el martillo de Taelan (14613) en la Cripta del extremo sur de las Tierras de la Peste del Este.","Retrieve Taelan's Hammer (14613) at the Undercroft in southern Eastern Plaguelands."},
  [5845]={"Recupera el símbolo del honor perdido (14625) en Northdale, al noreste de las Tierras de la Peste del Este.","Retrieve the Symbol of Lost Honor (14625) in Northdale, northeastern Eastern Plaguelands."},
  [601]={"Reúne seis brazales de elemental de agua (3923) de los elementales de la isla.","Collect six Water Elemental Bracers (3923) from the island's elementals."},
  [6027]={"Recupera el Libro de los Ancestros (15803); conserva el objeto de misión suministrado (15766).","Recover the Book of the Ancients (15803); keep the supplied quest item (15766)."},
  [613]={"Recupera la llave de Maury (3930) y llévala a MacKinley.","Retrieve Maury's Key (3930) and take it to MacKinley."},
  [658]={"Busca a la mensajera Renegada y recupera su carpeta sellada (4482).","Find the Forsaken Courier and retrieve her Sealed Folder (4482)."},
  [682]={"Recoge siete insignias de Stromgarde (4506) de los miembros del Sindicato.","Collect seven Stromgarde Badges (4506) from Syndicate members."},
  [6921]={"Recupera el núcleo de las profundidades (16762) y llévalo a Je'neu.","Recover the Fathom Core (16762) and take it to Je'neu."},
  [693]={"Recupera la varita de invocación de Trelane (4525) para Skuerto.","Recover Trelane's Wand of Invocation (4525) for Skuerto."},
  [709]={"Recupera la tablilla de Ryun'eh (4631) para Theldurin.","Recover the Tablet of Ryun'eh (4631) for Theldurin."},
  [718]={"Busca la caja de suministros (4629) para Sigrun.","Find the Supply Crate (4629) for Sigrun."},
  [735]={"Consigue la estrella de Xil'yeh de Grel'borg, la mano de Dagun y el corazón del legado (4646/4641/4644); son tres objetivos distintos.","Obtain the Star of Xil'yeh from Grel'borg, the Hand of Dagun and the Legacy Heart (4646/4641/4644); these are three distinct objectives."},
  [7722]={"Busca los planos secretos del flujo ardiente (18922) en la Fosa de Escoria de la Caldera.","Find the Secret Plans: Fiery Flux (18922) in the Cauldron's Slag Pit."},
  [8282]={"Recupera la cartera de Noggle (20379) en las montañas del sur de Silithus.","Recover Noggle's Satchel (20379) in the mountains of southern Silithus."},
  [8461]={"Derrota seis vigilantes, seis vengadores y seis chamanes Muertobosque (7156/7157/7158). Comprueba los tres recuentos.","Defeat six Deadwood Den Watchers, six Avengers and six Shamans (7156/7157/7158). Check all three counters."},
  [8551]={"Recupera el cofre de Smotts (3932) del gigante Gorlash (1492).","Recover Smotts' Chest (3932) from the giant Gorlash (1492)."},
  [971]={"Recupera el manuscrito de Lorgalis (5359) y llévalo a Gerrig en Forjaz.","Recover the Lorgalis Manuscript (5359) and take it to Gerrig in Ironforge."},
  [978]={"Recoge diez plumas tocadas por la luna (12383) en Cuna del Invierno.","Collect ten Moontouched Feathers (12383) in Winterspring."},
  [992]={"Usa el aparato de zahorí vacío junto al agua de Vigilancia del Dolor de Arena y conserva el aparato lleno (8585).","Use the untapped dowsing widget by the pool at Sandsorrow Watch and keep the tapped widget (8585)."},
}
-- L24: dos objetivos de botín del mismo NPC.
-- No altera el orden guardado ni propone viajar a otra capital para aceptar.
local function salidaL24(p,v,a,esOficial)
  if not a or v.wp~=p.wp or actual()~=p or p.comprobar or p.viaje or p.meta or not p.nivel
    or esOficial==false or GL.RUTA.faccion~="Alliance" or GuiaAventureroDB.estiloRuta=="rapida"
    or GuiaAventureroDB.paradaRutaR17==false or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14()
    or (InCombatLockdown and InCombatLockdown()) or GL.ProteccionUrgenteR51(p) then return v,esOficial end
  local m=GL.MapaUnidadR14();local texto
  if (a.q==543 or a.q==735) and (m==1416 or m==a.m) then
    local otro=a.q==543 and 735 or 543;local par=localizar(GL.RUTA,otro)
    if par and sinMarcasL13(p,a.q) and sinMarcasL13(par,otro) and estadoPendienteL11(a.q) and estadoPendienteL11(otro) then
      texto=GL.ingles and "Grel'borg (2417) is a source for both the tiara (3684) and the star (4646); check both pending quests on the same outing. The hand and heart are separate." or "Grel'borg (2417) puede soltar la tiara (3684) y la estrella (4646); comprueba ambas misiones en la misma salida. La mano y el corazón se consiguen aparte."
    end
  end
  if not texto then return v,esOficial end
  if esOficial==nil then esOficial=oficial() end
  if not esOficial then return v,esOficial end
  local salida=copiar(v);salida.salidaL24=true;salida.t=(v.t or "").." "..texto;return salida,esOficial
end

local objetivosTextoL25={
  [1252]={"Conserva la insignia de Reethe (5950) para Vimes en Theramore.","Keep Reethe's Badge (5950) for Vimes in Theramore."},
  [1253]={"Lleva el escudo ennegrecido (5919) a Vimes en Theramore.","Take the blackened shield (5919) to Vimes in Theramore."},
  [1284]={"Investiga las huellas junto a la posada en ruinas e informa a Vimes en Theramore.","Inspect the tracks beside the ruined inn and report to Vimes in Theramore."},
  [1301]={"Habla con Vincent Hyal en el Puerto de Menethil.","Speak with Vincent Hyal at Menethil Harbor."},
  [1364]={"Recupera los ensayos de Khadgar (6065) y llévalos al vigilante Mahar Ba en Nethergarde.","Retrieve Khadgar's essays (6065) for Watcher Mahar Ba at Nethergarde."},
  [1436]={"Informa a Keldran en Orgrimmar; conserva los requisitos de la cadena.","Report to Keldran in Orgrimmar; respect the quest chain requirements."},
  [248]={"Sube a la torre intacta junto a Stonewatch y coloca el glifo de Azora en el recipiente indicado.","Climb the intact tower beside Stonewatch and place the Glyph of Azora in the indicated container."},
  [2942]={"Conserva la piedra resplandeciente y el bastón de Equinex para Troyas en el Bastión Plumaluna.","Keep the sparkling stone and Equinex stave for Troyas at Feathermoon."},
  [3372]={"Recupera el artefacto misterioso (10442) de los idólatras del Martillo Crepuscular y llévalo al altar de Suntara.","Recover the mysterious artifact (10442) from Twilight's Hammer idolaters and take it to the Suntara altar."},
  [347]={"Reúne cinco cargas de mineral de Rethban (2798) para el hermano Paxton.","Collect five loads of Rethban Ore (2798) for Brother Paxton."},
  [3821]={"Busca a Sha'ni Colminilludo en las Estepas Ardientes; no des por hecho un punto fijo de aparición.","Search the Burning Steppes for Sha'ni Proudtusk; do not assume a fixed spawn point."},
  [3822]={"Busca a Krom'Grul en las cuevas y minas de Roca Machacamiedo. Recupera el aro de Sha'ni (11058).","Search Dreadmaul Rock's caves and mines for Krom'Grul and retrieve Sha'ni's nose ring (11058)."},
  [3845]={"Examina el paquete y conserva las tres pertenencias (11104, 11105, 11106) para su dueño.","Inspect the pack and keep all three belongings (11104, 11105, 11106) for their owner."},
  [4143]={"Consigue cinco muestras de bruma Atal'ai (11318) y entrégalas a Muigin en Un'Goro.","Collect five Atal'ai Haze samples (11318) for Muigin in Un'Goro."},
  [474]={"Derrota al jefe Nek'rosh y conserva su cabeza (3625) para el capitán Puñorrecio.","Defeat Chieftain Nek'rosh and keep his head (3625) for Captain Stoutfist."},
  [510]={"Lleva los documentos de planificación (3718) al magistrado Maleb en Costasur.","Take the plans (3718) to Magistrate Maleb in Southshore."},
  [511]={"Lleva la carta cifrada (3521) al maestro de conocimiento Dibbs en Costasur.","Take the encrypted letter (3521) to Loremaster Dibbs in Southshore."},
  [5153]={"Conserva el anillo de boda de Joseph (12894) hasta hablar con Cromi.","Keep Joseph's wedding ring (12894) until speaking with Chromie."},
  [595]={"Busca la ensenada al norte de Bahía del Botín que indica Crazz y comprueba el diario.","Search the cove north of Booty Bay indicated by Crazz and check the quest log."},
  [606]={"Reúne cinco menudillos de Mistvale (3919) para Trémulo en Bahía del Botín.","Collect five Mistvale Giblets (3919) for Shaky in Booty Bay."},
  [611]={"Usa el arma de Catelyn sobre el altar de las mareas, derrota a Gazban y conserva tanto el arma como la piedra para Revilgaz.","Use Catelyn's Blade on the Altar of the Tides, defeat Gazban and keep both the blade and the stone for Revilgaz."},
  [6132]={"Escolta a Melizza hasta completar el evento y después informa a Hornizz en el cementerio de kodos.","Escort Melizza until the event is complete, then report to Hornizz at the Kodo Graveyard."},
  [645]={"Recupera Trol'kalar de la tumba de Trollbane en Stromgarde.","Retrieve Trol'kalar from Trollbane's tomb in Stromgarde."},
  [687]={"Localiza a Theldurin el perdido y conserva la ruta de tu propia facción.","Find Theldurin the Lost and follow your own faction's route."},
  [694]={"Recupera el ágata azur (4527) para el aprendiz Kryten en Refugio de la Zaga.","Retrieve the Azure Agate (4527) for Apprentice Kryten at Refuge Pointe."},
  [721]={"Busca a Hammertoe Grez en Uldaman; comprueba el acceso de la instancia antes de avanzar.","Find Hammertoe Grez in Uldaman; check the instance access before proceeding."},
  [723]={"Lleva el amuleto de Hammertoe (4635) al prospector Ryedol en Tierras Inhóspitas.","Take Hammertoe's amulet (4635) to Prospector Ryedol in the Badlands."},
  [762]={"Derrota al embajador Infernus en la fortaleza de Angor y lleva la prueba (4621) a Belgrum en Forjaz.","Defeat Ambassador Infernus in Angor Fortress and bring proof (4621) to Belgrum in Ironforge."},
  [1160]={"Recupera el libro sobre los orígenes de la amenaza de los no-muertos (5861) para Parqual en Entrañas.","Retrieve the book on the beginnings of the undead threat (5861) for Parqual in Undercity."},
}

-- L34: fuentes compartidas de botin. Avisos exclusivamente consultivos.
local gruposL34={
  {a=203,b=204,m=1434,es="Los luchadores de la jungla de Kurzen (937) cuentan para 203 y pueden soltar remedios de jungla para 204; el extracto de helecho se recoge aparte.",en="Kurzen Jungle Fighters (937) count for 203 and can drop Jungle Remedies for 204; the Venom Fern Extract is collected separately."},
  {a=8365,b=8366,m=1446,es="Los cuatro tipos de piratas del Mar del Sur de 8366 pueden soltar sombreros para 8365; comprueba el diario de ambas misiones.",en="The four Southsea pirate types in 8366 can drop hats for 8365; check both quest logs."},
  {a=8365,b=2875,m=1446,es="Andre Barbafuego (7883) puede proporcionar su cabeza y un sombrero de pirata; comprueba ambos objetivos sin dar por seguro el botín.",en="Andre Firebeard (7883) can provide his head and a pirate hat; check both objectives without assuming a guaranteed drop."},
  {a=3882,b=4503,m=1449,es="Los diemetradones (9162, 9163, 9164) pueden proporcionar huesos y escamas de diemetradón. Las escamas de pterrordáctilo se consiguen aparte.",en="Diemetradons (9162, 9163, 9164) can drop bones and diemetradon scales. Pterrordax scales are obtained separately."},
  {a=4501,b=4503,m=1449,es="Los pterrordáctilos de 4501 (9166, 9167) pueden soltar escamas de pterrordáctilo para 4503; las de diemetradón se consiguen aparte.",en="The pterrordax in 4501 (9166, 9167) can drop pterrordax scales for 4503; diemetradon scales are obtained separately."},
}
local porIdL34={}
for _,g in ipairs(gruposL34) do
  for _,q in ipairs({g.a,g.b}) do
    porIdL34[q]=porIdL34[q] or {};porIdL34[q][#porIdL34[q]+1]=g
  end
end
-- Solo se indexan los destinos de las misiones acreditadas. La tabla se
-- descarta al cambiar el arbol oficial, no se almacena en SavedVariables.
local arbolL34,indiceL34
local function destinosL34(r,q,m)
  if arbolL34~=r.secciones then
    arbolL34=r.secciones;indiceL34={}
    for _,sec in ipairs(r.secciones) do for _,paso in ipairs(sec.pasos or {}) do
      for _,w in ipairs(paso.wp or {}) do
        if porIdL34[w.q] then
          local lista=indiceL34[w.q] or {};indiceL34[w.q]=lista;lista[#lista+1]=w
        end
      end
    end end
  end
  local lista=indiceL34[q]
  if not lista then return false end
  local a,t=0,0
  for _,w in ipairs(lista) do
    if w.alternativa or w.m~=m or marcado(w) or type(w.x)~="number" or type(w.y)~="number"
      or not (w.x>0 and w.x<100 and w.y>0 and w.y<100) then return false end
    if w.a=="A" then a=a+1 elseif w.a=="T" then t=t+1 elseif w.a~="C" then return false end
  end
  return a==1 and t==1
end
local function avisoCompartidoL34(p,v,w,esOficial)
  if not w or not porIdL34[w.q] or (w.a~="A" and w.a~="C") or p.wp~=v.wp or actual()~=p
    or p.comprobar or p.viaje or p.meta or not p.nivel or esOficial==false
    or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown()) then return v,esOficial end
  local r=GL.RUTA
  if not r or r.propia or not r.inicio or (r.id~="alianza" and r.id~="horda") then return v,esOficial end
  local n,m=GL.NivelJugadorR14(),GL.MapaUnidadR14()
  if type(n)~="number" or n>=60 or not m or m~=w.m or GL.ProteccionUrgenteR51(p) then return v,esOficial end
  if not estadoPendienteL11(w.q) then return v,esOficial end
  local textos={}
  local validoActual
  for _,g in ipairs(porIdL34[w.q]) do
    local q=g.a==w.q and g.b or g.a
    if m==g.m and estadoPendienteL11(q) then
      -- Solo durante esta proyeccion: una nueva vista vuelve a leer las marcas.
      if validoActual==nil then validoActual=destinosL34(r,w.q,m) end
      if validoActual and destinosL34(r,q,m) then
        textos[#textos+1]=GL.ingles and g.en or g.es
      end
    end
  end
  if #textos==0 then return v,esOficial end
  local salida=copiar(v);salida.grupoL34=true
  salida.t=(v.t or "")..(GL.ingles and " Shared enemies: " or " Enemigos compartidos: ")..table.concat(textos," ")
  return salida,true
end

-- L39: dos grupos de entregas directas con recogida cercana acreditada.
-- No altera ruta, destinos, diario ni guardados; el servidor decide la oferta.
local entregasL39={
  {ids={1252,1253,1284},mA=1445,mT=1445,es="Posada del Descanso Sombrío / Theramore",en="Shady Rest Inn / Theramore",puntos={
    [1252]={29.8,48.2,68.2,48.6,1259},[1253]={29.6,48.6,68.2,48.6,1319},[1284]={29.7,47.6,68.2,48.6}}},
  {ids={510,511},mA=1416,mT=1424,es="Documentos del Sindicato / Costasur",en="Syndicate Documents / Southshore",puntos={
    [510]={58.3,67.9,48.1,59.1,512},[511]={58.3,67.9,50.6,57.1,514}}},
}
local entregaPorIdL39={}
for _,g in ipairs(entregasL39) do for _,q in ipairs(g.ids) do entregaPorIdL39[q]=g end end
local function parEntregaL39(p,q,g)
  if not p or not p.extra or p.comprobar or p.viaje or p.meta or not p.wp or #p.wp~=2 then return false end
  local a,t,d=p.wp[1],p.wp[2],g.puntos[q]
  return a.q==q and t.q==q and a.a=="A" and t.a=="T" and a.m==g.mA and t.m==g.mT
    and a.x==d[1] and a.y==d[2] and t.x==d[3] and t.y==d[4]
    and not a.alternativa and not t.alternativa and not marcado(a) and not marcado(t)
end
local function estadoEntregaL39(q,g)
  if GL.HistorialRequisitoR37(q)~=false then return nil end
  local a=GL.MisionEnDiario(q)
  if a==true then
    if GL.MisionFallidaR51(q)~=false then return nil end
    local c=GL.ConsultarMisionR14(C_QuestLog and C_QuestLog.IsComplete,q)
    if c==true then return "lista" elseif c==false then return "activa" end
  elseif a==false and GL.PuedeAceptarRuta(q)==true then
    local posterior=g.puntos[q][5]
    -- Las continuaciones documentadas no son alternativas de recogida.
    if posterior and (GL.HistorialRequisitoR37(posterior)~=false or GL.MisionEnDiario(posterior)~=false) then return nil end
    return "oferta"
  end
end
local function avisoEntregaL39(p,v,a,esOficial)
  local g=a and entregaPorIdL39[a.q]
  if not g or a.a~="A" or v.wp~=p.wp or esOficial==false or not GL.RUTA or GL.RUTA.faccion~="Alliance"
    or actual()~=p or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or not parEntregaL39(p,a.q,g) then return v,esOficial end
  if esOficial==nil then esOficial=oficial() end
  local n=GL.NivelJugadorR14()
  if not esOficial or type(n)~="number" or n>=60 then return v,esOficial end
  local m,x,y=GL.PosicionJugador()
  if m~=GL.MapaUnidadR14() or type(x)~="number" or type(y)~="number" or x<=0 or x>=1 or y<=0 or y>=1 then return v,esOficial end
  local pos={x=x*100,y=y*100};local t=p.wp[2]
  local estado=estadoEntregaL39(a.q,g)
  if not estado then return v,esOficial end
  local recoger=m==g.mA and distancia(pos,a)<=1.5
  local entregar=estado=="lista" and m==g.mT and distancia(pos,t)<=1.5
  if not recoger and not entregar then return v,esOficial end
  local h=recoger and espacio()
  local cupo=type(h)=="number" and h==h and math.max(0,math.floor(h)-(estado=="oferta" and 2 or 1)) or 0
  local recogidas,listas={},{}
  for _,q in ipairs(g.ids) do if q~=a.q then
    local otra=localizar(GL.RUTA,q)
    if parEntregaL39(otra,q,g) then
      local e=estadoEntregaL39(q,g)
      if recoger and e=="oferta" and cupo>0 and distancia(pos,otra.wp[1])<=1.5 and GL.DestinoHecho(otra.wp[1])==false then
        recogidas[#recogidas+1]="#"..q;cupo=cupo-1
      elseif entregar and e=="lista" and distancia(t,otra.wp[2])<=4 then
        listas[#listas+1]="#"..q
      end
    end
  end end
  if #recogidas==0 and #listas==0 then return v,esOficial end
  local s=copiar(v);s.entregasL39=true
  s.t=(v.t or "").." "..(GL.ingles and g.en or g.es).."."
  if #recogidas>0 then s.t=s.t..(GL.ingles and " Nearby pickups, only if offered: " or " Recogidas cercanas, solo si se ofrecen: ")..table.concat(recogidas,", ").."." end
  if #listas>0 then s.t=s.t..(GL.ingles and " Other quests ready to turn in on this visit: " or " Otras misiones listas para entregar en esta visita: ")..table.concat(listas,", ").."." end
  return s,esOficial
end

-- L40: referencias documentales de un único objeto. No modificar A/T ni el árbol estático.
local objetosL40={
  [1244]={1431,74.8,44.2,74.8,44.2,23.92,72.07,5947,"Bosque del Ocaso","Caja fuerte de los Defias en la granja de Addle","Defias Strongbox at Addle's Stead"},
  [1421]={1435,26.7,59.8,26.7,59.8,64.46,18.3,6170,"Pantano de las Penas","Cofre de la caravana en el Santuario de Fallow","Caravan chest at Fallow Sanctuary"},
  [718]={1418,53.8,43.3,53.8,43.3,66.92,23.45,4629,"Tierras Inhóspitas","Caja de suministros de excavación en Campamento Kosh","Excavation Supply Crate at Camp Kosh"},
  [5153]={1422,49.2,78.6,39.5,66.8,49.7,76.76,12894,"Tierras de la Peste del Oeste","Monumento de Joseph Redpath; recoge el anillo","Joseph Redpath's Monument; recover the ring"},
  [5845]={1423,5.2,35.6,5.2,35.6,62.53,26.81,14625,"Tierras de la Peste del Este","Símbolo del honor perdido en Northdale","Symbol of Lost Honor at Northdale"},
  [7722]={1427,38.8,28.5,38.8,28.5,40.45,35.74,18922,"La Garganta de Fuego","Planos del fluido ardiente detrás de Maltorius, en la Fosa de Escoria; busca el acceso","Fiery Flux plans behind Maltorius in the Slag Pit; find the entrance"},
}
local function objetivoL40(p,v,a,esOficial)
  local d=a and objetosL40[a.q]
  if not d or GL.RUTA.faccion~="Alliance" or actual()~=p or v.wp~=p.wp or a.a~="A"
    or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or type(GL.PersonajeVivoR14)~="function" or not GL.PersonajeVivoR14()
    or (InCombatLockdown and InCombatLockdown()) or GL.ProteccionUrgenteR51(p)
    or GL.MapaUnidadR14()~=d[1] or not valida(p,a.q,d[1],2) then return v,esOficial end
  local n=GL.NivelJugadorR14()
  if type(n)~="number" or n>=60 or not estadoPendienteL11(a.q) or GL.MisionFallidaR51(a.q)~=false
    or a.x~=d[2] or a.y~=d[3] or p.wp[2].x~=d[4] or p.wp[2].y~=d[5]
    or cantidadR65(d[8])~=0 then return v,esOficial end
  if esOficial==nil then esOficial=oficial() end
  if not esOficial then return v,esOficial end
  local w=destinoR65(a.q,d[1],d[9],d[6],d[7],d[10],d[11],d[8]);w.objetivoCantidadR23=1
  if marcado(w) then return v,esOficial end
  local salida=copiar(v);salida.wp={a,w,p.wp[2]};salida.objetoL40=true
  salida.t=(v.t or "").." "..(GL.ingles and d[11]..". Reference location; check the quest log before turning in." or d[10]..". Punto de referencia; comprueba el diario antes de entregar.")
  return salida,esOficial
end

-- L41: objetivo separado de la entrega; nunca cambiar el destino T original.
local function municionL41(p,v,w)
  if not w or w.q~=5541 or w.a~="T" or w.m~=1426 or w.x~=40.7 or w.y~=65.1
    or #p.wp~=1 or v.wp~=p.wp or actual()~=p or GL.RUTA.faccion~="Alliance"
    or p.extra or p.comprobar or p.viaje or w.alternativa or marcado(w)
    or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or GL.MapaUnidadR14()~=1426 or not oficial()
    or not estadoPendienteL11(5541) or GL.MisionFallidaR51(5541)~=false
    or cantidadR65(13850)~=0 then return v end
  local n=GL.NivelJugadorR14()
  if type(n)~="number" or n>=60 then return v end
  local c=destinoR65(5541,1426,"Dun Morogh",44.13,56.95,"Caja de municiones; recoge la munición","Ammo crate; collect the ammunition",13850)
  c.objetivoCantidadR23=1
  if marcado(c) then return v end
  local salida=copiar(v);salida.wp={c,w};salida.objetoL41=true
  return salida
end

-- L41: dos objetos independientes; conservar los extremos y las marcas originales.
local function expedicionL41(p,v,a,esOficial)
  if not a or a.q~=3881 or v.wp~=p.wp or actual()~=p or esOficial==false then return v,esOficial end
  local f=GL.RUTA.faccion
  local n=f=="Alliance" and 2 or f=="Horde" and 3
  if not n or not valida(p,3881,1449,n) or not oficial()
    or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or GL.MapaUnidadR14()~=1449
    or not estadoPendienteL11(3881) or GL.MisionFallidaR51(3881)~=false then return v,esOficial end
  local nivel=GL.NivelJugadorR14()
  local t=p.wp[n]
  if type(nivel)~="number" or nivel>=60 or a.x~=44 or a.y~=7.1 or t.x~=44 or t.y~=7.1
    or (n==3 and (p.wp[2].x~=68.5 or p.wp[2].y~=36.5)) then return v,esOficial end
  local comida,equipo=cantidadR65(11113),cantidadR65(11112)
  if comida==nil or equipo==nil or (comida>0 and equipo>0) then return v,esOficial end
  local c=destinoR65(3881,1449,"Cráter de Un'Goro",68.5,36.5,"Caja de alimentos","Crate of Foodstuffs",11113)
  local e=destinoR65(3881,1449,"Cráter de Un'Goro",38.5,66.1,"Equipo de investigación","Research Equipment",11112)
  if marcado(c) or marcado(e) then return v,esOficial end
  local salida=copiar(v);salida.wp={a}
  if comida==0 then salida.wp[#salida.wp+1]=c end
  if equipo==0 then salida.wp[#salida.wp+1]=e end
  salida.wp[#salida.wp+1]=t;salida.expedicionL41=true
  return salida,true
end

-- L41: referencia del cofre en el paso de objetivos compartido. Acceso no certificado.
local function cofreL41(p,v,a,esOficial)
  if not a or a.q~=556 or v.wp~=p.wp or #p.wp~=3 or actual()~=p or esOficial==false
    or GL.RUTA.faccion~="Horde" or not oficial() or p.extra or p.comprobar or p.viaje
    or GuiaAventureroDB.estiloRuta=="rapida" or GuiaAventureroDB.paradaRutaR17==false
    or not GL.PersonajeVivoR14() or (InCombatLockdown and InCombatLockdown())
    or GL.ProteccionUrgenteR51(p) or GL.MapaUnidadR14()~=1416
    or not estadoPendienteL11(93680) or GL.MisionFallidaR51(93680)~=false
    or cantidadR65(279469)~=0 then return v,esOficial end
  local nivel=GL.NivelJugadorR14()
  if type(nivel)~="number" or nivel>=60 then return v,esOficial end
  local esperados={{556,1416,16,78.1},{544,1416,19.6,85},{552,1424,44.4,29.9}}
  for i,d in ipairs(esperados) do
    local w=p.wp[i]
    if w.q~=d[1] or w.m~=d[2] or w.x~=d[3] or w.y~=d[4] or w.a~="C" or w.alternativa or marcado(w) then return v,esOficial end
  end
  local referencia=destinoR65(93680,1416,"Montañas de Alterac",16.41,89.27,"Baúl del carcelero","Jailer's chest",279469)
  if marcado(referencia) then return v,esOficial end
  local salida=copiar(v);salida.cofreL41=true
  salida.t=(v.t or "")..(GL.ingles and " Key to the City: chest reference in Alterac (16.41, 89.27); access unverified. Check the quest log." or " La llave de la ciudad: referencia del baúl en Alterac (16,41 / 89,27); acceso sin verificar. Comprueba el diario.")
  return salida,true
end

local function proyectar(p,v)
  -- 10.2.3 (INC-Q-001): MigrarPerfilR6 pide vistas antes de que Iniciar fije GL.RUTA; sin ruta activa no se proyecta.
  if not p or not v or not v.wp or v.espera or v.meta or v.aplazado or not GL.RUTA then return v end
  local primero=p.wp and p.wp[1]
  -- R65: una vista original de un solo destino no A, sin extra, no puede
  -- contener una recogida, un grupo ni una proyección documental.
  if not p.extra and v.wp==p.wp and primero and #p.wp==1 and primero.a~="A" then
    return municionL41(p,v,primero)
  end
  local esOficial
  local cat=primero and (primero.q==3924 or primero.q==6543) and GL.WH and GL.WH.opcionalesNuevasH
  if cat and cat[primero.q] then
    esOficial=oficial()
    if not esOficial then return v end
    v=zonaR65(p,v,primero,cat)
  end
  local a=p.extra and primero
  local punto=a and (a.q==10 or a.q==89 or a.q==115 or a.q==1022 or a.q==5165) and v.wp==p.wp
  local area=a and areasR66[a.q] and v.wp==p.wp and areasR66[a.q]
  local campamento=a and a.q==201 and v.wp==p.wp
  local ocaso=a and areasR73[a.q] and v.wp==p.wp and areasR73[a.q]
  local pareja=a and parejas[a.q]
  local exploracion=a and exploracionesL11[a.q] and v.wp==p.wp and exploracionesL11[a.q]
  local grupo=a and gruposPorIdL11[a.q] and v.wp==p.wp
  local visita=a and v.wp==p.wp and instanciaPorIdL12[a.q]
  local evento=a and v.wp==p.wp and eventosL12[a.q]
  local cresta=primero and primero.q==20 and v.wp==p.wp and #p.wp==5
  if punto or pareja or area or campamento or ocaso or exploracion or grupo or visita or evento or cresta then
    esOficial=oficial()
    if not esOficial then return v end
  end
  if punto then v=puntoLocal(p,v,a) end
  if area then v=areaR66(p,v,a,area) end
  if campamento then v=campamentoR71(p,v,a) end
  if ocaso then v=areaR73(p,v,a,ocaso) end
  if pareja then
    v=agrupar(p,v)
    -- El texto estático de 164 también cita 165. Mostrarla solo con una
    -- recogida admisible o con las dos entregas confirmadas por R54.
    if a.q==164 and v.wp==p.wp and v.t==p.t then
      v=copiar(v)
      v.t=GL.ingles and "Take the delivery from Elaine Carevin to Sven." or "Lleva la entrega de Elaine Carevin a Sven."
    elseif a.q==164 and v.grupoR56==165 then
      v.t=GL.ingles and "Pick up The Hermit (165) from Elaine if offered. Stop at Abercrombie on your way to Sven." or
        "Si Elaine te ofrece El ermitaño (165), puedes recogerla aquí. Pasa por Abercrombie de camino a Sven."
    end
  end
  if exploracion then v=explorarL11(p,v,a,exploracion) end
  if grupo then v=agruparL11(p,v,a) end
  if visita then v=visitaL12(p,v,a,visita) end
  if evento then v=eventoL12(p,v,a,evento) end
  if cresta then v=salidaCrestagranaL14(p,v) end
  v,esOficial=consejosL13(p,v,primero,esOficial)
  local objetivo=primero and objetivosL15[primero.q]
  if objetivo then v,esOficial=objetivoL15(p,v,primero,objetivo,esOficial) end
  v,esOficial=textoObjetivoL17(p,v,primero,esOficial)
  v,esOficial=textoObjetivoL17(p,v,primero,esOficial,objetivosTextoL18,"textoL18")
  v,esOficial=avisoClanL20(p,v,primero,esOficial)
  v,esOficial=textoObjetivoL17(p,v,primero,esOficial,objetivosTextoL24,"textoL24")
  if primero and (primero.q==543 or primero.q==735) then v,esOficial=salidaL24(p,v,primero,esOficial) end
  v,esOficial=textoObjetivoL17(p,v,primero,esOficial,objetivosTextoL25,"textoL25")
  v,esOficial=avisoCompartidoL34(p,v,primero,esOficial)
  v,esOficial=avisoEntregaL39(p,v,primero,esOficial)
  v,esOficial=objetivoL40(p,v,primero,esOficial)
  v,esOficial=expedicionL41(p,v,primero,esOficial)
  v,esOficial=cofreL41(p,v,primero,esOficial)
  return limitar(p,v,esOficial)
end
local completa, ligera = GL.PasoDisponible, GL.PasoDisponibleNavegacionR29
-- CAD-135: conservar la identidad del destino y señalar la discrepancia documental.
function GL.AvisoCartograficoL44(d)
  if d and d.q==135 and d.a=="T" and d.m==1453 and d.x==78.3 and d.y==70.7 then
    return GL.ingles and "Approximate location: coordinates unverified in Forever." or "Ubicación orientativa: coordenadas sin verificar en Forever."
  end
end
local function advertirL44(v)
  if not v then return v end
  for _,d in ipairs(v.wp or {}) do
    local aviso=GL.AvisoCartograficoL44(d)
    if aviso then
      local salida=copiar(v)
      salida.t=(v.t or "").." "..aviso
      return salida
    end
  end
  return v
end
function GL.PasoDisponible(p) return advertirL44(proyectar(p,completa(p))) end
function GL.PasoDisponibleNavegacionR29(p) return advertirL44(proyectar(p,ligera(p))) end

-- R58. La caché solo vive durante un repintado síncrono. No se conserva entre
-- eventos, fotogramas, personajes ni consultas independientes de navegación.
local indice = GL.IndiceMisionR14
local function estadoActual()
  local c=GL._lecturasLeveo
  if c and (c.gen~=GL._genEstados or c.ruta~=GL.RUTA or c.db~=GuiaAventureroDB) then
    c.gen,c.ruta,c.db=GL._genEstados,GL.RUTA,GuiaAventureroDB
    c.indices,c.vistas,c.historial,c.urgente={},{},{},nil
  end
  return c
end
function GL.IndiceMisionR14(q)
  local c=GL._lecturasLeveo
  if not c or not GL.IdMisionR14(q) then return indice(q) end
  local t=estadoActual().indices
  if t[q]==nil then t[q]=indice(q) end
  return t[q]
end

local historial=GL.HistorialRequisitoR37
function GL.HistorialRequisitoR37(q)
  if not GL._lecturasLeveo or not GL.IdMisionR14(q) then return historial(q) end
  local t=estadoActual().historial
  if t[q]==nil then t[q]=historial(q) end
  return t[q]
end

local function enVentana(f)
  return function(p)
    -- R65: las consultas independientes no tienen caché que invalidar.
    if not GL._lecturasLeveo then return f(p) end
    local c=estadoActual()
    if not c or not p or not c.ruta or not c.db or p~=actual() then return f(p) end
    local d=c.db
    if c.paso~=p or c.estilo~=d.estiloRuta or c.idioma~=GL.ingles or c.destino~=d.destino then
      c.paso,c.estilo,c.idioma,c.destino=p,d.estiloRuta,GL.ingles,d.destino
      c.vistas={}
    end
    if not c.vistas[f] then c.vistas[f]=f(p) end
    return c.vistas[f]
  end
end
GL.PasoDisponible=enVentana(GL.PasoDisponible)
GL.PasoDisponibleNavegacionR29=enVentana(GL.PasoDisponibleNavegacionR29)
function GL.RepintarLeveo(f)
  GL._lecturasLeveo={indices={},vistas={},historial={},gen=GL._genEstados,ruta=GL.RUTA,db=GuiaAventureroDB}
  local ok,res=pcall(f)
  GL._lecturasLeveo=nil
  if not ok then error(res,0) end
  return res
end

-- R59. Solo un evento explícito de retirada del objetivo actual puede iniciar
-- un reintento ordinario. La mera ausencia al instalar a mitad de ruta no basta.
local cambio=GL.CambioMisionR14
function GL.CambioMisionR14(evento,a,b)
  cambio(evento,a,b)
  local c=GL._lecturasLeveo
  if c then c.indices,c.vistas,c.historial,c.urgente={},{},{},nil end
  local db=GuiaAventureroDB
  if not db or not oficial() then return end
  local rec=db.recuperacionR51
  if evento=="QUEST_TURNED_IN" and type(rec)=="table" and rec.q==a then db.recuperacionR51=nil end
  if evento~="QUEST_REMOVED" or not GL.IdMisionR14(a) or GL.MisionEnDiario(a)~=false
    or GL.HistorialRequisitoR37(a)~=false then return end
  local p=actual()
  if not p or GL.ProteccionUrgenteR51(p) then return end
  for _,w in ipairs(p.wp or {}) do
    if w.q==a and (w.a=="C" or w.a=="T") and not w.alternativa and not marcado(w) then
      local r=GL.RUTA
      if not localizar(r,a) then return end
      db.recuperacionR51={ruta=r.id,inicio=r.inicio,s=db.seccion,p=db.paso,q=a,ausente=true}
      return
    end
  end
end
