-- VistaMascotas103.lua (10.2.4): Mascotas del cazador y demonios del brujo, con la ficha de siempre arriba.
--  · Cazador: cada familia con su icono; dentro, las bestias que ya puedes domar con su nivel, su zona y la flecha.
--  · Mis mascotas: la que llevas, cómo está, qué come y qué sabe; y las del establo.
--  · Establos: los maestros de establos y los instructores de mascotas, primero los de tu zona.
--  · Rangos: cada habilidad con sus rangos y la bestia que los enseña, si está documentada.
--  · Brujo: cada demonio con su misión y la flecha; y los grimorios de cada uno.
-- Los datos son los de Mascotas.lua, Bestias.lua y CazadorBrujo94.lua: aquí solo se pintan. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 or not GL.Mascotas103 then return end
local V, C, L, M = GL.V103, GL.colores, GL.L, GL.Mascotas103
local T = V.T
local LC = GL.LC or L
local FLECHA = GL.Icono("→", 240, 235, 255) .. "  "
local function DB() return GuiaAventureroDB or {} end
local function Ic(n) return "Interface\\Icons\\" .. n end
local function Pide(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  for i = 2, 8 do if issecretvalue and issecretvalue(r[i]) then r[i] = nil end end
  return unpack(r, 2, 8)
end
local function Hay() return Pide(UnitExists, "pet") and true or false end
local function Mas(cerrado) return C.GRIS .. (cerrado and "  +" or "  –") .. C.FIN end

local IHAB = { mordisco = "Ability_Druid_FerociousBite", zarpa = "Ability_Druid_Rake", carrera = "Ability_Druid_Dash", picado = "Spell_Shadow_BurningSpirit", acechar = "Ability_Druid_SupriseAttack",
  aullido = "Ability_Hunter_Pet_Wolf", cargar = "Ability_Hunter_Pet_Boar", chillido = "Ability_Hunter_Pet_Bat", aliento = "Spell_Nature_Lightning", veneno = "Ability_PoisonSting", escudo = "Ability_Hunter_Pet_Turtle",
  pisoton = "Ability_Hunter_Pet_Gorilla", danza = "Ability_Rogue_Feint", mio = "Ability_Warrior_Disarm", pellizco = "Ability_Hunter_Pet_Crab", vapulear = "INV_Misc_MonsterClaw_03", sonico = "Spell_Holy_Silence",
  desmembrar = "Ability_Hunter_Pet_Crocolisk", tendones = "Ability_ShockWave", salvaje = "Ability_Druid_Disembowel", telarana = "Spell_Nature_Web", polvo = "Ability_Hunter_Pet_TallStrider", encogerse = "Ability_Druid_Cower" }
local function Habilidad(h) return GL.HabilidadBestia and GL.HabilidadBestia(h, true) or h end
local function Ayuda(h) local t = GL.HabilidadBestia and GL.HabilidadBestia(h) or ""; return (t:gsub("^[^:]*:%s*", "")) end
local function Destino(b)
  if b.familiaPendiente or not (b.m and b.x) then return nil end
  local d = { m = b.m, x = b.x, y = b.y, n = GL.clienteIngles and (b.ing or LC(b.n)) or b.n, z = LC(b.zona) }
  return V.Valido(d) and d or nil
end

local fam, bestia, demonio, abiertos = nil, nil, nil, {}   -- lo elegido; abiertos[clave] = plegado al revés de como empieza

------------------------------------------------------------------------
-- La ficha
------------------------------------------------------------------------
local FELIZ = { { "Descontenta", "Unhappy", "|cffff7070" }, { "Normal", "Content", C.AMARILLO }, { "Contenta", "Happy", C.VERDE } }
local function FichaMascota()
  local nombre, nivel = Pide(UnitName, "pet"), Pide(UnitLevel, "pet")
  local come = { Pide(GetPetFoodTypes) }
  local feliz = M.EsCazador() and FELIZ[Pide(GetPetHappiness) or 0] or nil
  local xp, max = Pide(GetPetExperience)
  local gris = M.EsCazador() and #come > 0 and (T("Come ", "Eats ") .. table.concat(come, ", "):lower()) or nil
  if feliz and feliz ~= FELIZ[3] then gris = T("Dale de comer: hará más daño.", "Feed it: it will deal more damage.") .. (gris and ("  " .. gris) or "") end
  return { icono = Pide(GetPetIcon) or Ic(M.EsCazador() and "Ability_Hunter_BeastTaming" or "Spell_Shadow_SummonImp"),
    pintarImagen = SetPortraitTexture and function(t) t:SetTexCoord(0, 1, 0, 1); pcall(SetPortraitTexture, t, "pet") end or nil,
    titulo = (nombre or "?") .. (nivel and nivel > 0 and (C.GRIS .. "  " .. T("nivel ", "level ") .. nivel .. C.FIN) or ""),
    info = (M.Familia() or "") .. (feliz and ("  ·  " .. feliz[3] .. T(feliz[1], feliz[2]) .. C.FIN) or ""), gris = gris,
    barra = type(xp) == "number" and type(max) == "number" and max > 0 and { xp, max } or nil }
end
local function FichaBestia(b)
  local f = M.FamiliaDe(b.f) or {}
  local d = Destino(b)
  return { icono = f.icono, titulo = M.Nombre(b), info = (M.EsRara(b) and ("|cffd8dde8" .. T("Rara", "Rare") .. C.FIN .. "  ·  ") or "") .. T("Nivel ", "Level ") .. (b.nv or "?") .. "  ·  " .. L(b.zona or "?"),
    gris = b.v and (T("Ataca cada ", "Attacks every ") .. string.format("%.1f s", b.v) .. (b.v < 2 and T(", rápida", ", fast") or "")) or nil, ayudaTexto = b.otras and (T("También en ", "Also in ") .. L(b.otras)) or nil,
    boton = d and { V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or FLECHA .. T("Llévame", "Take me"), function() V.Viajar(d) end, d.n } or nil }
end
local function FichaDemonio(d)
  local como = M.Como(d)
  local dest = como and { m = como[4], x = como[5], y = como[6], n = LC(como[2]), z = LC(como[3]) }
  if dest and not V.Valido(dest) then dest = nil end
  local sabe = M.Conoce(d)
  return { icono = d.icono, hechizo = d.hechizo, apagado = not sabe, titulo = M.Nombre(d), info = sabe and (C.VERDE .. T("Ya sabes invocarlo", "You can summon it") .. C.FIN) or (T("Desde el nivel ", "From level ") .. d.nivel),
    gris = GL.ingles and d.rolEN or L(d.rol),
    boton = dest and not sabe and { V.EnRuta(dest) and T("Volver a mi paso", "Resume guide") or FLECHA .. T("Empezar su misión", "Start its quest"), function() V.Viajar(dest) end, dest.n } or nil }
end

------------------------------------------------------------------------
-- Cazador
------------------------------------------------------------------------
local function FilaBestia(c, b, v)
  local tengo = M.LaTengo(b)
  local f = M.FamiliaDe(b.f) or {}
  c:Fila({ icono = b.icono or f.icono, ladoIcono = 26, gris = (b.min or 1) > M.Nivel(), sello = tengo and "hecho" or nil, activa = b == bestia,
    nombre = M.Nombre(b) .. (M.EsRara(b) and ("  |cffd8dde8" .. T("rara", "rare") .. C.FIN) or ""), detalle = L(b.zona or "?"),
    dato = GL.ColorNivel103(b.min or 1, tonumber((b.nv or ""):match("(%d+)$"))) .. (b.nv or "?") .. C.FIN, destino = Destino(b), hueco = true, alto = 36,
    ayudaTitulo = M.Nombre(b), ayudaTexto = (tengo and (T("Ya la tienes.", "You already have it.") .. "\n") or "") .. (b.v and (T("Ataca cada ", "Attacks every ") .. string.format("%.1f s", b.v)) or ""),
    alPulsar = function() bestia = bestia ~= b and b or nil; v.Refrescar() end })
end
local function CuerpoFamilias(v, c)
  local todas = GL.bestias and GL.bestias.familias or {}
  local pf = M.Bestias()
  local mia = Hay() and M.Familia()
  if not fam then
    local l = {}
    for _, f in ipairs(todas) do
      local n = M.Nombre(f)
      l[#l + 1] = { f.f, n, f.icono, (f.cuantas or 0) .. T(" bestias", " beasts") .. "\n" .. T("Come ", "Eats ") .. L(f.dieta or "?"):lower() }
    end
    local elegida
    for _, f in ipairs(todas) do if mia and (mia == f.n or mia == f.ing) then elegida = f.f end end
    c:Fichas(l, elegida, function(id) fam, bestia = id, nil; v.s.px = {}; v.Refrescar() end, 3)
    c:Parrafo(C.GRIS .. (M.Nivel() < M.NIVEL_DOMA and T("Al nivel 10, tu instructor te da la misión para domar la primera.", "At level 10 your trainer gives you the quest to tame your first one.")
      or T("Pulsa una familia para ver sus bestias y dónde están.", "Click a family to see its beasts and where they are.")) .. C.FIN)
    return
  end
  local f = M.FamiliaDe(fam)
  c:Botones({ { "‹  " .. T("Todas las familias", "All families"), function() fam, bestia = nil, nil; v.s.px = {}; v.Refrescar() end } }, 23)
  c:Hueco(3)
  c:Grupo(T("Qué puede aprender", "What it can learn"), nil, nil, nil, nil, nil, Ic("INV_Misc_Book_11"))
  for _, h in ipairs(f.hab or {}) do c:Fila({ icono = Ic(IHAB[h] or "INV_Misc_QuestionMark"), ladoIcono = 22, nombre = Habilidad(h), detalle = Ayuda(h), alto = 34, ayudaTexto = Ayuda(h) }) end
  local ya, luego = {}, {}
  for _, b in ipairs(pf[fam] or {}) do local l = (b.min or 1) <= M.Nivel() and ya or luego; l[#l + 1] = b end
  table.sort(ya, function(a, b) if (a.min or 1) ~= (b.min or 1) then return (a.min or 1) > (b.min or 1) end return a.npc < b.npc end)
  table.sort(luego, function(a, b) if (a.min or 1) ~= (b.min or 1) then return (a.min or 1) < (b.min or 1) end return a.npc < b.npc end)
  c:Grupo(T("De tu nivel o menos", "Your level or lower"), tostring(#ya), nil, nil, nil, nil, Ic("Ability_Hunter_BeastTaming"))
  for _, b in ipairs(ya) do FilaBestia(c, b, v) end
  if #ya == 0 then c:Parrafo(C.GRIS .. T("Todavía ninguna.", "None yet.") .. C.FIN) end
  if #luego > 0 then
    local cerrado = not abiertos.luego
    c:Grupo(T("Más adelante", "Later on"), #luego .. Mas(cerrado), function() abiertos.luego = cerrado; v.Refrescar() end, nil, nil, nil, Ic("INV_Misc_PocketWatch_01"), true)
    if not cerrado then for _, b in ipairs(luego) do FilaBestia(c, b, v) end end
  end
  c:Parrafo(C.GRIS .. T("Los sitios son de referencia: comprueba en el juego que se deje domar.", "Locations are for reference: check in game that it can be tamed.") .. C.FIN)
end
local function CuerpoMias(v, c)
  if Hay() then
    local sabe = M.Habilidades()
    if #sabe > 0 then
      c:Grupo(T("Lo que sabe", "What it knows"), tostring(#sabe), nil, nil, nil, nil, Ic("INV_Misc_Book_11"))
      for i = 1, 10 do
        local nombre, icono, fija = Pide(GetPetActionInfo, i)
        if nombre and not fija then c:Fila({ icono = icono or Ic("INV_Misc_QuestionMark"), ladoIcono = 22, nombre = nombre, alto = 28 }) end
      end
    end
    local total, gastados = Pide(GetPetTrainingPoints)
    if type(total) == "number" then c:Fila({ icono = Ic("INV_Misc_Note_05"), ladoIcono = 22, nombre = T("Puntos para enseñarle", "Training points left"), dato = C.BLANCO .. (total - (gastados or 0)) .. C.FIN, alto = 28 }) end
    local lealtad = Pide(GetPetLoyalty)
    if lealtad then c:Fila({ icono = Ic("Ability_Hunter_BeastSoothe"), ladoIcono = 22, nombre = L"Lealtad", dato = C.BLANCO .. lealtad .. C.FIN, alto = 28 }) end
  end
  local est, huecos = DB().establo or {}, tonumber(DB().huecosEstablo)
  c:Grupo(T("En el establo", "In the stable"), huecos and (#est .. "/" .. huecos) or nil, nil, nil, nil, nil, Ic("Ability_Hunter_BeastCall"))
  for _, p in ipairs(est) do c:Fila({ icono = p.icono or Ic("Ability_Hunter_BeastCall"), nombre = tostring(p.n), detalle = (p.f or "?") .. (p.nv and ("  ·  " .. T("nivel ", "level ") .. p.nv) or ""), alto = 38 }) end
  for _ = #est + 1, huecos or 0 do c:Fila({ icono = Ic("INV_Box_PetCarrier_01"), gris = true, ladoIcono = 24, nombre = C.GRIS .. T("Hueco libre", "Free slot") .. C.FIN, alto = 30 }) end
  if not huecos then c:Parrafo(C.GRIS .. T("Abre el establo una vez para apuntar las que guardas.", "Open the stable once to record the ones you keep.") .. C.FIN) end
end
local function ListaPNJ(c, titulo, lista, icono)
  c:Grupo(titulo, tostring(#lista), nil, nil, nil, nil, Ic(icono))
  local mapa = Pide(C_Map and C_Map.GetBestMapForUnit, "player")
  for _, p in ipairs(lista) do
    local d = { m = p.m, x = p.x, y = p.y, n = LC(p.n), z = LC(p.zona) }
    c:Fila({ icono = Ic(icono), ladoIcono = 24, nombre = L(p.n), detalle = L(p.zona), dato = p.m == mapa and (C.VERDE .. T("en tu zona", "in your zone") .. C.FIN) or nil, destino = V.Valido(d) and d or nil, hueco = true, alto = 36 })
  end
end
local ROMANO = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII" }
local function CuerpoRangos(v, c)
  local R = GL._rangosMascota
  local nivel, suyo = M.Nivel(), Hay() and Pide(UnitLevel, "pet") or nil
  local tr = GL.RangosInstructorMascota and GL.RangosInstructorMascota() or {}
  if #tr > 0 then
    local cerrado = not abiertos.instructor
    c:Grupo(T("Las enseña el instructor", "Taught by the trainer"), #tr .. Mas(cerrado), function() abiertos.instructor = cerrado; v.Refrescar() end, nil, nil, nil, Ic("INV_Misc_Book_06"))
    for _, f in ipairs(cerrado and {} or tr) do
      local sabe = GL.HechizoORangoConocido and GL.HechizoORangoConocido(f.id) or GL.ConocidoFuera and GL.ConocidoFuera(f.id)
      c:Fila({ icono = V.IconoHechizo(f.id) or Ic("INV_Misc_Book_06"), gris = nivel < f.n, ladoIcono = 24, sello = sabe and "hecho" or nil, nombre = T(f.es, f.en) .. " " .. (ROMANO[f.rango] or f.rango),
        detalle = T("Mascota de nivel ", "Pet level ") .. f.nivelMascota, dato = GL.ColorNivel103(f.n, f.n) .. f.n .. C.FIN, alto = 34, ayudaTexto = f.coste and f.coste > 0 and GL.Dinero and (T("Cuesta sobre ", "Costs about ") .. GL.Dinero(f.coste)) or nil })
    end
  end
  c:Parrafo(C.GRIS .. (#tr > 0 and T("Las demás se aprenden", "The rest are learned") or T("Se aprenden", "They are learned")) .. T(" domando una bestia que las sepa y usándola.", " by taming a beast that knows them and using it.") .. C.FIN)
  for _, e in ipairs(R and R.RANGOS or {}) do
    local h, niveles = e[1], e[2]
    local clave = "r" .. h
    local cerrado = not abiertos[clave]
    local fams = {}
    for _, f in pairs(R.Familias(h)) do fams[#fams + 1] = M.Nombre(f) end
    table.sort(fams)
    c:Grupo(Habilidad(h), #niveles .. (#niveles == 1 and T(" rango", " rank") or T(" rangos", " ranks")) .. Mas(cerrado), function() abiertos[clave] = cerrado; v.Refrescar() end, Habilidad(h), Ayuda(h) .. "\n" .. table.concat(fams, ", "),
      nil, Ic(IHAB[h] or "INV_Misc_QuestionMark"))
    for i, n in ipairs(cerrado and {} or niveles) do
      local todas = R.Maestras(h, i, nil, true)
      c:Fila({ icono = Ic(IHAB[h] or "INV_Misc_QuestionMark"), gris = suyo and suyo < n or nil, ladoIcono = 22, nombre = Habilidad(h) .. " " .. (ROMANO[i] or i), dato = GL.ColorNivel103(n, n, suyo) .. T("nv. ", "lv. ") .. n .. C.FIN, alto = 28,
        detalle = #todas == 0 and (C.GRIS .. T("Falta confirmar qué bestia la enseña", "Which beast teaches it is unconfirmed") .. C.FIN) or nil })
      for _, b in ipairs(todas) do FilaBestia(c, b, v) end
    end
  end
end

------------------------------------------------------------------------
-- Brujo
------------------------------------------------------------------------
local function CuerpoDemonios(v, c)
  for _, d in ipairs(GL.demonios or {}) do
    local sabe, abre = M.Conoce(d), demonio == d
    c:Fila({ icono = d.icono, gris = not sabe, sello = sabe and "hecho" or nil, activa = abre, nombre = M.Nombre(d), detalle = GL.ingles and d.rolEN or L(d.rol), alto = 38,
      dato = sabe and (C.VERDE .. T("lo tienes", "you have it") .. C.FIN) or (GL.ColorNivel103(d.nivel, d.nivel) .. d.nivel .. C.FIN), arribaDato = true,
      alPulsar = function() demonio = not abre and d or nil; v.Refrescar() end })
    if abre then
      local como = M.Como(d)
      if como then c:Fila({ icono = "Interface\\GossipFrame\\AvailableQuestIcon", coords = { 0, 1, 0, 1 }, ladoIcono = 18, sangria = 14, nombre = L(como[1]), detalle = L(como[2]) .. "  ·  " .. L(como[3]), detalleAncho = true, alto = 36, ayudaTitulo = L"Misión", ayudaTexto = L(como[1]) })
      elseif d.entrenador then c:Parrafo(GL.ingles and d.entrenadorEN or L(d.entrenador)) end
      for i, h in ipairs(d.hab or {}) do
        local t = GL.ingles and d.habEN and d.habEN[i] or L(h)
        local n, que = t:match("^([^:]+):%s*(.+)$")
        c:Parrafo(C.BLANCO .. (n or t) .. C.FIN .. (que and (C.GRIS .. "  " .. que .. C.FIN) or ""), 14)
      end
      c:Hueco(4)
    end
  end
end
local function CuerpoGrimorios(v, c)
  local nivel = M.Nivel()
  for _, d in ipairs(GL.demonios or {}) do
    local filas, siguiente = {}, nil
    for _, e in ipairs(M.Rangos) do
      if e[1] == d.hechizo then for i, n in ipairs(e[4]) do if e[5][i] ~= 0 then filas[#filas + 1] = { e = e, i = i, n = n, id = e[5][i] }; if n > nivel then siguiente = math.min(siguiente or 99, n) end end end end
    end
    if #filas > 0 then
      table.sort(filas, function(a, b) if a.n ~= b.n then return a.n < b.n end return a.id < b.id end)
      local clave = "g" .. d.hechizo
      local cerrado = abiertos[clave]
      if cerrado == nil then cerrado = not M.Conoce(d) end
      c:Grupo(M.Nombre(d) .. (d.hechizo == 712 and T(" e Íncubo", " and Incubus") or ""), (siguiente and (T("el siguiente, al ", "next at ") .. siguiente) or "") .. Mas(cerrado), function() abiertos[clave] = not cerrado; v.Refrescar() end, nil, nil, nil, d.icono, not M.Conoce(d))
      for _, x in ipairs(cerrado and {} or filas) do
        c:Fila({ icono = V.IconoObjeto(x.id) or Ic("INV_Misc_Book_06"), objeto = x.id, gris = x.n > nivel, ladoIcono = 22, nombre = (x.n > nivel and C.GRIS or C.BLANCO) .. T(x.e[2], x.e[3]) .. " " .. (ROMANO[x.i] or x.i) .. C.FIN,
          dato = GL.ColorNivel103(x.n, x.n) .. T("nv. ", "lv. ") .. x.n .. C.FIN, alto = 28 })
      end
    end
  end
  c:Parrafo(C.GRIS .. T("Se compran al instructor y se usan con ese demonio invocado.", "Buy them from the trainer and use them with that demon out.") .. C.FIN)
end

------------------------------------------------------------------------
GL.PonerVista103("mascotas", {
  crear = function(v)
    local espera = 0
    v.panel:SetScript("OnUpdate", function(_, dt) espera = espera + dt; if espera >= 4 then espera = 0; if not (InCombatLockdown and InCombatLockdown()) then v.Refrescar() end end end)
  end,
  alIr = function() bestia, demonio = nil, nil end,
  ficha = function(v)
    if bestia then return FichaBestia(bestia) end
    if demonio then return FichaDemonio(demonio) end
    if v.s.tab == "familias" and fam then
      local f = M.FamiliaDe(fam)
      local mia = Hay() and M.Familia()
      return { icono = f.icono, titulo = M.Nombre(f), info = (f.cuantas or 0) .. T(" bestias", " beasts") .. (mia and (mia == f.n or mia == f.ing) and ("  ·  " .. C.VERDE .. T("como la tuya", "like yours") .. C.FIN) or ""), gris = T("Come ", "Eats ") .. L(f.dieta or "?"):lower() }
    end
    if Hay() then return FichaMascota() end
    if M.EsCazador() then
      return { icono = Ic("Ability_Hunter_BeastTaming"), titulo = T("Sin mascota fuera", "No pet out"), info = M.Nivel() < M.NIVEL_DOMA and T("La primera, al nivel 10", "Your first one at level 10") or T("Llámala o doma una nueva", "Call it or tame a new one"),
        gris = T("Puedes domar bestias hasta tu nivel.", "You can tame beasts up to your level.") }
    end
    local sabes, siguiente = 0, nil
    for _, d in ipairs(GL.demonios or {}) do if M.Conoce(d) then sabes = sabes + 1 elseif not siguiente then siguiente = d end end
    return { icono = Ic("Spell_Shadow_SummonImp"), titulo = T("Sin demonio fuera", "No demon out"), info = T("Sabes invocar ", "You can summon ") .. C.VERDE .. sabes .. C.FIN .. T(" de ", " of ") .. #(GL.demonios or {}),
      gris = siguiente and (T("El siguiente: ", "Next: ") .. M.Nombre(siguiente) .. T(", al nivel ", ", at level ") .. siguiente.nivel) or nil, barra = { sabes, #(GL.demonios or {}), GL.COLOR.verde } }
  end,
  tabs = function()
    if M.EsCazador() then
      return { { "familias", T("Familias", "Families") }, { "mias", T("Mis mascotas", "My pets") }, { "establos", T("Establos", "Stables") }, { "rangos", T("Rangos", "Ranks"), T("Qué bestia enseña cada habilidad.", "Which beast teaches each ability.") } }
    end
    return { { "demonios", T("Demonios", "Demons") }, { "grimorios", T("Grimorios", "Grimoires") }, { "instructores", T("Instructores", "Trainers") } }
  end,
  cuerpo = function(v, c, tab)
    local B = GL.bestias or {}
    if tab == "familias" then CuerpoFamilias(v, c)
    elseif tab == "mias" then CuerpoMias(v, c)
    elseif tab == "establos" then
      ListaPNJ(c, T("Maestros de establos", "Stable masters"), M.PNJ(B.establos), "Ability_Hunter_BeastCall")
      ListaPNJ(c, T("Instructores de mascotas", "Pet trainers"), M.PNJ(B.instructores), "INV_Misc_Book_06")
    elseif tab == "rangos" then CuerpoRangos(v, c)
    elseif tab == "grimorios" then CuerpoGrimorios(v, c)
    elseif tab == "instructores" then ListaPNJ(c, T("Venden los grimorios", "They sell the grimoires"), M.PNJ(B.demonios), "INV_Misc_Book_06")
    else CuerpoDemonios(v, c) end
  end,
  eventos = { "UNIT_PET", "PET_STABLE_SHOW", "PET_STABLE_UPDATE", "SPELLS_CHANGED" },
})
