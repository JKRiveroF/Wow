-- VistaPersonaje103.lua (10.2.4): Talentos, Hechizos y Clase con la ficha de Mazmorras y bandas.
--  · Talentos: arriba el que toca, con su botón Poner; debajo el plan en iconos y los próximos puntos en filas.
--  · Hechizos: lo que puedes aprender ya con su precio, lo que viene, y lo aprendido en cuadrícula.
--  · Clase: cada cadena con el icono de lo que da y cuántas misiones llevas.
-- Los datos son los de Talentos.lua, Hechizos.lua y MisionesClase.lua. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local FLECHA = GL.Icono("→", 240, 235, 255) .. "  "
local function DB() return GuiaAventureroDB or {} end
local function Nivel()
  local n = UnitLevel and UnitLevel("player")
  return type(n) == "number" and not (issecretvalue and issecretvalue(n)) and n or 1
end
local function BotonIr(d)
  if not V.Valido(d) then return nil end
  return { V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or FLECHA .. T("Llévame", "Take me"), function() V.Viajar(d) end, d.n }
end

------------------------------------------------------------------------
-- Talentos
------------------------------------------------------------------------
local tal, elegido, real, libres, progreso, reales
local plan = {}
local function NombreTal(i)
  local t = plan[i]
  if real and real.nombres and real.nombres[i] then return real.nombres[i] end
  return (t.nombre or "?"):match("^(.-)%s*%(.-%)%s*$") or t.nombre or "?"
end
local function IconoTal(i) return (real and real.icono and real.icono[i]) or plan[i].icono end
local function Salta(i) return real and ((real.omitido and real.omitido[i]) or (real.falta and real.falta[i])) end
local function HechoTal(i)   -- sin árbol legible no se da nada por puesto
  if real then return real.hecho[i] == true end
end
local function TocaTal()
  if real then return real.primero and plan[real.primero] and real.primero or nil end
  local n = math.max(10, Nivel() + (progreso.adelanto or 0))
  for i, t in ipairs(plan) do if t.h and t.h >= n then return i end end
end
local function ColorRama(nombre)
  for _, r in ipairs((GL.RUTA and GL.RUTA.ramas) or {}) do if r.nombre == nombre then return "|cff" .. r.color end end
  return C.BLANCO
end
local function Niveles(t)
  local a = progreso.adelanto
  if not a or not t.d then return "?" end
  if t.h == t.d then return tostring(t.d - a) end
  return (t.d - a) .. "–" .. (t.h and (t.h - a) or "?")
end
local function AyudaTal(i)
  local t = plan[i]
  local desc = real and real.descripciones and real.descripciones[i]
  local res = GL.ResumenTalento and GL.ResumenTalento(t)
  return (t.rama or "") .. (t.fila and (L", fila " .. t.fila) or "") .. (t.puntos and ("  ·  " .. t.puntos) or "") .. "\n" .. T("Niveles ", "Levels ") .. Niveles(t) ..
    ((t.nota and t.nota ~= "") and ("\n" .. t.nota) or "") .. ((desc or res) and ("\n\n" .. C.GRIS .. (desc or res) .. C.FIN) or "") ..
    (real and real.falta and real.falta[i] and ("\n" .. T("No está en tu árbol de talentos.", "It is not in your talent tree.")) or "")
end
local function PonerPuntos() if GL.PonerTalentos then GL.PonerTalentos(true) end; if tal then tal.Programar() end end

local function FichaTal()
  local nivel = Nivel()
  local i = elegido and plan[elegido] and elegido or TocaTal()
  local t = i and plan[i]
  local esp = DB().especializacion
  local boton2 = GL.AbrirEspecializacion and { esp and L(esp) or L"Especialización", function() GL.AbrirEspecializacion() end, L"La rama de talentos que sigue la guía. Púlsalo para cambiarla." } or nil
  local f = { boton2 = boton2 }
  if not t then
    f.icono, f.titulo = GL.RUTA and GL.RUTA.icono, T("Tus talentos", "Your talents")
    f.info = (real and real.completo) and (C.VERDE .. L"Ya tienes todo el plan." .. C.FIN) or T("Plan incompleto o bloqueado", "Plan incomplete or blocked")
    f.gris = L"Nivel " .. nivel .. ": " .. (progreso.puntos or (real and real.completo and 51) or "?") .. L" de 51 puntos."
    f.boton, f.boton2 = f.boton2 or false, nil
    if f.boton then f.boton[1], f.boton[4] = T("Cambiar especialización", "Change specialization"), true end
    return f
  end
  f.icono, f.titulo, f.ayudaTitulo, f.ayudaTexto = IconoTal(i), NombreTal(i), NombreTal(i), AyudaTal(i)
  local hecho, toca = HechoTal(i), i == TocaTal()
  local pts = t.puntos and (C.BLANCO .. t.puntos .. C.FIN) or ""
  local rama = ColorRama(t.rama) .. (t.rama or "") .. C.FIN
  f.gris = (t.nota and t.nota ~= "") and t.nota or (T("Niveles ", "Levels ") .. Niveles(t))
  if hecho then f.info = C.VERDE .. T("Ya lo tienes", "You have it") .. C.FIN .. "  ·  " .. rama .. "  " .. pts
  elseif not progreso.disponible then f.info = C.AMARILLO .. progreso.texto .. C.FIN
  elseif not toca then f.info = C.GRIS .. T("Nivel ", "Level ") .. Niveles(t) .. C.FIN .. "  ·  " .. rama .. "  " .. pts
  elseif libres == 0 and progreso.tope then f.info = T("Has alcanzado el límite de 51 puntos.", "You have reached the 51-point limit.")
  elseif libres == 0 and real then f.info = C.VERDE .. T("Tu siguiente punto, al nivel ", "Your next point, at level ") .. (nivel + 1) .. C.FIN .. "  ·  " .. rama .. "  " .. pts
  else
    f.info = C.AMARILLO .. ((libres and libres > 0) and (L"Ahora: " .. libres .. (libres == 1 and L" punto libre" or L" puntos libres")) or T("Toca ahora", "Up next")) .. C.FIN .. "  ·  " .. rama .. "  " .. pts
  end
  if toca and progreso.disponible and libres ~= 0 and not (libres == nil and progreso.tope) then
    f.boton = { L"Poner talentos", PonerPuntos, L"Gasta los puntos de talento que tengas libres siguiendo el plan de la guía. " .. L"Con la opción automática se hace solo al subir de nivel." }
  elseif elegido and not toca and TocaTal() then
    f.boton = { T("Ver el que toca", "Show the next one"), function() elegido = nil; tal.Refrescar() end, nil, true }
  else f.boton, f.boton2 = f.boton2, nil; if f.boton then f.boton[1], f.boton[4] = T("Cambiar especialización", "Change specialization"), true end end
  return f
end

local function PlanTal(c)
  local toca = TocaTal()
  if progreso.disponible and not real then c:Parrafo(C.AMARILLO .. T("El juego no deja leer tu árbol ahora: el plan es orientativo.", "The game won't let me read your tree right now: the plan is a guide only.") .. C.FIN) end
  -- puntos por rama
  local ramas = {}
  for _, r in ipairs((GL.RUTA and GL.RUTA.ramas) or {}) do
    local meta = GL.PuntosRama103(r.nombre, 60)
    local tengo = reales and ((reales.ramas or {})[r.nombre] or 0)
    if meta > 0 or (tengo or 0) > 0 then ramas[#ramas + 1] = "|cff" .. r.color .. r.nombre .. C.FIN .. " " .. (tengo or "?") .. C.GRIS .. "/" .. meta .. C.FIN end
  end
  c:Grupo(T("Tu plan", "Your plan"), table.concat(ramas, "   "))
  local celdas = {}
  for i, t in ipairs(plan) do
    if not (real and real.omitido and real.omitido[i]) then
      local hecho = HechoTal(i)
      celdas[#celdas + 1] = { icono = IconoTal(i), gris = not hecho and i ~= toca, sello = hecho and "hecho" or nil, texto = not hecho and t.puntos or nil,
        activa = i == (elegido or toca), borde = i == toca and { GL.TonoMarca103() } or nil, ayudaTitulo = NombreTal(i), ayudaTexto = AyudaTal(i),
        alPulsar = function() elegido = i ~= toca and i or nil; tal.Refrescar() end }
    end
  end
  c:Rejilla(celdas, 38, 8)
  -- avisos: puntos fuera del plan y consejos
  if real and real.fuera and #real.fuera > 0 then
    local p = {}
    for _, f in ipairs(real.fuera) do p[#p + 1] = tostring(f.nombre) .. " " .. (f.extra and ("+" .. f.extra) or (f.rango .. (f.max and ("/" .. f.max) or ""))) end
    local n, quitos = real.puntosFuera or 0, {}
    local texto = C.AMARILLO .. (n == 1 and L"Has puesto 1 punto fuera del plan: " or string.format(L"Has puesto %d puntos fuera del plan: ", n)) .. C.FIN .. table.concat(p, ", ") .. "."
    for _, q in ipairs(real.quitados or {}) do
      local nombre = (q.t.nombre or "?"):match("^(.-)%s*%(.-%)%s*$") or q.t.nombre
      quitos[#quitos + 1] = nombre .. " " .. (q.queda == 0 and L"(la sustituyes)" or (q.queda .. "/" .. q.antes))
    end
    if #quitos > 0 then texto = texto .. "\n" .. C.GRIS .. L"Plan ajustado a tus 51 puntos: " .. table.concat(quitos, ", ") .. "." .. C.FIN end
    c:Parrafo(texto)
  end
  local lineas = progreso.disponible and GL.TalentosLeveo and GL.TalentosLeveo.LineasTarjeta(toca and plan[toca] or nil, real)
  if lineas then c:Parrafo(C.GRIS .. table.concat(lineas, "\n") .. C.FIN) end
  local pendientes = {}
  for i = 1, #plan do if not HechoTal(i) and not Salta(i) and (real or i >= (toca or 1)) then pendientes[#pendientes + 1] = i end end
  if #pendientes > 0 then c:Grupo(T("Próximos puntos", "Next points"), tostring(#pendientes)) end
  for _, i in ipairs(pendientes) do
    local t = plan[i]
    c:Fila({ icono = IconoTal(i), nombre = NombreTal(i), dato = C.GRIS .. L"nivel " .. C.FIN .. Niveles(t), arribaDato = true, detalleAncho = true, activa = i == (elegido or toca),
      detalle = ColorRama(t.rama) .. (t.rama or "") .. C.FIN .. (t.puntos and ("  " .. t.puntos) or "") .. ((t.nota and t.nota ~= "") and (C.GRIS .. "  ·  " .. t.nota .. C.FIN) or ""),
      ayudaTexto = AyudaTal(i), alto = 38, alPulsar = function() elegido = i ~= toca and i or nil; tal.Refrescar() end })
  end
end

------------------------------------------------------------------------
-- Comparar con nivel 60: qué te falta y qué te sobra, con iconos. El detalle, al pasar el ratón.
------------------------------------------------------------------------
local comp
local CHECK, DUDA, NO = "Interface\\RaidFrame\\ReadyCheck-Ready", "Interface\\RaidFrame\\ReadyCheck-Waiting", "Interface\\RaidFrame\\ReadyCheck-NotReady"
local function Puntos(n) return n .. T(n == 1 and " punto" or " puntos", n == 1 and " point" or " points") end
local function FichaCompara()
  local f = { icono = GL.RUTA and GL.RUTA.icono }
  if GL.AbrirEspecializacion then f.boton = { T("Cambiar especialización", "Change specialization"), function() GL.AbrirEspecializacion() end, L"La rama de talentos que sigue la guía. Púlsalo para cambiarla.", true } end
  local x, r = comp.conf, comp.r
  if not x then f.titulo = T("Sin configuración", "No build"); f.info = T("Prueba con otro uso de los de abajo.", "Try another use below."); return f end
  f.titulo = GL.NombreConf60(x)
  if not r then f.info = C.AMARILLO .. T("No puedo leer tus talentos", "I cannot read your talents") .. C.FIN; f.gris = comp.puntos; return f end
  local ESTADO = { vacio = C.GRIS .. T("Aún no has puesto talentos", "No talents spent yet"), igual = C.VERDE .. T("Llevas justo esta", "You have exactly this one"), variante = C.VERDE .. T("Tienes lo importante", "You have what matters"),
    encaja = C.VERDE .. T("Vas camino de esta", "On the way to this one"), distinta = C.AMARILLO .. T("Tu reparto es otro", "Yours is different") }
  f.info = ESTADO[r.estado] .. C.FIN .. C.GRIS .. "  ·  " .. comp.puntos .. C.FIN
  f.gris = T("Coinciden ", "Matching ") .. r.iguales .. T(" de 51 puntos", " of 51 points")
  f.barra = { r.iguales, 51, r.estado == "distinta" and { 1, 0.82, 0.2 } or GL.COLOR.verde }
  return f
end
local function AyudaTal60(t)
  local s = GL.ResumenTalento and GL.ResumenTalento({ nombre = t.es .. " (" .. t.en .. ")" })
  return s and (s:gsub("^[^:]*: ", "")) or nil
end
local function Rejilla60(c, lista, signo)
  local celdas = {}
  for _, x in ipairs(lista) do
    local icono, hechizo = GL.IconoDefinicion103(x.t.def)
    celdas[#celdas + 1] = { icono = icono or "Interface\\Icons\\INV_Misc_QuestionMark", hechizo = hechizo, texto = signo .. x.n, ayudaTitulo = GL.NombreTalento60(comp.mio, x.t), ayudaTexto = AyudaTal60(x.t) }
  end
  c:Rejilla(celdas, 34, 5)
end
local function Compara(v, c)
  local usos = {}
  for i, u in ipairs(comp.usos) do
    usos[i] = { u[1] == "prebanda" and T("Mazmorras", "Dungeons") or u[2], function() DB().talUso60 = u[1]; DB().talConf60 = nil; v.Refrescar() end, u[1] == comp.uso, u[2] }
  end
  c:Botones(usos, 23)
  if not comp.conf then c:Parrafo(T("No hay ninguna configuración comprobada de tu especialización para este uso.", "There is no verified build of your specialization for this use.")); return end
  if #comp.lista > 1 then
    c:Grupo(T("Elige una", "Pick one"), C.GRIS .. #comp.lista .. C.FIN)
    for i, x in ipairs(comp.lista) do
      c:Fila({ nombre = GL.NombreConf60(x), activa = i == comp.n, alto = 25, ayudaTitulo = GL.NombreConf60(x), ayudaTexto = T("Solo compara: no cambia tus talentos.", "Comparison only: your talents do not change."),
        alPulsar = function() DB().talConf60 = i; v.Refrescar() end })
    end
  end
  local r, mio = comp.r, comp.mio
  local function Aviso(icono, nombre, detalle) c:Fila({ icono = icono, coords = { 0, 1, 0, 1 }, ladoIcono = 16, nombre = nombre, detalle = detalle, detalleAncho = true, alto = detalle and 34 or 26 }) end
  if not r then c:Parrafo(comp.motivo)
  else
    local claves, otros = {}, {}
    for _, x in ipairs(r.faltan) do if x.clave > 0 then claves[#claves + 1] = x else otros[#otros + 1] = x end end
    table.sort(claves, function(x, y) if x.t.fila ~= y.t.fila then return x.t.fila > y.t.fila end return x.t.pos < y.t.pos end)
    c:Grupo(T("En resumen", "In short"))
    if comp.parecida then Aviso(CHECK, T("Lo que llevas también vale", "What you have works too"), T("Coincide con ", "It matches ") .. GL.NombreConf60(comp.parecida)) end
    if r.estado == "distinta" then Aviso(NO, T("Para tener esta, cambia ", "To get this one, move ") .. Puntos(r.reasignar), T("Abajo, los que te faltan y los que te sobran", "Below, what you are missing and what is extra"))
    elseif r.estado == "encaja" then Aviso(CHECK, T("Te cabe sin quitar ningún punto", "It fits without removing any point"), r.faltaAcceso and T("Falta abrir alguna fila o un requisito", "A row or a requirement is still locked") or nil)
    elseif r.estado == "variante" then Aviso(CHECK, T("No tienes que cambiar nada", "Nothing you need to change"), T("Lo que cambia son puntos a tu gusto", "Only optional points differ"))
    elseif r.estado == "igual" then Aviso(CHECK, T("No tienes que cambiar nada", "Nothing you need to change")) end
    if r.pendientes > 0 then Aviso(DUDA, T("Te quedan ", "You still have ") .. Puntos(r.pendientes) .. T(" por poner", " to spend")) end
    if mio.parcial then Aviso(DUDA, T("Hay talentos que no identifico", "Some talents I cannot identify"), T("No los cuento como error", "I do not count them as wrong")) end
    if r.estado ~= "vacio" then
      if #claves > 0 then
        c:Grupo(T("Te falta", "Missing"), C.AMARILLO .. "+" .. r.clavesFaltan .. C.FIN)
        for _, x in ipairs(claves) do
          local icono, hechizo = GL.IconoDefinicion103(x.t.def)
          c:Fila({ icono = icono or "Interface\\Icons\\INV_Misc_QuestionMark", hechizo = hechizo, nombre = GL.NombreTalento60(mio, x.t), detalle = AyudaTal60(x.t), detalleAncho = true, dato = C.VERDE .. "+" .. x.clave .. C.FIN, arribaDato = true, alto = 36,
            ayudaTitulo = GL.NombreTalento60(mio, x.t), ayudaTexto = AyudaTal60(x.t) })
        end
      end
      if #r.sobran > 0 then
        c:Grupo(T("Te sobra", "Extra"), C.GRIS .. Puntos(r.puntosSobran) .. C.FIN, nil, T("Te sobra", "Extra"), T("Puntos que llevas y esta configuración pone en otro sitio.", "Points you have that this build spends elsewhere."))
        Rejilla60(c, r.sobran, "")
      end
      if #otros > 0 then
        c:Grupo(T("Opcional", "Optional"), nil, nil, T("Opcional", "Optional"), T("La configuración los lleva, pero son puntos a tu gusto.", "The build takes them, but they are up to you."))
        Rejilla60(c, otros, "+")
      end
    end
  end
  -- de dónde sale: cerrado, para quien lo quiera
  local x, abierta = comp.conf, v.s.fuente60
  c:Hueco(3)
  c:Fila({ icono = "Interface\\Icons\\INV_Misc_Note_01", ladoIcono = 20, nombre = T("De dónde sale esta configuración", "Where this build comes from"), alto = 28, dato = C.GRIS .. (abierta and "–" or "+") .. C.FIN, activa = abierta,
    alPulsar = function() v.s.fuente60 = not abierta or nil; v.Refrescar() end })
  if abierta then
    local l = GL.Frases103(T(x.nota or "", x.notaEN or x.nota or ""))
    l[#l + 1] = T("Fuente: ", "Source: ") .. T(x.fuente or "?", x.fuenteEN or x.fuente or "?") .. "."
    if x.grado then l[#l + 1] = T(x.grado, x.gradoEN or x.grado) .. "." end
    GL.Vinetas103(c, l)
  end
end

GL.PonerVista103("talentos", {
  memoria = function(m) if m then elegido = m.e else return { e = elegido } end end,
  crear = function(v)
    tal = v
    v.s.tab = "plan"
    v.panel:HookScript("OnHide", function() elegido = nil end)
  end,
  antes = function()
    plan = (GL.RUTA and GL.RUTA.talentos) or {}
    real = GL.EstadoTalentosReal and GL.EstadoTalentosReal() or nil
    libres = GL.PuntosTalentoLibres and GL.PuntosTalentoLibres() or nil
    reales = GL.PuntosRealesPorRama and GL.PuntosRealesPorRama()
    progreso = GL.ProgresoTalentos(Nivel(), libres, reales or real)
    comp = tal and tal.s.tab == "compara" and GL.Comparacion103(Nivel()) or nil
  end,
  ficha = function() if comp then return FichaCompara() end; return FichaTal() end,
  tabs = function()
    local t = { { "plan", T("Mi plan", "My plan") } }
    if GL.CONFIG60 and GL.CONFIG60[GL.RUTA and GL.RUTA.clase or ""] then t[2] = { "compara", T("Comparar a 60", "Compare at 60"), T("Lo que llevas frente a una configuración de nivel 60. Solo informa.", "What you have versus a level 60 build. For information only.") } end
    return t
  end,
  cuerpo = function(v, c, tab)
    if tab == "compara" and comp then return Compara(v, c) end
    return PlanTal(c)
  end,
  eventos = { "TRAIT_CONFIG_UPDATED", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "PLAYER_LEVEL_UP" },
})

------------------------------------------------------------------------
-- Hechizos
------------------------------------------------------------------------
local H = GL.Hechizos103
local function IconoH(id) return H.Icono(id) or "Interface\\Icons\\INV_Misc_QuestionMark" end
local hec, elegidoH, listas, suma = nil, nil, { aprender = {}, luego = {}, sabidos = {} }, {}
local CONSEJO = { comprar = { C.VERDE, "Compra" }, opcional = { C.AMARILLO, "Opcional" }, saltar = { C.GRIS, "Sáltalo" } }
local function Consejo(e) local k = e.consejo and CONSEJO[e.consejo.c]; return k and (k[1] .. L(k[2]) .. C.FIN) or nil end
-- rangos que puedes aprender ya, lo que cuestan y el siguiente que te falta
local function Cuenta(e)
  local n, coste, sig = 0, 0, nil
  for i, f in ipairs(e.g.rangos) do
    if e.est[i] == "disponible" then n = n + 1; coste = coste + (f.origen == "instructor" and f.coste or 0) end
    if not sig and e.est[i] ~= "aprendido" then sig = i end
  end
  return n, coste, sig
end
local function AyudaHechizo(e)
  local l, rangos = {}, {}
  for i, f in ipairs(e.g.rangos) do rangos[#rangos + 1] = H.TextoRango(f, e.est[i], e.g) end
  l[1] = (#rangos > 1 and L"Rangos por nivel: " or L"Nivel ") .. table.concat(rangos, C.GRIS .. " · " .. C.FIN)
  l[#l + 1] = H.TextoOrigen(e.g.rangos[1])
  local req = H.Requisito(e.g.rangos[1])
  if req then l[#l + 1] = "|cffff7070" .. req .. C.FIN end
  if e.consejo and e.consejo.nota then l[#l + 1] = L"Guía: " .. e.consejo.nota end
  l[#l + 1] = C.GRIS .. table.concat(e.g.ramas, L" y ") .. C.FIN
  return table.concat(l, "\n")
end
local function Detalle(e)
  local _, _, sig = Cuenta(e)
  if not sig then return C.VERDE .. L"Todos los rangos aprendidos" .. C.FIN end
  local req = H.Requisito(e.g.rangos[1])
  if req then return "|cffff7070" .. req .. C.FIN end
  local f = e.g.rangos[sig]
  if f.origen == "instructor" or f.n then return (e.consejo and e.consejo.nota) and (C.GRIS .. e.consejo.nota .. C.FIN) or (C.GRIS .. table.concat(e.g.ramas, L" y ") .. C.FIN) end
  return H.TextoOrigen(f) or ""
end

local function FichaHec()
  local d = GL.DestinoInstructor and GL.DestinoInstructor()
  local e
  if elegidoH then for _, l in pairs(listas) do for _, x in ipairs(l) do if x.g == elegidoH then e = x end end end end
  local f = {}
  if d then f.boton = BotonIr(d); if f.boton then f.boton[1] = V.EnRuta(d) and f.boton[1] or FLECHA .. T("Instructor", "Trainer"); f.boton[3] = L"La flecha te lleva al instructor de tu clase de la ruta más cercano a tu paso." end end
  if e then
    local n, coste, sig = Cuenta(e)
    f.icono, f.hechizo, f.titulo, f.ayudaTitulo, f.ayudaTexto = IconoH(e.mejor), e.mejor, e.nombre, e.nombre, AyudaHechizo(e)
    f.info = (n > 0 and (C.VERDE .. T("Puedes aprenderlo ya", "You can learn it now") .. C.FIN .. (coste > 0 and ("  ·  " .. H.Dinero(coste)) or "")) or
      (not sig and (C.VERDE .. L"Todos los rangos aprendidos" .. C.FIN)) or (e.g.rangos[sig].n and (L"Siguiente rango: nivel " .. e.g.rangos[sig].n)) or T("Aún no", "Not yet"))
    f.gris = (e.consejo and e.consejo.nota) or table.concat(e.g.ramas, L" y ")
    f.boton2 = { T("Ver todo", "Show all"), function() elegidoH = nil; hec.Refrescar() end }
    return f
  end
  f.icono = GL.ICONO_HECHIZOS or (GL.RUTA and GL.RUTA.icono)
  if suma.ya and suma.ya > 0 then
    f.titulo = suma.ya == 1 and T("1 hechizo por aprender", "1 spell to learn") or (suma.ya .. T(" hechizos por aprender", " spells to learn"))
    f.info = T("Todos: ", "All: ") .. (GL.ingles and "est. " or "aprox. ") .. H.Dinero(suma.costeYa)
    f.gris = suma.yaRec > 0 and (T("La guía recomienda ", "The guide recommends ") .. C.VERDE .. suma.yaRec .. C.FIN .. " (" .. H.Dinero(suma.costeYaRec) .. ")") or nil
  else
    local sig = GL.SiguienteEntrenamiento and GL.SiguienteEntrenamiento(Nivel())
    f.titulo = L"Nada que aprender ahora"
    f.info = sig and (L"Vuelve al instructor al " .. sig .. ".") or L"Vuelve al instructor cuando subas de nivel."
    f.gris = #listas.sabidos .. T(" hechizos aprendidos", " spells learned")
    if f.boton then f.boton[4] = true end
  end
  return f
end
local function FilaHechizo(c, e)
  local n, coste, sig = Cuenta(e)
  local r = e.g.rangos
  local dato = n > 0 and (coste > 0 and H.Dinero(coste) or Consejo(e)) or (sig and r[sig].n and (C.GRIS .. L"nivel " .. C.FIN .. r[sig].n)) or nil
  c:Fila({ icono = IconoH(e.mejor), hechizo = e.mejor, gris = n == 0 and e.conocidos == 0, nombre = C.BLANCO .. e.nombre .. C.FIN .. (#r > 1 and (C.GRIS .. "  " .. e.conocidos .. "/" .. #r .. C.FIN) or ""),
    dato = dato, arribaDato = true, detalleAncho = true, detalle = ((n > 0 and coste > 0 and Consejo(e)) and (Consejo(e) .. "  ") or "") .. Detalle(e), activa = e.g == elegidoH, alto = 38,
    ayudaTexto = AyudaHechizo(e), alPulsar = function() elegidoH = elegidoH ~= e.g and e.g or nil; hec.Refrescar() end })
end
local function PrimerNivel(e) local _, _, s = Cuenta(e); return s and tonumber(e.g.rangos[s].n) or 99 end

if H then GL.PonerVista103("hechizos", {
  crear = function(v)
    hec = v
    v.s.tab = "aprender"
    GL.alHechizos103 = function() if v.panel:IsVisible() then v.Refrescar() end end
    v.panel:HookScript("OnHide", function() elegidoH = nil end)
  end,
  antes = function()
    local todos
    listas = { aprender = {}, luego = {}, sabidos = {} }
    todos, suma = H.Lista(H.Filtro())
    for _, e in ipairs(todos) do
      local l = e.estado == "disponible" and listas.aprender or (e.estado == "aprendido" and listas.sabidos) or listas.luego
      l[#l + 1] = e
    end
    for i, e in ipairs(listas.aprender) do e.orden = i + ((e.consejo and e.consejo.c == "comprar") and 0 or (e.consejo and e.consejo.c == "saltar") and 2000 or 1000) end
    table.sort(listas.aprender, function(a, b) return a.orden < b.orden end)
    for i, e in ipairs(listas.luego) do e.orden = PrimerNivel(e) * 1000 + i end
    table.sort(listas.luego, function(a, b) return a.orden < b.orden end)
  end,
  ficha = FichaHec,
  tabs = function() return { { "aprender", T("Aprender ", "Learn ") .. #listas.aprender }, { "luego", T("Más adelante ", "Later ") .. #listas.luego }, { "sabidos", T("Aprendidos ", "Learned ") .. #listas.sabidos } } end,
  cuerpo = function(v, c, tab)
    local claves = { H.TODAS }
    for _, e in ipairs(GL.RUTA.especialidades or {}) do claves[#claves + 1] = e end
    if #claves > 2 then
      local fila, usa = {}, H.Filtro()
      for _, k in ipairs(claves) do
        fila[#fila + 1] = { k == H.TODAS and L(H.TODAS) or k, function() H.Elegir(k); elegidoH = nil; v.Refrescar() end, k == usa,
          k == H.TODAS and L"Todos los hechizos de tu clase." or (k == "General" and L"Hechizos que usa cualquier especialización (utilidad, viaje, comida y bebida...)." or (L"Hechizos que usa la especialización " .. k .. ".")) }
      end
      c:Botones(fila, 22)
      c:Hueco(4)
    end
    if tab == "sabidos" then
      local celdas = {}
      for _, e in ipairs(listas.sabidos) do
        celdas[#celdas + 1] = { icono = IconoH(e.mejor), hechizo = e.mejor, activa = e.g == elegidoH, texto = #e.g.rangos > 1 and tostring(#e.g.rangos) or nil, ayudaTitulo = e.nombre, ayudaTexto = AyudaHechizo(e),
          alPulsar = function() elegidoH = elegidoH ~= e.g and e.g or nil; v.Refrescar() end }
      end
      c:Rejilla(celdas, 36, 7)
      if #celdas == 0 then c:Parrafo(T("Todavía no has aprendido ninguno de esta rama.", "You haven't learned any of these yet.")) end
      return
    end
    for _, e in ipairs(listas[tab] or {}) do FilaHechizo(c, e) end
    if #(listas[tab] or {}) == 0 then
      -- vacío útil: en Aprender, lo siguiente que viene
      c:Parrafo(tab == "aprender" and (#listas.luego > 0 and T("Nada que aprender ahora. Esto es lo próximo:", "Nothing to learn right now. Coming up:") or T("Ya lo sabes todo. No hace falta volver al instructor.", "You know everything. No need to visit the trainer again.")) or T("Ya tienes todo lo de esta lista.", "You already have everything on this list."))
      if tab == "aprender" then for i = 1, math.min(6, #listas.luego) do FilaHechizo(c, listas.luego[i]) end end
    end
  end,
}) end

------------------------------------------------------------------------
-- Clase
------------------------------------------------------------------------
local cla, elegidaC, filasC, nC = nil, nil, {}, 0
local LIBRO, PIEZA = "Interface\\Icons\\INV_Misc_Book_09", "Interface\\Icons\\INV_Chest_Cloth_17"
-- sin objeto conocido, un icono según lo que da la cadena
local POR_NOMBRE = { { "libro", "book", "INV_Misc_Book_09" }, { "bibliotec", "librar", "INV_Misc_Book_08" }, { "varita", "wand", "INV_Wand_01" }, { "bastón", "staff", "INV_Staff_13" }, { "celestial", "celestial", "INV_Staff_13" },
  { "orbe", "orb", "INV_Misc_Orb_01" }, { "espada", "sword", "INV_Sword_04" }, { "hacha", "axe", "INV_Axe_01" }, { "martillo", "hammer", "INV_Hammer_01" }, { "arco", "bow", "INV_Weapon_Bow_07" },
  { "escudo", "shield", "INV_Shield_04" }, { "yelmo", "helm", "INV_Helmet_03" }, { "guante", "glove", "INV_Gauntlets_04" }, { "prendas", "garments", "INV_Pants_08" }, { "inicial", "starter", "INV_Staff_08" },
  { "veneno", "poison", "Ability_Rogue_DualWeild" }, { "agua", "water", "INV_Drink_18" }, { "tótem", "totem", "Spell_Nature_StoneSkinTotem" }, { "templo sumergido", "sunken temple", "INV_Misc_Head_Dragon_Green" } }
local function IconoCadena(c)
  local id = (c.hechizos and c.hechizos[1]) or c.montura
  if id and H then local i = H.Icono(id); if i then return i, nil, id end end
  if c.objetoTotem then return V.IconoObjeto(c.objetoTotem) or LIBRO, c.objetoTotem end
  for i = #c.pasos, 1, -1 do
    local premios = GL.RecompensasMision and GL.RecompensasMision(c.pasos[i].q)
    if type(premios) == "table" then
      local it = premios[1]
      it = type(it) == "table" and (it.id or it[1]) or it
      if tonumber(it) then local ic = V.IconoObjeto(tonumber(it)); if ic then return ic, tonumber(it) end end
    end
  end
  local n = (c.titulo or ""):lower()
  for _, x in ipairs(POR_NOMBRE) do if n:find(x[1], 1, true) or n:find(x[2], 1, true) then return "Interface\\Icons\\" .. x[3] end end
  return PIEZA
end
local function Titulo(c) return (c.titulo:gsub("%s*%(opcional%)", ""):gsub("%s*%(optional%)", "")) end
local function EstadoTexto(f)
  if f.hecha then return C.VERDE .. L"Hecha" .. C.FIN end
  local c = f.cadena103
  if f.bloqueada103 then return C.GRIS .. T("Bloqueada", "Locked") .. C.FIN end
  if c.repetible then return C.GRIS .. T("Repetible", "Repeatable") .. C.FIN end
  return (f.hechas103 > 0 and C.AMARILLO or C.BLANCO) .. f.hechas103 .. T(" de ", " of ") .. f.total103 .. C.FIN
end
local function CadenasTab(tab)
  local r = {}
  for _, f in ipairs(filasC) do
    if f.cadena103 then
      local luego = Nivel() < (f.cadena103.nivel or 1)
      if (tab == "hechas" and f.hecha) or (not f.hecha and ((tab == "luego") == luego) and tab ~= "hechas") then r[#r + 1] = f end
    end
  end
  return r
end
local function FichaCla()
  local f
  for _, x in ipairs(filasC) do if x.cadena103 and x.clave983 == elegidaC then f = x end end
  if not f then for _, x in ipairs(filasC) do if x.cadena103 and x.abierta983 and x.destino then f = x; break end end end
  if not f then for _, x in ipairs(filasC) do if x.cadena103 and x.destino then f = x; break end end end
  local esp = DB().especializacion
  if not f then
    return { icono = GL.RUTA and GL.RUTA.icono, titulo = T("Misiones de clase", "Class quests"), info = nC == 0 and T("Ninguna en la guía", "None in the guide") or T("Nada pendiente a tu nivel", "Nothing pending at your level"),
      gris = nC > 0 and T("Pulsa una para ver sus pasos.", "Click one to see its steps.") or nil }
  end
  local c = f.cadena103
  local icono, objeto, hechizo = IconoCadena(c)
  local s = f.siguiente103
  return { icono = icono, objeto = objeto, hechizo = hechizo, titulo = Titulo(c), info = L"nivel " .. c.nivel .. "  ·  " .. EstadoTexto(f) .. ((not f.hecha and f.total103 > 1 and not c.repetible) and T(" misiones", " quests") or ""),
    gris = s and (T("Siguiente: ", "Next: ") .. s.n) or (c.nota or nil), ayudaTitulo = c.titulo, ayudaTexto = c.nota,
    barra = f.total103 > 1 and not c.repetible and { f.hecha and f.total103 or f.hechas103, f.total103 } or nil,
    boton = BotonIr(f.destino), boton2 = GL.AbrirEspecializacion and f.destino and { esp and L(esp) or L"Especialización", function() GL.AbrirEspecializacion() end, L"La rama de talentos que sigue la guía. Púlsalo para cambiarla." } or nil }
end
GL.PonerVista103("clase", {
  memoria = function(m) if m then elegidaC = m.e else return { e = elegidaC } end end,
  crear = function(v)
    cla = v
    v.s.tab = "ahora"
    local espera = 0
    v.panel:SetScript("OnUpdate", function(_, dt) espera = espera + dt; if espera >= 3 then espera = 0; if not (InCombatLockdown and InCombatLockdown()) then v.Refrescar() end end end)
    v.panel:HookScript("OnHide", function() elegidaC = nil end)
  end,
  antes = function() filasC, nC = GL.FilasClase103() end,
  ficha = FichaCla,
  tabs = function() return { { "ahora", T("Para tu nivel ", "For your level ") .. #CadenasTab("ahora") }, { "luego", T("Más adelante ", "Later ") .. #CadenasTab("luego") }, { "hechas", T("Hechas ", "Done ") .. #CadenasTab("hechas") } } end,
  cuerpo = function(v, c, tab)
    local mias = {}
    for _, f in ipairs(CadenasTab(tab)) do mias[f.clave983] = true end
    local dentro
    for _, f in ipairs(filasC) do
      if f.cadena103 then
        dentro = mias[f.clave983]
        if dentro then
          local k = f.cadena103
          local icono, objeto, hechizo = IconoCadena(k)
          local opc = (k.titulo:find("%(opcional%)") or k.titulo:find("%(optional%)")) and (C.GRIS .. T("opcional  ·  ", "optional  ·  ") .. C.FIN) or ""
          c:Fila({ icono = icono, objeto = objeto, hechizo = hechizo, gris = tab == "luego" or f.bloqueada103, sello = f.hecha and "hecho" or nil, nombre = C.BLANCO .. Titulo(k) .. C.FIN, dato = EstadoTexto(f), arribaDato = true,
            detalleAncho = true, detalle = opc .. (tab == "luego" and (C.AMARILLO .. L"nivel " .. k.nivel .. C.FIN .. "  ") or "") .. C.GRIS .. (f.siguiente103 and (T("Siguiente: ", "Next: ") .. f.siguiente103.n) or (k.nota or "")) .. C.FIN,
            activa = f.abierta983, destino = f.destino, hueco = not f.destino, ayudaTitulo = k.titulo, ayudaTexto = f.ayudaTexto,
            alPulsar = function() elegidaC = f.clave983; f.alPulsar(); v.Refrescar() end })
        end
      elseif dentro then
        c:Fila({ sangria = 14, icono = f.hecha and "Interface\\GossipFrame\\ActiveQuestIcon" or (f.llevo103 and "Interface\\GossipFrame\\ActiveQuestIcon") or "Interface\\GossipFrame\\AvailableQuestIcon", ladoIcono = 18, gris = f.hecha,
          coords = { 0, 1, 0, 1 }, nombre = (f.hecha and C.GRIS or C.BLANCO) .. f.numero103 .. ". " .. f.paso103.n .. C.FIN, sello = f.hecha and "hecho" or nil, detalle = f.estado103, destino = f.destino, hueco = not f.destino, ayudaTitulo = f.ayudaTitulo, ayudaTexto = f.ayudaTexto })
      end
    end
    if not next(mias) then
      c:Parrafo(nC == 0 and L"Tu clase no tiene misiones de clase importantes en la guía." or tab == "hechas" and T("Todavía no has terminado ninguna.", "You haven't finished any yet.") or tab == "luego" and T("No queda ninguna para más adelante.", "None left for later.") or
        T("Nada pendiente a tu nivel. Mira «Más adelante».", "Nothing pending at your level. Check \"Later\"."))
    end
  end,
  eventos = { "QUEST_LOG_UPDATE", "SPELLS_CHANGED" },
})
