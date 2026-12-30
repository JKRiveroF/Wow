-- VistaMundo103.lua (10.2.4): Profesiones y Exploración con la ficha de Mazmorras y bandas.
--  · Profesiones: tu habilidad con su barra, el tramo de ahora con sus materiales (tienes y te falta) y todo el plan.
--  · Exploración: la zona con lo hecho, sus misiones, lo que tienes cerca, y los viajes (piedra de hogar y vuelos).
-- Los datos son los de Profesiones, Exploracion.lua y Vuelos94.lua. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local FLECHA = GL.Icono("→", 240, 235, 255) .. "  "
local function DB() return GuiaAventureroDB or {} end
local function Ic(n) return "Interface\\Icons\\" .. n end
local ENTERO = { 0, 1, 0, 1 }
local function BotonIr(d, texto)
  if not V.Valido(d) then return nil end
  return { V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or FLECHA .. (texto or T("Llévame", "Take me")), function() V.Viajar(d) end, d.n }
end
local function Metros(d)   -- en línea recta; nil sin posición
  if not (V.Valido(d) and GL.Vector) then return nil end
  local ok, este, _, dist = pcall(GL.Vector, d)
  if ok and este and type(dist) == "number" and dist >= 0 and dist < 1e7 then return dist * 0.9144 end
end
local function TextoMetros(n) return n and (C.GRIS .. (n >= 1000 and string.format("%.1f km", n / 1000) or math.floor(n + 0.5) .. " m") .. C.FIN) or nil end

------------------------------------------------------------------------
-- Profesiones
------------------------------------------------------------------------
local ofi, prof, nivel, tope, indice
local function Lista() return (GL.RUTA and GL.RUTA.profesiones) or {} end
local function TextoPaso(p, ahora)
  local t = GL.TextoPasoProfesion979 and GL.TextoPasoProfesion979(p, ahora, tope) or p.t or ""
  return t
end
-- «Encantar capa ×5 con polvo» → la primera frase, sin corchetes, para una línea
local function Corto(p) return (TextoPaso(p):gsub("[<>%[%]]", ""):gsub("\n.*", "")) end
local function Producto(p) return p.iconoObjeto or (type(p.crea) == "table" and tonumber(p.crea[1])) or nil end
local function IconoPaso(p) return V.IconoObjeto(Producto(p)) or p.icono or prof.icono end
local function Tramo()   -- el paso que cubre tu nivel
  if not nivel or not prof.pasos then return nil end
  for i, p in ipairs(prof.pasos) do if nivel >= p.d and nivel < p.h then return p, i end end
end
local function FichaOfi()
  if not prof or prof.vacia then
    return { icono = Ic("INV_Misc_Book_11"), titulo = T("Sin profesiones", "No professions"), info = T("Aprende una para ver aquí su plan.", "Learn one to see its plan here."), gris = prof and (prof.intro or ""):gsub("[<>%[%]]", "") or nil }
  end
  local f = { icono = prof.icono, titulo = prof.nombre, ayudaTitulo = prof.nombre, ayudaTexto = (prof.intro or ""):gsub("[<>%[%]]", "") }
  if not nivel then f.info = L"Aún no la tienes"; f.gris = f.ayudaTexto; return f end
  local maximo = tope or 300
  f.info = nivel .. C.GRIS .. " / " .. maximo .. C.FIN .. ((tope and tope < 300 and nivel >= tope) and (C.AMARILLO .. "  ·  " .. L"límite alcanzado" .. C.FIN) or "")
  f.info = f.info:gsub("  ·    %-  ", "  ·  ")
  f.barra = { nivel, maximo }
  local p = Tramo()
  f.gris = p and (T("Te faltan ", "You need ") .. (p.h - nivel) .. T(" para el siguiente tramo", " more for the next stretch")) or (nivel >= 300 and T("Al máximo", "Maxed out")) or nil
  if p and prof.skill and GL.PlanProfesion975 and GL.PlanProfesion975(prof.skill) then
    f.boton = { L"Lista de compra", function() if GL.comandos.compraprofesion then GL.comandos.compraprofesion() end end, T("Todo lo que te falta comprar para el plan.", "Everything you still need to buy for the plan.") }
    local modos = GL.ModalidadesProfesion975 and GL.ModalidadesProfesion975(prof.skill) or {}
    if #modos > 1 then
      f.boton2 = { L"Cambiar plan", function()
        local actual = GL.ModoProfesion975(prof.skill)
        for i, m in ipairs(modos) do if m == actual then GL.CambiarPlanProfesion975(prof.skill, modos[i % #modos + 1]); break end end
        ofi.Refrescar()
      end, T("Pasa a la otra forma de subir esta profesión.", "Switches to the other way of leveling this profession.") }
    end
  end
  return f
end
local function SelectorOfi(c)
  local celdas = {}
  for i, p in ipairs(Lista()) do
    if not p.vacia then
      local n = GL.NivelProfesion(p)
      celdas[#celdas + 1] = { icono = p.icono, gris = not n, texto = n and tostring(n) or "–", activa = p == prof, ayudaTitulo = p.nombre, ayudaTexto = n and (T("Habilidad ", "Skill ") .. n) or L"Aún no la tienes",
        alPulsar = function() local db = DB(); db.profesion = i; db.profesionSkill = p.skill; ofi.s.px = {}; ofi.s.plegadas, ofi.s.recetaAbierta = nil, nil; ofi.Refrescar() end }
    end
  end
  if #celdas > 1 then c:Rejilla(celdas, 40, 8) end
end
local function MaterialesOfi(c, p, receta)
  local mats, incompleto = {}, false
  if p.mat and #p.mat > 0 then mats, incompleto = GL.MaterialesTramo975(p, nivel) end
  if #mats == 0 then return end
  c:Grupo(T("Materiales", "Materials"), receta and T("tienes / para uno / en total", "have / for one / in total") or T("tienes / necesitas", "have / need"))
  if receta then
    local uno = {}
    for _, x in ipairs(receta.mats) do uno[x[1]] = x[2] end
    for _, m in ipairs(mats) do m.uno = uno[m.id] end
  end
  GL.Fabricar103.Materiales(c, mats)
  if incompleto then c:Parrafo(C.GRIS .. L"Cantidad necesaria sin confirmar." .. C.FIN) end
  if GL.MensajesMaterialesP07 and #GL.MensajesMaterialesP07(prof, p, nivel) > 0 then
    c:Hueco(4)
    c:Botones({ { L"Compartir en el chat", function() GL.CompartirMaterialesP07(prof, p, nivel) end, nil, L"Envía al chat de grupo (o de hermandad si no estás en grupo) los materiales de este tramo, en 3 mensajes como mucho." } }, 22)
  end
end
local cajaRec
GL.PonerVista103("oficios", {
  crear = function(v)
    ofi = v
    v.s.tab = "ahora"
  end,
  memoria = function(m) if m then DB().profesion = m.p or DB().profesion else return { p = DB().profesion } end end,
  antes = function()
    local db, l = DB(), Lista()
    prof = l[db.profesion or 1] or l[1]
    nivel, tope = nil, nil
    if prof and not prof.vacia then nivel, tope = GL.NivelProfesion(prof) end
    GL.topeOficio979 = tope
    indice = prof and nivel and GL.IndiceTramoProfesion975 and GL.IndiceTramoProfesion975(prof, nivel)
  end,
  ficha = FichaOfi,
  tabs = function()
    local t = { { "ahora", T("Ahora", "Now") }, { "plan", T("Todo el plan", "Full plan") } }
    if prof and prof.skill and GL.Recetas103 and GL.Recetas103.Hay(prof.skill) then t[3] = { "recetas", T("Recetas", "Recipes"), T("Todas las recetas de la profesión.", "Every recipe of the profession.") } end
    if GL.HayRecoleccion103 and GL.HayRecoleccion103() then t[#t + 1] = { "recoger", T("Recolección", "Gathering"), T("Vuelta por los recursos de tu tramo.", "A loop through the resources for your skill.") } end
    return t
  end,
  fijo = function(v, c, tab)   -- tus profesiones y, en Recetas, el buscador y los filtros: siempre a la vista
    if tab == "recoger" then return end
    SelectorOfi(c)
    if tab == "recetas" and prof and not prof.vacia then GL.Recetas103.Fijo(v, c, prof) end
  end,
  cuerpo = function(v, c, tab)
    if tab == "recoger" then
      if not cajaRec then cajaRec = CreateFrame("Frame", nil, c.cuerpo) end
      cajaRec:SetWidth(c.ancho)
      local ok, alto = pcall(GL.TarjetaRecoleccion, cajaRec, 0, c.ancho)
      if ok and type(alto) == "number" and alto > 0 then c:Marco(cajaRec, alto, 0, c.ancho) else cajaRec:Hide(); c:Parrafo(T("Nada que recoger para tu tramo.", "Nothing to gather for your skill.")) end
      return
    end
    if not prof or prof.vacia then return end
    if tab == "recetas" then GL.Recetas103.Cuerpo(v, c, prof, nivel); return end
    if tab == "ahora" then
      local p = Tramo()
      -- avisos: rango, especialización y pescado que falta
      local avisos = {}
      local ampliar = nivel and GL.Recetas103 and GL.Recetas103.Ampliar(prof.skill, nivel, tope)
      if nivel and not ampliar and GL.AvisoRangoProfesion975 then avisos[#avisos + 1] = GL.AvisoRangoProfesion975(prof, nivel, tope) end
      local esp = nivel and GL.AvisoEspecialidades975 and GL.AvisoEspecialidades975(prof.skill)
      if esp and (nivel >= 200 or (GL.EstadoEspecialidades975 and GL.EstadoEspecialidades975(prof.skill) == "conflicto")) then avisos[#avisos + 1] = esp end
      if #avisos > 0 then c:Parrafo(C.AMARILLO .. table.concat(avisos, "\n") .. C.FIN) end
      if ampliar then
        local pj = UnitLevel and UnitLevel("player") or 1
        c:Fila({ icono = prof.icono, ladoIcono = 24, nombre = (nivel >= tope and C.AMARILLO or "") .. T("Sube el límite a ", "Raise the cap to ") .. ampliar.nuevo .. (nivel >= tope and C.FIN or ""), detalle = ampliar.texto, detalleAncho = true, arribaDato = true,
          dato = pj < ampliar.personaje and ("|cffff7070" .. T("nivel ", "level ") .. ampliar.personaje .. C.FIN) or nil, destino = ampliar.destino })
        c:Hueco(4)
      end
      if not nivel then c:Parrafo(GL.Colorear and GL.Colorear(prof.intro or "") or prof.intro)
      elseif not p then c:Parrafo(nivel >= 300 and T("Ya la tienes al máximo. En «Todo el plan» puedes repasar los tramos.", "Already maxed out. \"Full plan\" lets you review the stretches.") or T("Sin tramo para tu nivel de habilidad.", "No stretch for your skill level."))
      else
        c:Grupo(T("Tramo de ahora", "Current stretch"), p.d .. " " .. GL.Icono("→", 255, 255, 255) .. " " .. p.h)
        local bloqueado = tope and tope < 300 and nivel >= tope
        c:Fila({ icono = IconoPaso(p), objeto = Producto(p), nombre = Corto(p), barra = { nivel - p.d, p.h - p.d }, dato = C.BLANCO .. nivel .. C.FIN .. C.GRIS .. "/" .. p.h .. C.FIN,
          detalle = bloqueado and (C.AMARILLO .. L"límite alcanzado" .. C.FIN) or (T("faltan ", "") .. (p.h - nivel) .. T(p.h - nivel == 1 and " punto" or " puntos", p.h - nivel == 1 and " point left" or " points left")), activa = true })
        local F = GL.Fabricar103
        local receta, veces = F.DelTramo(p, nivel, prof.skill)
        local R = GL.Recetas103
        local datos = R and p.sp975 and R.Datos(p.sp975, prof.skill)
        local sabe = datos and R.Sabe(datos)
        if datos and sabe == false then R.Aprender(c, datos, nivel, false) end   -- no la sabes: quién la enseña, en lugar de «Crear»
        if receta and not bloqueado then
          if sabe ~= false then F.Tira(c, receta, veces) end
          if R then R.Barra(c, datos, nivel, "tramo") end
        end
        if datos and sabe == nil then R.Aprender(c, datos, nivel) end
        -- de dónde sale la receta: solo hasta que la sabes
        if not datos and not (receta and (F.sabe[receta.sp] or (GL.RecetaConocida976 and GL.RecetaConocida976(receta.sp)))) then c:Parrafo(GL.Colorear and GL.Colorear(TextoPaso(p, true)) or TextoPaso(p, true)) end
        MaterialesOfi(c, p, receta)
        local sig = prof.pasos[(indice or 0) + 1]
        if sig then
          c:Grupo(T("Después", "Then"))
          for i = indice + 1, math.min(#prof.pasos, indice + 3) do
            local q = prof.pasos[i]
            local donde, destino
            if R and q.sp975 then donde, destino = R.PorAprender(q.sp975, prof.skill) end   -- la que aún no sabes, para aprenderla de paso
            c:Fila({ icono = IconoPaso(q), objeto = Producto(q), nombre = Corto(q), detalle = donde, dato = C.GRIS .. q.d .. "–" .. q.h .. C.FIN, destino = destino })
          end
        end
      end
      if prof.skill == 356 and GL.NecesidadesPesca977 then
        local faltan = GL.NecesidadesPesca977(Lista())
        if #faltan > 0 then c:Grupo(T("Peces que te faltan", "Fish you still need"), T("para tus planes", "for your plans")) end
        for i = 1, math.min(6, #faltan) do
          local m = faltan[i]
          c:Fila({ icono = V.IconoObjeto(m.id) or Ic("INV_Misc_Fish_02"), objeto = m.id, nombre = (GL.NombreMaterialR11 and GL.NombreMaterialR11(m.id, m.nombre)) or L(m.nombre), dato = "×" .. m.falta .. (m.desconocido and " (?)" or ""), alto = 28 })
        end
      end
      return
    end
    for i, p in ipairs(prof.pasos or {}) do
      local clave = tostring(prof.skill or prof.nombre) .. ":" .. tostring(Producto(p) or Corto(p))
      local fav = GL.EsFavorito103("rec", clave)
      local hecho = nivel and nivel >= p.h
      local ahora = nivel and nivel >= p.d and nivel < p.h
      c:Fila({ icono = IconoPaso(p), objeto = Producto(p), gris = hecho, sello = hecho and "hecho" or nil, activa = ahora, nombre = hecho and (C.GRIS .. Corto(p) .. C.FIN) or Corto(p),
        dato = (ahora and C.AMARILLO or C.GRIS) .. p.d .. "–" .. p.h .. C.FIN, barra = ahora and { nivel - p.d, p.h - p.d } or nil, alto = ahora and 34 or 28, ayudaTitulo = p.d .. "–" .. p.h,
        ayudaTexto = TextoPaso(p, true):gsub("[<>%[%]]", ""), etiqueta = fav and GL.Icono("★") or GL.Icono("★", 110, 114, 132),
        ayudaBoton = fav and T("Quitar de favoritos", "Remove from favorites") or T("Añadir a favoritos", "Add to favorites"), ayudaBotonTexto = T("Tus favoritos salen en Guía › Ahora.", "Your favorites show in Guide › Now."),
        accion = function() GL.CambiarFavorito103("rec", clave, { n = V.Limpio(Corto(p)), skill = prof.skill, id = Producto(p), d = p.d, h = p.h }); ofi.Refrescar() end })
    end
  end,
  eventos = { "SKILL_LINES_CHANGED", "BAG_UPDATE_DELAYED", unpack(GL.Fabricar103.EVENTOS) },
})

------------------------------------------------------------------------
-- Exploración
------------------------------------------------------------------------
local X = GL.Explora103
local exp, fija, lista, zona, sub, elegida, contVuelos = nil, nil, {}, "", "", nil, nil
local POR_TIPO = { [L"Entrenador de armas"] = "INV_Sword_27", [L"Vendedor"] = "INV_Misc_Bag_10", [L"Raro"] = "INV_Misc_Head_Dragon_01", [L"Bolsa"] = "INV_Misc_Bag_08", [L"Posada"] = "INV_Drink_05",
  [L"Instructor de clase"] = "INV_Misc_Book_09", [L"Misión"] = "INV_Misc_Note_01" }
local function Pendiente(e)
  for _, x in ipairs(e.destinos) do if GL.DestinoHecho(x.wp) == false then return x end end
  return e.destinos[1]
end
local function QueToca(wp) return wp.a == "A" and T("Coger", "Accept") or wp.a == "T" and T("Entregar", "Turn in") or wp.a == "C" and T("Hacer", "Do") or T("Ir", "Go") end
local function CuentaExp()
  local h, cur = 0, 0
  for _, e in ipairs(lista) do if e.st == "hecha" then h = h + 1 elseif e.st == "curso" then cur = cur + 1 end end
  return h, cur
end
local function DestinoPosada(p) return { m = p.m, x = p.x, y = p.y, z = p.z, n = L"Posada de " .. p.lugar .. (p.n ~= "Posada" and p.n ~= L"Posada" and (" (" .. p.n .. ")") or "") } end

local function FichaExp()
  if elegida then
    local x = Pendiente(elegida)
    return { icono = elegida.st == "hecha" and Ic("INV_Misc_Note_05") or Ic("INV_Misc_Note_01"), titulo = elegida.nombre, ayudaTitulo = elegida.nombre, ayudaTexto = x and x.wp.n,
      info = elegida.st == "hecha" and (C.VERDE .. L"hecha" .. C.FIN) or (QueToca(x.wp) .. "  ·  " .. tostring(x.wp.z or "?")), gris = x and x.wp.x and string.format("%.1f, %.1f", x.wp.x, x.wp.y) or nil,
      boton = elegida.st ~= "hecha" and BotonIr(x.wp) or { T("Volver a la zona", "Back to the zone"), function() elegida = nil; exp.Refrescar() end, nil, true },
      boton2 = GL.IrAPaso and { L"Ir a su paso", function() elegida = nil; GL.IrAPaso(x.s, x.p, x.i) end, L"La guía salta al paso de esta misión." } or nil }
  end
  local h, cur = CuentaExp()
  local mapa, x, y
  if GL.PosicionJugador then mapa, x, y = GL.PosicionJugador() end
  local f = { icono = Ic("INV_Misc_Map_01"), titulo = fija or (zona ~= "" and zona) or L"Zona desconocida" }
  f.gris = not fija and ((sub ~= "" and (sub .. "  ·  ") or "") .. (mapa and x and string.format("%.1f, %.1f", x * 100, y * 100) or L"no disponibles aquí")) or T("Zona elegida de tu ruta", "Zone picked from your route")
  if #lista == 0 then f.info = L"La guía no tiene misiones en esta zona."
  else
    f.info = (h == #lista and C.VERDE or C.BLANCO) .. h .. T(" de ", " of ") .. #lista .. C.FIN .. T(" misiones hechas", " quests done") .. (cur > 0 and (C.AMARILLO .. "  ·  " .. cur .. L" en el diario" .. C.FIN) or "")
    f.barra = { h, #lista }
  end
  -- lo que tienes más a mano de esta zona
  local mejor, dist
  for _, e in ipairs(lista) do
    if e.st ~= "hecha" then
      local p = Pendiente(e)
      local d = p and Metros(p.wp) or 1e9
      if p and V.Valido(p.wp) and (not dist or d < dist) then mejor, dist = p, d end
    end
  end
  f.boton = mejor and BotonIr(mejor.wp, T("A la más cercana", "To the nearest")) or nil
  if fija then f.boton2 = { L"Esta zona", function() fija = nil; exp.Refrescar() end, T("Vuelve a la zona donde estás.", "Back to the zone you are in.") }
  elseif GL.AbrirViaje then f.boton2 = { L"Tu viaje", function() GL.AbrirViaje() end, L"Mapa del continente con las zonas de tu ruta: hechas, la de ahora y las que faltan." } end
  return f
end

local function MisionesExp(c)
  local grupos = { { "curso", T("En tu diario", "In your log") }, { "falta", T("Por coger", "To pick up") }, { "hecha", T("Hechas", "Done") } }
  for _, g in ipairs(grupos) do
    local l = {}
    for _, e in ipairs(lista) do if (e.st == g[1]) or (g[1] == "falta" and e.st ~= "curso" and e.st ~= "hecha") then l[#l + 1] = e end end
    if #l > 0 then
      c:Grupo(g[2], tostring(#l))
      for _, e in ipairs(l) do
        local x = Pendiente(e)
        local hecha = g[1] == "hecha"
        c:Fila({ icono = g[1] == "falta" and "Interface\\GossipFrame\\AvailableQuestIcon" or "Interface\\GossipFrame\\ActiveQuestIcon", coords = ENTERO, ladoIcono = 18, gris = hecha, sello = hecha and "hecho" or nil,
          nombre = hecha and (C.GRIS .. e.nombre .. C.FIN) or e.nombre, dato = not hecha and TextoMetros(Metros(x.wp)) or nil, activa = e == elegida or (elegida and e.q == elegida.q), alto = 28,
          destino = not hecha and x.wp or nil, ayudaTitulo = e.nombre, ayudaTexto = x and (QueToca(x.wp) .. ": " .. tostring(x.wp.n)), alPulsar = function() elegida = (not elegida or elegida.q ~= e.q) and e or nil; exp.Refrescar() end })
      end
    end
  end
  if #lista == 0 then
    c:Parrafo(T("Esta zona no está en tu ruta. En «Zonas» tienes todas las de tu ruta con lo que falta en cada una.", "This zone is not on your route. \"Zones\" lists every zone on your route and what is left in each."))
  end
end
local function CercaExp(c)
  local l = X.Cerca()
  if #l == 0 then c:Parrafo(T("No conozco nada útil cerca de ti ahora mismo.", "I don't know of anything useful near you right now.")) end
  for i = 1, math.min(40, #l) do
    local e = l[i]
    c:Fila({ icono = Ic(POR_TIPO[e.tipo103] or "INV_Misc_Map_01"), nombre = e.nombre103, detalle = (e.tipo103 or "") .. (e.juntas and e.juntas > 1 and (T("  ·  ", "  ·  ") .. e.juntas .. T(" cosas en el mismo sitio", " things at the same spot")) or ""),
      dato = TextoMetros(e.dist * 0.9144), arribaDato = true, detalleAncho = true, destino = e.destinos[1].wp, ayudaTitulo = e.nombre103, ayudaTexto = e.tipo103 })
  end
end
local function ViajesExp(c)
  local vinc = GetBindLocation and GetBindLocation()
  if issecretvalue and issecretvalue(vinc) then vinc = nil end
  local resto, motivo = X.Hogar()
  local estado = motivo == "ausente" and (C.GRIS .. L"Sin piedra de hogar" .. C.FIN) or resto == 0 and (C.VERDE .. L"lista" .. C.FIN) or resto and (C.GRIS .. math.ceil(resto / 60) .. L" min" .. C.FIN) or ""
  c:Grupo(L"Piedra de hogar")
  c:Fila({ icono = Ic("INV_Misc_Rune_01"), nombre = vinc or "?", detalle = T("Vinculada aquí", "Bound here"), dato = estado })
  local p = X.Posada(vinc)
  if p and p.lugar ~= vinc then
    c:Fila({ icono = Ic("INV_Drink_05"), nombre = T("Mejor en ", "Better at ") .. p.lugar, detalle = T("Para la siguiente parte de tu ruta", "For the next part of your route") .. "  ·  " .. tostring(p.z), destino = DestinoPosada(p), ayudaTitulo = p.lugar,
      ayudaTexto = L"La flecha te lleva al posadero como desvío, sin cambiar tu paso, por si quieres poner allí la piedra." })
  elseif p then c:Parrafo(C.VERDE .. L"Ya la tienes donde conviene para la sección siguiente." .. C.FIN) end
  local filas, cont = GL.FilasVuelos103(contVuelos)
  local faltan, total = 0, #filas
  for _, f in ipairs(filas) do if not f.hecha then faltan = faltan + 1 end end
  c:Grupo(L"Puntos de vuelo", (total - faltan) .. T(" de ", " of ") .. total, nil, L"Puntos de vuelo", L"Los que tienes se apuntan al abrir el mapa de vuelo.")
  c:Botones({ { L"Reinos del Este", function() contVuelos = "R"; exp.Refrescar() end, cont == "R" }, { "Kalimdor", function() contVuelos = "K"; exp.Refrescar() end, cont == "K" } }, 22)
  c:Hueco(3)
  for _, f in ipairs(filas) do
    c:Fila({ icono = Ic("Ability_Mount_Gryphon_01"), gris = f.hecha, sello = f.hecha and "hecho" or nil, nombre = f.texto, detalle = f.detalle, destino = f.destino, alto = f.hecha and 28 or 34, ayudaTitulo = f.ayudaTitulo,
      ayudaTexto = f.ayudaTexto or T("Ya tienes este vuelo.", "You already have this flight.") })
  end
end
local function ZonasExp(c)
  for _, z in ipairs(X.Zonas()) do
    local h = 0
    for q in pairs(z.qs) do if GL.MisionCompletada(q) then h = h + 1 end end
    c:Fila({ icono = Ic("INV_Misc_Map_01"), gris = h == z.total, sello = h == z.total and "hecho" or nil, nombre = z.zona, dato = (h == z.total and C.VERDE or C.BLANCO) .. h .. C.FIN .. C.GRIS .. "/" .. z.total .. C.FIN, barra = { h, z.total }, alto = 30,
      activa = z.zona == (fija or zona), ayudaTexto = T("Clic: sus misiones.", "Click: its quests."), alPulsar = function() fija = z.zona ~= zona and z.zona or nil; elegida = nil; exp.Ir("zona") end })
  end
end

if X then GL.PonerVista103("exploracion", {
  crear = function(v)
    exp = v
    v.s.tab = "zona"
    local espera = 0
    v.panel:SetScript("OnUpdate", function(_, dt)
      espera = espera + dt
      if espera >= 2 then espera = 0; if not (InCombatLockdown and InCombatLockdown()) then v.Refrescar() end end
    end)
    v.panel:HookScript("OnHide", function() elegida = nil end)
    GL.VerZonaExploracion = function(z) fija = z; elegida = nil; v.s.tab = "zona" end
  end,
  memoria = function(m)
    if not m then return { z = fija, q = elegida and elegida.q } end
    fija, elegida = m.z, nil
    if m.q then for _, e in ipairs(m.z and X.Lista(m.z, {}) or X.Lista(GL.ZonaTextoR14(GetZoneText) or "", X.Mapas())) do if e.q == m.q then e.st = X.Estado(e.q); elegida = e; break end end end
  end,
  antes = function()
    zona, sub = GL.ZonaTextoR14(GetZoneText) or "", GL.ZonaTextoR14(GetSubZoneText) or ""
    lista = fija and X.Lista(fija, {}) or X.Lista(zona, X.Mapas())
    for _, e in ipairs(lista) do e.st = X.Estado(e.q) end
  end,
  ficha = FichaExp,
  tabs = function()
    local h = CuentaExp()
    return { { "zona", T("Misiones ", "Quests ") .. h .. "/" .. #lista }, { "cerca", L"Cerca de ti" }, { "viajes", T("Viajes", "Travel"), T("Piedra de hogar y puntos de vuelo.", "Hearthstone and flight points.") }, { "zonas", T("Zonas", "Zones") } }
  end,
  cuerpo = function(_, c, tab)
    if tab == "cerca" then CercaExp(c) elseif tab == "viajes" then ViajesExp(c) elseif tab == "zonas" then ZonasExp(c) else MisionesExp(c) end
  end,
  eventos = { "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA", "QUEST_LOG_UPDATE" },
}) end
