-- VistaInstancias.lua: Mazmorras y bandas (ficha C). Desde la 10.2.4 usa las piezas comunes de Vista103.lua, las mismas
-- que el resto de pestañas. En la lista, cada mazmorra dice cuántas de tus misiones llevas hechas y qué te mejora.
local _, GL = ...
local C = GL.colores
local function T(es, en) return GL.ingles and en or es end
local function Clave(m) return m.clave or m.n end
-- Un dibujo por mazmorra y banda, para encontrarla en la lista sin leer. Son iconos del propio juego
local ICONO_SITIO = {
  ["Cavernas de los Lamentos"] = "Spell_Nature_GuardianWard", ["Las Minas de la Muerte"] = "INV_Pick_02", ["Castillo de Colmillo Oscuro"] = "Ability_Mount_BlackDireWolf",
  ["Mazmorras de Ventormenta"] = "INV_Misc_Key_10", ["Cavernas de Brazanegra"] = "Spell_Frost_SummonWaterElemental", ["Excavación"] = "Trade_Mining",
  ["Ciudad de Dalaran"] = "Spell_Holy_MagicalSentry", ["Monasterio Escarlata"] = "Spell_Holy_HolySmite", ["Gnomeregan"] = "INV_Gizmo_02",
  ["Horado Rajacieno"] = "Ability_Hunter_Pet_Boar", ["La Ciudad Sumergida"] = "Ability_Druid_AquaticForm", ["Bastión Krol'dok"] = "INV_Mace_04",
  ["Zahúrda Rajacieno"] = "INV_Misc_Bone_HumanSkull_01", ["Uldaman"] = "INV_Misc_StoneTablet_05", ["Zul'Farrak"] = "INV_Misc_Head_Troll_01",
  ["Maraudon"] = "Spell_Nature_NatureTouchGrow", ["Prisión de Alcaz"] = "INV_Misc_Key_14", ["Templo de Atal'Hakkar"] = "INV_Misc_Head_Dragon_Green",
  ["Profundidades de Roca Negra"] = "INV_Misc_Head_Dwarf_01", ["Cumbre de Roca Negra"] = "INV_Misc_Head_Dragon_Red", ["Bastión Faucenegra"] = "INV_Misc_Head_Orc_01",
  ["La Masacre"] = "Spell_Shadow_SummonSuccubus", ["Scholomance"] = "Spell_Shadow_RaiseDead", ["Stratholme"] = "Ability_Mount_Undeadhorse",
  ["Bancal del Creador"] = "INV_Misc_Gem_Stone_01", ["Salón de los Feudales"] = "INV_Crown_01", ["Ruinas de Lordaeron"] = "Spell_Holy_SenseUndead",
  ["Sima Ígnea"] = "Spell_Fire_Fire", ["Cavernas del Túmulo"] = "Spell_Nature_Sleep", ["Cima Hyjal"] = "Spell_Nature_ProtectionformNature",
  ["Núcleo de Magma"] = "INV_Hammer_Unique_Sulfuras", ["Guarida de Onyxia"] = "INV_Misc_Head_Dragon_01", ["Guarida Alanegra"] = "INV_Misc_Head_Dragon_Black",
  ["Zul'Gurub"] = "Ability_Mount_JungleTiger", ["Ruinas de Ahn'Qiraj"] = "INV_Misc_AhnQirajTrinket_01", ["Templo de Ahn'Qiraj"] = "INV_Misc_AhnQirajTrinket_04",
}
function GL.IconoInstancia103(m, banda)
  return "Interface\\Icons\\" .. (m and ICONO_SITIO[m.clave or m.n] or banda and "INV_Misc_Head_Dragon_01" or "INV_Misc_Key_03")
end
local function Nivel(m) return m.min .. "–" .. m.max end
local V = GL.V103
local function Grupo(m) return m.jugadores .. T(" jug.", " pl.") end
local function Anunciada(b)
  return b.anuncioForever977 or Clave(b) == "Guarida de Onyxia" or b.ing == "Onyxia's Lair"
end

-- Resúmenes de las notas de acceso de DatosInstancias102 y Bandas.
-- Nunca se usan para decidir si el personaje puede entrar.
local claves = {
  ["Cumbre de Roca Negra"] = {"Sello para la parte superior", "Seal for Upper Spire"},
  ["La Masacre"] = {"Llave según el ala", "Key depends on wing"},
  ["Monasterio Escarlata"] = {"Llave según el ala", "Key depends on wing"},
  ["Scholomance"] = {"Llave Esqueleto", "Skeleton Key"},
  ["Stratholme"] = {"Llave para la trasera", "Key for back entrance"},
  ["Gnomeregan"] = {"Llave para la trasera", "Key for back entrance"},
  ["Ciudad de Dalaran"] = {"Llave de grupo", "Group needs a key"},
  ["Prisión de Alcaz"] = {"Sin llave conocida", "No known key"},
  ["Cima Hyjal"] = {"Sin misión previa", "No prior quest"},
  ["Cavernas del Túmulo"] = {"Broche para los 4 últimos", "Brooch for last 4"},
  ["Guarida de Onyxia"] = {"Amuleto de Pirodraco", "Drakefire Amulet"},
}
local function Resumen(m, banda)
  local r = claves[Clave(m)]
  if r then return T(r[1], r[2]) end
  if banda then return T("Sin confirmar en Forever", "Unconfirmed in Forever") end
  local a = GL.NotasInstancia1021(Clave(m), "A") or ""
  if a:find("^Sin llave") or a:find("^No key") then return T("Entrada sin llave", "No key to enter") end
  return T("Consultar acceso", "Check entry")
end

local function Destino(m, banda, api)
  local d = api.destino(m)
  if d and banda then d.z = m.e.z or m.n end
  return d
end
local function Encontrar(lista, clave)
  for _, m in ipairs(lista) do if Clave(m) == clave then return m end end
end
local function DatosBandas()
  local a, b = {}, {}
  for _, m in ipairs(GL.D94.bandas or {}) do
    local grupo = Anunciada(m) and a or b
    grupo[#grupo + 1] = m
  end
  return a, b
end
local function Duracion(s)
  local d, h = math.floor(s / 86400), math.floor(s % 86400 / 3600)
  if d > 0 then return d .. T(" d ", " d ") .. h .. " h" end
  if h > 0 then return h .. " h " .. math.floor(s % 3600 / 60) .. " min" end
  return math.max(1, math.floor(s / 60)) .. " min"
end
-- Jefes derrotados esta semana, según el servidor (Nivel60/Bloqueos60.lua). nil si no se sabe: nunca se inventa.
local function Semana(m)
  local B = GL.N60 and GL.N60.Bloqueos
  if not (B and B.Estado) then return nil end
  local ok, estado, info = pcall(B.Estado, { nombre = m.n, ing = m.ing, clave = Clave(m) })
  if not ok or not estado then return nil end
  if estado == "libre" then return 0, nil, nil, T("Libre esta semana", "Free this week") end
  if type(info) ~= "table" then return nil end
  local queda = info.finaliza and time and info.finaliza - time()
  local txt = (info.jefes and info.total and (info.jefes .. "/" .. info.total .. T(" jefes", " bosses")) or T("Guardada", "Saved")) ..
    (queda and queda > 0 and (T(" · reinicio en ", " · resets in ") .. Duracion(queda)) or "")
  return info.jefes or 1, info.total, info.encuentros, txt
end

-- Cuántas piezas de cada mazmorra mejoran lo que llevas. Se calcula poco a poco (una por turno, solo las de tu nivel, con
-- la lista a la vista y fuera de combate) y se olvida al cambiar de equipo o de nivel.
local mejoras, cola, contando = {}, {}, false
-- Solo las mazmorras con comparaciones incompletas dependen de datos tardíos.
local pendientes = {}
local function ContarMejoras(m)
  local n, vistos = 0, {}
  local equipoOk = GL.EquipoUtil and GL.RUTA and GL.RUTA.equipo and GL.BotinUtil
  if not equipoOk then return nil end
  for _, j in ipairs(GL.JefesVisibles976(Clave(m))) do
    for _, o in ipairs(GL.NormalizarBotin977(j.botin or {})) do
      if o.id and not vistos[o.id] and not o.mision977 then
        vistos[o.id] = true
        local ok, util, mejor, _, espera, aviso, comparacion = pcall(GL.BotinUtil, o.id)
        if ok and espera then
          local clave = Clave(m)
          local ids = pendientes[clave] or {}
          pendientes[clave] = ids
          local equipo = comparacion and comparacion.pendientes
          if equipo and next(equipo) then
            for id in pairs(equipo) do ids[id] = true end
          else
            ids[o.id] = true
          end
        end
        if ok and util and mejor and not aviso then n = n + 1 end
      end
    end
  end
  return n
end
local function Contar(v)
  if contando or #cola == 0 then return end
  contando = true
  local function Paso()
    contando = false
    if not v.panel:IsVisible() then cola = {}; return end
    if InCombatLockdown and InCombatLockdown() then
      if C_Timer then C_Timer.After(5, function() Contar(v) end) end
      return
    end
    local m = table.remove(cola, 1)
    if m then mejoras[Clave(m)] = ContarMejoras(m) or false end
    if #cola > 0 then Contar(v) else v.Programar() end
  end
  if C_Timer and C_Timer.After then C_Timer.After(0.06, Paso) else Paso() end
end
local function MejorasDe(m, nivel)
  local n = mejoras[Clave(m)]
  if n == nil then
    if type(nivel) ~= "number" or nivel < m.min - 1 or nivel > m.max + 4 or m.ajena then return nil end
    mejoras[Clave(m)] = false
    cola[#cola + 1] = m
    return nil
  end
  return n or nil
end

function GL.CrearFichaInstancias(panel, api)
  local estados = { mazmorras = { tab = "lista", px = {} }, bandas = { tab = "lista", px = {} } }
  local v, s, banda
  local sinRuta = T("Entrada sin coordenadas comprobadas", "No verified entrance coordinates")

  local function Elegir(m)
    if s.clave ~= Clave(m) then
      s.clave, s.jefe, s.mision, s.mecanicas = Clave(m), nil, nil, nil
      s.px.misiones, s.px.jefes, s.px.acceso = 0, 0, 0
    end
  end

  local function Seleccion()
    v.modoI = GuiaAventureroDB.pestanaMaz == "bandas" and "bandas" or "mazmorras"
    banda = v.modoI == "bandas"
    s = estados[v.modoI]
    local peticion = GL.peticionFichaC
    GL.peticionFichaC = nil
    if peticion then
      local mapa = GL._mapaMazmorra()
      if mapa and not mapa.modo then mapa:Hide() end
      if s.clave ~= peticion.clave or s.jefe ~= peticion.jefe then s.mecanicas = nil end
      s.clave, s.tab, s.jefe, s.mision = peticion.clave, peticion.tab, peticion.jefe, peticion.mision
      s.traer = peticion.px == nil or nil
      v.s.tab = s.tab
    end
    if v.modoAntes ~= v.modoI then   -- cada selector recuerda su pestaña y su altura
      if v.modoAntes then estados[v.modoAntes].tab, estados[v.modoAntes].px = v.s.tab, v.s.px end
      v.modoAntes = v.modoI
      v.s.tab, v.s.px = s.tab, s.px
    end
    s.px = v.s.px
    if peticion then v.s.px = { [peticion.tab or "lista"] = peticion.px }; s.px = v.s.px end
    if banda then
      v.anunciadas, v.otras = DatosBandas()
      v.m = Encontrar(GL.D94.bandas, s.clave) or v.anunciadas[1] or v.otras[1]
    else
      local todas = api.lista()
      if v.sinMapa and not v.sinMapa.entradaPendienteR15 then v.sugeridas = nil end
      if not v.sugeridas or v.datos ~= todas or v.nivel ~= api.nivel() or v.faccion ~= api.faccion() then
        v.sinMapa = nil
        for _, m in ipairs(todas) do
          if m.entradaPendienteR15 then v.sinMapa = m; break end
        end
        v.datos, v.nivel, v.faccion = todas, api.nivel(), api.faccion()
        v.sugeridas = {}
        for _, entrada in ipairs(api.sugeridas()) do v.sugeridas[#v.sugeridas + 1] = entrada.m end
      end
      v.lista = todas
      v.m = Encontrar(v.lista, s.clave) or Encontrar(v.lista, v.sugeridas[1] and Clave(v.sugeridas[1])) or v.lista[1]
      if not s.clave then s.traer = true end
    end
    if not v.m then return false end
    Elegir(v.m)
    v.destino = Destino(v.m, banda, api)
    -- Solo un reintento diferido por selección pendiente. Los demás dependen de eventos.
    if not v.m.entradaPendienteR15 then v.reintento = nil
    elseif v.reintento ~= v.m and C_Timer and C_Timer.After then
      local m = v.m
      v.reintento = m
      C_Timer.After(5.2, function()
        if panel:IsVisible() and v.m == m and m.entradaPendienteR15 then v.Refrescar() end
      end)
    end
    v.misiones = (not banda and api.faccion() and v.m.misiones) or {}
    v.jefes = api.jefes(v.m)
    v.hechas, v.total, v.hechasTxt, v.cuenta = GL.HechasDe103(v.misiones)
    return true
  end

  -- «¿Qué gano aquí?»: piezas que mejoran lo que llevas, tus objetos favoritos y las misiones que tienes a mano.
  -- corto = true es la fila de la lista, que no repite las misiones (están en la ficha y en su pestaña).
  local function Razones(m, corto)
    local r = {}
    local n = MejorasDe(m, v.nivel)
    if n and n > 0 then r[#r + 1] = C.VERDE .. n .. T(n == 1 and " pieza te mejora" or " piezas te mejoran", n == 1 and " upgrade for you" or " upgrades for you") .. C.FIN end
    local fav = #GL.FavoritosDe103(m)
    if fav > 0 then r[#r + 1] = C.AMARILLO .. fav .. T(fav == 1 and " objeto favorito" or " objetos favoritos", fav == 1 and " favorite item" or " favorite items") .. C.FIN end
    if not corto and not m.ajena and api.faccion() then
      local q = GL.CuentaMisiones1022(m.misiones or {})
      if q.coger > 0 then r[#r + 1] = q.coger .. T(q.coger == 1 and " misión por coger" or " misiones por coger", q.coger == 1 and " quest to pick up" or " quests to pick up") end
      if q.diario > 0 then r[#r + 1] = q.diario .. T(q.diario == 1 and " misión en tu diario" or " misiones en tu diario", q.diario == 1 and " quest in your log" or " quests in your log") end
    end
    return r
  end
  -- Cuatro grupos según tu nivel. En «Recomendadas» van las que te dan algo ahora, ordenadas por lo que ganas: mejoras,
  -- favoritos, misiones (cuentan más las que ya llevas) y si está en tu continente. La razón se lee en su fila o en su ayuda.
  local function Agrupar()
    local nivel = v.nivel
    local rec = { id = "rec", n = T("Recomendadas para ti", "Recommended for you"), color = C.VERDE, ayuda = T("Las que más te dan ahora: mejoras, favoritos y misiones a mano.", "The ones that give you the most now: upgrades, favorites and quests at hand.") }
    local mias = { id = "nivel", n = T("Otras de tu nivel", "Others at your level"), color = C.AMARILLO }
    local antes = { id = "antes", n = T("De niveles anteriores", "Below your level"), color = "|cffa8acb8" }
    local luego = { id = "luego", n = T("De niveles superiores", "Above your level"), color = "|cffff9a3c" }
    if type(nivel) ~= "number" then mias.n = T("Todas", "All"); for _, m in ipairs(v.lista) do mias[#mias + 1] = m end; return { mias } end
    local puntos, orden = {}, {}
    for i, m in ipairs(v.lista) do
      orden[m] = i
      if nivel < m.min - 1 then luego[#luego + 1] = m
      elseif nivel > m.max then antes[#antes + 1] = m
      else
        mias[#mias + 1] = m
        local p = 0
        if not m.ajena then
          local q = api.faccion() and GL.CuentaMisiones1022(m.misiones or {}) or { coger = 0, diario = 0 }
          p = math.min(MejorasDe(m, nivel) or 0, 6) * 3 + #GL.FavoritosDe103(m) * 5 + q.diario * 2 + q.coger + (GL.EsFavorito103("maz", Clave(m)) and 5 or 0)
          local d = p > 0 and Destino(m, false, api)
          if d and GL.MetrosDestino and GL.MetrosDestino(d) then p = p + 1 end
        end
        puntos[m] = p
      end
    end
    local function Por(a, b) return (puntos[a] or 0) > (puntos[b] or 0) or puntos[a] == puntos[b] and orden[a] < orden[b] end
    table.sort(mias, Por)
    while #rec < 4 and mias[1] and puntos[mias[1]] > 1 do rec[#rec + 1] = table.remove(mias, 1) end
    table.sort(mias, function(a, b) return orden[a] < orden[b] end)
    table.sort(antes, function(a, b) return orden[a] > orden[b] end)   -- las más cercanas a tu nivel, primero
    return { rec, mias, antes, luego }
  end

  local function Entradas(c, lista)
    for _, m in ipairs(lista) do
      local d = Destino(m, banda, api)
      local detalle, dato
      if banda then
        dato = C.AMARILLO .. Grupo(m) .. C.FIN
        local n, _, _, txt = Semana(m)
        local nj = GL.NumJefes103(api.jefes(m))
        detalle = nj .. (nj == 1 and T(" jefe · ", " boss · ") or T(" jefes · ", " bosses · ")) .. (n and ((n > 0 and C.AMARILLO or C.VERDE) .. txt .. C.FIN) or Resumen(m, true))
      else
        dato = GL.ColorNivel103(m.min, m.max, v.nivel) .. Nivel(m) .. C.FIN
        -- 10.2.4: aquí, solo lo que ganas; las misiones se cuentan en la ficha y en su pestaña
        local partes = {}
        if m.ajena then partes[1] = "|cffff7a5c" .. T("Horda", "Horde") .. C.FIN end
        for _, x in ipairs(Razones(m, true)) do partes[#partes + 1] = x end
        if #partes == (m.ajena and 1 or 0) then
          local nj = GL.NumJefes103(api.jefes(m))
          partes[#partes + 1] = C.GRIS .. nj .. (nj == 1 and T(" jefe", " boss") or T(" jefes", " bosses")) .. "  ·  " .. Resumen(m) .. C.FIN
        end
        detalle = table.concat(partes, C.GRIS .. "  ·  " .. C.FIN)
      end
      local gano = not banda and Razones(m) or {}
      c:Fila({ icono = GL.IconoInstancia103(m, banda), ladoIcono = 28, gris = m.ajena, nombre = (GL.EsFavorito103("maz", Clave(m)) and (V.ESTRELLA .. " ") or "") .. m.n, detalle = detalle, detalleAncho = true, dato = dato, arribaDato = true, activa = m == v.m, ver = s.traer and m == v.m,
        destino = d, hueco = not d, alto = 36, ayudaTexto = (#gano > 0 and (T("Qué ganas aquí: ", "What you gain here: ") .. table.concat(gano, ", ") .. "\n") or "") .. Resumen(m, banda) .. "\n" ..
          (d and T("Clic: su ficha. Flecha: llévame.", "Click: details. Arrow: take me.") or sinRuta) ..
          (m.ajena and ("\n" .. T("Está en territorio de la Horda.", "It is in Horde territory.")) or ""),
        alPulsar = function() Elegir(m); v.Refrescar() end })
    end
  end
  local function Lista(c)
    if banda then
      c:Grupo(C.VERDE .. T("Anunciadas en Forever", "Announced in Forever") .. C.FIN .. " (" .. #v.anunciadas .. ")", T("Nivel ", "Level ") .. v.m.nivel, nil, nil, nil, nil, "Interface\\RaidFrame\\ReadyCheck-Ready")
      Entradas(c, v.anunciadas)
      c:Grupo(T("Sin confirmar en Forever", "Unconfirmed in Forever") .. C.FIN .. " (" .. #v.otras .. ")", "Classic", nil, nil, nil, nil, "Interface\\RaidFrame\\ReadyCheck-Waiting")
      Entradas(c, v.otras)
    else
      local db = GuiaAventureroDB
      if type(db.mazPlegados) ~= "table" then db.mazPlegados = {} end
      for _, g in ipairs(Agrupar()) do
        if #g > 0 then
          local cerrado = db.mazPlegados[g.id] and not (s.traer and Encontrar(g, Clave(v.m)))
          c:Grupo(g.color .. g.n .. C.FIN, #g .. C.GRIS .. (cerrado and "  +" or "  –") .. C.FIN, function() db.mazPlegados[g.id] = not cerrado or nil; v.Refrescar() end, g.n, g.ayuda)
          if not cerrado then Entradas(c, g) end
        end
      end
      Contar(v)
    end
    s.traer = nil
  end

  local function Misiones(c)
    if not api.faccion() then c:Parrafo(T("Facción sin confirmar.", "Faction unknown.")); return end
    if v.m.ajena then c:Parrafo(T("Está en territorio de la Horda: no hay misiones para la Alianza.", "It is in Horde territory: there are no Alliance quests.")); return end
    if #v.misiones == 0 then c:Parrafo(T("Aún no se conocen misiones.", "No known quests yet.")); return end
    local grupo
    for _, x in ipairs(GL.OrdenVisita1022(v.misiones)) do
      local q, abierta = x.q, s.mision == x.i
      local g = x.estado == "hecha" and "hecha" or (x.estado == "clase" or x.estado == "otra") and "no" or "falta"
      if g ~= grupo then
        grupo = g
        local r = v.cuenta
        if g == "falta" then c:Grupo(T("Te faltan", "Still to do"), r and tostring(r.total - r.hecha) or nil)
        elseif g == "hecha" then c:Grupo(T("Hechas", "Done"), r and tostring(r.hecha) or nil)
        else c:Grupo(T("No son para ti", "Not for you")) end
      end
      local dibujo, gris = GL.IconoMision103(x.estado)
      local extra = q.q and GL.ExtraMision1022(q.q, x.estado, x.dato) or ""
      local detalle = (q.d or "") .. extra
      c:Fila({ nombre = (g ~= "falta" and C.GRIS or "") .. q.n .. (g ~= "falta" and C.FIN or ""), icono = dibujo, coords = GL.TODA103, ladoIcono = 16, gris = gris,
        dato = (g == "hecha" and "" or GL.EstadoMision103(x)) .. C.GRIS .. (abierta and "  –" or "  +") .. C.FIN,
        activa = abierta, ayudaTitulo = q.n, ayudaTexto = detalle, ver = abierta and s.traer, verMas = 60,
        alPulsar = function() s.mision = not abierta and x.i or nil; s.traer = true; v.Refrescar() end })
      if abierta then
        c:Parrafo(detalle)
        local d, sec, p, i = GL.PasoMision103(q.q)
        if d and g == "falta" then
          c:Botones({ { GL.Icono("→", 240, 235, 255) .. "  " .. (V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or T("Ir a cogerla", "Go pick it up")), function() V.Viajar(d); v.Refrescar() end, nil, tostring(d.n or "") },
            { T("Ver su paso", "View its step"), function() GL.IrAPaso(sec, p, i) end, nil, T("La guía salta al paso donde se coge.", "The guide jumps to the step where you pick it up.") } }, 22)
        end
      end
    end
    s.traer = nil
    c:Parrafo(C.GRIS .. (api.faccion() == "Horde" and GL.L"Fuente: QuestieDB y Warcraft Tavern (Forever)." or
      GL.L"Fuente: Wowhead y QuestieDB (Forever) · misiones comprobadas con QuestieDB.") .. C.FIN)
  end

  local function Jefes(c)
    if #v.jefes == 0 then c:Parrafo(T("Jefes sin documentar.", "No documented bosses.")); return end
    local caidos = {}
    if banda then
      local n, _, encuentros, txt = Semana(v.m)
      if n then c:Grupo(T("Esta semana", "This week"), txt) end
      for _, e in ipairs(encuentros or {}) do if e.muerto and e.n then caidos[e.n:lower()] = true end end
    end
    for i, j in ipairs(v.jefes) do
      local abierto = s.jefe == i
      local n = GL.NombreJefeGuiaR11 and GL.NombreJefeGuiaR11(j) or j.n or "?"
      local ubicacion = GL.TextoUbicacionJefe977(j) or ""
      local utiles, mejores = GL.UtilesDeJefe(j)
      local muerto = caidos[n:lower()] or caidos[tostring(j.ing or ""):lower()]
      local bot = utiles > 0 and (C.VERDE .. utiles .. T(utiles == 1 and " útil" or " útiles", " useful") .. C.FIN .. (mejores > 0 and (" " .. GL.Icono("▲")) or "")) or (C.GRIS .. T("Botín", "Loot") .. C.FIN)
      local visto, raro = GL.NombreJefeVista103(j, true)
      c:Fila({ nombre = (muerto and C.GRIS or "") .. i .. ". " .. visto .. (muerto and C.FIN or "") .. (raro or ""), coords = GL.TODA103, ladoIcono = 18,
        icono = muerto and "Interface\\RaidFrame\\ReadyCheck-Ready" or GL.CALAVERA103,
        dato = bot .. C.GRIS .. (abierto and "  –" or "  +") .. C.FIN, activa = abierto, ver = abierto and s.traer, verMas = 170, ayudaTitulo = visto,
        ayudaTexto = GL.AyudaRaro103(j) .. (j.nivel and (T("Niv. ", "Lv. ") .. j.nivel .. " · ") or "") .. GL.L"Clic: su botín." .. "\n" .. ubicacion,
        alPulsar = function()
          s.jefe, s.mecanicas, s.traer = not abierto and i or nil, nil, true
          v.Refrescar()
        end })
      if abierto then
        if not v.botin then
          v.botin = GL.CrearBloqueBotin(c.cuerpo, true)
          v.botin.alCambiar = function() if panel:IsVisible() and v.s.tab == "jefes" then v.Refrescar() end end
        end
        v.botin:SetWidth(c.ancho - 10)
        c:Marco(v.botin, v.botin:Mostrar(j.botin or {}) + 4, 5, c.ancho - 10)
        if GL.MAPAS_MAZMORRAS and GL._mapasAddon[Clave(v.m)] then
          c:Hueco(3)
          c:Botones({ { T("Ver en el mapa", "Show on map"), function() GL.VerJefeEnMapa103(function() api.mapa(v.m, banda) end, j) end } }, 22)
        end
        if ubicacion ~= "" then c:Parrafo(C.GRIS .. ubicacion .. C.FIN) end
        -- Solo la fila abierta necesita consultar los hechizos y los consejos por papel.
        c:Mecanicas(GL.MecanicasJefe102(j), s.mecanicas == i, function()
          s.mecanicas = s.mecanicas ~= i and i or nil
          v.Refrescar()
        end)
      end
    end
    s.traer = nil
  end

  -- Antes de entrar: lo que conviene mirar, con su estado. Solo lo que el juego deja comprobar; lo demás va como texto.
  local ICONOS = { si = "Interface\\RaidFrame\\ReadyCheck-Ready", no = "Interface\\RaidFrame\\ReadyCheck-NotReady", duda = "Interface\\RaidFrame\\ReadyCheck-Waiting" }
  local function Comprobar(c, estado, nombre, detalle, fn, etiqueta)
    c:Fila({ icono = ICONOS[estado], coords = { 0, 1, 0, 1 }, ladoIcono = 16, nombre = nombre, detalle = detalle, alto = 34, alPulsar = fn, etiqueta = fn and etiqueta or nil, accion = fn })
  end
  local function Preparar(c)
    local m = v.m
    if not banda and not m.ajena then
      local gano = Razones(m)
      c:Grupo(T("¿Qué gano aquí?", "What do I gain here?"))
      if #gano == 0 then c:Parrafo(C.GRIS .. T("Nada que la guía sepa: ni mejoras, ni favoritos, ni misiones a mano.", "Nothing the guide knows of: no upgrades, favorites or quests at hand.") .. C.FIN)
      else c:Parrafo(table.concat(gano, C.GRIS .. "  ·  " .. C.FIN)) end
    end
    c:Grupo(T("Antes de entrar", "Before you go in"))
    if not banda and api.faccion() and #v.misiones > 0 then
      local faltan, luego = {}, 0
      for _, x in ipairs(GL.OrdenVisita1022(v.misiones)) do
        if x.estado == "coger" and x.q.q then faltan[#faltan + 1] = x.q.n elseif x.estado == "previa" or x.estado == "nivel" then luego = luego + 1 end
      end
      if #faltan == 0 and luego > 0 then
        Comprobar(c, "duda", T("Ninguna misión por coger ahora", "No quests to pick up right now"), luego .. T(luego == 1 and " pide más nivel u otra misión antes" or " piden más nivel u otra misión antes",
          luego == 1 and " needs more levels or an earlier quest" or " need more levels or an earlier quest"), function() v.Ir("misiones") end, T("Ver", "View"))
      else Comprobar(c, #faltan == 0 and "si" or "no", #faltan == 0 and T("No te dejas ninguna misión", "No quests left behind") or
        (#faltan .. T(#faltan == 1 and " misión sin coger" or " misiones sin coger", #faltan == 1 and " quest not taken" or " quests not taken")),
        #faltan > 0 and table.concat(faltan, ", ") or nil, #faltan > 0 and function() v.Ir("misiones") end or nil, T("Ver", "View")) end
    end
    if type(v.nivel) == "number" and m.min and v.nivel < m.min then
      Comprobar(c, "no", T("Vas justo de nivel", "Your level is a bit low"), T("Se recomienda del ", "Recommended from ") .. m.min .. T(" en adelante", " on"))
    end
    local llave = claves[Clave(m)]
    if llave and not llave[1]:find("^Sin ") then
      local tengo = api.llave and api.llave(m)
      Comprobar(c, tengo and "si" or "duda", T(llave[1], llave[2]), tengo and T("La llevas en las bolsas", "In your bags") or T("Puede llevarla otro del grupo. Abajo, cómo se consigue.", "Someone else in the group may have it. See below how to get it."))
    end
    local libres = GL.HuecosGenerales976 and GL.HuecosGenerales976()
    if libres then
      Comprobar(c, libres >= 8 and "si" or "no", libres .. T(libres == 1 and " hueco libre en las bolsas" or " huecos libres en las bolsas", libres == 1 and " free bag slot" or " free bag slots"),
        libres < 8 and T("Vende o guarda algo antes: el botín ocupa.", "Sell or store something first: loot takes space.") or nil)
    end
    local E, peor, ranura = GL.Equipo103, nil, nil
    for _, r in ipairs(E and E.ORDEN or {}) do local d = E.Durabilidad(r); if d and (not peor or d < peor) then peor, ranura = d, r end end
    if peor then
      local pct = math.floor(peor * 100 + 0.5)
      Comprobar(c, pct >= 60 and "si" or "no", pct >= 60 and T("Equipo en buen estado", "Gear in good shape") or T("Repara antes de ir", "Repair before you go"),
        T("Lo más gastado: ", "Most worn: ") .. E.Hueco(ranura) .. ", " .. pct .. " %")
    end
  end

  local function Acceso(c)
    local m, d = v.m, v.destino
    Preparar(c)
    c:Grupo(T("Cómo se entra", "How to get in"))
    if d then
      c:Parrafo(banda and (d.z .. (" · %.1f, %.1f"):format(d.x, d.y)) or api.zona(m))
      c:Botones({ { T("Marcar entrada en el mapa", "Mark entrance on map"), function() api.marcar(v.m) end } }, 23)
    else c:Parrafo(C.AMARILLO .. sinRuta .. C.FIN) end
    if banda then
      local filas, nota = GL.FilasFichaBanda(m)
      c:Parrafo(filas[1].detalle)
      if nota and #nota > 170 then GL.Vinetas103(c, GL.Frases103(nota)) else c:Parrafo(nota) end
      c:Parrafo(GL.NotasInstancia1021(Clave(m), "A"))
      if #filas > 1 then c:Grupo(T("Pasos para entrar", "Steps to get in")) end
      for i = 2, #filas do
        local paso = filas[i]
        c:Fila({ nombre = paso.texto, detalle = paso.detalle, sello = paso.hecha and "hecho" or nil,
          destino = GL.CoordenadasDestinoR10(paso.destino) and paso.destino or nil, hueco = true, ayudaTexto = paso.ayudaTexto or paso.detalle })
      end
    else
      local acceso = api.acceso(m) or ""
      if #acceso > 170 then GL.Vinetas103(c, GL.Frases103(acceso)) else c:Parrafo(acceso) end
      if m.nota and #m.nota > 170 then GL.Vinetas103(c, GL.Frases103(m.nota)) else c:Parrafo(m.nota) end
      c:Parrafo(m.estadoForever977)
    end
    GL.PintarConsejos103(c, m, s)
  end

  v = GL.CrearVista103(panel, {
    reponeTab = true,   -- cada selector (mazmorras o bandas) guarda su pestaña: se repone por petición
    memoria = function(m, foto)
      if not m then return { b = GuiaAventureroDB.pestanaMaz, c = s and s.clave, j = s and s.jefe, q = s and s.mision } end
      GuiaAventureroDB.pestanaMaz = m.b
      GL.peticionFichaC = { clave = m.c, tab = foto.tab, jefe = m.j, mision = m.q, px = foto.px or 0 }
    end,
    alIr = function(_, tab) if tab == "lista" and s then s.traer = true end end,
    antes = function()
      if v.botin then v.botin:Hide() end
      if not Seleccion() then error("sin mazmorras") end
    end,
    arriba = function()
      return { { "mazmorras", T("Mazmorras", "Dungeons") }, { "bandas", T("Bandas", "Raids") } }, v.modoI, function(id) GuiaAventureroDB.pestanaMaz = id end
    end,
    ficha = function()
      local m, d = v.m, v.destino
      local mapa = GL._mapasAddon[Clave(m)]
      local plantas = mapa and mapa.plantas or {}
      local p = plantas[1]
      local nj = GL.NumJefes103(v.jefes)
      local pisos = #plantas .. (#plantas == 1 and T(" planta", " floor") or T(" plantas", " floors"))
      local js = nj .. (nj == 1 and T(" jefe", " boss") or T(" jefes", " bosses"))
      local corto = Resumen(m, banda)
      local info, gris, barra
      if banda then
        local n, total, _, txt = Semana(m)
        info = C.AMARILLO .. Grupo(m) .. C.FIN .. "  ·  " .. js
        gris = txt or corto
        if n and total and total > 0 then barra = { n, total, GL.COLOR.verde } end
      else
        info = GL.ColorNivel103(m.min, m.max, v.nivel) .. Nivel(m) .. C.FIN .. "  ·  " .. (v.hechas and (v.hechasTxt .. T(" misiones hechas", " quests done")) or js)
        local gano = Razones(m, true)
        if v.s.tab ~= "lista" then Contar(v) end
        gris = #gano > 0 and (C.FIN .. table.concat(gano, C.GRIS .. "  ·  " .. C.FIN)) or ((v.hechas and (js .. "  ·  ") or "") .. corto)
        if v.hechas then barra = { v.hechas, v.total, GL.COLOR.verde } end
      end
      local conMapa = GL.MAPAS_MAZMORRAS and p
      local enRuta = V.EnRuta(d)
      return { lado = v.w < 334 and 76 or 86, titulo = m.n .. (m.ajena and ("  |cffff7a5c" .. T("Horda", "Horde") .. C.FIN) or ""), info = info, gris = gris, barra = barra, estrella = not banda and V.Estrella("maz", Clave(m)) or nil,
        icono = "Interface\\Icons\\INV_Misc_Map_01", pintarImagen = p and p.f and function(t) t:SetTexCoord(0, 1, 0, 1); api.imagen(t, p) end or nil,
        ayudaTitulo = m.n, ayudaTexto = (banda and (Grupo(m) .. " · " .. T("Nivel ", "Level ") .. m.nivel) or Nivel(m)) .. " · " .. js .. "\n" .. pisos .. " · " .. corto ..
          (conMapa and ("\n" .. T("Clic: ver su mapa.", "Click: view its map.")) or ""),
        signo = conMapa and T("Mapa", "Map") or nil,
        alPulsar = conMapa and function() api.mapa(v.m, banda) end or nil,
        boton = { d and (GL.Icono("→", 240, 235, 255) .. "  " .. (enRuta and T("Volver a mi paso", "Resume guide") or T("Llévame", "Take me"))) or T("Sin ruta verificada", "Route unverified"),
          function() V.Viajar(v.destino) end, d and (d.n .. " · " .. tostring(d.z) .. (" (%.1f, %.1f)"):format(d.x, d.y)) or nil, nil, not d } }
    end,
    tabs = function()
      local jefes = { "jefes", T("Jefes ", "Bosses ") .. GL.NumJefes103(v.jefes) }
      local acceso = { "acceso", T("Acceso", "Entry") }
      if banda then
        return { { "lista", T("Lista", "List") }, jefes, acceso, { "equipo", T("Equipo", "Gear"), T("Equipo antes de banda.", "Pre-raid gear.") } }
      end
      return { { "lista", T("Lista", "List") }, { "misiones", T("Misiones", "Quests") .. (v.hechas and (" " .. v.hechas .. "/" .. v.total) or ""),
        T("Hechas y totales, sin contar las de otra clase.", "Done and total, without other classes' quests.") }, jefes, acceso }
    end,
    cuerpo = function(_, c, tab)
      if tab == "lista" then Lista(c)
      elseif tab == "misiones" then Misiones(c)
      elseif tab == "jefes" then Jefes(c)
      elseif tab == "acceso" then Acceso(c)
      elseif tab == "equipo" then
        local filas, cab = GL.FilasFichaBanda(nil, true)
        GL.PintarFilas94(c, filas)
        c:Parrafo(C.GRIS .. cab .. C.FIN)
      end
    end })
  v.modo = "mazmorras"
  V.vistas.mazmorras = v
  for _, ev in ipairs({"QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD",
      "ZONE_CHANGED_NEW_AREA", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "UPDATE_INSTANCE_INFO", "UPDATE_INVENTORY_DURABILITY"}) do
    GL.EventoOpcional(panel, ev)
  end
  GL.EventoOpcional(panel, "GET_ITEM_INFO_RECEIVED")
  panel:SetScript("OnEvent", function(_, ev, id, exito)
    if ev == "GET_ITEM_INFO_RECEIVED" then
      if not next(pendientes) or (issecretvalue and (issecretvalue(id) or issecretvalue(exito))) then return end
      if exito == false or type(id) ~= "number" then return end
      local cambia = false
      for clave, ids in pairs(pendientes) do
        if ids[id] then
          mejoras[clave], pendientes[clave] = nil, nil
          cambia = true
        end
      end
      if cambia then v.Programar() end
      return
    end
    if ev == "PLAYER_EQUIPMENT_CHANGED" or ev == "PLAYER_LEVEL_UP" then mejoras, cola, pendientes = {}, {}, {} end
    if ev == "BAG_UPDATE_DELAYED" or ev == "UPDATE_INVENTORY_DURABILITY" then
      if v.s.tab == "acceso" or v.s.tab == "equipo" then v.Programar() end
    else
      v.sugeridas = nil
      v.Programar()
    end
  end)
  panel:SetScript("OnSizeChanged", v.Programar)
  panel:HookScript("OnShow", function() local B = GL.N60 and GL.N60.Bloqueos; if B and B.Pedir then pcall(B.Pedir) end end)
  panel:SetScript("OnHide", function()
    v.sugeridas, v.reintento = nil, nil
    -- Al volver a abrir, reanudar las fichas que se quedaron a medias.
    for _, m in ipairs(cola) do mejoras[Clave(m)] = nil end
    for clave in pairs(pendientes) do mejoras[clave] = nil end
    cola, pendientes = {}, {}
  end)
  return v
end
