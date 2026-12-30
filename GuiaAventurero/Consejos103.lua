-- Consejos103.lua (10.2.4): lo que hay que saber de una mazmorra o banda, sin párrafos largos.
--  · «Conviene llevar»: un icono por cada cosa que piden los enemigos, con cuántos la piden. El detalle, al pasar el ratón.
--  · «Para saber más»: filas cerradas (consejos, recorrido, peligros, enemigos a vigilar, recetas). Un clic abre una, en frases sueltas.
-- Los datos son los de DatosInstancias102.lua. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local I = "Interface\\Icons\\"

local LLEVAR = {
  m = { "Spell_Holy_DispelMagic", "Quitar magia", "Remove magic" }, c = { "Spell_Nature_RemoveCurse", "Quitar maldiciones", "Remove curses" },
  v = { "Spell_Nature_NullifyPoison", "Quitar venenos", "Remove poisons" }, e = { "Spell_Holy_NullifyDisease", "Curar enfermedades", "Cure diseases" },
  t = { "Spell_Shadow_Possession", "Algo contra el miedo", "Something against fear" }, u = { "Spell_Nature_Purge", "Purgar", "Purge" }, i = { "Ability_Kick", "Cortar hechizos", "Interrupt spells" },
}
local ESCUELA = { [2] = "Spell_Holy_HolySmite", [4] = "Spell_Fire_FireArmor", [8] = "Spell_Nature_ResistNature", [16] = "Spell_Frost_FrostWard", [32] = "Spell_Shadow_AntiShadow", [64] = "Spell_Nature_StarFall" }
local HACER = {
  cortar = { "Ability_Kick", "Cortad o matad primero", "Interrupt or kill first" }, control = { "Spell_Nature_Polymorph", "Os quitan el control", "They take control away" },
  disipar = { "Spell_Holy_DispelMagic", "Dejan efectos que disipar", "They leave effects to dispel" }, purgar = { "Spell_Nature_Purge", "Purgadlos", "Purge them" },
  huye = { "Ability_Rogue_Sprint", "Huyen con poca vida: que no lleguen a otro grupo", "They flee at low health: keep them from other packs" },
}

-- Un texto, en frases: el punto seguido de mayúscula (también con tilde o con signo de apertura)
local function Frases(texto)
  local r = {}
  texto = (texto or ""):gsub("%.%s+(%u)", ".\n%1"):gsub("%.%s+(\195[\128-\158])", ".\n%1"):gsub("%.%s+(\194[\161\191])", ".\n%1")
  for f in texto:gmatch("[^\n]+") do r[#r + 1] = f end
  return r
end
GL.Frases103 = Frases
-- «Peletería: A (de quién), B y C (de quién); Herrería: …» en { { skill, nombre de la profesión, receta, de quién } }, y lo que no son recetas
local function Recetas(texto)
  local antes, zona = (texto or ""):match("^(.-)Recetas de los enemigos, además de las de los jefes%.%s*(.+)$")
  if not zona then antes, zona = (texto or ""):match("^(.-)Recipes from trash, on top of the boss ones%.%s*(.+)$") end
  if not zona then return {}, Frases(texto) end
  local lista, resto = zona:match("^(.*%))%.%s*(.*)$")
  if not lista then return {}, Frases(texto) end
  local r, otras = {}, Frases(antes)
  for _, f in ipairs(Frases(resto)) do otras[#otras + 1] = f end
  for parte in lista:gmatch("[^;]+") do
    local prof, cosas = parte:match("^%s*([^:]+):%s*(.+)$")
    local skill
    for _, p in ipairs(GL.Oro103 and GL.Oro103.Prof or {}) do if p.n == prof or p.ing == prof then skill = p.id end end
    for nombres, quien in (cosas or ""):gmatch("%s*,?%s*(.-)%s*%(([^%)]+)%)") do
      nombres = nombres:gsub(GL.ingles and " and " or " y ", ", ")
      for n in nombres:gmatch("[^,]+") do
        n = n:match("^%s*(.-)%s*$")
        if n ~= "" then r[#r + 1] = { skill = skill, prof = prof, n = (n:gsub("^%l", string.upper)), quien = quien, i = #r } end
      end
    end
  end
  -- primero las de tus profesiones
  for _, x in ipairs(r) do
    local ok, nivel = pcall(GL.NivelProfesion or function() end, { skill = x.skill, nombre = x.prof })
    x.mia = ok and type(nivel) == "number" and nivel > 0
  end
  table.sort(r, function(a, b) if a.mia ~= b.mia then return a.mia end return a.i < b.i end)
  return r, otras
end

local function Cosas(n, uno, varios) return n .. (n == 1 and uno or varios) end
local Parrafos
function GL.Vinetas103(c, l) Parrafos(c, l) end
function Parrafos(c, l) for _, f in ipairs(l) do c:Parrafo(C.GRIS .. "•  " .. C.FIN .. f, 14) end end

-- s guarda qué fila está abierta; abrir otra cierra la anterior
function GL.PintarConsejos103(c, m, s)
  local clave = m.clave or m.n
  local llevar, escuelas = GL.LlevarInstancia103(clave)
  if #llevar > 0 or #escuelas > 0 then
    c:Grupo(T("Conviene llevar", "Worth bringing"), nil, nil, T("Conviene llevar", "Worth bringing"),
      T("El número es cuántos jefes o enemigos lo piden. Es orientativo: no hace falta tenerlo todo.", "The number is how many bosses or enemies call for it. A guide only: you do not need it all."))
    local celdas = {}
    for _, x in ipairs(llevar) do
      local d = LLEVAR[x[1]]
      celdas[#celdas + 1] = { icono = I .. d[1], texto = tostring(x[2]), ayudaTitulo = T(d[2], d[3]), ayudaTexto = Cosas(x[2], T(" jefe o enemigo lo pide.", " boss or enemy calls for it."), T(" jefes o enemigos lo piden.", " bosses or enemies call for it.")) }
    end
    for _, x in ipairs(escuelas) do
      celdas[#celdas + 1] = { icono = I .. (ESCUELA[x[1]] or "INV_Misc_QuestionMark"), texto = tostring(x[2]), ayudaTitulo = T("Protección: ", "Protection: ") .. x[3],
        ayudaTexto = Cosas(x[2], T(" jefe hace ese daño.", " boss deals that damage."), T(" jefes hacen ese daño.", " bosses deal that damage.")) .. T(" Ahí rinden las auras y las pociones de protección.", " Protection auras and potions help there.") }
    end
    c:Rejilla(celdas, 34, 5)
  end

  local puesto = false
  local function Seccion(id, icono, nombre, detalle, pintar)
    if not puesto then puesto = true; c:Hueco(2); c:Grupo(T("Para saber más", "Learn more")) end
    local abierta = s.nota == clave .. ":" .. id
    c:Fila({ icono = I .. icono, ladoIcono = 26, nombre = nombre, detalle = detalle, alto = 34, dato = C.GRIS .. (abierta and "–" or "+") .. C.FIN, activa = abierta, ayudaTitulo = nombre,
      ayudaTexto = abierta and T("Clic: cerrar.", "Click: close.") or T("Clic: leerlo.", "Click: read it."),
      alPulsar = function() s.nota = not abierta and clave .. ":" .. id or nil; c.repintar() end })
    if abierta then pintar() end
  end
  local consejos = Frases(GL.NotasInstancia1021(clave, "P"))
  if #consejos > 0 then
    Seccion("P", "INV_Misc_Note_01", T("Consejos", "Tips"), Cosas(#consejos, T(" cosa que saber antes de ir", " thing to know before you go"), T(" cosas que saber antes de ir", " things to know before you go")), function() Parrafos(c, consejos) end)
  end
  local ruta = Frases(GL.NotasInstancia1021(clave, "R"))
  if #ruta > 0 then Seccion("R", "INV_Misc_Map_01", T("Recorrido", "Route"), T("Por dónde ir y atajos", "Which way to go and shortcuts"), function() Parrafos(c, ruta) end) end
  local peligros = Frases(GL.NotasInstancia1021(clave, "E"))
  if #peligros > 0 then Seccion("E", "Ability_Warrior_BattleShout", T("Peligros", "Dangers"), T("Patrullas y enemigos con truco", "Patrols and tricky enemies"), function() Parrafos(c, peligros) end) end
  local enemigos = GL.EnemigosLista103(m)
  if #enemigos > 0 then
    local n = 0
    for _, e in ipairs(enemigos) do if e.que == "cortar" then n = n + 1 end end
    Seccion("V", "Ability_Hunter_SniperShot", T("Enemigos a vigilar", "Enemies to watch"), #enemigos .. T(" en total", " in total") .. (n > 0 and (T(", ", ", ") .. n .. T(" que cortar", " to interrupt")) or "") .. T("  ·  según Classic", "  ·  from Classic"), function()
      for _, e in ipairs(enemigos) do
        local h = HACER[e.que]
        c:Fila({ icono = I .. h[1], ladoIcono = 18, sangria = 16, alto = 24, nombre = C.BLANCO .. e.n .. C.FIN, dato = C.GRIS .. e.efectos .. C.FIN, ayudaTitulo = e.n, ayudaTexto = T(h[2], h[3]) .. (e.efectos ~= "" and (".\n" .. e.efectos) or "") .. "." })
      end
    end)
  end
  local recetas, otras = Recetas(GL.NotasInstancia1021(clave, "O"))
  if #recetas > 0 then
    local mias = 0
    for _, x in ipairs(recetas) do if x.mia then mias = mias + 1 end end
    Seccion("O", "INV_Scroll_04", T("Recetas de los enemigos", "Recipes from trash"), mias > 0 and (C.VERDE .. mias .. T(" de tus profesiones", " for your professions") .. C.FIN .. C.GRIS .. T(", de ", ", out of ") .. #recetas .. C.FIN) or tostring(#recetas) .. T(", ninguna de tus profesiones", ", none for your professions"), function()
      for _, x in ipairs(recetas) do
        c:Fila({ icono = GL.IconoProfesion103(x.skill), gris = not x.mia, ladoIcono = 24, sangria = 16, alto = 34, nombre = (x.mia and C.BLANCO or C.GRIS) .. x.n .. C.FIN, detalle = T("Suelta: ", "Drops from: ") .. x.quien, ayudaTitulo = x.n, ayudaTexto = tostring(x.prof) .. "\n" .. T("Suelta: ", "Drops from: ") .. x.quien })
      end
    end)
  end
  if #otras > 0 then Seccion("X", "INV_Misc_Bag_10", T("Otras cosas útiles", "Other useful things"), Cosas(#otras, T(" nota", " note"), T(" notas", " notes")), function() Parrafos(c, otras) end) end
end
