-- Retoques.lua: textos y orden de la ruta base que no forman parte de la identidad de un paso.
-- Se aplican al arrancar, después de comprobar el guardado: los pasos, sus destinos y sus índices no cambian.
--   · frases para los pasos que solo traían nombres;
--   · el barco directo Puerto de Ventormenta - Auberdine (el de Menethil es un circuito de un solo sentido);
--   · la misión que ya no da experiencia;
--   · los puntos que no coinciden con la base de datos.
local _, GL = ...
if type(GL) ~= "table" then return end

------------------------------------------------------------------------
-- «Recoge [A] (PNJ) y [B] (PNJ). Completa los objetivos de [A]. Entrega [A] (PNJ).»; con una sola misión entera,
-- «Recoge [A] (PNJ), completa sus objetivos y entrégala.»
------------------------------------------------------------------------
local TIPO = { Recoger = "A", Objetivo = "C", Entregar = "T", Accept = "A", Objective = "C", ["Turn in"] = "T" }
local FRASE = {
  es = { A = "Recoge ", C = "Completa los objetivos de ", T = "Entrega ", N = "Habla con ", y = " y ", en = "En " },
  en = { A = "Accept ", C = "Complete the objectives of ", T = "Turn in ", N = "Talk to ", y = " and ", en = "In " },
}
local function Enumerar(l, y)
  if #l < 2 then return l[1] or "" end
  -- «e» ante sonido i en español
  local ultimo = l[#l]
  if y == " y " and ultimo:match("^%[?[Ii]") then y = " e " end
  return table.concat(l, ", ", 1, #l - 1) .. y .. ultimo
end
local function UnaSola(wp)
  local a, z = wp[1], wp[#wp]
  if #wp < 3 or a.a ~= "A" or z.a ~= "T" or not a.q or a.q ~= z.q or a.m ~= z.m then return nil end
  for i = 2, #wp - 1 do if wp[i].q ~= a.q or wp[i].a ~= "C" or wp[i].m ~= a.m then return nil end end
  local mision, da = tostring(a.n or ""):match("^[^:]+: (.*) %((.-)%)$")
  local toma = tostring(z.n or ""):match(" %(([^()]*)%)$")
  if not mision then return nil end
  if GL.ingles then
    return "Accept [" .. mision .. "] (" .. da .. "), complete its objectives and turn it in" .. (toma and toma ~= da and (" (" .. toma .. ")") or "") .. "."
  end
  return "Recoge [" .. mision .. "] (" .. da .. "), completa sus objetivos y entrégala" .. (toma and toma ~= da and (" (" .. toma .. ")") or "") .. "."
end
function GL.FrasesDestinos(wp)
  local una = UnaSola(wp)
  if una then return una end
  local F = GL.ingles and FRASE.en or FRASE.es
  local frases, tipo, lista, zona = {}, nil, {}, nil
  local varias, donde
  for _, d in ipairs(wp) do varias = varias or (wp[1] and d.m ~= wp[1].m) end
  local function Cerrar()
    if tipo and #lista > 0 then
      local verbo = F[tipo]
      if donde then verbo = donde .. verbo:sub(1, 1):lower() .. verbo:sub(2); donde = nil end
      frases[#frases + 1] = verbo .. Enumerar(lista, F.y) .. "."
    end
    lista = {}
  end
  for _, d in ipairs(wp) do
    local n = tostring(d.n or "")
    local pre, resto = n:match("^([^:]+): (.+)$")
    local t = pre and TIPO[pre]
    if not t then t, resto = "N", n end
    local cambia = varias and d.m ~= zona
    if tipo and (t ~= tipo or cambia) then Cerrar() end
    tipo = t
    if cambia then
      zona = d.m
      local z = GL.ZonaDestinoGuiaR11 and GL.ZonaDestinoGuiaR11(d) or d.z
      if z and z ~= "" then donde = F.en .. z .. ": " end
    end
    if t ~= "N" then
      local mision, pnj = resto:match("^(.*) (%b())$")
      resto = "[" .. (mision or resto) .. "]" .. (pnj and (" " .. pnj) or "")
    end
    if lista[#lista] ~= resto then lista[#lista + 1] = resto end
  end
  Cerrar()
  return table.concat(frases, " ")
end

------------------------------------------------------------------------
-- Textos sueltos: { español, inglés }
------------------------------------------------------------------------
local TEXTO = {
  menethil = { "En el muelle de Auberdine coge el barco al Puerto de Menethil (solo va en ese sentido) y activa el vuelo con Shellei Brondir.",
    "At the Auberdine dock take the boat to Menethil Harbor (it only runs that way) and activate the flight point with Shellei Brondir." },
  aVentormenta = { "Vuela de Menethil a Ventormenta. También puedes volver en el barco directo de Auberdine al puerto de Ventormenta.",
    "Fly from Menethil to Stormwind. You can also return on the direct boat from Auberdine to Stormwind Harbor." },
  amor = { "Vuelve a Auberdine y entrega [Un amor eterno] a Cerellean Zarpablanca.",
    "Go back to Auberdine and turn in [For Love Eternal] to Cerellean Whiteclaw." },
  elfo = { " Hay también un barco directo de Auberdine al puerto de Ventormenta, pero este camino te deja activados los vuelos de Menethil, Thelsamar y Forjaz.",
    " There is also a direct boat from Auberdine to Stormwind Harbor, but this way you learn the flight points of Menethil, Thelsamar and Ironforge." },
}
local PARTES = {
  -- barco a Auberdine desde Ventormenta, sin cruzar Los Humedales a nivel 18
  { "En el muelle de Menethil coge el barco a Auberdine (Costa Oscura).",
    "Vuela o ve en tranvía a Ventormenta y, en su puerto, coge el barco directo a Auberdine (Costa Oscura)." },
  { "At the Menethil dock take the boat to Auberdine (Darkshore).",
    "Fly or take the tram to Stormwind and, at its harbor, take the direct boat to Auberdine (Darkshore)." },
  { " y acepta [Justicia para bandidos] y [Cazador de bolsas de agua].",
    " y acepta [Justicia para bandidos]. [Cazador de bolsas de agua] ya no da experiencia: no hace falta." },
  { " and accept [Wastewander Justice] and [Water Pouch Bounty].",
    " and accept [Wastewander Justice]. [Water Pouch Bounty] no longer gives experience: you can leave it." },
  { "para las dos misiones; después [Más justicia para bandidos]", "para [Justicia para bandidos]; después [Más justicia para bandidos]" },
  { "for both quests; then [More Wastewander Justice]", "for [Wastewander Justice]; then [More Wastewander Justice]" },
}
-- Puntos que no coinciden con QuestieDB Forever 1.1.14 ni 1.1.16: { acción, mapa, x, y } de la base.
local PUNTO = {
  [388] = { { "A", 1453, 76.4, 63.7 }, { "T", 1453, 76.4, 63.7 } },   -- Nikova Raskol
  [602] = { { "T", 1416, 14.2, 59.7 } },                              -- Ansirem, en Dalaran
  [603] = { { "A", 1416, 14.2, 59.7 } },
  [5821] = { { "A", 1443, 66.5, 37.5 } },                             -- caravana Gizelton
  [5943] = { { "A", 1443, 45.4, 75.3 } },
  [8284] = { { "C", 1451, 23.5, 11.3 } },
}
-- 10.2.2: vuelos, compras y viajes sin misión que se dan por hechos solos. Va aquí y no en la ruta porque «comprobar» forma parte
-- de la identidad del paso que se guarda con el progreso: cambiarlo en la ruta impide cargar un guardado anterior.
local COMPROBAR = {   -- por el PNJ del paso
  [523] = { llegar = 1453 },                         -- Thor: vuelo a Ventormenta
  [4897] = { objetos = { 3713 }, mision = 1218 },    -- Helenia Olden: especias para Jarl
  [2995] = { vuelo = "Cima del Trueno" },
  [10378] = { vuelo = "Taurajo" },
  [2858] = { vuelo = "Bahía del Botín" },
}
local function Comprobacion(p)
  local d = p.wp and #p.wp == 1 and p.wp[1]
  local c = d and not d.q and not p.comprobar and not p.meta and not p.extra and COMPROBAR[d.npc]
  if c then p.comprobar = { llegar = c.llegar, objetos = c.objetos, mision = c.mision, vuelo = c.vuelo and GL.LC(c.vuelo) } end
end
local function Situar(wp)
  for _, d in ipairs(wp or {}) do
    for _, c in ipairs(PUNTO[d.q] or {}) do
      if d.a == c[1] and d.m == c[2] then d.x, d.y = c[3], c[4] end
    end
  end
end
local function Sustituir(t)
  for _, par in ipairs(PARTES) do
    local a, b = t:find(par[1], 1, true)
    if a then t = t:sub(1, a - 1) .. par[2] .. t:sub(b + 1) end
  end
  return t
end
local function Tiene(p, q, a)
  for _, w in ipairs(p.wp or {}) do if w.q == q and w.a == a then return true end end
  return false
end
-- Los tres pasos de vuelta de Costa Oscura para humanos, enanos y gnomos.
local function Costa(p)
  if p.extra or p.meta then return nil end
  local c = p.comprobar
  if c and c.vuelo == "Menethil" and p.nivel == 18 then return "menethil" end
  if c and c.llegar == 1453 and p.nivel == 20 then return "aVentormenta" end
  if Tiene(p, 963, "T") and #p.wp == 1 and p.nivel == 18 then return "amor" end
end
local function VaAAuberdine(pasos)
  local hay = {}
  for _, p in ipairs(pasos) do local k = Costa(p); if k then hay[k] = p end end
  return hay.menethil and hay.aVentormenta and hay.amor and hay or nil
end

function GL.RetocarRuta(r)
  if type(r) ~= "table" or r.propia or not r.inicio or r.retocada then return end
  r.retocada = true
  GL.frasesRuta = true
  local i = GL.ingles and 2 or 1
  for _, s in ipairs(r.secciones or {}) do
    local costa = r.faccion == "Alliance" and VaAAuberdine(s.pasos)
    for _, p in ipairs(s.pasos) do
      Situar(p.wp)
      Comprobacion(p)
      if type(p.t) == "string" and not p.resumenDestinos and not p.meta then
        local k = costa and Costa(p)
        if k then p.t = TEXTO[k][i]
        elseif costa or p.nivel == 44 then p.t = Sustituir(p.t) end
        if r.inicio == "Teldrassil" and p.nivel == 19 and p.comprobar and p.comprobar.vuelo == "Menethil" then p.t = p.t .. TEXTO.elfo[i] end
      end
    end
  end
end

-- Orden de visita de los pasos base de una sección: el vuelo de Menethil se activa al volver de Costa Oscura, y se
-- llega a Ventormenta antes de seguir en Poniente. Recibe y devuelve entradas de Itinerario.lua.
-- 10.2.1: además, un paso suelto del otro continente se visita cuando ya se está allí (antes: dos viajes más por paso).
-- 10.2.2: { tras = destino, paso, paso... } o { antes = destino, paso... }. Cada paso se reconoce por un destino suyo, «misión:acción».
-- Los que se mueven conservan su orden entre ellos. Ninguno adelanta a una misión de la que dependa ni a su nivel.
local MOVER = {
  Alliance = {
    { antes = "4101:A", "1015:A" },   -- Ventormenta, viniendo de las Tierras de la Peste; después, Frondavil
    { tras = "4289:A", "5051:A" },   -- Tierras de la Peste del Oeste: la otra mitad del amuleto, junto a [La pequeña Pamela]
    { tras = "3942:A", "8460:A", "5155:A" },   -- Frondavil: las tres visitas seguidas
    { tras = "1175:T", "1110:T", "1387:A", "1387:C" },   -- las dos entregas de las Mil Agujas juntas; después, Desolace de una vez
    { tras = "221:A", "66:A", "323:A" },   -- Villa Oscura, seguido
    { tras = "91:A", "132:T" },   -- Poniente y Ventormenta con la nota, al acabar en Crestagrana
    { tras = "965:T", "6343:T" },   -- elfos de la noche: Rut'theran en el viaje de vuelta
    { tras = "151:T", "12:A" },   -- Colina del Centinela: las dos partes seguidas
    { tras = "151:T", "98021:T" },   -- Zephras: la misma parada
    { tras = "66:A", "266:A", "453:A", "268:A" },   -- Villa Oscura: la posada, en la misma visita
  },
  Horde = {
    { tras = "629:T", "1136:A" },   -- Cima del Trueno, Alterac y vuelta: al acabar en la Vega de Tuercespina
    { tras = "1125:A", "4293:A" },   -- Entrañas: las dos muestras de babosa al mismo químico
    { tras = "6461:A", "6548:C", "6548:T" },   -- Sierra Espolón, en un solo viaje
    { tras = "893:A", "878:A", "5052:C" },   -- el sur de Los Baldíos, en un solo viaje
    { tras = "672:T", "552:A", "556:C", "556:T" },   -- Trabalomas, después de Arathi
    { tras = "1366:T", "5381:A", "5381:C" },   -- Desolace, seguido
    { tras = "1062:A", "3924:A" },   -- el noreste de Los Baldíos con los invasores goblin
    { tras = "846:A", "879:A", "879:C", "906:T" },   -- Los Baldíos, después de Sierra Espolón
    { tras = "93165:T", "94491:T", "93065:T", "92646:A" },   -- Zephras: el final de la isla, con todo entregado
    { tras = "94488:T", "94896:T", "92708:A" },   -- Zephras: entregas en el campamento, juntas
    { tras = "93165:T", "94488:T", "94896:T", "92708:A" },   -- Zephras: lo mismo, antes del final
    { tras = "6503:T", "1195:A" },   -- Vallefresno, seguido
    { tras = "1062:A", "6548:A", "852:A" },   -- Los Baldíos, seguido
    { tras = "784:T", "815:A" },   -- Durotar: se recoge al pasar por Cerrotajo
  },
}
local function Es(p, d)
  local q, a = d:match("^(%d+):(%a)$")
  return Tiene(p, tonumber(q), a)
end
local function Agrupar(entradas)
  for _, m in ipairs(GL.RUTA and MOVER[GL.RUTA.faccion] or {}) do
    local mueve, a, algo = {}, nil, false
    for _, e in ipairs(entradas) do
      for _, d in ipairs(m) do if Es(e.p, d) then mueve[e], algo = true, true end end
      if not a and Es(e.p, m.antes or m.tras) then a = e end
    end
    if algo and a and not mueve[a] then
      local l = {}
      local function Poner() for _, e in ipairs(entradas) do if mueve[e] then l[#l + 1] = e end end end
      for _, e in ipairs(entradas) do
        if e == a and m.antes then Poner() end
        if not mueve[e] then l[#l + 1] = e end
        if e == a and m.tras then Poner() end
      end
      entradas = l
    end
  end
  return entradas
end

function GL.OrdenarBase(entradas)
  local pasos = {}
  for k, e in ipairs(entradas) do pasos[k] = e.p end
  local costa = GL.RUTA and GL.RUTA.faccion == "Alliance" and VaAAuberdine(pasos)
  if not costa then return Agrupar(entradas) end
  local salida, mover = {}, {}
  for _, e in ipairs(entradas) do
    if e.p == costa.menethil then mover[1] = e elseif e.p == costa.aVentormenta then mover[2] = e end
  end
  for _, e in ipairs(entradas) do
    if e ~= mover[1] and e ~= mover[2] then salida[#salida + 1] = e end
    if e.p == costa.amor then salida[#salida + 1] = mover[1]; salida[#salida + 1] = mover[2] end
  end
  return salida
end
